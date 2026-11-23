import { ApiProperty } from '@nestjs/swagger';
import { IsNotEmpty, IsString, IsOptional, IsObject, IsArray, IsNumber } from 'class-validator';
import { BsaInput } from '../../common/services/bsa-calculator.service';
import { PasiInput } from '../../common/services/pasi-calculator.service';
import { NapsiInput } from '../../common/services/napsi-calculator.service';
import { ComorbidityInput } from '../../common/services/comorbidity-engine.service';

export class CreateAssessmentDto {
  @ApiProperty({ example: 'patient-uuid-here' })
  @IsString()
  @IsNotEmpty()
  patientId!: string;

  @ApiProperty({
    example: { bsaHead: 2, bsaTrunk: 5, bsaArms: 3, bsaLegs: 4 },
    required: false,
  })
  @IsObject()
  @IsOptional()
  bsa?: BsaInput;

  @ApiProperty({
    example: {
      head: { erythema: 2, induration: 1, desquamation: 2, areaScore: 3 },
      trunk: { erythema: 3, induration: 2, desquamation: 3, areaScore: 4 },
      arms: { erythema: 1, induration: 1, desquamation: 1, areaScore: 2 },
      legs: { erythema: 2, induration: 2, desquamation: 2, areaScore: 3 },
    },
    required: false,
  })
  @IsObject()
  @IsOptional()
  pasi?: PasiInput;

  @ApiProperty({
    example: {
      nails: [
        { fingerIndex: 1, quadrants: [{ matrixPitting: true, bedOnycholysis: true }] },
      ],
    },
    required: false,
  })
  @IsObject()
  @IsOptional()
  napsi?: NapsiInput;

  @ApiProperty({
    example: {
      weightKg: 85,
      heightCm: 175,
      waistCircumferenceCm: 95,
      sbp: 135,
      dbp: 85,
    },
    required: false,
  })
  @IsObject()
  @IsOptional()
  comorbidities?: ComorbidityInput;

  @ApiProperty({ example: 'BASELINE', enum: ['BASELINE', 'WEEK_4', 'WEEK_8', 'WEEK_12', 'WEEK_16', 'OTHER'], default: 'BASELINE' })
  @IsString()
  @IsOptional()
  visitType?: string;

  @ApiProperty({ example: '2026-09-17T00:00:00.000Z', required: false })
  @IsOptional()
  visitDate?: string;

  @ApiProperty({ example: 'Moderate (3)', required: false })
  @IsString()
  @IsOptional()
  pgaScore?: string;

  @ApiProperty({ example: 'Regular dotted vessels', required: false })
  @IsString()
  @IsOptional()
  dermoscopicVascular?: string;

  @ApiProperty({ example: 'Silvery-white scales, diffuse distribution', required: false })
  @IsString()
  @IsOptional()
  dermoscopicScale?: string;

  @ApiProperty({ example: 'Dull red erythematous background', required: false })
  @IsString()
  @IsOptional()
  dermoscopicBackground?: string;

  @ApiProperty({ example: 'Hemorrhagic spots (Auspitz sign dermoscopy)', required: false })
  @IsString()
  @IsOptional()
  dermoscopicAdditional?: string;

  @ApiProperty({ example: 'Mild nausea after first dose, resolved spontaneously', required: false })
  @IsString()
  @IsOptional()
  adverseEffects?: string;

  @ApiProperty({ example: 12, description: 'DLQI score from 0 to 30', required: false })
  @IsNumber()
  @IsOptional()
  dlqiScore?: number;

  @ApiProperty({ example: 14.8, description: 'Direct PASI score if entered manually', required: false })
  @IsNumber()
  @IsOptional()
  customPasiScore?: number;

  @ApiProperty({ example: ['https://example.com/lesions/photo1.jpg'], required: false })
  @IsArray()
  @IsOptional()
  imageUrls?: string[];

  @ApiProperty({ example: 'Baseline assessment prior to biologic therapy.', required: false })
  @IsString()
  @IsOptional()
  notes?: string;

  @ApiProperty({ example: 12.5, description: 'Optional baseline PASI score for target comparison', required: false })
  @IsNumber()
  @IsOptional()
  baselinePasi?: number;
}
