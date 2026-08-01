import {
  ArgumentsHost,
  Catch,
  ExceptionFilter,
  HttpException,
  HttpStatus,
  Logger
} from '@nestjs/common';
import { Request, Response } from 'express';

@Catch()
export class GlobalExceptionFilter implements ExceptionFilter {
  private readonly logger = new Logger(GlobalExceptionFilter.name);

  catch(exception: unknown, host: ArgumentsHost): void {
    const ctx = host.switchToHttp();
    const response = ctx.getResponse<Response>();
    const request = ctx.getRequest<Request>();

    const status =
      exception instanceof HttpException
        ? exception.getStatus()
        : HttpStatus.INTERNAL_SERVER_ERROR;

    const requestId = (request.headers['x-request-id'] as string) ?? 'unknown';
    const path = request.url;
    const timestamp = new Date().toISOString();

    const message =
      exception instanceof HttpException
        ? this.extractMessage(exception)
        : 'Internal server error';

    if (status >= 500) {
      this.logger.error(
        JSON.stringify({
          requestId,
          path,
          method: request.method,
          status,
          message,
          stack: exception instanceof Error ? exception.stack : undefined
        })
      );
    } else {
      this.logger.warn(
        JSON.stringify({ requestId, path, method: request.method, status, message })
      );
    }

    response.status(status).json({
      statusCode: status,
      timestamp,
      path,
      message
    });
  }

  private extractMessage(exception: HttpException): string {
    const response = exception.getResponse();
    if (typeof response === 'string') return response;
    if (typeof response === 'object' && response !== null) {
      const resp = response as Record<string, unknown>;
      if (Array.isArray(resp['message'])) return (resp['message'] as string[]).join('; ');
      if (typeof resp['message'] === 'string') return resp['message'];
    }
    return exception.message;
  }
}
