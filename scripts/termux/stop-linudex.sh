#!/data/data/com.termux/files/usr/bin/bash

set -u

LOCK_FILE="$HOME/.linudex/run/session.lock"

log() {
    printf '[Linudex] %s\n' "$1"
}

if [ ! -f "$LOCK_FILE" ] || flock -n -E 75 --close "$LOCK_FILE" true; then
    log 'Linudex is already stopped.'
    exit 0
fi

mapfile -t SESSION_PIDS < <(pgrep -f -x "bash $HOME/start-linudex-session.sh" || true)
if [ "${#SESSION_PIDS[@]}" -ne 1 ]; then
    log 'Error: could not identify a unique session controller.'
    exit 1
fi

mapfile -t PROOT_PIDS < <(pgrep -P "${SESSION_PIDS[0]}" -f '(^|/)proot([[:space:]]|$)' || true)
if [ "${#PROOT_PIDS[@]}" -ne 1 ]; then
    log 'Error: could not identify a unique PRoot session.'
    exit 1
fi

mapfile -t XFCE_PIDS < <(pgrep -P "${PROOT_PIDS[0]}" -x xfce4-session || true)
if [ "${#XFCE_PIDS[@]}" -ne 1 ]; then
    log 'Error: could not identify a unique XFCE session.'
    exit 1
fi

log 'Stopping XFCE session...'
kill -TERM "${XFCE_PIDS[0]}" || exit 1

if flock -w 15 -E 75 --close "$LOCK_FILE" true; then
    log 'Linudex stopped successfully.'
else
    log 'Error: timed out waiting for session cleanup.'
    exit 1
fi
