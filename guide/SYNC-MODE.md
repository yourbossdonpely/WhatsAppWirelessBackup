# Sync mode — permanent incremental backup

After the first full copy ("seed"), WhatsApp Wireless Backup is a **permanent sync**
tool: open it any time, press **Sync now** (or run the CLI `sync` command), and it
copies **only what's new or changed** since the last sync. The multi-hour first copy
is a one-time cost — the bulk is already on your drive.

## How a sync decides (diff, then pull)

1. List the phone folder and your backup folder (path + size + modification time).
2. **Identical files** (same size + mtime) are skipped — never re-downloaded.
3. **Missing or changed files** are pulled (in parallel folder workers).
   Changed message databases (`msgstore.db.crypt15` rotates regularly) are re-pulled
   automatically because their size/mtime changed.
4. Each folder is count-verified after pulling (phone count == backup count);
   the run ends with a short report (folders synced, files/GB new, any skipped-with-note).

> **First-time exception:** Voice Notes (112k tiny files) and `.Shared` are *seeded*
> once via a single tar stream (per-file pull overhead over Wi‑Fi would take ~a day
> for a first full seed). From the next sync onward they sync per-file like everything
> else — the diff lists them, then only new voice notes are pulled.

## What sync does NOT do (by design)

- **Never deletes your backup copies.** If you delete a photo on the phone, its backup
  copy stays (a backup superset, not a mirror). This protects you from accidental
  phone-side deletions wiping the backup. Old rotated database copies likewise
  accumulate locally — prune `Databases\` by hand if disk ever matters; the app never
  auto-deletes destination files except replacing a mismatched partial during its pull.
- Never modifies the phone. Sync is read-only on the device.
- No cloud, no account: sync runs phone ⇄ this computer only, on your LAN/USB.

## Expected sync time

Diff listing the whole tree (210k files on the reference phone) takes **minutes**;
after that, only the delta moves: a quiet day is seconds of transfer after listing,
a heavy day (new videos, DB rotation) is minutes. Keeping the phone plugged in,
screen on, and on Wi‑Fi avoids retry waits (up to 10 min per attempt if the phone
disappears mid-sync — then it simply resumes when the phone returns).

## Run it from the CLI / schedule it

```powershell
# Manual sync (same engine as the GUI button)
WhatsAppWirelessBackup sync --business --dest "Y:\WhatsAppBackup" --wireless --include-all

# Windows Task Scheduler / macOS launchd / Linux cron can call the same command daily.
# Example (Linux cron, daily 02:00):
# 0 2 * * * /path/to/WhatsAppWirelessBackup sync --business --dest /backup/whatsapp --wireless --include-all
```

`sync` diffs **every** seeded folder by default — Databases, Voice Notes, and
`.Shared` included; `--include-all` is accepted and emphasises that full set
(and forces it on a seed run). Identical files cost only the listing, changed
files are pulled. Always pair it with `--personal` or `--business` matching the
selection you made in the wizard (the app remembers the last choice by default).

## If something looks wrong at sync time

- **"0 files to copy"** — correct and expected when nothing changed; the listing is the work.
- **A folder shows FAILED** — reopen the app and press Sync now again; completed files
  are skipped, only the remainder retries. Check the console pane for the exact
  cause (usually: phone asleep/offline — wake it and retry).
- **Database hash mismatch warning** — WhatsApp was open while the database copied;
  close WhatsApp and sync once more (ARCHITECTURE §4.5).

## Restoring from this backup (Android)

1. In the app: **Restore** → choose the backup folder → connect the phone
   (wireless or wired, same as backup). Check the preflight report, then **Push to phone**.
   Keep WhatsApp **closed** during the push (the app refuses database pushes while it runs).
2. Push copies only missing/changed files back (phone-only files are kept — nothing is
   deleted on the phone), then counts are re-checked on the phone.
3. Fresh-install/open WhatsApp, verify your number, and tap **Restore** when WhatsApp
   offers your local backup. If it asks for your encryption password/key, use the
   completion screen (or Settings → Encryption key): it shows the saved key as
   copyable text **and a QR code** — masked until you tap Show/Copy.
4. Tick “WhatsApp found my backup and restored it” in the app to close the loop.
   (For iPhone there is no supported push-back restore in v1 — see ARCHITECTURE §9.)
