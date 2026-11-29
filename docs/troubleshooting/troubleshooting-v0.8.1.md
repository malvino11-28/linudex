# LinuDex v0.8.1 — Troubleshooting

[Português](troubleshooting-v0.8.1.pt.md)

## Issue index

- [Native PAM authentication](#native-pam-authentication)
- [Escape intercepted by DeX](#escape-intercepted-by-dex)
- [High memory use with large wallpapers](#high-memory-use-with-large-wallpapers)
- [Top did not report process samples](#top-did-not-report-process-samples)
- [Default wallpaper in random selection](#default-wallpaper-in-random-selection)
- [Startup lock recovery and limitations](#startup-lock-recovery-and-limitations)

---

## Native PAM authentication

The XFCE screensaver was previously unable to authenticate normally inside PRoot. Use the independent Scrypt credential; no PAM or sudoers changes.

---

## Escape intercepted by DeX

The physical Escape key did not return to the clock screen. Tab replaced Escape and was validated.

---

## High memory use with large wallpapers

A 3840×2160 JPEG produced ~379.15 MiB RSS. Loading at a maximum dimension of 1920 reduced the same image test to 83.49 MiB. Keep original files intact and retain MAX_WALLPAPER_DIMENSION=1920.

---

## Top did not report process samples

Both top runs showed zero tasks. The cause was not established. Use /proc/PID/stat and /proc/PID/status; final idle CPU was 1.20% of one logical CPU.

---

## Default wallpaper in random selection

Keep lx-wpp.png outside lockscreen; same-name copies and symlinks to it are excluded. Remove renamed duplicates manually. Empty collection falls back to the default. Validated.

---

## Startup lock recovery and limitations

If startup fails, stop LinuDex from native Termux, enter Debian without DISPLAY and create ~/.config/linudex/disable-startup-lock. Reset the credential using lock_auth.py --reset if necessary; remove the marker to re-enable. See software setup for full commands. Input grab failures return nonzero, duplicate instance returns 75. Logout is best effort. The lock does not protect against native Termux access, Android shortcuts or process termination.

[Back to version index](README.md)
