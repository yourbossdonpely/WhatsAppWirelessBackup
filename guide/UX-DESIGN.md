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
  title text. 24 px outer corner radius (shell token, §1.1) + clipping so the frosted panels read as one sheet.
- **Shapes & type:** cards 16–20 px radius, pill segmented controls, system font stack,
  strong hierarchy (28 px page title → 15 px body → 12 px captions), green primary
  (`#25D366 → #128C7E` gradient, from the logo) reserved for the primary action + progress.
- **Motion:** 150–250 ms ease curves, progress bars animate on value change,
  respect `prefers-reduced-motion` (disable blur animation + transitions).
- **Contrast:** body text ≥ 4.5:1 on its material; console is the one deliberate
  dark surface (`#1E1E1E` bg, `#E6E6E6` text, green/amber/red semantic lines).

### 1.1 Reference implementation (normative — copied values, do not invent)

The design above is implemented literally from the author's **MuseCodeIcon**
frosted-glass system, copied into this repo at
`assets/design-reference/muse-frosted-glass/` (`tokens.css`, `DESIGN-SYSTEM.md`,
`theme-web-reference.css`, `traffic/*.png` — provenance in that folder's
`PROVENANCE.md`). Builder: port the `--mg-*` tokens/classes 1:1 to Svelte
components; verify every screen by screenshot, light **and** dark (the reference
system's own rule — a square interior corner is a defect, full stop).

**Tokens (exact values to copy, then apply only the accent override below):**

| Token | Light | Dark |
|---|---|---|
| `--mg-panel` | `rgb(242 242 245 / .62)` | `rgb(46 46 58 / .62)` |
| `--mg-sidebar` | `rgb(255 255 255 / .45)` | `rgb(58 58 72 / .58)` |
| `--mg-card` | `rgb(255 255 255 / .58)` | `rgb(255 255 255 / .15)` |
| `--mg-sunken` | `rgb(255 255 255 / .38)` | `rgb(255 255 255 / .10)` |
| `--mg-border` / `-strong` | `rgb(0 0 0 / .055)` / `.12` | `rgb(255 255 255 / .18)` / `.28` |
| `--mg-text` / `-secondary` / `-muted` | `#1d1d1f` / `#55555c` / `#6e6e73` | inherit app fg tokens |
| Radii | window `24px` · composer/primary-card `22px` · panels `20px` · cards/menus `18px` · pill header `16px` · pills/switches/rail `999px` | same |
| Insets | shell inset `14px` all sides; pill margins `14px`; row gap under pill `12px` (one shared top line) | same |
| Blur | window `blur(30px) saturate(1.8)` · panel `blur(22px) saturate(1.7)` · card `blur(16px) saturate(1.5)` | same |
| Shadows | window `0 24px 70px rgb(15 23 42/.28), 0 4px 16px rgb(15 23 42/.12), inset 0 1px 0 rgb(255 255 255/.5)` · card `0 1px 3px rgb(0 0 0/.05), inset 0 1px 0 rgb(255 255 255/.8)` | dark variants in `tokens.css` |

**Mesh backdrop (copy verbatim):** light — radials `rgb(94 170 255/.85)` at 8%/4%,
`rgb(255 120 190/.70)` at 92%/12%, `rgb(110 240 180/.65)` at 55%/98%,
`rgb(190 160 255/.55)` at 78%/78% (each `…px …px, transparent 55%` sized per
`tokens.css`), over `linear-gradient(160deg,#dfe9f7,#e8e2f4)`, fixed attachment.
Dark — `rgb(58 74 110/.9)`, `rgb(94 58 82/.85)`, `rgb(38 74 60/.8)` at matching
positions over `linear-gradient(160deg,#1b1c24,#23242e)`.

**Two deliberate adaptations for this app (everything else identical):**
1. **Accent:** MuseCodeIcon gold (`oklch(0.82 0.15 88)` / deep `oklch(0.48 0.1 72)`)
   → WhatsApp green `--mg-accent` ≈ `oklch(0.77 0.17 155)` (#25D366 family),
   `--mg-accent-deep` ≈ `oklch(0.55 0.11 168)` (#128C7E family). Builder MUST
   verify the oklch conversions and re-run the contrast measurements from
   `theme-web-reference.css`'s header method (WCAG luminance vs each actual
   surface) after the swap — the reference's ratios were measured for gold.
   "Never blue" becomes "never off-brand": green accent only.
2. **Traffic lights:** same CC0-rendered PNG artwork (14 px display in 46×48 px
   hit areas, hover-glyph fade, unfocused 50% dim) but in **macOS position/order
   top-left: close · minimize · zoom** on every OS (owner requirement), where the
   reference app keeps its host positions. Keep CSS circle-color fallbacks behind
   the PNG transparency; CSP needs `img-src 'self'`.

**Platform notes (from the reference system, proven in packaged Tauri builds):**
mesh is the *page* background (not native vibrancy — panels must frost over the
mesh); keep the 14 px floating-shell inset inside the transparent native window
(the double-frame is the proven shipped look); portals/menus mount at `body`;
blur budget = shell + 2 panels + composer-class cards (measure before widening).
Fonts: Inter Variable (UI) + JetBrains Mono (console) via `@fontsource-variable/*`,
system-stack fallback. New surfaces copy the nearest analog's radius/opacity —
never invent values (reference §13 extension rules).

## 2. Layout (in-app, after the installer)

```
┌ ● ● ● ━━━━━━━━━ WhatsApp Wireless Backup by Don PELY ━━━━━━━━━ ┐  ← custom titlebar (draggable)
│ ┌──────────────────────────────┐ ┌───────────────────────────┐ │
│ │  [logo]  Backup              │ │  Console            [⏵][⧉]│ │
│ │  WhatsApp Business  ● Connected │  $ WhatsAppWirelessBackup … │ │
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
  Mapping to reference classes (§1.1): shell `.mg-window`; header `.mg-pill-header`;
  left column = flush sidebar role (`.mg-panel-side`, full-height — do not inset it);
  right console = files-panel role (20px all corners, 14px right/bottom air, top on
  the 12px row line); folder rows/settings cards `.mg-card`; destination picker =
  composer-analog card (22px, accent focus ring); WhatsApp/connection choices =
  `.mg-segtabs`; toggles `.mg-switch` (green on); icon buttons `.mg-iconbtn`
  (Phosphor 13–16px in 28–32px hit areas), menus/popovers `.mg-pop`.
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

## 6. Logo usage

`assets/logo.svg` (WhatsApp bubble + backup drive + sync arrow on green gradient):
window titlebar 28 px, wizard hero 96 px centered, About page large with
"by Don PELY" wordmark, installer header/sidebar, OS icon set generated at build
(BUILD.md §3). Minimum clear space = 25% of logo width; never recolor the glyph.
