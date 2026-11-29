#!/data/data/com.termux/files/usr/bin/bash

set -u

RUN_DIR="$HOME/.linudex/run"
RESTART_FILE="$RUN_DIR/restart.request"
SESSION_SCRIPT="$HOME/start-linudex-session.sh"

log() {
    printf '[Linudex] %s\n' "$1"
}

mkdir -p "$RUN_DIR"
rm -f "$RESTART_FILE"

while true; do
    STATUS=0
    bash "$SESSION_SCRIPT" || STATUS=$?

    if [ ! -f "$RESTART_FILE" ]; then
        exit "$STATUS"
    fi

    rm -f "$RESTART_FILE"

    if [ "$STATUS" -ne 0 ]; then
        log 'Session exited abnormally. Restart cancelled.'
        exit "$STATUS"
    fi

    log 'Restart requested.'
    log 'Restarting Linudex...'
    sleep 1
done
