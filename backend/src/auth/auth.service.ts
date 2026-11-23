import {
  Injectable,
  ConflictException,
  UnauthorizedException,
  BadRequestException,
  NotFoundException,
  Logger,
} from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import { ConfigService } from '@nestjs/config';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import * as bcrypt from 'bcryptjs';
import * as fs from 'fs';
import * as path from 'path';
import { User, DoctorVerificationCode } from '../database/entities';
import { Role } from '../common/enums/role.enum';
import { isDuplicateEntryError } from '../common/utils/db-errors';
import { RegisterDto } from './dto/register.dto';
import { LoginDto } from './dto/login.dto';
import { RefreshTokenDto } from './dto/refresh-token.dto';
import { UpdateProfileDto } from './dto/update-profile.dto';
import { DeletionRequestDto } from './dto/deletion-request.dto';
import { getAccessSecret, getRefreshSecret } from './jwt-secrets';
import { JwtStrategy } from './strategies/jwt.strategy';

// sharp (libvips) costs ~30-50 MB RSS and spawns a thread per CPU core on load, so it is
// only loaded on the first avatar upload, with a single worker thread and no tile cache.
let sharpInstance: any;
function getSharp() {
  if (!sharpInstance) {
    const mod = require('sharp');
    sharpInstance = mod.default || mod;
    sharpInstance.cache(false);
    sharpInstance.concurrency(1);
  }
  return sharpInstance;
}

@Injectable()
export class AuthService {
  private readonly logger = new Logger(AuthService.name);

  constructor(
    @InjectRepository(User) private readonly users: Repository<User>,
    @InjectRepository(DoctorVerificationCode) private readonly codes: Repository<DoctorVerificationCode>,
    private readonly jwtService: JwtService,
    private readonly configService: ConfigService,
    private readonly jwtStrategy: JwtStrategy,
  ) {}

  async register(dto: RegisterDto) {
    const code = dto.code?.trim()?.toUpperCase();
    if (!code) {
      throw new BadRequestException('Doctor verification code is required to register an account');
    }

    const verificationRecord = await this.codes.findOne({ where: { code }, select: { id: true } });
    if (!verificationRecord) {
      throw new BadRequestException(
        'Invalid doctor verification code. Please enter an authorized code provided by Unimed or hospital admin.',
      );
    }

    const phone = dto.phone?.trim();
    const email = dto.email?.trim()?.toLowerCase();

    if (!phone && !email) {
      throw new BadRequestException('Either Phone number or Email is required for registration');
    }

    if (phone && (await this.users.exists({ where: { phone } }))) {
      throw new ConflictException('A user with this phone number already exists');
    }
    if (email && (await this.users.exists({ where: { email } }))) {
      throw new ConflictException('A user with this email already exists');
    }

    const hashedPassword = await bcrypt.hash(dto.password, 10);

    let user: User;
    try {
      user = await this.users.save(
        this.users.create({
          phone: phone || null,
          email: email || null,
          password: hashedPassword,
          name: dto.name.trim(),
          // Self-registration can never grant ADMIN; admins are promoted in the database.
          role: Role.DOCTOR,
          specialization: dto.specialization ?? null,
          hospital: dto.hospital ?? null,
          degrees: dto.degrees ?? null,
          regNumber: dto.regNumber ?? null,
          verificationCode: code,
        }),
      );
    } catch (err) {
      if (isDuplicateEntryError(err)) {
        throw new ConflictException('A user with this phone number or email already exists');
      }
      throw err;
    }

    await this.codes.update({ id: verificationRecord.id }, { usedAt: new Date() });

    const tokens = await this.generateTokens(user.id, user.email || user.phone || '', user.role);
    return { user: this.sanitizeUser(user), ...tokens };
  }

  async login(dto: LoginDto) {
    const rawIdentifier = (dto.phoneOrEmail || dto.phone || dto.email)?.trim();
    if (!rawIdentifier) {
      throw new BadRequestException('Phone number or email is required');
    }

    const clean = rawIdentifier.replace(/[\s\-()]/g, '');
    const phoneCandidates = new Set<string>([rawIdentifier, clean]);

    if (clean.startsWith('+880')) {
      phoneCandidates.add(clean.substring(3)); // e.g. 01700000000
      phoneCandidates.add(clean.substring(1)); // e.g. 8801700000000
    } else if (clean.startsWith('+88')) {
      phoneCandidates.add(clean.substring(3));
    } else if (clean.startsWith('880')) {
      phoneCandidates.add('0' + clean.substring(3));
      phoneCandidates.add('+' + clean);
    } else if (clean.startsWith('01')) {
      phoneCandidates.add('+88' + clean);
      phoneCandidates.add('88' + clean);
    }

    const user = await this.users
      .createQueryBuilder('u')
      .addSelect('u.password')
      .where('u.phone IN (:...phones)', { phones: Array.from(phoneCandidates) })
      .orWhere('u.email = :email', { email: rawIdentifier.toLowerCase() })
      .getOne();

    if (!user || !(await bcrypt.compare(dto.password, user.password))) {
      throw new UnauthorizedException('Invalid login credentials');
    }

    if (!user.isActive) {
      throw new UnauthorizedException('User account is disabled');
    }

    const tokens = await this.generateTokens(user.id, user.email || user.phone || '', user.role);
    return { user: this.sanitizeUser(user), ...tokens };
  }

  async verifyCode(rawCode: string) {
    const code = typeof rawCode === 'string' ? rawCode.trim().toUpperCase() : '';
    if (!code) {
      throw new BadRequestException('Doctor verification code is required');
    }

    const record = await this.codes.findOne({ where: { code }, select: { code: true } });
    if (!record) {
      return {
        valid: false,
        message: 'Invalid code. Please check with your hospital or Unimed administrator.',
      };
    }

    return { valid: true, code: record.code, message: 'Verified Doctor Invitation Code' };
  }

  async refreshToken(dto: RefreshTokenDto) {
    let payload: any;
    try {
      payload = this.jwtService.verify(dto.refreshToken, { secret: getRefreshSecret(this.configService) });
    } catch {
      throw new UnauthorizedException('Invalid or expired refresh token');
    }

    const user = await this.users.findOne({
      where: { id: payload.sub },
      select: { id: true, email: true, phone: true, role: true, isActive: true },
    });
    if (!user || !user.isActive) {
      throw new UnauthorizedException('Invalid refresh token');
    }

    return this.generateTokens(user.id, user.email || user.phone || '', user.role);
  }

  async getProfile(userId: string) {
    const user = await this.users.findOne({ where: { id: userId } });
    if (!user) {
      throw new NotFoundException('User profile not found');
    }
    return this.withCounts(user);
  }

  async updateProfile(userId: string, dto: UpdateProfileDto) {
    const user = await this.users.findOne({ where: { id: userId }, select: { id: true, phone: true, email: true } });
    if (!user) {
      throw new NotFoundException('User not found');
    }

    if (dto.phone && dto.phone.trim() !== user.phone) {
      const existing = await this.users.findOne({ where: { phone: dto.phone.trim() }, select: { id: true } });
      if (existing && existing.id !== userId) {
        throw new ConflictException('Phone number is already in use by another user');
      }
    }

    if (dto.email && dto.email.trim().toLowerCase() !== user.email?.toLowerCase()) {
      const existing = await this.users.findOne({
        where: { email: dto.email.trim().toLowerCase() },
        select: { id: true },
      });
      if (existing && existing.id !== userId) {
        throw new ConflictException('Email is already in use by another user');
      }
    }

    const patch: Partial<User> = {
      ...(dto.name !== undefined && { name: dto.name.trim() }),
      ...(dto.phone !== undefined && { phone: dto.phone?.trim() || null }),
      ...(dto.email !== undefined && { email: dto.email?.trim()?.toLowerCase() || null }),
      ...(dto.specialization !== undefined && { specialization: dto.specialization }),
      ...(dto.hospital !== undefined && { hospital: dto.hospital }),
      ...(dto.degrees !== undefined && { degrees: dto.degrees }),
      ...(dto.regNumber !== undefined && { regNumber: dto.regNumber }),
      ...(dto.bio !== undefined && { bio: dto.bio }),
      ...(dto.consultationHours !== undefined && { consultationHours: dto.consultationHours }),
      ...(dto.avatarUrl !== undefined && { avatarUrl: dto.avatarUrl }),
    };

    if (Object.keys(patch).length > 0) {
      try {
        await this.users.update({ id: userId }, patch);
      } catch (err) {
        if (isDuplicateEntryError(err)) {
          throw new ConflictException('Phone number or email is already in use by another user');
        }
        throw err;
      }
    }

    return this.getProfile(userId);
  }

  async uploadAvatar(userId: string, file: Express.Multer.File) {
    if (!file || !file.buffer) {
      throw new BadRequestException('No image file provided');
    }

    const allowedMimeTypes = ['image/jpeg', 'image/png', 'image/webp', 'image/jpg'];
    if (!allowedMimeTypes.includes(file.mimetype.toLowerCase())) {
      throw new BadRequestException('Only JPEG, PNG, and WebP images are allowed');
    }

    const maxSizeBytes = 5 * 1024 * 1024;
    if (file.size > maxSizeBytes) {
      throw new BadRequestException('Image size exceeds the maximum allowed limit of 5 MB');
    }

    const user = await this.users.findOne({ where: { id: userId }, select: { id: true, avatarUrl: true } });
    if (!user) {
      throw new NotFoundException('Doctor profile not found');
    }

    const uploadDir = path.join(process.cwd(), 'res', 'assets', 'uploads', 'avatars');
    await fs.promises.mkdir(uploadDir, { recursive: true });

    const filename = `avatar_${userId}_${Date.now()}.jpg`;
    const fullFilePath = path.join(uploadDir, filename);

    try {
      // Auto-orient via EXIF, 512x512 cover crop, progressive JPEG. limitInputPixels guards
      // against decompression bombs (tiny file that decodes to a gigantic bitmap).
      await getSharp()(file.buffer, { limitInputPixels: 40_000_000 })
        .rotate()
        .resize(512, 512, { fit: 'cover', position: 'center' })
        .jpeg({ quality: 80, progressive: true, mozjpeg: true })
        .toFile(fullFilePath);
    } catch (err: any) {
      throw new BadRequestException(`Failed to process and compress image: ${err?.message || 'Invalid image file'}`);
    }

    if (user.avatarUrl && user.avatarUrl.includes('/res/assets/uploads/avatars/')) {
      const oldFilename = path.basename(user.avatarUrl);
      if (oldFilename !== filename) {
        fs.promises.unlink(path.join(uploadDir, oldFilename)).catch(() => undefined);
      }
    }

    const relativeUrl = `/res/assets/uploads/avatars/${filename}`;
    await this.users.update({ id: userId }, { avatarUrl: relativeUrl });

    return { avatarUrl: relativeUrl, user: await this.getProfile(userId) };
  }

  async requestDeletion(dto: DeletionRequestDto) {
    const phone = dto.phone?.trim();
    const email = dto.email?.trim()?.toLowerCase();

    let existingUser: Pick<User, 'id' | 'role'> | null = null;
    if (phone || email) {
      existingUser = await this.users.findOne({
        where: [...(phone ? [{ phone }] : []), ...(email ? [{ email }] : [])],
        select: { id: true, role: true },
      });
    }

    const refId = dto.requestId || `DEL-${Date.now().toString(36).toUpperCase()}`;

    this.logger.warn(
      `[ACCOUNT DELETION REQUEST] ref=${refId} name=${dto.name} phone=${phone} email=${email || 'N/A'} ` +
        `license=${dto.regNumber || 'N/A'} reason=${dto.reason || 'Not specified'} notes=${dto.notes || 'None'} ` +
        `matched=${existingUser ? `${existingUser.id} (${existingUser.role})` : 'none'}`,
    );

    return {
      success: true,
      requestId: refId,
      message: 'Account deletion request received and queued for administrative review and purge within 30 days.',
      accountFound: !!existingUser,
    };
  }

  /** Mirrors the old Prisma `_count` include used by profile responses. */
  private async withCounts(user: User) {
    const [row] = await this.users.query(
      `SELECT
         (SELECT COUNT(*) FROM \`Patient\` WHERE userId = ?) AS patients,
         (SELECT COUNT(*) FROM \`Assessment\` WHERE userId = ?) AS assessments,
         (SELECT COUNT(*) FROM \`Report\` WHERE userId = ?) AS reports`,
      [user.id, user.id, user.id],
    );
    return {
      ...this.sanitizeUser(user),
      _count: {
        patients: Number(row.patients),
        assessments: Number(row.assessments),
        reports: Number(row.reports),
      },
    };
  }

  private sanitizeUser(user: any) {
    const { password, ...sanitized } = user;
    return sanitized;
  }

  private async generateTokens(userId: string, identifier: string, role: string) {
    // Role or status may have changed; drop any cached auth lookup for this user.
    this.jwtStrategy.invalidate(userId);

    const payload = { sub: userId, email: identifier, role };

    const accessToken = this.jwtService.sign(payload, {
      secret: getAccessSecret(this.configService),
      expiresIn: this.configService.get<string>('JWT_EXPIRES_IN') || '7d',
    });

    const refreshToken = this.jwtService.sign(payload, {
      secret: getRefreshSecret(this.configService),
      expiresIn: this.configService.get<string>('REFRESH_TOKEN_EXPIRES_IN') || '30d',
    });

    return { accessToken, refreshToken };
  }
}
