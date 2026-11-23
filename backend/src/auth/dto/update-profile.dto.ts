import { ApiProperty } from '@nestjs/swagger';
import { IsEmail, IsOptional, IsString } from 'class-validator';

export class UpdateProfileDto {
  @ApiProperty({ example: 'Dr. John Doe', required: false })
  @IsString()
  @IsOptional()
  name?: string;

  @ApiProperty({ example: '01712345678', required: false })
  @IsString()
  @IsOptional()
  phone?: string;

  @ApiProperty({ example: 'doctor@example.com', required: false })
  @IsEmail()
  @IsOptional()
  email?: string;

  @ApiProperty({ example: 'Consultant Dermatologist', required: false })
  @IsString()
  @IsOptional()
  specialization?: string;

  @ApiProperty({ example: 'Dhaka Medical College Hospital', required: false })
  @IsString()
  @IsOptional()
  hospital?: string;

  @ApiProperty({ example: 'MBBS, FCPS, MD', required: false })
  @IsString()
  @IsOptional()
  degrees?: string;

  @ApiProperty({ example: 'BMDC-A-12345', required: false })
  @IsString()
  @IsOptional()
  regNumber?: string;

  @ApiProperty({ example: 'Specialist in chronic plaque psoriasis management.', required: false })
  @IsString()
  @IsOptional()
  bio?: string;

  @ApiProperty({ example: 'Sat-Thu: 5 PM - 9 PM', required: false })
  @IsString()
  @IsOptional()
  consultationHours?: string;

  @ApiProperty({ example: 'https://example.com/avatar.jpg', required: false })
  @IsString()
  @IsOptional()
  avatarUrl?: string;
}
