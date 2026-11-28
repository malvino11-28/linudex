# Troubleshooting — v0.6.0

[Português](troubleshooting-v0.6.0.pt.md)

This document records failures and limitations encountered during LinuDex v0.6.0 optimization on the Galaxy S10+ (Exynos 9820/Mali-G76), with Android 12, Termux, Termux:X11, PRoot-Distro, Debian 13 ARM64 and XFCE. Statuses describe the tested installation and do not guarantee identical behavior on other devices. General performance results are in [Benchmarks](../benchmarks.md).

## Issue index

- [Termux:X11 activity retries could stop after a failed attempt](#termuxx11-activity-retries-could-stop-after-a-failed-attempt)
- [Startup relied on fixed X11 delays](#startup-relied-on-fixed-x11-delays)
- [glxinfo reported BadMatch while VirGL worked](#glxinfo-reported-badmatch-while-virgl-worked)
- [Small-file operations appeared slower inside PRoot](#small-file-operations-appeared-slower-inside-proot)

---

## Termux:X11 activity retries could stop after a failed attempt

### Symptoms

The startup script could prematurely stop retrying the Termux:X11 Android Activity even after `am start` had failed. Having a three-iteration loop did not, by itself, ensure all retries were available.

### Diagnosis

The previous condition combined `am start` and a warning function using `||` inside an `if`. If the Activity failed to open, successful logging could make the condition succeed and execute `break` prematurely.

### Validated fix

The condition now checks **the actual exit status of `am start`**, marking success and exiting the loop only when the Activity opens. Up to three attempts remain, with a warning if all fail. The command targets Android's primary user:

```bash
am start --user 0 -W -n com.termux.x11/com.termux.x11.MainActivity
```

### Validation

The corrected script passed a `bash -n` syntax check and the normal Termux:X11/Debian/XFCE session started on the development device. Three consecutive `am start` failures were not simulated as a separate controlled test.

### Status

**Fixed and validated for normal startup.** Exhaustion of all retries was not tested in isolation.

---

## Startup relied on fixed X11 delays

### Symptoms

The Termux:X11 startup procedure used a fixed two-second delay before starting the Android Activity and another three-second delay before launching the Android status monitor. Server startup time may vary, making these waits either unnecessary or insufficient.

### Diagnosis

Elapsed time does not prove that the X11 socket is ready. The session uses `DISPLAY=:1`, with the host socket at `$TMPDIR/.X11-unix/X1`.

### Validated fix

`scripts/termux/start-linudex.sh` now waits for the socket corresponding to `DISPLAY` with `-S`, using up to **40 checks at 0.25-second intervals** (roughly a ten-second bound). It also checks whether the server process is still present and exits with an error if the socket never appears. The redundant three-second wait before the Android monitor was removed. PulseAudio startup and the rest of the session were preserved.

### Validation

The socket was detected and the graphical session started normally. This avoids relying solely on a fixed wait; it does not demonstrate that every X11 Activity or rendering failure is eliminated.

### Status

**Fixed in the tested installation**, with normal startup confirmed.

---

## glxinfo reported BadMatch while VirGL worked

### Symptoms

With `virgl_test_server_android --angle-gl` running in Termux and `GALLIUM_DRIVER=virpipe` selected inside Debian, `glxinfo` returned the X11 error `BadMatch (X_GetImage)`, even though `glxgears` rendered correctly.

### Diagnosis

`glxgears -info` identified `virgl (ANGLE (ARM, Mali-G76, ...))`, and the gears ran stably. Thus, the `glxinfo` failure **was not enough to establish that the entire VirGL acceleration path was broken**. The exact cause of this query-specific incompatibility was not isolated.

### Adopted approach

Keep VirGL/ANGLE **manually activated** and use `glxgears -info` as a practical check of the graphics path on this device. Do not introduce global Mesa/EGL overrides or change the default XFCE renderer to work around one diagnostic tool's failure.

### Validation

VirGL rendering worked in `glxgears` tests without observed artifacts or freezes. The specific `glxinfo` error was not shown to be fixed.

### Status

**Acceleration worked in the tested workload; the specific `glxinfo` issue remains unresolved.** General application compatibility is unverified.

---

## Small-file operations appeared slower inside PRoot

### Symptoms

Microbenchmarks differed substantially when creating and checking many small files: approximately **54.7 ms in Termux** versus **340.3 ms in Debian/PRoot**, averaged over three runs. Conversely, launching 100 `true` processes took around 1,337 ms in Termux and 614 ms in Debian.

### Diagnosis

The environments use different executables, libraries and execution layers, so those numbers do not isolate PRoot overhead. A follow-up comparison **inside Debian** took approximately **378.3 ms** for combined operations under `/tmp` and **380.3 ms** under `$HOME`. There was no consistent evidence that the `/tmp` binding added a separate bottleneck.

### Adopted approach

Keep `--shared-tmp`, which supports the current X11/VirGL integration, and retain the existing PRoot parameters and bindings. Do not change `--sysvipc`, `--link2symlink` or `PROOT_NO_SECCOMP` based only on these microbenchmarks.

### Validation

Five short PRoot launches completed without error in **382, 362, 367, 359 and 372 ms** (average **368.4 ms**). The tests did not reproduce instability or storage-access failure.

### Status

**Investigation closed with no modification.** The differences concern specific microbenchmarks; no safe fix or universal speedup was established.
