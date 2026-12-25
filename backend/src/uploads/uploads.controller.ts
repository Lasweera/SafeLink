import { BadRequestException, Body, Controller, ForbiddenException, Get, HttpCode, NotFoundException, Param, ParseUUIDPipe, Post, Put, Query, Req, Res, UseGuards } from '@nestjs/common';
import { Throttle } from '@nestjs/throttler';
import { IsIn, IsInt, Max, Min } from 'class-validator';
import type { Request, Response } from 'express';
import { AuthGuard, CurrentUser, Principal } from '../auth/auth.guard';
import { PrismaService } from '../prisma/prisma.service';
import { cleanImage } from './images';
import { MAX_BYTES, UploadsService } from './uploads.service';

export class PresignDto {
  @IsIn(['image/jpeg', 'image/png']) mime: string;
  @IsInt() @Min(1) @Max(MAX_BYTES) size: number;
}

@Controller('uploads')
export class UploadsController {
  constructor(private readonly db: PrismaService, private readonly uploads: UploadsService) {}

  @Post('presign')
  @UseGuards(AuthGuard)
  @Throttle({ default: { limit: 10, ttl: 60_000 } })
  async presign(@CurrentUser() user: Principal, @Body() dto: PresignDto) {
    const { id } = await this.db.attachment.create({ data: { ownerId: user.userId, mime: dto.mime, size: dto.size } });
    return { id, uploadUrl: this.uploads.link(id, 'put') };
  }

  /** The signed link is the permission, as with an object store. */
  @Put(':id')
  @HttpCode(204)
  async put(
    @Param('id', ParseUUIDPipe) id: string,
    @Query('expires') expires: string,
    @Query('signature') signature: string,
    @Req() req: Request,
  ) {
    if (!this.uploads.verify(id, 'put', expires, signature)) throw new ForbiddenException();
    const record = await this.db.attachment.findUnique({ where: { id } });
    if (!record || record.uploadedAt) throw new NotFoundException();
    const body: unknown = req.body;
    const image = Buffer.isBuffer(body) && req.headers['content-type'] === record.mime ? cleanImage(record.mime, body) : null;
    if (!image) throw new BadRequestException('Not a supported picture');
    if (!(await this.uploads.save(id, image.data))) throw new BadRequestException('This file was rejected');
    await this.db.attachment.update({ where: { id }, data: { uploadedAt: new Date(), size: image.data.length } });
  }

  @Get(':id')
  async get(
    @Param('id', ParseUUIDPipe) id: string,
    @Query('expires') expires: string,
    @Query('signature') signature: string,
    @Res() res: Response,
  ) {
    if (!this.uploads.verify(id, 'get', expires, signature)) throw new ForbiddenException();
    // Revoking or expiry ends access even while a link is still within its time.
    const record = await this.db.attachment.findFirst({
      where: {
        id,
        uploadedAt: { not: null },
        OR: [{ reviewId: null }, { review: { revokedAt: null, expiresAt: { gt: new Date() } } }],
      },
    });
    if (!record) throw new NotFoundException();
    res.set({ 'Content-Type': record.mime, 'Cache-Control': 'private, no-store' });
    res.send(await this.uploads.load(id));
  }
}
