import { Module } from '@nestjs/common';
import { EVENT_PUBLISHER } from './events.constants';
import { KafkaEventPublisher } from './kafka-event.publisher';

@Module({
  providers: [
    KafkaEventPublisher,
    {
      provide: EVENT_PUBLISHER,
      useExisting: KafkaEventPublisher
    }
  ],
  exports: [EVENT_PUBLISHER]
})
export class EventsModule {}
