import { Module } from '@nestjs/common';
import { QueueModule } from '../queue/queue.module';
import { PrismaModule } from '../prisma/prisma.module';
import { GeminiModule } from '../gemini/gemini.module';
import { VideoController } from './video.controller';
import { VideoService } from './services/video.service';
import { VideoProcessor } from './processors/video.processor';
import { VideoTrackingService } from './services/video-tracking.service';

@Module({
  imports: [QueueModule, PrismaModule, GeminiModule],
  controllers: [VideoController],
  providers: [VideoService, VideoProcessor, VideoTrackingService],
})
export class VideoModule {}
