import { Injectable, Logger, OnModuleDestroy, OnModuleInit } from '@nestjs/common';
import { ArticlesService } from '../articles/articles.service';

const POLL_INTERVAL_MS = 60_000; // check every 60 s

@Injectable()
export class SchedulerService implements OnModuleInit, OnModuleDestroy {
  private readonly logger = new Logger(SchedulerService.name);
  private timer: ReturnType<typeof setInterval> | null = null;

  constructor(private readonly articlesService: ArticlesService) {}

  onModuleInit(): void {
    // Skip in test environments to avoid open handles
    if (process.env.NODE_ENV === 'test') return;
    this.timer = setInterval(() => void this.tick(), POLL_INTERVAL_MS);
    this.logger.log('Scheduled-publish poller started');
  }

  onModuleDestroy(): void {
    if (this.timer) {
      clearInterval(this.timer);
      this.timer = null;
    }
  }

  async tick(): Promise<void> {
    try {
      const count = await this.articlesService.publishDueScheduled();
      if (count > 0) {
        this.logger.log(`Scheduled publisher: published ${count} article(s)`);
      }
    } catch (err) {
      this.logger.error(`Scheduled publisher error: ${err}`);
    }
  }
}
