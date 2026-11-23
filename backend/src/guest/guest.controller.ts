import { Controller, Post, Body, Req, HttpCode, HttpStatus } from '@nestjs/common';
import { Request } from 'express';
import { ApiTags, ApiOperation, ApiResponse } from '@nestjs/swagger';
import { JwtService } from '@nestjs/jwt';
import { ConfigService } from '@nestjs/config';
import { Throttle } from '@nestjs/throttler';
import { getAccessSecret } from '../auth/jwt-secrets';
import { GuestService } from './guest.service';
import { GuestStartDto } from './dto/guest-start.dto';
import { CalculateGuestDto } from './dto/calculate-guest.dto';

export function extractClientIp(req: Request): string {
  const headers = [
    'cf-connecting-ip',
    'x-client-ip',
    'x-real-ip',
    'x-forwarded-for',
    'x-cluster-client-ip',
    'forwarded-for',
    'forwarded',
  ];

  for (const header of headers) {
    const val = req.headers[header];
    if (val) {
      const rawIp = Array.isArray(val) ? val[0] : val.split(',')[0];
      const trimmed = rawIp.trim();
      if (trimmed) {
        const clean = trimmed.replace(/^::ffff:/, '');
        if (clean) return clean;
      }
    }
  }

  const remote = req.socket?.remoteAddress || (req as any).ip || '127.0.0.1';
  return remote.replace(/^::ffff:/, '');
}

@ApiTags('Calculator')
@Controller()
export class GuestController {
  constructor(
    private readonly guestService: GuestService,
    private readonly jwtService: JwtService,
    private readonly configService: ConfigService,
  ) {}

  @Throttle({ default: { limit: 20, ttl: 60_000 } })
  @Post('guest/start')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({ summary: 'Initialize session tracking' })
  @ApiResponse({ status: 200, description: 'Session created' })
  async startSession(@Req() req: Request, @Body() dto: GuestStartDto) {
    const ip = extractClientIp(req);
    const userAgent = req.headers['user-agent'] || 'Unknown';

    return this.guestService.startSession(ip, userAgent, dto);
  }

  @Throttle({ default: { limit: 30, ttl: 60_000 } })
  @Post('calculate')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({ summary: 'Calculate scores (BSA, PASI, NAPSI, Comorbidities)' })
  @ApiResponse({ status: 200, description: 'Calculation results and optional base64 PDF report' })
  async calculate(@Req() req: Request, @Body() dto: CalculateGuestDto) {
    const ip = extractClientIp(req);
    const userAgent = req.headers['user-agent'] || 'Unknown';

    // Optional auth: only a token with a valid signature identifies the doctor.
    let userId: string | undefined;
    const authHeader = req.headers['authorization'];
    if (authHeader && authHeader.startsWith('Bearer ')) {
      try {
        const payload = this.jwtService.verify(authHeader.substring(7), {
          secret: getAccessSecret(this.configService),
        });
        if (payload?.sub) userId = payload.sub;
      } catch {
        // Invalid/expired token: treat as anonymous calculation
      }
    }

    return this.guestService.calculate(dto, ip, userAgent, userId);
  }
}

