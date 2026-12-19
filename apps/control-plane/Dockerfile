
# ---------- Builder ----------
FROM --platform=$BUILDPLATFORM golang:1.27 AS builder
ARG TARGETOS
ARG TARGETARCH

WORKDIR /app

ARG REPOSITORY
ARG VERSION=dev
ARG REVISION=none
ARG BUILDTIME

COPY go.mod go.sum ./
RUN go mod download

COPY ./gen ./gen
COPY ./pkg ./pkg
COPY ./internal ./internal
COPY ./adapters ./adapters
COPY ./apps/control-plane ./apps/control-plane

RUN CGO_ENABLED=0 GOOS=${TARGETOS} GOARCH=${TARGETARCH} \
    go build -trimpath \
     -ldflags="-s -w \
         -X github.com/pitabwire/frame/version.Repository=${REPOSITORY} \
         -X github.com/pitabwire/frame/version.Version=${VERSION} \
         -X github.com/pitabwire/frame/version.Commit=${REVISION} \
         -X github.com/pitabwire/frame/version.Date=${BUILDTIME}" \
     -o /app/binary ./apps/control-plane/cmd/main.go

# ---------- Final ----------
FROM --platform=$TARGETPLATFORM cgr.dev/chainguard/static:latest

LABEL maintainer="Antinvestor <dev@antinvestor.com>"

USER 65532:65532

EXPOSE 80

ARG REPOSITORY
ARG VERSION
ARG REVISION
ARG BUILDTIME
LABEL org.opencontainers.image.title="stawi-email-control-plane"
LABEL org.opencontainers.image.version=$VERSION
LABEL org.opencontainers.image.revision=$REVISION
LABEL org.opencontainers.image.created=$BUILDTIME
LABEL org.opencontainers.image.source=$REPOSITORY

WORKDIR /

COPY --from=builder /app/binary /control-plane
COPY --from=builder /app/apps/control-plane/migrations /migrations
# Migrate from the migrations root: repository.Migrate applies every numbered
# subdirectory in order. Frame's default (./migrations/0001) would apply 0001 only.
ENV MIGRATION_PATH=/migrations

ENTRYPOINT ["/control-plane"]
