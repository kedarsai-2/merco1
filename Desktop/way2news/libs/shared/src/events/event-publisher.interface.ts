export type DomainEvent<TPayload = Record<string, unknown>> = {
  name: string;
  payload: TPayload;
  occurredAt: string;
};

export interface EventPublisher {
  publish<TPayload>(event: DomainEvent<TPayload>): Promise<void>;
}

export interface EventSchema {
  name: string;
  version: string;
  fields: Array<{
    name: string;
    type: string;
    required: boolean;
    description?: string;
  }>;
}

export const EVENTS_DIR = 'events';
