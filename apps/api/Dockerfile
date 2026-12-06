# syntax=docker/dockerfile:1.7
# Image unique pour l'API, le worker et les migrations (le point d'entrée change).
# Contexte de build : racine du monorepo.

ARG NODE_VERSION=24-alpine

# ---------- base ----------
FROM node:${NODE_VERSION} AS base
ENV PNPM_HOME=/pnpm PATH=/pnpm:$PATH
RUN corepack enable
WORKDIR /app

# ---------- dépendances (cache tant que les lockfiles ne changent pas) ----------
FROM base AS deps
COPY pnpm-lock.yaml pnpm-workspace.yaml package.json ./
COPY apps/api/package.json apps/api/
COPY packages/contracts/package.json packages/contracts/
COPY packages/domain/package.json packages/domain/
RUN --mount=type=cache,id=pnpm,target=/pnpm/store \
    pnpm install --frozen-lockfile --filter @kaisa/api...

# ---------- dev (docker compose) ----------
FROM deps AS dev
COPY . .
ENV NODE_ENV=development
EXPOSE 3000

# ---------- build ----------
FROM deps AS build
COPY . .
RUN pnpm --filter @kaisa/api... build \
 && pnpm deploy --filter @kaisa/api --prod /out

# ---------- production ----------
FROM node:${NODE_VERSION} AS prod
RUN apk add --no-cache tini
ENV NODE_ENV=production TZ=UTC
WORKDIR /app
COPY --from=build --chown=node:node /out ./
USER node
EXPOSE 3000
HEALTHCHECK --interval=15s --timeout=3s --retries=5 \
  CMD wget -qO- http://localhost:3000/health || exit 1
ENTRYPOINT ["/sbin/tini", "--"]
# API par défaut ; worker : ["node", "dist/worker.js"] ; migrations : ["node", "dist/migrate.js"]
CMD ["node", "dist/main.js"]
