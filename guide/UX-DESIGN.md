# UX design — WhatsApp Wireless Backup by Don PELY

## 1. Design language: macOS 27 frosted glass, everywhere

One look on Windows, macOS, and Linux — the macOS 27 "frosted glass" system:

- **Materials:** translucent vibrant panels (`backdrop-filter: blur + saturate`)
  over a soft green-tinted gradient wallpaper inside the window. Fallbacks per
  WebView engine: WebView2 (Windows) supports `backdrop-filter`; WKWebView (macOS)
  supports it; WebKitGTK (Linux) is variable — each surface defines a solid
  translucent fallback color token so the UI never breaks.
- **Window chrome:** custom titlebar on all platforms (`decorations: false`):
  mac-style **traffic-light buttons top-left** (close / minimize / zoom-fullscreen),
  draggable titlebar area, app logo (28 px) + **"WhatsApp Wireless Backup by Don PELY"**
  title text. 14 px outer corner radius + clipping so the frosted panels read as one sheet.
- **Shapes & type:** cards 16–20 px radius, pill segmented controls, system font stack,
  strong hierarchy (28 px page title → 15 px body → 12 px captions), green primary
  (`#25D366 → #128C7E` gradient, from the logo) reserved for the primary action + progress.
- **Motion:** 150–250 ms ease curves, progress bars animate on value change,
  respect `prefers-reduced-motion` (disable blur animation + transitions).
- **Contrast:** body text ≥ 4.5:1 on its material; console is the one deliberate
  dark surface (`#1E1E1E` bg, `#E6E6E6` text, green/amber/red semantic lines).

## 2. Layout (in-app, after the installer)

```
┌ ● ● ● ━━━━━━━━━ WhatsApp Wireless Backup by Don PELY ━━━━━━━━━ ┐  ← custom titlebar (draggable)
│ ┌──────────────────────────────┐ ┌───────────────────────────┐ │
│ │  [logo]  Backup              │ │  Console            [⏵][⧉]│ │
│ │  WhatsApp Business  ● Connected │  $ adbsync pull …        │ │
│ │  Destination  Y:\…  [space bar]│  1 file pulled … 12 MB/s │ │
│ │  ██████████░░  96%  148/154GB │  …                         │ │
│ │  Folder list (per-folder %)  │  (same lines CLI prints)   │ │
│ │  [  Sync now  ] [ Pause ]    │                           │ │
│ └──────────────────────────────┘ └───────────────────────────┘ │
└────────────────────────────────────────────────────────────────┘
```

- **Left = friendly GUI** (wizard/dashboard): selection state, device status pill,
  destination + free-space bar, overall progress (%), per-folder rows with status
  icons (queued / copying / done / needs-attention), speed + ETA, primary action button.
- **Right = command console:** live terminal streaming *exactly* what the CLI prints
  (device commands, per-file pulls, `[GLOBAL]`/folder lines, errors) with
  copy-log and save-log buttons + autoscroll toggle. GUI and console are the same
  engine — never two truths.
- Narrow windows (<860 px): console collapses to a bottom drawer toggled by a
  "Console" button; GUI stays fully usable.

## 3. First-run wizard (installer already handled license + install folder)

1. **Which WhatsApp?** Two large selectable cards (logo + name): *WhatsApp* /
   *WhatsApp Business*. Stores the choice; drives the phone path (`com.whatsapp`
   vs `com.whatsapp.w4b`, ARCHITECTURE §2).
2. **Your encryption key (important, skippable only with acknowledged risk):**
   explains WhatsApp's end-to-end encrypted backup (password or 64-digit key),
   guides the user in WhatsApp (Settings → Chats → Chat Backup → End-to-end
   encrypted backup) to view/enable it, then a masked paste field (show/hide,
   format-validated: 64 hex chars or password+confirm). Save stores it in the OS
   keychain **and** `e2e-backup-key.txt` in the install folder (owner-only ACLs),
   with the plain warning that anyone with that file can decrypt the backup.
   [Save key & continue] · [Skip for now] (gated by a warning checkbox).
   Never prefilled, never logged (console shows only "E2E key saved (masked)").
3. **How will we reach the phone?** *Wireless (Wi‑Fi) — recommended* / *USB cable*.
   Wireless shows the pairing-code entry (ADB-SETUP guide mirrors this flow);
   wired shows "plug in + tap Allow". Device picker appears if >1 device is visible.
4. **Where should the backup go?** Folder picker + live space check: phone total vs
   destination free space. Insufficient space = hard stop with exact numbers
   ("Needs 153.6 GB, this drive has 120 GB free — choose another folder").
5. **Review → Start backup.** Summary (app kind, device, destination, est. size),
   then the dashboard with live progress + console.

**First-open warning banner (iPhone prerequisite — show before anything else):**
On very first launch (and on the iOS card/wizard path), an amber ⚠️ banner appears
at the top of the wizard/dashboard until acknowledged ("I understand" checkbox
persists in app-data): *"For iPhone backups: turn OFF WhatsApp's end-to-end
encrypted backup first (WhatsApp → Settings → Chats → Chat Backup → End-to-end
encrypted backup → Turn Off), then create the local backup in Finder/Apple
Devices. With E2EE backup on, your chats' databases won't be in the local backup."*
A **[Show me how]** button expands the 3-step numbered instructions + the
backup-folder locations per OS. Android users who skipped the E2E-key step see a
persistent amber reminder in the dashboard header ("Save your encryption key")
until a key is saved or skip-with-warning is acknowledged there.

Returning users land on the dashboard with last settings prefilled and a primary
**Sync now** action (incremental, SYNC-MODE.md) plus **Full backup** in Advanced.

## 4. States that must be designed (not afterthoughts)

- No device / unauthorized / phone asleep — plain-language fix steps inline
  ("Wake the phone, keep it plugged in and on this Wi‑Fi, then Retry") + Retry button
  that re-polls (the engine's serial-refresh wait, ARCHITECTURE §3).
- Paused by disconnect — banner "Connection lost — waiting for phone… completed files
  are kept", countdown of retry window, Resume happens automatically on reconnect.
- Verifying → report card (folders, files, GB phone vs PC, hash sample result,
  any name-collision notes) with **Open backup folder** button.
- Errors per folder in its row (icon + one-line cause + "Details in console"),
  never a bare modal stack trace.

## 5. Restore flow & encryption-key screens (locked)

- **Settings → Encryption key:** status line (key64 saved / password saved / none,
  per app kind), masked field with Show/Hide, **Copy**, **QR code** view
  (renders the exact secret for scanning into a password manager or onto paper),
  **Replace**, **Forget** (confirm; deletes keychain entry + install-dir file).
  Console/log lines only ever say `E2E key saved (masked)` / `E2E key displayed`.
- **Restore wizard:** pick source backup folder → connect phone (same §3 identity
  checks) → preflight report (files to push, WhatsApp-running gate for Databases,
  phone free-space check) → **Push to phone** with the same left-GUI/right-console
  live view → post-push count check on the phone → completion screen below.
- **Completion / key-display screen (the important one):** big **QR code** +
  copyable key text (key64 grouped in 4s for manual entry; masked until
  **Show** is tapped), "I've saved my key" acknowledgement, and the WhatsApp-side
  steps ("Reinstall/open WhatsApp → verify number → Restore → enter this key when
  asked"). Auto-masks again after 60 s idle. This screen shows on every restore
  completion and is reachable any time via Settings → Encryption key.

## 5. Logo usage

`assets/logo.svg` (WhatsApp bubble + backup drive + sync arrow on green gradient):
window titlebar 28 px, wizard hero 96 px centered, About page large with
"by Don PELY" wordmark, installer header/sidebar, OS icon set generated at build
(BUILD.md §3). Minimum clear space = 25% of logo width; never recolor the glyph.
