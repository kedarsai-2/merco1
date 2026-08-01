import { IsIn, IsOptional, IsString, MinLength } from 'class-validator';

export class TokenRequestDto {
  @IsIn(['password', 'refresh_token', 'client_credentials'])
  grant_type!: 'password' | 'refresh_token' | 'client_credentials';

  @IsOptional()
  @IsString()
  username?: string;

  @IsOptional()
  @IsString()
  @MinLength(6)
  password?: string;

  @IsOptional()
  @IsString()
  refresh_token?: string;

  @IsOptional()
  @IsString()
  client_id?: string;

  @IsOptional()
  @IsString()
  client_secret?: string;

  @IsOptional()
  @IsString()
  scope?: string;
}
