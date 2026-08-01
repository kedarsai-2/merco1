import { Global, Module } from '@nestjs/common';
import { KafkaEventBus } from './kafka-event-bus';
import { EVENT_PUBLISHER } from './events.constants';

@Global()
@Module({
  providers: [
    KafkaEventBus,
    {
      provide: EVENT_PUBLISHER,
      useExisting: KafkaEventBus,
    },
  ],
  exports: [EVENT_PUBLISHER],
})
export class EventsModule {}
