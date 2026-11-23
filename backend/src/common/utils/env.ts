import * as path from 'path';
import * as fs from 'fs';
import * as dotenv from 'dotenv';

/**
 * Automatically detects whether the application is running in production or local development.
 *
 * Checks in order:
 * 1. npm lifecycle event ('dev', 'start:dev', 'start:debug', 'test') -> Always Local
 * 2. NODE_ENV explicitly set to 'development', 'dev', 'local', or 'test' -> Always Local
 * 3. macOS environment (darwin) and FORCE_PROD not set -> Always Local (developer workstation)
 * 4. NODE_ENV set to 'production' -> Production
 * 5. Default fallback -> Local (safe default to prevent accidental production mutations)
 */
export function isProductionEnv(): boolean {
  const lifecycle = process.env.npm_lifecycle_event;
  if (lifecycle && ['dev', 'start:dev', 'start:debug', 'test', 'test:watch'].includes(lifecycle)) {
    return false;
  }

  const nodeEnv = (process.env.NODE_ENV || '').toLowerCase().trim();
  if (['development', 'dev', 'local', 'test'].includes(nodeEnv)) {
    return false;
  }

  // Safety guard: macOS is always a developer's local machine unless explicitly forced
  if (process.platform === 'darwin' && process.env.FORCE_PROD !== 'true') {
    return false;
  }

  return nodeEnv === 'production';
}

/**
 * Returns the environment file paths in order of priority based on the active environment.
 */
export function getEnvFilePaths(): string[] {
  const isProd = isProductionEnv();
  const root = process.cwd();

  const candidates = isProd
    ? ['.env.production.local', '.env.production', '.env']
    : ['.env.development.local', '.env.development', '.env.local', '.env'];

  return candidates.map((file) => path.resolve(root, file)).filter((p) => fs.existsSync(p));
}

/**
 * Loads environment files into process.env if called outside NestJS (e.g. seeds, migrations, CLI).
 */
export function loadEnvironment(): void {
  const filePaths = getEnvFilePaths();
  for (const filePath of filePaths) {
    try {
      dotenv.config({ path: filePath });
    } catch {
      // ignore read errors
    }
  }
}

/**
 * Automatically resolves the database URL:
 * - If running in production -> uses DATABASE_URL_PROD || DATABASE_URL_PRODUCTION || DATABASE_URL
 * - If running locally -> uses DATABASE_URL_LOCAL || DATABASE_URL_DEV || DATABASE_URL
 */
export function resolveDatabaseUrl(env: Record<string, string | undefined> = process.env): string {
  const isProd = isProductionEnv();

  const url = isProd
    ? env.DATABASE_URL_PROD || env.DATABASE_URL_PRODUCTION || env.DATABASE_URL
    : env.DATABASE_URL_LOCAL || env.DATABASE_URL_DEV || env.DATABASE_URL;

  if (!url) {
    throw new Error(
      `Database URL could not be resolved for ${isProd ? 'PRODUCTION' : 'LOCAL'} environment. Check your .env configuration.`,
    );
  }

  return url;
}
