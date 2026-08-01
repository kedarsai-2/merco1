import { Injectable, NotFoundException } from '@nestjs/common';
import { CommentsRepository } from './comments.repository';

@Injectable()
export class CommentsService {
  constructor(private readonly commentsRepository: CommentsRepository) {}

  async create(
    articleId: string,
    authorId: string,
    body: string
  ) {
    if (!(await this.commentsRepository.articleExists(articleId))) {
      throw new NotFoundException(`Article ${articleId} not found`);
    }
    return this.commentsRepository.create({ articleId, authorId, body });
  }

  async getByArticle(articleId: string, limit?: number, offset?: number) {
    return this.commentsRepository.findByArticle(
      articleId,
      limit ?? 50,
      offset ?? 0
    );
  }
}
