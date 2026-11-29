#!/data/data/com.termux/files/usr/bin/bash

set -u

PID_FILE="$HOME/.linudex/run/virgl.pid"
VIRGL_SOCKET="$TMPDIR/.virgl_test"

log() {
    printf '[Linudex GPU] %s\n' "$1"
}

if [ -f "$PID_FILE" ]; then
    PID=$(cat "$PID_FILE")
    if [[ "$PID" =~ ^[0-9]+$ ]] && [ "$PID" -gt 1 ]; then
        if [ "$(ps -p "$PID" -o args= 2>/dev/null)" = "virgl_test_server_android --angle-gl" ]; then
            log "Stopping VirGL server (PID $PID)..."
            kill "$PID" 2>/dev/null || true
            for ((attempt=1; attempt<=20; attempt++)); do
                if ! kill -0 "$PID" 2>/dev/null; then
                    break
                fi
                sleep 0.25
            done
            if kill -0 "$PID" 2>/dev/null; then
                log 'Error: VirGL server is still running.'
                exit 1
            fi
        fi
    fi
    rm -f "$PID_FILE"
fi

if ! pgrep -f '(^|/)virgl_test_server_android([[:space:]]|$)' >/dev/null; then
    if [ -S "$VIRGL_SOCKET" ]; then
        rm -f "$VIRGL_SOCKET"
    fi
else
    log 'Warning: an unmanaged VirGL instance is still running.'
    exit 1
fi

log 'VirGL server stopped.'
