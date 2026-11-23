import { Global, Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { ConfigService } from '@nestjs/config';
import { buildDataSourceOptions } from './data-source';
import { ALL_ENTITIES } from './entities';

@Global()
@Module({
  imports: [
    TypeOrmModule.forRootAsync({
      inject: [ConfigService],
      useFactory: (config: ConfigService) => ({
        ...buildDataSourceOptions({
          DATABASE_URL: config.get<string>('DATABASE_URL'),
          DATABASE_URL_LOCAL: config.get<string>('DATABASE_URL_LOCAL'),
          DATABASE_URL_PROD: config.get<string>('DATABASE_URL_PROD'),
          DATABASE_URL_PRODUCTION: config.get<string>('DATABASE_URL_PRODUCTION'),
          DATABASE_URL_DEV: config.get<string>('DATABASE_URL_DEV'),
          DB_POOL_SIZE: config.get<string>('DB_POOL_SIZE'),
          DB_MIGRATIONS_RUN: config.get<string>('DB_MIGRATIONS_RUN'),
          DB_LOGGING: config.get<string>('DB_LOGGING'),
        }),
        // Fail fast instead of Nest's default 9 retries x 3s busy loop on a dead DB.
        retryAttempts: 3,
        retryDelay: 3000,
      }),
    }),
    TypeOrmModule.forFeature(ALL_ENTITIES),
  ],
  exports: [TypeOrmModule],
})
export class DatabaseModule {}
