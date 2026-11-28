# Troubleshooting — v0.7.0

[Português](troubleshooting-v0.7.0.pt.md)

This document records storage integration issues and preventive guidance for LinuDex v0.7.0 on the tested Galaxy S10+ with Android 12, Termux/PRoot, Debian and XFCE.

## Issue index

- [Termux can list the microSD but Debian cannot](#termux-can-list-the-microsd-but-debian-cannot)
- [SDStorage exists but returns Permission denied](#sdstorage-exists-but-returns-permission-denied)
- [Custom storage icons](#custom-storage-icons)
- [Shared folder migration conflicts](#shared-folder-migration-conflicts)

---

## Termux can list the microSD but Debian cannot

**Observed:** Android exposed the card at `/storage/F0E9-334E`; Termux could list, create and delete files, while Debian returned No such file or directory. Listing the parent /storage itself returned Permission denied.

**Resolution:** test the exact volume path on the host and use PRoot's optional `--bind /storage/F0E9-334E:/mnt/linudex-sd` at guest login. Retain the existing Android all-files permission; no root, private app folder or chmod of shared storage was required on this device. Adapt the volume identifier to your card.

---

## SDStorage exists but returns Permission denied

**Observed:** the symlink resolved to /mnt/linudex-sd, whose unbound directory had mode 000; df reported the internal 110 GiB volume rather than the card. Manual bind had worked. The startup script contained a typo: F0E09-334E instead of F0E9-334E.

**Resolution:** correct the configured host path and restart the desktop. The repository variant accepts LINUDEX_SDCARD_PATH; the tested local version used a fixed path. Inspect the startup log for the optional bind message, then run `ls -la ~/SDStorage/` and `df -h ~/SDStorage`. Do not chmod the underlying directory to bypass a missing bind: this could silently write to internal storage. The absence fallback was tested using a nonexistent path, not by physically ejecting a live card.

---

## Custom storage icons

**Observed:** the two storage links were ordinary symbolic links, and ImageMagick was initially absent.

**Resolution:** install ImageMagick and register the custom Tumbler thumbnailer with the correct absolute helper path and user-supplied PNGs. Enable thumbnails in Thunar, restart Thunar/Tumbler after closing file operations, and add shortcuts to the sidebar. Both icons persisted there on Thunar 4.20.2 in the tested environment. This technique customizes thumbnails rather than native directory icons; other themes or versions may behave differently.

---

## Shared folder migration conflicts

**Preventive guidance (not an observed failure):** copy without overwriting, compare files byte-for-byte, and retain the original directories in a private backup before creating symbolic links. Stop on a conflict rather than replacing either copy. Preserve newly created shared files before rollback; remove only verified links and restore originals from backup. Keep private executables and Wine prefixes in Debian.

All final validation checks were reported successful on 28 November 2026. See [Software Setup](../software.md) and [Architecture](../architecture.md).
