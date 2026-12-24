import { ArgumentsHost, Catch, HttpException, Logger } from '@nestjs/common';
import { BaseExceptionFilter } from '@nestjs/core';
import { randomUUID } from 'crypto';
import type { NextFunction, Request, Response } from 'express';

const logger = new Logger('Http');

/** Every response carries an id. Logs name the route pattern, never the path, body or query. */
export function requestLog(req: Request & { id?: string }, res: Response, next: NextFunction) {
  const id = randomUUID();
  const started = Date.now();
  req.id = id;
  res.setHeader('X-Request-Id', id);
  res.on('finish', () => {
    if (process.env.NODE_ENV === 'test') return;
    logger.log(`${id} ${req.method} ${req.route?.path ?? 'unmatched'} ${res.statusCode} ${Date.now() - started}ms`);
  });
  next();
}

/** One error shape: { statusCode, message, requestId }. Internal details stay in the log. */
@Catch()
export class ErrorFilter extends BaseExceptionFilter {
  catch(exception: unknown, host: ArgumentsHost) {
    const http = host.switchToHttp();
    const req = http.getRequest<{ id?: string }>();
    const known = exception instanceof HttpException;
    const status = known ? exception.getStatus() : ((exception as { status?: number })?.status ?? 500);
    if (status >= 500) logger.error(`${req.id} ${(exception as Error)?.name ?? 'Error'}`, (exception as Error)?.stack);
    const body = known ? exception.getResponse() : null;
    const message =
      typeof body === 'string' ? body : ((body as { message?: unknown } | null)?.message ?? (status < 500 ? 'Invalid request' : 'Internal server error'));
    http.getResponse<Response>().status(status).json({ statusCode: status, message, requestId: req.id });
  }
}
