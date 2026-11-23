import { IsString, IsNotEmpty, IsInt, Min, Max, IsOptional } from 'class-validator';
import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';

export class CreateScoreImageDto {
  @ApiProperty({ description: 'Title of the score reference image', example: 'Erythema Grade 1 (Mild)' })
  @IsString()
  @IsNotEmpty()
  title: string;

  @ApiProperty({ description: 'Category of the image (ERYTHEMA, SCALING, THICKNESS, NAIL, SELECTED_NAIL, OTHER)', example: 'ERYTHEMA' })
  @IsString()
  @IsNotEmpty()
  category: string;

  @ApiProperty({ description: 'Severity grade 0–4, or finger number 1–5 for FINGER images', example: 1 })
  @IsInt()
  @Min(0)
  @Max(10)
  score: number;

  @ApiProperty({ description: 'Image path or URL', example: '/res/assets/erythema/erythema1.jpg' })
  @IsString()
  @IsNotEmpty()
  imageUrl: string;

  @ApiPropertyOptional({ description: 'Description of clinical signs', example: 'Mild pinkish erythema / redness' })
  @IsString()
  @IsOptional()
  description?: string;
}
