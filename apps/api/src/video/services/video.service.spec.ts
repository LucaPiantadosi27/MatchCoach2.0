import { Test, TestingModule } from '@nestjs/testing';
import { getQueueToken } from '@nestjs/bullmq';
import { VideoService } from './video.service';
import { PrismaService } from '../../prisma/prisma.service';
import { StorageService } from '../../storage/storage.service';

describe('VideoService', () => {
  let service: VideoService;

  const mockPrisma = {
    video: {
      create: jest.fn(),
      findMany: jest.fn(),
      findUnique: jest.fn(),
      update: jest.fn(),
    },
  };

  const mockQueue = {
    add: jest.fn().mockResolvedValue({ id: 'job-1' }),
    getJob: jest.fn().mockResolvedValue(null),
  };

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [
        VideoService,
        {
          provide: PrismaService,
          useValue: mockPrisma,
        },
        {
          provide: getQueueToken('video-analysis'),
          useValue: mockQueue,
        },
        {
          provide: StorageService,
          useValue: { getPresignedUploadUrl: jest.fn() },
        },
      ],
    }).compile();

    service = module.get<VideoService>(VideoService);
    jest.clearAllMocks();
    mockQueue.getJob.mockResolvedValue(null);
    mockQueue.add.mockResolvedValue({ id: 'job-1' });
  });

  it('should create a video', async () => {
    const mockVideo = {
      id: 'v1',
      userId: 'u1',
      name: 'Partita',
      schemeId: 's1',
      status: 'PENDING',
    };
    mockPrisma.video.create.mockResolvedValue(mockVideo);

    const result = await service.create('u1', {
      name: 'Partita',
      schemeId: 's1',
    });

    expect(mockPrisma.video.create).toHaveBeenCalledWith({
      data: {
        userId: 'u1',
        name: 'Partita',
        schemeId: 's1',
        filename: undefined,
        status: 'PENDING',
      },
    });
    expect(result).toEqual(mockVideo);
  });

  it('should queue analysis', async () => {
    const mockVideo = {
      id: 'v1',
      userId: 'u1',
      status: 'PENDING',
    };
    mockPrisma.video.findUnique.mockResolvedValue(mockVideo);
    mockPrisma.video.update.mockResolvedValue({
      ...mockVideo,
      status: 'PENDING',
    });

    const result = await service.requestAnalysis('v1', 'u1');

    expect(mockPrisma.video.update).toHaveBeenCalledWith({
      where: { id: 'v1' },
      data: { status: 'PENDING' },
    });
    expect(mockQueue.add).toHaveBeenCalledWith(
      'analyze',
      { videoId: 'v1', userId: 'u1' },
      expect.any(Object),
    );
    expect(result).toEqual({ id: 'job-1' });
  });

  it('replaces a failed job so the same video can be analyzed again', async () => {
    const failedJob = {
      id: 'video-analyze-v1',
      getState: jest.fn().mockResolvedValue('failed'),
      remove: jest.fn().mockResolvedValue(undefined),
    };
    mockPrisma.video.findUnique.mockResolvedValue({
      id: 'v1',
      userId: 'u1',
      status: 'FAILED',
    });
    mockPrisma.video.update.mockResolvedValue({
      id: 'v1',
      status: 'PENDING',
    });
    mockQueue.getJob.mockResolvedValue(failedJob);

    await service.requestAnalysis('v1', 'u1');

    expect(failedJob.remove).toHaveBeenCalledTimes(1);
    expect(mockPrisma.video.update).toHaveBeenCalledWith({
      where: { id: 'v1' },
      data: { status: 'PENDING' },
    });
    expect(mockQueue.add).toHaveBeenCalledWith(
      'analyze',
      { videoId: 'v1', userId: 'u1' },
      expect.objectContaining({ jobId: 'video-analyze-v1' }),
    );
  });

  it('does not reset a video whose analysis is still running', async () => {
    const activeJob = {
      id: 'video-analyze-v1',
      getState: jest.fn().mockResolvedValue('active'),
      remove: jest.fn(),
    };
    mockPrisma.video.findUnique.mockResolvedValue({
      id: 'v1',
      userId: 'u1',
      status: 'PROCESSING',
    });
    mockQueue.getJob.mockResolvedValue(activeJob);

    const result = await service.requestAnalysis('v1', 'u1');

    expect(result).toBe(activeJob);
    expect(activeJob.remove).not.toHaveBeenCalled();
    expect(mockPrisma.video.update).not.toHaveBeenCalled();
    expect(mockQueue.add).not.toHaveBeenCalled();
  });
});
