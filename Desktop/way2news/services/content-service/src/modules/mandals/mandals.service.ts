import { Injectable } from '@nestjs/common';
import { MandalRecord, MandalsRepository } from './mandals.repository';

@Injectable()
export class MandalsService {
  constructor(private readonly mandalsRepository: MandalsRepository) {}

  listByDistrict(districtId: string): Promise<MandalRecord[]> {
    return this.mandalsRepository.listByDistrict(districtId);
  }
}
