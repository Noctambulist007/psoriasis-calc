import { PartialType } from '@nestjs/swagger';
import { CreateScoreImageDto } from './create-score-image.dto';

export class UpdateScoreImageDto extends PartialType(CreateScoreImageDto) {}
