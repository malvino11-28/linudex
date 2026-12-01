# Architecture

[Português](architecture.pt.md)

## Overview

Linudex uses Android as the hardware compatibility layer and runs a Debian ARM64 userspace on top of it. It is not a traditional virtual machine and it does not replace the Android kernel.

```text
External display / keyboard / mouse
                │
                ▼
        Samsung Galaxy S10+
                │
       Android 12 / One UI
        ┌───────┴──────────────┐
        │                      │
   Samsung DeX              Termux
                               │
              ┌────────────────┼────────────────┐
              │                │                │
         PulseAudio       Termux:X11       PRoot-Distro
              │                                  │
        Android audio                         Debian 13
                                                 │
                                               XFCE
```

Termux:Boot and Termux:Widget provide automatic and manual control of this stack but do not replace any of the runtime layers shown above.

### Current services and integration

Termux controls the session lifecycle through startup scripts, a session loop, duplicate-session locking and centralized shutdown. The VirGL + ANGLE server is managed with the session, but acceleration remains opt-in per application. Shared internal storage and microSD are exposed to Debian; Android apps are launched via TermuxAm. XFCE integrates QuickMenu, independent authentication and Android status indicators. Structured logs, encrypted configuration backups and on-demand diagnostics complement the environment. See the technical sections below for details.

## Layer responsibilities

### Android / One UI

Provides the Linux kernel, Samsung hardware drivers, networking, USB, audio stack, power management and the underlying display pipeline.

### Samsung DeX

Provides the Android desktop environment and reliable external-display support over USB-C. DeX is intentionally preserved during debloating because it remains part of the host environment even when the Linux desktop is running.

### Termux

Provides the command-line environment used to install and launch PRoot-Distro, PulseAudio and Termux:X11.

### PulseAudio

Runs on the Termux side as an audio bridge. Debian applications connect to the local PulseAudio server through `tcp:127.0.0.1`, allowing Linux application audio to reach Android/DeX.

### PRoot-Distro

Provides the Debian root filesystem and userspace without requiring Android root privileges. Because PRoot shares the Android kernel, some low-level Linux facilities and hardware metrics are not available exactly as they would be on a native Debian installation.

### Debian 13 ARM64

Provides the GNU/Linux userspace, package manager and desktop applications. The installation is named `linudex` in PRoot-Distro.

### Termux:X11

Provides the X11 display server that bridges Linux graphical applications to Android.

### XFCE

Provides the customized graphical desktop, application launchers, taskbar, QuickMenu and lock screen integration.

### Termux:Boot and Termux:Widget

Termux:Boot launches the Linudex startup script after Android has completed booting. Termux:Widget provides manual start and stop shortcuts for cases where the Linux environment needs to be controlled from Android/DeX.

## Data and control paths

The graphical path is:

```text
XFCE / Linux applications
          │
          ▼
      Termux:X11
          │
          ▼
   Android display stack
          │
          ▼
     Samsung DeX
```

The audio path is:

```text
Debian application
       │
       ▼
PulseAudio client
       │
       ▼
tcp:127.0.0.1
       │
       ▼
Termux PulseAudio
       │
       ▼
 Android / DeX audio
```

Android shared storage is also exposed to the Debian environment for normal file exchange between both sides of the system.

## Why this architecture

The Galaxy S10+ already has mature Android drivers for its Exynos platform, USB-C display output and peripherals. Keeping Android avoids the incomplete hardware support currently associated with native Linux ports for this device while still allowing a conventional Debian userspace.

## Important limitations

- Debian does not own the kernel; it shares Android's kernel.
- PRoot is not a VM and does not provide hardware virtualization.
- Some `/proc` metrics are restricted by Android SELinux, which is why CPU data is collected through ADB rather than `htop` inside Debian.
- Traditional `systemd`, kernel module management and container workloads such as standard Docker are outside the current project scope.
- Android process-management policies can terminate the PRoot process tree unless the Phantom Process Killer behavior is mitigated.
- The current Phantom Process Killer workaround used by the project is still temporary across device reboots.

## Experimental x86/x86-64 compatibility — v0.3.0

Version v0.3.0 adds a separate compatibility path to the established Debian ARM64 desktop. The Android, Termux, PRoot-Distro, Termux:X11 and XFCE layers described above remain unchanged. The compatibility components are started on demand and do not replace the native ARM64 environment.

### Linux x86-64 applications

```text
Linux x86-64 application
          │
          ▼
        Box64
          │
          ▼
    Debian 13 ARM64
          │
          ▼
     Mesa virpipe
          │
          ▼
         VirGL
          │
          ▼
    ANGLE / Vulkan
          │
          ▼
 Android Vulkan / Mali-G76
```

Box64 translates x86-64 userspace instructions to ARM64; it does not emulate a complete PC. Linux x86-64 tests used the manually compiled Box64 0.4.5 build through the local `~/run-x86_64.sh` wrapper. The `~/start-linux-gpu.sh` helper on Termux selects the OpenGL profile (`vgl cfg=gl` and `vgl angle=vulkan`).

### Windows x86-64 applications

```text
Windows x86-64 executable
          │
          ▼
      Box64 0.3.4
          │
          ▼
    Wine 9.18-staging
          │
          ▼
      WineD3D 9.2
          │
          ▼
    Mesa / VirGL
          │
          ▼
    ANGLE / Vulkan
          │
          ▼
 Android Vulkan / Mali-G76
```

The tested Windows path uses `/usr/bin/box64`, the local `~/xow64` launcher and the `.xow64_test` Wine prefix. WineD3D translates Direct3D calls to OpenGL. The Termux `~/start-wine-gpu.sh` helper selects `vgl cfg=d3d` and `vgl angle=vulkan-null`; the latter is the profile name used by the tested configuration, not a claim of direct Windows Vulkan support.

### Component versions

| Component            | Version / configuration             | Role                                              |
| -------------------- | ----------------------------------- | ------------------------------------------------- |
| Box64 for Wine       | 0.3.4                               | x86-64 translation for the working Wine baseline  |
| Box64 for Linux      | Manual 0.4.5 build                  | Linux x86-64 execution experiments                |
| Wine                 | 9.18-staging                        | Windows API compatibility                         |
| WineD3D              | 9.2                                 | Direct3D-to-OpenGL translation                    |
| Mesa / VirGL / ANGLE | Virtual GPU / Android Vulkan bridge | Graphics translation                              |
| DepotDownloader      | 3.4.0 ARM64                         | Download authorized Steam depots without Steam UI |

### Limitations

- The virtual renderer can appear as `Red Hat VirtIO GPU` rather than Mali-G76. Graphics features exposed to applications can be more limited than those supported by the physical GPU.
- Multiple translation layers introduce considerable overhead. A game opening successfully does not imply playable performance.
- The complete Windows Steam client caused substantial memory pressure from SteamWebHelper. DepotDownloader avoids running that interface, but does not bypass Steamworks, DRM or licensing requirements.
- `9 Kings` initialized Direct3D 11 at feature level 10_1 and reported unsupported shaders. Forcing OpenGL 4.1 failed to initialize Unity graphics. This does not establish a hardware limitation of the Mali-G76.
- Do not use the experimental `~/xow64 q` shutdown command: it can terminate unrelated desktop processes. Use the validated, prefix-scoped `~/stop-xow64-wine.sh` helper instead.
- A complete installation of the v0.3.0 compatibility stack from a clean device has not yet been validated. The scripts used during testing must be reviewed before publication.

See [Software Setup](software.md), [Benchmarks](benchmarks.md) and [Troubleshooting](troubleshooting/README.md) for the respective setup, results and known problems.

## Physical integration — v0.4.0

Version v0.4.0 adds a compact enclosure, USB-C hub and active cooling to the existing build. It does not replace the software stack described above. The following diagrams describe **physical connections**, not the Android/Debian software architecture.

### Device connections

```mermaid
flowchart LR
    subgraph Enclosure["Linudex enclosure"]
        S["Galaxy S10+"]
        E["Male-to-female USB-C extension"]
        H["8-in-1 USB-C hub"]
        P["3.5 mm audio extension"]
        J["Rear audio jack"]
        S -->|"USB-C"| E
        E -->|"USB-C host"| H
        S -->|"3.5 mm"| P
        P --> J
    end
    C["Multiport charger"] -->|"Hub PD input"| H
    H -->|"HDMI, 2 m cable"| M["Tronos TRS22WR-75 — Full HD"]
    H -->|"USB-A"| R["Wireless kit USB receiver"]
```

The hub receives power through its PD input. HDMI operation was initially confirmed with an existing PC monitor; the current setup uses a dedicated Tronos TRS22WR-75 Full HD monitor. The hub's additional interfaces, including Ethernet, SD, TF/microSD and USB-C data, remain accessible but are not shown as active connections.

![Mounted linudex](../images/build/mounted-linudex.png)

### Fan power supply

The working connection uses a nominal 12 V USB-C-to-DC5521 cable and the **small fan connector** on the cooling assembly. The adapter is sold as DC5521 to 4-pin PWM. The fans' large peripheral Molex connectors are not used in this path.

```mermaid
flowchart TD
    C["Charger — USB-C PD port"]
    T["USB-C PD → DC5521 cable, nominal 12 V"]
    A["DC5521 → 4-pin fan header adapter"]
    F["Small connector on fan assembly"]
    F1["80 mm fan — 1"]
    F2["80 mm fan — 2"]
    C --> T --> A --> F
    F --> F1
    F --> F2
```

**Validation note:** The charger's 12 V profile and the PD trigger output still require instrumented confirmation. Do not feed power through the large Molex connectors and the small fan connector at the same time.

### Airflow

```mermaid
flowchart TB
    A["Upper, frontal and side passive vents"] -.->|"Assumed air intake"| I["Enclosure interior / Galaxy S10+"]
    I -->|"Exhaust confirmed with paper test"| F1["Fan 1 — 80 mm"]
    I -->|"Exhaust confirmed with paper test"| F2["Fan 2 — 80 mm"]
    F1 --> E["Outside air"]
    F2 --> E
```

Both fans expel air out of the enclosure, as verified with a paper strip on the inside and outside. Passive air intake through the other openings is plausible, but its precise path was not measured: the paper showed no noticeable movement at those vents. See [Hardware](hardware.md) and [Benchmarks](benchmarks.md) for test details.

## Desktop and Android status integration

The v0.5.0 UI customization retains the Android → Termux → PRoot-Distro → Debian ARM64 → XFCE layers described above. The new component is a **read-only status bridge** from Android into the XFCE panel. Genmon does not call the Android API itself: a Termux host monitor publishes JSON files in shared storage.

```mermaid
flowchart TD
    A["Android / Termux:API"] --> B["Termux monitor: battery and wifi"]
    B --> C["$HOME/.linudex/status/*.json"]
    C --> D["Debian PRoot: linudex-status"]
    D --> E["XFCE Genmon: icons and tooltips"]
    F["Start/Stop Linudex"] -->|"start/stop"| B
    G["Termux:X11 :1"] --> H["XFCE / Docklike / Whisker / Genmon"]
    E --> H
```

- Host Termux: `android-monitor.sh` runs `termux-battery-status` and `termux-wifi-connectioninfo`, allowing up to 15 seconds for each operation, atomically replacing temporary JSON files and sleeping for 45 seconds at the end of each cycle. `android-monitor-control.sh` provides `start`, `stop`, and `status` via a PID file.
- Debian guest: `~/.local/bin/linudex-status` reads `/data/data/com.termux/files/home/.linudex/status/{battery,wifi}.json`, discards information over 180 seconds old and renders Genmon `<icon>`, `<txt>` and `<tool>` tags.
- The two panel Genmon instances refresh every 15 seconds; they do not directly invoke Android API calls. Missing or stale readings display an unavailable status.
- A third Genmon invokes `linudex-desktop-button`; clicking it runs `linudex-toggle-desktop`, which uses the X11 `_NET_SHOWING_DESKTOP` property and `wmctrl`.
- The XFCE session uses `DISPLAY=:1`, PulseAudio at `tcp:127.0.0.1`, and `dbus-launch` for its session bus. The hardware scancode preference lives in the Android Termux:X11 app, not in Debian XML settings.

The `cleanup()` script typo must be corrected and tested before deployment; the exported script still refers to `adnroid-monitor-control.sh`. Chromium, Netflix, and YouTube run as Debian windows and can be associated with separate Docklike entries via their window classes. Running Chromium with `--no-sandbox` does **not** provide a security boundary under PRoot, regardless of whether an application has a separate XFCE window.

## Debian-to-Android desktop actions

v0.5.1 introduces a route to **open Android settings** from XFCE components without changing the startup architecture or v0.5.0 battery/Wi-Fi monitoring:

```mermaid
flowchart LR
    A["XFCE: clickable Wi-Fi / QuickMenu"] --> B["Debian: linudex-android-settings"]
    B --> C["TermuxAm: /data/data/com.termux/files/usr/bin/am"]
    C --> D["Android: Wi-Fi / Bluetooth Settings"]
    A --> E["Debian: gThumb / XFCE Settings"]
```

`linudex-wifi-click` adds `<iconclick>` to the existing `linudex-status wifi` output, preserving the read-only JSON monitoring described for v0.5.0. `linudex-quickmenu-indicator` renders an up-arrow and its click action; the GTK menu is launched on demand. Direct `/system/bin/am` calls raised a `SecurityException` because the package identity did not match the process UID, while the Termux executable worked from Debian. No root access, system permission changes, or additional resident service were required for these shortcuts.

## Android browser launched from the Debian desktop — v0.5.2

The Samsung Internet launcher adds a **control path**, not another Linux browser installation:

```mermaid
flowchart LR
    A["XFCE menu / Docklike"] --> B["Debian launcher script"]
    B --> C["TermuxAm: am start"]
    C --> D["Android: Samsung Internet"]
    D --> E["Samsung DeX: application window"]
    F["Debian / Termux:X11 / XFCE"] --> G["DeX desktop surface"]
    E --> G
```

Samsung Internet runs as an **Android application**. Its window is managed by Samsung DeX and can appear above or behind the Debian desktop surface as application focus changes. Clicking an XFCE application can therefore make the browser disappear behind Debian, even though it remains open. Clicking the same launcher again brings the app back to the foreground in the tested environment. This is a window stacking/focus behavior, not a crashed browser and not an XFCE task managed inside the Debian X11 session.

The tested launcher calls `/data/data/com.termux/files/usr/bin/am start --user 0 com.sec.android.app.sbrowser`. The `--user 0` argument identifies the Android primary user; it does not grant root. `F11` activated full screen and hid the upper DeX window bar on the Galaxy S10+ test setup. Do not assume that the same behavior applies to every Android/DeX release.

## Optional graphics path and resource boundaries — v0.6.0

The desktop still starts through **Android/DeX → Termux:X11 → PRoot-Distro → Debian ARM64 → XFCE**, with `DISPLAY=:1` and `--shared-tmp`. Neither the Android kernel nor XFCE's default renderer was replaced.

```text
Debian OpenGL application (GALLIUM_DRIVER=virpipe)
  → shared /tmp/.virgl_test socket
  → virgl_test_server_android --angle-gl (Termux)
  → ANGLE / Android OpenGL ES driver
  → Mali-G76 MP12
```

The optional server starts **manually** in Termux using `start-linux-gpu.sh`; `linudex-gpu <application> [arguments]` selects `virpipe` only for the Debian child process. Global Mesa/EGL overrides and automated lifecycle handling were not introduced. Real-world application acceleration testing is deferred.

Startup now waits for the Termux:X11 Unix socket rather than relying solely on fixed delays and fixes the Android activity retry loop. PRoot retains its existing `--shared-tmp`, IPC, and link settings: file-operation comparisons did not justify changing bindings. Existing Android power exemptions and the phantom-process limit were verified, not newly introduced in v0.6.0.

## Android game launch flow — v0.6.1

The v0.6.1 gaming integration follows the Samsung Internet precedent: XFCE provides **launcher controls**, while the Android/DeX host executes the games. Debian does not render or host the Android game windows.

```text
XFCE Whisker → user .desktop entry → Debian ~/.local/bin/linudex-*
    → TermuxAm (am start --user 0 -n ...)
    → Android Activity / Samsung DeX
       ├─ Untitled Goose Game (native Android port)
       ├─ BOTWRecompAndroid (experimental)
       └─ Winlator → Shortcuts → select Lovers manually
```

The existing Stardew Valley/Cinderbox launcher uses the same Android control concept and was kept intact. The two direct-game launcher paths identify explicit `package/activity` pairs; the Winlator launcher opens the exported `MainActivity` only. Winlator's game-rendering activity is not exported to external applications, so this path is **not** direct game execution. Android launcher components may change across application updates.

The tested Android games do **not** use the optional Debian VirGL/ANGLE pipeline from v0.6.0. No new system-wide GPU, power or thermal control was added. See [Software Setup](software.md) and [Benchmarks](benchmarks.md).

## Shared storage paths — v0.7.0

```text
Android internal shared storage (/storage/emulated/0)
  -> existing PRoot access -> ~/AndroidStorage
  -> ~/Downloads, Documents, Pictures, Music, Videos
Android microSD (/storage/F0E9-334E on tested device)
  -> conditional PRoot --bind -> /mnt/linudex-sd
  -> ~/SDStorage
Both shortcuts -> Thunar main view and sidebar (Tumbler thumbnails)
Debian private filesystem -> system, executables, configs, Wine prefixes
```

The microSD is optional. Without an accessible card path, startup omits the bind and the underlying mount directory must remain inaccessible to the normal user to avoid writing to internal storage by mistake. PRoot maps paths rather than granting Android permissions or mounting a physical filesystem. The five XDG paths remain unchanged; symbolic links resolve to shared Android directories. Android and Debian access the same files; temporary migration backups are separate. On this device, `df -h` reported approximately 110 GiB for internal user storage and 117 GiB for the nominal 128 GB card. No new filesystem format, root access, or physical removal during an active session was tested. See [Software Setup](software.md).

## Desktop experience and lifecycle — v0.8.0

```mermaid
flowchart TD
    A["Termux:Boot / Widget / manual start"] --> B["start-linudex.sh: flock"]
    B --> C["linudex-session-loop.sh"]
    C --> D["start-linudex-session.sh"]
    D --> E["PulseAudio / X11 / monitor / VirGL"]
    D --> F["PRoot + session D-Bus"]
    F --> G["linudex-desktop-start"]
    G --> H["Temporary splash"]
    G --> I["exec xfce4-session"]
    I --> J["QuickMenu D-Bus / Power Menu"]
    J --> K["Logout / restart.request"]
    K --> L["Service cleanup"]
    L --> C
```

The controller starts another session only when a restart request exists and the previous session returned zero; otherwise it releases the lock. The request file resides in host `~/.linudex/run/`, accessible through the shared Termux path in Debian. The VirGL PID is checked before termination. QuickMenu lives only within the graphical session; the splash closes on desktop detection or timeout. The power menu does not control physical Android power. Returning to DeX uses Samsung's HOME activity without destroying the X11 activity.

## Independent Lock Screen — v0.8.1

```text
Termux session controller
  └─ Debian / D-Bus / linudex-desktop-start
       ├─ xfce4-session
       └─ linudex-splash --startup-lock
            └─ linudex-lockscreen
                 ├─ lock_auth.py → ~/.config/linudex/lockscreen.json
                 ├─ lock_wallpaper.py → ~/share/wallpapers/lockscreen/
                 └─ GTK3 / Cairo / GDK seat grab
```

The splash retains its 11-second minimum and 800 ms fade. When desktop readiness is detected (or the existing 20-second readiness deadline expires), it launches the Lock Screen and passes an anonymous pipe descriptor. The child raises its window and sends a byte after successful GDK input capture. The splash waits up to 15 seconds for confirmation before fading. Its worker waits for authentication; a failed child or missing readiness confirmation triggers an XFCE logout request. The recovery marker bypasses this handoff on the next startup.

The credential uses Scrypt (N=32768, r=8, p=3, 32-byte salt and digest, 64 MiB configured maxmem), constant-time digest comparison and an atomic replacement on password changes. Verification runs on a worker thread; GTK updates return via GLib.idle_add. The first two failures have no delay; subsequent delays are 2, 4, 8, 16 and at most 30 seconds, using a monotonic clock. State is in memory only.

The wallpaper loader limits the longest dimension to 1920 pixels, uses proportional cover rendering, and precomputes the blurred image at up to 480 pixels. The default LX wallpaper is a fallback, not a random candidate. The interface uses a 230 ms Smoothstep transition, blur radius 3 and 35% authentication dimming. An exclusive fcntl.flock prevents parallel instances (exit 75).

This is not a privileged security boundary. X11 clients and PRoot/Termux share an environment without Android-level isolation. The user can stop processes, change credentials or disable startup locking through native Termux; Android shortcuts may bypass X11 input capture. Capture loss triggers retries, and exhausted retries close the lock with an error. Startup logout is best effort, not a guarantee against desktop exposure. Android's own screen lock remains the primary device protection.

## Event logging — v0.9.0

```text
Termux:Boot / manual startup
  -> boot controller / exclusive session controller
      -> linudex-logger.sh (boot, session events)
          -> linudex-storage.sh (write probe)
              -> microSD/LinuDex/logs/ (preferred)
              -> ~/.linudex/logs/ (fallback)
          -> ~/.linudex/run/logs/ (per-category flock)
```

No additional resident process is introduced. Each invocation selects storage and locks the category during rotation and writing. A failed write on the card is retried internally; timeouts and failures are best effort. The raw `prepare` interface releases its lock before a service opens the file, so it must not be used to rotate an active writer. Internal and external histories remain independent; no synchronization or live failover of open raw log descriptors is provided. Existing session locking, service lifecycle and authentication are retained. Shared storage is not a private credential store.

### Configuration backup and recovery

```text
Native Termux -> session.lock (exclusive)
  -> selected Termux files / Debian user via PRoot
  -> TAR + Gzip -> GPG AES-256 -> private internal staging
  -> decrypt + Gzip/TAR validation -> SHA-256 create/check
  -> matching timestamp archives in backups/{termux,debian}
  -> recovery events via logger (microSD or internal fallback)
```

Both archives are validated before publication. Moves of individual files are not a transactional pair commit; an interruption during final moves can leave an incomplete pair. The EXIT cleanup removes staging on ordinary exits, not guaranteed after abrupt process termination. The checksum detects subsequent byte changes but is not a signed manifest; GPG integrity and a secret password remain essential. The backup excludes runtime locks and central logs, and does not recreate packages or the distro. Restoration is manual and selective; the tested extraction uses private staging rather than overwriting live files. No backup daemon or retention policy is introduced.

### Diagnostic reporting

The native Termux diagnostic utility is invoked on demand and does not start services or write logs. It checks process presence with pgrep, the monitor status command, executable paths, card directory accessibility, command availability and the free/df reports. It detects the experimental full PRoot backup command only. No continuous monitoring, recovery automation or service-health probe is introduced.
