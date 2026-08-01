import {
  Body,
  Controller,
  Get,
  NotFoundException,
  Param,
  Post,
  Put,
  Req,
  Res,
} from '@nestjs/common';
import type { Response } from 'express';
import { createReadStream, existsSync } from 'fs';
import { Roles } from '../../common/auth/roles.decorator';
import { AuthenticatedUser } from '../../common/auth/auth.types';
import { Public } from '../../common/auth/public.decorator';
import { PresignUploadDto } from './dto/presign-upload.dto';
import { ConfirmUploadDto } from './dto/confirm-upload.dto';
import { MediaService } from './media.service';

@Controller('media')
export class MediaController {
  constructor(private readonly mediaService: MediaService) {}

  @Roles('user', 'reporter', 'editor', 'admin')
  @Post('presign')
  presign(@Body() payload: PresignUploadDto, @Req() req: { user: AuthenticatedUser }) {
    return this.mediaService.presign(req.user.sub, payload);
  }

  @Roles('user', 'reporter', 'editor', 'admin')
  @Put('upload/:assetId')
  async upload(
    @Param('assetId') assetId: string,
    @Req() req: { user: AuthenticatedUser; body: Buffer },
    @Res() res: Response
  ) {
    const body = Buffer.isBuffer(req.body) ? req.body : Buffer.from(req.body ?? '');
    await this.mediaService.saveUpload(assetId, req.user.sub, body);
    res.status(204).send();
  }

  @Roles('user', 'reporter', 'editor', 'admin')
  @Post('confirm')
  confirm(@Body() payload: ConfirmUploadDto, @Req() req: { user: AuthenticatedUser }) {
    return this.mediaService.confirm(req.user.sub, payload);
  }

  @Public()
  @Get('files/:assetId')
  async serveFile(@Param('assetId') assetId: string, @Res() res: Response) {
    if ((process.env.STORAGE_PROVIDER ?? 'local').toLowerCase() !== 'local') {
      throw new NotFoundException('Local file serving disabled');
    }
    if (!this.mediaService.localFileExists(assetId)) {
      throw new NotFoundException('File not found');
    }
    const path = this.mediaService.getLocalFilePath(assetId);
    if (!existsSync(path)) {
      throw new NotFoundException('File not found');
    }
    res.setHeader('Cache-Control', 'public, max-age=86400');
    createReadStream(path).pipe(res);
  }

  @Roles('user', 'reporter', 'editor', 'admin')
  @Get(':id')
  get(@Param('id') id: string) {
    return this.mediaService.getAsset(id);
  }
}
