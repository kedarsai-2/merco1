# Multi-stage build: builder
FROM node:20-alpine AS builder

RUN apk add --no-cache dumb-init

WORKDIR /app

COPY package.json package-lock.json tsconfig.base.json ./
COPY services ./services
COPY libs ./libs

RUN npm install --ignore-scripts --no-audit --no-fund
RUN npm run build:notification-service

# Multi-stage build: runner
FROM node:20-alpine AS runner

ENV NODE_ENV=production

RUN addgroup -g 1001 -S nodejs && adduser -S nodejs -u 1001

WORKDIR /app

COPY --from=builder /app/services/notification-service/dist ./dist
COPY --from=builder /app/services/notification-service/migrations ./migrations
COPY --from=builder /app/node_modules ./node_modules
COPY --from=builder --chown=nodejs:nodejs /app/package.json ./package.json
COPY --from=builder /usr/bin/dumb-init /usr/bin/dumb-init

EXPOSE 3004

HEALTHCHECK --interval=10s --timeout=5s --start-period=15s --retries=3 \
  CMD node -e "require('http').get('http://localhost:3004/v1/health', r => process.exit(r.statusCode === 200 ? 0 : 1))"

USER nodejs

ENTRYPOINT ["dumb-init", "--"]
CMD ["node", "dist/main.js"]
