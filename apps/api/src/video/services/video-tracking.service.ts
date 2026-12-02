import { Injectable, InternalServerErrorException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { spawn } from 'child_process';
import { mkdtemp, readFile, rm } from 'fs/promises';
import { tmpdir } from 'os';
import { extname, join, resolve } from 'path';
import { StorageService } from '../../storage/storage.service';
import { VIDEO_BUCKET } from './video.service';

export interface DetectedPlayer {
  playerId: string;
  x: number;
  y: number;
  rotation?: number;
}

export interface FrameDetection {
  timestamp: number;
  players: DetectedPlayer[];
}

interface TrackRow {
  timestamp_ms: number;
  track_id: number;
  box: [number, number, number, number];
}

interface WorkerSummary {
  clip: { width: number; height: number };
}

@Injectable()
export class VideoTrackingService {
  constructor(
    private readonly config: ConfigService,
    private readonly storage: StorageService,
  ) {}

  async track(storageKey: string): Promise<FrameDetection[]> {
    const dir = await mkdtemp(join(tmpdir(), 'matchcoach-track-'));
    try {
      const videoPath = join(dir, `source${extname(storageKey) || '.mp4'}`);
      const outDir = join(dir, 'out');
      await this.storage.downloadToFile(VIDEO_BUCKET, storageKey, videoPath);
      await this.runWorker(['track', '--video', videoPath, '--out', outDir, '--no-video']);

      const summary = JSON.parse(await readFile(join(outDir, 'summary.json'), 'utf-8')) as WorkerSummary;
      const tracks = JSON.parse(await readFile(join(outDir, 'tracks.json'), 'utf-8')) as TrackRow[];
      return toFrames(tracks, summary.clip.width, summary.clip.height);
    } finally {
      await rm(dir, { recursive: true, force: true });
    }
  }

  private runWorker(args: string[]): Promise<void> {
    const workerDir = resolve(this.config.get<string>('WORKER_DIR', '../worker'));
    const python = resolve(this.config.get<string>('WORKER_PYTHON', join(workerDir, '.venv/bin/python')));

    return new Promise((resolvePromise, reject) => {
      const child = spawn(python, ['-m', 'vision_engine', ...args], { cwd: workerDir });
      let stderr = '';
      child.stderr.on('data', (chunk: Buffer) => {
        stderr = (stderr + chunk.toString()).slice(-4000);
      });
      child.on('error', (error) => reject(new InternalServerErrorException(`Worker non avviabile: ${error.message}`)));
      child.on('close', (code) => {
        if (code === 0) {
          resolvePromise();
        } else {
          reject(new InternalServerErrorException(`Worker terminato con codice ${code}: ${stderr}`));
        }
      });
    });
  }
}

/**
 * Converts worker tracks into the frame format read by the movement engine.
 * Positions are normalised to 0-1 on the court; the player's reference point
 * is the bottom-centre of the box (feet), which is the usual ground position.
 */
export function toFrames(tracks: TrackRow[], width: number, height: number): FrameDetection[] {
  const byTime = new Map<number, DetectedPlayer[]>();
  for (const row of tracks) {
    const [x1, , x2, y2] = row.box;
    const player: DetectedPlayer = {
      playerId: `track-${row.track_id}`,
      x: clamp01((x1 + x2) / 2 / width),
      y: clamp01(y2 / height),
      rotation: 0,
    };
    const list = byTime.get(row.timestamp_ms) ?? [];
    list.push(player);
    byTime.set(row.timestamp_ms, list);
  }
  return [...byTime.entries()]
    .sort(([a], [b]) => a - b)
    .map(([timestamp, players]) => ({ timestamp, players }));
}

function clamp01(value: number): number {
  return Math.min(1, Math.max(0, value));
}
