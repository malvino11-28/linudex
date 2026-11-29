#!/data/data/com.termux/files/usr/bin/bash

set -euo pipefail

umask 077

STORAGE_SCRIPT="$HOME/.linudex/bin/linudex-storage.sh"
INTERNAL_DIR="$HOME/.linudex/logs"
LOCK_DIR="$HOME/.linudex/run/logs"

MAX_BYTES="${LINUDEX_LOG_MAX_BYTES:-2097152}"
MAX_HISTORY=3

if ! [[ "$MAX_BYTES" =~ ^[1-9][0-9]{0,8}$ ]]; then
    echo "[LinuDex Logger] Invalid size limit." >&2
    exit 2
fi

mkdir -p "$LOCK_DIR"

rotate_log() {
    local file="$1"
    local size
    local i

    [ -e "$file" ] || return 0

    size=$(stat -c '%s' "$file") || return 1

    if [ "$size" -lt "$MAX_BYTES" ]; then
        return 0
    fi

    for ((i=MAX_HISTORY; i>1; i--)); do
        if [ -f "$file.$((i - 1))" ]; then
            mv -f -- "$file.$((i - 1))" "$file.$i" ||
                return 1
        fi
    done

    mv -f -- "$file" "$file.1" || return 1
}

process_log() (
    local directory="$1"
    local name="$2"
    local action="$3"
    local level="${4:-}"
    local message="${5:-}"
    local file="$directory/$name.log"
    local timestamp

    mkdir -p "$directory" || return 1

    flock -x -w 5 9 || return 1

    rotate_log "$file" || return 1

    case "$action" in
        write)
            timestamp=$(date '+%Y-%m-%d %H:%M:%S') ||
                return 1

            printf '[%s] [%s] [%s] %s\n' \
                "$timestamp" \
                "$level" \
                "$name" \
                "$message" >> "$file"
            ;;

        prepare)
            : >> "$file" || return 1
            printf '%s\n' "$file"
            ;;
    esac

) 9>"$LOCK_DIR/$2.lock"

execute_log() {
    local name="$1"
    local action="$2"
    local level="${3:-}"
    local message="${4:-}"
    local destination

    destination=$("$STORAGE_SCRIPT" logs) || return 1

    if process_log "$destination" "$name" \
        "$action" "$level" "$message"; then
        return 0
    fi

    if [ "$destination" != "$INTERNAL_DIR" ]; then
        printf '%s\n' \
            "[LinuDex Logger] Falling back to internal storage." >&2

        if process_log "$INTERNAL_DIR" "$name" \
            "$action" "$level" "$message"; then
            return 0
        fi
    fi

    echo "[LinuDex Logger] Failed to access log." >&2
    return 1
}

usage() {
    printf '%s\n' \
        "Usage:" \
        "  $0 write <name> <INFO|WARN|ERROR> <message>" \
        "  $0 prepare <name>" >&2

    exit 2
}

case "${1:-}" in
    write)
        [ "$#" -ge 4 ] || usage

        NAME="$2"
        LEVEL="$3"

        shift 3

        case "$NAME" in
            boot|session|recovery|logger-test)
                ;;
            *)
                usage
                ;;
        esac

        case "$LEVEL" in
            INFO|WARN|ERROR)
                ;;
            *)
                usage
                ;;
        esac

        execute_log "$NAME" write "$LEVEL" "$*"
        ;;

    prepare)
        [ "$#" -eq 2 ] || usage

        case "$2" in
            pulseaudio|x11|virgl|monitor|splash|logger-test-raw)
                execute_log "$2" prepare
                ;;
            *)
                usage
                ;;
        esac
        ;;

    *)
        usage
        ;;
esac
