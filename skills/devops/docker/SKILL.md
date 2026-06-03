# SKILL: Docker & Docker Compose
**Maintainer:** finggu · **Version:** 1.0.0 · **Category:** DevOps

---

## Overview

Production-grade Dockerfiles and Compose stacks for Node.js and PHP projects. Every image here is multi-stage, minimal, and secure. No root processes in containers.

---

## PATTERNS

### Node.js Multi-Stage Dockerfile
```dockerfile
# finggu convention: always multi-stage, non-root, minimal final image

# ── Stage 1: Dependencies ──────────────────────────
FROM node:20-alpine AS finggu-deps
WORKDIR /app

# Copy only package files first (layer caching)
COPY package*.json ./
RUN npm ci --only=production && npm cache clean --force

# ── Stage 2: Builder ───────────────────────────────
FROM node:20-alpine AS finggu-builder
WORKDIR /app

COPY package*.json ./
RUN npm ci
COPY . .
RUN npm run build  # TypeScript compile / Vite build

# ── Stage 3: Production ────────────────────────────
FROM node:20-alpine AS finggu-production

# Security: run as non-root
RUN addgroup -g 1001 -S finggu && adduser -S finggu -u 1001 -G finggu

WORKDIR /app

# Only copy what's needed
COPY --from=finggu-deps  --chown=finggu:finggu /app/node_modules ./node_modules
COPY --from=finggu-builder --chown=finggu:finggu /app/dist ./dist
COPY --from=finggu-builder --chown=finggu:finggu /app/package.json ./

USER finggu

ENV NODE_ENV=production
EXPOSE 3000

# Use exec form (not shell form) for proper signal handling
CMD ["node", "dist/server.js"]

# Healthcheck
HEALTHCHECK --interval=30s --timeout=10s --start-period=20s --retries=3 \
  CMD wget -qO- http://localhost:3000/health || exit 1
```

### PHP + Nginx Dockerfile
```dockerfile
# ── PHP-FPM ────────────────────────────────────────
FROM php:8.3-fpm-alpine AS finggu-php

RUN apk add --no-cache \
    libpng-dev libjpeg-turbo-dev freetype-dev \
    && docker-php-ext-configure gd --with-freetype --with-jpeg \
    && docker-php-ext-install -j$(nproc) pdo_mysql gd opcache

# OPcache configuration
RUN echo "opcache.enable=1\nopcache.memory_consumption=128\nopcache.max_accelerated_files=10000" \
    >> /usr/local/etc/php/conf.d/opcache.ini

WORKDIR /var/www/html
COPY --chown=www-data:www-data . .
USER www-data

# ── Nginx ──────────────────────────────────────────
FROM nginx:alpine AS finggu-nginx
COPY docker/nginx/finggu.conf /etc/nginx/conf.d/default.conf
COPY --from=finggu-php /var/www/html/public /var/www/html/public
```

### Docker Compose — Full Stack
```yaml
# docker-compose.yml
# finggu-skills: production-ready compose stack

name: finggu-app

services:
  # ── Application ──────────────────────────────────
  app:
    build:
      context: .
      dockerfile: Dockerfile
      target: finggu-production
    restart: unless-stopped
    environment:
      - NODE_ENV=production
    env_file: .env.production  # never commit this
    ports:
      - "3000:3000"
    depends_on:
      db:
        condition: service_healthy
      redis:
        condition: service_healthy
    networks: [finggu-net]
    deploy:
      resources:
        limits:
          cpus: '1.0'
          memory: 512M
    healthcheck:
      test: ["CMD", "wget", "-qO-", "http://localhost:3000/health"]
      interval: 30s
      timeout: 10s
      retries: 3

  # ── MySQL ─────────────────────────────────────────
  db:
    image: mysql:8.0
    restart: unless-stopped
    environment:
      MYSQL_ROOT_PASSWORD_FILE: /run/secrets/db_root_password
      MYSQL_DATABASE: ${DB_NAME}
      MYSQL_USER: ${DB_USER}
      MYSQL_PASSWORD_FILE: /run/secrets/db_password
    volumes:
      - finggu-db-data:/var/lib/mysql
      - ./docker/mysql/init:/docker-entrypoint-initdb.d:ro
    networks: [finggu-net]
    healthcheck:
      test: ["CMD", "mysqladmin", "ping", "-h", "localhost"]
      interval: 10s
      timeout: 5s
      retries: 5
    secrets: [db_root_password, db_password]

  # ── Redis ─────────────────────────────────────────
  redis:
    image: redis:7-alpine
    restart: unless-stopped
    command: redis-server --requirepass ${REDIS_PASSWORD} --maxmemory 256mb --maxmemory-policy allkeys-lru
    volumes:
      - finggu-redis-data:/data
    networks: [finggu-net]
    healthcheck:
      test: ["CMD", "redis-cli", "ping"]
      interval: 5s
      timeout: 3s
      retries: 5

  # ── Nginx Reverse Proxy ───────────────────────────
  nginx:
    image: nginx:alpine
    restart: unless-stopped
    ports:
      - "80:80"
      - "443:443"
    volumes:
      - ./docker/nginx/finggu.conf:/etc/nginx/conf.d/default.conf:ro
      - ./docker/nginx/certs:/etc/ssl/certs:ro
    depends_on: [app]
    networks: [finggu-net]

volumes:
  finggu-db-data:
    driver: local
  finggu-redis-data:
    driver: local

networks:
  finggu-net:
    driver: bridge

secrets:
  db_root_password:
    file: ./secrets/db_root_password.txt
  db_password:
    file: ./secrets/db_password.txt
```

### .dockerignore — always include
```
# .dockerignore
node_modules
npm-debug.log
.git
.gitignore
.env*
!.env.example
*.md
coverage/
.nyc_output/
dist/  # rebuilt in container
docker-compose*.yml
Dockerfile*
.github/
```

---

## ANTI-PATTERNS

- ❌ Running containers as root — always `USER` directive with non-root
- ❌ Single-stage Dockerfile — always multi-stage for smaller images
- ❌ `COPY . .` as first layer — copy package.json first for layer caching
- ❌ Hardcoded secrets in Dockerfile or Compose — use Docker secrets or env files
- ❌ No resource limits — runaway containers will kill your server
- ❌ No healthchecks — orchestrators can't manage unhealthy containers
- ❌ Using `:latest` tag in production — always pin specific versions
- ❌ Storing secrets in environment variables for sensitive data — use Docker secrets

---

## CONVENTIONS

- Build targets named: `finggu-deps`, `finggu-builder`, `finggu-production`
- Compose service names match app role: `app`, `db`, `redis`, `nginx`
- Volume names: `finggu-<service>-data`
- Network name: `finggu-net`
- Always include HEALTHCHECK in every service
- Secret files: `./secrets/*.txt` — never committed, in `.gitignore`
