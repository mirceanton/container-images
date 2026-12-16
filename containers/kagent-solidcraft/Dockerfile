# syntax=docker/dockerfile:1

ARG KAGENT_VERSION
ARG SOLIDCRAFT_VERSION

# ===============================================================================
# Kagent SolidCraft Runtime
#
# kagent ADK runtime image with the SolidCraft CLI baked in so agents can
# create and edit 3D models headlessly inside their Substrate gVisor sandbox.
#
# The SolidCraft CLI is a glibc binary (interpreter /lib64/ld-linux-x86-64.so.2,
# max GLIBC symbol 2.35) and does NOT run on Alpine (gcompat fails with
# __res_init). We therefore rebase from the upstream golang-adk Alpine image
# onto debian:trixie-slim (glibc 2.41 ≥ 2.35), copying the static /app
# entrypoint, recreating the kagent user 65532:65532, and preserving the same
# ENTRYPOINT/WORKDIR/USER so Substrate boots it identically.
#
# Headless rendering works via the CPU rasterizer (`solidcraft-cli snapshot`);
# the path-tracer `render` command needs Vulkan/Metal and will not work in the
# sandbox — do not try to enable it.
# ===============================================================================

# -------------------------------------------------------------------------------
# Stage 1 — Download SolidCraft CLI from GitHub releases
# -------------------------------------------------------------------------------
FROM debian:trixie-slim AS solidcraft-downloader
ARG TARGETARCH
ARG SOLIDCRAFT_VERSION
SHELL ["/bin/bash", "-o", "pipefail", "-c"]

# hadolint ignore=DL3008
RUN apt-get update && apt-get install -y --no-install-recommends \
        curl ca-certificates && \
    rm -rf /var/lib/apt/lists/*

RUN set -eux; \
    case "${TARGETARCH}" in \
        amd64)  ARCH=x86_64 ;; \
        arm64)  ARCH=aarch64 ;; \
        *)      echo "unsupported architecture: ${TARGETARCH}" >&2; exit 1 ;; \
    esac; \
    curl -fsSL "https://github.com/tangency-labs/solidcraft/releases/download/v${SOLIDCRAFT_VERSION}/solidcraft-cli-${SOLIDCRAFT_VERSION}-linux-${ARCH}.tar.gz" \
        -o /tmp/solidcraft-cli.tar.gz; \
    tar -xzf /tmp/solidcraft-cli.tar.gz --strip-components=1 -C /usr/local/bin; \
    rm /tmp/solidcraft-cli.tar.gz

# -------------------------------------------------------------------------------
# Stage 2 — Pull the kagent base to copy /app and other runtime files
# -------------------------------------------------------------------------------
FROM ghcr.io/kagent-dev/kagent/golang-adk:${KAGENT_VERSION} AS kagent-base

# -------------------------------------------------------------------------------
# Stage 3 — Final Debian image
# -------------------------------------------------------------------------------
FROM debian:trixie-slim

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

# Runtime system libraries for SolidCraft CLI (CPU rasterizer / snapshot).
# hadolint ignore=DL3008
RUN apt-get update && apt-get install -y --no-install-recommends \
        bash \
        ca-certificates \
        curl \
        git \
        jq \
        libegl1 \
        libfontconfig1 \
        libgl1 \
        libglu1-mesa \
        libopengl0 \
        libxcb1 \
        libxkbcommon0 \
        && rm -rf /var/lib/apt/lists/*

# Recreate the kagent user/group exactly as in the upstream golang-adk base
# so that Substrate boots the image the same way.
RUN groupadd -g 65532 kagent && \
    useradd -u 65532 -g 65532 -d /home/kagent -m -s /bin/bash kagent && \
    mkdir -p /config /data /plugins /skills && \
    chown kagent:kagent /config /data /plugins /skills

# Copy the static /app entrypoint from the upstream kagent base.
COPY --from=kagent-base /app /app

# Copy the SolidCraft CLI binary.
COPY --from=solidcraft-downloader /usr/local/bin/solidcraft-cli /usr/local/bin/solidcraft-cli

# Copy the upload-render helper script.
COPY upload-render /usr/local/bin/upload-render

# Match the upstream golang-adk base exactly so Substrate boots it identically.
ENV HOME=/home/kagent
WORKDIR /
ENTRYPOINT ["/app"]
USER 65532:65532