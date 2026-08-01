import { Injectable } from '@nestjs/common';
import { ReactionsRepository } from './reactions.repository';

@Injectable()
export class ReactionsService {
  constructor(private readonly reactionsRepository: ReactionsRepository) {}

  like(userId: string, articleId: string) {
    return this.reactionsRepository.like(userId, articleId);
  }

  unlike(userId: string, articleId: string) {
    return this.reactionsRepository.unlike(userId, articleId);
  }
}
