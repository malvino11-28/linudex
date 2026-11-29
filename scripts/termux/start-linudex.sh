#!/data/data/com.termux/files/usr/bin/bash

set -euo pipefail

LOCK_DIR="$HOME/.linudex/run"
LOCK_FILE="$LOCK_DIR/session.lock"
SESSION_SCRIPT="$HOME/start-linudex-session.sh"

mkdir -p "$LOCK_DIR"

if flock -n -E 75 --close "$LOCK_FILE" bash "$SESSION_SCRIPT"; then
    exit 0
else
    STATUS=$?
fi

if [ "$STATUS" -eq 75 ]; then
    printf '[Linudex] Session already running or starting. Duplicate request ignored.\n'
    exit 0
fi

printf '[Linudex] Session exited with status %s.\n' "$STATUS"
exit "$STATUS"
