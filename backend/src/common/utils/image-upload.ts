import { BadRequestException } from '@nestjs/common';
import { MulterOptions } from '@nestjs/platform-express/multer/interfaces/multer-options.interface';
import { diskStorage } from 'multer';
import { randomBytes } from 'crypto';
import { mkdirSync } from 'fs';
import { join } from 'path';

const EXT_BY_MIME: Record<string, string> = {
  'image/jpeg': '.jpg',
  'image/jpg': '.jpg',
  'image/png': '.png',
  'image/webp': '.webp',
  'image/gif': '.gif',
};

export const UPLOADS_DIR = join(process.cwd(), 'res', 'assets', 'uploads');

/**
 * Disk-stored image upload: 5 MB cap, image MIME types only, and the extension is derived
 * from the MIME type (never the client filename) so `.html`/`.svg` payloads can't be served
 * back from our origin.
 */
export function imageUploadOptions(prefix = ''): MulterOptions {
  return {
    limits: { fileSize: 5 * 1024 * 1024, files: 1, fields: 10 },
    fileFilter: (_req, file, cb) => {
      if (!EXT_BY_MIME[file.mimetype?.toLowerCase()]) {
        return cb(new BadRequestException('Only JPEG, PNG, WebP or GIF images are allowed'), false);
      }
      cb(null, true);
    },
    storage: diskStorage({
      destination: (_req, _file, cb) => {
        mkdirSync(UPLOADS_DIR, { recursive: true });
        cb(null, UPLOADS_DIR);
      },
      filename: (_req, file, cb) => {
        cb(null, `${prefix}${randomBytes(12).toString('hex')}${EXT_BY_MIME[file.mimetype.toLowerCase()]}`);
      },
    }),
  };
}
