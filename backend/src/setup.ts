import { INestApplication, ValidationPipe } from '@nestjs/common';
import { HttpAdapterHost } from '@nestjs/core';
import helmet from 'helmet';
import { raw } from 'express';
import { MAX_BYTES } from './uploads/uploads.service';
import { ErrorFilter, requestLog } from './common/http';

/** Shared by the server and the tests so they cannot drift apart. */
export function configure(app: INestApplication) {
  app.setGlobalPrefix('api/v1');
  app.use(requestLog);
  app.useGlobalFilters(new ErrorFilter(app.get(HttpAdapterHost).httpAdapter));
  app.use(helmet());
  app.use('/api/v1/uploads', raw({ type: ['image/jpeg', 'image/png'], limit: MAX_BYTES }));
  app.useGlobalPipes(new ValidationPipe({ whitelist: true, forbidNonWhitelisted: true, transform: true }));
  app.enableCors({ origin: (process.env.CORS_ORIGINS ?? '').split(',').filter(Boolean) });
  app.enableShutdownHooks();
}
