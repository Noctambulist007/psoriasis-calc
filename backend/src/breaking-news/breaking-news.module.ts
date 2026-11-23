import { Module } from '@nestjs/common';
import { BreakingNewsService } from './breaking-news.service';
import { BreakingNewsController } from './breaking-news.controller';

@Module({
  controllers: [BreakingNewsController],
  providers: [BreakingNewsService],
  exports: [BreakingNewsService],
})
export class BreakingNewsModule {}
