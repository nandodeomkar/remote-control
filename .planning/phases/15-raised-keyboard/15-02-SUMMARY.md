---
phase: 15-raised-keyboard
plan: 02
subsystem: ui
tags: [flutter, riverpod, keyboard, summon-shell, ime]
requires:
  - phase: 15-01
  - phase: 14-raised-trackpad (single-slot dismiss seam, TooltipVisibility precedent)
provides:
  - "SummonKeyboardHost / SummonKeyboardScope / SummonKeyboardImeField / SummonKeyboard (lib/keyboard/summon_keyboard.dart)"
  - "kSummonPadPrefsKey 'keyboard.summonPad', summonPadStoreProvider, summonPadProvider"
  - "Harness: CountingPrefsKv, SlowPrefsKv, overrides passthrough, drainChipRowOverflow"
affects: [15-03, 16, 18]
tech-stack:
  added: []
  patterns:
    - "Persistent host at shell scope + transient mount in the surface: state survives the content's unmount"
    - "First-frame restore via PageController(initialPage:) from a value hoisted at app start"
key-files:
  created:
    - app/remote_control/lib/keyboard/summon_keyboard.dart
  modified:
    - app/remote_control/lib/shell/summon_shell.dart
    - app/remote_control/lib/shell/summon_surface.dart
    - app/remote_control/lib/shell/summon_scope.dart
    - app/remote_control/lib/keyboard/key_rows.dart
    - app/remote_control/lib/keyboard/keyboard_input_controller.dart
    - app/remote_control/test/shell/summon_test_harness.dart
    - app/remote_control/test/shell/summon_shell_test.dart
    - app/remote_control/test/shell/summon_geometry_test.dart
    - app/remote_control/test/keyboard/key_pads_store_test.dart
requirements-completed: [SURF-02, SURF-03, SURF-04]
---

# 15-02 — The raised keyboard mounts

The keyboard icon now raises a working keyboard. State (input controller, IME focus node,
hidden field, landing pad) lives in `SummonKeyboardHost` at shell scope for the whole
session; only the deck content unmounts on lower, exactly like the trackpad.

## Deviations

1. **The prefs hoist lives in the host, not `main.dart`.** `ref.listenManual(summonPadProvider,
   fireImmediately: true)` in the host's `initState` reads the store at app start without
   touching `main.dart`. `onError` is a no-op so suites that mount the shell without a
   `SharedPreferencesAsync` platform keep passing (T-10-04 precedent).
2. **`Overlay.wrap` around the hidden field (new finding).** Shell slot 3 sits above the
   Navigator, so the first time the summon field took focus `EditableText` threw "No Overlay
   widget found" (26 failures). `Overlay.wrap` gives it a private overlay; no visual change.
3. **Unfocus is deferred to a microtask on dismiss** and skipped if focus has already moved.
   A synchronous `unfocus()` re-points pending focus and could clobber a route keyboard that
   is arriving in the same frame (D-15-16).
4. **E7 purge bumps `imeResetTick` beside `controller.dismissed()`** in the raised mount's
   handler rather than inside `dismissed()`, keeping the docked panel's behaviour identical.
   The doc comment that said "deliberately does NOT fire imeResetTick" is updated.
5. **`drainChipRowOverflow`** — on 360dp devices the chip row's `Shift` label overflows by
   ~7px horizontally under the widget-test font. This is the shared chip geometry
   (CHIP-01/02, Phase 18) and already drained the same way in the trackpad suite. Narrow:
   only right-edge overflows are drained.
6. **The D-13-08 "keyboard surface is EMPTY" test was falsified by design** and replaced by
   its populated successor, not deleted.
