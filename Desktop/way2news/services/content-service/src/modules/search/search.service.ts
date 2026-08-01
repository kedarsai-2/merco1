import { Inject, Injectable, Logger } from '@nestjs/common';
import { OPEN_SEARCH_CLIENT, OpenSearchClient } from './search.client';

export type SearchResult = {
  articles: Record<string, unknown>[];
  nextCursor: string | null;
};

@Injectable()
export class SearchService {
  private readonly logger = new Logger(SearchService.name);

  constructor(@Inject(OPEN_SEARCH_CLIENT) private readonly openSearchClient: OpenSearchClient) {}

  async search(params: { query: string; regionId?: string; limit: number; cursor?: string; likedByUserId?: string }): Promise<SearchResult> {
    this.logger.log(JSON.stringify({
      event: 'search_request',
      action: 'search',
      query: params.query,
      regionId: params.regionId ?? null,
      limit: params.limit,
      timestamp: new Date().toISOString()
    }));

    const result = await this.openSearchClient.searchArticles(params);

    this.logger.log(JSON.stringify({
      event: 'search_response',
      action: 'search',
      query: params.query,
      resultsCount: result.articles.length,
      hasNextCursor: result.nextCursor !== null,
      timestamp: new Date().toISOString()
    }));

    return result;
  }

  async suggestions(query: string, limit: number): Promise<string[]> {
    this.logger.log(JSON.stringify({
      event: 'search_request',
      action: 'suggestions',
      query,
      limit,
      timestamp: new Date().toISOString()
    }));

    const result = await this.openSearchClient.searchSuggestions(query, limit);

    this.logger.log(JSON.stringify({
      event: 'search_response',
      action: 'suggestions',
      query,
      suggestionsCount: result.length,
      timestamp: new Date().toISOString()
    }));

    return result;
  }
}
