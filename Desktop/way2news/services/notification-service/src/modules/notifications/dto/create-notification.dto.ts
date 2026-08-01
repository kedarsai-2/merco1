import { IsIn, IsOptional, IsString, IsUUID, Length } from 'class-validator';
import { NotificationChannel } from '../notification.types';

export class CreateNotificationDto {
  @IsUUID()
  userId!: string;

  @IsOptional()
  @IsUUID()
  articleId?: string;

  @IsString()
  @Length(3, 120)
  title!: string;

  @IsString()
  @Length(5, 500)
  message!: string;

  @IsIn(['push', 'email', 'sms'])
  channel!: NotificationChannel;
}
