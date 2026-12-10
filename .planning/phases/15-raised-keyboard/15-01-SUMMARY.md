---
phase: 15-raised-keyboard
plan: 01
subsystem: ui
tags: [flutter, keyboard, extraction, widget-test]
requires:
  - phase: 08-keyboard (shipped KeyboardScreen + KeyboardPanel)
provides:
  - "KeyboardDeck — the one composition of chip row + four-pad PageView + tab bar, with optional imeSlot and padHeight (null = flexible)"
  - "kKeyboardChipRowHeight (64) and kKeyboardTabBarHeight (56) as public named consts"
  - "CR-2: icon-only KeyCaps carry semanticLabel = tooltip"
affects: [15-02, 15-03, 18-chip-row]
tech-stack:
  added: []
key-files:
  created:
    - app/remote_control/lib/keyboard/keyboard_deck.dart
    - app/remote_control/test/keyboard/keyboard_deck_test.dart
  modified:
    - app/remote_control/lib/keyboard/key_pads.dart
    - app/remote_control/lib/keyboard/key_rows.dart
    - app/remote_control/lib/keyboard/keyboard_screen.dart
    - app/remote_control/lib/keyboard/keyboard_panel.dart
requirements-completed: [SURF-02 (deck half)]
---

# 15-01 — Shared KeyboardDeck

The full Keyboard screen and the docked panel now mount one `KeyboardDeck` instead of
composing the deck by hand twice. The frozen suites (`keyboard_panel_test.dart` 24,
`keyboard_screen_test.dart` 10) pass unchanged.

## SC5 mutation checks (recorded)

| Mutation | Caught by |
|---|---|
| M1 drop `FnPad` from the deck's PageView | panel: "each pad gets its sizing-contract height…"; screen: "persistent chrome: chip row + tab bar render on every pad…" |
| M2 chips always `enabled: true` | panel: "gated panel renders chips and caps muted and inert" |
| M3 drop the `showHint` plumbing | panel: "expanded panel renders the SAME four-pad deck as the full-screen keyboard…" |
| CR-2 remove `semanticLabel` | keyboard_deck_test: CR-2 semantics case |

## Deviations

- **CR-2 implemented (recommended option).** 15-UI-SPEC marks it owner-declinable. It is a
  one-line, layout-neutral edit in shared `key_rows.dart`; reverting it would leave eight
  icon-only caps with no accessible name on the raised surface. Surfaced in the PR.
- **No `dart format` run over touched files.** The repo is in the pre-tall style; the
  current formatter reflows untouched code. Edits were hand-formatted to match.
