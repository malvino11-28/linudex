#!/usr/bin/env bash
set -euo pipefail

log() {
    printf '[Linudex] %s\n' "$1"
}

if command -v sudo >/dev/null 2>&1; then
    SUDO='sudo'
elif [ "$(id -u)" -eq 0 ]; then
    SUDO=''
else
    printf '[Linudex] Error: sudo is unavailable and the current user is not root.\n' >&2
    exit 1
fi

log 'Updating Debian package indexes...'
$SUDO apt update

log 'Installing the graphical desktop packages...'
$SUDO apt install -y \
    xfce4 \
    dbus-x11 \
    firefox-esr

# v0.5.0: dependencies for the Windows 10-inspired XFCE layout.
# Theme and icon packs are installed separately from their respective sources.
log 'Installing the v0.5 XFCE personalization components...'
$SUDO apt install -y \
    xfce4-whiskermenu-plugin \
    xfce4-docklike-plugin \
    xfce4-genmon-plugin \
    xfce4-pulseaudio-plugin \
    xfce4-panel-profiles \
    wmctrl \
    x11-utils \
    python3 \
    python3-gi \
    python3-cairo \
    python3-gi-cairo \
    python3-pil \
    gir1.2-gtk-3.0 \
    libglib2.0-bin

printf '\n'
log 'Desktop packages installed.'
printf '%s\n' \
    'Termux:X11 must be running on the Android/Termux side before XFCE can open.' \
    'Use the Termux start-linudex.sh script to launch the complete graphical session.' \
    'v0.5.0 XFCE config and helpers must be installed separately; see configs/ and scripts/debian/.'

# Install the user-level authentication and wallpaper modules.
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
mkdir -p "$HOME/.local/lib/linudex"
install -m 644 "$SCRIPT_DIR/lib/lock_auth.py" "$HOME/.local/lib/linudex/"
install -m 644 "$SCRIPT_DIR/lib/lock_wallpaper.py" "$HOME/.local/lib/linudex/"
log 'Lock Screen modules installed. Configure a password before enabling startup authentication.'
