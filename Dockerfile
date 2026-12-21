FROM node:22-alpine AS build
WORKDIR /app
COPY site/package*.json ./site/
RUN cd site && npm ci
COPY . .
RUN cd site && npm run build

FROM nginxinc/nginx-unprivileged:alpine
COPY --from=build --chown=101:101 /app/site/dist /usr/share/nginx/html
COPY --chown=101:101 nginx/default.conf /etc/nginx/conf.d/default.conf
EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD wget -q --spider http://127.0.0.1:8080/ || exit 1
CMD ["nginx", "-g", "daemon off;"]
