---
created: 2026-12-01T15:30:55Z
title: ~45 doc comments still quote the retired blue-tinted hexes
area: app
files:
  - app/remote_control/lib
---

## Problem

Quick 261201-mue changed every palette value but deliberately left `///` prose alone in screen files it did not otherwise edit (hub, media, settings, power, presenter, clipboard, browser, mouse_buttons, trackpad_screen, …): ~45 mentions of `#0E0F12`, `#16181D`, `#2A2D34`, `#6B7280`, `#E6E8EB`. The code is correct (the guard test proves it); the comments mislead readers and planners.

## Solution sketch

Sweep them as part of the redesign implementation, which rewrites these screens anyway — or in a docs-only quick task if the redesign slips.
