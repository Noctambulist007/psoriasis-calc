import { Injectable, NotFoundException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Promo } from '../database/entities';
import { TtlCache } from '../common/utils/ttl-cache';
import { CreatePromoDto } from './dto/create-promo.dto';
import { UpdatePromoDto } from './dto/update-promo.dto';

@Injectable()
export class PromoService {
  private readonly cache = new TtlCache<Promo[]>(60_000, 50);

  constructor(@InjectRepository(Promo) private readonly promos: Repository<Promo>) {}

  findAll(position?: string, activeOnly?: boolean) {
    const where: { position?: string; isActive?: boolean } = {};
    if (position) where.position = position;
    if (activeOnly) where.isActive = true;

    return this.cache.wrap(`${position || '*'}:${!!activeOnly}`, () =>
      this.promos.find({ where, order: { order: 'ASC', createdAt: 'DESC' } }),
    );
  }

  async findOne(id: string) {
    const promo = await this.promos.findOne({ where: { id } });
    if (!promo) {
      throw new NotFoundException(`Promo banner with ID ${id} not found`);
    }
    return promo;
  }

  async create(dto: CreatePromoDto) {
    const saved = await this.promos.save(
      this.promos.create({
        title: dto.title,
        subtitle: dto.subtitle ?? null,
        imageUrl: dto.imageUrl,
        linkUrl: dto.linkUrl ?? null,
        position: dto.position || 'HERO',
        isActive: dto.isActive ?? true,
        order: dto.order ?? 0,
        startDate: dto.startDate ? new Date(dto.startDate) : null,
        endDate: dto.endDate ? new Date(dto.endDate) : null,
      }),
    );
    this.cache.clear();
    return saved;
  }

  async update(id: string, dto: UpdatePromoDto) {
    await this.findOne(id);
    const { startDate, endDate, ...rest } = dto;
    const patch: Partial<Promo> = { ...rest };
    if (startDate) patch.startDate = new Date(startDate);
    if (endDate) patch.endDate = new Date(endDate);
    if (Object.keys(patch).length > 0) await this.promos.update({ id }, patch);
    this.cache.clear();
    return this.findOne(id);
  }

  async remove(id: string) {
    const promo = await this.findOne(id);
    await this.promos.delete({ id });
    this.cache.clear();
    return promo;
  }
}
