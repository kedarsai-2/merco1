import { Injectable } from '@nestjs/common';
import { CategoriesRepository, CategoryRecord } from './categories.repository';

@Injectable()
export class CategoriesService {
  constructor(private readonly categoriesRepository: CategoriesRepository) {}

  list(): Promise<CategoryRecord[]> {
    return this.categoriesRepository.list();
  }
}
