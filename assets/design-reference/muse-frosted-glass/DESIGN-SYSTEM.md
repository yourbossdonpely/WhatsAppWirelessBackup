# Design System — MuseCodeIcon Frosted Glass (macOS frosted glass)

> **This folder is an instruction set, not inspiration.** Point any AI or
> designer at `theme-design/` and say *"redesign this app to look exactly
> like this"*. Every value needed is written here or in `tokens.css` —
> copy them literally. Do not invent values, do not approximate from
> memory, and do not leave a surface unstyled. If something is genuinely
> unspecified, derive it with the extension rules in §13, then screenshot
> and compare against `screenshots/` before calling it done.

The design language of **MuseCodeIcon Frosted Glass**: a coding app that
looks like a frosted-glass window floating over a macOS desktop — pastel
mesh behind, translucent blurred panels, hairline borders, soft shadows
with an inset top highlight, generous matched radii, a floating pill
header instead of any legacy flat/Windows top bar, and macOS
traffic-light window buttons. Light is the hero theme; dark is the same
language in tinted glass. Pixel targets: `screenshots/`.

## 0. Operating rules (read first, non-negotiable)

1. **No legacy Windows top bar in Frosted Glass. Ever.** No flat
   full-width title bar, no `border-b` header strip, no Windows caption
   glyphs (Segoe MDL2 `─ □ ×`). The header is a floating pill (§5) and the
   window buttons are macOS traffic-light artwork (§5, `screenshots/traffic-lights.png`).
   (The classic edition keeps its flat bar and Windows captions — that is
   the other edition's look, scoped out by variant, §6.)
2. **Gold in both themes. Never blue.** Light frosted accent = bright
   brand gold; dark = gold. Any blue accent anywhere is a defect (§2, §11).
3. **Every corner is rounded — including interior junctions.** A panel
   that ends inside the shell must end with a radius, never a square
   notch (§4 corner hierarchy). The maintainer reviews screenshots and
   paints defects with red arrows; treat every square corner as a bug.
4. **Tops align on shared lines.** Sidebar/pill/chat/files/rail tops obey
   the 14/12 rhythm (§4). Parallel elements share edges; nothing floats
   at a one-off offset.
5. **Transparency is systematic.** Mesh + tokenised translucent surfaces +
   blur at three levels only (§2–3). No opaque panels, no per-component
   hard-coded colours.
6. **Verify by screenshot, light and dark, every screen.** Compare
   against `screenshots/` at a glance, then zoom into corners and top
   junctions. If it doesn't match, it isn't done (§11).

## 1. Principles

1. **Glass over a mesh, never glass over flat.** Translucent surfaces need
   something colourful and soft behind them or the blur has nothing to do.
   The pastel mesh (§3) is part of the design, not decoration.
2. **The window floats.** The whole app is one rounded panel with margin,
   a deep soft shadow and blur — it hovers over the desktop/mesh instead
   of filling the screen edge-to-edge (§4). Headers are floating pills (§5).
3. **Translucency is tokenised, never hard-coded per component.** Panels,
   sidebar, cards and menus all read the same `--mg-*` opacity tokens, so
   one variable re-themes the whole app (§2).
4. **Blur at panel level, saturation always.** `blur(16–30px)
   saturate(1.5–1.8)`. Saturation is what makes the mesh glow through
   frost; blur alone looks grey.
5. **Hairlines + inset highlight, not heavy borders.** Borders are
   black/white at 5–28% alpha by theme (§2); depth comes from
   `inset 0 1px 0 rgb(255 255 255 / …)` highlights and soft outer shadows.
6. **One accent, both themes: the bright brand gold.** Light fills/flashes
   use bright gold (`oklch(0.82 0.15 88)`); light *text* accents use the
   deeper gold token (`oklch(0.48 0.1 72)`) for contrast on white glass.
   Dark keeps gold fills with near-black text. Never blue.
7. **Radii are generous, stepped, and matched** (§4): shell 24px, composer
   22px, panels 20px, cards 18px, pill header 16px, pills/switches/rail/
   slider fully round (999px). Interior corners are rounded to the same
   family — never square (§4).
8. **Surfaces only.** This language never changes layout structure,
   behaviour, copy meaning, or component inventory — it re-skins them.
   (Alignment corrections like the 12px row gap are part of the surface
   system, §4, not behaviour changes.)
9. **Window chrome is artwork, not text glyphs.** Frosted window buttons
   are the macOS traffic-light PNGs (§5). Text characters (×, –, +) as
   button faces are forbidden in frosted.

## 2. Tokens

Copy `tokens.css` and override these variables. Light values are the
hero; dark values are the same roles in tinted glass.

### Colour

| Token | Light (Frosted) | Dark (tinted glass) | Role |
|---|---|---|---|
| `--mg-panel` | `rgb(242 242 245 / 0.62)` | `rgb(46 46 58 / 0.62)` | app shell surface |
| `--mg-sidebar` | `rgb(255 255 255 / 0.45)` | `rgb(58 58 72 / 0.58)` | sidebar / files panel |
| `--mg-card` | `rgb(255 255 255 / 0.58)` | `rgb(255 255 255 / 0.15)` | raised cards, composer, menus |
| `--mg-sunken` | `rgb(255 255 255 / 0.38)` | `rgb(255 255 255 / 0.10)` | wells, tracks |
| `--mg-hover` | host app hover token | `rgb(255 255 255 / 0.10)` | row hover wash |
| `--mg-active` | host app active token | `rgb(255 255 255 / 0.16)` | selected row wash |
| `--mg-border` | `rgb(0 0 0 / 0.055)` | `rgb(255 255 255 / 0.18)` | hairline borders |
| `--mg-border-strong` | `rgb(0 0 0 / 0.12)` | `rgb(255 255 255 / 0.28)` | emphasized borders, focus rings, rail outline |
| `--mg-accent` | `oklch(0.82 0.15 88)` bright gold | gold (brand `--accent`) | primary action, focus, slider, switch-on |
| `--mg-accent-hover` | `oklch(0.78 0.15 85)` | gold hover (brand) | accent hover |
| `--mg-accent-deep` | `oklch(0.48 0.1 72)` deep gold | — | accent *text* on light glass |
| `--mg-accent-fg` | `oklch(0.2 0.03 75)` near-black | gold's near-black fg | text/icons *on* gold fills |
| `--mg-accent-soft` | `oklch(0.82 0.15 88 / 0.18)` | gold soft (brand) | tinted fills, slider gradient start |
| `--mg-selection` | gold at 38% (`color-mix`) | gold at 38% | text selection flash |
| `--mg-text` | `#1d1d1f` | inherits app fg | primary text |
| `--mg-secondary` | `#55555c` | inherits app muted | small text floor |
| `--mg-muted` | `#6e6e73` | inherits app subtle | tertiary text |

Dark frosted is deliberately **lighter** than a first cut (the 5.5.0
feedback: cards and hairlines were lost in near-black). Do not darken it
back: panel `rgb(46 46 58 / .62)`, card `255/0.15`, hairlines `0.18/0.28`
are the floor values.

In MuseCodeIcon these map onto the existing app tokens (`--bg`,
`--bg-sidebar`, `--bg-raised`, `--bg-sunken`, `--border`, `--accent`, …)
so every existing component picks the glass up without markup changes.

### Geometry & elevation

| Token | Value | Use |
|---|---|---|
| `--mg-radius-window` | `24px` | floating app shell |
| `--mg-radius-composer` | `22px` | composer card |
| `--mg-radius-panel` | `20px` | files panel (all corners), chat top corners, sidebar families |
| `--mg-radius-card` | `18px` | cards, menus, popovers |
| `--mg-radius-pill-header` | `16px` | floating pill header |
| `--mg-radius-pill` | `999px` | pills, chips, switches, turn rail, slider track/thumb |
| `--mg-inset-shell` | `14px` | shell margin from viewport; pill side/top margins |
| `--mg-gap-row` | `12px` | gap under the pill header, shared across chat + files |
| `--mg-shadow-window` | `0 24px 70px rgb(15 23 42 / .28), 0 4px 16px rgb(15 23 42 / .12), inset 0 1px 0 rgb(255 255 255 / .5)` | the floating shell |
| `--mg-shadow-card` | `0 1px 3px rgb(0 0 0 / .05), inset 0 1px 0 rgb(255 255 255 / .8)` | cards, buttons |
| `--mg-shadow-pop` | app popover shadow + blur | floating pill header, menus |
| `--mg-blur-window` | `blur(30px) saturate(1.8)` | app shell |
| `--mg-blur-panel` | `blur(22px) saturate(1.7)` | sidebar, files panel, pill header |
| `--mg-blur-card` | `blur(16px) saturate(1.5)` | raised cards, turn rail |

### Typography

Inherit the host app's font stack. The language adds no fonts of its own;
if the app has none, use the system stack:
`-apple-system, BlinkMacSystemFont, "SF Pro Text", "Segoe UI", system-ui, sans-serif`.
Small labels are sentence/title case, never letterspaced caps except
section eyebrow labels (Settings groups), which stay the host app's style.
Code/editor text is the host mono at 12.5px / 1.6 line-height (20px lines)
where the host already defines one — the editor overlay metrics in §5
assume exactly that.

## 3. The mesh backdrop

The body background **is** the desktop. Four radial gradients + one linear
wash, `background-attachment: fixed` so panels slide over a still sky.
Light (hero) recipe:

```css
background:
  radial-gradient(1100px 750px at 8% 4%,  rgb(94 170 255 / 0.85), transparent 55%),
  radial-gradient(950px 700px  at 92% 12%, rgb(255 120 190 / 0.70), transparent 55%),
  radial-gradient(1000px 850px at 55% 98%, rgb(110 240 180 / 0.65), transparent 55%),
  radial-gradient(800px 600px  at 78% 78%, rgb(190 160 255 / 0.55), transparent 55%),
  linear-gradient(160deg, #dfe9f7, #e8e2f4);
```

Sky blue top-left, pink top-right, mint bottom, lavender lower-right, over
a pale blue-to-lavender wash. **Dark** keeps the same positions, brighter
than a first cut: `rgb(58 74 110 / .9)` top-left, `rgb(94 58 82 / .85)`
top-right, `rgb(38 74 60 / .8)` bottom, over
`linear-gradient(160deg, #1b1c24, #23242e)`.

Tuning: this single block is the whole palette knob. Calmer = lower
alphas / desaturate toward the wash; more vivid = raise alphas. Keep the
wash pale in light mode — text contrast is computed against the *panel*
tokens (§9), but the wash must never reach panel-brightness at the edges
or the floating window's silhouette disappears.

## 4. Layout: the floating window, corners, and alignment

The app shell does not fill the viewport. It floats with a uniform margin,
rounded corners, `overflow: hidden`, the window shadow and the strongest
blur. Two techniques, same result — **inset positioning is the safe one**:

```css
/* preferred: inset positioning (NetMonitor pattern) */
.mg-window {
  position: absolute; inset: 14px;
  border-radius: var(--mg-radius-window);
  overflow: hidden;
  box-shadow: var(--mg-shadow-window);
  backdrop-filter: var(--mg-blur-window);
}
/* MuseCodeIcon shipped form: height: calc(100% - 28px); margin: 14px; */
```

⚠️ **Never `height: 100vh`/`100%` + margins without subtracting the
margin** — the bottom corners get pushed outside the window and render
square-cut. Whichever technique: every corner must be visibly round,
including the bottom two, or you are not done.

### The alignment rhythm (14 / 12) — tops and edges share lines

Inside the shell, one rhythm governs every offset. Deviating from it is
what produced the maintainer's red-arrow defects (square chat corners,
mismatched pill), so treat it as law:

```
shell edge ──14px── pill header top ──48px pill──┐
              │                                   └─12px gap─┐
sidebar (flush left, full height inside shell)     main row top line:
                                                    ├─ chat top corners (radius 20, clipped)
                                                    ├─ turn rail capsule top (flush)
                                                    └─ files panel top (flush)
pill left/right edges inset 14px from main-column edges;
files panel inset 14px from shell right/bottom edges.
```

- **Shell inset 14px** on all sides. **Pill header** margins: 14px sides,
  14px top, height 48px, radius 16px.
- **Row gap 12px** between the pill header's bottom and everything below
  it (chat, turn rail, files panel) — one continuous line across the
  whole width, in frosted *and* classic. The files panel's top, the chat
  area's top, and the turn rail's top all sit on this line.
- **Sidebar: flush, full-height, untouched.** It runs edge-to-edge inside
  the shell on the left (the shell's own 24px radius + `overflow: hidden`
  rounds its outer corners). Do **not** inset it, do not add strips above
  or below it, do not move the brand bar. (A past attempt added a 14px
  inset strip above the sidebar; the maintainer rejected it on sight —
  the sidebar side is not where corner fixes belong.)
- **Chat top corners are rounded to match the pill, and its edges align
  with the pill's.** The transcript wrapper clips its top corners at
  `--mg-radius-panel` 20px (`overflow: hidden; border-radius: top 20px`)
  and carries the same 14px side margins as the pill header above it, so
  the fade strip's left/right edges sit on the pill's lines and the gaps
  sidebar↔chat and chat↔files are equal (14px each, files closed: chat
  edges exactly under pill edges). The fade strip itself (§5) carries the
  same top radius — a square fade patch corner is the defect this fixes.
- **Files panel**: radius 20px on all four corners, margins 14px right +
  bottom inside the shell (its top comes from the shared 12px row gap).
  Its right edge aligns with the pill header's right edge (both 14px
  inside the shell) — parallel edges share a line.
- **Turn rail**: top flush with the row-top line, sitting left of the
  scrollbar gutter (never over it), bottom flush with the row bottom.

### Corner hierarchy (the only radii you may use)

| Surface | Radius | Inset relationship |
|---|---|---|
| Floating shell | 24px | 14px from viewport |
| Composer | 22px | docked in main column |
| Files panel; chat top corners | 20px | 14px from shell right/bottom; chat flush under pill gap |
| Cards, menus, popovers, toasts | 18px | free-floating or docked |
| Pill header | 16px | 14px from shell top/sides |
| Pills, chips, switches, turn rail, slider track + thumb, traffic lights | 999px / 50% | fully round, no exceptions |

Rules that follow from the hierarchy:

- A corner that **ends inside** another surface is rounded at that
  surface's family step (20px for panels meeting the shell/pill system,
  16px for the pill itself). A corner that **meets the shell edge** is
  rounded by the shell clip — leave it flush, do not inset the panel.
- Never introduce a radius outside the table, and never leave an
  interior junction square. If a new panel is added, give it the radius
  of its nearest analog in this table (§13).
- Overflow clipping is part of corner correctness: any container whose
  child paints to its edges (scroll areas, fade strips, card media)
  gets `overflow: hidden` + the matching radius, or the child will
  square the corner off.

Inside the window, layout is the host app's own: sidebar left, main
column, optional right panel. The glass changes only their surfaces:

- **Sidebar / files panel**: `--mg-sidebar` fill, `--mg-blur-panel`, hairline
  divider instead of a hard border, inset top highlight.
- **Main column**: transparent over the shell — transcript text sits
  directly on frosted glass (with the §5 fade strip at its top). Content
  cards (messages, tool rows) use `--mg-card` only where the host app
  already raises them.
- **No full-width flat header bar.** The thread header becomes a floating
  pill (§5) with margin, so the shell's top edge stays clean.

Platform note (§8): in a real desktop (Tauri) build the OS window already
floats over the desktop, so the 14px inner margin can double-frame.
Desktop adaptation: keep the radius/shadow/blur, shrink or drop the margin
once inside a native window — decide per platform build, screenshot both.
(The shipped MuseCodeIcon desktop builds keep the 14px shell inset; the
double-frame read as intentional layering there.)

## 5. Components

Exact classes live in `tokens.css` (`.mg-*`). The signatures, as shipped:

- **Floating pill header** — the anti-top-bar. Margins 14px sides/top,
  height 48px, `border-radius: 16px`, card fill at 70% (`--mg-card` +
  opacity), hairline border, popover shadow, panel blur, `overflow:
  hidden`. Title left, actions right, drag-region behaviour preserved
  where the host window is custom-chrome. It spans the full main-column
  width (over the files panel too, when open) so its right edge and the
  files panel's right edge share the 14px shell inset line.
- **Window buttons (traffic lights)** — frosted only. Real macOS artwork,
  never text glyphs: three PNGs (normal + hover variants) displayed at
  14px inside 46×48px hit areas in the same fixed top-right group classic
  uses — position unchanged, artwork swapped. Hovering the group fades
  in the hover variant (close ×, minimize −, zoom arrows) over the plain
  circles; an unfocused window dims the group to 50%. Order left→right:
  minimize (yellow `#FEBC2E` family), maximize/restore (green
  `#28C840` family), close (red `#FF5F57` family) — MuseCodeIcon keeps its
  existing button order/positions and changes only the faces.
  **Assets:** `apps/web/public/traffic/{close,minimize,maximize}.png` and
  `…-hover.png`, rendered at 84px from the CC0 SVGs in
  `lwouis/macos-traffic-light-buttons-as-SVG`
  (`magick -background none -density 576 in.svg -resize 84x84 out.png`);
  served from the app root (`/traffic/…`, CSP `img-src 'self'` covers it).
  The contact sheet `screenshots/traffic-lights.png` shows the exact art:
  top row plain, bottom row hover glyphs. Classic keeps Segoe MDL2
  caption glyphs — scoped by variant, never mixed.
- **Glass composer** — radius 22px, `rgb(255 255 255 / .6)` + blur-xl +
  `0 12px 36px rgb(0 0 0 / .14)` + inset highlight; focus ring becomes a
  1.5px **gold** accent outline (`--mg-accent`), never grey, never blue.
  Dark: `rgb(255 255 255 / .1)` fill, gold accent ring (brand).
- **Effort slider (gold)** — stepped slider in a popover: track fully
  round (999px) on `--mg-sunken`; the filled range is a gold gradient
  (`--mg-accent-soft` → accent at 45%); the thumb is a full gold circle
  (999px) with a 2px gold halo (`0 0 0 2px accent at 35%`) and soft
  shadow; level dots are 3px at 30% fg; the “let the model decide” switch
  checks to gold. At the maximum level the range fills accent-soft with
  the pixel-flow in accent text. In light frosted the whole control is
  gold — this is the component where “never blue” is most visible. See
  `screenshots/effort-gold.png`.
- **Turn rail (jump-to-turn minimap)** — a frosted capsule at the
  transcript's right, left of the scrollbar gutter: width 28px, padding
  10px 7px, radius 999px, `--mg-card` fill + panel blur, **strong**
  hairline border + card shadow (the outline must read as a capsule, not
  loose ticks), ticks are flex-1 fully-round segments (running = accent
  pulsing, failed = danger, done = subtle). Its top sits flush on the
  row-top line (§4); ticks are buttons with the host's jump behaviour and
  `Go to turn …` labels. Classic edition: same geometry wider than the
  original 14px (24px), bare ticks without the capsule surface.
- **Chat top fade** — scrolling chat slides under the header line: a
  48px-tall gradient strip (`linear-gradient(to bottom, var(--bg),
  transparent)`) at the transcript's top, **top corners rounded 20px**,
  pointer-events none, below the rail's z-order. Without the radius its
  square patch corners are exactly the defect in §4's arrows — always
  ship the radius with the strip.
- **Cards** — `--mg-card` fill, 18px radius, hairline border, card shadow,
  `overflow: hidden` so children never escape the rounded bounds. Blur
  via `--mg-blur-card` on the surface class.
- **Menus / popovers / toasts** — card fill + `--mg-blur-panel` on the
  portal content; they float over the mesh, so they frost like windows.
  Portal content mounts at `body` (outside the shell's clipping) — keep
  it that way (§8).
- **Pills & chips** — fully round, accent-tinted fills (gold soft) with
  deep-gold text in light (`--mg-accent-deep`).
- **Segmented control / switches / icon buttons** — host-adapted from the
  NetMonitor patterns in `tokens.css` (`.mg-segtabs`, `.mg-switch`,
  `.mg-iconbtn`): white active segment on a translucent track, iOS-style
  switch (template green; MuseCodeIcon's app switch checks to the gold
  accent), round frosted icon buttons. App iconography is Phosphor at
  13–16px in 28–32px hit areas; keep the host's icon set and sizes.
- **Selection** — text selection flashes gold (`--mg-accent` at 38% in
  frosted; the editor uses accent at 30%). Never the browser default blue.
- **Split file preview + code editor** — the files panel at majority
  width splits: tree pane 38% (min 168px, max 260px, hairline right
  divider) beside the file at majority width; an expand button in the
  file header toggles tree-hidden full width. The editor is a
  syntax-highlighted layer under a transparent textarea: line-number
  gutter 3.5rem (56px) baked into the highlighted lines, textarea padded
  `pl-14` to match, both layers `py-4`, 12.5px/1.6 (20px lines), synced
  scroll on both axes, gold caret, Tab inserts two spaces, Cmd/Ctrl+S
  saves through the host's draft/conflict flow. See
  `screenshots/files-light.png`.
- **Traffic lights / window chrome** — see the traffic-light bullet
  above; in full-window contexts only. MuseCodeIcon's own traffic-light
  *spacer* (macOS overlay slot in the sidebar) stays the host's.

## 6. Implementation in MuseCodeIcon (the exact recipe)

Proven in the shipped app; this is the porting checklist for the
two-edition builds. **Variant rule:** all frosted styling is scoped under
`[data-variant="frosted"]` on `<html>`; the classic build never sets it,
so classic stays pixel-identical (guarded by a ledger property + test).

1. **Tokens + mesh + shell** — `apps/web/src/theme.css`, appended glass
   block: redefine `--bg`, `--bg-sidebar`, `--bg-raised`, `--bg-sunken`,
   `--border`, `--border-strong`, `--accent*` per §2 (light: bright gold
   accent + deep-gold text; dark: gold brand kept), gold `::selection`,
   body mesh per §3, sidebar/files blur, menu blur, floating shell per
   §4, `.bg-raised` card blur, gold effort-slider rules (§5).
2. **Pill header** — `packages/ui/src/components/thread/ThreadView.tsx`
   (`ThreadHeader`), frosted branch only:
   `mx-[14px] mt-[14px] … rounded-2xl border border-line bg-raised/70 px-3 shadow-pop backdrop-blur-xl`
   replacing the flat `border-b` full-width bar. The content row below it
   carries the shared `pt-3` (12px) gap in both editions.
3. **Glass composer** — `packages/ui/src/components/composer/Composer.tsx`
   (composer shell, frosted branch): `rounded-[22px] bg-white/60
   shadow-[0_12px_36px_rgb(0_0_0/0.14),inset_0_1px_0_rgb(255_255_255/0.75)]
   backdrop-blur-xl focus-within:shadow-[0_0_0_1.5px_var(--accent),…]
   dark:bg-white/10`.
4. **Frosted default theme** — `packages/ui/src/model/store.ts`
   (`defaultPrefs`): frosted variant defaults `theme: "light"`; classic
   keeps `"dark"`. Variant-aware, not a global flip. A one-time migration
   lands carried-over dark installs on light frosted exactly once.
5. **Variant plumbing** — build-time `VITE_APP_VARIANT=classic|frosted`;
   startup stamps `<html data-variant="…">` (and the pre-paint script in
   `index.html` resolves theme+variant before first paint); CI matrix
   builds both variants per OS (Tauri `--config` override for the updater
   endpoint only — productName deliberately stays `MuseCodeIcon` in both
   configs so both editions install to, and update in place in, the same
   folder; edition branding lives in the app and the release file names).
6. **Naming** — classic files unchanged
   (`MuseCodeIcon_<v>_x64-setup.exe`, `…_universal.dmg`,
   `…_amd64.AppImage/.deb/.rpm`); frosted inserts the edition:
   `MuseCodeIcon-FrostedGlass_<v>_x64-setup.exe`, `…_universal.dmg`,
   `…_amd64.AppImage/.deb/.rpm`. Same version number, one tag, one GitHub
   release containing both editions.
7. **Updaters never cross.** Frosted Glass is the main channel: `latest.json`
   carries the frosted assets, and every install from before the split (their
   baked endpoint is `latest.json`) updates into Frosted Glass. Classic
   builds poll `latest-classic.json` instead, so a Classic install stays
   Classic forever. Both manifests are assembled by
   `scripts/build-release-manifests.mjs` and guarded by
   `scripts/check-updater-channels.mjs`. Same app identity
   (`com.musecodeicon.desktop`) and same productName: installing one
   edition replaces the other in the same folder (the updater installs
   silently in place; only a first-time manual install shows the wizard),
   data carries over.
8. **Chat corners + fade** — `Transcript.tsx`: wrapper
   `overflow-hidden rounded-t-[20px]`, fade strip
   `rounded-t-[20px]` 48px gradient, rail wider (24px classic / 28px
   frosted capsule) flush to the row-top line.
9. **Traffic-light artwork** — PNGs in `apps/web/public/traffic/`
   (force-added past the repo `*.png` ignore, like the favicons), loaded
   as `/traffic/<name>.png` + `-hover.png`; frosted branch in
   `packages/ui/src/app/frame.tsx` (`CaptionButton`), classic glyphs
   untouched. Render source: CC0 SVGs (lwouis/macos-traffic-light-buttons-as-SVG)
   via `magick -background none -density 576 in.svg -resize 84x84 out.png`.
10. **Change rule** — shared code changes ship in both editions. A
    Frosted-Glass-only change exists only inside `[data-variant="frosted"]`
    CSS / variant branches and is called out in `BUILD-LOG.md`.

## 7. Redesign any app to this language (step by step)

1. Read this file, `tokens.css`, and every screenshot. Screenshot the
   target app first (its current look is your before-picture).
2. Add the `--mg-*` tokens (§2) mapped onto the app's existing theme
   variables; add the mesh to `body` (§3). Do not touch markup yet.
3. Float the shell (§4): inset 14px, radius 24px, window shadow, blur.
   Verify all four corners round — including with a zoomed capture.
4. Frost the panels: sidebar/files/main surfaces get the translucent
   fills + panel blur; dividers become hairlines. Apply the alignment
   rhythm: sidebar flush full-height (do not inset it), pill 14px
   margins, 12px row gap, files panel 14px right/bottom air.
5. Replace any flat full-width header bar with the pill header (§5).
   There must be no legacy Windows-style top bar left anywhere.
6. Window buttons: swap text/OS glyphs for the traffic-light PNGs (§5)
   in the same positions/hit areas; hover = group-hover glyph variant.
7. Round the chat/content top corners to the panel radius (20px) with a
   clipped, rounded fade strip; widen and flush the turn rail (§5).
8. Re-skin the composer/input card, menus, popovers, toasts (§5).
   Selection and every accent usage must be gold — search the result for
   any blue accent token and remove it.
9. Restyle cards/pills/controls/from `tokens.css`; keep every behaviour,
   aria label, and focus state the host app had.
10. Dark mode: swap token block + dark mesh (§2–3). Gold stays gold.
11. Scope everything variant-safe (§6.8) if the app ships multiple
    editions; run the host test suite; screenshot **every** screen in
    light and dark; do the corner + alignment audit (§11) and compare
    against `screenshots/` pixel-for-pixel in spirit.

## 8. Platform notes

- **Tauri/WebView**: Chromium WebView2 and WKWebView both honour
  `backdrop-filter` over page backgrounds — the mesh must be *page*
  background (body), not a native window vibrancy, or panels frost over
  the OS window instead. Proven in the packaged Windows installer's
  webview and in browsers.
- **Portals & fixed elements**: `backdrop-filter`/`filter` on an ancestor
  creates a containing block for fixed descendants. Radix-style portals
  mounted at `body` are unaffected; non-portal fixed UI inside a blurred
  surface will anchor to that surface — check menus/toasts per app.
- **Overflow clipping**: the shell's `overflow: hidden` clips anything
  intentionally bleeding past the window edge. Portal UI is the escape
  hatch; verify edge-anchored menus.
- **Traffic-light assets** load from the app root (`/traffic/…`):
  requires `img-src 'self'` in CSP (MuseCodeIcon's Tauri CSP already
  allows it). They only render where the desktop shell draws its own
  caption buttons (frame present); browser/demo/VS-Code hosts never
  reach that code path, so missing assets there are impossible by
  construction — still, keep the CSS circle colours as the button's
  background fallback behind the PNGs' transparency.
- **Performance**: blur is GPU work per panel. Budget: shell + 2 panels +
  composer is the proven set. Scrolling long documents over blurred cards
  is the stress case — measure before widening blur to new surfaces.
- **macOS/Linux builds** follow the same CSS; only installer naming and
  the §4 margin adaptation differ (§6.6, §4 platform note).

## 9. Accessibility floors

- Text tokens meet the host app's contrast bar **against the panel
  tokens** (worst case: `--mg-panel` over the brightest mesh stop).
  `--mg-secondary #55555c` on light panel is the small-text floor; never
  go below it for body copy. Translucent-over-mesh needs a visual pass at
  the worst gradient spots, not just token maths.
- Blur is decoration: no information may exist *only* in the blurred
  layer. Focus rings stay ≥1.5px in the theme accent (§5).
- Traffic-light buttons keep text aria-labels (Minimize/Maximize/Close)
  and 46×48px hit areas regardless of the 14px artwork; the glyph is
  never the only affordance (circle colour + label + position carry it).
- Honour `prefers-reduced-motion` (host app's existing handling) and add
  `prefers-reduced-transparency` support (opaque panel fallbacks) when
  the edition ships — tracked, not yet implemented.
- The enforced-contrast test pattern from MuseCodeIcon (token-level,
  runs in CI) should gain frosted-token cases before release (§6).

## 10. Copy rules

- The edition is **"MuseCodeIcon Frosted Glass"**; short form "Frosted
  Glass". Never "the glass theme" in release copy — it's an edition with
  its own downloads.
- Release announcements lead with the edition, then "same app, same
  features, new light" — both editions, every platform, one version.
- Frosted-Glass-only changes are labelled as such in release notes;
  unlabelled changes ship in both editions.
- Window buttons are "traffic lights" in copy and docs — never describe
  frosted chrome with Windows names (minimize/maximize boxes, caption
  glyphs). Classic may keep its Windows vocabulary.

## 11. Pre-flight checklist (every screen, light and dark)

- [ ] Mesh visible at the window edges; shell silhouette reads clearly.
- [ ] All four shell corners round; no square-cut bottom corners.
- [ ] **Corner audit:** zoom into every interior junction (sidebar↔pill,
      pill↔chat, chat↔files, rail top). No square notch anywhere; chat
      top corners rounded 20px matching the pill/files family.
- [ ] **Alignment audit:** sidebar top = shell top (flush, no added strip);
      pill top 14px below shell top; pill bottom → row line 12px across
      chat, rail top, and files panel top (one shared line); chat inset
      14px both sides (fade-strip edges on the pill's vertical lines,
      sidebar↔chat gap = chat↔files gap); pill right edge = files panel
      right edge (both 14px inside shell).
- [ ] Sidebar/files panels frosted (mesh colours bleed through, text crisp).
- [ ] Header is a floating pill — no flat full-width top bar anywhere.
- [ ] Window buttons are traffic-light PNGs: plain circles at rest,
      glyphs on group hover, dimmed when unfocused, same positions/hit
      areas as classic. No text glyphs in frosted.
- [ ] Gold audit: no blue accent anywhere in frosted light (search the
      built CSS for `#0a84ff`); composer ring, selection, slider,
      switch, and active states all gold.
- [ ] Composer is a glass card; focus ring is the gold accent.
- [ ] Menus/popovers/toasts frosted; nothing clipped by the shell.
- [ ] Text contrast visually clean over the brightest mesh areas.
- [ ] Dark mode is tinted glass, not flat black with a gold trim.
- [ ] Screenshots match `screenshots/` at a glance (§12).

## 12. Screenshots (pixel targets)

| File | Shows |
|---|---|
| `screenshots/thread-light.png` | Thread view, light: flush frosted sidebar, floating pill header aligned to it, chat top corners rounded to match, glass composer, mesh at edges |
| `screenshots/files-light.png` | Split files panel, light: shrunken tree left, highlighted editor right at majority width, frosted panel corners |
| `screenshots/settings-light.png` | Settings, light: cards on frosted shell, Appearance = Light |
| `screenshots/thread-dark.png` | Thread view, dark tinted glass: gold brand kept, mesh subdued, corners aligned |
| `screenshots/effort-gold.png` | Effort popover, light frosted: gold slider range/thumb/switch |
| `screenshots/traffic-lights.png` | Traffic-light artwork sheet: normal circles (top row), hover glyphs (bottom row) |

Known tuning debt: dark glass can still be pushed brighter if it feels
flat on some displays; desktop double-frame (§4) to be settled in the
packaged build; reduced-transparency fallback (§9) owed; macOS native
traffic lights (OS-drawn, overlay windows) sit outside the shell inset —
the in-app slot alignment there is best-effort (§8).

## 13. Extension rules (when this folder doesn't name a value)

Copy the nearest analog — never invent a new number:

- **Radius:** pick from the §4 hierarchy step of the closest existing
  surface (free panels 20px, cards 18px, header-like bars 16px, cutouts
  inside a 24px shell never exceed 20px). Square is never an option.
- **Insets:** only the rhythm values — 14px (shell/pill/panel air) and
  12px (row gap). New docked elements align to an existing line (§4).
- **Opacity/blur:** only the §2 token alphas and the three blur levels.
  A new surface class reuses `--mg-card`, `--mg-sidebar`, or
  `--mg-sunken` rather than a bespoke rgba.
- **Accent:** gold tokens only (§2). State colours come from the host
  (danger/warn/ok), never decorative blue/purple.
- **Icons:** the host's icon set at its standard sizes; window chrome is
  the traffic-light PNGs (§5) — never substitute text glyphs for artwork.
- Then screenshot it beside its nearest analog and compare before
  shipping. If the comparison needs a paragraph to excuse, it's wrong.
