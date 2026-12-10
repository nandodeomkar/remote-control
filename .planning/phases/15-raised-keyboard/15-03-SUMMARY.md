---
phase: 15-raised-keyboard
plan: 03
subsystem: ui
tags: [flutter, keyboard, safety, source-guard, widget-test]
requires:
  - phase: 15-02
provides:
  - "SummonShellController.routeKeyboardMounted + registerKeyboardMount/releaseKeyboardMount"
  - "test/shell/summon_keyboard_test.dart (31 cases), test/hidden_ime_mount_guard_test.dart (5)"
affects: [16, 18]
tech-stack:
  added: []
key-files:
  created:
    - app/remote_control/test/shell/summon_keyboard_test.dart
    - app/remote_control/test/hidden_ime_mount_guard_test.dart
  modified:
    - app/remote_control/lib/shell/summon_scope.dart
    - app/remote_control/lib/shell/summon_bar.dart
    - app/remote_control/lib/keyboard/keyboard_screen.dart
    - app/remote_control/lib/keyboard/keyboard_panel.dart
requirements-completed: [SAFE-01, BAR-03 (D-15-08 relaxation)]
requirements-pending: [D-15-18 hardware checkpoint]
---

# 15-03 — Safety, exclusivity and proof

Suite 1029 → 1073 green, `flutter analyze` clean, `pubspec.yaml`/`pubspec.lock`
byte-unchanged.

## Mutation checks (recorded)

| Mutation | Cases that went red |
|---|---|
| SC3-mut: `PageController()` + post-frame `jumpToPage` | "Numpad on frame ONE", CR-1 Arrows frame one |
| CR-1: `TooltipVisibility(visible: true)` | every raised-keyboard case (frame-one crash), incl. both CR-1 cases |
| Seam: drop `_resources.surfaceDismissed()` | all four SAFE-01 routes, the K-P3 interleave, E7 purge, D-15-16, SC2 re-summon |
| F5: `removeBottom: false` | F5 case, SC1 devices A and B |

## Deviations

1. **Only route keyboards (full screen, expanded panel) count in the depth counter.** The
   summon field itself is not a "route keyboard"; counting it would block its own icon.
2. **BAR-03 predicate reading.** The icon is blocked when
   `raised != keyboard && (routeKeyboardMounted || localTextFieldHasFocus)`. D-15-08 relaxes
   the gate for dismissing only; a trackpad→keyboard swap is still gated.
3. **D-15-08 and D-15-19 cases live in `summon_keyboard_test.dart`** rather than extending
   `summon_bar_focus_gate_test.dart` / `summon_motion_test.dart`, so the phase's claims sit
   in one suite. Those two suites are untouched and green.
4. **CR-3 device-D case captures layout reports through `FlutterError.onError`.**
   `takeException` collapses two or more errors into one opaque "Multiple exceptions" error,
   and device D raises the chip-row overflow alongside the pad's. Type/Numpad: zero vertical
   overflow. Arrows/Fn: 11px, asserted ≤16 (accepted, Option 1).
5. **A locked chip overflows its cell even at 411dp under the test font** (lock glyph beside
   the label). Drained in the lock helper with the same narrow right-edge rule.

## Pending: D-15-18 hardware checkpoint (blocking for phase close)

On the owner's phone, release build:
1. Does the 183dp dead band above the Type extras row read as intentional or broken?
2. Does summon read as one motion with the IME and the surface on two clocks?
3. Is 263dp of pad (432 total) enough for real Numpad/Fn use?

Each is a one-constant or one-decision reversal. Record answers in `15-UAT-RECORD.md`.
