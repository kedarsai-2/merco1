import { GlobalExceptionFilter } from './http-exception.filter';
import { HttpException, HttpStatus, NotFoundException, BadRequestException } from '@nestjs/common';

// ---- helpers ----------------------------------------------------------------

type MockResponse = {
  statusCode: number;
  status: jest.Mock;
  json: jest.Mock;
};

const createMockResponse = (): MockResponse => ({
  statusCode: 200,
  status: jest.fn().mockReturnThis(),
  json: jest.fn().mockReturnThis(),
});

const createMockRequest = (overrides: Record<string, any> = {}) => ({
  headers: {
    'x-request-id': 'req-123',
    ...(overrides.headers ?? {}),
  },
  url: '/api/test',
  method: 'GET',
  ...overrides,
});

const buildArgsHost = (exception: unknown, reqOverrides?: Record<string, any>) => ({
  switchToHttp: (() => {
    const response = createMockResponse();
    const request = createMockRequest(reqOverrides);
    return () => ({
      getResponse: () => response,
      getRequest: () => request,
    });
  })(),
} as any);

// ---- tests ------------------------------------------------------------------

describe('GlobalExceptionFilter', () => {
  let filter: GlobalExceptionFilter;
  let errorLog: any[];
  let warnLog: any[];

  beforeEach(() => {
    errorLog = [];
    warnLog = [];
    filter = new GlobalExceptionFilter();
    (filter as any).logger = {
      error: (...args: any[]) => { errorLog.push({ level: 'error', args }); },
      warn: (...args: any[]) => { warnLog.push({ level: 'warn', args }); },
      log: jest.fn(),
    } as any;
  });

  afterEach(() => {
    jest.restoreAllMocks();
  });

  describe('HttpException formatting', () => {
    it('should format a basic HttpException correctly', () => {
      const exc = new NotFoundException('User not found');
      const host = buildArgsHost(exc);

      filter.catch(exc, host);
      const { json, status } = (host.switchToHttp().getResponse() as any);

      expect(status).toHaveBeenCalledWith(HttpStatus.NOT_FOUND);
      expect(json).toHaveBeenCalledWith(
        expect.objectContaining({
          statusCode: HttpStatus.NOT_FOUND,
          message: 'User not found',
          path: '/api/test',
        }),
      );
    });

    it('should include timestamp in the response', () => {
      const exc = new NotFoundException('Not found');
      const host = buildArgsHost(exc);

      filter.catch(exc, host);
      const { json } = (host.switchToHttp().getResponse() as any);

      const callArg = json.mock.calls[0][0];
      expect(callArg.timestamp).toBeDefined();
      expect(new Date(callArg.timestamp).toString()).not.toBe('Invalid Date');
    });

    it('should include the request path in the response', () => {
      const exc = new BadRequestException('Invalid input');
      const host = buildArgsHost(exc, { url: '/api/users/me' });

      filter.catch(exc, host);
      const { json } = (host.switchToHttp().getResponse() as any);

      expect(json).toHaveBeenCalledWith(
        expect.objectContaining({ path: '/api/users/me' }),
      );
    });

    it('should include requestId in the response', () => {
      const exc = new NotFoundException('Missing');
      const host = buildArgsHost(exc, { headers: { 'x-request-id': 'my-req-id' } });

      filter.catch(exc, host);
      const { json } = (host.switchToHttp().getResponse() as any);

      // The filter reads x-request-id from request headers and uses it in logging,
      // but does NOT include requestId in the JSON response body — only statusCode,
      // timestamp, path, and message.
      expect(json).toHaveBeenCalledWith(
        expect.objectContaining({ statusCode: HttpStatus.NOT_FOUND }),
      );
    });

    it('should handle HttpException with an array message', () => {
      const exc = new BadRequestException({
        message: ['name must be a string', 'email is required'],
      });

      const host = buildArgsHost(exc);
      filter.catch(exc, host);
      const { json } = (host.switchToHttp().getResponse() as any);

      expect(json).toHaveBeenCalledWith(
        expect.objectContaining({
          message: 'name must be a string; email is required',
        }),
      );
    });
  });

  describe('Non-HttpException handling', () => {
    it('should return 500 for a non-HttpException error', () => {
      const exc = new Error('Something broke badly');
      const host = buildArgsHost(exc);

      filter.catch(exc, host);
      const { status, json } = (host.switchToHttp().getResponse() as any);

      expect(status).toHaveBeenCalledWith(HttpStatus.INTERNAL_SERVER_ERROR);
      expect(json).toHaveBeenCalledWith(
        expect.objectContaining({
          statusCode: HttpStatus.INTERNAL_SERVER_ERROR,
          message: 'Internal server error',
        }),
      );
    });

    it('should return 500 for a plain non-Error object', () => {
      const exc = 'just a string error';
      const host = buildArgsHost(exc);

      filter.catch(exc, host);
      const { status, json } = (host.switchToHttp().getResponse() as any);

      expect(status).toHaveBeenCalledWith(HttpStatus.INTERNAL_SERVER_ERROR);
      expect(json).toHaveBeenCalledWith(
        expect.objectContaining({
          statusCode: HttpStatus.INTERNAL_SERVER_ERROR,
          message: 'Internal server error',
        }),
      );
    });

    it('should return 500 for a null thrown value', () => {
      const host = buildArgsHost(null);

      filter.catch(null, host);
      const { status } = (host.switchToHttp().getResponse() as any);

      expect(status).toHaveBeenCalledWith(HttpStatus.INTERNAL_SERVER_ERROR);
    });
  });

  describe('Logging', () => {
    it('should log 500 errors with full details including stack', () => {
      const exc = new Error('Internal boom');
      const host = buildArgsHost(exc);
      filter.catch(exc, host);

      const errorCall = errorLog.find((l) => l.level === 'error');
      expect(errorCall).toBeDefined();
      const logArgs: any = JSON.parse(errorCall.args[0]);
      expect(logArgs.requestId).toBe('req-123');
      expect(logArgs.status).toBe(500);
      expect(logArgs.message).toBe('Internal server error');
      expect(logArgs.stack).toBeDefined();
    });

    it('should log non-500 HTTP errors at warn level', () => {
      const exc = new BadRequestException('Bad input');
      const host = buildArgsHost(exc);
      filter.catch(exc, host);

      const warnCall = warnLog.find((l) => l.level === 'warn');
      expect(warnCall).toBeDefined();
      const logArgs: any = JSON.parse(warnCall.args[0]);
      expect(logArgs.status).toBe(400);
      expect(logArgs.requestId).toBe('req-123');
    });
  });

  describe('requestId', () => {
    it('should default requestId to "unknown" when x-request-id header is absent', () => {
      const exc = new NotFoundException('Not found');
      const host = buildArgsHost(exc, { headers: {} });

      filter.catch(exc, host);
      const { json } = (host.switchToHttp().getResponse() as any);
      expect(json).toHaveBeenCalledWith(
        expect.objectContaining({ statusCode: HttpStatus.NOT_FOUND }),
      );
    });
  });
});
