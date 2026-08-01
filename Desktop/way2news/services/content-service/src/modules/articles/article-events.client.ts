import { Injectable, Logger } from '@nestjs/common';
import { ArticleRecord } from '../articles/article.types';

@Injectable()
export class ArticleEventsClient {
  private readonly logger = new Logger(ArticleEventsClient.name);

  async notifyPublished(article: ArticleRecord): Promise<void> {
    const baseUrl = process.env.NOTIFICATION_SERVICE_URL ?? 'http://notification-service:3004/v1';
    const secret = process.env.INTERNAL_EVENTS_SECRET?.trim();

    try {
      const response = await fetch(`${baseUrl}/events/article-published`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          ...(secret ? { 'x-internal-events-secret': secret } : {}),
        },
        body: JSON.stringify({
          articleId: article.id,
          title: article.title,
          excerpt: article.excerpt ?? article.content.slice(0, 160),
          regionId: article.regionId,
          breaking: article.breaking,
        }),
      });

      if (!response.ok) {
        const text = await response.text();
        this.logger.warn(`article-published event failed (${response.status}): ${text}`);
      }
    } catch (error) {
      this.logger.warn(`article-published event error: ${error}`);
    }
  }
}
