import {
  Controller,
  Get,
  Post,
  Body,
  Patch,
  Param,
  Delete,
  Query,
  UseGuards,
} from '@nestjs/common';
import { ComorbiditiesService } from './comorbidities.service';
import { CreateComorbidityDto } from './dto/create-comorbidity.dto';
import { UpdateComorbidityDto } from './dto/update-comorbidity.dto';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { RolesGuard } from '../auth/guards/roles.guard';
import { Roles } from '../auth/decorators/roles.decorator';
import { Role } from '../common/enums/role.enum';

@Controller('comorbidities')
export class ComorbiditiesController {
  constructor(private readonly comorbiditiesService: ComorbiditiesService) {}

  @Get()
  findAll(@Query('category') category?: string) {
    return this.comorbiditiesService.findAll(category);
  }

  @Get(':id')
  findOne(@Param('id') id: string) {
    return this.comorbiditiesService.findOne(id);
  }

  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ADMIN)
  @Post()
  create(@Body() dto: CreateComorbidityDto) {
    return this.comorbiditiesService.create(dto);
  }

  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ADMIN)
  @Patch(':id')
  update(@Param('id') id: string, @Body() dto: UpdateComorbidityDto) {
    return this.comorbiditiesService.update(id, dto);
  }

  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ADMIN)
  @Delete(':id')
  remove(@Param('id') id: string) {
    return this.comorbiditiesService.remove(id);
  }
}
