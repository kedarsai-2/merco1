import { Injectable } from '@nestjs/common';
import { DistrictRecord, RegionsRepository, StateRecord } from './regions.repository';

@Injectable()
export class RegionsService {
  constructor(private readonly regionsRepository: RegionsRepository) {}

  listDistricts(): Promise<DistrictRecord[]> {
    return this.regionsRepository.listDistricts();
  }

  listStates(): Promise<StateRecord[]> {
    return this.regionsRepository.listStates();
  }
}
