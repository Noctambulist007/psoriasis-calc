import {
  Controller,
  Get,
  Post,
  Body,
  Patch,
  Param,
  Delete,
  UseGuards,
  Query,
} from '@nestjs/common';
import { ApiTags, ApiOperation, ApiResponse, ApiBearerAuth, ApiQuery } from '@nestjs/swagger';
import { PatientsService } from './patients.service';
import { CreatePatientDto } from './dto/create-patient.dto';
import { UpdatePatientDto } from './dto/update-patient.dto';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { CurrentUser } from '../auth/decorators/current-user.decorator';

@ApiTags('Patients')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard)
@Controller('patients')
export class PatientsController {
  constructor(private readonly patientsService: PatientsService) {}

  @Post()
  @ApiOperation({ summary: 'Create a new patient' })
  @ApiResponse({ status: 201, description: 'Patient created successfully' })
  async create(@CurrentUser() user: any, @Body() dto: CreatePatientDto) {
    return this.patientsService.create(user.id, dto, user.role);
  }

  @Get()
  @ApiOperation({ summary: 'Get list of patients' })
  @ApiQuery({ name: 'search', required: false, type: String })
  @ApiQuery({ name: 'doctorId', required: false, type: String })
  async findAll(
    @CurrentUser() user: any,
    @Query('search') search?: string,
    @Query('doctorId') doctorId?: string,
  ) {
    return this.patientsService.findAll(user.id, search, user.role, doctorId);
  }

  @Get('treatment-protocol')
  @ApiOperation({ summary: 'Get standardized psoriasis treatment protocol catalog' })
  async getTreatmentProtocol() {
    return this.patientsService.getTreatmentProtocol();
  }

  @Get(':id/matrix')
  @ApiOperation({ summary: 'Get longitudinal 16-week milestone report matrix' })
  async getMatrix(@CurrentUser() user: any, @Param('id') id: string) {
    return this.patientsService.getLongitudinalMatrix(user.id, id, user.role);
  }

  @Get(':id')
  @ApiOperation({ summary: 'Get details of a specific patient' })
  async findOne(@CurrentUser() user: any, @Param('id') id: string) {
    return this.patientsService.findOne(user.id, id, user.role);
  }

  @Patch(':id')
  @ApiOperation({ summary: 'Update patient information' })
  async update(
    @CurrentUser() user: any,
    @Param('id') id: string,
    @Body() dto: UpdatePatientDto,
  ) {
    return this.patientsService.update(user.id, id, dto, user.role);
  }

  @Delete(':id')
  @ApiOperation({ summary: 'Delete patient record' })
  async remove(@CurrentUser() user: any, @Param('id') id: string) {
    return this.patientsService.remove(user.id, id, user.role);
  }

  @Get(':id/assessments')
  @ApiOperation({ summary: 'Get all assessments for a patient' })
  async getAssessments(@CurrentUser() user: any, @Param('id') id: string) {
    return this.patientsService.getAssessments(user.id, id, user.role);
  }
}
