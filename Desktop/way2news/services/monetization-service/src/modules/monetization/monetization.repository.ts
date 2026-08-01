import { Inject, Injectable } from '@nestjs/common';
import { Pool } from 'pg';
import { PG_POOL } from '../database/database.constants';
import {
  PaymentRecord,
  PlanRecord,
  SubscriptionRecord
} from './monetization.types';

@Injectable()
export class MonetizationRepository {
  constructor(@Inject(PG_POOL) private readonly pool: Pool) {}

  async initSchema(): Promise<void> {
    await this.pool.query('CREATE EXTENSION IF NOT EXISTS pgcrypto;');

    await this.pool.query(`
      CREATE TABLE IF NOT EXISTS subscription_plans (
        id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
        code VARCHAR(50) UNIQUE NOT NULL,
        name VARCHAR(120) NOT NULL,
        price_inr INTEGER NOT NULL,
        billing_cycle VARCHAR(20) NOT NULL,
        active BOOLEAN NOT NULL DEFAULT TRUE,
        created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
      );
    `);

    await this.pool.query(`
      CREATE TABLE IF NOT EXISTS subscriptions (
        id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
        user_id UUID NOT NULL,
        plan_id UUID NOT NULL REFERENCES subscription_plans(id),
        status VARCHAR(20) NOT NULL DEFAULT 'active',
        stripe_subscription_id VARCHAR(255),
        started_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
        ends_at TIMESTAMPTZ,
        canceled_at TIMESTAMPTZ,
        created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
        updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
      );
    `);

    await this.pool.query(`
      CREATE TABLE IF NOT EXISTS payments (
        id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
        subscription_id UUID NOT NULL REFERENCES subscriptions(id),
        amount_inr INTEGER NOT NULL,
        status VARCHAR(20) NOT NULL,
        payment_provider VARCHAR(50) NOT NULL,
        provider_payment_id VARCHAR(120) NOT NULL,
        created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
      );
    `);

    await this.pool.query(`
      CREATE INDEX IF NOT EXISTS idx_subscriptions_user_id
      ON subscriptions(user_id);
    `);

    await this.pool.query(`
      CREATE INDEX IF NOT EXISTS idx_subscriptions_status
      ON subscriptions(status);
    `);

    await this.seedDefaultPlans();
  }

  async listPlans(): Promise<PlanRecord[]> {
    const result = await this.pool.query(`
      SELECT
        id, code, name,
        price_inr AS "priceInr",
        billing_cycle AS "billingCycle",
        active,
        created_at AS "createdAt"
      FROM subscription_plans
      WHERE active = TRUE
      ORDER BY price_inr ASC;
    `);
    return result.rows as PlanRecord[];
  }

  async getPlanById(id: string): Promise<PlanRecord | null> {
    const result = await this.pool.query(
      `
      SELECT
        id, code, name,
        price_inr AS "priceInr",
        billing_cycle AS "billingCycle",
        active,
        created_at AS "createdAt"
      FROM subscription_plans
      WHERE id = $1;
      `,
      [id]
    );
    return (result.rows[0] as PlanRecord | undefined) ?? null;
  }

  async createSubscription(params: {
    userId: string;
    planId: string;
  }): Promise<SubscriptionRecord> {
    const result = await this.pool.query(
      `
      INSERT INTO subscriptions(user_id, plan_id, status)
      VALUES ($1, $2, 'active')
      RETURNING
        id,
        user_id AS "userId",
        plan_id AS "planId",
        status,
        stripe_subscription_id AS "stripeSubscriptionId",
        started_at AS "startedAt",
        ends_at AS "endsAt",
        canceled_at AS "canceledAt",
        created_at AS "createdAt",
        updated_at AS "updatedAt";
      `,
      [params.userId, params.planId]
    );
    return result.rows[0] as SubscriptionRecord;
  }

  async listSubscriptions(userId?: string): Promise<SubscriptionRecord[]> {
    const result = userId
      ? await this.pool.query(
          `
          SELECT
            id,
            user_id AS "userId",
            plan_id AS "planId",
            status,
            stripe_subscription_id AS "stripeSubscriptionId",
            started_at AS "startedAt",
            ends_at AS "endsAt",
            canceled_at AS "canceledAt",
            created_at AS "createdAt",
            updated_at AS "updatedAt"
          FROM subscriptions
          WHERE user_id = $1
          ORDER BY created_at DESC;
          `,
          [userId]
        )
      : await this.pool.query(`
          SELECT
            id,
            user_id AS "userId",
            plan_id AS "planId",
            status,
            stripe_subscription_id AS "stripeSubscriptionId",
            started_at AS "startedAt",
            ends_at AS "endsAt",
            canceled_at AS "canceledAt",
            created_at AS "createdAt",
            updated_at AS "updatedAt"
          FROM subscriptions
          ORDER BY created_at DESC;
        `);

    return result.rows as SubscriptionRecord[];
  }

  async getSubscriptionById(id: string): Promise<SubscriptionRecord | null> {
    const result = await this.pool.query(
      `
      SELECT
        id,
        user_id AS "userId",
        plan_id AS "planId",
        status,
        stripe_subscription_id AS "stripeSubscriptionId",
        started_at AS "startedAt",
        ends_at AS "endsAt",
        canceled_at AS "canceledAt",
        created_at AS "createdAt",
        updated_at AS "updatedAt"
      FROM subscriptions
      WHERE id = $1;
      `,
      [id]
    );
    return (result.rows[0] as SubscriptionRecord | undefined) ?? null;
  }

  async cancelSubscription(id: string): Promise<SubscriptionRecord | null> {
    const result = await this.pool.query(
      `
      UPDATE subscriptions
      SET status = 'canceled', canceled_at = NOW(), updated_at = NOW()
      WHERE id = $1
      RETURNING
        id,
        user_id AS "userId",
        plan_id AS "planId",
        status,
        stripe_subscription_id AS "stripeSubscriptionId",
        started_at AS "startedAt",
        ends_at AS "endsAt",
        canceled_at AS "canceledAt",
        created_at AS "createdAt",
        updated_at AS "updatedAt";
      `,
      [id]
    );
    return (result.rows[0] as SubscriptionRecord | undefined) ?? null;
  }

  async recordPayment(params: {
    subscriptionId: string;
    amountInr: number;
    status: 'completed' | 'failed' | 'refunded';
    paymentProvider: string;
    providerPaymentId: string;
  }): Promise<PaymentRecord> {
    const result = await this.pool.query(
      `
      INSERT INTO payments(
        subscription_id, amount_inr, status, payment_provider, provider_payment_id
      )
      VALUES ($1, $2, $3, $4, $5)
      RETURNING
        id,
        subscription_id AS "subscriptionId",
        amount_inr AS "amountInr",
        status,
        payment_provider AS "paymentProvider",
        provider_payment_id AS "providerPaymentId",
        created_at AS "createdAt";
      `,
      [
        params.subscriptionId,
        params.amountInr,
        params.status,
        params.paymentProvider,
        params.providerPaymentId
      ]
    );
    return result.rows[0] as PaymentRecord;
  }

  private async seedDefaultPlans(): Promise<void> {
    await this.pool.query(`
      INSERT INTO subscription_plans(code, name, price_inr, billing_cycle, active)
      VALUES
        ('premium_monthly', 'Premium Monthly', 199, 'monthly', TRUE),
        ('premium_yearly', 'Premium Yearly', 1999, 'yearly', TRUE)
      ON CONFLICT (code) DO NOTHING;
    `);
  }
}
