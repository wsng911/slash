FROM node:18-alpine AS frontend

WORKDIR /app

RUN apk add --no-cache git && \
    git config --global user.email "dev@example.com" && \
    git config --global user.name "dev"

COPY . .

RUN corepack enable && \
    cd frontend/web && \
    pnpm i --frozen-lockfile && \
    pnpm build

FROM golang:1.23-alpine AS backend

WORKDIR /app

COPY . .
COPY --from=frontend /app/frontend/web/dist ./server/route/frontend/dist

RUN CGO_ENABLED=0 go build -o slash ./bin/slash/main.go

FROM alpine:latest

WORKDIR /app

RUN apk add --no-cache tzdata git && \
    git config --global user.email "dev@example.com" && \
    git config --global user.name "dev" && \
    git init && git add -A && git commit -m "init" || true

COPY --from=backend /app/slash ./slash

RUN mkdir -p /var/opt/slash

VOLUME /var/opt/slash

ENV SLASH_MODE="prod"
ENV SLASH_PORT="5231"
ENV TZ="UTC"

EXPOSE 5231

ENTRYPOINT ["./slash"]
