import { Injectable } from '@nestjs/common';
import { LocalitiesRepository, LocalityRecord } from './localities.repository';

@Injectable()
export class LocalitiesService {
  constructor(private readonly localitiesRepository: LocalitiesRepository) {}

  listByMandal(mandalId: string): Promise<LocalityRecord[]> {
    return this.localitiesRepository.listByMandal(mandalId);
  }
}
