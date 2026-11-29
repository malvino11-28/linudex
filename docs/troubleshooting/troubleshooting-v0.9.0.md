# Troubleshooting — v0.9.0

[Português](troubleshooting-v0.9.0.pt.md)

This record covers the logging milestone. The simulated missing-card and rotation tests passed; the remaining entries are diagnostic guidance rather than newly observed failures.

## Issue index

- [Logs are stored internally](#logs-are-stored-internally)
- [Rotation does not occur immediately](#rotation-does-not-occur-immediately)
- [Legacy or service logs remain](#legacy-or-service-logs-remain)
- [Boot or session logging fails](#boot-or-session-logging-fails)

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
