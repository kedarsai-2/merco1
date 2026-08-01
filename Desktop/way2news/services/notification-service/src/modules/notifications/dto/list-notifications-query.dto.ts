import { IsIn, IsOptional } from 'class-validator';
import { NotificationChannel, NotificationStatus } from '../notification.types';

export class ListNotificationsQueryDto {
  @IsOptional()
  @IsIn(['push', 'email', 'sms'])
  channel?: NotificationChannel;

  @IsOptional()
  @IsIn(['pending', 'sent', 'failed'])
  status?: NotificationStatus;
}
