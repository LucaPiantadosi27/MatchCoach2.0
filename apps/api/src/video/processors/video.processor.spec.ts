import { Job } from 'bullmq';
import { VideoProcessor } from './video.processor';
import { PrismaService } from '../../prisma/prisma.service';
import { GeminiService } from '../../gemini/services/gemini.service';
import { AnalyzeVideoJobData } from '../interfaces';
import { MovementAnalysisReport } from '../../movement/interfaces';
import { TacticalInterpretation } from '../../gemini/interfaces';
import { VideoTrackingService } from '../services/video-tracking.service';

const boardState = {
  version: '2.0',
  players: [
    { id: 'p1', team: 'A', number: 1, x: 0.2, y: 0.3, rotation: 0 },
    { id: 'p3', team: 'B', number: 1, x: 0.7, y: 0.4, rotation: 180 },
  ],
  paths: [],
};

const detectedFrames = [
  {
    timestamp: 0,
    players: [
      { playerId: 'p1', x: 0.1, y: 0.3, rotation: 0 },
      { playerId: 'p3', x: 0.85, y: 0.55, rotation: 180 },
    ],
  },
  {
    timestamp: 3000,
    players: [
      { playerId: 'p1', x: 0.7, y: 0.4 },
      { playerId: 'p3', x: 0.25, y: 0.45, rotation: 180 },
    ],
  },
];

function job(): Job<AnalyzeVideoJobData> {
  return { data: { videoId: 'v1', userId: 'u1' } } as Job<AnalyzeVideoJobData>;
}

function interpretation(
  report: MovementAnalysisReport,
): TacticalInterpretation {
  return {
    version: '1.0',
    summary: `Interpretazione mock: ${report.summary.totalDistanceMeters}m`,
    tags: ['mock-gemini'],
    confidence: 0.91,
    suggestedImprovements: ['Tenere la linea'],
    modelName: 'mock-gemini',
    tokenUsage: 42,
  };
}

describe('VideoProcessor', () => {
  const mockPrisma = {
    video: {
      findUnique: jest.fn(),
      update: jest.fn<Promise<unknown>, [object]>().mockResolvedValue({}),
    },
    videoInsight: {
      upsert: jest
        .fn<
          Promise<unknown>,
          [
            {
              where: { videoId: string };
              create: {
                videoId: string;
                description: string;
                tags: string[];
                modelName: string;
                tokenUsage: number;
              };
            },
          ]
        >()
        .mockResolvedValue({}),
    },
  };

  const mockGemini = {
    interpret: jest.fn<
      Promise<TacticalInterpretation>,
      [MovementAnalysisReport]
    >((report) => Promise.resolve(interpretation(report))),
  };

  const processor = new VideoProcessor(
    mockPrisma as unknown as PrismaService,
    mockGemini as unknown as GeminiService,
    { track: jest.fn() } as unknown as VideoTrackingService,
  );

  beforeEach(() => {
    jest.clearAllMocks();
    mockPrisma.video.update.mockResolvedValue({});
    mockPrisma.videoInsight.upsert.mockResolvedValue({});
  });

  it('persists a mocked interpretation of the detected frames', async () => {
    mockPrisma.video.findUnique.mockResolvedValue({
      id: 'v1',
      frames: detectedFrames,
      scheme: { boardState },
    });

    const result = await processor.process(job());

    expect(result).toEqual({ videoId: 'v1', status: 'completed' });
    expect(mockGemini.interpret).toHaveBeenCalledTimes(1);
    const report = mockGemini.interpret.mock.calls[0]?.[0];
    if (!report) {
      throw new Error('interpret was not called');
    }
    expect(report.summary.totalDistanceMeters).toBeGreaterThan(20);
    expect(report.summary.mostActivePlayerId).toBe('p1');

    const saved = mockPrisma.videoInsight.upsert.mock.calls[0]?.[0];
    expect(saved?.where).toEqual({ videoId: 'v1' });
    expect(saved?.create.description).toContain('Interpretazione mock');
    expect(saved?.create.tags).toEqual(['mock-gemini']);
    expect(saved?.create.modelName).toBe('mock-gemini');
    expect(saved?.create.tokenUsage).toBe(42);
    expect(saved?.create.videoId).toBe('v1');
    expect(mockPrisma.video.update).toHaveBeenLastCalledWith({
      where: { id: 'v1' },
      data: { status: 'COMPLETED' },
    });
  });

  it('falls back to the linked scheme when frames are not detections', async () => {
    mockPrisma.video.findUnique.mockResolvedValue({
      id: 'v1',
      frames: [
        { timestamp: 0, players: null },
        { timestamp: 1000, players: null },
      ],
      scheme: { boardState },
    });

    await processor.process(job());

    const report = mockGemini.interpret.mock.calls[0]?.[0];
    if (!report) {
      throw new Error('interpret was not called');
    }
    expect(report.summary.totalDistanceMeters).toBeCloseTo(8.944, 3);
    expect(mockPrisma.video.update).toHaveBeenLastCalledWith({
      where: { id: 'v1' },
      data: { status: 'COMPLETED' },
    });
  });

  it('marks the video failed when the model client throws', async () => {
    mockPrisma.video.findUnique.mockResolvedValue({
      id: 'v1',
      frames: detectedFrames,
      scheme: { boardState },
    });
    mockGemini.interpret.mockRejectedValueOnce(new Error('gemini down'));

    await expect(processor.process(job())).rejects.toThrow('gemini down');
    expect(mockPrisma.videoInsight.upsert).not.toHaveBeenCalled();
    expect(mockPrisma.video.update).toHaveBeenLastCalledWith({
      where: { id: 'v1' },
      data: { status: 'FAILED' },
    });
  });
});
