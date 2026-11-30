#!/data/data/com.termux/files/usr/bin/bash

set -euo pipefail

umask 077

CONFIG_FILE="$HOME/.linudex/sdcard.path"
INTERNAL_DIR="$HOME/.linudex"
SDCARD_PATH="${LINUDEX_SDCARD_PATH:-}"

if [ -z "$SDCARD_PATH" ] && [ -r "$CONFIG_FILE" ]; then
    IFS= read -r SDCARD_PATH < "$CONFIG_FILE" || true
fi

is_writable() {
    local directory="$1"
    local test_file

    if [ ! -d "$directory" ]; then
        return 1
    fi

    test_file=$(mktemp "$directory/.linudex-test.XXXXXX") || return 1

    if ! printf 'LinuDex storage test\n' > "$test_file"; then
        rm -f -- "$test_file"
        return 1
    fi

    rm -- "$test_file"
}

select_storage() {
    local directory="$1"
    local sd_destination

    if [ -n "$SDCARD_PATH" ] && [ -d "$SDCARD_PATH" ]; then
        sd_destination="$SDCARD_PATH/LinuDex/$directory"

        if mkdir -p "$sd_destination" 2>/dev/null &&
           is_writable "$sd_destination" 2>/dev/null; then
            printf '%s\n' "$sd_destination"
            return 0
        fi
    fi

    local internal_destination="$INTERNAL_DIR/$directory"

    if mkdir -p "$internal_destination" &&
       is_writable "$internal_destination"; then
        printf '%s\n' "$internal_destination"
        return 0
    fi

    printf '[LinuDex] ERROR: No writable storage available.\n' >&2
    return 1
}

case "${1:-}" in
    logs)
        select_storage logs
        ;;
    backups)
        select_storage backups
        ;;
    *)
        printf 'Usage: %s {logs|backups}\n' "$0" >&2
        exit 2
        ;;
esac
