# Cursor Agent CLI injector for OpenShift Dev Spaces AI providers.
# Bundle layout matches che-dashboard expectations:
#   cp -a /opt/cursor-agent/. /injected-tools/cursor-agent/
#   symlink /injected-tools/cursor-agent/bin/agent -> /injected-tools/bin/agent
#
# Image: quay.io/rh_ee_dinoue/cursor-agent:next

FROM alpine:3.21 AS builder

ARG CURSOR_AGENT_VERSION=2026.07.23-e383d2b
ARG TARGETARCH

RUN apk add --no-cache curl tar gzip

RUN set -e && \
    case "${TARGETARCH}" in \
      amd64) ARCH="x64" ;; \
      arm64) ARCH="arm64" ;; \
      *) echo "Unsupported architecture: ${TARGETARCH}" && exit 1 ;; \
    esac && \
    curl -fsSL \
      "https://downloads.cursor.com/lab/${CURSOR_AGENT_VERSION}/linux/${ARCH}/agent-cli-package.tar.gz" \
      -o /tmp/agent-cli-package.tar.gz && \
    mkdir -p /tmp/extract && \
    tar -xzf /tmp/agent-cli-package.tar.gz -C /tmp/extract && \
    mkdir -p /opt/cursor-agent/bin && \
    cp -a /tmp/extract/dist-package/. /opt/cursor-agent/ && \
    printf '%s\n' \
      '#!/bin/sh' \
      'REAL_PATH="$(readlink -f "$0" 2>/dev/null || echo "$0")"' \
      'BIN_DIR="$(cd "$(dirname "$REAL_PATH")" && pwd)"' \
      'PKG_DIR="$(cd "$BIN_DIR/.." && pwd)"' \
      'CURSOR_TMP_HOME="/tmp/cursor-agent-home"' \
      'if [ ! -w "${HOME:-/}" ]; then' \
      '  export HOME="$CURSOR_TMP_HOME"' \
      'fi' \
      'mkdir -p "$HOME/.cache" "$HOME/.config" "$HOME/.local/share"' \
      'export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"' \
      'export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"' \
      'export XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"' \
      'exec "$PKG_DIR/cursor-agent" "$@"' \
      > /opt/cursor-agent/bin/agent && \
    chmod +x /opt/cursor-agent/bin/agent /opt/cursor-agent/cursor-agent /opt/cursor-agent/node && \
    ln -sf ../node /opt/cursor-agent/bin/node && \
    ln -sf agent /opt/cursor-agent/bin/cursor-agent

FROM registry.access.redhat.com/ubi9/ubi-minimal:9.6

COPY --from=builder /opt/cursor-agent /opt/cursor-agent

LABEL org.opencontainers.image.description="Cursor Agent CLI for DevWorkspace AI provider injection" \
      org.opencontainers.image.source="https://github.com/daisuke-inoue/lab-devspaces" \
      org.opencontainers.image.url="https://quay.io/repository/rh_ee_dinoue/cursor-agent"

