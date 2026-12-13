# ---------- Stage 1: build the React app ----------
FROM node:24-alpine AS build
WORKDIR /src

COPY package.json package-lock.json ./
RUN npm ci

COPY . .
ARG APP_VERSION=dev
ENV VITE_APP_VERSION=$APP_VERSION
RUN npm run build

# ---------- Stage 2: serve with nginx (non-root) ----------
FROM nginxinc/nginx-unprivileged:mainline-alpine AS runtime

# Apply the latest OS security fixes (needs root briefly)
USER root
RUN apk upgrade --no-cache
USER 101

ENV API_UPSTREAM=http://api:8000
COPY nginx/default.conf.template /etc/nginx/templates/default.conf.template
COPY --from=build /src/dist /usr/share/nginx/html

EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=3s --retries=3 \
  CMD wget -qO- http://127.0.0.1:8080/healthz || exit 1
