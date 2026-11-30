#!/data/data/com.termux/files/usr/bin/bash

set -euo pipefail
umask 077

BASE="$HOME/.linudex"
BACKUP_DIR="$BASE/backups"
LOGGER="$BASE/bin/linudex-logger.sh"
DATE=$(date '+%Y-%m-%d_%H-%M-%S')

log() {
    printf '[LinuDex Backup] %s\n' "$2"
    "$LOGGER" write recovery "$1" "$2" || true
}

mkdir -p "$BASE/run"
mkdir -p "$BACKUP_DIR/termux"
mkdir -p "$BACKUP_DIR/debian"

exec 9>"$BASE/run/session.lock"

if ! flock -n 9; then
    log WARN "Close LinuDex before creating a backup."
    exit 1
fi

for cmd in proot-distro gpg tar gzip sha256sum mktemp; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        log ERROR "Required command not found: $cmd"
        exit 1
    fi
done

read -r -s -p "Backup password: " PASSWORD
echo

read -r -s -p "Confirm password: " CONFIRM
echo

if [ -z "$PASSWORD" ] || [ "$PASSWORD" != "$CONFIRM" ]; then
    log ERROR "Invalid or mismatched passwords."
    exit 1
fi

unset CONFIRM

STAGING=$(mktemp -d "$BACKUP_DIR/.backup-XXXXXX")

cleanup() {
    local result=$?

    unset PASSWORD
    rm -rf -- "$STAGING"

    if [ "$result" -ne 0 ]; then
        log ERROR "Backup operation failed."
    fi
}

trap cleanup EXIT

encrypt() {
    gpg --batch \
        --pinentry-mode loopback \
        --passphrase-fd 3 \
        --no-symkey-cache \
        --symmetric \
        --cipher-algo AES256 \
        --compress-algo none \
        --output "$1" \
        3<<< "$PASSWORD"
}

validate() {
    gpg --batch \
        --pinentry-mode loopback \
        --passphrase-fd 3 \
        --no-symkey-cache \
        --decrypt "$1" \
        3<<< "$PASSWORD" |
        gzip -dc |
        tar --ignore-zeros -tf - > /dev/null

    (
        cd "$(dirname "$1")"
        local name
        name=$(basename "$1")

        sha256sum "$name" > "$name.sha256"
        sha256sum -c "$name.sha256"
    )
}

backup_termux() {
    local files=()

    for item in \
        .bashrc \
        .termux \
        .shortcuts \
        .linudex/bin \
        .linudex/sdcard.path \
        start-linudex.sh \
        stop-linudex.sh \
        start-linudex-session.sh \
        linudex-session-loop.sh \
        start-linux-gpu.sh \
        stop-linux-gpu.sh
    do
        if [ -e "$HOME/$item" ]; then
            files+=("$item")
        fi
    done

    [ "${#files[@]}" -gt 0 ]

    tar -czf - -C "$HOME" "${files[@]}"
}

backup_debian() {
    proot-distro login linudex --user linudex -- /bin/bash -c '
        set -euo pipefail

        cd "$HOME"

        FILES=()

        for item in \
            .bashrc \
            .profile \
            .config/xfce4 \
            .config/gtk-3.0 \
            .config/gtk-4.0 \
            .config/Thunar \
            .config/autostart \
            .config/linudex \
            .config/menus \
            .config/mimeapps.list \
            .config/user-dirs.dirs \
            .local/bin \
            .local/lib/linudex \
            .local/share/applications \
            .local/share/icons \
            share/icons/linudex \
            share/wallpapers/lx-wpp.png
        do
            if [ -e "$item" ]; then
                FILES+=("$item")
            fi
        done

        [ "${#FILES[@]}" -gt 0 ]

        tar \
            --exclude=".config/linudex/disable-startup-lock" \
            -czf - "${FILES[@]}"
    '
}

TERMUX_FILE="termux-$DATE.tar.gz.gpg"
DEBIAN_FILE="debian-config-$DATE.tar.gz.gpg"

log INFO "Starting configuration backup."

log INFO "Creating Termux backup..."
backup_termux | encrypt "$STAGING/$TERMUX_FILE"

log INFO "Validating Termux backup..."
validate "$STAGING/$TERMUX_FILE"

log INFO "Creating Debian configuration backup..."
backup_debian | encrypt "$STAGING/$DEBIAN_FILE"

log INFO "Validating Debian backup..."
validate "$STAGING/$DEBIAN_FILE"

unset PASSWORD

mv -- \
    "$STAGING/$TERMUX_FILE" \
    "$STAGING/$TERMUX_FILE.sha256" \
    "$BACKUP_DIR/termux/"

mv -- \
    "$STAGING/$DEBIAN_FILE" \
    "$STAGING/$DEBIAN_FILE.sha256" \
    "$BACKUP_DIR/debian/"

log INFO "Backup integrity: OK"
log INFO "All backups completed successfully."

echo
ls -lh \
    "$BACKUP_DIR/termux/$TERMUX_FILE" \
    "$BACKUP_DIR/debian/$DEBIAN_FILE"
