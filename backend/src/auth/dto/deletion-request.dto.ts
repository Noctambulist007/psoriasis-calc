import { IsNotEmpty, IsOptional, IsString } from 'class-validator';
import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';

export class DeletionRequestDto {
  @ApiProperty({ description: 'Primary registered doctor phone number', example: '+8801700000000' })
  @IsString()
  @IsNotEmpty()
  phone: string;

  @ApiProperty({ description: 'Doctor / User full name', example: 'Dr. John Doe' })
  @IsString()
  @IsNotEmpty()
  name: string;

  @ApiPropertyOptional({ description: 'Registered email address if applicable', example: 'doctor@clinic.com' })
  @IsOptional()
  @IsString()
  email?: string;

  @ApiPropertyOptional({ description: 'Medical registration or license number', example: 'BMDC-A-12345' })
  @IsOptional()
  @IsString()
  regNumber?: string;

  @ApiPropertyOptional({ description: 'Reason for deletion request', example: 'No longer using the application' })
  @IsOptional()
  @IsString()
  reason?: string;

  @ApiPropertyOptional({ description: 'Additional comments or verification notes' })
  @IsOptional()
  @IsString()
  notes?: string;

  @ApiPropertyOptional({ description: 'Client-generated tracking reference ID', example: 'DEL-202609-XYZ' })
  @IsOptional()
  @IsString()
  requestId?: string;
}
