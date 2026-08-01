import { IsString } from 'class-validator';

export class IntrospectRequestDto {
  @IsString()
  token!: string;
}
