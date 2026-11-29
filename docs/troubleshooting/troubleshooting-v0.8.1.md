# LinuDex v0.8.1 — Troubleshooting

[Português](troubleshooting-v0.8.1.pt.md)

## Issue index

- [Native PAM authentication](#issue-1)
- [Escape intercepted by DeX](#issue-2)
- [Python indentation and undefined callback](#issue-3)
- [Incorrect startup log messages](#issue-4)
- [High memory use with large wallpapers](#issue-5)
- [Top did not report process samples](#issue-6)
- [Default wallpaper in random selection](#issue-7)
- [Startup lock recovery and limitations](#issue-8)

<a id="issue-1"></a>

## 1. Native PAM authentication

The XFCE screensaver was previously unable to authenticate normally inside PRoot. Use the independent Scrypt credential; no PAM or sudoers changes.

<a id="issue-2"></a>

## 2. Escape intercepted by DeX

The physical Escape key did not return to the clock screen. Tab replaced Escape and was validated.

<a id="issue-3"></a>

## 3. Python indentation and undefined callback

An incorrect indentation in start_transition caused a syntax error; submit_password was referenced before its definition. Restore the complete function including GLib.timeout_add, and declare callbacks before GTK initialization. Validate with python3 -m py_compile ~/.local/bin/linudex-lockscreen. Both fixes were tested.

<a id="issue-4"></a>

## 4. Incorrect startup log messages

Definitive mode initially displayed obsolete preview instructions. Remove the old unconditional messages and retain mode-specific logging. Corrected and validated.

<a id="issue-5"></a>

## 5. High memory use with large wallpapers

A 3840×2160 JPEG produced ~379.15 MiB RSS. Loading at a maximum dimension of 1920 reduced the same image test to 83.49 MiB. Keep original files intact and retain MAX_WALLPAPER_DIMENSION=1920.

<a id="issue-6"></a>

## 6. Top did not report process samples

Both top runs showed zero tasks. The cause was not established. Use /proc/PID/stat and /proc/PID/status; final idle CPU was 1.20% of one logical CPU.

<a id="issue-7"></a>

## 7. Default wallpaper in random selection

Keep lx-wpp.png outside lockscreen; same-name copies and symlinks to it are excluded. Remove renamed duplicates manually. Empty collection falls back to the default. Validated.

<a id="issue-8"></a>

## 8. Startup lock recovery and limitations

If startup fails, stop LinuDex from native Termux, enter Debian without DISPLAY and create ~/.config/linudex/disable-startup-lock. Reset the credential using lock_auth.py --reset if necessary; remove the marker to re-enable. See software setup for full commands. Input grab failures return nonzero, duplicate instance returns 75. Logout is best effort. The lock does not protect against native Termux access, Android shortcuts or process termination.


[Back to version index](README.md)
