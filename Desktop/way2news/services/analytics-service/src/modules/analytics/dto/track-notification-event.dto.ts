import { IsIn, IsUUID } from 'class-validator';

export class TrackNotificationEventDto {
  @IsUUID()
  notificationId!: string;

  @IsUUID()
  userId!: string;

  @IsIn(['push', 'email', 'sms'])
  channel!: 'push' | 'email' | 'sms';
}
