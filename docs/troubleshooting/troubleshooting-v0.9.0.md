# LinuDex v0.9.0 — Troubleshooting

[Português](troubleshooting-v0.9.0.pt.md)

This record covers logging, configuration backup, selective recovery and diagnostics. Observed failures are distinguished from expected behavior and preventive guidance.

## Issue index

- [Logs are stored internally](#logs-are-stored-internally)
- [Rotation does not occur immediately](#rotation-does-not-occur-immediately)
- [Legacy or service logs remain](#legacy-or-service-logs-remain)
- [Boot or session logging fails](#boot-or-session-logging-fails)
- [Full Debian backup integrity failure](#full-debian-backup-integrity-failure)
- [Repeated GPG password prompts](#repeated-gpg-password-prompts)
- [Backup refused during active desktop](#backup-refused-during-active-desktop)
- [Incomplete backup pair or failed verification](#incomplete-backup-pair-or-failed-verification)
- [Diagnostic status limitations](#diagnostic-status-limitations)

---

## Logs are stored internally

**Observed:** overriding the card path with /storage/0000-0000 correctly selected internal storage.

**Resolution:** check the real volume path, Android all-files access and free space. Inspect `~/.linudex/sdcard.path` and the environment override. Run `~/.linudex/bin/linudex-storage.sh logs` to perform a write probe. Historical files are not moved automatically. Do not remove the card during writes.

---

## Rotation does not occur immediately

**Observed:** rotation with a 128-byte test threshold retained the current file plus three generations.

**Resolution:** rotation runs before the next structured write (default 2 MiB), not in the background. Check both destinations and use `LINUDEX_LOG_MAX_BYTES` only for controlled tests. Never use prepare on an active raw writer.

---

## Legacy or service logs remain

**Expected:** the legacy boot log and individual service outputs remain in their existing locations. The current milestone integrates only structured boot and session events. Consult both locations when troubleshooting. Legacy output is not rotated.

---

## Boot or session logging fails

**Guidance:** verify the utilities are executable and syntax passes with bash -n. Check the internal fallback directory and free space. Structured logging is best effort; boot still redirects raw output to ~/linudex-boot.log and may fail if that file cannot be opened. Preserve the original scripts outside the active boot directory and restore them if necessary. Never run two active boot scripts.

---

## Full Debian backup integrity failure

**Observed:** the experimental full PRoot-Distro backup on 29 November 2026 reported 19.2 GiB of source data and produced an apparent 10,485,137,892-byte encrypted file (~9.76 GiB) on the microSD after approximately 83 minutes. The initial checksum file was empty while sha256sum was running; it subsequently failed with an I/O error. stat reported 8,388,608 allocated 512-byte blocks (4 GiB), inconsistent with the logical size. A dd copy to internal storage read the entire logical size in 430.537 seconds (24.4 MB/s), but Gzip reported invalid compressed data, TAR reported unexpected EOF, and GPG reported a failed MDC. An isolated GPG decryption to /dev/null also reported invalid packets and an MDC failure, exiting with status 2.

**Resolution:** reject the recovered archive, never bypass GPG integrity checks, and do not restore it. The user subsequently chose to discard the failed backup and recovery copy. The exact source of corruption remains unconfirmed; neither counterfeit capacity nor physical card failure nor a strict 4 GiB file limit was established. Full distro backup and restore were deferred. The final utility uses internal storage and selective encrypted configuration archives; both passed integrity and extraction tests. Keep off-device copies on independently verified media.

---

## Repeated GPG password prompts

**Observed:** interactive pinentry repeatedly requested a password during the early encryption experiment.

**Resolution:** use the tested loopback mode with --batch, --pinentry-mode loopback and --passphrase-fd 3; read the password silently and confirm it. Do not put the password in command arguments, logs or repository files. The unified utility uses this approach and disables symmetric-key caching.

---

## Backup refused during active desktop

**Expected:** linudex-backup rejects an active session through the same exclusive session.lock used by the session controller. This was validated. Shut down via the Power Menu and close other Debian sessions before retrying. Do not delete an active lock file to bypass exclusion.

---

## Incomplete backup pair or failed verification

**Guidance:** keep the encrypted archive and corresponding SHA-256 file together; match Termux and Debian timestamps. A missing checksum, failed checksum or failed decrypt/Gzip/TAR test is not a valid backup. An interrupted final move may leave an incomplete pair; preserve earlier valid pairs. Do not overwrite the installed environment with unverified data. See the selective recovery procedure in [Software setup](../software.md).

---

## Diagnostic status limitations

**Expected:** STOPPED is normal when the desktop is inactive; service detection checks presence, not health. The Debian Backup indicator recognizes the experimental proot-distro backup process only, not linudex-backup. AVAILABLE for microSD indicates directory accessibility, not media integrity. Simulated absence, active desktop detection and full cold boot passed. No continuous monitoring or automatic recovery is provided.

[Back to version index](README.md)
