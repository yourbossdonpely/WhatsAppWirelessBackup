# ADB setup guide — connecting your Android phone

The app uses **ADB** (Android Debug Bridge) — bundled in the installer, nothing else
to install. **Wireless (Wi‑Fi) is preferred**; wired USB works identically.

Before you start: phone **plugged into power**, **screen on/unlocked**, on the **same
Wi‑Fi network** as this computer (5 GHz if you have a choice), WhatsApp closed while
the message databases copy (so they snapshot cleanly).

## Option A — Wireless pairing (recommended, no cable)

On the phone (Android 11+):

1. Open **Settings → About phone → tap “Build number” 7 times** (only if
   **Developer options** isn't listed yet) → back → **Developer options**.
2. Turn on **Wireless debugging**.
3. Tap **Pair device with pairing code**. The phone shows an IP address + port and a
   6-digit code (valid ~a few minutes — if it expires, just reopen this screen).
4. In the app: choose **Wireless**, enter that IP:port and code, tap **Pair & connect**.
   (Under the hood: `adb pair <ip:port> <code>` then `adb connect <ip:port>`.)
5. On the phone's Wireless debugging main screen, note its current
   **IP address and port** if the app asks you to connect manually;
   the app normally discovers the connection itself via mDNS (`_adb-tls-connect._tcp`).

Developer option worth setting during long backups: **Developer options → Stay awake**
(keep screen on while charging) — every observed mid-backup drop coincided with the
phone sleeping, changing IP, or leaving Wi‑Fi. The app's retry wait (up to 10 min per
attempt) rides through temporary disappearances and re-detects the phone under
whatever address/serial form it rejoins with — you don't need to redo pairing unless
you reset keys or the laptop changes.

## Option B — Wired USB

1. USB-C cable phone → computer. On the phone: **Developer options → USB debugging ON**.
2. If a prompt appears (“Allow USB debugging?”), tap **Allow** (trust dialog).
3. In the app choose **Wired** — the phone appears in the device list; pick it if
   more than one device is shown.

Wired is the most stable/fastest transport (no Wi‑Fi drops); wireless is the most
convenient. The backup state [state.json] is identical either way — you can even
switch transports between syncs.

## Picking the right device

If two phones/devices are listed, the app shows model names — pick your
**Galaxy S25 Ultra / SM-S938B-class** device (the one with WhatsApp on it).
The engine always addresses the phone by its **current serial**
(`adb devices -l` first column — it changes form between `adb-…-…._adb-tls-connect._tcp`
and `<ip>:<port>` across reconnects; the app re-detects it every attempt for you).

## Troubleshooting

| Symptom | Fix |
|---|---|
| Phone not listed at all | Wireless debugging ON? Same Wi‑Fi? Phone awake/unlocked? Reopen the Wireless debugging screen (wakes advertisement), then Retry in the app. |
| `unauthorized` | Look at the phone — tap **Allow** on the RSA prompt. |
| Pairing code expired / wrong code | Reopen *Pair device with pairing code* on the phone for a fresh code, retry quickly. |
| Connection drops mid-backup (“device offline/not found”) | Normal on Wi‑Fi sleep/IP change: keep phone plugged + screen on + still nearby. The app waits and resumes automatically; completed files are kept. If it stays gone >10 min, check the phone screen/Wi‑Fi and press Retry/Sync again. |
| Very slow sync | Use 5 GHz Wi‑Fi close to the router, wired USB, or phone hotspot close to the PC. Small-file folders (voice notes) are creation-bound on any transport — that's expected (see guide/SYNC-MODE.md timing notes). |
| Two devices listed | Pick by model name in the app; never guess — backups/syncs always use the selected serial. |
