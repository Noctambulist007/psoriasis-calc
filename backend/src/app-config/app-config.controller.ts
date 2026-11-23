import {
  Controller,
  Get,
  Post,
  Body,
  Query,
  UseGuards,
} from '@nestjs/common';
import { ApiTags, ApiOperation, ApiResponse, ApiBearerAuth, ApiQuery } from '@nestjs/swagger';
import { AppConfigService } from './app-config.service';
import { UpdateAppVersionDto } from './dto/update-app-version.dto';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { RolesGuard } from '../auth/guards/roles.guard';
import { Roles } from '../auth/decorators/roles.decorator';
import { Role } from '../common/enums/role.enum';

@ApiTags('App Config & Versioning')
@Controller('app-config')
export class AppConfigController {
  constructor(private readonly appConfigService: AppConfigService) {}

  @Get('version')
  @ApiOperation({ summary: 'Check minimum required and latest version policy for app (Public)' })
  @ApiQuery({ name: 'platform', required: false, type: String, example: 'android' })
  @ApiResponse({ status: 200, description: 'Current version configuration and update rules' })
  async getVersionConfig(@Query('platform') platform?: string) {
    return this.appConfigService.getVersionConfig(platform || 'android');
  }

  @Post('version')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ADMIN)
  @ApiOperation({ summary: 'Set or update app version requirement policy (Admin / Dev)' })
  @ApiResponse({ status: 200, description: 'Updated version configuration' })
  async updateVersionConfig(@Body() dto: UpdateAppVersionDto) {
    return this.appConfigService.updateVersionConfig(dto);
  }
}
