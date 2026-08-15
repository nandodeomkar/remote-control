# Phase 14: Raised Trackpad - Discussion Log

> **Audit trail only.** Do not use as input to planning, research, or execution agents.
> Decisions are captured in CONTEXT.md — this log preserves the alternatives considered.

**Date:** 2026-08-15
**Phase:** 14-Raised Trackpad
**Areas discussed:** Chrome in the 231dp box, Drag-lock signal, Handle behaviour, Unmount timing

---

## Chrome in the 231dp box

### Q1 — Does the L/M/R mouse-button row ride the raised trackpad surface?

| Option | Description | Selected |
|--------|-------------|----------|
| Yes — include it (Recommended) | SC1 requires left/middle/right click parity, and middle click has NO gesture — it exists only on this bar. The retiring bubble window carried it at 56dp. Cost: pad drops 231 → ~175dp unless the surface grows | ✓ |
| No — pad only | Keeps the full hardware-judged 231dp. Left = tap, right = two-finger tap, drag/scroll gesture-native. Middle click unavailable; SC1 would need amending | |
| Yes, but slimmer | Bar at ~48dp, leaving ~183dp of pad. Keeps middle click but makes it a third button-bar size in the app | |

**User's choice:** Yes — include it
**Notes:** The decisive fact surfaced during analysis was that `gesture_classifier.dart:85-87` gives left click (tap) and right click (two-finger tap) natively, but nothing gives middle click.

### Q2 — Including the bar shrinks the pad to ~175dp. How should the height respond?

| Option | Description | Selected |
|--------|-------------|----------|
| Grow to 336dp (Recommended) | 280 + 56 keeps the pad at exactly the 231dp judged on hardware. On the 4dp grid, ~2dp under the retiring bubble card's 338dp with the same internal split. Cost: 280 stops meaning "standard Android IME height" (D-13-14) and a UAT-closed constant reopens | ✓ |
| Keep 280 — accept ~175dp of pad | Nothing reopens; surface stays IME-height. Cost: 175dp is 25% behind the bubble window's 234dp, and the owner's "not a downgrade" verdict was given for 231 | |
| Ship 280, tune at this phase's UAT | Treat the height as the declared design choice it already is; judge the populated surface on hardware. Cost: central geometry stays open until the last plan | |

**User's choice:** Grow to 336dp
**Notes:** 231dp is the only hardware-validated figure in the geometry; spending it on chrome would silently invalidate the fact Phase 14 was told to inherit.

### Q3 — Which of the full screen's floating affordances come along?

| Option | Description | Selected |
|--------|-------------|----------|
| Neither (Recommended) | Pad + L/M/R bar + handle only. The full Trackpad screen stays the one with knobs — the distinction RET-03 was confirmed on. The keyboard toggle is redundant (bar icon swaps in place); sensitivity is a shared provider | ✓ |
| Tune only | Pointer speed reachable inline. Cost: opens a modal route over the shell, and puts a 48dp button over a pad that just shrank | |
| Tune + an open-full shortcut | Mirrors the retiring window's ⤢ button. Cost: two floating buttons over a 231dp pad, and a second route into a screen the hub tile already opens | |

**User's choice:** Neither
**Notes:** The ⤢ escalate shortcut was recorded as a deferred idea rather than dropped.

### Q4 — What does the raised trackpad show when the session isn't connected?

| Option | Description | Selected |
|--------|-------------|----------|
| Only what TrackpadCore already does (Recommended) | Hint text flips to the not-connected string; L/M/R bar mutes via `enabled: authed`. The screen underneath keeps its own chip and banner visible, and the bar's icons already mute (D-13-13) | ✓ |
| Add a reconnecting banner with Retry | Retry without dismissing. Cost: the shell already owns a banner slot and the screen underneath may show its own — up to three banner-shaped things | |
| Add a compact connection chip | State legible without looking past the surface. Cost: `ConnectionHeaderChip` polls on a 500ms timer; a second one doubles that cadence for no new information | |

**User's choice:** Only what TrackpadCore already does

---

## Drag-lock signal

### Q1 — How does the raised surface show drag-lock is engaged?

| Option | Description | Selected |
|--------|-------------|----------|
| Inline pill in the handle band (Recommended) | The `FloatingTrackpadWindow` pattern verbatim — compact accent-bordered pill in the chrome row on the core's existing notifier, a localised rebuild the pad never sees. Cost: the band already centres the 48×48 handle target | ✓ |
| Overlay pill on the pad | The full Trackpad screen's treatment — top-centre, `IgnorePointer`, `AnimatedOpacity`. Cost: floats over a pad that just lost 25% of its area | |
| Nothing — rely on the dismiss flush | SAFE-02 releases the button regardless. Cost: the owner is looking at the laptop, so an accidental lock is invisible; both existing mounts chose to show it | |

**User's choice:** Inline pill in the handle band

### Q2 — Where does the pill go, and may the handle move when it appears?

| Option | Description | Selected |
|--------|-------------|----------|
| Right dead width, handle fixed (Recommended) | Handle's rect byte-identical in both states, pinnable with the Rect-equality assertion 13-UI-SPEC already uses. Nothing on a dismiss affordance shifts under the thumb | ✓ |
| Left dead width, handle fixed | Same guarantee mirrored — the side the retiring window put its grip on | |
| Centred, handle steps aside | Pill gets the visual weight of the centre. Cost: the handle's rect changes exactly when the user is most likely to reach for it | |

**User's choice:** Right dead width, handle fixed

### Q3 — Which label does the pill carry, and is it tappable?

| Option | Description | Selected |
|--------|-------------|----------|
| "Drag locked", inert (Recommended) | The window's compact string in an `IgnorePointer`, as both existing mounts already do. Fits the half-band at 360dp without a FittedBox shrink. A tappable target ~40dp from the dismiss handle is a mis-tap that lowers the surface mid-drag | ✓ |
| "Drag locked — tap to drop", inert | The full screen's string, identical across all three mounts. Cost: needs ~150dp at 12/400, so `FittedBox(scaleDown)` shrinks it exactly where legibility is tightest | |
| "Drag locked", tappable to release | Release without finding the pad. Cost: a live target inside the dismiss band, in a phase whose safety story is that nothing near the pad accidentally fires | |

**User's choice:** "Drag locked", inert

---

## Handle behaviour

### Q1 — What gestures does the 48dp band accept?

| Option | Description | Selected |
|--------|-------------|----------|
| Tap only (Recommended) | One `GestureDetector`, spatial sibling of the pad's `Listener`. Nothing enters the gesture arena that could contest a pointer stream. The only variant an accessibility service drives natively — SUM-05's actual requirement | ✓ |
| Tap + downward drag on the band | The familiar sheet gesture, scoped to the band. Cost: a vertical recognizer 48dp above a raw pointer surface, plus follow-the-finger motion work in a phase with no research budget | |
| Tap + downward fling only | Cheaper than a tracked drag — a velocity threshold, no animation. Cost: still a second recognizer, and no feedback until it completes | |

**User's choice:** Tap only

### Q2 — How big is the tap target inside the band?

| Option | Description | Selected |
|--------|-------------|----------|
| The centred 48×48 box only (Recommended) | What 13-UI-SPEC reserved and Phase 13 shipped — attach to the box that exists, change no geometry. Dead width stays inert, and the right half stays free for the pill | ✓ |
| The whole 48dp band | Far larger target. Cost: the band sits directly above the pad, so reaching for the top of a 231dp pad lands on a dismiss — SUM-06's failure mode through the front door | |

**User's choice:** The centred 48×48 box only

### Q3 — What semantics does the handle expose?

| Option | Description | Selected |
|--------|-------------|----------|
| Button + tap action (Recommended) | `Semantics(button: true, label: 'Dismiss')` — TalkBack announces "Dismiss, button", double-tap fires. Most discoverable on a linear sweep; SC4 becomes a direct `SemanticsAction.tap` assertion | ✓ |
| Button + tap, plus a dismiss action | Also exposes `SemanticsAction.dismiss` for TalkBack's gesture menu. Cost: a second action to keep in sync for a surface that already has three dismiss routes | |
| Dismiss action only | Semantically most precise. Cost: a menu action rather than a double-tap — meaningfully less discoverable | |

**User's choice:** Button + tap action

### Q4 — Where is SUM-06 (30 throws / 30 scrolls, zero dismissals) proved?

| Option | Description | Selected |
|--------|-------------|----------|
| Widget test, verbatim 30× (Recommended) | Synthetic pointer streams asserting `raised.value` unchanged per iteration. Runs every commit; catches a future ancestor `GestureDetector`, which UAT would only catch by luck | ✓ |
| Widget test + a hardware UAT item | Suite proves the arena, UAT asks the owner to throw hard repeatedly. Cost: one more UAT item in a phase that already has a geometry item after the 336dp change | |
| Hardware UAT only | Judge a real-device gesture-arena behaviour on the device. Cost: nothing pins it afterwards | |

**User's choice:** Widget test, verbatim 30×

---

## Unmount timing

### Q1 — At which moment does the trackpad content leave the tree on a lower?

| Option | Description | Selected |
|--------|-------------|----------|
| At animation end (Recommended) | Unmount off the shell's existing `_onRaiseStatus` dismissed-status listener. The user sees the real surface slide away. Cost: keep-awake and the socket subscription live 150ms longer | ✓ |
| At gesture time | Hold releases the instant the user asks. Cost: an empty Phase-13 slab slides down on every single dismiss — the most frequent gesture in the app | |
| At gesture time, with a frozen snapshot | Unmount immediately, paint a cached image through the lower. Cost: a `RepaintBoundary.toImage` round-trip per dismiss — a `saveLayer`-class cost on the exact gesture MOT-02 will measure | |

**User's choice:** At animation end

### Q2 — Does SAFE-02 still get an explicit seam, given `dispose()` would cover it?

| Option | Description | Selected |
|--------|-------------|----------|
| Explicit seam, idempotent, dispose keeps its flush (Recommended) | `onSurfaceDismissed` → `TrackpadCoreState.dismissed()`, sharing one guarded flush with `dispose()`. Releases at gesture time, and SAFE-02 stops being an emergent property of unmount policy | ✓ |
| Rely on dispose() alone | Genuinely free given unmount-at-animation-end; fires on the swap edge too. Cost: no code mentions SAFE-02, and a later unification with Phase 15's stay-mounted keyboard silently welds the left button | |

**User's choice:** Explicit seam, idempotent, dispose keeps its flush

### Q3 — On a swap, when does the trackpad content leave the box?

| Option | Description | Selected |
|--------|-------------|----------|
| At swap start (Recommended) | Matches what the shell already renders (`kind: rendered` flips on the raise record; only the height lerps). The seam fires at the same instant, so nothing is held during the 200ms. Cost: incoming content renders in a still-resizing box | ✓ |
| At swap end | Neither surface is seen in a wrong-sized box. Cost: 200ms staring at a trackpad after tapping keyboard, plus a third kind variable in the one place 13-03 kept to one motion | |

**User's choice:** At swap start

### Q4 — Two live `TrackpadCore`s (raised over the full Trackpad screen), until Phase 17 makes the icon inert

| Option | Description | Selected |
|--------|-------------|----------|
| Allow it, nothing special (Recommended) | Keep-awake is ref-counted and each core owns its own classifier and driver, so neither flush can release a button the other holds. Phase 17 removes the case; anything built here would be deleted | ✓ |
| Make the trackpad icon inert on that screen now | Pull Phase 17's "you are here" forward for one icon. Cost: Phase 17 warns the obvious version is wrong three ways and wants it designed deliberately | |
| Guard so only one core is live | Suppress one while both would be mounted. Cost: a mount-order dependency invented for a temporary, provably harmless state | |

**User's choice:** Allow it, nothing special

---

## Claude's Discretion

- Dot-grid tile size on the 231dp pad — `kTrackpadDotTileWindow` (22px) vs `kTrackpadDotTileFull` (24px)
- The exact composition of the 30× SUM-06 test (one test with two loops vs two tests)
- How the shell reaches `TrackpadCoreState` to call `dismissed()` (`GlobalKey` vs registration callback)
- Whether the drag-lock pill fades in or appears instantly — the two existing mounts differ

## Deferred Ideas

- A generic source guard that every screen-level `Scaffold` body sits inside a `SafeArea` — left for Phase 15; whoever takes it must read the corrected preamble in `13-summon-shell-bar/deferred-items.md` first
- An "open full screen" (⤢) shortcut on the raised surface, as the retiring `FloatingTrackpadWindow` had
- A tappable drag-lock pill that releases the lock
- A `SemanticsAction.dismiss` alongside the button tap action
- Deleting either hub tile (HUBF-01) — explicitly deferred beyond v1.1
