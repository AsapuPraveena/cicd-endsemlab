# Multi-stage build for SPA (React/Vite/etc.)
FROM node:18-alpine AS build
WORKDIR /app

# Improve caching
COPY frontend/package*.json ./
RUN npm ci --no-audit --no-fund

# Copy your real app here (this template has a fallback build script)
COPY frontend/ ./

# Build-time API URL (Vite example)
ARG VITE_API_URL=/api
ENV VITE_API_URL=${VITE_API_URL}
RUN npm run build

# NGINX for static hosting, non-root
FROM nginx:1.27-alpine
RUN addgroup -S app && adduser -S app -G app
COPY --from=build /app/dist /usr/share/nginx/html
COPY frontend/nginx.conf /etc/nginx/nginx.conf
USER app
EXPOSE 80
HEALTHCHECK --interval=30s --timeout=5s --retries=3 CMD wget -qO- http://127.0.0.1/ || exit 1
CMD ["nginx","-g","daemon off;"]
