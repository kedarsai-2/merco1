import { IsIn, IsInt, IsOptional, IsString, MaxLength, Min } from 'class-validator';

export const ALLOWED_MIME_TYPES = [
  // Images
  'image/jpeg',
  'image/png',
  'image/webp',
  'image/gif',
  // Videos
  'video/mp4',
  'video/webm',
  'video/quicktime',
  // Audio
  'audio/mpeg',
  'audio/wav',
  'audio/ogg',
  // Documents
  'application/pdf',
] as const;

export const MAX_UPLOAD_SIZE = {
  image: 10 * 1024 * 1024,    // 10 MB
  video: 50 * 1024 * 1024,    // 50 MB
  audio: 20 * 1024 * 1024,    // 20 MB
  document: 10 * 1024 * 1024, // 10 MB
} as const;

export class PresignUploadDto {
  @IsString()
  @MaxLength(500)
  fileName!: string;

  @IsString()
  @IsIn(ALLOWED_MIME_TYPES as unknown as string[])
  mimeType!: string;

  @IsInt()
  @Min(1)
  contentLength!: number;

  @IsOptional()
  @IsIn(['image', 'video', 'audio', 'document'])
  type?: string;
}
