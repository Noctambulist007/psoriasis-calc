import { Controller, Get, Post, Body, Param, UseGuards } from '@nestjs/common';
import { ApiTags, ApiOperation, ApiResponse, ApiBearerAuth, ApiBody } from '@nestjs/swagger';
import { Role } from '../common/enums/role.enum';
import { AdminService } from './admin.service';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { RolesGuard } from '../auth/guards/roles.guard';
import { Roles } from '../auth/decorators/roles.decorator';

@ApiTags('Admin')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard, RolesGuard)
@Roles(Role.ADMIN)
@Controller('admin')
export class AdminController {
  constructor(private readonly adminService: AdminService) {}

  @Get('dashboard')
  @ApiOperation({ summary: 'Get administrative dashboard usage statistics' })
  @ApiResponse({ status: 200, description: 'Dashboard stats and metrics' })
  async getDashboard() {
    return this.adminService.getDashboardStats();
  }

  @Get('doctors/:id')
  @ApiOperation({ summary: 'Get detailed clinical profile, patients, assessments, and stats for a specific doctor' })
  @ApiResponse({ status: 200, description: 'Doctor detailed profile with structured patient list and statistics' })
  async getDoctorDetails(@Param('id') id: string) {
    return this.adminService.getDoctorDetails(id);
  }

  @Get('doctor-codes')
  @ApiOperation({ summary: 'List all doctor verification codes with claimed status' })
  @ApiResponse({ status: 200, description: 'List of doctor verification codes' })
  async getDoctorCodes() {
    return this.adminService.getDoctorCodes();
  }

  @Post('doctor-codes')
  @ApiOperation({ summary: 'Create or bulk-upload doctor verification codes' })
  @ApiBody({
    schema: {
      type: 'object',
      properties: {
        codes: { type: 'array', items: { type: 'string' }, example: ['DOC-5501', 'DOC-5502'] },
        notes: { type: 'string', example: 'Batch issued for dermatology conference' },
      },
      required: ['codes'],
    },
  })
  @ApiResponse({ status: 201, description: 'Doctor verification codes created' })
  async createDoctorCodes(
    @Body('codes') codes: string[],
    @Body('notes') notes?: string,
  ) {
    return this.adminService.createDoctorCodes(codes || [], notes);
  }
}
