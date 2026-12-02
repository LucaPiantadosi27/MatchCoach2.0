import {
  Injectable,
  NotFoundException,
  ForbiddenException,
} from '@nestjs/common';
import { InjectQueue } from '@nestjs/bullmq';
import { Queue, Job } from 'bullmq';
import { PrismaService } from '../../prisma/prisma.service';
import { AnalyzeVideoJobData } from '../interfaces';
import { StorageService } from '../../storage/storage.service';

export const VIDEO_BUCKET = 'videos';

@Injectable()
export class VideoService {
  constructor(
    @InjectQueue('video-analysis')
    private readonly videoQueue: Queue<AnalyzeVideoJobData, unknown>,
    private readonly prisma: PrismaService,
    private readonly storage: StorageService,
  ) {}

  async create(
    userId: string,
    dto: { name: string; schemeId?: string; filename?: string },
  ) {
    return this.prisma.video.create({
      data: {
        userId,
        name: dto.name,
        schemeId: dto.schemeId,
        filename: dto.filename,
        status: 'PENDING',
      },
    });
  }

  async findAllByUser(userId: string) {
    return this.prisma.video.findMany({
      where: { userId },
      orderBy: { createdAt: 'desc' },
      select: {
        id: true,
        name: true,
        status: true,
        schemeId: true,
        createdAt: true,
      },
    });
  }

  async findOne(id: string, userId: string) {
    const video = await this.prisma.video.findUnique({
      where: { id },
      include: { insight: true },
    });

    if (!video) {
      throw new NotFoundException('Video not found');
    }

    if (video.userId !== userId) {
      throw new ForbiddenException('Access denied');
    }

    return video;
  }

  async createUploadUrl(videoId: string, userId: string) {
    const video = await this.findOne(videoId, userId);
    const storageKey = `${userId}/${video.id}/${video.filename ?? 'source.mp4'}`;
    const uploadUrl = await this.storage.getPresignedUploadUrl(VIDEO_BUCKET, storageKey);

    await this.prisma.video.update({
      where: { id: videoId },
      data: { storageKey, status: 'PENDING' },
    });

    return { uploadUrl, storageKey };
  }

  async requestAnalysis(
    videoId: string,
    userId: string,
  ): Promise<Job<AnalyzeVideoJobData, unknown>> {
    await this.findOne(videoId, userId);

    const jobId = `video-analyze-${videoId}`;
    const existing = await this.videoQueue.getJob(jobId);
    if (existing) {
      const state = await existing.getState();
      // BullMQ ignores a new add() when the same jobId is still stored.
      // A failed attempt would otherwise stay failed while the video is
      // reset to PENDING and never processed again.
      if (state !== 'completed' && state !== 'failed' && state !== 'unknown') {
        return existing;
      }
      await existing.remove();
    }

    await this.prisma.video.update({
      where: { id: videoId },
      data: { status: 'PENDING' },
    });

    return this.videoQueue.add(
      'analyze',
      { videoId, userId },
      {
        jobId,
        removeOnComplete: true,
        removeOnFail: false,
      },
    );
  }
}
