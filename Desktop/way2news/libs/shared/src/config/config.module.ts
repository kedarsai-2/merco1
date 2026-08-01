import { Module } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { KafkaConfig } from '../events/kafka-event-bus';

export interface AppConfig {
  nodeEnv: string;
  port: number;
  corsOrigin: string[];
  jwt: {
    secret: string;
    algorithm: string;
    algorithms: string[];
    issuer?: string;
    audience?: string;
    expiration?: string;
    clockSkewSeconds?: number;
  };
  database: {
    host: string;
    port: number;
    database: string;
    user: string;
    password: string;
    poolMax: number;
  };
  kafka: KafkaConfig;
  rateLimit: {
    windowMs: number;
    max: number;
  };
  logLevel: string;
}

export const APP_CONFIG = 'APP_CONFIG';

@Module({})
export class ConfigModule {
  static forRoot() {
    return {
      module: ConfigModule,
      providers: [
        {
          provide: APP_CONFIG,
          useFactory: (configService: ConfigService): AppConfig => {
            const kafkaBrokers = configService
              .get<string>('KAFKA_BROKERS', 'localhost:9092')
              .split(',');

            return {
              nodeEnv: configService.get<string>('NODE_ENV', 'development'),
              port: parseInt(configService.get<string>('PORT', '3000'), 10),
              corsOrigin: configService
                .get<string>('CORS_ORIGIN', '*')
                .split(',')
                .map((origin: string) => origin.trim()),
              jwt: {
                secret: configService.get<string>('JWT_SECRET', ''),
                algorithm: configService.get<string>('JWT_ALGORITHM', 'HS256'),
                algorithms: configService
                  .get<string>('JWT_ALGORITHMS', 'HS256,RS256')
                  .split(',')
                  .map((algo: string) => algo.trim()),
                issuer: configService.get<string>('JWT_ISSUER'),
                audience: configService.get<string>('JWT_AUDIENCE'),
                expiration: configService.get<string>('JWT_EXPIRATION'),
                clockSkewSeconds: parseInt(
                  configService.get<string>('JWT_CLOCK_SKEW_SECONDS', '30'),
                  10,
                ),
              },
              database: {
                host: configService.get<string>('POSTGRES_HOST', 'localhost'),
                port: parseInt(configService.get<string>('POSTGRES_PORT', '5432'), 10),
                database: configService.get<string>('POSTGRES_DB', 'nexvaani'),
                user: configService.get<string>('POSTGRES_USER', 'postgres'),
                password: configService.get<string>('POSTGRES_PASSWORD', 'postgres'),
                poolMax: parseInt(configService.get<string>('POSTGRES_POOL_MAX', '20'), 10),
              },
              kafka: {
                brokers: kafkaBrokers,
                clientId: configService.get<string>('KAFKA_CLIENT_ID', 'nexvaani'),
                topicPrefix: configService.get<string>('KAFKA_TOPIC_PREFIX', 'nexvaani'),
                consumerConfig: {
                  groupId: configService.get<string>('KAFKA_CONSUMER_GROUP_ID', 'nexvaani'),
                },
              },
              rateLimit: {
                windowMs: parseInt(configService.get<string>('RATE_LIMIT_WINDOW_MS', '60000'), 10),
                max: parseInt(configService.get<string>('RATE_LIMIT_MAX', '100'), 10),
              },
              logLevel: configService.get<string>('LOG_LEVEL', 'info'),
            };
          },
          inject: [ConfigService],
        },
      ],
      exports: [APP_CONFIG],
    };
  }
}