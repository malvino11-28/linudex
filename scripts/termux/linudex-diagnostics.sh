#!/data/data/com.termux/files/usr/bin/bash

set -u
BASE="$HOME/.linudex"
SDCARD_CONFIG="$BASE/sdcard.path"
STORAGE_SCRIPT="$BASE/bin/linudex-storage.sh"
LOGGER="$BASE/bin/linudex-logger.sh"
MONITOR="$BASE/bin/android-monitor-control.sh"
SDCARD_PATH="${LINUDEX_SDCARD_PATH:-}"

if [ -z "$SDCARD_PATH" ] && [ -r "$SDCARD_CONFIG" ]; then
    IFS= read -r SDCARD_PATH < "$SDCARD_CONFIG" || true
fi

GREEN='\033[32m'
YELLOW='\033[33m'
RED='\033[31m'
GRAY='\033[90m'
RESET='\033[0m'

status() {
    local name="$1"
    local state="$2"
    local color="$GRAY"
    case "$state" in
        RUNNING|AVAILABLE|OK) color="$GREEN" ;;
        WARNING|BACKUP_RUNNING) color="$YELLOW" ;;
        MISSING|UNAVAILABLE) color="$RED" ;;
    esac
    printf '%-28s %b%s%b\n' "$name" "$color" "$state" "$RESET"
}

check_process() {
    local name="$1"
    local process="$2"
    if pgrep -x "$process" >/dev/null 2>&1; then
        status "$name" RUNNING
    else
        status "$name" STOPPED
    fi
}

check_script() {
    if [ -x "$2" ]; then
        status "$1" AVAILABLE
    else
        status "$1" MISSING
    fi
}

echo "========================================"
echo "          LinuDex Diagnostics"
echo "========================================"
echo "Date: $(date '+%Y-%m-%d %H:%M:%S')"
echo

echo "[ SERVICES ]"
check_process "PulseAudio" pulseaudio
if pgrep -x termux-x11 >/dev/null 2>&1 || pgrep -f '^termux-x11([[:space:]]|$)' >/dev/null 2>&1; then
    status "Termux:X11" RUNNING
else
    status "Termux:X11" STOPPED
fi
if pgrep -f '(^|/)virgl_test_server_android([[:space:]]|$)' >/dev/null 2>&1; then
    status "VirGL + ANGLE" RUNNING
else
    status "VirGL + ANGLE" STOPPED
fi
if [ -x "$MONITOR" ] && "$MONITOR" status >/dev/null 2>&1; then
    status "Android Monitor" RUNNING
else
    status "Android Monitor" STOPPED
fi
check_process "XFCE Session" xfce4-session

echo
echo "[ STORAGE ]"
if [ -n "$SDCARD_PATH" ] && [ -d "$SDCARD_PATH" ] && [ -r "$SDCARD_PATH" ] && [ -x "$SDCARD_PATH" ]; then
    status "MicroSD" AVAILABLE
    printf 'Path: %s\n' "$SDCARD_PATH"
else
    status "MicroSD" UNAVAILABLE
    echo "Internal storage fallback available if writable."
fi

echo
echo "[ LINUDEX COMPONENTS ]"
check_script "Storage Selector" "$STORAGE_SCRIPT"
check_script "Logging System" "$LOGGER"
check_script "Session Controller" "$HOME/start-linudex.sh"
check_script "Session Manager" "$HOME/start-linudex-session.sh"
check_script "Session Loop" "$HOME/linudex-session-loop.sh"

echo
echo "[ BACKUP ]"
BACKUP_TOOLS=true
for cmd in proot-distro gpg tar gzip sha256sum flock; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        status "$cmd" MISSING
        BACKUP_TOOLS=false
    fi
done
if [ "$BACKUP_TOOLS" = true ]; then
    status "Backup Tools" AVAILABLE
fi
if pgrep -f '[p]root-distro[[:space:]]+backup' >/dev/null 2>&1; then
    status "Debian Backup" BACKUP_RUNNING
else
    status "Debian Backup" STOPPED
fi

echo
echo "[ MEMORY ]"
free -h
echo
echo "[ DISK USAGE ]"
df -h "$HOME"
if [ -n "$SDCARD_PATH" ] && [ -d "$SDCARD_PATH" ] && [ -r "$SDCARD_PATH" ]; then
    df -h "$SDCARD_PATH"
fi

echo
echo "========================================"
echo "       Diagnostics completed"
echo "========================================"
