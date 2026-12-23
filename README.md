<p align="center">
  <img src="assets/logo.svg" alt="WhatsApp Wireless Backup by Don PELY — logo: WhatsApp bubble with a backup drive and sync arrow" width="180" height="180">
</p>

<h1 align="center">WhatsApp backup made easy for Android and iPhone</h1>

<p align="center"><b>WhatsApp Wireless Backup by Don PELY</b></p>

<p align="center">
  <img src="https://img.shields.io/badge/WhatsApp-Backup-25D366?style=for-the-badge&logo=whatsapp&logoColor=white" alt="WhatsApp backup">
  <img src="https://img.shields.io/badge/Rust-Tauri_2-DEA584?style=for-the-badge&logo=rust&logoColor=black" alt="Rust — Tauri 2">
  <img src="https://img.shields.io/badge/Frontend-Svelte_5_%2B_TypeScript-FF3E00?style=for-the-badge&logo=svelte&logoColor=white" alt="Svelte 5 + TypeScript">
  <img src="https://img.shields.io/badge/Android-ADB_(bundled)-3DDC84?style=for-the-badge&logo=android&logoColor=black" alt="Android ADB bundled">
  <img src="https://img.shields.io/badge/Windows-macOS-Linux-0078D6?style=for-the-badge&logo=windows&logoColor=white" alt="Windows, macOS, Linux">
  <img src="https://img.shields.io/badge/License-GPLv3-blue?style=for-the-badge" alt="GPL-3.0">
</p>

<p align="center">
  <b>The easy way to back up and continuously sync WhatsApp / WhatsApp Business
  from your Android phone (today) or iPhone (Phase 2, via local backup extraction)
to your computer — over Wi‑Fi (wireless ADB) or USB cable.</b>
</p>

> ⚠️ **One hard prerequisite (iPhone):** WhatsApp's in-app end-to-end encrypted
> backup must be **OFF** before you make the local Finder/Apple Devices backup,
> or WhatsApp's databases won't be in it. The app's first-run wizard shows this
> warning first and walks you through it — see *Restoring & your encryption key*
> below and [`guide/ARCHITECTURE.md`](guide/ARCHITECTURE.md) §9.
>
> **Status:** design & specification complete; first release in build (Windows first,
> then macOS and Linux). This repo is the public home of the project — guides, design,
> build instructions, and (at first release) downloadable installers for Windows,
> macOS, and Linux. Building from source becomes possible once the app scaffold
> lands (ROADMAP Phase 0) — until then this repo is spec + design only; see
> [`guide/BUILD.md`](guide/BUILD.md) for the future build steps.

---

## What it does

WhatsApp Wireless Backup copies your **entire WhatsApp media backup folder** from your
Android phone to a folder you choose on your computer — messages' media, voice notes,
documents, stickers, profile photos, status saves, and the `Databases` backups
(`msgstore.db.crypt15` and friends) — then keeps it **permanently in sync**:

- **First backup** copies everything (resumably, per file — drops don't lose progress).
- **Every sync after that copies only what's new or changed** (new voice notes, photos,
  videos, rotated message databases). A routine sync takes minutes, not hours.
- Works for **WhatsApp** (`com.whatsapp`) and **WhatsApp Business** (`com.whatsapp.w4b`) —
  you pick which on first run; the app knows where each one lives on the phone.
- **Wireless ADB preferred** (no cable needed), wired USB also supported — you choose.
- **ADB is bundled** in the installer (see [`tools/`](tools/README.md)) — no Android SDK
  or separate downloads needed. Just install and run.
- Live **GUI progress on the left, live command console on the right**, both at the same
  time, plus a final verification report (file counts and sizes phone → PC).
- **Encryption-key vault:** first-run setup guides you to save your WhatsApp
  end-to-end encrypted backup key (64-digit key or password) — stored in your OS
  keychain **and** an easy-access file in the install folder — so a restore
  years later never asks for a secret you've lost.
- **Restore to phone (Android):** push a computer backup straight back to the
  phone, then use the E2E key this app shows you (text + QR code) when WhatsApp
  asks for it during restore. See *Restoring & your encryption key* below.
- 100% local: no cloud, no account, no analytics. Your chats never leave your network.

## Download & install

> First release assets (Windows first, then macOS/Linux) will appear on the
> [Releases page](../../releases) as:
> `WhatsAppWirelessBackup-Setup-Windows-x64.exe` (NSIS installer),
> `WhatsAppWirelessBackup-macOS-arm64.dmg` / `-x64.dmg`,
> `WhatsAppWirelessBackup-Linux-x64.AppImage` and `.deb`.

Installers use the normal setup flow — **read and accept the GPL-3.0 license, choose the
install folder, finish** — then launch the app from the Start menu / Applications /
your desktop shortcut. Prefer building yourself (once the Phase-0 scaffold lands)? Follow [`guide/BUILD.md`](guide/BUILD.md)
(Rust + Tauri 2 + Svelte/TypeScript; Android platform-tools are fetched into `tools/` by
the included script and bundled into the app).

## Quick start (the app, step by step)

1. **Install** with the installer above (accept the license → pick install folder → finish).
2. **Launch it.** The setup wizard asks five things:
   - **Which WhatsApp?** — *WhatsApp* or *WhatsApp Business*
   - **Your encryption key (important):** the app walks you through finding your
     WhatsApp end-to-end encrypted backup key in WhatsApp settings and saves it
     (OS keychain + a file in the install folder) before any copying starts.
     Skip only if you understand a future restore may ask for a key only you can provide.
   - **How will the computer reach the phone?** — *Wireless (Wi-Fi)* (recommended) or *USB cable*
   - **Where should the backup go?** — pick a destination folder; the app checks it has
     **enough free space for the whole backup** before it starts, and tells you if not.
   - **Review & confirm** — a summary of app kind, connection, destination, and key
     status before anything copies.
3. **Connect your phone** (the app guides you — full steps in
   [`guide/ADB-SETUP.md`](guide/ADB-SETUP.md)):
   - *Wireless:* on the phone enable **Developer options → Wireless debugging**, then in
     the app enter the pairing code the phone shows. That's it — no cable.
   - *Wired:* plug in USB, enable **USB debugging**, tap **Allow** on the phone.
4. **Press Start Backup.** Watch the left panel (progress, speed, files) and the right
   console (exactly which commands are running) at the same time. If Wi‑Fi drops, the
   backup waits, reconnects, and continues — completed files are never re-copied.
5. **Read the verification report** at the end (files copied vs phone, sizes match).

From then on it's a permanent sync: open the app any time and press **Sync now**
(or run the CLI below). Only new files are copied.

## Command line

The same engine runs from the terminal (scripting, scheduling, headless machines):

```powershell
# First backup of WhatsApp Business over Wi-Fi to Y:\WhatsAppBackup
WhatsAppWirelessBackup backup --business --dest "Y:\WhatsAppBackup" --wireless

# Later syncs — only new/changed files (databases included)
WhatsAppWirelessBackup sync --business --dest "Y:\WhatsAppBackup" --wireless

# Wired instead of wireless
WhatsAppWirelessBackup sync --personal --dest "D:\Backup" --wired

# Push a backup back to the phone (Android; key shown only with --show-key)
WhatsAppWirelessBackup restore --business --dest "Y:\WhatsAppBackup" --wireless

# Preview without copying anything
WhatsAppWirelessBackup sync --business --dest "Y:\WhatsAppBackup" --dry-run
```

Full flag reference is in [`guide/ARCHITECTURE.md`](guide/ARCHITECTURE.md) §7 (CLI is the
v1 interface the GUI buttons call underneath).

## How it works (in one paragraph)

The app talks to your phone with **ADB** (bundled — see `tools/`). For a sync it lists
the phone folder and your backup folder, compares them (size + modification time), and
pulls only missing/changed files — in parallel — directly over your Wi‑Fi (wireless ADB)
or USB cable. The two tiny-file folders that don't suit per-file pulls on a *first* seed
(Voice Notes, `.Shared`) are streamed once with tar; after that seed they sync per-file
like everything else. State lives in the app's data folder, so closing, sleeping, or
walking out of Wi‑Fi range mid-backup never loses progress. Details, measurements, and
the reasoning (including why scrcpy is **not** a file-copy tool) are in the guides:

- [`guide/ARCHITECTURE.md`](guide/ARCHITECTURE.md) — stack decisions (Tauri 2 + Rust +
  Svelte/TypeScript), transfer engine, resume/sync semantics, CLI spec
- [`guide/BUILD.md`](guide/BUILD.md) — prerequisites per OS, bundled-tools layout,
  build/run/bundle commands, signing & release checklist (Windows first)
- [`guide/UX-DESIGN.md`](guide/UX-DESIGN.md) — the macOS 27 frosted-glass design system
  used on **all** platforms, wizard flow, GUI + console layout
- [`guide/ADB-SETUP.md`](guide/ADB-SETUP.md) — wireless/wired pairing walkthroughs and troubleshooting
- [`guide/SYNC-MODE.md`](guide/SYNC-MODE.md) — first seed vs permanent incremental sync
- [`guide/PRODUCT-SPEC.md`](guide/PRODUCT-SPEC.md) — requirements and acceptance gates
- [`guide/BUILDER-PROMPT.md`](guide/BUILDER-PROMPT.md) — paste-ready brief for building the app from this spec
- [`guide/ROADMAP.md`](guide/ROADMAP.md) — phased build order by importance, with a gate per phase
- [`guide/IMPLEMENTATION-MAP.md`](guide/IMPLEMENTATION-MAP.md) — every work item mapped to files/modules, sizes, and gates

## Design language

One look everywhere — **macOS 27 frosted glass**, even on Windows and Linux: translucent
vibrant panels, rounded corners, and mac-style traffic-light window buttons
(close / minimize / zoom) in a custom titlebar. Left side is the friendly GUI
(wizard, progress, big buttons); right side is the live command console showing the
exact ADB commands running underneath, line for line. Full spec: [`guide/UX-DESIGN.md`](guide/UX-DESIGN.md) — including the exact token
values, adapted from the author's own MuseCodeIcon frosted-glass design system
(reference copy under `assets/design-reference/muse-frosted-glass/`: tokens,
traffic-light artwork, and the full design-system document, light + dark).

## iPhone?

Android first (that's where ADB gives full folder access). iOS doesn't expose its
filesystem the same way — but WhatsApp data **can** be extracted from a local
Finder/Apple Devices/iTunes backup by parsing its `Manifest.db` (WhatsApp lives in
`group.net.whatsapp.WhatsApp.shared` / `…WhatsAppSMB.shared` containers; encrypted
backups unlock with the user's backup password). Existing open-source tools prove
this works. It's scoped as a Phase‑2 spike (unencrypted → encrypted → incremental)
in [`guide/ARCHITECTURE.md`](guide/ARCHITECTURE.md) §9 — the v1 app says so honestly
instead of promising a direct mirror that iOS sandboxing can't deliver.

## Restoring & your encryption key

**Your E2E key, collected at setup.** WhatsApp's end-to-end encrypted backups are
protected by a password or a 64-digit encryption key
(**WhatsApp → Settings → Chats → Chat Backup → End-to-end encrypted backup**).
If your phone is lost or replaced, WhatsApp will ask for that key/password to
decrypt the backup — there is no recovery without it. So on first run the app
guides you to view it there and enter it here (validated, masked while typing).
It is saved in two places, both local to this computer only:

1. your **OS credential store** (Windows Credential Manager / macOS Keychain /
   Linux Secret Service) — the app's primary vault;
2. an easy-access file, **`e2e-backup-key.txt`, in the install folder**
   (owner-only permissions; clearly labelled) — so even after a reinstall you
   can open the app (Settings → Encryption key), or the file itself, and get it back.

The key is never logged, never sent anywhere, and never committed to git
(the repo `.gitignore` blocks that filename). **Anyone with that file plus a copy
of your encrypted backup can decrypt it** — treat the install folder like a safe,
and also keep your own copy in a password manager if you prefer.

**Restoring (Android).** In the app: **Restore** → pick source backup → connect phone →
push copies everything back to the correct media locations on the phone (WhatsApp
must be closed first; the app checks and refuses database pushes while it's running).
Then freshly install/open WhatsApp, verify your number, and tap **Restore** when
WhatsApp offers your local backup. If it asks for your encryption password/key,
the app's completion screen — and Settings → Encryption key any time after — shows
yours as copyable text **and as a QR code** to scantype into WhatsApp exactly when
needed. No key is shown unmasked by default.

> Honest limit: restoring also depends on WhatsApp's own restore recognising the
> pushed files (it verifies them itself). The app proves what *it* pushed
> (counts + sizes on the phone afterwards) and tells you to confirm inside WhatsApp.
> Restoring to iPhone is **not** offered in v1 (iOS has no supported write path back).

## License

**GPL-3.0** — see [`LICENSE`](LICENSE). Copyright © Don PELY.
Free to use, study, share, and modify under the GPL; redistributions must keep the same
license and attribute this project (Don PELY; see [`NOTICE`](NOTICE)). The bundled
Android platform-tools (ADB) remain under the Android Open Source Project license;
the fetch scripts copy platform-tools' `NOTICE.txt` into `tools/adb/<platform>/`
and it ships inside the bundle beside `adb` (see [`tools/`](tools/README.md)).

## Repository layout

```
WhatsAppWirelessBackup/
├── README.md            ← you are here
├── LICENSE              ← GPL-3.0 (Don PELY)
├── NOTICE               ← copyright holder + bundled platform-tools license note
├── .gitignore           ← fetched binaries and secrets are never committed
├── assets/
│   ├── logo.svg         ← app logo (WhatsApp bubble + backup drive + sync arrow)
│   └── design-reference/ ← MuseCodeIcon frosted-glass system (UX-DESIGN §1.1)
├── guide/               ← build, design, setup & sync guides (start with BUILDER-PROMPT)
└── tools/               ← bundled ADB fetched here (scripts + per-platform binaries, git-ignored)
```

Made by **Don PELY**. If this saves your chats one day, a star on the repo is appreciated.
