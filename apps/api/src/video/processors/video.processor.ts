import { Processor, WorkerHost } from '@nestjs/bullmq';
import { Job } from 'bullmq';
import { PrismaService } from '../../prisma/prisma.service';
import { GeminiService } from '../../gemini/services/gemini.service';
import { MovementAnalysisEngine } from '../../movement/services/movement-analysis.engine';
import { AnalyzeVideoJobData } from '../interfaces';
import {
  BoardState,
  MovementRecording,
  PlayerKeyframe,
} from '../../schemes/interfaces';
import { toInputJson } from '../../common/json/to-input-json';
import {
  DetectedPlayer,
  FrameDetection,
  VideoTrackingService,
} from '../services/video-tracking.service';

@Processor('video-analysis')
export class VideoProcessor extends WorkerHost {
  private readonly movementEngine: MovementAnalysisEngine;

  constructor(
    private readonly prisma: PrismaService,
    private readonly geminiService: GeminiService,
    private readonly tracking: VideoTrackingService,
  ) {
    super();
    this.movementEngine = new MovementAnalysisEngine();
  }

  async process(
    job: Job<AnalyzeVideoJobData>,
  ): Promise<{ videoId: string; status: string }> {
    const { videoId } = job.data;

    const video = await this.prisma.video.findUnique({
      where: { id: videoId },
      include: { scheme: true },
    });

    if (!video) {
      throw new Error(`Video ${videoId} not found`);
    }

    await this.prisma.video.update({
      where: { id: videoId },
      data: { status: 'PROCESSING' },
    });

    try {
      let frames: unknown = video.frames;
      if (video.storageKey) {
        const detected = await this.tracking.track(video.storageKey);
        frames = detected;
        await this.prisma.video.update({
          where: { id: videoId },
          data: { frames: toInputJson(detected) },
        });
      }

      const recording = this.buildRecording(
        frames,
        video.scheme?.boardState,
      );
      const board = (video.scheme?.boardState as unknown as BoardState) ?? {
        version: '2.0',
        players: [],
        paths: [],
      };

      const report = this.movementEngine.analyze({ board, recording });
      const interpretation = await this.geminiService.interpret(report);

      await this.prisma.videoInsight.upsert({
        where: { videoId },
        create: {
          videoId,
          description: interpretation.summary,
          tags: interpretation.tags,
          movementMetrics: toInputJson(report),
          modelName: interpretation.modelName,
          tokenUsage: interpretation.tokenUsage,
        },
        update: {
          description: interpretation.summary,
          tags: interpretation.tags,
          movementMetrics: toInputJson(report),
          modelName: interpretation.modelName,
          tokenUsage: interpretation.tokenUsage,
        },
      });

      await this.prisma.video.update({
        where: { id: videoId },
        data: { status: 'COMPLETED' },
      });

      return { videoId, status: 'completed' };
    } catch (error) {
      await this.prisma.video.update({
        where: { id: videoId },
        data: { status: 'FAILED' },
      });
      throw error;
    }
  }

  private buildRecording(
    frames: unknown,
    boardState: unknown,
  ): MovementRecording {
    const detectedFrames = this.readDetections(frames);

    if (detectedFrames && detectedFrames.length > 1) {
      const first = detectedFrames[0].players.map((player) =>
        this.toKeyframe(player),
      );
      const keyframes = detectedFrames.slice(1).map((frame) => ({
        timestamp: frame.timestamp,
        players: frame.players.map((player) => this.toKeyframe(player)),
      }));
      return {
        version: '1.0',
        duration: detectedFrames[detectedFrames.length - 1].timestamp,
        initialState: first,
        keyframes,
      };
    }

    const board = (boardState as BoardState | null) ?? {
      version: '2.0',
      players: [],
      paths: [],
    };
    const initial = board.players.map((p) => ({
      playerId: p.id,
      x: p.x,
      y: p.y,
      rotation: p.rotation,
    }));

    return {
      version: '1.0',
      duration: 3000,
      initialState: initial,
      keyframes: [
        {
          timestamp: 3000,
          players: initial.map((p) => ({
            ...p,
            x: Math.min(1, Math.max(0, p.x + 0.1)),
            y: Math.min(1, Math.max(0, p.y + 0.1)),
          })),
        },
      ],
    };
  }

  /**
   * Frames are optional JSON. A usable detection list has at least two
   * samples with numeric positions. Anything else falls back to the scheme
   * instead of throwing inside the movement engine.
   */
  private readDetections(frames: unknown): FrameDetection[] | null {
    if (!Array.isArray(frames) || frames.length < 2) {
      return null;
    }

    const detected: FrameDetection[] = [];
    for (const frame of frames) {
      if (!isDetectionFrame(frame)) {
        return null;
      }
      detected.push(frame);
    }
    return detected;
  }

  private toKeyframe(player: DetectedPlayer): PlayerKeyframe {
    return {
      playerId: player.playerId,
      x: player.x,
      y: player.y,
      rotation: typeof player.rotation === 'number' ? player.rotation : 0,
    };
  }
}

function isDetectionFrame(value: unknown): value is FrameDetection {
  if (!value || typeof value !== 'object') {
    return false;
  }

  const frame = value as FrameDetection;
  if (
    typeof frame.timestamp !== 'number' ||
    !Number.isFinite(frame.timestamp)
  ) {
    return false;
  }
  if (!Array.isArray(frame.players)) {
    return false;
  }

  return frame.players.every(
    (player) =>
      !!player &&
      typeof player === 'object' &&
      typeof player.playerId === 'string' &&
      player.playerId.length > 0 &&
      typeof player.x === 'number' &&
      Number.isFinite(player.x) &&
      typeof player.y === 'number' &&
      Number.isFinite(player.y),
  );
}
