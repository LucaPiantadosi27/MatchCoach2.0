import 'dotenv/config';
import { execSync } from 'child_process';
import { Job } from 'bullmq';
import { Pool } from 'pg';
import { PrismaPg } from '@prisma/adapter-pg';
import { PrismaClient } from '.prisma/client';
import { VideoProcessor } from './video.processor';
import { PrismaService } from '../../prisma/prisma.service';
import { GeminiService } from '../../gemini/services/gemini.service';
import { AnalyzeVideoJobData } from '../interfaces';
import { MovementAnalysisReport } from '../../movement/interfaces';
import { TacticalInterpretation } from '../../gemini/interfaces';
import { toInputJson } from '../../common/json/to-input-json';
import { VideoTrackingService } from '../services/video-tracking.service';

const hasDatabase = Boolean(process.env.DATABASE_URL);

const boardState = {
  version: '2.0',
  players: [
    { id: 'p1', team: 'A', number: 7, x: 0.2, y: 0.3, rotation: 0 },
    { id: 'p3', team: 'B', number: 4, x: 0.8, y: 0.6, rotation: 180 },
  ],
  paths: [],
};

const frames = [
  {
    timestamp: 0,
    players: [
      { playerId: 'p1', x: 0.15, y: 0.25, rotation: 0 },
      { playerId: 'p3', x: 0.8, y: 0.7, rotation: 180 },
    ],
  },
  {
    timestamp: 2000,
    players: [
      { playerId: 'p1', x: 0.55, y: 0.45, rotation: 20 },
      { playerId: 'p3', x: 0.4, y: 0.5, rotation: 160 },
    ],
  },
];

(hasDatabase ? describe : describe.skip)(
  'video analysis integration (mocked Gemini)',
  () => {
    let pool: Pool | undefined;
    let prisma: PrismaClient | undefined;
    let userId: string | undefined;

    async function openClient(): Promise<PrismaClient> {
      pool = new Pool({ connectionString: process.env.DATABASE_URL });
      const client = new PrismaClient({ adapter: new PrismaPg(pool) });
      await client.$connect();
      return client;
    }

    const gemini = {
      interpret: jest.fn(
        (report: MovementAnalysisReport): Promise<TacticalInterpretation> =>
          Promise.resolve({
            version: '1.0',
            summary: `Mock DB: ${report.summary.totalDistanceMeters}m, attivo ${report.summary.mostActivePlayerId}`,
            tags: ['mock-db'],
            confidence: 0.88,
            suggestedImprovements: [],
            modelName: 'mock-gemini',
            tokenUsage: 7,
          }),
      ),
    };

    beforeAll(async () => {
      prisma = await openClient();
      try {
        await prisma.video.findFirst({ select: { id: true } });
      } catch (error) {
        const message = error instanceof Error ? error.message : String(error);
        if (!/does not exist|P2021/i.test(message)) {
          throw error;
        }
        execSync('npx prisma db push', { stdio: 'inherit' });
        await prisma.$disconnect();
        await pool?.end();
        prisma = await openClient();
      }
    }, 60000);

    afterAll(async () => {
      if (prisma && userId) {
        await prisma.user
          .delete({ where: { id: userId } })
          .catch(() => undefined);
      }
      await prisma?.$disconnect();
      await pool?.end();
    });

    it('stores the insight produced from frames and the mocked model', async () => {
      if (!prisma) {
        throw new Error('database client was not opened');
      }
      const user = await prisma.user.create({
        data: {
          email: `video-it-${Date.now()}@matchcoach.dev`,
          passwordHash: 'integration-test-not-a-login',
        },
      });
      userId = user.id;

      const scheme = await prisma.scheme.create({
        data: {
          userId: user.id,
          name: 'Integrazione video',
          boardState: toInputJson(boardState),
        },
      });
      const video = await prisma.video.create({
        data: {
          userId: user.id,
          schemeId: scheme.id,
          name: 'Clip integrazione',
          filename: 'futsal-prova.mp4',
          status: 'PENDING',
          frames: toInputJson(frames),
        },
      });

      const processor = new VideoProcessor(
        prisma as unknown as PrismaService,
        gemini as unknown as GeminiService,
        { track: jest.fn() } as unknown as VideoTrackingService,
      );
      const result = await processor.process({
        data: { videoId: video.id, userId: user.id },
      } as Job<AnalyzeVideoJobData>);

      expect(result.status).toBe('completed');
      expect(gemini.interpret).toHaveBeenCalledTimes(1);

      const stored = await prisma.video.findUnique({
        where: { id: video.id },
        include: { insight: true },
      });
      expect(stored?.status).toBe('COMPLETED');
      expect(stored?.insight?.modelName).toBe('mock-gemini');
      expect(stored?.insight?.tokenUsage).toBe(7);
      expect(stored?.insight?.tags).toEqual(['mock-db']);
      expect(stored?.insight?.description).toContain('Mock DB:');

      const metrics = stored?.insight?.movementMetrics as {
        summary?: { totalDistanceMeters?: number; mostActivePlayerId?: string };
      };
      expect(metrics.summary?.totalDistanceMeters).toBeGreaterThan(0);
      expect(metrics.summary?.mostActivePlayerId).toBeTruthy();
      expect(stored?.insight?.description).toContain(
        String(metrics.summary?.totalDistanceMeters),
      );
    });
  },
);
