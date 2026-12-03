FROM node:22-bookworm-slim AS builder
WORKDIR /app

COPY server/package*.json ./server/
RUN cd server && npm ci

COPY client/package*.json ./client/
RUN cd client && npm ci

COPY . .
RUN cd server && npx prisma generate && cd ../client && npm run build

FROM node:22-bookworm-slim AS runner
WORKDIR /app
ENV NODE_ENV=production

COPY --from=builder /app/server ./server
COPY --from=builder /app/client/dist ./client/dist

EXPOSE 10000
CMD ["sh", "-c", "cd server && npx prisma db push && node src/index.js"]