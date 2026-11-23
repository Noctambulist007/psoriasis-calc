import { Injectable, NotFoundException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { BreakingNews } from '../database/entities';
import { TtlCache } from '../common/utils/ttl-cache';
import { CreateBreakingNewsDto } from './dto/create-breaking-news.dto';
import { UpdateBreakingNewsDto } from './dto/update-breaking-news.dto';

@Injectable()
export class BreakingNewsService {
  // Short TTL: the active window depends on startDate/endDate relative to "now".
  private readonly cache = new TtlCache<BreakingNews[]>(30_000, 4);

  constructor(@InjectRepository(BreakingNews) private readonly news: Repository<BreakingNews>) {}

  findAll(activeOnly = false) {
    return this.cache.wrap(String(activeOnly), () => {
      const qb = this.news.createQueryBuilder('n').orderBy('n.priority', 'DESC').addOrderBy('n.createdAt', 'DESC');
      if (activeOnly) {
        const now = new Date();
        qb.where('n.isActive = :active', { active: true })
          .andWhere('(n.startDate IS NULL OR n.startDate <= :now)', { now })
          .andWhere('(n.endDate IS NULL OR n.endDate >= :now)', { now });
      }
      return qb.getMany();
    });
  }

  async findOne(id: string) {
    const item = await this.news.findOne({ where: { id } });
    if (!item) {
      throw new NotFoundException(`Breaking news record with ID ${id} not found`);
    }
    return item;
  }

  async create(dto: CreateBreakingNewsDto) {
    const saved = await this.news.save(
      this.news.create({
        title: dto.title,
        content: dto.content ?? null,
        linkUrl: dto.linkUrl ?? null,
        badge: dto.badge ?? 'BREAKING',
        priority: dto.priority ?? 0,
        isActive: dto.isActive ?? true,
        startDate: dto.startDate ? new Date(dto.startDate) : null,
        endDate: dto.endDate ? new Date(dto.endDate) : null,
      }),
    );
    this.cache.clear();
    return saved;
  }

  async update(id: string, dto: UpdateBreakingNewsDto) {
    await this.findOne(id);

    const { startDate, endDate, ...rest } = dto;
    const patch: Partial<BreakingNews> = { ...rest };
    if (startDate !== undefined) patch.startDate = startDate ? new Date(startDate) : null;
    if (endDate !== undefined) patch.endDate = endDate ? new Date(endDate) : null;

    if (Object.keys(patch).length > 0) await this.news.update({ id }, patch);
    this.cache.clear();
    return this.findOne(id);
  }

  async remove(id: string) {
    const item = await this.findOne(id);
    await this.news.delete({ id });
    this.cache.clear();
    return item;
  }
}
