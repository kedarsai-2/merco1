import { IsNotEmpty, IsString } from 'class-validator';

export class UnregisterDeviceTokenDto {
  @IsNotEmpty()
  @IsString()
  token!: string;
}
