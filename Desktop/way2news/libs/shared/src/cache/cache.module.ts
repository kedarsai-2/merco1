import { Module } from '@nestjs/common';
import { BullModule } from '@nestjs/bull';

@Module({})
export class CacheModule {
  static forRoot() {
    const host = process.env.REDIS_HOST ?? 'localhost';
    const port = parseInt(process.env.REDIS_PORT ?? '6379', 10);
    const password = process.env.REDIS_PASSWORD;
    const redisUrl = password
      ? `redis://:${encodeURIComponent(password)}@${host}:${port}`
      : `redis://${host}:${port}`;

    return {
      module: CacheModule,
      imports: [
        BullModule.forRoot({
          url: redisUrl,
        }),
      ],
      exports: [],
    };
  }
}
