import { IsIn, IsOptional, IsString, IsUUID } from 'class-validator';

export class ListPollsQueryDto {
  @IsOptional()
  @IsUUID()
  articleId?: string;

  @IsOptional()
  @IsString()
  category?: string;

  @IsOptional()
  @IsIn(['draft', 'active', 'closed'])
  status?: 'draft' | 'active' | 'closed';

  @IsOptional()
  @IsString()
  limit?: string;

  @IsOptional()
  @IsString()
  offset?: string;
}
