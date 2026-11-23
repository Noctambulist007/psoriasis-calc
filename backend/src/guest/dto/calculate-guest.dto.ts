import { ApiProperty } from "@nestjs/swagger";
import { IsArray, IsBoolean, IsObject, IsOptional, IsString } from "class-validator";
import { BsaInput } from "../../common/services/bsa-calculator.service";
import { ComorbidityInput } from "../../common/services/comorbidity-engine.service";
import { NapsiInput } from "../../common/services/napsi-calculator.service";
import { PasiInput } from "../../common/services/pasi-calculator.service";

export class CalculateGuestDto {
  @ApiProperty({ example: "guest-session-uuid", required: false })
  @IsString()
  @IsOptional()
  sessionId?: string;

  @ApiProperty({ example: "patient-uuid", required: false, description: "ID of existing patient for follow-up visit" })
  @IsString()
  @IsOptional()
  patientId?: string;

  @ApiProperty({
    example: "BASELINE",
    required: false,
    description: "Visit milestone: BASELINE, WEEK_4, WEEK_8, WEEK_12, WEEK_16, or OTHER",
  })
  @IsString()
  @IsOptional()
  visitType?: string;

  @ApiProperty({
    example: "Plaque Psoriasis",
    required: false,
    description: "Psoriasis clinical category",
  })
  @IsString()
  @IsOptional()
  patientCategory?: string;

  @ApiProperty({
    example: "Scalp & palmoplantar",
    required: false,
    description: "Patient psoriasis subcategory or phenotype",
  })
  @IsString()
  @IsOptional()
  patientSubcategory?: string;

  @ApiProperty({
    example: "Clobetasol propionate (0.05% cream/ointment)",
    required: false,
    description: "Primary prescribed treatment",
  })
  @IsString()
  @IsOptional()
  firstTreatment?: string;

  @ApiProperty({
    example: "308 nm excimer laser/light",
    required: false,
    description: "Secondary prescribed treatment",
  })
  @IsString()
  @IsOptional()
  secondTreatment?: string;

  @ApiProperty({
    example: "John Doe",
    required: false,
    description: "Patient name for PDF report and DB",
  })
  @IsString()
  @IsOptional()
  patientName?: string;

  @ApiProperty({
    example: "Male",
    required: false,
    description: "Patient biological sex",
  })
  @IsString()
  @IsOptional()
  patientGender?: string;

  @ApiProperty({
    example: "+1234567890",
    required: false,
    description: "Patient mobile number / phone ID",
  })
  @IsString()
  @IsOptional()
  patientMobile?: string;

  @ApiProperty({
    example: ["Topical", "Systemic", "Biologic"],
    required: false,
    type: [String],
    description: "Previous psoriasis treatments",
  })
  @IsArray()
  @IsString({ each: true })
  @IsOptional()
  previousTreatments?: string[];

  @ApiProperty({ example: "4 - Severe", required: false })
  @IsString()
  @IsOptional()
  pgaScore?: string;

  @ApiProperty({ example: "Regularly distributed dotted vessels", required: false })
  @IsString()
  @IsOptional()
  dermoscopicVascular?: string;

  @ApiProperty({ example: "Diffuse silvery-white scale", required: false })
  @IsString()
  @IsOptional()
  dermoscopicScale?: string;

  @ApiProperty({ example: "Homogeneous light red background", required: false })
  @IsString()
  @IsOptional()
  dermoscopicBackground?: string;

  @ApiProperty({ example: "Auspitz sign positive", required: false })
  @IsString()
  @IsOptional()
  dermoscopicAdditional?: string;

  @ApiProperty({ example: "None", required: false })
  @IsString()
  @IsOptional()
  adverseEffects?: string;

  @ApiProperty({ example: 12, required: false })
  @IsOptional()
  dlqiScore?: number;

  @ApiProperty({ required: false })
  @IsObject()
  @IsOptional()
  bsa?: BsaInput;

  @ApiProperty({ required: false })
  @IsObject()
  @IsOptional()
  pasi?: PasiInput;

  @ApiProperty({ required: false })
  @IsObject()
  @IsOptional()
  napsi?: NapsiInput;

  @ApiProperty({ required: false })
  @IsObject()
  @IsOptional()
  comorbidities?: ComorbidityInput;

  @ApiProperty({
    example: false,
    required: false,
    description: "If true, returns base64 PDF report",
  })
  @IsBoolean()
  @IsOptional()
  generatePdf?: boolean;

  @ApiProperty({
    example: false,
    required: false,
    description:
      "If true, saves assessment to DB (Patient+Assessment+Report records)",
  })
  @IsBoolean()
  @IsOptional()
  saveToDb?: boolean;
}
