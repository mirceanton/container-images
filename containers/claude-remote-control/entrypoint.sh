#!/bin/sh
set -eu

mkdir -p "$HOME" "$MISE_DATA_DIR" "$MISE_CACHE_DIR" "$MISE_STATE_DIR"
if [ ! -e /workspace/CLAUDE.md ]; then
    cp /usr/local/share/claude-remote-control/CLAUDE.md /workspace/CLAUDE.md
fi

# Onboarding requires a TTY. Leave the pod available for kubectl exec until
# the user has logged in, trusted /workspace and accepted Remote Control.
while [ ! -f "$HOME/.remote-control-ready" ]; do
    echo "Waiting for interactive Claude login and Remote Control setup; see the image README."
    sleep 30
done

# Server mode exits after an extended network outage. Restart it without
# changing its default capacity or permission mode.
child=
shutdown() {
    if [ -n "$child" ]; then
        kill -TERM "$child" 2>/dev/null || true
        wait "$child" 2>/dev/null || true
    fi
    exit 0
}
trap shutdown TERM INT

while :; do
    claude remote-control &
    child=$!
    wait "$child" || echo "Remote Control exited; retrying in 15 seconds."
    child=
    sleep 15
done
