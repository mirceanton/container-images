# syntax=docker/dockerfile:1
ARG KAGENT_VERSION
ARG UV_VERSION

# ===============================================================================
# Kagent Python Runtime
#
# Base: kagent's ADK runtime image (Alpine + bash + git), unchanged entrypoint.
# Adds: Python 3 and uv/uvx, so kagent agents can interpret Python in their
#       gVisor sandbox without any runtime downloads (tight-egress friendly).
# ===============================================================================

# Source stage — pull the static uv binaries from the official uv image
FROM ghcr.io/astral-sh/uv:${UV_VERSION} AS uv-source

FROM ghcr.io/kagent-dev/kagent/golang-adk:${KAGENT_VERSION}

# hadolint ignore=DL3066
USER root

# Alpine package versions rotate with the base image; the base tag is pinned.
# The base image also ships a root-owned ~/.cache; uv needs it writable.
# hadolint ignore=DL3018
RUN apk add --no-cache python3 && \
    ln -s /usr/bin/python3 /usr/local/bin/python && \
    mkdir -p /home/kagent/.cache/uv && \
    chown -R kagent:kagent /home/kagent/.cache

COPY --from=uv-source /uv /uvx /usr/local/bin/

# Keep uv offline and sandbox-safe:
# - never download interpreters (use the baked-in Python; agents have no PyPI/GitHub egress)
# - copy instead of hardlink (overlay/gVisor filesystems may not support hardlinks)
ENV UV_PYTHON_DOWNLOADS=never \
    UV_PYTHON=/usr/bin/python3 \
    UV_LINK_MODE=copy

# hadolint ignore=DL3066
USER kagent
