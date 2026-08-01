import { Logger } from '@nestjs/common';
import { verify } from 'jsonwebtoken';
import type { Server as HttpServer } from 'http';
import { WebSocketServer, type WebSocket } from 'ws';
import { RealtimeService } from './realtime.service';

const logger = new Logger('WebSocketServer');

function verifyToken(token: string | null): boolean {
  if (!token) {
    return false;
  }

  const secret = process.env.JWT_SECRET;
  if (!secret) {
    return false;
  }

  try {
    verify(token, secret, {
      algorithms: [(process.env.JWT_ALGORITHM ?? 'HS256') as 'HS256'],
      issuer: process.env.JWT_ISSUER ?? process.env.AUTH_ISSUER ?? 'way2news-auth',
      audience: process.env.JWT_AUDIENCE ?? process.env.AUTH_AUDIENCE ?? 'way2news-api',
    });
    return true;
  } catch {
    return false;
  }
}

export function attachWebSocketServer(
  httpServer: HttpServer,
  realtimeService: RealtimeService,
): void {
  const wss = new WebSocketServer({ noServer: true });

  httpServer.on('upgrade', (request, socket, head) => {
    const host = request.headers.host ?? 'localhost';
    const url = new URL(request.url ?? '/', `http://${host}`);

    if (url.pathname !== '/v1/ws') {
      socket.destroy();
      return;
    }

    const token = url.searchParams.get('token');
    if (!verifyToken(token)) {
      socket.write('HTTP/1.1 401 Unauthorized\r\n\r\n');
      socket.destroy();
      return;
    }

    wss.handleUpgrade(request, socket, head, (ws: WebSocket) => {
      realtimeService.addClient(ws);
      ws.send(JSON.stringify({ type: 'connected', at: new Date().toISOString() }));
    });
  });

  logger.log('WebSocket server attached at /v1/ws');
}
