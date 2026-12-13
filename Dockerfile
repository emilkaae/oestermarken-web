# Build and preview environment for the Hugo site.
# Versions match .github/workflows/hugo.yaml.
#
#   docker compose up dev      # live preview on http://localhost:1313
#   docker compose run --rm build   # production build into ./public

FROM golang:1.25.1-bookworm AS base

ARG HUGO_VERSION=0.150.0
ARG DART_SASS_VERSION=1.92.1
ARG TARGETARCH

RUN apt-get update \
 && apt-get install -y --no-install-recommends git curl ca-certificates \
 && rm -rf /var/lib/apt/lists/*

# Map Docker's arch names to the names used in the release assets.
RUN set -eux; \
    case "${TARGETARCH:-amd64}" in \
      amd64) HUGO_ARCH=amd64; SASS_ARCH=x64 ;; \
      arm64) HUGO_ARCH=arm64; SASS_ARCH=arm64 ;; \
      *) echo "unsupported arch: ${TARGETARCH}" >&2; exit 1 ;; \
    esac; \
    curl -fsSL "https://github.com/gohugoio/hugo/releases/download/v${HUGO_VERSION}/hugo_extended_${HUGO_VERSION}_linux-${HUGO_ARCH}.tar.gz" \
      | tar -xz -C /usr/local/bin hugo; \
    mkdir -p /opt/dart-sass; \
    curl -fsSL "https://github.com/sass/dart-sass/releases/download/${DART_SASS_VERSION}/dart-sass-${DART_SASS_VERSION}-linux-${SASS_ARCH}.tar.gz" \
      | tar -xz -C /opt; \
    ln -s /opt/dart-sass/sass /usr/local/bin/sass; \
    hugo version; sass --version

WORKDIR /src

# Hugo Modules (theme and plugins) are fetched on first build and cached in a volume.
ENV HUGO_CACHEDIR=/cache/hugo

# ---- dev: live-reloading server, drafts included ----
FROM base AS dev
EXPOSE 1313
# --poll: file watching through a macOS bind mount is unreliable without polling.
CMD ["hugo", "server", "-D", "--bind", "0.0.0.0", "--port", "1313", \
     "--baseURL", "http://localhost:1313/", "--appendPort=false", "--poll", "700ms"]

# ---- build: production-equivalent output, written to ./public via a bind mount ----
FROM base AS build
CMD ["hugo", "--gc", "--minify", "--destination", "/src/public"]
