import { Injectable, Module } from '@nestjs/common';

export interface CircuitBreakerConfig {
  failureThreshold: number;
  resetTimeoutMs: number;
  monitoringPeriodMs: number;
}

export type CircuitBreakerState = 'CLOSED' | 'OPEN' | 'HALF_OPEN';

@Injectable()
export class CircuitBreaker {
  private failures = 0;
  private successes = 0;
  private state: CircuitBreakerState = 'CLOSED';
  private openedAt?: number;
  private readonly logger = console;

  constructor(
    private readonly name: string,
    private readonly config: CircuitBreakerConfig,
  ) {}

  async execute<T>(fn: () => Promise<T>): Promise<T> {
    if (this.state === 'OPEN') {
      if (this.shouldAttemptReset()) {
        this.state = 'HALF_OPEN';
      } else {
        throw new CircuitBreakerOpenError(this.name, this.openedAt);
      }
    }

    try {
      const result = await fn();
      this.onSuccess();
      return result;
    } catch (error) {
      this.onFailure();
      throw error;
    }
  }

  getState(): CircuitBreakerState {
    return this.state;
  }

  getStats() {
    return {
      state: this.state,
      failures: this.failures,
      successes: this.successes,
      openedAt: this.openedAt,
    };
  }

  private onSuccess() {
    this.failures = 0;
    this.successes++;
    if (this.state === 'HALF_OPEN') {
      this.state = 'CLOSED';
      this.openedAt = undefined;
    }
  }

  private onFailure() {
    this.failures++;
    this.successes = 0;

    if (this.state === 'HALF_OPEN') {
      this.trip();
    } else if (this.failures >= this.config.failureThreshold) {
      this.trip();
    }
  }

  private trip(): void {
    this.state = 'OPEN';
    this.openedAt = Date.now();
    this.logger.warn(`Circuit breaker ${this.name} OPEN`);
  }

  private shouldAttemptReset(): boolean {
    if (!this.openedAt) return false;
    return Date.now() - this.openedAt >= this.config.resetTimeoutMs;
  }

  static default(name: string): CircuitBreaker {
    return new CircuitBreaker(name, {
      failureThreshold: 5,
      resetTimeoutMs: 30000,
      monitoringPeriodMs: 60000,
    });
  }
}

export class CircuitBreakerOpenError extends Error {
  constructor(
    public readonly name: string,
    public readonly openedAt?: number,
  ) {
    super(`Circuit breaker ${name} is open`);
    this.name = 'CircuitBreakerOpenError';
  }
}

export { Module };
