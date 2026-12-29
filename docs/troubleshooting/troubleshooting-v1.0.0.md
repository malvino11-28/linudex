# LinuDex v1.0.0 — Troubleshooting

[Português](troubleshooting-v1.0.0.pt.md)

Daily testing began on 30 November 2026 on the Galaxy S10+. Streaming playback passed acceptance tests on 4–5 December.

## Issue index

- [YouTube playback and navigation (LDX-001)](#youtube-playback-and-navigation-ldx-001)
- [Netflix playback quality and launch (LDX-002)](#netflix-playback-quality-and-launch-ldx-002)
- [Android window and launcher limitations](#android-window-and-launcher-limitations)
- [Open LinuDex from DeX (LDX-003)](#open-linudex-from-dex-ldx-003)
- [Cinderbox black screen (LDX-004)](#cinderbox-black-screen-ldx-004)
- [Netflix carousels (LDX-005)](#netflix-carousels-ldx-005)

---

## YouTube playback and navigation (LDX-001)

**Observed:** the Chromium WebApp intermittently paused or stuttered at HD in full screen and lacked visible back navigation. Enhanced-h264ify selected H.264 but produced no perceptible improvement. Chromium 156.0.8078.108 on Debian 13/PRoot 5.1.107.102 reported FFmpegVideoDecoder and disabled hardware decoding/compositing; sampled buffers had enough data. VirGL remained functional in glxgears (Mali-G76 via ANGLE); glxinfo -B produced X_GetImage BadMatch. Chromium's GPU process repeatedly exited with code 256 under ANGLE GL/GLES, with DRI3 disabled, with software rendering requested and with a clean profile. The in-process GPU test did not succeed. Exact cause remains unconfirmed; no general VirGL failure was established.

**Intermediate workaround:** Samsung Internet on DeX played 1080p full screen smoothly: 6 dropped frames in a five-minute 30 FPS test (at startup) and 41 at 60 FPS (barely perceptible). Its navigation toolbar fixed the missing back button. VIEW intents with an application ID and create_new_tab=false could reuse a tab but reset the current page and could still create duplicates when another tab was active. MAIN/LAUNCHER restored the existing browser task but could not identify the YouTube tab.

**Resolution:** use the official Android YouTube app through `linudex-youtube` and the existing XFCE entry. Native acceptance tests passed; the back control is integrated into the DeX title bar. Mobile-style navigation is less desktop-like and browser extensions are unavailable. The intermediate Samsung Internet benchmark is not a measurement of the native app.

---

## Netflix playback quality and launch (LDX-002)

**Observed:** Chromium playback of the tested film reported 960×540, 23.976 FPS, H.264 High, 496 kbps video bitrate, 167 dropped frames out of 1,373 (~12.2%), approximately 22.47 Mbps throughput and 45.337 seconds of video buffer in the captured sample. The player reported Widevine SW_SECURE_DECODE; the launcher used a ChromeOS ARM64 user agent. The same film played normally in Full HD on other devices. Samsung Internet remained indefinitely loading content. These observations suggest a local playback limitation; the precise contribution of DRM versus processing was not isolated.

**Resolution:** use the official Android Netflix app. The package-only MAIN/LAUNCHER intent failed to resolve; explicitly targeting `com.netflix.mediaclient/.ui.launch.UIWebViewActivity` succeeded. Native playback acceptance tests passed on DeX and the interface was satisfactory. No numeric native playback counters were supplied. If an app update changes the component, verify the installed launcher activity before updating the helper.

---

## Android window and launcher limitations

The two Android applications open over Termux:X11 in DeX, not as native XFCE windows. Docklike does not show their normal X11 running indicator. The proposed Android Window Proxy was explicitly deferred to keep v1.0.0 focused on essential fixes. If an XFCE entry is accidentally deleted, recreate it using the launcher examples and select a local icon in the XFCE launcher editor; this was done for Netflix. Do not delete other Chromium profiles or modify unrelated launchers. See [Scripts](../../scripts/README.md) and [Configurations](../../configs/README.md).

The Android apps resolved LDX-001 and LDX-002. See LDX-005 for Netflix catalog navigation.

## Open LinuDex from DeX (LDX-003)

After waking the display, the user found Termux:X11 minimized. The [Abrir LinuDex shortcut](../../scripts/README.md#abrir-linudex-ldx-003) brings the window back when the controller holds the session lock. With the lock available, it runs the usual startup script.

Galaxy S10+ tests passed after minimizing, after shutting down through Quick Menu, after repeated clicks without duplicate sessions and after rebooting the device. The isolated stop after inactivity remains under observation.

## Cinderbox black screen (LDX-004)

**Mitigated on the Galaxy S10+.** The first relaunch with `linudex-cinderbox` and `0x10008000` succeeded after closing the DeX window with X. Exiting through the Stardew Valley menu can leave Cinderbox open and cause a black screen on the next launch.

1. Save before exiting. Resume a minimized game through Recents.
2. If the screen goes black, dismiss only Cinderbox from DeX Recents and reopen Stardew Valley.
3. If necessary, use **Force stop** in Android's app info for Cinderbox and reopen the game.

**Close all** also worked after selecting **Keep open** for Termux:X11 in Recents. DeX allowed one protected app. Debian and its windows stayed active during the test, with the regular Termux window already closed. Save work in other apps and check protection before using this option. Persistence across reboots remains unverified.

Quick Menu automation is deferred until after v1.0.0.

## Netflix carousels (LDX-005)

**Known limitation.** In Netflix for Android on DeX, use the left and right arrow keys to browse titles. If necessary, press Tab to focus a cover first. On the S10+ with a three-button mouse, dragging covers, using Shift with the wheel and hovering over the edge did not advance the carousel. Mouse-only horizontal navigation is deferred.
