import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { IsString, IsNotEmpty, IsOptional, IsBoolean, IsInt, IsDateString } from 'class-validator';

export class CreateBreakingNewsDto {
  @ApiProperty({ description: 'Title or headline of breaking news' })
  @IsString()
  @IsNotEmpty()
  title: string;

  @ApiPropertyOptional({ description: 'Full content description' })
  @IsString()
  @IsOptional()
  content?: string;

  @ApiPropertyOptional({ description: 'Optional link URL' })
  @IsString()
  @IsOptional()
  linkUrl?: string;

  @ApiPropertyOptional({ description: 'Badge tag (e.g. BREAKING, UPDATE, ALERT)', default: 'BREAKING' })
  @IsString()
  @IsOptional()
  badge?: string;

  @ApiPropertyOptional({ description: 'Priority order (higher comes first)', default: 0 })
  @IsInt()
  @IsOptional()
  priority?: number;

  @ApiPropertyOptional({ description: 'Is news active', default: true })
  @IsBoolean()
  @IsOptional()
  isActive?: boolean;

  @ApiPropertyOptional({ description: 'Publish start date' })
  @IsDateString()
  @IsOptional()
  startDate?: string;

  @ApiPropertyOptional({ description: 'Publish end date' })
  @IsDateString()
  @IsOptional()
  endDate?: string;
}
