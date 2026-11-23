import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { IsString, IsNotEmpty, IsOptional, IsBoolean, IsInt, IsDateString } from 'class-validator';

export class CreatePromoDto {
  @ApiProperty({ description: 'Promo banner title', example: 'Psoriasis Clinical Campaign' })
  @IsString()
  @IsNotEmpty()
  title: string;

  @ApiPropertyOptional({ description: 'Promo subtitle / description text' })
  @IsString()
  @IsOptional()
  subtitle?: string;

  @ApiProperty({ description: 'Banner image URL or uploaded file path', example: '/res/assets/uploads/banner.jpg' })
  @IsString()
  @IsNotEmpty()
  imageUrl: string;

  @ApiPropertyOptional({ description: 'Target destination click link URL' })
  @IsString()
  @IsOptional()
  linkUrl?: string;

  @ApiPropertyOptional({ description: 'Display position placement', example: 'HERO', default: 'HERO' })
  @IsString()
  @IsOptional()
  position?: string;

  @ApiPropertyOptional({ description: 'Active status visibility', default: true })
  @IsBoolean()
  @IsOptional()
  isActive?: boolean;

  @ApiPropertyOptional({ description: 'Sort display order priority', default: 0 })
  @IsInt()
  @IsOptional()
  order?: number;

  @ApiPropertyOptional({ description: 'Campaign start date timestamp' })
  @IsDateString()
  @IsOptional()
  startDate?: string;

  @ApiPropertyOptional({ description: 'Campaign end date timestamp' })
  @IsDateString()
  @IsOptional()
  endDate?: string;
}
