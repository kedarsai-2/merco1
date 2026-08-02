import { Injectable, NotFoundException } from '@nestjs/common';
import { JobRecord, JobsRepository, ListJobsParams } from './jobs.repository';

@Injectable()
export class JobsService {
  constructor(private readonly jobsRepository: JobsRepository) {}

  list(params: ListJobsParams): Promise<JobRecord[]> {
    return this.jobsRepository.list(params);
  }

  async findById(id: string): Promise<JobRecord> {
    const job = await this.jobsRepository.findById(id);
    if (!job) throw new NotFoundException('Job not found');
    return job;
  }
}
