import { IsOptional, IsUUID } from 'class-validator';

export class ConfirmUploadDto {
  @IsUUID()
  assetId!: string;

  @IsOptional()
  @IsUUID()
  articleId?: string;
}
