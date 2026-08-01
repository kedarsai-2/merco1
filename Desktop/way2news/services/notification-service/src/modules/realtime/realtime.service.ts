import { Injectable, Logger } from '@nestjs/common';
import type { WebSocket } from 'ws';

export type BreakingNewsPayload = {
  id: string;
  title: string;
  content: string;
  publishedAt: string;
  imageUrl?: string;
};

@Injectable()
export class RealtimeService {
  private readonly logger = new Logger(RealtimeService.name);
  private readonly clients = new Set<WebSocket>();

  addClient(socket: WebSocket): void {
    this.clients.add(socket);
    const remove = () => this.clients.delete(socket);
    socket.on('close', remove);
    socket.on('error', remove);
    this.logger.debug(`WS client connected (${this.clients.size} total)`);
  }

  broadcastBreakingNews(payload: BreakingNewsPayload): void {
    const message = JSON.stringify({
      type: 'breaking_news',
      ...payload,
    });

    let sent = 0;
    for (const client of this.clients) {
      if (client.readyState === 1) {
        client.send(message);
        sent++;
      }
    }
    this.logger.log(`Broadcast breaking news "${payload.title}" to ${sent} client(s)`);
  }

  get connectedCount(): number {
    return this.clients.size;
  }
}
