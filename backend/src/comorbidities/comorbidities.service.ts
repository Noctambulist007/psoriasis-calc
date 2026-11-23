import { ConflictException, Injectable, NotFoundException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { ComorbidityCriterion } from '../database/entities';
import { TtlCache } from '../common/utils/ttl-cache';
import { isDuplicateEntryError } from '../common/utils/db-errors';
import { CreateComorbidityDto } from './dto/create-comorbidity.dto';
import { UpdateComorbidityDto } from './dto/update-comorbidity.dto';

@Injectable()
export class ComorbiditiesService {
  private readonly cache = new TtlCache<ComorbidityCriterion[]>(60_000, 50);

  constructor(
    @InjectRepository(ComorbidityCriterion) private readonly criteria: Repository<ComorbidityCriterion>,
  ) {}

  findAll(category?: string) {
    const key = category && category !== 'ALL' ? category : '*';
    return this.cache.wrap(key, () =>
      this.criteria.find({
        where: key === '*' ? {} : { category: key },
        order: { category: 'ASC', order: 'ASC', createdAt: 'ASC' },
      }),
    );
  }

  async findOne(id: string) {
    const item = await this.criteria.findOne({ where: { id } });
    if (!item) {
      throw new NotFoundException(`Comorbidity criterion with ID ${id} not found`);
    }
    return item;
  }

  async create(dto: CreateComorbidityDto) {
    try {
      const saved = await this.criteria.save(this.criteria.create(dto as Partial<ComorbidityCriterion>));
      this.cache.clear();
      return saved;
    } catch (err) {
      if (isDuplicateEntryError(err)) throw new ConflictException(`Criterion code "${dto.code}" already exists`);
      throw err;
    }
  }

  async update(id: string, dto: UpdateComorbidityDto) {
    await this.findOne(id);
    try {
      if (Object.keys(dto).length > 0) await this.criteria.update({ id }, dto as Partial<ComorbidityCriterion>);
    } catch (err) {
      if (isDuplicateEntryError(err)) throw new ConflictException(`Criterion code already exists`);
      throw err;
    }
    this.cache.clear();
    return this.findOne(id);
  }

  async remove(id: string) {
    const item = await this.findOne(id);
    await this.criteria.delete({ id });
    this.cache.clear();
    return item;
  }
}
