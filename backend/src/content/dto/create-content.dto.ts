import { ApiProperty } from '@nestjs/swagger';
import { IsNotEmpty, IsString, IsOptional, IsBoolean, IsInt } from 'class-validator';

export class CreateContentDto {
  @ApiProperty({ example: 'pasi' })
  @IsString()
  @IsNotEmpty()
  slug!: string;

  @ApiProperty({ example: 'PASI Score Calculation Tutorial' })
  @IsString()
  @IsNotEmpty()
  title!: string;

  @ApiProperty({ example: 'CALCULATOR_TUTORIAL' })
  @IsString()
  @IsNotEmpty()
  category!: string;

  @ApiProperty({ example: '<h1>PASI Tutorial</h1><p>Content goes here...</p>' })
  @IsString()
  @IsNotEmpty()
  htmlContent!: string;

  @ApiProperty({ example: true, required: false })
  @IsBoolean()
  @IsOptional()
  isPublished?: boolean;

  @ApiProperty({ example: 1, required: false })
  @IsInt()
  @IsOptional()
  order?: number;
}
