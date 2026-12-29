# Configuration Files

[Português](README.pt.md)

This directory contains optional configuration files for the Linudex environment.

The minimal Debian/XFCE stack can run without these custom files, but selected configurations are required to reproduce the integrated LinuDex experience.

The base system only requires:

```text
Android
└── Termux
    ├── Termux:X11
    └── PRoot-Distro
        └── Debian
            └── XFCE
```

The files stored here are intended to make the environment easier to reproduce, customize or restore after a new installation.

## Structure

```text
configs/
├── debian/
│   ├── .bashrc
│   ├── autostart/
│   └── thumbnailers/
├── termux/
│   ├── .bashrc
│   ├── termux.properties
│   ├── termux-x11-preferences.txt
│   ├── sdcard.path.example
│   ├── README.md
│   └── README.pt.md
└── xfce/
    ├── assets/
    ├── gtk-3.0/
    ├── launchers/
    ├── panel/
    ├── webapps/
    └── xfconf/
```

## Debian configuration

Files under `debian/` are intended for the Debian environment running inside PRoot-Distro.

For example:

```text
configs/debian/.bashrc
```

may be copied to:

```text
/home/linudex/.bashrc
```

It can contain shell aliases, environment variables, prompt customization and other Bash preferences.

## Termux configuration

Files under `termux/` are intended for the Android-side Termux environment.

They may contain:

- Bash aliases
- Shell preferences
- Termux interface settings
- Extra keyboard keys
- Terminal behavior settings
- Termux:X11 preferences

See [`termux/README.md`](termux/README.md) for details.

## XFCE configuration

Files under `xfce/` store the customized graphical environment, including panel, launchers, themes and shortcuts.

They include desktop, panel, keyboard shortcut, window manager, DPI and Whisker Menu settings.

## XFCE desktop customization

v0.5.0 adds optional Windows 10-inspired XFCE settings: Xfconf XML (panels, shortcuts, keyboard, window manager, themes), GTK CSS, Docklike/Genmon panel settings, SVGs, and the LX logo. Local files normally live under `~/.config/xfce4/xfconf/xfce-perchannel-xml/`, `~/.config/xfce4/panel/`, `~/.config/gtk-3.0/`, `~/.local/share/linudex/`, `~/.local/share/applications/`, and `~/share/icons/linudex/`. Absolute `/home/linudex` paths must be adapted for other user names.

Back up existing settings before replacing files, and stop the panel/session before restoring XML. Do not copy browser profiles, credentials, or unrelated session files. The exported development snapshot predates the latest YouTube, Netflix, and Chromium adjustments; verify the actual device files before publishing launchers. **Prefer scancodes when possible** is an Android Termux:X11 preference requiring manual activation in addition to setting XKB to `br` with an empty variant. The consolidated GTK CSS requires on-device visual validation. The wallpaper is not in the exported backup; Chromium generates individual WebApp icons during installation.

## Visual configurations — v0.5.1

The final layout uses **only the lower XFCE panel**; the upper panel was removed. When exporting `xfce4-panel.xml`, retain current plugin IDs and do not restore the obsolete v0.5.0 upper panel. The original search launcher was replaced by **LinuDex Search v3**, whose separate CSS lives at `~/.config/linudex-search/style.css` alongside its dedicated magnifier SVG.

The utilities menu is presented by a Genmon using `~/.local/share/linudex/chevron-up.svg`. Its dark stylesheet is `~/.config/linudex-quickmenu/style.css`. The Wi-Fi Genmon runs `linudex-wifi-click`; its clickable image is styled through `#genmon-14 .genmon_imagebutton image` with `-gtk-icon-transform: scale(0.75)` in the panel's GTK stylesheet. This plugin ID was validated locally and must be rechecked if a panel is recreated.

**Thunar** was assigned a standard folder icon using the launcher editor. Version only the relevant local launcher rather than replacing system-wide icons. Gallery and settings icons remain theme-provided. Before release, export the final configuration **from the device**, not older pre-v0.5.1 development snapshots.

## Samsung Internet launcher and legacy CSS cleanup — v0.5.2

The optional `xfce/launchers/samsung-browser.desktop` entry opens the Debian-side helper `~/.local/bin/linudex-samsung-browser`, which in turn invokes Samsung Internet **on Android** through TermuxAm. The application is displayed by Samsung DeX above the Debian/XFCE surface; it is not a native XFCE window. Its launcher can be pinned in Docklike.

The former v0.5.0 search launcher used broad `#launcher-arrow` selectors in `gtk.css`. These rules also affected the Samsung Internet launcher and mistakenly styled it like the old search bar. The validated fix was to remove only the obsolete selector blocks, preserving unrelated panel styles. The replacement LinuDex Search v3 plugin has its own CSS and remains unaffected. Export the current device CSS, not the outdated repository snapshot, before committing.

## Android games in the XFCE menu — v0.6.1

The four game entries are locally visible in **Whisker → Games** and may be pinned to Docklike. The existing Cinderbox/Stardew Valley launcher was retained. Three additional `.desktop` files were created locally at `~/.local/share/applications/`: `untitled-goose-game.desktop`, `zelda-botw.desktop`, and `lovers.desktop`. Their corresponding Debian helper scripts are `~/.local/bin/linudex-goose`, `linudex-botw`, and `linudex-lovers`; see [Scripts](../scripts/README.md).

The desktop entries use `Type=Application`, `Terminal=false`, `StartupNotify=false`, `Categories=Game;` and an `Exec` pointing to the helper, using the tested `/home/linudex` home path. Icons were set **manually** through XFCE launcher editing with local image files; the icon files and final local desktop entries have **not** been exported to this repository. Do not substitute arbitrary downloaded artwork or claim those icons are included. The Lovers entry opens Winlator's Shortcuts view and **does not** automatically start the Windows game; BOTW is marked experimental in performance documentation.

### Reusable `.desktop` example

After testing the matching Debian script from [Scripts](../scripts/README.md), create `~/.local/share/applications/my-game.desktop` with the following **template** (not an exported Linudex launcher):

```ini
[Desktop Entry]
Version=1.0
Type=Application
Name=My Game
Comment=Launch an Android game through Linudex
Exec=/home/linudex/.local/bin/linudex-my-game
Icon=applications-games
Terminal=false
StartupNotify=false
Categories=Game;
```

Replace `Name` and `Exec` with the game's name and the **absolute path** to the installed executable script; adapt `/home/linudex` if the Debian username differs. `Icon=applications-games` is a theme-provided placeholder: select a local image with the XFCE launcher editor to customize it. Save the entry under `~/.local/share/applications/`, then test it in **Whisker → Games**; pinning to Docklike is optional. This sample does not install a game or bypass Android activity export restrictions.

Do not overwrite global XFCE menu data, old Docklike pins or the v0.5.2 Samsung Internet launcher. These are user-level integration settings, separate from Android/Termux and the Debian boot process.

## Storage integration and Thunar — v0.7.0

Install `debian/thumbnailers/linudex-folder.thumbnailer` in the Debian user's `~/.local/share/thumbnailers/` directory. Its Exec path assumes `/home/linudex`; adapt it for another username. Install the executable helper from `scripts/debian/linudex-folder-thumbnailer` into `~/.local/bin/`, and install ImageMagick. Supply your own licensed PNG files in `~/.local/share/linudex/icons/`: `android-storage.png` and `sd-storage.png`. Third-party PNG assets are not included.

In Thunar, set thumbnail display to Always, close active file operations, run `thunar -q` and `pkill -x tumblerd` (the latter can return nonzero if it is not running), then reopen Thunar. Add `~/AndroidStorage` and `~/SDStorage` to the shortcuts sidebar. Customized images persisted in the main view and sidebar on the tested Thunar 4.20.2/Tumbler 4.20.0 setup; this is thumbnail-based, not a native icon override.

The existing XDG configuration was retained: Downloads, Documents, Pictures, Music and Videos remain under the home directory as symbolic links to Android's Download, Documents, Pictures, Music and Movies respectively. Desktop, Templates and Public remain private Debian directories. Do not replace existing folders with links until their contents have been copied and verified; see [Software Setup](../docs/software.md). No full local Thunar preferences export or private icon assets are included.


## Important

These configurations are optional.

Linudex should remain functional without them, and installation scripts should not depend on cosmetic or convenience settings unless explicitly documented.

## Desktop refinements — v0.8.0

- In XFWM, use one workspace, disable scroll_workspaces and retain snap/tile. Keep use_compositing=true for power-menu dimming and splash fade. The updated XML is a reference; do not overwrite unrelated local settings.
- Install debian/autostart/linudex-quickmenu.desktop in ~/.config/autostart/. Adjust Exec if the user is not linudex. Existing Genmon and CSS remain.
- In Whisker Properties → Commands, replace Log Out with /home/linudex/.local/bin/linudex-power-menu and hide the separate Lock Screen button. Do not restore an old panel XML to apply this change.
- In Termux:X11, enable Intercept system shortcuts through the UI. See [Termux configuration](termux/README.md).
- Use the Android light theme and linudex-go-dex to return to DeX without stopping X11. The splash uses the existing LX logo at ~/share/icons/linudex/lx.png.

## Lock Screen — v0.8.1

- In XFCE Keyboard → Application Shortcuts, assign Super+L to `/home/linudex/.local/bin/linudex-lockscreen`. Ctrl+Alt+L is an alternative; the reference XML maps both combinations to the same executable instead of xflock4. Adapt the home path for another user, and avoid overwriting unrelated shortcuts.
- Disable native XFCE screensaver autostart if present. The independent LinuDex credential does not use PAM.
- Install and configure the credential before enabling the new startup helper; see [Scripts](../scripts/README.md).
- Put locally licensed images in `~/share/wallpapers/lockscreen/` (PNG, JPG, JPEG, WebP). Keep `~/share/wallpapers/lx-wpp.png` outside that collection as fallback. Same-name copies and symlinks resolving to the fallback are excluded; remove renamed copies manually.
- Keep Whisker Log Out mapped to the Power Menu. Its Lock action invokes the definitive Lock Screen.
- Tab returns from authentication to the clock screen; physical Escape may be intercepted by DeX. Native Android shortcuts and access remain outside the X11 lock's authority.
- The optional `~/.config/linudex/disable-startup-lock` marker bypasses automatic locking on the next startup for recovery. Remove it after recovery.

## Event logging — v0.9.0

- Copy `termux/sdcard.path.example` to `~/.linudex/sdcard.path` in native Termux and replace the placeholder with the real Android volume path. No file is required for internal-only storage. A nonempty `LINUDEX_SDCARD_PATH` overrides the file for the selector.
- Preferred log destination: `<microSD>/LinuDex/logs/`; fallback: `~/.linudex/logs/`. Locks remain in `~/.linudex/run/logs/`.
- Default rotation threshold: 2097152 bytes, retaining three previous generations. `LINUDEX_LOG_MAX_BYTES` can override the threshold for testing.
- The selector's configuration is independent of the existing Debian microSD bind; preserve the working bind configuration. Shared Android storage does not enforce private Unix file permissions like Termux internal storage. Never publish private logs or credentials. See [Scripts](../scripts/README.md).

## Configuration backup and diagnostics — v0.9.0

- Install the scripts in `~/.linudex/bin/` in native Termux and create symlinks in `$PREFIX/bin/`: `linudex-backup` → `linudex-backup.sh`, `linudex-diagnostics` → `linudex-diagnostics.sh` (absolute target paths). See [Scripts](../scripts/README.md).
- Backups are always in private internal Termux storage: `~/.linudex/backups/termux/` and `~/.linudex/backups/debian/`. The storage selector's backups option is not used by the final utility. Each timestamp identifies a matching pair of encrypted archives and SHA-256 files.
- The Termux selection includes existing .bashrc, .termux, .shortcuts, .linudex/bin, .linudex/sdcard.path and the start/stop/session/GPU scripts listed in the utility.
- The Debian selection includes shell profiles, XFCE, GTK, Thunar, autostart, LinuDex configuration, menus, MIME/user-directory settings, local executables, LinuDex libraries, launchers, icons and default LX wallpaper when present. The lock credential is included inside the encrypted archive; the startup-lock bypass marker is excluded. Personal wallpaper collection, general documents, games, distro packages, runtime locks and central logs are outside the selection.
- Diagnostics uses the same card configuration as the storage selector but checks readability/traversal only. The legacy Debian Backup indicator detects full PRoot backup processes, not the new utility.
- Keep the backup password outside the archive and retain encrypted off-device copies on verified storage. Never commit archives, checksums, credential files or private configuration contents. See [Software setup](../docs/software.md).

## Native Android streaming — v1.0.0

The optional `xfce/launchers/youtube.desktop.example` and `xfce/launchers/netflix.desktop.example` are reference entries, not exports of the device. Install the matching helpers from [Scripts](../scripts/README.md). Prefer editing the existing user-level launchers in `~/.local/share/applications/`: change only `Exec` to `/home/linudex/.local/bin/linudex-youtube` or `/home/linudex/.local/bin/linudex-netflix`, remove the obsolete Chromium `StartupWMClass`, and preserve the icon, name and categories. For a missing entry, copy the corresponding example without the `.example` suffix; adapt the home path if needed. The multimedia icon is a theme placeholder. Netflix's icon was restored manually on the device; the actual local image is not included. Refresh the XFCE panel and re-pin a recreated entry if necessary. Old Chromium WebApp examples remain historical references only. Android windows do not expose an XFCE running indicator; Android Window Proxy is deferred.
