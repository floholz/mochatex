# ── Build stage ──────────────────────────────────────────────────────────────
FROM golang:1.21-bookworm AS builder

WORKDIR /build

COPY go.mod go.sum ./
RUN go mod download

COPY . .
RUN CGO_ENABLED=0 GOOS=linux go build -ldflags="-s -w" -o mochatex .

# ── Runtime stage ─────────────────────────────────────────────────────────────
FROM debian:bookworm-slim

LABEL org.opencontainers.image.source=https://github.com/floholz/mochatex

RUN apt-get update && apt-get install -y --no-install-recommends \
        texlive-latex-base \
        texlive-latex-extra \
        texlive-fonts-recommended \
        latexmk \
    && rm -rf /var/lib/apt/lists/*

COPY --from=builder /build/mochatex /usr/local/bin/mochatex

WORKDIR /data

VOLUME ["/data"]

ENTRYPOINT ["/usr/local/bin/mochatex"]