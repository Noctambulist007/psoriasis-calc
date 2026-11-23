import {
  Controller,
  Get,
  Post,
  Patch,
  Delete,
  Body,
  Param,
  Query,
  UseGuards,
  UseInterceptors,
  UploadedFile,
  BadRequestException,
} from '@nestjs/common';
import { FileInterceptor } from '@nestjs/platform-express';
import { ApiTags, ApiOperation, ApiBearerAuth, ApiQuery, ApiConsumes } from '@nestjs/swagger';
import { imageUploadOptions } from '../common/utils/image-upload';
import { PromoService } from './promo.service';
import { CreatePromoDto } from './dto/create-promo.dto';
import { UpdatePromoDto } from './dto/update-promo.dto';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { RolesGuard } from '../auth/guards/roles.guard';
import { Roles } from '../auth/decorators/roles.decorator';
import { Role } from '../common/enums/role.enum';

@ApiTags('Promo Banners')
@Controller('promo')
export class PromoController {
  constructor(private readonly promoService: PromoService) {}

  @Get()
  @ApiOperation({ summary: 'Get all promotional banners (Public)' })
  @ApiQuery({ name: 'position', required: false, type: String })
  @ApiQuery({ name: 'activeOnly', required: false, type: Boolean })
  async findAll(
    @Query('position') position?: string,
    @Query('activeOnly') activeOnly?: boolean,
  ) {
    return this.promoService.findAll(position, activeOnly);
  }

  @Get(':id')
  @ApiOperation({ summary: 'Get single promo banner details by ID' })
  async findOne(@Param('id') id: string) {
    return this.promoService.findOne(id);
  }

  @Post()
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ADMIN)
  @ApiOperation({ summary: 'Create new promo banner record (Admin)' })
  async create(@Body() dto: CreatePromoDto) {
    return this.promoService.create(dto);
  }

  @Post('upload')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ADMIN)
  @UseInterceptors(FileInterceptor('file', imageUploadOptions('promo_')))
  @ApiOperation({ summary: 'Upload promo image file to server (Admin)' })
  @ApiConsumes('multipart/form-data')
  async uploadFile(@UploadedFile() file: any) {
    if (!file) {
      throw new BadRequestException('Banner image file is required');
    }
    const imageUrl = `/res/assets/uploads/${file.filename}`;
    return { imageUrl, filename: file.filename, size: file.size };
  }

  @Patch(':id')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ADMIN)
  @ApiOperation({ summary: 'Update promo banner record (Admin)' })
  async update(@Param('id') id: string, @Body() dto: UpdatePromoDto) {
    return this.promoService.update(id, dto);
  }

  @Delete(':id')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ADMIN)
  @ApiOperation({ summary: 'Delete promo banner (Admin)' })
  async remove(@Param('id') id: string) {
    return this.promoService.remove(id);
  }
}
