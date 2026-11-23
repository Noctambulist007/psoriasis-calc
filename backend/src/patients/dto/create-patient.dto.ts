import { ApiProperty } from '@nestjs/swagger';
import { IsNotEmpty, IsString, IsOptional, IsEnum, IsDateString, IsArray } from 'class-validator';
export enum Gender {
  MALE = 'MALE',
  FEMALE = 'FEMALE',
  OTHER = 'OTHER',
}

export class CreatePatientDto {
  @ApiProperty({ example: 'John Smith' })
  @IsString()
  @IsNotEmpty()
  name!: string;

  @ApiProperty({ example: '+1234567890', required: false })
  @IsString()
  @IsOptional()
  mobileNumber?: string;

  @ApiProperty({ example: '1985-05-15', required: false })
  @IsDateString()
  @IsOptional()
  dateOfBirth?: string;

  @ApiProperty({ enum: Gender, required: false })
  @IsEnum(Gender)
  @IsOptional()
  gender?: Gender;

  @ApiProperty({ example: 'https://example.com/photos/patient1.jpg', required: false })
  @IsString()
  @IsOptional()
  photoUrl?: string;

  @ApiProperty({ example: 'Patient has history of plaque psoriasis.', required: false })
  @IsString()
  @IsOptional()
  notes?: string;

  @ApiProperty({ example: 'Plaque Psoriasis', required: false })
  @IsString()
  @IsOptional()
  category?: string;

  @ApiProperty({ example: 'Scalp & Palmoplantar', required: false })
  @IsString()
  @IsOptional()
  subcategory?: string;

  @ApiProperty({ example: 'Topical Betamethasone + Calcipotriol BD', required: false })
  @IsString()
  @IsOptional()
  firstTreatment?: string;

  @ApiProperty({ example: 'Methotrexate 15mg weekly + Folic acid', required: false })
  @IsString()
  @IsOptional()
  secondTreatment?: string;

  @ApiProperty({
    example: ['Secukinumab 300mg s/c', 'Phototherapy (NB-UVB) 3x/week'],
    required: false,
    description: 'More / additional treatments',
  })
  @IsOptional()
  additionalTreatments?: any;

  @ApiProperty({
    example: ['Topical', 'Systemic', 'Biologic', 'Phototherapy'],
    required: false,
    type: [String],
    description: 'Previous psoriasis treatments (Topical, Systemic, Biologic, Phototherapy, Other/Supportive)',
  })
  @IsArray()
  @IsString({ each: true })
  @IsOptional()
  previousTreatments?: string[];

  @ApiProperty({ example: 'user-uuid', required: false, description: 'Optional doctor ID to assign patient to' })
  @IsString()
  @IsOptional()
  doctorId?: string;
}
