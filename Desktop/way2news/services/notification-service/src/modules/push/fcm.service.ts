import { Injectable, Logger } from '@nestjs/common';

type FcmMessage = {
  token: string;
  title: string;
  body: string;
  data?: Record<string, string>;
};

@Injectable()
export class FcmService {
  private readonly logger = new Logger(FcmService.name);

  isEnabled(): boolean {
    return Boolean(process.env.FCM_SERVER_KEY?.trim());
  }

  async send(message: FcmMessage): Promise<boolean> {
    const serverKey = process.env.FCM_SERVER_KEY?.trim();
    if (!serverKey) {
      this.logger.debug('FCM_SERVER_KEY not set — skipping push delivery');
      return false;
    }

    try {
      const response = await fetch('https://fcm.googleapis.com/fcm/send', {
        method: 'POST',
        headers: {
          Authorization: `key=${serverKey}`,
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({
          to: message.token,
          notification: {
            title: message.title,
            body: message.body,
          },
          data: message.data ?? {},
        }),
      });

      if (!response.ok) {
        const text = await response.text();
        this.logger.warn(`FCM delivery failed (${response.status}): ${text}`);
        return false;
      }

      return true;
    } catch (error) {
      this.logger.warn(`FCM delivery error: ${error}`);
      return false;
    }
  }
}
