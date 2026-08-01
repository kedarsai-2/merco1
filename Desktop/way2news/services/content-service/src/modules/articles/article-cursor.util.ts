import { BadRequestException } from '@nestjs/common';

/**
 * Opaque keyset-pagination cursor for the article list. `id` breaks ties
 * between rows sharing the same `createdAt` (e.g. a bulk import) — sorting
 * on `createdAt` alone, as this used to, can silently skip or repeat rows
 * across pages whenever two articles share a timestamp.
 */
export type ArticleCursor = {
  v: 1;
  createdAt: string;
  id: string;
};

const UUID_RE = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

export function encodeArticleCursor(cursor: ArticleCursor): string {
  return Buffer.from(JSON.stringify(cursor), 'utf8').toString('base64url');
}

export function decodeArticleCursor(raw: string): ArticleCursor {
  let parsed: unknown;
  try {
    parsed = JSON.parse(Buffer.from(raw, 'base64url').toString('utf8'));
  } catch {
    throw new BadRequestException('Invalid article cursor');
  }

  if (
    typeof parsed !== 'object' ||
    parsed === null ||
    (parsed as ArticleCursor).v !== 1 ||
    typeof (parsed as ArticleCursor).createdAt !== 'string' ||
    Number.isNaN(Date.parse((parsed as ArticleCursor).createdAt)) ||
    typeof (parsed as ArticleCursor).id !== 'string' ||
    !UUID_RE.test((parsed as ArticleCursor).id)
  ) {
    throw new BadRequestException('Invalid article cursor');
  }

  return parsed as ArticleCursor;
}
