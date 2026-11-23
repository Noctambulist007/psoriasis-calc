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
} from '@nestjs/common';
import { ApiTags, ApiOperation, ApiBearerAuth, ApiQuery } from '@nestjs/swagger';
import { BreakingNewsService } from './breaking-news.service';
import { CreateBreakingNewsDto } from './dto/create-breaking-news.dto';
import { UpdateBreakingNewsDto } from './dto/update-breaking-news.dto';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { RolesGuard } from '../auth/guards/roles.guard';
import { Roles } from '../auth/decorators/roles.decorator';
import { Role } from '../common/enums/role.enum';

@ApiTags('Breaking News')
@Controller('breaking-news')
export class BreakingNewsController {
  constructor(private readonly breakingNewsService: BreakingNewsService) {}

  @Get()
  @ApiOperation({ summary: 'Get all breaking news items (Public)' })
  @ApiQuery({ name: 'activeOnly', required: false, type: Boolean })
  async findAll(@Query('activeOnly') activeOnly?: boolean) {
    const isOnlyActive = activeOnly !== undefined ? String(activeOnly) === 'true' : false;
    return this.breakingNewsService.findAll(isOnlyActive);
  }

  @Get(':id')
  @ApiOperation({ summary: 'Get single breaking news item details by ID' })
  async findOne(@Param('id') id: string) {
    return this.breakingNewsService.findOne(id);
  }

  @Post()
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ADMIN)
  @ApiOperation({ summary: 'Create new breaking news item (Admin)' })
  async create(@Body() dto: CreateBreakingNewsDto) {
    return this.breakingNewsService.create(dto);
  }

  @Patch(':id')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ADMIN)
  @ApiOperation({ summary: 'Update breaking news item (Admin)' })
  async update(@Param('id') id: string, @Body() dto: UpdateBreakingNewsDto) {
    return this.breakingNewsService.update(id, dto);
  }

  @Delete(':id')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ADMIN)
  @ApiOperation({ summary: 'Delete breaking news item (Admin)' })
  async remove(@Param('id') id: string) {
    return this.breakingNewsService.remove(id);
  }
}
