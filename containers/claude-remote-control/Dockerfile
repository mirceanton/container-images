FROM node:22-bookworm

ARG CLAUDE_VERSION=2.1.353
ARG MISE_VERSION=2026.12.14

# Keep Debian packages current on rebuild, as with the other images.
# hadolint ignore=DL3008
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl gh git \
    && rm -rf /var/lib/apt/lists/* \
    && npm install --global "@anthropic-ai/claude-code@${CLAUDE_VERSION}" \
    && curl -fsSL "https://github.com/jdx/mise/releases/download/v${MISE_VERSION}/install.sh" -o /tmp/install-mise.sh \
    && MISE_VERSION="v${MISE_VERSION}" MISE_INSTALL_PATH=/usr/local/bin/mise sh /tmp/install-mise.sh \
    && rm /tmp/install-mise.sh \
    && git config --system credential.https://github.com.helper /usr/local/bin/github-credential \
    && git config --system user.name 'mr-borboto[bot]' \
    && git config --system user.email 'mr-borboto[bot]@users.noreply.github.com'

COPY entrypoint.sh github-credential gh /usr/local/bin/
COPY CLAUDE.md /usr/local/share/claude-remote-control/CLAUDE.md
RUN chmod 755 /usr/local/bin/entrypoint.sh /usr/local/bin/github-credential /usr/local/bin/gh

ENV HOME=/workspace/.home \
    MISE_DATA_DIR=/mise/data \
    MISE_CACHE_DIR=/mise/cache \
    MISE_STATE_DIR=/mise/state \
    PATH=/mise/data/shims:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin

USER 1000:1000
WORKDIR /workspace
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
