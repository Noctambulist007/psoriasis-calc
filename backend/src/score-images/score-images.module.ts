import { Module } from '@nestjs/common';
import { ScoreImagesService } from './score-images.service';
import { ScoreImagesController } from './score-images.controller';

@Module({
  controllers: [ScoreImagesController],
  providers: [ScoreImagesService],
  exports: [ScoreImagesService],
})
export class ScoreImagesModule {}
