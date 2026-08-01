export type DomainEvent<TPayload = Record<string, unknown>> = {
  name: string;
  payload: TPayload;
  occurredAt: string;
};

export interface EventPublisher {
  publish<TPayload>(event: DomainEvent<TPayload>): Promise<void>;
}
