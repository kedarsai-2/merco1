import { Injectable, NotFoundException } from '@nestjs/common';
import {
  MagazineEdition,
  MagazineEditionWithArticles,
  MagazinesRepository,
} from './magazines.repository';

@Injectable()
export class MagazinesService {
  constructor(private readonly magazinesRepository: MagazinesRepository) {}

  listShelf(): Promise<MagazineEdition[]> {
    return this.magazinesRepository.listShelf();
  }

  listEditions(slug: string): Promise<MagazineEdition[]> {
    return this.magazinesRepository.listEditions(slug);
  }

  async getEdition(
    slug: string,
    editionId: string
  ): Promise<MagazineEditionWithArticles> {
    const edition = await this.magazinesRepository.getEdition(slug, editionId);
    if (!edition) throw new NotFoundException('Magazine edition not found');
    return edition;
  }
}
