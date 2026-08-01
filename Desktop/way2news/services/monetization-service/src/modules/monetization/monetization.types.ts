export type BillingCycle = 'monthly' | 'yearly';
export type SubscriptionStatus = 'active' | 'trialing' | 'canceled' | 'past_due';
export type PaymentStatus = 'completed' | 'failed' | 'refunded';

export type PlanRecord = {
  id: string;
  code: string;
  name: string;
  priceInr: number;
  billingCycle: BillingCycle;
  active: boolean;
  createdAt: string;
};

export type SubscriptionRecord = {
  id: string;
  userId: string;
  planId: string;
  status: SubscriptionStatus;
  stripeSubscriptionId: string | null;
  startedAt: string;
  endsAt: string | null;
  canceledAt: string | null;
  createdAt: string;
  updatedAt: string;
};

export type PaymentRecord = {
  id: string;
  subscriptionId: string;
  amountInr: number;
  status: PaymentStatus;
  paymentProvider: string;
  providerPaymentId: string;
  createdAt: string;
};
