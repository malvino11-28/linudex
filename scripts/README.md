# Linudex Scripts

[Português](README.pt.md)

This directory contains helper scripts used to reproduce and operate the Linudex software stack.

As of v0.2.0, the scripts cover not only the initial Debian installation but also the desktop environment, audio, essential applications, automatic boot via Android, and manual control shortcuts.

The scripts are separated by the environment in which they must be executed. **Do not run every script from the same shell.**

## Structure

```text
scripts/
├── README.md
├── README.pt.md
├── android/
│   └── android12-phantom-process.ps1
├── termux/
│   ├── setup-termux.sh
│   ├── install-debian.sh
│   ├── start-linudex.sh
│   ├── stop-linudex.sh
│   ├── boot/
│   │   └── 20-start-linudex
│   └── widget/
│       ├── Start-Linudex
│       └── Stop-Linudex
└── debian/
    ├── setup-debian.sh
    ├── install-desktop.sh
    └── install-apps.sh

```

## Execution map

| Script                                  | Run from                    | Purpose                                                                                        | Status    |
| --------------------------------------- | --------------------------- | ---------------------------------------------------------------------------------------------- | --------- |
| `termux/setup-termux.sh`                | Termux                      | Installs the necessary packages in Termux, including PRoot-Distro, PulseAudio and Termux:X11.  | Pending   |
| `termux/install-debian.sh`              | Termux                      | Installs Debian 13 ARM64 through PRoot-Distro using the local name.                            | Pending   |
| `debian/setup-debian.sh`                | Debian as root              | Updates Debian, installs basic tools, creates the `linudex` user and configures `sudo`.        | Pending   |
| `debian/install-desktop.sh`             | Debian                      | Installs XFCE, D-Bus/X11 support and necessary components for the graphical session and audio. | Pending   |
| `debian/install-apps.sh`                | Debian                      | Installs the essential applications used in the v0.2.0 Daily Driver environment.               | Pending   |
| `termux/start-linudex.sh`               | Termux                      | Starts PulseAudio, Termux:X11, Debian and the XFCE session.                                    | Pending   |
| `termux/stop-linudex.sh`                | Termux                      | Stops XFCE, Termux:X11 and PulseAudio.                                                         | Pending   |
| `termux/boot/20-start-linudex`          | Termux:Boot                 | Waits for Android to boot up and automatically runs Linudex.                                   | Available |
| `termux/widget/Start-Linudex`           | Termux:Widget               | Allows starting Linudex manually through an Android/DeX shortcut.                              | Available |
| `termux/widget/Stop-Linudex`            | Termux:Widget               | Allows stopping Linudex manually through an Android/DeX shortcut.                              | Available |
| `android/android12-phantom-process.ps1` | Windows PowerShell with ADB | Applies the workaround for the Android 12 Phantom Process Killer.                              | Pending   |

## Recommended installation order

### 1. Prepare Termux

From Termux:

```bash
chmod +x scripts/termux/*.sh
./scripts/termux/setup-termux.sh

```

The Termux:X11 Android APK is a separate component and must still be installed manually.

If Termux was installed from F-Droid, use the Termux:X11 APK variant without `sharedUid`.

Termux, Termux:X11, Termux:Boot, and Termux:Widget must all use compatible installation sources.

### 2. Install Debian

From Termux:

```bash
./scripts/termux/install-debian.sh

```

Then enter Debian as root:

```bash
proot-distro login linudex

```

### 3. Configure Debian

Inside Debian, as root:

```bash
chmod +x /path/to/setup-debian.sh
/path/to/setup-debian.sh

```

The script:

- updates Debian packages;
- installs basic tools;
- creates the `linudex` user;
- adds the user to the `sudo` group;
- creates an explicit rule in `/etc/sudoers.d/linudex`.

The explicit `sudo` rule is necessary because PRoot sessions might not load the user's supplementary groups in the same way a conventional Linux installation does.

### 4. Install the desktop

Inside Debian:

```bash
/path/to/install-desktop.sh

```

This script installs the graphical base used by Linudex:

```text
XFCE
D-Bus X11
PulseAudio utilities
PulseAudio Volume Control

```

### 5. Install essential applications

Still inside Debian:

```bash
/path/to/install-apps.sh

```

v0.2.0 uses a lean set of applications for daily use:

```text
Firefox ESR
LibreOffice Writer
LibreOffice Calc
LibreOffice Impress
Evince
VLC
Ristretto
Mousepad
Galculator
Xarchiver

```

It also installs compression utilities, Thunar integration, pt-BR language packs, spell checking, and fonts with better compatibility for Microsoft Office documents.

## Phantom Process Killer — Android 12

Linudex spawns several child processes. Android 12 may kill this process tree through the Phantom Process Killer, causing:

```text
[Process completed (signal 9) - press Enter]

```

With ADB configured on a Windows computer:

```powershell
.\android12-phantom-process.ps1

```

The script increases the phantom process limit used during Linudex testing.

## Start Linudex manually

From Termux:

```bash
./scripts/termux/start-linudex.sh

```

The script:

1. kills old PulseAudio instances;
2. starts the audio bridge;
3. removes residual Termux:X11 instances;
4. starts the X11 server;
5. opens the Termux:X11 Android Activity;
6. enters Debian as the `linudex` user;
7. starts the XFCE session.

The script also runs a cleanup routine when the session ends.

## Stop Linudex

From a Termux session:

```bash
./scripts/termux/stop-linudex.sh

```

The script stops:

```text
XFCE
Termux:X11
PulseAudio

```

## Automatic boot with Termux:Boot

The file:

```text
termux/boot/20-start-linudex

```

must be installed in:

```text
~/.termux/boot/20-start-linudex

```

Example:

```bash
mkdir -p ~/.termux/boot

cp scripts/termux/boot/20-start-linudex \
   ~/.termux/boot/20-start-linudex

chmod +x ~/.termux/boot/20-start-linudex

```

Termux:Boot must be opened manually at least once after installation.

During boot, the script follows this flow:

```text
Android boot
    ↓
stabilization period
    ↓
start-linudex.sh

```

A process log is stored at:

```text
~/linudex-boot.log

```

To view it:

```bash
cat ~/linudex-boot.log

```

### Automatic Termux:X11 opening

`start-linudex.sh` uses the Android Activity Manager to automatically launch the Termux:X11 interface.

On some devices, you may need to grant permission to Termux:

```text
Settings
→ Apps
→ Special app access
→ Display over other apps
→ Termux

```

Without this permission, Android might block launching the Termux:X11 Activity when Linudex is started in the background by Termux:Boot.

## Control via Termux:Widget

The files:

```text
termux/widget/Start-Linudex
termux/widget/Stop-Linudex

```

must be copied to:

```text
~/.shortcuts/

```

Example:

```bash
mkdir -p ~/.shortcuts

cp scripts/termux/widget/Start-Linudex ~/.shortcuts/
cp scripts/termux/widget/Stop-Linudex ~/.shortcuts/

chmod 700 ~/.shortcuts/Start-Linudex
chmod 700 ~/.shortcuts/Stop-Linudex

```

After this, Termux:Widget can be added to Android or Samsung DeX to allow manual control of the environment without typing commands.

## Configuration variables

The scripts accept a few optional environment variables:

```bash
LINUDEX_DISTRO_NAME=linudex
LINUDEX_USER=linudex
LINUDEX_DISPLAY=:1
LINUDEX_DEBIAN_IMAGE=debian:13
LINUDEX_PULSE_SERVER=tcp:127.0.0.1

```

The defaults reproduce the official environment used during v0.2.0 development.

## Safety and scope

- No password is stored in the repository.
- The scripts do not root Android.
- Debian runs through PRoot-Distro.
- The `root` user inside PRoot does not have actual root privileges over Android.
- The PulseAudio server only accepts connections via the local address used by Linudex.
- The Phantom Process Killer workaround modifies an Android setting via ADB.
- Scripts intended for Android 12 should not be applied automatically on other versions without validation.
- Review scripts before executing them on a different device or environment.

## Scope of v0.2.0

v0.2.0 expands upon the v0.1.0 script automation with:

- audio via PulseAudio;
- Daily Driver environment;
- essential applications;
- automatic boot;
- Termux:Boot integration;
- Termux:Widget integration;
- automatic Termux:X11 Activity launching;
- more comprehensive process management during start/stop.

XFCE visual configurations and Termux:X11 specific preferences are kept separately in the `configs/` directory.

## Experimental compatibility helpers — v0.3.0

The following helper scripts were used during development but are **not yet published** in this repository. They must be exported from the tested device, reviewed and committed before the instructions can be treated as a reproducible installation procedure.

| Script               | Run from | Purpose                                                                           | Status              |
| -------------------- | -------- | --------------------------------------------------------------------------------- | ------------------- |
| `start-linux-gpu.sh` | Termux   | Select the VirGL/ANGLE Linux OpenGL profile                                       | Pending publication |
| `start-wine-gpu.sh`  | Termux   | Select the VirGL/ANGLE Direct3D profile                                           | Pending publication |
| `run-x86_64.sh`      | Debian   | Launch Linux x86-64 programs using the manually built Box64                       | Pending publication |
| `stop-xow64-wine.sh` | Debian   | Stop Wine processes for the active prefix without shutting down XFCE/X11          | Pending publication |
| `depotdownloader.sh` | Debian   | Start the native ARM64 DepotDownloader with the required .NET environment setting | Pending publication |
| `xow64`              | Debian   | Launch Windows x86-64 programs in the configured Wine environment                 | Pending publication |

These names refer to files in the local home directories and do not imply that they exist under `scripts/` in this repository. Once a script has been published, update its status and add its repository location. Do not link to nonexistent files.

The working Wine baseline uses Box64 0.3.4, Wine 9.18-staging and WineD3D 9.2. Experimental Box64 builds used in Steam memory investigations are not required for the validated configuration.

**Safety:** the experimental `~/xow64 q` shutdown command can terminate unrelated desktop processes and should not be documented as a safe stop procedure. Use the prefix-scoped `~/stop-xow64-wine.sh` only after its tested implementation has been reviewed and published.

See [Software Setup](../docs/software.md) and [Architecture](../docs/architecture.md) for more details.

## Desktop integration and Android monitor — v0.5.0

v0.5.0 adds two **Termux host** scripts (`android-monitor.sh`, `android-monitor-control.sh`) and three **Debian guest** helpers (`linudex-status`, `linudex-desktop-button`, `linudex-toggle-desktop`). Termux reads status through `Termux:API` and writes JSON under `$HOME/.linudex/status`, while Debian reads those files to populate Genmon. See [Architecture](../docs/architecture.md) and [Software Setup](../docs/software.md).

| Environment                   | Component                    | Function                                    |
| ----------------------------- | ---------------------------- | ------------------------------------------- |
| Termux: `$HOME/.linudex/bin/` | `android-monitor.sh`         | Periodically fetches battery and Wi-Fi JSON |
| Termux: `$HOME/.linudex/bin/` | `android-monitor-control.sh` | Starts/stops monitor and manages PID/status |
| Debian: `~/.local/bin/`       | `linudex-status`             | Converts JSON into Genmon markup            |
| Debian: `~/.local/bin/`       | `linudex-desktop-button`     | Declares the panel button's click action    |
| Debian: `~/.local/bin/`       | `linudex-toggle-desktop`     | Toggles X11 desktop visibility via `wmctrl` |
| Debian: `/usr/local/bin/`     | `chromium-gpu`               | Experimental Chromium launcher wrapper      |

The local Start/Stop scripts already controlled the monitor during testing. The Debian desktop session uses `LANG=pt_BR.UTF-8`; the host requires both the `termux-api` package and the Android Termux:API app. The monitor and PulseAudio are separate components: Start/Stop controls the monitor; PulseAudio remains a loopback TCP bridge.

**Security:** do not present Chromium's `--no-sandbox` wrapper as a secure general browsing option. XFCE configurations are managed under [`configs/`](../configs/README.md), not here.

## Desktop usability helpers — v0.5.1

The following helpers were validated in **Debian** under `~/.local/bin/`; their source files must be added to the repository before the v0.5.1 tag.

| Helper                        | Purpose                                                                                                   |
| ----------------------------- | --------------------------------------------------------------------------------------------------------- |
| `linudex-android-settings`    | Opens Wi-Fi/Bluetooth settings through TermuxAm, not `/system/bin/am`                                     |
| `linudex-wifi-click`          | Adds `<iconclick>` to `linudex-status wifi` output                                                        |
| `linudex-quickmenu-indicator` | Emits the SVG icon and click action for the up-arrow Genmon                                               |
| `linudex-quickmenu`           | Opens an on-demand GTK menu: Bluetooth, Photo Gallery (`gthumb`), and Settings (`xfce4-settings-manager`) |

TermuxAm lives at `/data/data/com.termux/files/usr/bin/am`; actions used are `android.settings.WIFI_SETTINGS` and `android.settings.BLUETOOTH_SETTINGS`. No extra persistent daemon was required. Inside Debian, `linudex-quickmenu` requires `python3-gi` and `gir1.2-gtk-3.0`; the gallery requires `gthumb`. The final QuickMenu labels and messages are in English. These helpers are distinct from the Linudex startup scripts, which remain unchanged.

LinuDex Search is a compiled XFCE plugin, not a startup script. Building requires `build-essential`, `pkg-config`, `libgtk-3-dev`, `libxfce4panel-2.0-dev`, and `libxfce4ui-2-dev`. Its source must be published alongside the plugin before release; see [Software Setup](../docs/software.md) for the validated behavior.

## Samsung Internet Android launcher — v0.5.2

`linudex-samsung-browser` is a small Debian-side helper installed at `~/.local/bin/`. It calls TermuxAm using the tested path `/data/data/com.termux/files/usr/bin/am` and Android package `com.sec.android.app.sbrowser`. The helper opens the **Android application**, not a Debian/X11 process. It can be launched from XFCE's application menu or a pinned Docklike launcher; reactivating it brings Samsung Internet back to the foreground in the tested DeX environment.

```bash
install -Dm755 scripts/debian/linudex-samsung-browser "$HOME/.local/bin/linudex-samsung-browser"
"$HOME/.local/bin/linudex-samsung-browser"
```

The corresponding `.desktop` file is maintained under `configs/`, because it is an optional XFCE presentation setting.

## Manual graphics and startup checks — v0.6.0

The v0.6.0 Termux startup script `termux/start-linudex.sh` fixes Android activity retry handling and checks the X11 socket before continuing, removing fixed X11 startup delays. The prior PulseAudio procedure and stop behavior were intentionally preserved.

The new optional utilities reproduce the validated **manual** VirGL/ANGLE path on the Galaxy S10+ Mali-G76:

| Script | Run in | Purpose |
| --- | --- | --- |
| `termux/start-linux-gpu.sh` | Termux host | Start `virgl_test_server_android --angle-gl` on demand and write `~/.linudex/logs/virgl.log` |
| `debian/linudex-gpu` | Debian guest | Use `GALLIUM_DRIVER=virpipe` for only the supplied application |

Install into the same locations used during device validation:

```bash
# Termux (from repository root on the host):
cp scripts/termux/start-linux-gpu.sh "$HOME/start-linux-gpu.sh"
chmod +x "$HOME/start-linux-gpu.sh"
bash "$HOME/start-linux-gpu.sh"

# Debian (from a repository copy accessible in Debian):
install -Dm755 scripts/debian/linudex-gpu "$HOME/.local/bin/linudex-gpu"
linudex-gpu glxgears -info
```

`linudex-gpu` requires an already-running VirGL server and the shared `/tmp/.virgl_test` socket. It does **not** automatically start or stop the server, change the XFCE renderer, or configure Mesa globally. Real application performance tests are deferred. The legacy v0.3.0 experimental `start-wine-gpu.sh` workflow is not replaced or claimed to be validated by these scripts. See [Benchmarks](../docs/benchmarks.md).

## Android game launcher helpers — v0.6.1

The following scripts were **created and tested locally on the Debian guest** under `~/.local/bin/`. They are not part of the checked-in `scripts/debian/` directory yet. Do not claim that a fresh clone installs them automatically. They use TermuxAm's Android activity manager; unlike the v0.6.0 `linudex-gpu` helper, they do not change Mesa or VirGL settings.

| Local script | Validated Android action | Behavior |
| --- | --- | --- |
| Existing Cinderbox launcher | **Stardew Valley** entry | Preserved in v0.6.1. See [LDX-004](#cinderbox-ldx-004) for the update. |
| `linudex-goose` | `com.dalmac.untitledgooseport/.UnityPlayerActivity` | Opens Untitled Goose Game directly |
| `linudex-botw` | `com.botwrecomp.android/com.botwrecompandroid.BOTWRecompAndroidActivity` | Opens BOTWRecompAndroid directly |
| `linudex-lovers` | `com.winlator/.MainActivity` | Opens Winlator's previously selected **Shortcuts** section; select Lovers inside Winlator |

The script body of each newly tested helper is a Bash shebang followed by the appropriate call:

```bash
/data/data/com.termux/files/usr/bin/am start --user 0 -n PACKAGE/ACTIVITY
```

Use the corresponding values in the table (without placeholders) and mark the helper executable with `chmod +x`. Package-only implicit `MAIN` intents failed on this device; explicit `-n` activity pairs succeeded. To recheck an activity after an APK update, inspect `adb shell dumpsys package <package>` on the host and find its `MAIN` / `LAUNCHER` entry.

### Reusable Android launcher script

Each user can substitute a different installed game. In the Debian guest, create `~/.local/bin/linudex-my-game` with this **example** (the package and activity below are placeholders, not a real tested title):

```bash
#!/usr/bin/env bash

PACKAGE="com.example.game"
ACTIVITY=".MainActivity"

/data/data/com.termux/files/usr/bin/am start --user 0 -n "$PACKAGE/$ACTIVITY"
```

Identify the installed package and its launchable activity using ADB on the Android host or connected PC:

```bash
adb shell pm list packages -3
adb shell dumpsys package com.example.game
```

Find the `android.intent.action.MAIN` entry with `android.intent.category.LAUNCHER`. Replace both values in the script with the actual `package/Activity` pair; some activities use a fully qualified class name instead of the leading-dot shorthand. Then run `chmod +x ~/.local/bin/linudex-my-game` and test it **from Debian** before creating its XFCE entry. This launcher works only when the Android activity can be started externally; wrappers such as Winlator may expose only their frontend, not the selected Windows game.

The corresponding generic `.desktop` example is in [Configurations](../configs/README.md).

The locally installed XFCE desktop files are `~/.local/share/applications/untitled-goose-game.desktop`, `zelda-botw.desktop`, and `lovers.desktop`. Their `Exec` commands target the local helpers, while icons are selected separately through the XFCE launcher editor; see [Configurations](../configs/README.md). No new launchers were added to Linudex automatic boot.

## Shared storage and folder thumbnails — v0.7.0

On the Termux host, identify the accessible microSD volume (for example, the tested device used `/storage/F0E9-334E`). Set `LINUDEX_SDCARD_PATH` to its actual path before launching `start-linudex.sh`, including in the environment of any automatic boot launcher if used. Without a configured, accessible path, startup continues without the optional bind. The target is `/mnt/linudex-sd`; in Debian, create `ln -sT /mnt/linudex-sd ~/SDStorage` once. Do not make the underlying unbound mount directory writable. The tested device used a fixed path; the configurable environment-variable variant is a repository adaptation, not a separate device-tested build.

The optional Debian helper `debian/linudex-folder-thumbnailer` belongs at `~/.local/bin/linudex-folder-thumbnailer` with executable permissions. Install ImageMagick, supply locally licensed PNGs named `android-storage.png` and `sd-storage.png` in `~/.local/share/linudex/icons/`, and register the thumbnailer as described in [Configurations](../configs/README.md). The helper selects the image only for the two storage paths; it does not change the folder contents. No third-party icons are bundled. See [Software Setup](../docs/software.md) for migration, validation and rollback.

## Desktop experience and lifecycle — v0.8.0

| Script | Environment | Purpose |
| --- | --- | --- |
| `termux/start-linudex.sh` | Termux | Exclusive flock lock |
| `termux/linudex-session-loop.sh` | Termux | Restart controller |
| `termux/start-linudex-session.sh` | Termux | Startup and centralized cleanup |
| `termux/stop-linudex.sh` | Termux | Controlled shutdown |
| `termux/start-linux-gpu.sh` / `stop-linux-gpu.sh` | Termux | PID-managed VirGL server |
| `debian/linudex-quickmenu` / `linudex-quickmenu-service` / `linudex-quickmenu-legacy` | Debian | D-Bus launcher, service and fallback |
| `debian/linudex-go-dex` | Debian | Return to Samsung HOME |
| `debian/linudex-restart` / `linudex-shutdown` | Debian | Linux session control |
| `debian/linudex-power-menu` | Debian | Portuguese GTK3 power menu |
| `debian/linudex-desktop-start` / `linudex-splash` | Debian | Graphical startup and splash |

On the host, install util-linux and the lifecycle scripts in HOME:
```bash
for script in start-linudex.sh linudex-session-loop.sh start-linudex-session.sh stop-linudex.sh start-linux-gpu.sh stop-linux-gpu.sh; do
    install -m 755 "scripts/termux/$script" "$HOME/$script"
done
mkdir -p ~/.termux/boot
install -m 755 scripts/termux/boot/20-start-linudex ~/.termux/boot/20-start-linudex
```

In Debian, from an accessible repository copy:
```bash
sudo apt install python3-gi gir1.2-gtk-3.0 python3-cairo python3-gi-cairo libglib2.0-bin x11-utils
mkdir -p ~/.local/bin ~/.config/autostart
for script in linudex-quickmenu linudex-quickmenu-service linudex-quickmenu-legacy linudex-go-dex linudex-restart linudex-shutdown linudex-power-menu linudex-desktop-start linudex-splash; do
    install -m 755 "scripts/debian/$script" "$HOME/.local/bin/$script"
done
install -m 644 configs/debian/autostart/linudex-quickmenu.desktop ~/.config/autostart/
```

Adjust the autostart Exec user path if needed. Retain the LX logo at ~/share/icons/linudex/lx.png, previous QuickMenu CSS, Android monitor and optional microSD bind. Enable XFWM compositing for visual effects. Restart the session to activate the service. Configure Whisker as described in the configuration guide. VirGL starts automatically, but linudex-gpu remains opt-in per application. External stop uses SIGTERM; save work first. Debian restart and shutdown use XFCE logout and do not power off Android.

## Lock Screen and authentication — v0.8.1

| Script | Purpose |
| --- | --- |
| `debian/lib/lock_auth.py` | Independent Scrypt credential and attempt limiter |
| `debian/lib/lock_wallpaper.py` | Random local wallpaper selection and fallback |
| `debian/linudex-lockscreen` | GTK3/Cairo lock screen and input grab |
| `debian/linudex-power-menu` | Lock, restart and shutdown actions |
| `debian/linudex-splash` / `linudex-desktop-start` | Startup handoff after input capture |

Run inside Debian as the desktop user, from the repository root:

```bash
sudo apt install python3-pil
mkdir -p ~/.local/lib/linudex ~/.local/bin ~/share/wallpapers/lockscreen
mkdir -p -m 700 ~/.config/linudex
install -m 644 scripts/debian/lib/*.py ~/.local/lib/linudex/
install -m 755 scripts/debian/linudex-lockscreen ~/.local/bin/
python3 ~/.local/lib/linudex/lock_auth.py --setup
python3 ~/.local/lib/linudex/lock_auth.py --test
linudex-lockscreen --test-lock
```

If a credential already exists, use `--test` instead of `--setup`. Save work before testing. Only after validating authentication and input capture, install the new power menu, splash and desktop starter:

```bash
for script in linudex-power-menu linudex-splash linudex-desktop-start; do
    install -m 755 "scripts/debian/$script" "$HOME/.local/bin/$script"
done
```

The updated starter requires a configured credential unless the user creates `~/.config/linudex/disable-startup-lock`. Recovery: stop the session from native Termux, log into Debian without DISPLAY, use `lock_auth.py --reset` or create the disable marker; remove the marker to re-enable startup authentication. The DISPLAY check only discourages accidental use, not unauthorized access. See [Software Setup](../docs/software.md). Never publish the credential file, cache, backups or private wallpaper collection.

Normal execution (or `--lock`) has no timeout; `--preview`, `--test-auth` and `--test-lock` retain the 180-second development timeout. Exit 0 indicates successful authentication in definitive mode; 75 means duplicate instance. A failed input grab exits nonzero. The startup splash waits for a pipe notification before fading and requests logout if the lock fails. This is an X11 session convenience lock, not Android-level security.

## Centralized event logging — v0.9.0

| Script | Purpose |
| --- | --- |
| `termux/linudex-storage.sh` | Select writable microSD or internal storage for logs/backups |
| `termux/linudex-logger.sh` | Timestamped INFO/WARN/ERROR events and rotation; prepare raw log paths |
| `termux/boot/20-start-linudex` | Boot events, with legacy log as fallback |
| `termux/start-linudex.sh`, `termux/linudex-session-loop.sh`, `termux/start-linudex-session.sh` | Session lifecycle events |

In native Termux, save work, stop LinuDex and back up the existing scripts outside the boot directory before installing. Keep only one active LinuDex boot script; the extensionless entry is canonical. Install from the repository root:

```bash
mkdir -p ~/.linudex/bin ~/.linudex/run
install -m 700 scripts/termux/linudex-storage.sh ~/.linudex/bin/
install -m 700 scripts/termux/linudex-logger.sh ~/.linudex/bin/
# Replace with the real microSD volume path; omit if no card is used.
printf '%s\n' '/storage/XXXX-XXXX' > ~/.linudex/sdcard.path
for script in start-linudex.sh linudex-session-loop.sh start-linudex-session.sh; do
    install -m 700 "scripts/termux/$script" "$HOME/$script"
done
install -m 700 scripts/termux/boot/20-start-linudex ~/.termux/boot/20-start-linudex
```

The repository session script retains its existing `LINUDEX_SDCARD_PATH` bind configuration; preserve the working bind on your device. The selector reads `sdcard.path` independently, unless overridden by a nonempty environment variable. Do not publish private logs or credentials.

Run `~/.linudex/bin/linudex-logger.sh write logger-test INFO "test"` and check the selected directory (use `linudex-storage.sh logs`). Use `LINUDEX_SDCARD_PATH=/storage/0000-0000` to simulate an absent card. Rotation starts before a write when the current file reaches 2 MiB; three previous generations are retained. `LINUDEX_LOG_MAX_BYTES` can override the threshold for tests. `prepare` is reserved for raw service output and must only be called when the corresponding writer is inactive. The integrated categories are boot and session only; individual service output and the unrotated legacy boot log remain separate.

## Encrypted configuration backup — v0.9.0

`termux/linudex-backup.sh` creates matching Termux and Debian configuration archives in native Termux. Stop the desktop and other Debian sessions before running it. Install GnuPG, tar, gzip, coreutils and util-linux (flock) alongside PRoot-Distro. Install from the repository root (if the symlink already exists, verify its target):

```bash
mkdir -p ~/.linudex/bin
install -m 700 scripts/termux/linudex-backup.sh ~/.linudex/bin/
bash -n ~/.linudex/bin/linudex-backup.sh
ln -s "$HOME/.linudex/bin/linudex-backup.sh" "$PREFIX/bin/linudex-backup"
linudex-backup
```

Enter and confirm the backup password. Both archives use Gzip and GPG AES-256; decrypt/TAR checks and SHA-256 verification precede publication from a temporary staging directory. Files go to `~/.linudex/backups/{termux,debian}/` only, never the card; status is recorded in `recovery.log`. Copy the encrypted pairs and checksum files to trusted external storage and retain the password separately. This is not a complete distro backup. See [Software setup](../docs/software.md) for selective restoration.

## System diagnostics — v0.9.0

`termux/linudex-diagnostics.sh` reports service presence, configured card accessibility, executable components, backup prerequisites, experimental PRoot full-backup process presence, RAM/swap and filesystem space. Install from the repository root:

```bash
mkdir -p ~/.linudex/bin
install -m 700 scripts/termux/linudex-diagnostics.sh ~/.linudex/bin/
bash -n ~/.linudex/bin/linudex-diagnostics.sh
ln -s "$HOME/.linudex/bin/linudex-diagnostics.sh" "$PREFIX/bin/linudex-diagnostics"
linudex-diagnostics
```

Run in native Termux while the desktop is stopped or from a second Termux session when it is active. `LINUDEX_SDCARD_PATH=/storage/0000-0000 linudex-diagnostics` simulates absence. STOPPED is normal for an inactive desktop; the Debian Backup line detects only `proot-distro backup`, not the configuration backup utility. AVAILABLE for the card is an accessibility check, not a write or media-integrity test. The report is read-only and is not a service-health guarantee.

## Native Android streaming launchers — v1.0.0 (pre-release)

The tested `debian/linudex-youtube` and `debian/linudex-netflix` helpers replace the previous Chromium streaming WebApp execution paths. Install the official Android applications first and, from the repository inside Debian, install the scripts as the desktop user:

```bash
mkdir -p ~/.local/bin
install -m 755 scripts/debian/linudex-youtube scripts/debian/linudex-netflix ~/.local/bin/
```

Both helpers invoke TermuxAm with MAIN/LAUNCHER and flags `0x10200000` to request normal Android task launch/reuse. YouTube uses the package `com.google.android.youtube`; Netflix uses the explicit component `com.netflix.mediaclient/.ui.launch.UIWebViewActivity` because the package-only intent could not be resolved on the tested device. The component can change after an app update. These launchers neither require VirGL nor start Chromium; they do not install the Android apps. Run them individually to validate before changing XFCE entries. See [Configurations](../configs/README.md) and [Troubleshooting](../docs/troubleshooting/troubleshooting-v1.0.0.md).

Android windows run above Termux:X11 in DeX, not within XFCE; Docklike cannot track them as native X11 windows. The proposed Android Window Proxy is outside v1.0.0 scope. The remaining Chromium applications and boot scripts are unchanged.

## Abrir LinuDex (LDX-003)

In native Termux, from the repository root, with Termux:Widget and the session controller already installed, run

```bash
mkdir -p "$HOME/.shortcuts/tasks" "$HOME/.termux/widget/dynamic_shortcuts"
chmod 700 "$HOME/.shortcuts" "$HOME/.shortcuts/tasks"
install -m 700 "scripts/termux/widget/Abrir LinuDex" "$HOME/.shortcuts/tasks/Abrir LinuDex"
ln -s "$HOME/.shortcuts/tasks/Abrir LinuDex" "$HOME/.termux/widget/dynamic_shortcuts/Abrir LinuDex"
```

Create the link only on first install. In Termux:Widget, select **Dynamic Shortcuts → CREATE SHORTCUTS**. In DeX, right-click Termux:Widget, then hold the left mouse button on **Abrir LinuDex** and drag it to the desktop.

## Cinderbox (LDX-004)

Run from the repository root in Debian. Keep the existing Stardew Valley shortcut and icon.

```bash
install -Dm755 scripts/debian/linudex-cinderbox "$HOME/.local/bin/linudex-cinderbox"
```

The launcher uses `0x10008000` (NEW_TASK + CLEAR_TASK). Resume a minimized game through DeX Recents. Clicking the launcher may end the activity and discard unsaved progress. A black screen can still occur after exiting through the game menu.
