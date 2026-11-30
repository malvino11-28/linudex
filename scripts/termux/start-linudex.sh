#!/data/data/com.termux/files/usr/bin/bash

set -euo pipefail

LOCK_DIR="$HOME/.linudex/run"
LOCK_FILE="$LOCK_DIR/session.lock"
SESSION_SCRIPT="$HOME/linudex-session-loop.sh"
LOGGER="$HOME/.linudex/bin/linudex-logger.sh"

log() {
    local message="$1"
    local level="${2:-INFO}"

    printf '[Linudex] %s\n' "$message" || true

    "$LOGGER" write session "$level" "$message" || true
}

mkdir -p "$LOCK_DIR"

log 'Startup requested.'

if flock -n -E 75 --close "$LOCK_FILE" \
    bash "$SESSION_SCRIPT"
then
    log 'Session controller finished successfully.'
    exit 0
else
    STATUS=$?
fi

if [ "$STATUS" -eq 75 ]; then
    log 'Linudex is already running or starting.'
    log 'Duplicate startup ignored.' WARN
    exit 0
fi

log "Session exited with status $STATUS." ERROR
exit "$STATUS"
