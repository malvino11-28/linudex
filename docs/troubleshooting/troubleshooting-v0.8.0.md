# Troubleshooting — v0.8.0

[Português](troubleshooting-v0.8.0.pt.md)

Issues observed on the Galaxy S10+ with Android 12, DeX, Termux, Debian PRoot and XFCE.

## Issue index

- [Termux Boot does not start](#termux-boot-does-not-start)
- [PulseAudio fails on cold boot](#pulseaudio-fails-on-cold-boot)
- [Duplicate startup and residual processes](#duplicate-startup-and-residual-processes)
- [Esc intercepted by DeX](#esc-intercepted-by-dex)
- [Termux X11 loses maximization](#termux-x11-loses-maximization)
- [Custom shortcuts in DeX](#custom-shortcuts-in-dex)
- [Physical power menu in DeX](#physical-power-menu-in-dex)
- [Bash interprets Python](#bash-interprets-python)
- [Cairo Context error](#cairo-context-error)
- [Splash disappears early or without fade](#splash-disappears-early-or-without-fade)
- [PAM authentication in XFCE lock](#pam-authentication-in-xfce-lock)

---

## Termux Boot does not start

**Observed:** Termux:Boot battery use was restricted and its log had no recent entries.

**Resolution:** Set battery use to unrestricted, open the app and check the script under ~/.termux/boot/. A five-second wait after sys.boot_completed was approved; three seconds was insufficient.

---

## PulseAudio fails on cold boot

**Observed:** One intermittent failure exhausted all three attempts; manual startup and later tests worked.

**Resolution:** Retain retries, inspect logs and temporarily enable --log-level=debug and --log-target=file:PATH if needed. The exact cause remains unknown.

---

## Duplicate startup and residual processes

**Observed:** VirGL and the X11 socket remained after an earlier shutdown.

**Resolution:** Use the flock controller, centralized cleanup and managed VirGL PID. Check processes and sockets after stopping; do not remove sockets of active servers. Save work before external SIGTERM shutdown.

---

## Esc intercepted by DeX

**Observed:** Physical Esc minimizes Termux:X11 and never reaches xev; Alt+Tab works after enabling Intercept system shortcuts.

**Resolution:** Retain validated preferences. Scancode and backButtonAction changes did not resolve Esc. No validated non-root solution.

---

## Termux X11 loses maximization

**Observed:** The old return-to-DeX command sent ACTION_STOP to the X11 activity.

**Resolution:** Use linudex-go-dex with Samsung's HOME intent. Returning to DeX is not session shutdown.

---

## Custom shortcuts in DeX

**Observed:** Shortcut Maker could not add a shortcut to the DeX desktop; regular Android accepted a widget-like shortcut.

**Resolution:** Use the original Termux:X11 shortcut if desired. Custom APK deferred.

---

## Physical power menu in DeX

**Observed:** Samsung Assistant Menu was blocked; Shutdown (no Root) failed; Power Menu Shortcut worked on the phone but not the DeX monitor.

**Resolution:** The LinuDex power menu only restarts or shuts down the Linux session. Physical shutdown is not integrated.

---

## Bash interprets Python

**Observed:** from command not found and gi.require_version produced a syntax error.

**Resolution:** Ensure #!/usr/bin/env python3 is the first line without preceding whitespace, chmod +x and test with python3.

---

## Cairo Context error

**Observed:** GTK could not find a converter for cairo.Context.

**Resolution:** Install python3-gi-cairo and call gi.require_foreign("cairo") before GTK imports. Keep compositing enabled for dimming and fade.

---

## Splash disappears early or without fade

**Observed:** The POPUP window disappeared when XFWM loaded; set_opacity did not visibly fade.

**Resolution:** Use the TOPLEVEL version with keep_above, Cairo RGBA background, container opacity and an 11-second minimum. Check the log and test --preview.

---

## PAM authentication in XFCE lock

**Observed:** xfce4-screensaver locked but rejected the correct password; pamtester without sudo returned system error and with sudo authenticated.

**Resolution:** Do not change PAM or shadow permissions. The lock screen was deferred. Remove test packages if not needed; do not enable unvalidated automatic locking.
