import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { IsBoolean, IsInt, IsNotEmpty, IsOptional, IsString } from 'class-validator';

export class UpdateAppVersionDto {
  @ApiPropertyOptional({ example: 'android', description: 'Platform (android or ios)' })
  @IsOptional()
  @IsString()
  platform?: string;

  @ApiPropertyOptional({ example: '1.0.1', description: 'Latest released version string' })
  @IsOptional()
  @IsString()
  latestVersion?: string;

  @ApiPropertyOptional({ example: 2, description: 'Latest build number' })
  @IsOptional()
  @IsInt()
  latestBuildNumber?: number;

  @ApiPropertyOptional({ example: '1.0.0', description: 'Minimum required version string' })
  @IsOptional()
  @IsString()
  minRequiredVersion?: string;

  @ApiPropertyOptional({ example: 2, description: 'Minimum required build number (forces update if installed build is lower)' })
  @IsOptional()
  @IsInt()
  minRequiredBuildNumber?: number;

  @ApiPropertyOptional({ example: true, description: 'Whether to force update regardless of version if not on latest' })
  @IsOptional()
  @IsBoolean()
  forceUpdate?: boolean;

  @ApiPropertyOptional({ example: 'https://play.google.com/store/apps/details?id=com.unimedunihealth.paceasy', description: 'Store download URL' })
  @IsOptional()
  @IsString()
  updateUrl?: string;

  @ApiPropertyOptional({ example: 'App Update Required', description: 'Title of force update dialog' })
  @IsOptional()
  @IsString()
  title?: string;

  @ApiPropertyOptional({ example: 'A new version of PAC Easy is available. Please update to continue using the application.', description: 'Message displayed to user' })
  @IsOptional()
  @IsString()
  message?: string;

  @ApiPropertyOptional({ example: 'Bug fixes, security updates, and performance enhancements.', description: 'Release notes / changelog' })
  @IsOptional()
  @IsString()
  releaseNotes?: string;
}
