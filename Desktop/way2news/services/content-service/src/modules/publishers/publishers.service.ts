import { Injectable, NotFoundException } from '@nestjs/common';
import { PublishersRepository } from './publishers.repository';
import { CreatePublisherPayload, PublisherRecord, UpdatePublisherPayload } from './publisher.types';

@Injectable()
export class PublishersService {
  constructor(private readonly repository: PublishersRepository) {}

  list(): Promise<PublisherRecord[]> {
    return this.repository.list();
  }

  async findById(id: string): Promise<PublisherRecord> {
    const publisher = await this.repository.findById(id);
    if (!publisher) throw new NotFoundException(`Publisher ${id} not found`);
    return publisher;
  }

  create(payload: CreatePublisherPayload): Promise<PublisherRecord> {
    return this.repository.create(payload);
  }

  async update(id: string, payload: UpdatePublisherPayload): Promise<PublisherRecord> {
    const updated = await this.repository.update(id, payload);
    if (!updated) throw new NotFoundException(`Publisher ${id} not found`);
    return updated;
  }
}
