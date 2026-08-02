import { Module } from '@nestjs/common';
import { CricketController } from './cricket.controller';
import { CricketService } from './cricket.service';
import { CRICKET_PROVIDER } from './cricket.interface';
import { MockCricketProvider } from './mock-cricket.provider';

/**
 * To go live: replace MockCricketProvider with a licensed CricketProvider
 * implementation bound to CRICKET_PROVIDER. Nothing else in the app needs to
 * change — controller, service, and Flutter client are provider-agnostic.
 */
@Module({
  controllers: [CricketController],
  providers: [
    CricketService,
    { provide: CRICKET_PROVIDER, useClass: MockCricketProvider },
  ],
  exports: [CricketService],
})
export class CricketModule {}
