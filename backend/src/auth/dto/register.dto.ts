import { ApiProperty } from '@nestjs/swagger';
import { IsEmail, IsNotEmpty, IsOptional, IsString, MinLength, IsEnum } from 'class-validator';
import { Role } from '../../common/enums/role.enum';
export { Role };

export class RegisterDto {
  @ApiProperty({ example: 'DOC-XXXX', description: 'Official verification code provided by Unimed / Admin' })
  @IsString()
  @IsNotEmpty({ message: 'Doctor verification code is required to create an account' })
  code!: string;

  @ApiProperty({ example: '01712345678', required: false })
  @IsString()
  @IsOptional()
  phone?: string;

  @ApiProperty({ example: 'doctor@example.com', required: false })
  @IsEmail()
  @IsOptional()
  email?: string;

  @ApiProperty({ example: 'SecurePassword123!' })
  @IsString()
  @MinLength(6)
  password!: string;

  @ApiProperty({ example: 'Dr. John Doe' })
  @IsString()
  @IsNotEmpty()
  name!: string;

  @ApiProperty({ example: 'Consultant Dermatologist', required: false })
  @IsString()
  @IsOptional()
  specialization?: string;

  @ApiProperty({ example: 'Dhaka Medical College & Hospital', required: false })
  @IsString()
  @IsOptional()
  hospital?: string;

  @ApiProperty({ example: 'MBBS, FCPS (Dermatology)', required: false })
  @IsString()
  @IsOptional()
  degrees?: string;

  @ApiProperty({ example: 'A-12345', required: false })
  @IsString()
  @IsOptional()
  regNumber?: string;

  @ApiProperty({ enum: Role, default: Role.DOCTOR, required: false })
  @IsEnum(Role)
  @IsOptional()
  role?: Role;
}
