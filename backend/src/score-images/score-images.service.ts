import { Injectable, NotFoundException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { ScoreImage } from '../database/entities';
import { TtlCache } from '../common/utils/ttl-cache';
import { CreateScoreImageDto } from './dto/create-score-image.dto';
import { UpdateScoreImageDto } from './dto/update-score-image.dto';

@Injectable()
export class ScoreImagesService {
  private readonly cache = new TtlCache<ScoreImage[]>(60_000, 50);

  constructor(@InjectRepository(ScoreImage) private readonly images: Repository<ScoreImage>) {}

  async create(dto: CreateScoreImageDto) {
    const saved = await this.images.save(
      this.images.create({
        title: dto.title,
        category: dto.category.toUpperCase(),
        score: dto.score,
        imageUrl: dto.imageUrl,
        description: dto.description ?? null,
      }),
    );
    this.cache.clear();
    return saved;
  }

  findAll(category?: string) {
    const key = category ? category.toUpperCase() : '*';
    return this.cache.wrap(key, () =>
      this.images.find({
        where: key === '*' ? {} : { category: key },
        order: { category: 'ASC', score: 'ASC', createdAt: 'DESC' },
      }),
    );
  }

  async findOne(id: string) {
    const item = await this.images.findOne({ where: { id } });
    if (!item) {
      throw new NotFoundException(`Score image record with ID "${id}" not found`);
    }
    return item;
  }

  async update(id: string, dto: UpdateScoreImageDto) {
    await this.findOne(id);
    const patch: Partial<ScoreImage> = {
      ...(dto.title !== undefined && { title: dto.title }),
      ...(dto.category !== undefined && { category: dto.category.toUpperCase() }),
      ...(dto.score !== undefined && { score: dto.score }),
      ...(dto.imageUrl !== undefined && { imageUrl: dto.imageUrl }),
      ...(dto.description !== undefined && { description: dto.description }),
    };
    if (Object.keys(patch).length > 0) await this.images.update({ id }, patch);
    this.cache.clear();
    return this.findOne(id);
  }

  async remove(id: string) {
    const item = await this.findOne(id);
    await this.images.delete({ id });
    this.cache.clear();
    return item;
  }
}
