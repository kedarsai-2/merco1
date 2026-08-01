import {
  BadRequestException,
  Inject,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { EVENT_PUBLISHER } from '../events/events.constants';
import { EventPublisher } from '../events/event-publisher.interface';
import { CreateSubscriptionDto } from './dto/create-subscription.dto';
import { ListSubscriptionsQueryDto } from './dto/list-subscriptions-query.dto';
import { RecordPaymentDto } from './dto/record-payment.dto';
import { MonetizationRepository } from './monetization.repository';
import { PaymentRecord, PlanRecord, SubscriptionRecord } from './monetization.types';

@Injectable()
export class MonetizationService {
  constructor(
    private readonly monetizationRepository: MonetizationRepository,
    @Inject(EVENT_PUBLISHER) private readonly eventPublisher: EventPublisher
  ) {}

  async listPlans(): Promise<PlanRecord[]> {
    return this.monetizationRepository.listPlans();
  }

  async subscribe(payload: CreateSubscriptionDto): Promise<SubscriptionRecord> {
    const plan = await this.monetizationRepository.getPlanById(payload.planId);
    if (!plan || !plan.active) {
      throw new NotFoundException(`Plan ${payload.planId} not found`);
    }

    const subscription = await this.monetizationRepository.createSubscription({
      userId: payload.userId,
      planId: payload.planId
    });

    await this.eventPublisher.publish({
      name: 'user.subscribed',
      payload: {
        userId: subscription.userId,
        subscriptionId: subscription.id,
        planId: subscription.planId
      },
      occurredAt: new Date().toISOString()
    });

    return subscription;
  }

  async listSubscriptions(query: ListSubscriptionsQueryDto): Promise<SubscriptionRecord[]> {
    return this.monetizationRepository.listSubscriptions(query.userId);
  }

  async cancelSubscription(id: string): Promise<SubscriptionRecord> {
    const subscription = await this.monetizationRepository.getSubscriptionById(id);
    if (!subscription) {
      throw new NotFoundException(`Subscription ${id} not found`);
    }
    if (subscription.status === 'canceled') {
      throw new BadRequestException(`Subscription ${id} is already canceled`);
    }

    const canceled = await this.monetizationRepository.cancelSubscription(id);
    if (!canceled) {
      throw new NotFoundException(`Subscription ${id} not found`);
    }

    return canceled;
  }

  async recordPayment(payload: RecordPaymentDto): Promise<PaymentRecord> {
    const subscription = await this.monetizationRepository.getSubscriptionById(payload.subscriptionId);
    if (!subscription) {
      throw new NotFoundException(`Subscription ${payload.subscriptionId} not found`);
    }

    const payment = await this.monetizationRepository.recordPayment(payload);

    if (payment.status === 'completed') {
      await this.eventPublisher.publish({
        name: 'payment.completed',
        payload: {
          paymentId: payment.id,
          subscriptionId: payment.subscriptionId,
          amountInr: payment.amountInr,
          userId: subscription.userId
        },
        occurredAt: new Date().toISOString()
      });
    }

    return payment;
  }
}
