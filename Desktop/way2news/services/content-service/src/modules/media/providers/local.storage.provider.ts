import { Injectable, Logger } from '@nestjs/common';
import { mkdirSync, existsSync } from 'fs';
import { promises as fsp } from 'fs';
import { join, resolve } from 'path';
import { PresignResult } from '../media.types';
import { StorageProvider } from './storage.provider';

const UUID_RE = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

@Injectable()
export class LocalStorageProvider implements StorageProvider {
  private readonly logger = new Logger(LocalStorageProvider.name);
  private readonly uploadDir: string;
  private readonly publicBaseUrl: string;

  constructor() {
    this.uploadDir = process.env.STORAGE_LOCAL_PATH ?? join(process.cwd(), 'uploads');
    const apiBase = (process.env.API_PUBLIC_BASE_URL ?? 'http://localhost:8081/v1').replace(/\/$/, '');
    this.publicBaseUrl = `${apiBase}/media/files`;
    if (!existsSync(this.uploadDir)) {
      mkdirSync(this.uploadDir, { recursive: true });
    }
  }

  async presignUpload(params: {
    assetId: string;
    fileName: string;
    mimeType: string;
    contentLength: number;
  }): Promise<PresignResult> {
    const apiBase = (process.env.API_PUBLIC_BASE_URL ?? 'http://localhost:8081/v1').replace(/\/$/, '');
    return {
      assetId: params.assetId,
      uploadUrl: `${apiBase}/media/upload/${params.assetId}`,
      uploadMethod: 'PUT',
      publicUrl: `${this.publicBaseUrl}/${params.assetId}`,
      headers: { 'Content-Type': params.mimeType },
    };
  }

  async saveLocalUpload(assetId: string, body: Buffer): Promise<void> {
    this.assertValidAssetId(assetId);
    const resolved = resolve(this.uploadDir, assetId);
    if (!resolved.startsWith(resolve(this.uploadDir))) {
      throw new Error('Invalid asset path');
    }
    await fsp.writeFile(resolved, body);
    this.logger.debug(`Saved upload ${assetId} (${body.length} bytes)`);
  }

  getFilePath(assetId: string): string {
    this.assertValidAssetId(assetId);
    return join(this.uploadDir, assetId);
  }

  fileExists(assetId: string): boolean {
    this.assertValidAssetId(assetId);
    return existsSync(this.getFilePath(assetId));
  }

  private assertValidAssetId(assetId: string): void {
    if (!UUID_RE.test(assetId)) {
      throw new Error('Invalid asset ID: must be a UUID');
    }
  }
}
