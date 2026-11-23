import { Injectable, NotFoundException, ConflictException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Content } from '../database/entities';
import { TtlCache } from '../common/utils/ttl-cache';
import { isDuplicateEntryError } from '../common/utils/db-errors';
import { CreateContentDto } from './dto/create-content.dto';
import { UpdateContentDto } from './dto/update-content.dto';

@Injectable()
export class ContentService {
  // Public guide reads are hit on every app launch; cache briefly, clear on any write.
  private readonly cache = new TtlCache<any>(60_000, 200);

  constructor(@InjectRepository(Content) private readonly contents: Repository<Content>) {}

  async create(dto: CreateContentDto) {
    if (await this.contents.exists({ where: { slug: dto.slug } })) {
      throw new ConflictException(`Content with slug "${dto.slug}" already exists`);
    }

    try {
      const saved = await this.contents.save(
        this.contents.create({
          slug: dto.slug,
          title: dto.title,
          category: dto.category,
          htmlContent: dto.htmlContent,
          isPublished: dto.isPublished !== undefined ? dto.isPublished : true,
          order: dto.order || 0,
        }),
      );
      this.cache.clear();
      return saved;
    } catch (err) {
      if (isDuplicateEntryError(err)) {
        throw new ConflictException(`Content with slug "${dto.slug}" already exists`);
      }
      throw err;
    }
  }

  findAll(isPublishedOnly = false) {
    return this.cache.wrap(`all:${isPublishedOnly}`, () =>
      this.contents.find({
        where: isPublishedOnly ? { isPublished: true } : {},
        order: { category: 'ASC', order: 'ASC', updatedAt: 'DESC' },
      }),
    );
  }

  async findBySlug(slug: string) {
    const content = await this.cache.wrap(`slug:${slug}`, () => this.contents.findOne({ where: { slug } }));
    if (!content) {
      this.cache.delete(`slug:${slug}`);
      throw new NotFoundException(`Medical guide with slug "${slug}" not found`);
    }
    return content;
  }

  async update(id: string, dto: UpdateContentDto) {
    await this.getOrFail(id);

    const patch: Partial<Content> = {
      ...(dto.slug !== undefined && { slug: dto.slug }),
      ...(dto.title !== undefined && { title: dto.title }),
      ...(dto.category !== undefined && { category: dto.category }),
      ...(dto.htmlContent !== undefined && { htmlContent: dto.htmlContent }),
      ...(dto.isPublished !== undefined && { isPublished: dto.isPublished }),
      ...(dto.order !== undefined && { order: dto.order }),
    };
    try {
      if (Object.keys(patch).length > 0) await this.contents.update({ id }, patch);
    } catch (err) {
      if (isDuplicateEntryError(err)) {
        throw new ConflictException(`Content with slug "${dto.slug}" already exists`);
      }
      throw err;
    }
    this.cache.clear();
    return this.getOrFail(id);
  }

  async remove(id: string) {
    const existing = await this.getOrFail(id);
    await this.contents.delete({ id });
    this.cache.clear();
    return existing;
  }

  private async getOrFail(id: string) {
    const existing = await this.contents.findOne({ where: { id } });
    if (!existing) {
      throw new NotFoundException(`Content record with ID "${id}" not found`);
    }
    return existing;
  }
}
