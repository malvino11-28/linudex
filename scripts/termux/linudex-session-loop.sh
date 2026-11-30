#!/data/data/com.termux/files/usr/bin/bash

set -u

RUN_DIR="$HOME/.linudex/run"
RESTART_FILE="$RUN_DIR/restart.request"
SESSION_SCRIPT="$HOME/start-linudex-session.sh"
LOGGER="$HOME/.linudex/bin/linudex-logger.sh"

log() {
    local message="$1"
    local level="${2:-INFO}"

    printf '[Linudex] %s\n' "$message" || true

    "$LOGGER" write session "$level" "$message" || true
}

mkdir -p "$RUN_DIR"

log 'Session controller initialized.'

# Ignore requests left by previous interrupted sessions.
if [ -f "$RESTART_FILE" ]; then
    log 'Removing stale restart request.' WARN
fi

rm -f "$RESTART_FILE"

while true; do
    STATUS=0

    log 'Starting desktop session.'

    bash "$SESSION_SCRIPT" || STATUS=$?

    if [ "$STATUS" -eq 0 ]; then
        log 'Desktop session exited successfully.'
    else
        log "Desktop session exited with status $STATUS." ERROR
    fi

    if [ ! -f "$RESTART_FILE" ]; then
        log 'No restart requested. Closing session controller.'
        exit "$STATUS"
    fi

    rm -f "$RESTART_FILE"

    if [ "$STATUS" -ne 0 ]; then
        log 'Session exited abnormally. Restart cancelled.' ERROR
        exit "$STATUS"
    fi

    log 'Restart requested.'
    log 'Restarting Linudex...'

    sleep 1
done
