import { Module } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';
import { APP_GUARD } from '@nestjs/core';
import { ThrottlerGuard, ThrottlerModule } from '@nestjs/throttler';
import { DatabaseModule } from './database/database.module';
import { CommonModule } from './common/common.module';
import { AuthModule } from './auth/auth.module';
import { PatientsModule } from './patients/patients.module';
import { AssessmentsModule } from './assessments/assessments.module';
import { ReportsModule } from './reports/reports.module';
import { GuestModule } from './guest/guest.module';
import { AdminModule } from './admin/admin.module';
import { ContentModule } from './content/content.module';
import { ScoreImagesModule } from './score-images/score-images.module';
import { ComorbiditiesModule } from './comorbidities/comorbidities.module';
import { PromoModule } from './promo/promo.module';
import { BreakingNewsModule } from './breaking-news/breaking-news.module';
import { AppConfigModule } from './app-config/app-config.module';

import { getEnvFilePaths } from './common/utils/env';

@Module({
  imports: [
    ConfigModule.forRoot({
      isGlobal: true,
      cache: true,
      envFilePath: getEnvFilePaths(),
    }),
    // Per-IP request budget; individual routes (login, calculate, ...) set tighter limits.
    ThrottlerModule.forRoot([{ name: 'default', ttl: 60_000, limit: 300 }]),
    DatabaseModule,
    CommonModule,
    AuthModule,
    PatientsModule,
    AssessmentsModule,
    ReportsModule,
    GuestModule,
    AdminModule,
    ContentModule,
    ScoreImagesModule,
    ComorbiditiesModule,
    PromoModule,
    BreakingNewsModule,
    AppConfigModule,
  ],
  providers: [{ provide: APP_GUARD, useClass: ThrottlerGuard }],
})
export class AppModule {}
