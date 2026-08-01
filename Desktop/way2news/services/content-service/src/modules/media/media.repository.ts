import { Inject, Injectable } from '@nestjs/common';
import { Pool } from 'pg';
import { PG_POOL } from '../database/database.constants';
import { MediaAssetRecord, MediaAssetStatus } from './media.types';

@Injectable()
export class MediaRepository {
  constructor(@Inject(PG_POOL) private readonly pool: Pool) {}

  async createPending(payload: {
    id: string;
    type: string;
    uploadedBy: string;
    fileName: string;
    mimeType: string;
    storageKey: string;
    url: string;
  }): Promise<MediaAssetRecord> {
    const result = await this.pool.query(
      `
      INSERT INTO media_assets (
        id, type, url, uploaded_by, status, mime_type, file_name, storage_key
      )
      VALUES ($1, $2, $3, $4, 'pending', $5, $6, $7)
      RETURNING
        id,
        article_id AS "articleId",
        type,
        url,
        mime_type AS "mimeType",
        file_name AS "fileName",
        storage_key AS "storageKey",
        status,
        uploaded_by AS "uploadedBy",
        created_at AS "createdAt";
      `,
      [
        payload.id,
        payload.type,
        payload.url,
        payload.uploadedBy,
        payload.mimeType,
        payload.fileName,
        payload.storageKey,
      ]
    );
    return result.rows[0] as MediaAssetRecord;
  }

  async findById(id: string): Promise<MediaAssetRecord | null> {
    const result = await this.pool.query(
      `
      SELECT
        id,
        article_id AS "articleId",
        type,
        url,
        mime_type AS "mimeType",
        file_name AS "fileName",
        storage_key AS "storageKey",
        status,
        uploaded_by AS "uploadedBy",
        created_at AS "createdAt"
      FROM media_assets
      WHERE id = $1;
      `,
      [id]
    );
    return (result.rows[0] as MediaAssetRecord | undefined) ?? null;
  }

  async markReady(id: string, articleId?: string): Promise<MediaAssetRecord | null> {
    const result = await this.pool.query(
      `
      UPDATE media_assets
      SET status = 'ready', article_id = COALESCE($2, article_id)
      WHERE id = $1 AND uploaded_by IS NOT NULL
      RETURNING
        id,
        article_id AS "articleId",
        type,
        url,
        mime_type AS "mimeType",
        file_name AS "fileName",
        storage_key AS "storageKey",
        status,
        uploaded_by AS "uploadedBy",
        created_at AS "createdAt";
      `,
      [id, articleId ?? null]
    );
    return (result.rows[0] as MediaAssetRecord | undefined) ?? null;
  }

  async updateStatus(id: string, status: MediaAssetStatus): Promise<void> {
    await this.pool.query(`UPDATE media_assets SET status = $2 WHERE id = $1`, [id, status]);
  }
}
