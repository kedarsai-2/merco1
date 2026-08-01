import { Module } from '@nestjs/common';
import { DatabaseModule } from '../database/database.module';
import { MediaController } from './media.controller';
import { MediaService } from './media.service';
import { MediaRepository } from './media.repository';
import { LocalStorageProvider } from './providers/local.storage.provider';

@Module({
  imports: [DatabaseModule],
  controllers: [MediaController],
  providers: [MediaService, MediaRepository, LocalStorageProvider],
  exports: [MediaService],
})
export class MediaModule {}
