FROM node:20-alpine

WORKDIR /app

COPY package.json package-lock.json tsconfig.base.json ./
COPY services ./services
COPY libs ./libs

RUN npm install --ignore-scripts --no-audit --no-fund
RUN npm run build:auth-service

EXPOSE 3000

CMD ["npm", "run", "start:auth-service"]
