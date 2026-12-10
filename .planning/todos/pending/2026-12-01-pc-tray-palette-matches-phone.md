---
created: 2026-12-01T15:30:55Z
title: PC tray windows still use Tailwind blue-grey and a #38BDF8 accent
area: server
files:
  - server/server-windows/src/shell/style.rs:35
---

## Problem

The egui tray windows (pair window, flyout, settings) define their own palette in `style.rs`: Tailwind gray-500 `#6B7280` (MUTED_2), blue-grey surfaces (`#0E0F12`, `#16181D`, `#2A2D34` …) and Tailwind sky-400 `#38BDF8` as ACCENT. Since 1.8.0 the phone is true-neutral, so the two halves of the product now look less alike than before.

## Solution sketch

Align `style.rs` with the palette the redesign settles on (`.planning/sketches/2026-12-01-m3e-redesign/README.md` — Signal: true neutrals + `#FF7A1A`), once the phone's final tokens are decided, so the PC changes once.
