import { Injectable, Inject } from '@nestjs/common';
import { Pool } from 'pg';
import { PG_POOL } from '../database/database.constants';
import {
  CreatePollInput,
  ListPollsFilter,
  PollOptionRecord,
  PollRecord,
  VoteAttemptResult
} from './poll.types';

const POLL_COLUMNS = `
  id,
  article_id AS "articleId",
  category,
  question,
  status,
  opens_at AS "opensAt",
  closes_at AS "closesAt",
  created_by AS "createdBy",
  created_at AS "createdAt",
  updated_at AS "updatedAt"
`;

@Injectable()
export class PollsRepository {
  constructor(@Inject(PG_POOL) private readonly pool: Pool) {}

  async findById(pollId: string): Promise<PollRecord | null> {
    const result = await this.pool.query(
      `SELECT ${POLL_COLUMNS} FROM polls WHERE id = $1;`,
      [pollId]
    );
    return (result.rows[0] as PollRecord) ?? null;
  }

  async list(filter: ListPollsFilter): Promise<PollRecord[]> {
    const conditions: string[] = [];
    const values: unknown[] = [];

    if (filter.articleId) {
      values.push(filter.articleId);
      conditions.push(`article_id = $${values.length}`);
    }
    if (filter.category) {
      values.push(filter.category);
      conditions.push(`category = $${values.length}`);
    }
    if (filter.status) {
      values.push(filter.status);
      conditions.push(`status = $${values.length}`);
    }

    const where = conditions.length > 0 ? `WHERE ${conditions.join(' AND ')}` : '';
    values.push(filter.limit);
    const limitParam = `$${values.length}`;
    values.push(filter.offset);
    const offsetParam = `$${values.length}`;

    const result = await this.pool.query(
      `
      SELECT ${POLL_COLUMNS}
      FROM polls
      ${where}
      ORDER BY created_at DESC
      LIMIT ${limitParam} OFFSET ${offsetParam};
      `,
      values
    );
    return result.rows as PollRecord[];
  }

  async findOptionsByPoll(pollId: string): Promise<PollOptionRecord[]> {
    const result = await this.pool.query(
      `
      SELECT id, poll_id AS "pollId", text, sort_order AS "sortOrder"
      FROM poll_options
      WHERE poll_id = $1
      ORDER BY sort_order ASC;
      `,
      [pollId]
    );
    return result.rows as PollOptionRecord[];
  }

  async optionBelongsToPoll(pollId: string, optionId: string): Promise<boolean> {
    const result = await this.pool.query(
      `SELECT 1 FROM poll_options WHERE id = $1 AND poll_id = $2 LIMIT 1;`,
      [optionId, pollId]
    );
    return (result.rowCount ?? 0) > 0;
  }

  async getVoteTally(pollId: string): Promise<Map<string, number>> {
    const result = await this.pool.query(
      `
      SELECT option_id AS "optionId", COUNT(*)::int AS count
      FROM poll_votes
      WHERE poll_id = $1
      GROUP BY option_id;
      `,
      [pollId]
    );
    const tally = new Map<string, number>();
    for (const row of result.rows as { optionId: string; count: number }[]) {
      tally.set(row.optionId, row.count);
    }
    return tally;
  }

  async getUserVote(pollId: string, userId: string): Promise<string | null> {
    const result = await this.pool.query(
      `SELECT option_id AS "optionId" FROM poll_votes WHERE poll_id = $1 AND user_id = $2 LIMIT 1;`,
      [pollId, userId]
    );
    return (result.rows[0]?.optionId as string | undefined) ?? null;
  }

  /// Atomically records a vote. The UNIQUE(poll_id, user_id) constraint is
  /// what makes this safe under concurrent duplicate submissions: only one
  /// concurrent INSERT for the same (poll, user) pair can ever succeed —
  /// the rest hit the ON CONFLICT DO NOTHING branch and fall through to
  /// reporting whichever vote actually won.
  async vote(pollId: string, optionId: string, userId: string): Promise<VoteAttemptResult> {
    const result = await this.pool.query(
      `
      INSERT INTO poll_votes(poll_id, option_id, user_id)
      VALUES ($1, $2, $3)
      ON CONFLICT (poll_id, user_id) DO NOTHING
      RETURNING option_id AS "optionId";
      `,
      [pollId, optionId, userId]
    );

    if ((result.rowCount ?? 0) > 0) {
      return { inserted: true, optionId: result.rows[0].optionId as string };
    }

    const existingOptionId = await this.getUserVote(pollId, userId);
    return { inserted: false, optionId: existingOptionId ?? optionId };
  }

  async createPoll(payload: CreatePollInput): Promise<string> {
    const client = await this.pool.connect();
    try {
      await client.query('BEGIN');

      const pollResult = await client.query(
        `
        INSERT INTO polls(article_id, category, question, status, opens_at, closes_at, created_by)
        VALUES ($1, $2, $3, $4, $5, $6, $7)
        RETURNING id;
        `,
        [
          payload.articleId ?? null,
          payload.category ?? null,
          payload.question,
          payload.status ?? 'draft',
          payload.opensAt ?? null,
          payload.closesAt ?? null,
          payload.createdBy
        ]
      );
      const pollId = pollResult.rows[0].id as string;

      for (let i = 0; i < payload.options.length; i++) {
        await client.query(
          `INSERT INTO poll_options(poll_id, text, sort_order) VALUES ($1, $2, $3);`,
          [pollId, payload.options[i].text, i]
        );
      }

      await client.query('COMMIT');
      return pollId;
    } catch (error) {
      await client.query('ROLLBACK');
      throw error;
    } finally {
      client.release();
    }
  }
}
