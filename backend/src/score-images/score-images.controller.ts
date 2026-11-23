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
import { ScoreImagesService } from './score-images.service';
import { CreateScoreImageDto } from './dto/create-score-image.dto';
import { UpdateScoreImageDto } from './dto/update-score-image.dto';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { RolesGuard } from '../auth/guards/roles.guard';
import { Roles } from '../auth/decorators/roles.decorator';
import { Role } from '../common/enums/role.enum';

@ApiTags('Scoring Reference Assets')
@Controller('score-images')
export class ScoreImagesController {
  constructor(private readonly scoreImagesService: ScoreImagesService) {}

  @Get()
  @ApiOperation({ summary: 'Get all scoring reference images (Optionally filter by category)' })
  @ApiQuery({ name: 'category', required: false, type: String })
  async findAll(@Query('category') category?: string) {
    return this.scoreImagesService.findAll(category);
  }

  @Get(':id')
  @ApiOperation({ summary: 'Get single score image reference by ID' })
  async findOne(@Param('id') id: string) {
    return this.scoreImagesService.findOne(id);
  }

  @Post()
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ADMIN)
  @ApiOperation({ summary: 'Create new score reference image record (Admin)' })
  async create(@Body() dto: CreateScoreImageDto) {
    return this.scoreImagesService.create(dto);
  }

  @Post('upload')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ADMIN)
  @UseInterceptors(FileInterceptor('file', imageUploadOptions()))
  @ApiOperation({ summary: 'Upload a scoring asset image file to server (Admin)' })
  @ApiConsumes('multipart/form-data')
  async uploadFile(@UploadedFile() file: any) {
    if (!file) {
      throw new BadRequestException('Image file is required');
    }
    const imageUrl = `/res/assets/uploads/${file.filename}`;
    return { imageUrl, filename: file.filename, size: file.size };
  }

  @Patch(':id')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ADMIN)
  @ApiOperation({ summary: 'Update score reference image record (Admin)' })
  async update(@Param('id') id: string, @Body() dto: UpdateScoreImageDto) {
    return this.scoreImagesService.update(id, dto);
  }

  @Delete(':id')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ADMIN)
  @ApiOperation({ summary: 'Delete score reference image record (Admin)' })
  async remove(@Param('id') id: string) {
    return this.scoreImagesService.remove(id);
  }
}
