#!/data/data/com.termux/files/usr/bin/bash

set -euo pipefail

DISTRO_NAME="${LINUDEX_DISTRO_NAME:-linudex}"
LINUX_USER="${LINUDEX_USER:-linudex}"
DISPLAY_NUMBER="${LINUDEX_DISPLAY:-:1}"
PULSE_SERVER_ADDRESS="${LINUDEX_PULSE_SERVER:-tcp:127.0.0.1}"

# v0.7.0 - Optional microSD storage (set the Android volume path before startup).
SDCARD_PATH="${LINUDEX_SDCARD_PATH:-}"
SDCARD_MOUNT="/mnt/linudex-sd"
STORAGE_ARGS=()
LOGGER="$HOME/.linudex/bin/linudex-logger.sh"

log() {
    local message="$1"
    local level="INFO"

    case "$message" in
        Warning:*)
            level="WARN"
            ;;

        Error:*)
            level="ERROR"
            ;;
    esac

    printf '[Linudex] %s\n' "$message" || true

    "$LOGGER" write session "$level" "$message" || true
}

cleanup() {
    log 'Starting session cleanup...'

    log 'Stopping Android status monitor...'
    "$HOME/.linudex/bin/android-monitor-control.sh" stop || true

    log 'Stopping VirGL graphics server...'
    bash "$HOME/stop-linux-gpu.sh" ||
        log 'Warning: VirGL could not be stopped.'

    log 'Stopping Termux:X11...'

    if [ -n "${X11_PID:-}" ]; then
        kill "$X11_PID" 2>/dev/null || true
    fi

    if command -v am >/dev/null 2>&1; then
        am broadcast \
            -a com.termux.x11.ACTION_STOP \
            -p com.termux.x11 \
            >/dev/null 2>&1 || true
    fi

    if [ -n "${X11_PID:-}" ]; then
        for ((attempt=1; attempt<=20; attempt++)); do
            if ! kill -0 "$X11_PID" 2>/dev/null; then
                break
            fi
            sleep 0.25
        done
    fi

    if [ -n "${X11_SOCKET:-}" ] &&
       ! pgrep -x termux-x11 >/dev/null &&
       ! pgrep -f '^termux-x11([[:space:]]|$)' >/dev/null
    then
        if [ -S "$X11_SOCKET" ]; then
            rm -f "$X11_SOCKET"
        fi
    fi

    log 'Stopping PulseAudio...'
    pulseaudio -k 2>/dev/null || true

    log 'Session cleanup completed.'
}

trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

for command_name in termux-x11 proot-distro pulseaudio; do
	if ! command -v "$command_name" >/dev/null 2>&1; then
		log "Error: required command not found: $command_name"
		exit 1
	fi
done

log 'Clearing stale PulseAudio server...'
pulseaudio -k 2>/dev/null || true
sleep 1

log 'Clearing stale PulseAudio runtime state...'
rm -rf "$TMPDIR/pulse"

log 'Starting PulseAudio bridge...'

PULSE_STARTED=false

for attempt in 1 2 3; do
	log "PulseAudio attempt $attempt/3..."

	pulseaudio -k 2>/dev/null || true
	rm -rf "$TMPDIR/pulse"

	if pulseaudio \
		--start \
		--load="module-native-protocol-tcp auth-ip-acl=127.0.0.1 auth-anonymous=1" \
		--exit-idle-time=-1
	then
		PULSE_STARTED=true
		break
	fi

	sleep 3
done

if [ "$PULSE_STARTED" != true ]; then
	log 'Error: PulseAudio failed to start.'
	exit 1
fi 

log 'Clearing any stale Termux:X11 server...'
pkill termux-x11 2>/dev/null || true
sleep 1

log "Starting Termux:X11 on display $DISPLAY_NUMBER..."
termux-x11 "$DISPLAY_NUMBER" &
X11_PID=$!

X11_DISPLAY="${DISPLAY_NUMBER#:}"
X11_DISPLAY="${X11_DISPLAY%%.*}"
X11_SOCKET="$TMPDIR/.X11-unix/X${X11_DISPLAY}"

log 'Waiting for Termux:X11 socket...'
X11_READY=false
for ((attempt=1; attempt<=40; attempt++)); do
    if [ -S "$X11_SOCKET" ]; then
        X11_READY=true
        break
    fi
    if ! kill -0 "$X11_PID" 2>/dev/null; then
        break
    fi
    sleep 0.25
done

if [ "$X11_READY" != true ]; then
    log 'Error: Termux:X11 socket was not created.'
    exit 1
fi

log 'Termux:X11 socket detected.'

if command -v am >/dev/null 2>&1; then
    log 'Opening Termux:X11 Android activity...'

    X11_ACTIVITY_STARTED=false

    for attempt in 1 2 3; do
        log "Termux:X11 activity attempt $attempt/3..."

        if am start \
            --user 0 \
            -W \
            -n com.termux.x11/com.termux.x11.MainActivity
        then
            X11_ACTIVITY_STARTED=true
            break
        fi

        if [ "$attempt" -lt 3 ]; then
            sleep 3
        fi
    done

    if [ "$X11_ACTIVITY_STARTED" != true ]; then
        log 'Warning: failed to open Termux:X11 activity.'
    fi
fi

# v0.5
log 'Starting Android status monitor...'
"$HOME/.linudex/bin/android-monitor-control.sh" start ||
	log 'Warning: Android monitor could not be started.'

# v0.8.0 - Automatic VirGL server startup
log 'Starting VirGL + ANGLE graphics server...'

if bash "$HOME/start-linux-gpu.sh"; then
    log 'VirGL graphics server available.'
else
    log 'Warning: VirGL failed to start. Continuing without GPU acceleration.'
fi

# v0.7.0 - MicroSD integration
if [ -n "$SDCARD_PATH" ] && [ -d "$SDCARD_PATH" ] && [ -r "$SDCARD_PATH" ] && [ -x "$SDCARD_PATH" ]; then
    log 'MicroSD detected. Integrating secondary storage...'
    STORAGE_ARGS+=(--bind "$SDCARD_PATH:$SDCARD_MOUNT")
else
    log 'Warning: MicroSD unavailable or not configured. Starting without secondary storage.'
fi

log "Starting Debian '$DISTRO_NAME' as user '$LINUX_USER'..."
proot-distro login "$DISTRO_NAME" \
	--user "$LINUX_USER" \
	--shared-tmp \
	"${STORAGE_ARGS[@]}" \
	--env DISPLAY="$DISPLAY_NUMBER" \
	--env PULSE_SERVER="$PULSE_SERVER_ADDRESS" \
	-- bash -lc '
		export XDG_RUNTIME_DIR=/tmp/runtime-linudex
		mkdir -p "$XDG_RUNTIME_DIR"
		chmod 700 "$XDG_RUNTIME_DIR"
		unset LC_ALL LC_CTYPE
		export LANG=pt_BR.UTF-8		
		if [ -x "$HOME/.local/bin/linudex-desktop-start" ]; then
            exec dbus-launch --exit-with-session "$HOME/.local/bin/linudex-desktop-start"
        fi
        exec dbus-launch --exit-with-session xfce4-session
	'
