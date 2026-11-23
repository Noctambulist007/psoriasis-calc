import {
  Controller,
  Get,
  Post,
  Body,
  Param,
  Delete,
  UseGuards,
  Query,
} from '@nestjs/common';
import { ApiTags, ApiOperation, ApiResponse, ApiBearerAuth, ApiQuery } from '@nestjs/swagger';
import { AssessmentsService } from './assessments.service';
import { CreateAssessmentDto } from './dto/create-assessment.dto';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { CurrentUser } from '../auth/decorators/current-user.decorator';

@ApiTags('Assessments')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard)
@Controller('assessments')
export class AssessmentsController {
  constructor(private readonly assessmentsService: AssessmentsService) {}

  @Post()
  @ApiOperation({ summary: 'Create full assessment (BSA + PASI + NAPSI + Comorbidities)' })
  @ApiResponse({ status: 201, description: 'Assessment created & scores calculated' })
  async create(@CurrentUser() user: any, @Body() dto: CreateAssessmentDto) {
    return this.assessmentsService.create(user.id, dto, user.role);
  }

  @Get()
  @ApiOperation({ summary: 'Get assessments list' })
  @ApiQuery({ name: 'patientId', required: false, type: String })
  async findAll(
    @CurrentUser() user: any,
    @Query('patientId') patientId?: string,
  ) {
    return this.assessmentsService.findAll(user.id, patientId, user.role);
  }

  @Get(':id')
  @ApiOperation({ summary: 'Get details of a specific assessment' })
  async findOne(@CurrentUser() user: any, @Param('id') id: string) {
    return this.assessmentsService.findOne(user.id, id, user.role);
  }

  @Delete(':id')
  @ApiOperation({ summary: 'Delete assessment record' })
  async remove(@CurrentUser() user: any, @Param('id') id: string) {
    return this.assessmentsService.remove(user.id, id, user.role);
  }
}
