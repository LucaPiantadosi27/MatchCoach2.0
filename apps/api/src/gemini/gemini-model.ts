import { ConfigService } from '@nestjs/config';

/**
 * Stable Gemini Flash model for `generateContent`.
 * https://ai.google.dev/gemini-api/docs/models/gemini-3.8-flash
 */
export const DEFAULT_GEMINI_MODEL = 'gemini-3.8-flash';

export function resolveGeminiModel(config: ConfigService): string {
  const configured = config.get<string>('GEMINI_MODEL')?.trim();
  return configured ? configured : DEFAULT_GEMINI_MODEL;
}
