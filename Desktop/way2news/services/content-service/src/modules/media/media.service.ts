import {
  BadRequestException,
  ForbiddenException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { randomUUID } from 'crypto';
import { PresignUploadDto } from './dto/presign-upload.dto';
import { ConfirmUploadDto } from './dto/confirm-upload.dto';
import { MediaRepository } from './media.repository';
import { LocalStorageProvider } from './providers/local.storage.provider';
import { PresignResult } from './media.types';

function inferMediaType(mimeType: string, explicit?: string): string {
  if (explicit) return explicit;
  if (mimeType.startsWith('image/')) return 'image';
  if (mimeType.startsWith('video/')) return 'video';
  if (mimeType.startsWith('audio/')) return 'audio';
  return 'document';
}

@Injectable()
export class MediaService {
  constructor(
    private readonly repository: MediaRepository,
    private readonly localStorage: LocalStorageProvider
  ) {}

  async presign(userId: string, payload: PresignUploadDto): Promise<PresignResult> {
    const assetId = randomUUID();
    const type = inferMediaType(payload.mimeType, payload.type);
    const provider = (process.env.STORAGE_PROVIDER ?? 'local').toLowerCase();

    let presign: PresignResult;
    if (provider === 's3') {
      presign = await this.presignS3(assetId, payload);
    } else {
      presign = await this.localStorage.presignUpload({
        assetId,
        fileName: payload.fileName,
        mimeType: payload.mimeType,
        contentLength: payload.contentLength,
      });
    }

    await this.repository.createPending({
      id: assetId,
      type,
      uploadedBy: userId,
      fileName: payload.fileName,
      mimeType: payload.mimeType,
      storageKey: `${provider}/${assetId}`,
      url: presign.publicUrl,
    });

    return presign;
  }

  async saveUpload(assetId: string, userId: string, body: Buffer): Promise<void> {
    const asset = await this.repository.findById(assetId);
    if (!asset) throw new NotFoundException('Media asset not found');
    if (asset.uploadedBy !== userId) {
      throw new ForbiddenException('You can only upload to your own media assets');
    }
    if ((process.env.STORAGE_PROVIDER ?? 'local').toLowerCase() !== 'local') {
      throw new BadRequestException('Direct upload is only supported for local storage');
    }
    await this.localStorage.saveLocalUpload(assetId, body);
    await this.repository.markReady(assetId);
  }

  async confirm(userId: string, payload: ConfirmUploadDto) {
    const asset = await this.repository.findById(payload.assetId);
    if (!asset) throw new NotFoundException('Media asset not found');
    if (asset.uploadedBy !== userId) {
      throw new ForbiddenException('You can only confirm your own media assets');
    }

    if ((process.env.STORAGE_PROVIDER ?? 'local').toLowerCase() === 'local') {
      if (!this.localStorage.fileExists(payload.assetId)) {
        throw new BadRequestException('Upload not found — PUT file to uploadUrl first');
      }
    }

    const ready = await this.repository.markReady(payload.assetId, payload.articleId);
    if (!ready) throw new NotFoundException('Media asset not found');
    return ready;
  }

  async getAsset(id: string) {
    const asset = await this.repository.findById(id);
    if (!asset || asset.status !== 'ready') {
      throw new NotFoundException('Media asset not found');
    }
    return asset;
  }

  getLocalFilePath(assetId: string): string {
    return this.localStorage.getFilePath(assetId);
  }

  localFileExists(assetId: string): boolean {
    return this.localStorage.fileExists(assetId);
  }

  private async presignS3(assetId: string, payload: PresignUploadDto): Promise<PresignResult> {
    const bucket = process.env.STORAGE_BUCKET;
    const region = process.env.AWS_REGION ?? 'ap-south-1';
    if (!bucket) {
      throw new BadRequestException('STORAGE_BUCKET is required when STORAGE_PROVIDER=s3');
    }

    try {
      const { S3Client, PutObjectCommand } = await import('@aws-sdk/client-s3');
      const { getSignedUrl } = await import('@aws-sdk/s3-request-presigner');
      const client = new S3Client({ region });
      const key = `media/${assetId}/${payload.fileName}`;
      const command = new PutObjectCommand({
        Bucket: bucket,
        Key: key,
        ContentType: payload.mimeType,
        ContentLength: payload.contentLength,
      });
      const uploadUrl = await getSignedUrl(client, command, { expiresIn: 900 });
      const publicUrl =
        process.env.STORAGE_PUBLIC_BASE_URL ??
        `https://${bucket}.s3.${region}.amazonaws.com/${key}`;

      return {
        assetId,
        uploadUrl,
        uploadMethod: 'PUT',
        publicUrl,
        headers: { 'Content-Type': payload.mimeType },
      };
    } catch (error) {
      throw new BadRequestException(
        `S3 presign failed: ${error instanceof Error ? error.message : 'unknown error'}`
      );
    }
  }
}
