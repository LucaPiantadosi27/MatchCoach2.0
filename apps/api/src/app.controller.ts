import { Controller, Get } from '@nestjs/common';

@Controller()
export class AppController {
  @Get()
  getRoot() {
    return {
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
    };
  }
}
