# syntax=docker/dockerfile:1
ARG KAGENT_VERSION
ARG UV_VERSION
ARG YQ_VERSION
ARG KUSTOMIZE_VERSION
ARG KUBECONFORM_VERSION

# ===============================================================================
# Kagent Python Runtime
#
# Base: kagent's ADK runtime image (Alpine + bash + git), unchanged entrypoint.
# Adds: Python 3, uv/uvx, and a curated offline toolset (jq, curl, yq,
#       kustomize, kubeconform) so kagent agents can interpret Python and
#       validate GitOps manifests in their gVisor sandbox without any runtime
#       downloads (tight-egress friendly). Tools are baked and Renovate-pinned
#       instead of fetched at runtime (mise-style), which would need broad
#       egress and cold-starts on every new conversation.
# ===============================================================================

# Source stages — pull static binaries from their official images
FROM ghcr.io/astral-sh/uv:${UV_VERSION} AS uv-source
FROM docker.io/mikefarah/yq:${YQ_VERSION} AS yq-source
FROM registry.k8s.io/kustomize/kustomize:v${KUSTOMIZE_VERSION} AS kustomize-source

FROM ghcr.io/kagent-dev/kagent/golang-adk:${KAGENT_VERSION}
ARG KUBECONFORM_VERSION

# hadolint ignore=DL3066
USER root

# Alpine package versions rotate with the base image; the base tag is pinned.
# The base image also ships a root-owned ~/.cache; uv needs it writable.
# hadolint ignore=DL3018
RUN apk add --no-cache python3 jq curl && \
    ln -s /usr/bin/python3 /usr/local/bin/python && \
    mkdir -p /home/kagent/.cache/uv && \
    chown -R kagent:kagent /home/kagent/.cache

COPY --from=uv-source /uv /uvx /usr/local/bin/
COPY --from=yq-source /usr/bin/yq /usr/local/bin/yq
COPY --from=kustomize-source /app/kustomize /usr/local/bin/kustomize

# kubeconform's ghcr publishing stopped at v0.4.x; take the pinned GitHub release.
RUN case "$(uname -m)" in \
        x86_64) ARCH=amd64 ;; \
        aarch64) ARCH=arm64 ;; \
        *) echo "unsupported architecture: $(uname -m)" >&2; exit 1 ;; \
    esac && \
    wget -qO /tmp/kubeconform.tar.gz "https://github.com/yannh/kubeconform/releases/download/v${KUBECONFORM_VERSION}/kubeconform-linux-${ARCH}.tar.gz" && \
    tar -xzf /tmp/kubeconform.tar.gz -C /usr/local/bin kubeconform && \
    rm /tmp/kubeconform.tar.gz

# Keep uv offline and sandbox-safe:
# - never download interpreters (use the baked-in Python; agents have no PyPI/GitHub egress)
# - copy instead of hardlink (overlay/gVisor filesystems may not support hardlinks)
ENV UV_PYTHON_DOWNLOADS=never \
    UV_PYTHON=/usr/bin/python3 \
    UV_LINK_MODE=copy

# hadolint ignore=DL3066
USER kagent
