import { ApiProperty } from '@nestjs/swagger';
import { IsOptional, IsObject } from 'class-validator';

export class GuestStartDto {
  @ApiProperty({ example: { platform: 'Android', version: '14' }, required: false })
  @IsObject()
  @IsOptional()
  deviceInfo?: Record<string, any>;

  @ApiProperty({ example: { latitude: 40.4168, longitude: -3.7038 }, required: false })
  @IsObject()
  @IsOptional()
  geoLocation?: Record<string, any>;
}
