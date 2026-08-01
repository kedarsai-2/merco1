import { BadRequestException } from '@nestjs/common';

/**
 * Opaque keyset-pagination cursor for the feed's ranked results.
 *
 * `asOf` freezes the "now" used for the time-decayed recommendation score
 * across every page of one pagination session — without it, the score
 * recomputes against the real current time on each request and the keyset
 * comparison (`score < cursor.score`) would drift, silently skipping or
 * repeating rows between pages.
 */
export type FeedCursor = {
  v: 1;
  asOf: string;
  score: number;
  id: string;
};

const UUID_RE = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

export function encodeFeedCursor(cursor: FeedCursor): string {
  return Buffer.from(JSON.stringify(cursor), 'utf8').toString('base64url');
}

export function decodeFeedCursor(raw: string): FeedCursor {
  let parsed: unknown;
  try {
    parsed = JSON.parse(Buffer.from(raw, 'base64url').toString('utf8'));
  } catch {
    throw new BadRequestException('Invalid feed cursor');
  }

  if (
    typeof parsed !== 'object' ||
    parsed === null ||
    (parsed as FeedCursor).v !== 1 ||
    typeof (parsed as FeedCursor).asOf !== 'string' ||
    Number.isNaN(Date.parse((parsed as FeedCursor).asOf)) ||
    typeof (parsed as FeedCursor).score !== 'number' ||
    !Number.isFinite((parsed as FeedCursor).score) ||
    typeof (parsed as FeedCursor).id !== 'string' ||
    !UUID_RE.test((parsed as FeedCursor).id)
  ) {
    throw new BadRequestException('Invalid feed cursor');
  }

  return parsed as FeedCursor;
}
