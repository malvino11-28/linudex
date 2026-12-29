# Linudex

[Português](README.pt.md)

Linudex is a repurposing project that turns a Samsung Galaxy S10+ with a damaged display into a compact ARM desktop environment. The current software stack keeps Samsung DeX and Android as the hardware/driver layer, while Termux, PRoot-Distro, Debian and XFCE provide a Linux desktop environment.

## v0.1.0 — Functional Linux Desktop

Version `v0.1.0` marks the first stable graphical Linux milestone. At this stage, Linudex can boot Debian 13 ARM64 with XFCE through Termux:X11 and remain stable under the tested desktop workloads.

## v0.2.0 — Daily Driver Environment

Version `v0.2.0` builds on the stable Linux desktop established in v0.1.0 and turns it into a more practical daily-use environment. Audio, shared storage, desktop tuning, essential applications and startup automation are now integrated into the Linudex workflow.

## v0.2.1 — Automatic Startup Fix

Version `v0.2.1` is an update that fixes an auto-start bug in Linudex caused by an error when trying to run PulseAudio during a cold boot.

## v0.3.0 — Experimental x86/x86-64 Compatibility

Version `v0.3.0` adds optional execution paths for Linux and Windows x86-64 software using Box64, Wine, WineD3D and VirGL/ANGLE. Xonotic and Seraph's Last Stand launched in the tested environment, but demanding 3D workloads remained slow and several games did not run. The compatibility layer is experimental; the Debian/XFCE desktop from v0.2.1 remains the stable base.

## v0.4.0 — Physical Hardware Integration

Version v0.4.0 brings the Galaxy S10+, an 8-in-1 USB-C hub and two 80 mm fans together in a compact Nano enclosure. HDMI, USB-C and 3.5 mm audio extensions were integrated alongside a wireless keyboard/mouse kit. HDMI output was verified with an existing PC monitor, without requiring a dedicated display for this milestone.

Both fans operate as **exhaust fans** and were tested together. During YouTube 1080p playback, the reported temperatures were **35.2 °C with fans on** and **40.2 °C with fans off**, an observed gap of 5.0 °C. These results are preliminary and are not SoC temperature measurements. Instrumented verification of the cooling supply voltage and polarity is still pending.

![Mounted Linudex](/images/build/mounted-linudex.png)

## v0.5.0 — Windows 10-inspired desktop experience

v0.5.0 updates XFCE on the Galaxy S10+ with Windows 10-like GTK/icon themes, an LX-branded Whisker Menu, Docklike taskbar, Application Finder search launcher, Android Wi-Fi/battery indicators via Termux:API, and a custom Show Desktop button. Brazilian ABNT2 typing, core shortcuts, and startup/persistence were validated. The release also documents ARM64 Chromium and experimental Netflix/YouTube WebApps; one full Netflix movie was played on the tested device.

## v0.5.1 — Desktop usability refinements

Version **v0.5.1** focuses on desktop interface usability refinements, with no deep system changes or new benchmarks. Improvements include integrating **LinuDex Search v3** into the taskbar (with icons and keyboard navigation), removing the top panel, adding a dark **QuickMenu** and a clickable Wi-Fi shortcut to the bottom panel, and updating Thunar with a new folder icon. Access to `AndroidStorage` was also restored and validated on a Galaxy S10+ by enabling the "All files access" permission for Termux and Termux:API. Finally, running Chromium without a sandbox remains a known limitation, and locally tested source files still need to be added to the repository before tagging the release.

## v0.5.2 — Secure Browsing & Android Integration

Version **v0.5.2** prioritizes Samsung Internet as the main browser for the Galaxy S10+ in Samsung DeX after evaluating Linux browser sandbox limitations under Debian PRoot. The Android browser automatically presented desktop sites at 1920×1080 and supported `F11` full-screen mode. A Debian-side TermuxAm launcher allows opening it from the XFCE menu and pinning it to Docklike. **It runs on Android above the Debian desktop rather than inside XFCE**: clicking other Linux windows can place Debian in front, and activating the launcher again returns the browser to the foreground. Legacy search-launcher CSS was removed to prevent it from styling unrelated XFCE launchers. Chromium remains a limited-use option for Netflix/YouTube WebApps; its `--no-sandbox` limitation is not resolved by this release.

## v0.6.0 — Performance and system maintenance

Version **v0.6.0** investigates Android, Termux, Debian, RAM, process management and graphics acceleration on the Galaxy S10+ (Exynos 9820/Mali-G76). It improves Termux:X11 startup checks, introduces **manual** VirGL + ANGLE acceleration through `start-linux-gpu.sh` and `linudex-gpu`, updates Debian to **13.8**, and removes obsolete Linux browser caches. Tests covered PRoot overhead, process memory, Android energy restrictions and thermal behavior; no broad system-wide speedup was established. See [Benchmarks](docs/benchmarks.md) and [Software Setup](docs/software.md).

### Completed

- Android shared storage integrated with Debian.
- PulseAudio bridge configured between Debian applications, Termux and Android/DeX.
- XFCE tuned for 1920×1080 use with 115 DPI and compositor disabled.
- Desktop panel, Whisker Menu and application shortcuts configured.
- Essential desktop applications installed and validated, including Firefox ESR, LibreOffice, VLC, Evince and archive utilities.
- Office-compatible fonts and Brazilian Portuguese language/spell-check support installed.
- `start-linudex.sh` and `stop-linudex.sh` expanded to manage audio, Termux:X11 and the Debian/XFCE session.
- Termux:Boot configured for automatic Linudex startup after Android boot.
- Termux:Widget configured for manual start/stop control when needed.
- Termux:X11 configured to open automatically when Linudex starts.
- Tested Linux x86-64 execution with Box64 and the OpenGL graphics bridge.
- Tested Windows x86-64 execution with Wine 9.18-staging and WineD3D 9.2.
- Validated DepotDownloader 3.4.0 ARM64 as an alternative to running SteamWebHelper for downloading authorized game files.
- Documented graphics performance, memory limitations and unsuccessful compatibility tests.
- Kept compatibility launchers separate from the existing automatic XFCE startup.
- Integrated enclosure, hub, video and external audio connections, and two 80 mm cooling fans with preliminary thermal testing in v0.4.0.

## v0.6.1 — Android gaming and XFCE integration

Version **v0.6.1** evaluates Android-side game execution on the Galaxy S10+ (Exynos 9820/Mali-G76) and adds Debian/XFCE launchers for the tested titles. **Stardew Valley** (PC edition via Cinderbox), **Untitled Goose Game** (Dalmac Android port) and **Lovers in a Dangerous Spacetime** (Winlator 11.2) were playable in the tested configurations. **The Legend of Zelda: Breath of the Wild** (BOTWRecompAndroid) launched but remains **experimental**, with insufficient gameplay FPS. These are device-specific observations, not a general compatibility claim.

The Whisker Menu's **Games** category exposes all four entries; icons were selected locally in XFCE and the entries can be pinned to Docklike. The Debian scripts call Android's Activity Manager through TermuxAm: games run **on Android/DeX, not inside Debian's X11 session**. The Lovers launcher opens Winlator's **Shortcuts** section; the game must still be selected there. Stardew Valley's earlier Cinderbox launcher was retained; no duplicate was added.

No general Android GPU, thermal or power-limit tweak was introduced: Game Booster could not be accessed for a controlled comparison. **Link's Awakening / LASRecomp** is excluded because the tested Beta 6.1 APK crashes on Android 12 with a Java API compatibility error. See [Software Setup](docs/software.md), [Benchmarks](docs/benchmarks.md), [Scripts](scripts/README.md) and [Configurations](configs/README.md) for methods, launchers, results and limitations.

## v0.7.0 — Storage Integration

Version **v0.7.0** integrates a 128 GB microSD card and Android shared internal storage into Debian/XFCE on the Galaxy S10+. An optional PRoot bind makes the card available through `~/SDStorage`, while `~/AndroidStorage` retains access to internal shared files. Downloads, Documents, Pictures, Music and Videos now point to the corresponding Android directories, without ongoing duplication or synchronization. The two storage shortcuts received custom Tumbler thumbnails in Thunar, including its sidebar. Read/write/delete, reboot persistence, application compatibility and simulated startup without the card were validated on the tested device. No root or Debian relocation was required. See [Software Setup](docs/software.md), [Architecture](docs/architecture.md) and [Troubleshooting](docs/troubleshooting/troubleshooting-v0.7.0.md).

## v0.8.0 — Desktop Experience & Lifecycle Integration

Version **v0.8.0** improves the LinuDex desktop experience and session lifecycle. XFCE uses one workspace and QuickMenu now uses a D-Bus service with fallback. Automatic startup was restored, with duplicate-session locking, automatic VirGL server management and centralized cleanup. Acceleration remains opt-in per application. Returning to DeX preserves the X11 session; the Portuguese power menu restarts or shuts down only the Linux environment. The animated LX splash remains visible for at least 11 seconds, with an 800 ms fade-out. A custom APK, custom lock screen and physical power controls were deferred. See [Software Setup](docs/software.md), [Architecture](docs/architecture.md), [Benchmarks](docs/benchmarks.md) and [Troubleshooting](docs/troubleshooting/troubleshooting-v0.8.0.md).

## v0.8.1 — Lock Screen & Authentication

Version **v0.8.1** introduces a PAM-independent Lock Screen with a Scrypt credential, password change and recovery, progressive attempt delays and asynchronous authentication. The GTK3/Cairo interface uses randomized local wallpapers, a clock, date, blur and 230 ms transitions. The default LX wallpaper is reserved for fallback. Limiting the loaded image to 1920 pixels reduced initial RSS from 379.15 to 83.49 MiB in a test using the same 4K image; mean idle CPU was 1.20% on a one-logical-CPU scale.

The Lock Screen integrates with the Power Menu, XFCE shortcuts and Splash Screen, with startup authentication and native Termux recovery. Input capture is limited to X11 and does not replace Android's native screen lock. See [Software Setup](docs/software.md), [Architecture](docs/architecture.md), [Benchmarks](docs/benchmarks.md) and [Troubleshooting](docs/troubleshooting/troubleshooting-v0.8.1.md).

## v0.9.0 — System Reliability & Recovery

Version **v0.9.0** centralizes structured boot and session logs, with microSD preference, internal fallback, severity levels and rotation at 2 MiB retaining three previous generations. The native Termux command `linudex-backup` creates matching AES-256 encrypted Gzip/TAR configuration archives for Termux and Debian in private internal storage, verifies their integrity and rejects requests while the desktop is active. Selective extraction and representative file comparisons passed; full distro backup and restore remain unsupported after an experimental microSD archive failed integrity validation.

The on-demand `linudex-diagnostics` command reports service presence, card accessibility, core components, backup prerequisites, memory and disk usage. Normal startup, restart, shutdown, duplicate exclusion, active-session backup rejection and Android cold boot were validated on the tested Galaxy S10+. Service presence does not establish service health, and internal backups must be copied to trusted external media to protect against device loss. See [Software Setup](docs/software.md), [Architecture](docs/architecture.md), [Benchmarks](docs/benchmarks.md) and [Troubleshooting](docs/troubleshooting/troubleshooting-v0.9.0.md).

> [!IMPORTANT]
> This project is developed with the assistance of artificial intelligence (ChatGPT and Codex, by OpenAI), under human direction, testing and review.

## v1.0.0 — Daily use on Samsung DeX

The **Abrir LinuDex** shortcut starts the desktop or restores a minimized session in DeX. Quick Menu labels are now in Brazilian Portuguese. The YouTube and Netflix shortcuts open the Android apps to avoid the playback issues observed in Chromium.

On the Galaxy S10+, Cinderbox can still show a black screen after leaving Stardew Valley through its menu. Netflix carousels support keyboard arrows. Mouse-only horizontal navigation remains unresolved. See [tests and workarounds](docs/troubleshooting/troubleshooting-v1.0.0.md).

## Architecture

```text
Samsung Galaxy S10+
└── Android 12 / One UI 4.1
    ├── Samsung DeX
    ├── Termux:Boot / Termux:Widget
    └── Termux
        ├── PulseAudio
        ├── Termux:X11
        └── PRoot-Distro
            └── Debian 13 ARM64
                └── XFCE
```

This design intentionally keeps Android because it provides mature hardware support for the Galaxy S10+, including USB-C video output, audio routing and Samsung DeX. Debian runs as a userspace environment over the Android kernel rather than as a virtual machine.

The x86-64 compatibility paths use Box64 and an optional graphics bridge in addition to the desktop architecture shown above. Version v0.4.0 adds a physical assembly without replacing the software layers. See [Architecture](docs/architecture.md) for connection, power and airflow diagrams.

## Current status

Daily use was tested on a Galaxy S10+ running Android 12 and One UI 4.1. A complete installation from scratch remains unverified.

The current environment combines Debian 13 ARM64 and customized XFCE, automatic startup, session lifecycle control, Android/DeX integration, PulseAudio, opt-in per-application VirGL + ANGLE acceleration, shared internal storage and a 128 GB microSD card, a lock screen, structured logs, diagnostics and encrypted configuration backups.

Samsung Internet is the primary browser; Chromium remains available for specific workloads, with sandbox limitations and video playback issues still under evaluation. x86-64 compatibility is experimental. Full distro restoration has not been validated.

The physical build includes a compact enclosure, USB-C hub, active cooling and a dedicated Tronos TRS22WR-75 Full HD monitor validated via HDMI with DeX. Incremental spending is **R$ 872.05** (R$ 595.54 without the monitor), excluding the already-owned smartphone. Electrical measurements of the fans remain pending.

Subsequent v1.0.x releases are reserved for maintenance; a dedicated launcher APK is planned after v1.0.0.

The image below records the desktop from the early stages of the project, not the current interface.

<p align="center">
  <img src="images/screenshots/linudex-v0.2-desktop.png"
       alt="Linudex v0.2.0 XFCE desktop"
       width="800">
</p>

## Documentation

- [System baseline](docs/baseline.md)
- [Architecture](docs/architecture.md)
- [Android debloat](docs/debloat.md)
- [Software setup](docs/software.md)
- [Hardware](docs/hardware.md)
- [Benchmarks](docs/benchmarks.md)
- [Troubleshooting](docs/troubleshooting/README.md)
- [Bill of materials](bom/components.md)

## Repository layout

```text
linudex/
├── README.md
├── README.pt.md
├── docs/
│   ├── architecture.md
│   ├── baseline.md
│   ├── benchmarks.md
│   ├── debloat.md
│   ├── hardware.md
│   ├── software.md
│   └── troubleshooting/
│       ├── README.md
│       ├── troubleshooting-v0.1.0.md
│       ├── troubleshooting-v0.2.0.md
│       ├── troubleshooting-v0.2.1.md
│       ├── troubleshooting-v0.3.0.md
│       ├── troubleshooting-v0.4.0.md
│       ├── troubleshooting-v0.5.0.md
│       ├── troubleshooting-v0.5.1.md
│       ├── troubleshooting-v0.5.2.md
│       ├── troubleshooting-v0.6.0.md
│       ├── troubleshooting-v0.6.1.md
│       ├── troubleshooting-v0.7.0.md
│       ├── troubleshooting-v0.8.0.md
│       ├── troubleshooting-v0.8.1.md
│       ├── troubleshooting-v0.9.0.md
│       └── troubleshooting-v1.0.0.md
├── images/
│   ├── benchmarks/
│   ├── build/
│   ├── diagrams/
│   ├── icons/
│   ├── screenshots/
│   └── wallpapers/
├── scripts/
├── configs/
└── bom/
```

Main documentation has a Portuguese counterpart using the `*.pt.md` suffix; shared diagrams are not duplicated.

## Image organization

Use the image folders by purpose:

- `images/build/` — physical build progress, enclosure, hub and cooling assembly.
- `images/screenshots/` — DeX, Termux, Debian and XFCE screenshots.
- `images/benchmarks/` — benchmark captures and charts.
- `images/diagrams/` — shared technical diagrams.
- `images/icons/` — visual identity assets.
- `images/wallpapers/` — wallpapers.

Avoid placing screenshots directly in `docs/`; documentation should reference the corresponding file under `images/`.

## Project scope

Linudex is an experimental reuse project. The goal is not to replace a conventional x86 PC in every workload, but to evaluate how far a damaged but functional flagship smartphone can be repurposed as a low-cost ARM desktop.

<p align="center">
  <img src="images/build/v0.1-dex-test-setup.png"
       alt="Linudex v0.1 running Samsung DeX on an external display"
       width="800">
</p>

## License

This project is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License as published by the Free Software Foundation, either version 3 of the License, or (at your option) any later version.

The diagrams, images, and textual documentation contained in this repository are also protected under the same terms of the GNU GPL v3.
