import { Body, Controller, Get, Param, Patch, Post, Query } from '@nestjs/common';
import { Roles } from '../../common/auth/roles.decorator';
import { CreateSubscriptionDto } from './dto/create-subscription.dto';
import { ListSubscriptionsQueryDto } from './dto/list-subscriptions-query.dto';
import { RecordPaymentDto } from './dto/record-payment.dto';
import { MonetizationService } from './monetization.service';

@Controller()
export class MonetizationController {
  constructor(private readonly monetizationService: MonetizationService) {}

  @Roles('user', 'admin')
  @Get('plans')
  listPlans() {
    return this.monetizationService.listPlans();
  }

  @Roles('user', 'admin')
  @Post('subscriptions')
  subscribe(@Body() payload: CreateSubscriptionDto) {
    return this.monetizationService.subscribe(payload);
  }

  @Roles('user', 'admin')
  @Get('subscriptions')
  listSubscriptions(@Query() query: ListSubscriptionsQueryDto) {
    return this.monetizationService.listSubscriptions(query);
  }

  @Roles('user', 'admin')
  @Patch('subscriptions/:id/cancel')
  cancelSubscription(@Param('id') id: string) {
    return this.monetizationService.cancelSubscription(id);
  }

  @Roles('service', 'admin')
  @Post('payments')
  recordPayment(@Body() payload: RecordPaymentDto) {
    return this.monetizationService.recordPayment(payload);
  }
}
