# syntax=docker/dockerfile:1

# 基础阶段：固定 pnpm 版本并配置 npm 镜像源（国内服务器默认走 npmmirror）
FROM node:22-alpine AS base
ARG NPM_REGISTRY=https://registry.npmmirror.com
ENV HUSKY=0 \
    NEXT_TELEMETRY_DISABLED=1
RUN npm config set registry "$NPM_REGISTRY" \
    && npm install -g pnpm@9.15.9

# 依赖阶段：仅 package.json / lockfile 变化时重装依赖，充分利用层缓存
FROM base AS deps
WORKDIR /app
COPY package.json pnpm-lock.yaml ./
RUN pnpm install --frozen-lockfile

# 构建阶段：开启 standalone 输出，产物自包含运行所需的最小 node_modules
FROM base AS builder
WORKDIR /app
COPY --from=deps /app/node_modules ./node_modules
COPY . .
ENV BUILD_STANDALONE=1
RUN pnpm build

# 运行阶段：仅保留 standalone 产物与静态资源
FROM node:22-alpine AS runner
WORKDIR /app
ENV NODE_ENV=production \
    PORT=3000 \
    HOSTNAME=0.0.0.0 \
    NEXT_TELEMETRY_DISABLED=1
RUN addgroup -S -g 1001 nodejs \
    && adduser -S -u 1001 -G nodejs nextjs
COPY --from=builder --chown=nextjs:nodejs /app/.next/standalone ./
COPY --from=builder --chown=nextjs:nodejs /app/.next/static ./.next/static
COPY --from=builder --chown=nextjs:nodejs /app/public ./public
USER nextjs
EXPOSE 3000
CMD ["node", "server.js"]
