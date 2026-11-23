import { DataSourceOptions } from 'typeorm';
import { ALL_ENTITIES } from './entities';
import { TimestampsSubscriber } from './timestamps.subscriber';
import { Baseline1761500000000 } from './migrations/1761500000000-Baseline';
import { isProductionEnv, loadEnvironment, resolveDatabaseUrl } from '../common/utils/env';

type Env = Record<string, string | undefined>;

/** Parses mysql://user:pass@host:port/db?params (Prisma-style URL, query params ignored). */
function parseDatabaseUrl(raw: string) {
  const url = new URL(raw);
  return {
    host: url.hostname || '127.0.0.1',
    port: url.port ? parseInt(url.port, 10) : 3306,
    username: decodeURIComponent(url.username),
    password: decodeURIComponent(url.password),
    database: decodeURIComponent(url.pathname.replace(/^\//, '')),
  };
}

export function buildDataSourceOptions(env: Env = process.env): DataSourceOptions {
  loadEnvironment();
  const url = resolveDatabaseUrl(env);
  const parsed = parseDatabaseUrl(url);
  const isProd = isProductionEnv();
  console.log(`[Database] Auto-selected environment: ${isProd ? 'PRODUCTION' : 'LOCAL'} (DB: ${parsed.database}, User: ${parsed.username}, Host: ${parsed.host}:${parsed.port})`);


  // Small fixed pool: shared hosting (CloudLinux LVE) limits processes/connections per account.
  const poolSize = Math.max(1, parseInt(env.DB_POOL_SIZE || '5', 10) || 5);

  return {
    type: 'mysql',
    ...parseDatabaseUrl(url),
    charset: 'utf8mb4_unicode_ci',
    timezone: 'Z', // Prisma stored all DateTime values as UTC
    entities: ALL_ENTITIES,
    subscribers: [TimestampsSubscriber],
    migrations: [Baseline1761500000000],
    migrationsTableName: 'typeorm_migrations',
    migrationsRun: env.DB_MIGRATIONS_RUN !== 'false',
    synchronize: false,
    logging: env.DB_LOGGING === 'true' ? ['query', 'error'] : ['error'],
    maxQueryExecutionTime: 2000,
    poolSize,
    extra: {
      connectionLimit: poolSize,
      maxIdle: Math.min(2, poolSize),
      idleTimeout: 60_000,
      queueLimit: 200,
      enableKeepAlive: true,
      connectTimeout: 10_000,
      // Return JSON columns as strings; TypeORM parses them (avoids double-parse on scalar JSON).
      jsonStrings: true,
    },
  };
}
