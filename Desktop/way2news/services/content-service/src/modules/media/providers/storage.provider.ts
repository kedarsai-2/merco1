import { PresignResult } from '../media.types';

export const STORAGE_PROVIDER = Symbol('STORAGE_PROVIDER');

export interface StorageProvider {
  presignUpload(params: {
    assetId: string;
    fileName: string;
    mimeType: string;
    contentLength: number;
  }): Promise<PresignResult>;

  saveLocalUpload?(assetId: string, body: Buffer): Promise<void>;
}
