import { Controller, Get, Module } from '@nestjs/common';
import { MetricsService } from './metrics.module';

@Controller('metrics')
export class MetricsController {
  constructor(private readonly metrics: MetricsService) {}

  @Get()
  getMetrics() {
    return this.metrics.getMetrics();
  }
}
