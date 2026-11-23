import {
  Controller,
  Post,
  Get,
  Body,
  Param,
  UseGuards,
  Res,
} from '@nestjs/common';
import { Response } from 'express';
import { ApiTags, ApiOperation, ApiResponse, ApiBearerAuth } from '@nestjs/swagger';
import { ReportsService } from './reports.service';
import { GenerateReportDto } from './dto/generate-report.dto';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { CurrentUser } from '../auth/decorators/current-user.decorator';

@ApiTags('Reports')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard)
@Controller('reports')
export class ReportsController {
  constructor(private readonly reportsService: ReportsService) {}

  @Get()
  @ApiOperation({ summary: 'Get all generated PDF reports' })
  @ApiResponse({ status: 200, description: 'List of reports' })
  async findAll(@CurrentUser() user: any) {
    return this.reportsService.findAll(user.id, user.role);
  }

  @Post('generate')
  @ApiOperation({ summary: 'Generate PDF report for an assessment' })
  @ApiResponse({ status: 201, description: 'Report generated successfully with base64 PDF' })
  async generateReport(@CurrentUser() user: any, @Body() dto: GenerateReportDto) {
    return this.reportsService.generateReport(user.id, dto, user.role);
  }

  @Get('patient/:patientId/download')
  @ApiOperation({ summary: 'Download 16-week milestone longitudinal PDF report' })
  async downloadPatientLongitudinalReport(
    @CurrentUser() user: any,
    @Param('patientId') patientId: string,
    @Res() res: Response,
  ) {
    const pdfBuffer = await this.reportsService.getPatientLongitudinalPdf(user.id, patientId, user.role);
    sendPdf(res, pdfBuffer, 'psoriasis_longitudinal_report.pdf');
  }

  @Get(':id/download')
  @ApiOperation({ summary: 'Download PDF report file' })
  async downloadReport(
    @CurrentUser() user: any,
    @Param('id') id: string,
    @Res() res: Response,
  ) {
    const pdfBuffer = await this.reportsService.getReportPdfBuffer(user.id, id, user.role);
    sendPdf(res, pdfBuffer, 'psoriasis_assessment_report.pdf');
  }
}

// Headers are set only once the PDF exists, so error responses stay JSON.
function sendPdf(res: Response, pdf: Uint8Array, filename: string) {
  res.setHeader('Content-Type', 'application/pdf');
  res.setHeader('Content-Disposition', `attachment; filename="${filename}"`);
  res.setHeader('Content-Length', pdf.byteLength);
  res.end(Buffer.from(pdf.buffer, pdf.byteOffset, pdf.byteLength));
}
