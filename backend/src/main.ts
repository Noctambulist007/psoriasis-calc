import { NestFactory } from '@nestjs/core';
import { ValidationPipe, Logger, INestApplication } from '@nestjs/common';
import { NestExpressApplication } from '@nestjs/platform-express';
import { ConfigService } from '@nestjs/config';
import * as express from 'express';
import * as path from 'path';
import * as compression from 'compression';
import { AppModule } from './app.module';

const logger = new Logger('Bootstrap');
let app: INestApplication | undefined;
let shuttingDown = false;

const STATIC_ORIGINS = [
  'https://paceasy.xyz',
  'https://www.paceasy.xyz',
  'https://admin.paceasy.xyz',
  'https://api.paceasy.xyz',
  'http://paceasy.xyz',
  'http://www.paceasy.xyz',
  'http://admin.paceasy.xyz',
  'http://api.paceasy.xyz',
  'https://psoriasiscalc.webkingdom.xyz',
  'https://www.psoriasiscalc.webkingdom.xyz',
  'https://admin.psoriasiscalc.webkingdom.xyz',
  'https://api.psoriasiscalc.webkingdom.xyz',
  'http://psoriasiscalc.webkingdom.xyz',
  'https://www.psoriasiscalc.kernostudio.com',
  'https://admin.psoriasiscalc.kernostudio.com',
  'https://api.psoriasiscalc.kernostudio.com',
];
const LOCAL_ORIGIN = /^http:\/\/(localhost|127\.0\.0\.1)(:\d+)?$/;

async function shutdown(reason: string, exitCode: number) {
  if (shuttingDown) return;
  shuttingDown = true;
  logger.warn(`Shutting down (${reason})`);
  // Never hang: a stuck close must not leave a zombie process holding memory.
  setTimeout(() => process.exit(exitCode), 10_000).unref();
  try {
    await app?.close();
  } catch (err) {
    logger.error('Error during shutdown', err as any);
  }
  process.exit(exitCode);
}

process.on('unhandledRejection', (reason: any) => {
  logger.error(`Unhandled rejection: ${reason?.stack || reason}`);
});

// After an uncaught exception the process state is undefined; exit and let the
// supervisor (Passenger / PM2) start a clean one instead of limping along.
process.on('uncaughtException', (err) => {
  logger.error(`Uncaught exception: ${err?.stack || err}`);
  void shutdown('uncaughtException', 1);
});

process.on('SIGTERM', () => void shutdown('SIGTERM', 0));
process.on('SIGINT', () => void shutdown('SIGINT', 0));

async function bootstrap() {
  const nestApp = await NestFactory.create<NestExpressApplication>(AppModule, {
    bodyParser: false,
    bufferLogs: false,
  });
  app = nestApp;

  const configService = nestApp.get(ConfigService);
  const rawPort = process.env.PORT || configService.get<string>('PORT') || '3001';
  const port = /^\d+$/.test(String(rawPort)) ? parseInt(String(rawPort), 10) : rawPort;
  const frontendUrl = configService.get<string>('FRONTEND_URL') || 'https://psoriasiscalc.webkingdom.xyz';

  // Behind Apache/Passenger on the same host: trust only the local proxy for X-Forwarded-For.
  nestApp.set('trust proxy', 'loopback');
  nestApp.disable('x-powered-by');

  nestApp.use(compression({
    threshold: 1024, // Only compress responses > 1KB
  }));

  nestApp.use(express.json({ limit: '10mb' }));
  nestApp.use(express.urlencoded({ extended: true, limit: '10mb' }));

  nestApp.use((req: express.Request, res: express.Response, next: express.NextFunction) => {
    res.setHeader('X-Content-Type-Options', 'nosniff');
    // Normalize trailing slashes so /auth/login/ and /auth/login both work
    if (req.path && req.path.length > 1 && req.path.endsWith('/')) {
      const queryIndex = req.url.indexOf('?');
      const query = queryIndex !== -1 ? req.url.slice(queryIndex) : '';
      req.url = req.path.slice(0, -1) + query;
    }
    next();
  });

  nestApp.setGlobalPrefix('api/v1');

  const allowedOrigins = new Set([...frontendUrl.split(',').map((u) => u.trim()).filter(Boolean), ...STATIC_ORIGINS]);
  const allowAllOrigins = configService.get<string>('CORS_ALLOW_ALL') === 'true';
  nestApp.enableCors({
    origin: (origin, callback) => {
      // No Origin header = mobile app / server-to-server.
      if (!origin || allowAllOrigins || allowedOrigins.has(origin) || LOCAL_ORIGIN.test(origin)) {
        callback(null, true);
      } else {
        callback(null, false);
      }
    },
    methods: 'GET,HEAD,PUT,PATCH,POST,DELETE,OPTIONS',
    credentials: true,
    maxAge: 86400,
  });

  nestApp.useGlobalPipes(
    new ValidationPipe({
      whitelist: true,
      transform: true,
      forbidNonWhitelisted: true,
      transformOptions: {
        enableImplicitConversion: true,
      },
    }),
  );

  const staticOptions = { maxAge: '7d', index: false, dotfiles: 'ignore' as const, fallthrough: true };
  const assetsDir = path.join(process.cwd(), 'res', 'assets');
  nestApp.use('/res/assets', express.static(assetsDir, staticOptions));
  nestApp.use('/assets', express.static(assetsDir, staticOptions));

  // Swagger builds a large in-memory document; only enable it outside production unless asked.
  if (process.env.NODE_ENV !== 'production' || configService.get<string>('ENABLE_SWAGGER') === 'true') {
    const { SwaggerModule, DocumentBuilder } = await import('@nestjs/swagger');
    const config = new DocumentBuilder()
      .setTitle('PAC Easy API Specification')
      .setDescription(
        'Production-grade NestJS REST API supporting BSA, PASI, NAPSI, Comorbidity Decision Engine, and PDF Clinical Reports for PAC Easy application.',
      )
      .setVersion('1.0.0')
      .addBearerAuth()
      .build();
    SwaggerModule.setup('api/docs', nestApp, SwaggerModule.createDocument(nestApp, config));
    logger.log('Swagger documentation at /api/docs');
  }

  // Fail fast if the port is taken: silently moving to port+1 used to leave orphan
  // processes running (and eating the account's memory/CPU quota) after each redeploy.
  const server = typeof port === 'number' ? await nestApp.listen(port, '0.0.0.0') : await nestApp.listen(port);

  server.keepAliveTimeout = 65_000;
  server.headersTimeout = 66_000;
  server.requestTimeout = 60_000;

  logger.log(`PAC Easy server running on ${typeof port === 'number' ? `port ${port}` : `socket ${port}`}`);
}

bootstrap().catch((err) => {
  logger.error(`[Bootstrap Fatal Error] ${err?.stack || err}`);
  process.exit(1);
});
