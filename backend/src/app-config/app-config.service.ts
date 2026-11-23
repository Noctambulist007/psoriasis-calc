import { Injectable, Logger } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { AppVersionConfig } from '../database/entities';
import { TtlCache } from '../common/utils/ttl-cache';
import { UpdateAppVersionDto } from './dto/update-app-version.dto';

@Injectable()
export class AppConfigService {
  private readonly logger = new Logger(AppConfigService.name);

  // Called on every app launch; the policy changes rarely and writes clear the cache.
  private readonly cache = new TtlCache<AppVersionConfig | null>(60_000, 10);

  constructor(@InjectRepository(AppVersionConfig) private readonly configs: Repository<AppVersionConfig>) {}

  async getVersionConfig(platform = 'android') {
    const normalizedPlatform = (platform || 'android').toLowerCase().trim().slice(0, 32);
    const config = await this.cache.wrap(normalizedPlatform, () =>
      this.configs.findOne({ where: { platform: normalizedPlatform } }),
    );

    if (config) {
      return {
        status: 'success',
        data: config,
      };
    }

    // Default fallback if database not yet populated
    return {
      status: 'success',
      data: {
        id: 'default-android',
        platform: normalizedPlatform,
        latestVersion: '1.0.0',
        latestBuildNumber: 1,
        minRequiredVersion: '1.0.0',
        minRequiredBuildNumber: 1,
        forceUpdate: false,
        updateUrl: 'https://play.google.com/store/apps/details?id=com.paceasy.app',
        title: 'App Update Required',
        message: 'A newer version of PAC Easy is available on Google Play Store. Please update to continue using the application.',
        releaseNotes: 'Critical clinical calculation enhancements and performance improvements.',
        createdAt: new Date(),
        updatedAt: new Date(),
      },
    };
  }

  async updateVersionConfig(dto: UpdateAppVersionDto) {
    const platform = (dto.platform || 'android').toLowerCase().trim();

    const patch: Partial<AppVersionConfig> = {
      ...(dto.latestVersion !== undefined && { latestVersion: dto.latestVersion }),
      ...(dto.latestBuildNumber !== undefined && { latestBuildNumber: dto.latestBuildNumber }),
      ...(dto.minRequiredVersion !== undefined && { minRequiredVersion: dto.minRequiredVersion }),
      ...(dto.minRequiredBuildNumber !== undefined && { minRequiredBuildNumber: dto.minRequiredBuildNumber }),
      ...(dto.forceUpdate !== undefined && { forceUpdate: dto.forceUpdate }),
      ...(dto.updateUrl !== undefined && { updateUrl: dto.updateUrl }),
      ...(dto.title !== undefined && { title: dto.title }),
      ...(dto.message !== undefined && { message: dto.message }),
      ...(dto.releaseNotes !== undefined && { releaseNotes: dto.releaseNotes }),
    };

    const existing = await this.configs.findOne({ where: { platform }, select: { id: true } });
    if (existing) {
      if (Object.keys(patch).length > 0) await this.configs.update({ id: existing.id }, patch);
    } else {
      await this.configs.save(
        this.configs.create({
          platform,
          latestVersion: dto.latestVersion ?? '1.0.0',
          latestBuildNumber: dto.latestBuildNumber ?? 1,
          minRequiredVersion: dto.minRequiredVersion ?? '1.0.0',
          minRequiredBuildNumber: dto.minRequiredBuildNumber ?? 1,
          forceUpdate: dto.forceUpdate ?? false,
          updateUrl: dto.updateUrl ?? 'https://play.google.com/store/apps/details?id=com.paceasy.app',
          title: dto.title ?? 'App Update Required',
          message:
            dto.message ??
            'A newer version of PAC Easy is available on Google Play Store. Please update to continue using the application.',
          releaseNotes: dto.releaseNotes ?? null,
        }),
      );
    }
    this.cache.delete(platform);
    const updated = await this.configs.findOneOrFail({ where: { platform } });

    this.logger.log(`AppVersionConfig updated for ${platform}: build min ${updated.minRequiredBuildNumber}, latest ${updated.latestBuildNumber}, forceUpdate ${updated.forceUpdate}`);

    return {
      status: 'success',
      message: `App version policy updated successfully for ${platform}`,
      data: updated,
    };
  }
}
