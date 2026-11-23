import { ApiProperty } from '@nestjs/swagger';
import { IsNotEmpty, IsString } from 'class-validator';

export class GenerateReportDto {
  @ApiProperty({ example: 'assessment-uuid-here' })
  @IsString()
  @IsNotEmpty()
  assessmentId!: string;
}
