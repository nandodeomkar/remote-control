---
created: 2026-12-01T15:30:55Z
title: QR pairing does not work for the owner — narrow it to one of three causes
area: app+server
files:
  - server/server-windows/src/shell/pair_window.rs:285
  - server/server-windows/src/shell/style.rs:391
  - app/remote_control/lib/net/connection_service.dart:456
  - app/remote_control/lib/net/pair_qr.dart:63
---

## Problem

Owner report (2026-12-01): "The qr code pairing does not work." Diagnosed from code only (no phone attached), so these are ranked suspects, not a confirmed cause.

1. **QR too small to decode.** `qr_box` draws the code in a 132px tile with an 8px quiet zone; the `rc://pair?host=…&port=…&pin=…` payload needs a 29×29 or 33×33 grid, so 3–4 px per module — marginal for a phone camera off a glossy screen.
2. **Wrong address in the code.** `style::local_ip()` takes the adapter that routes to 8.8.8.8 (`connect("8.8.8.8:80")`). With a VPN (Tailscale/WireGuard) that is the VPN address; with no internet route it returns None.
3. **The phone refuses to dial it.** `isPrivateLanAddress` allows only 10/8, 172.16/12, 192.168/16 and 169.254/16. Tailscale and many guest/public WiFis use 100.64/10 (CGNAT): the scan parses, then the dial is refused in code.

A parse failure is silent (`parsePairQr` returns null and the scanner keeps scanning). Whether a refused dial is surfaced on the scan path was not checked.

## 30-second test (owner, needs phone + PC)

Open the pair window and compare the IP printed next to the device name with the phone's WiFi IP (first three numbers). Mismatch → cause 2 or 3. Match → render the same `rc://pair?…` string large in any QR generator and scan that; if it works → cause 1.

## Solution sketch

Bigger QR (at least 6 px per module, DPI-aware), enumerate adapters and prefer the one on the phone's subnet (or encode several hosts), show a visible error for an unparseable code and for a refused host, and decide whether 100.64/10 should be allowed.
