import { NestFactory } from '@nestjs/core';
import { ValidationPipe, Logger } from '@nestjs/common';
import type { Response } from 'express';
import helmet from 'helmet';
import { AppModule } from './app.module';
import { AllExceptionsFilter } from './common/filters/http-exception.filter';

async function bootstrap() {
  const app = await NestFactory.create(AppModule, {
    logger: ['error', 'warn', 'log', 'debug', 'verbose'],
  });

  app.use(helmet());

  app.enableCors({
    origin: true,
    credentials: true,
  });

  app.useGlobalPipes(
    new ValidationPipe({
      whitelist: true,
      forbidNonWhitelisted: true,
      transform: true,
    }),
  );

  app.useGlobalFilters(new AllExceptionsFilter());

  app.getHttpAdapter().get('/', (_req, res: Response) => {
    res.json({
      name: 'MatchCoach-AI API',
      status: 'running',
      environment: process.env.NODE_ENV,
      prefix: '/api',
      endpoints: {
        auth: '/api/auth',
        schemes: '/api/schemes',
        videos: '/api/videos',
        assistant: '/api/assistant',
        health: '/api/health',
      },
    });
  });

  app.setGlobalPrefix('api');

  const port = process.env.PORT ?? 3000;
  await app.listen(port);

  const logger = new Logger('Bootstrap');
  logger.log(`MatchCoach-AI API running on port ${port}`);
}
void bootstrap();
