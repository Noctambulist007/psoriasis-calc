import { Injectable, UnauthorizedException } from '@nestjs/common';
import { PassportStrategy } from '@nestjs/passport';
import { ExtractJwt, Strategy } from 'passport-jwt';
import { ConfigService } from '@nestjs/config';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { User } from '../../database/entities';
import { TtlCache } from '../../common/utils/ttl-cache';
import { getAccessSecret } from '../jwt-secrets';

export interface JwtPayload {
  sub: string;
  email: string;
  role: string;
}

export interface AuthUser {
  id: string;
  email: string | null;
  name: string;
  role: string;
}

@Injectable()
export class JwtStrategy extends PassportStrategy(Strategy) {
  // Every authenticated request used to hit the DB for the user row. Cache briefly so a
  // burst of app calls costs one query; deactivation still takes effect within the TTL.
  private readonly cache = new TtlCache<AuthUser | null>(30_000, 2000);

  constructor(
    configService: ConfigService,
    @InjectRepository(User) private readonly users: Repository<User>,
  ) {
    super({
      jwtFromRequest: ExtractJwt.fromAuthHeaderAsBearerToken(),
      ignoreExpiration: false,
      secretOrKey: getAccessSecret(configService),
    });
  }

  async validate(payload: JwtPayload): Promise<AuthUser> {
    const user = await this.cache.wrap(payload.sub, async () => {
      const row = await this.users.findOne({
        where: { id: payload.sub },
        select: { id: true, email: true, name: true, role: true, isActive: true },
      });
      return row && row.isActive ? { id: row.id, email: row.email, name: row.name, role: row.role } : null;
    });

    if (!user) {
      throw new UnauthorizedException('User account is inactive or not found');
    }
    return user;
  }

  invalidate(userId: string) {
    this.cache.delete(userId);
  }
}
