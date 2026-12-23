# Design reference provenance

Copied 2026-12-23 from the author's own MuseCodeIcon app for use as the normative
design reference for WhatsApp Wireless Backup (`guide/UX-DESIGN.md` §1.1).

Source: `C:\dev\appbuilddev\musecligui\muse-cli-gui-desktop\` (git HEAD `6a9885a`)

| File here | Source | License / note |
|---|---|---|
| `tokens.css` | `theme-design/tokens.css` | Header: token values proven in MuseCodeIcon; patterns adapted from netmonitor `theme-design/tokens.css` (GPL-3.0-or-later). This app is GPL-3.0 — compatible. Built to be copied into projects (`--mg-` prefix). |
| `DESIGN-SYSTEM.md` | `theme-design/DESIGN-SYSTEM.md` | Author's MuseCodeIcon design instruction set (GPL-3.0 repo). |
| `theme-web-reference.css` | `apps/web/src/theme.css` | Proven light/dark oklch tokens + WCAG contrast measurements (React/Tailwind form — reference values only, not imported as-is). |
| `traffic/*.png` (6) | `apps/web/public/traffic/` | 84 px renders of CC0 SVGs (`lwouis/macos-traffic-light-buttons-as-SVG`, via ImageMagick per DESIGN-SYSTEM §5). |
