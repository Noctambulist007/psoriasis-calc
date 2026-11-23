import { ConfigService } from '@nestjs/config';

function requireSecret(config: ConfigService, key: string, devFallback: string): string {
  const value = config.get<string>(key);
  if (value) return value;
  if (process.env.NODE_ENV === 'production') {
    // A publicly known fallback secret would let anyone mint valid tokens.
    throw new Error(`${key} must be set in production`);
  }
  return devFallback;
}

export const getAccessSecret = (config: ConfigService) =>
  requireSecret(config, 'JWT_SECRET', 'dev-only-jwt-secret-psoriasis-calc');

export const getRefreshSecret = (config: ConfigService) =>
  requireSecret(config, 'REFRESH_TOKEN_SECRET', 'dev-only-refresh-secret-psoriasis-calc');
