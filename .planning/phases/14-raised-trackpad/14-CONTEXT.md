# Phase 14: Raised Trackpad - Context

**Gathered:** 2026-08-15
**Status:** Ready for planning

<domain>
## Phase Boundary

Fill the raised surface — whose host, geometry, motion and dismiss vocabulary
Phase 13 already settled — with the **real trackpad**, wire the already-rendered
48dp handle band as a working dismiss route, and make dismiss safe: nothing left
welded on the PC, nothing left holding the screen awake.

Covers SURF-01, SUM-05, SUM-06, SAFE-02, RET-03.

**Not this phase:** keyboard content (Phase 15), bubble/window deletion (Phase
16), hub tile order and the bar's "you are here" identity (Phase 17), the chip
row and the measured 20-cycle motion trace (Phase 18).

**RET-03 is already satisfied and must NOT be re-derived** — see D-14-00.

</domain>

<decisions>
## Implementation Decisions

Decisions D-14-01..D-14-12 are **new** to this discussion. D-14-00 is an
inherited verdict, repeated because the roadmap warned it would be assumed.
Everything under "Already Locked Upstream" was settled before this discussion
and is repeated only so a planner does not re-open it.

### The inherited verdict

- **D-14-00: RET-03 is SATISFIED on hardware. Do not re-derive it, and do not
  write a plan task that re-asks it.** Plan 13-10's UAT put the raised surface
  on the owner's real device (v1.7.0 release build, 576x1280) and recorded two
  separate answers: the raised trackpad reads as **better** than the
  `FloatingTrackpadWindow` it replaces (the 3dp deficit "does not read as a
  downgrade"), and the full Trackpad screen **remains clearly the larger, more
  precise surface** — which is RET-03, and which is also Phase 17's
  justification for RET-02. Source:
  `.planning/phases/13-summon-shell-bar/13-UAT-RECORD.md:84-123`. Phase 14
  *inherits* this; its own UAT judges the newly-populated surface, not the
  question RET-03 asks. — **Reversibility:** reversible — but re-opening it
  costs a hardware session and would strand Phase 17.

### Chrome inside the surface

- **D-14-01: The L/M/R `MouseButtonsBar` rides the raised surface**, at the
  56dp height the retiring `FloatingTrackpadWindow` used (`height: 56`, not the
  full screen's default 64). Two reasons, and the first is decisive: **middle
  click has no gesture anywhere in the app** — left click is a tap and right
  click is a two-finger tap (`gesture_classifier.dart:85-87`), but middle click
  exists *only* on this bar, so omitting it makes SC1's "left/middle/right click
  behave exactly as they do on the full Trackpad screen" unsatisfiable. Second,
  the affordance being retired carried it too. The bar is gated
  `enabled: authed` — muted, not red — exactly as both existing mounts do it.

- **D-14-02: `kSummonTrackpadHeight` grows 280 → 336.** Supersedes the `280`
  literal in `summon_geometry.dart:130` and the `280 / 231` row in
  `13-UI-SPEC.md:278`. The surface splits as **48 handle band + 1px rule + 231
  pad + 56 button bar**, which preserves the **231dp of pad the owner judged on
  hardware** in 13-10. This is the whole point: 231dp is the only
  hardware-validated number in the geometry, and spending 56 of it on chrome
  would silently invalidate the one fact Phase 14 was told to inherit. 336 is on
  the 4dp grid and lands 2dp under the retiring bubble card's 338dp total, with
  the same internal split. **`kSummonTrackpadHeight` stops meaning "standard
  Android IME height"** (D-13-14's stated rationale) and now means "the pad the
  owner approved, plus its chrome" — update the doc comment to say so, or the
  next reader will shrink it back. — **Reversibility:** reversible — one named
  constant, but see D-14-11 for the test and doc fallout it drags along.

- **D-14-03: Neither floating affordance comes along.** No pointer-speed (tune)
  button, no keyboard-panel toggle. The raised surface is the quick-access pad;
  the full Trackpad screen stays the one with knobs — which is precisely the
  distinction RET-03 was confirmed on. The keyboard toggle would be redundant
  anyway: the bar's keyboard icon is one tap away and swaps in place (D-13-10).
  Sensitivity is a shared provider, so tuning it on the full screen applies here.

- **D-14-04: The raised surface adds no connection chrome.** No
  `ConnectionHeaderChip`, no `ReconnectingBannerSlot`. Its disconnected state is
  exactly what `TrackpadCore` already renders — the centred hint text flips to
  `kTrackpadHintNotConnected` and the button bar mutes via `enabled: authed`.
  The surface covers only the bottom ~336dp, so the screen underneath keeps its
  own chip and banner visible (nothing beneath reflows — SUM-02), the shell owns
  a top-anchored banner slot already, and the bar's own icons mute (D-13-13).
  Anything added here is a third banner-shaped thing on one screen, and a second
  `ConnectionHeaderChip` would double its 500ms poll cadence for no new
  information.

### The drag-lock signal

- **D-14-05: An inline "Drag locked" pill in the handle band's RIGHT dead
  width** — the `FloatingTrackpadWindow` `_header()` pattern
  (`floating_trackpad_window.dart:258-272`), not the full screen's top-centre
  overlay. It rides the same `ValueNotifier<bool>` `TrackpadCore` already drives
  via `onDragLockChanged`, so the rebuild is localised and the pad never sees it.
  This matters because SAFE-02 exists *because* "lock, then dismiss" is the
  normal way a long drag ends — and the owner is looking at the laptop, so an
  accidental lock is invisible without an indicator.

- **D-14-06: The handle's rect is identical in both states.** The pill occupies
  dead width; it never displaces or resizes the 48x48 target. Pin it with the
  `Rect`-equality assertion `13-UI-SPEC.md:217` already establishes for the
  bar's four states. Nothing on a dismiss affordance may shift under the thumb —
  the failure mode is reaching for the handle mid-drag and hitting something
  else.

- **D-14-07: Label is the compact `"Drag locked"`, and the pill is inert**
  (`IgnorePointer`, as both existing mounts already are). The full screen's
  longer `"Drag locked — tap to drop"` needs ~150dp at 12/400 and would need a
  `FittedBox(scaleDown)` in the half-band at 360dp — shrinking the label exactly
  where legibility is tightest. Inert is load-bearing here specifically: a
  tappable target ~40dp from the dismiss handle is a mis-tap that lowers the
  surface mid-drag.

### The handle (SUM-05 / SUM-06)

- **D-14-08: Tap only.** One `GestureDetector` with `onTap`, attached as a
  **spatial sibling** of the pad's `Listener`, never an ancestor — the
  `floating_trackpad_window.dart:245-257` rule verbatim. No drag, no fling: a
  second recognizer 48dp above a raw pointer surface is the exact risk SUM-06
  exists to retire, and a tracked drag would need follow-the-finger motion work
  in a phase with no research budget. This is also the only variant an
  accessibility service drives natively, which is SUM-05's literal requirement.

- **D-14-09: The tap target stays the centred 48x48 box Phase 13 shipped** —
  `summon_handle.dart:66-77`. Phase 14 attaches behaviour to the box that
  already exists and changes no geometry (D-13-07's whole purpose). The band's
  dead width stays inert, so a thumb landing near the surface's top edge does
  nothing rather than dismissing — the band sits directly above a pad that is
  now 231dp, and a full-width tap band would be SUM-06's failure mode arriving
  through the front door instead of the gesture arena.

- **D-14-10: Semantics is `button: true` + a tap action**, keeping the existing
  `kSummonHandleLabel = 'Dismiss'`. TalkBack announces "Dismiss, button" and a
  double-tap fires it — the most discoverable form on a linear sweep, and SC4
  becomes a direct falsifiable read (`SemanticsAction.tap` present on the node).
  A `SemanticsAction.dismiss`-only variant was considered and rejected as a menu
  action rather than a double-tap.

- **D-14-11: SUM-06 is proved by a verbatim 30x widget test**, not by UAT. Drive
  30 synthetic full-height downward one-finger pointer streams across the pad
  and 30 two-finger downward equivalents, asserting the shell's `raised.value`
  is unchanged after each. It runs on every commit and it is the guard against a
  *future* ancestor recognizer — which a hardware pass cannot provide, because
  the UAT signature disappears the moment it is signed off. Carry SUM-06's
  falsifiable form into the test name and the header contract block.

### Unmount, dismiss and the swap edge

- **D-14-12: The trackpad content unmounts at ANIMATION END on a lower**, off
  the shell's existing `_onRaiseStatus` listener (the same place `_rendered` is
  already cleared, `summon_shell.dart:286-290`). The user watches the real
  surface slide away rather than a bare Phase-13 slab, which would otherwise be
  visible on every single dismiss — the most frequent gesture in the app. The
  cost is 150ms more of the keep-awake hold and the socket subscription: 150ms,
  not the battery bug the unmount policy exists to prevent.

- **D-14-13: On a SWAP the content flips at swap START.** This is already what
  the shell renders — `SummonSurface(kind: rendered, height: slab)` at
  `summon_shell.dart:493` takes the new kind the moment the raise record
  changes, while only the height lerps. The incoming surface renders inside a
  still-resizing box for 200ms, which is the accepted cost of D-13-10's one
  motion. A swap-end flip would need a third kind variable beside
  `_fromKind`/`_toKind`, in the one place 13-03 worked hardest to keep to one
  motion.

- **D-14-14: SAFE-02 rides an EXPLICIT seam, even though `dispose()` would
  cover it.** Add `TrackpadCoreState.dismissed()`, wired from the shell's
  `onSurfaceDismissed`, sharing **one idempotent private flush** with
  `dispose()` so it can never double-send. It is true that with D-14-12's
  unmount-at-animation-end, `dispose()`'s existing flush
  (`trackpad_core.dart:205-207`) already fires on both the lower and the swap —
  and that is exactly the problem: SAFE-02 would be an *emergent property of
  unmount policy* with no code that names it. If a later refactor unifies the
  mount split with Phase 15's stay-mounted keyboard, the flush silently stops
  and the PC's left button stays welded. The explicit seam also releases at
  gesture time rather than 150ms later. **Do not rely on
  `TrackpadDriver.dispose()` — it deliberately sends nothing.**

- **D-14-15: Two live `TrackpadCore`s are allowed and need no special
  handling.** Until Phase 17 makes the bar icon selected-and-inert on the screen
  you are on, the trackpad can be raised while standing on the full Trackpad
  screen. This is provably harmless: `keepAwake` is ref-counted
  (`widgets/keep_awake.dart`), and each core owns its own `GestureClassifier`
  and `TrackpadDriver`, so each flush checks *its own* `_driver.dragLocked` and
  neither can release a button the other holds. Anything built to prevent it
  would be deleted in Phase 17. **Do not pull Phase 17's `SummonSurface` /
  `activeSurfaceProvider` work forward** — the roadmap keeps it separate
  deliberately, and its warning that a mechanical `showBubble` → `showBar`
  rename is wrong three ways still stands.

- **D-14-16: The keep-awake regression test is mandatory in this phase.** A
  "fix" that calls `release()` on dismiss while leaving `acquire()` in
  `initState` drops a concurrently-running Presenter's hold. Assert the
  Presenter's hold survives a raise → dismiss cycle, with an injected `KeepAwake`
  spy (the seam `TrackpadCore` already exposes).

### Claude's Discretion

- **Dot-grid tile size** on the 231dp pad — `kTrackpadDotTileWindow` (22px, what
  the similarly-sized retiring window used) versus `kTrackpadDotTileFull` (24px).
  The owner expressed no preference; the window precedent is the closer analog.
- The exact composition of the 30x SUM-06 test (one test with two loops versus
  two tests), provided the assertion is per-iteration and the name carries the
  requirement.
- How the shell reaches `TrackpadCoreState` to call `dismissed()` (a `GlobalKey`
  versus a registration callback) — an implementation shape, not a decision.
- Whether the pill fades in or appears instantly; both existing mounts differ
  (the full screen uses `AnimatedOpacity`, the window does not).

### Already Locked Upstream — do not re-open

- **The dismiss seam already exists.** `SummonShellController.onSurfaceDismissed`
  (`summon_scope.dart:106-129`) fires with the outgoing kind on **both** the
  lower and the swap. `SummonShell` owns both call expressions — do not add a
  second firing site inside the controller, which would report every surface
  twice.
- **The handle band already exists** as inert 48dp chrome with a real 48x48
  target and a `'Dismiss'` semantics label (D-13-07). Phase 14 adds behaviour
  only.
- **The geometry derivation is shared and must not fork.** Both heights come
  from `summonSurfaceHeight(kind, available)` (`summon_geometry.dart:219`). The
  change in D-14-02 is to the constant it clamps, never to the formula, and
  never to a per-surface fraction or a per-pad clamp.
- **Motion is settled and inherited unchanged:** 200ms raise / 150ms lower /
  200ms swap, one controller. The raised trackpad declares no durations of its
  own.
- **`MediaQuery.removePadding(removeBottom: true)` around the overlay stays** —
  it is load-bearing for Phase 15 even though nothing in Phase 14 consumes
  bottom padding.
- Zero new dependencies. No server, protocol or extension change. Not an
  IME-style resize contract. No scrim, no swipe-down-anywhere-to-dismiss, no
  haptics on summon/dismiss (haptics in this app mean *something happened on the
  PC*), no auto-dismiss on inactivity/disconnect/screen change.
- Two guards fail the build if ignored: `theme_tokens_guard_test.dart` (only
  `kBg`/`kSurface`/`kHairline`/`kText`/`kMuted`/`kAccent`/`kError`) and
  `icons_guard_test.dart` (const `Symbols.*_rounded` only — never `Icons.`,
  never `Symbols.get()`).
- `pumpAndSettle` remains banned for every timing assertion in the summon suites.

### Two corrections to inherited documents

A planner reading the upstream docs at face value will act on two stale claims:

- **ROADMAP.md `Phase 14` notes claim "363px of pad vs the retiring window's
  234px".** That is the **pre-D-13-14 fraction geometry** and it is wrong. The
  shipped number was 231dp — *3dp behind* the window, not 129 ahead. D-14-02
  restores 231 as pad after adding the button bar. Do not plan against 363.
- **`13-summon-shell-bar/deferred-items.md` GAP item** suggests Phase 14 or 15
  add a generic `SafeArea` source guard. **Read the CORRECTED preamble at
  `deferred-items.md:61-72` first** — the original wording claimed a missing
  per-screen test that already exists (`expectFooterAboveBar`,
  `test/shell/summon_shell_test.dart:817-825`, shipped by 13-08 in `df0c67c`).
  Acting on the original wording would rewrite a test the suite already owns and
  miss the real exposure. This phase does **not** adopt that guard; it remains
  available to Phase 15.

</decisions>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### The inherited hardware verdict — read this FIRST
- `.planning/phases/13-summon-shell-bar/13-UAT-RECORD.md` §2 (`:84-123`) — the
  trackpad-height observation and the **RET-03 verdict Phase 14 inherits as a
  fact**. Also §"Findings and tuning applied" (`:306-330`): **no constant was
  tuned** in Phase 13. Reading this is what stops Phase 14 re-deriving RET-03.
- `.planning/phases/13-summon-shell-bar/deferred-items.md` — the browser
  overflow item (resolved on hardware, spend nothing) and the **corrected** GAP
  item. Read the correction preamble before the item body.

### Upstream decisions this phase extends
- `.planning/phases/13-summon-shell-bar/13-CONTEXT.md` — D-13-06/07/08 (the
  surface and its reserved handle band), D-13-10 (**swap fires the dismiss
  seam** — the consequence this phase must honour), D-13-14 (the two dp heights
  and why), D-13-19 (guard-id ownership).
- `.planning/phases/13-summon-shell-bar/13-UI-SPEC.md` §"The handle"
  (`:249-262`) — the handle's full visual contract and the sibling-not-ancestor
  rule stated for Phase 14; §"CR-3" (`:137-143`) — the pad arithmetic;
  §Geometry table (`:271-278`) — **the 280/231 row goes stale with D-14-02**.
- `.planning/phases/13-summon-shell-bar/13-RESEARCH.md` §6 — the verified inset
  arithmetic, five worked devices, six named failure modes (F1-F5); §7 — the
  swap animation shape.

### Requirements and scope
- `.planning/REQUIREMENTS.md` — SURF-01, SUM-05, SUM-06, SAFE-02, RET-03 are
  this phase; §"Out of Scope" is binding (note the explicit entry banning a
  dismiss gesture on the surface body, with its reasoning).
- `.planning/ROADMAP.md` §"Phase 14: Raised Trackpad" — success criteria and the
  "Notes the plan must carry" block. **Its "363px of pad" figure is stale — see
  the corrections above.**
- `.planning/ROADMAP.md` §"Milestone-Wide Constraints" — zero new dependencies,
  no server/protocol change, not an IME resize contract, and the anti-feature
  list.

### Design intent and its known drift
- `.planning/research/SUMMARY.md` §"Design-Note Drift" — **read before the design
  note.** Four of the note's claims have drifted.
- `.planning/notes/summon-bar-trackpad-keyboard.md` — the owner's original design
  and the five landmines. Read only after the drift section.
- `.planning/research/PITFALLS.md` — P4 (hidden IME inside animating chrome), P9
  (jank is rebuild scope and `saveLayer`, not shaders).

### Code this phase touches or must not break
- `app/remote_control/lib/shell/summon_surface.dart` — the slab Phase 14 fills.
  Its library doc states the square-top-edge and `removePadding` contracts; both
  survive.
- `app/remote_control/lib/shell/summon_handle.dart` — the inert band; Phase 14
  attaches to the 48x48 target at `:66-77`.
- `app/remote_control/lib/shell/summon_geometry.dart:130` —
  `kSummonTrackpadHeight`, the constant D-14-02 changes, and `:219`
  `summonSurfaceHeight`, the shared derivation that must not fork.
- `app/remote_control/lib/shell/summon_scope.dart:106-129` — the dismiss seam and
  its doc naming `TrackpadCoreState.dismissed()` as this phase's consumer.
- `app/remote_control/lib/shell/summon_shell.dart:286-290` (`_onRaiseStatus` —
  where D-14-12 hangs) and `:460-497` (the surface layer, its cached-child rule,
  and the `kind: rendered` render D-14-13 relies on).
- `app/remote_control/lib/trackpad/trackpad_core.dart` — `:198-211` the dispose
  flush D-14-14 shares, `:78-99` the `dotTile` / `keepAwake` seams, `:236-267`
  the raw `Listener` that must never be under a recognizer.
- `app/remote_control/lib/trackpad/floating_trackpad_window.dart:240-286` — the
  pattern D-14-05 copies (inline pill + sibling handle) and `:218-233` the
  `TrackpadCore` + `MouseButtonsBar` composition D-14-01 mirrors. **The widget
  itself dies in Phase 16 — reuse the shape, not the file.**
- `app/remote_control/lib/trackpad/mouse_buttons.dart:43` — `height` defaults to
  64; D-14-01 passes 56.
- `app/remote_control/lib/widgets/keep_awake.dart` — the ref-counted singleton
  and its injectable seam for D-14-16.
- `app/remote_control/test/shell/summon_shell_test.dart` — the suite this phase
  extends; `expectFooterAboveBar` at `:817-825` **already exists and must not be
  re-added**.

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- **`TrackpadCore`** (`trackpad/trackpad_core.dart`) — the whole hot path,
  already extracted and already mounted by two different parents. It takes
  `authed`, a parent-owned `dragLock` notifier, an injectable `keepAwake`, and a
  `dotTile`. Mounting a third parent is the composition this phase was scoped
  around: **cursor parity with the full screen is by construction, not by
  re-testing**.
- **The `FloatingTrackpadWindow` composition** (`:211-237`) — header row +
  `Expanded(TrackpadCore)` + `MouseButtonsBar(height: 56)` is exactly the shape
  D-14-01/D-14-05 land, at a card size (338dp) within 2dp of D-14-02's 336. It is
  the closest prior art in the tree and it is being retired, so copy the shape
  and let Phase 16 delete the original.
- **`MouseButtonsBar`** — already parameterised by `height` and gated by
  `enabled`, with the muted-not-red treatment done.
- **The parent-owned `ValueNotifier<bool>` drag-lock pattern** — both existing
  mounts own and dispose the notifier and pass it down, so the indicator rebuild
  is localised and the `Listener` subtree never rebuilds off it.

### Established Patterns
- **The dot grid is a `CustomPaint` UNDER the `Listener` with no child and no
  hitTest**, and the hint `Text` sits above it in an `IgnorePointer` — so
  decoration never costs a pointer event. Any new overlay inside the pad must
  follow this or it swallows cursor input.
- **Source-scanning guard tests are the house idiom** for "this construction must
  never appear" (`push_sites_guard_test.dart`, `icons_guard_test.dart`,
  `theme_tokens_guard_test.dart`). The natural home for a "no `GestureDetector`
  ancestor of `TrackpadCore`" guard, if the planner wants one beyond D-14-11.
- **Constants that a test asserts against are public**; internal ones are private
  (`kPanelChromeHeight` public, `_kPanelHairline` private).
- **Honesty comments distinguish derived numbers from design choices** —
  `summon_geometry.dart:106-114` is the template, and D-14-02's new rationale
  must replace the "standard Android IME height" wording there.

### Integration Points
- `SummonSurface.build` (`summon_surface.dart:107-115`) — the
  `Expanded(child: SizedBox.shrink())` is the slot Phase 14 fills, branching on
  `kind`. The `Column` under the 1px rule already reserves the handle band above it.
- `SummonShellController.onSurfaceDismissed` — assigned by whoever mounts the
  trackpad content; fires on lower and on swap with the outgoing kind.
- `_SummonShellState._onRaiseStatus` (`summon_shell.dart:286-290`) — the existing
  `dismissed`-status hook D-14-12 extends.
- `summonSurfaceContentHeight(kind, available)` (`summon_geometry.dart:233`) —
  the inherited content box; the pad and the button bar divide **this**, and it
  recomputes automatically from D-14-02's new constant.

</code_context>

<specifics>
## Specific Ideas

- **The 231dp of pad is the number to protect.** It is the only figure in the
  whole geometry that a human judged on real hardware, and every chrome decision
  in this phase was made by asking whether it spends that number or preserves it.
  That framing — protect the validated figure, grow the box instead — is the
  reasoning to carry, not just the 336 that fell out of it.
- **Prefer the retiring window's treatment over the full screen's** wherever the
  two differ (56dp button bar not 64, compact inline pill not the top-centre
  overlay, window dot tile). The raised surface is the same *size class* as the
  window, and those choices were made for that size.
- **Inertness is a recurring preference in this milestone** — the bar ships
  looking empty, the handle band's dead width stays dead, the pill is
  `IgnorePointer`, the pad keeps no floating buttons. When in doubt near the
  trackpad, the answer is "nothing there is tappable".

</specifics>

<deferred>
## Deferred Ideas

- **A generic source guard that every screen-level `Scaffold` body sits inside a
  `SafeArea`** — the corrected GAP item in
  `13-summon-shell-bar/deferred-items.md:61-104`. Considered here and left for
  Phase 15, which also mounts real content and will be reasoning about the same
  geometry. **Whoever takes it must read the correction preamble first** and must
  not re-add `expectFooterAboveBar`.
- **An "open full screen" (⤢) shortcut on the raised surface** — the retiring
  `FloatingTrackpadWindow` had one. Rejected for this phase (D-14-03): two
  floating buttons over a 231dp pad, and a second route into a screen the hub
  tile already opens. Revisit only if dismiss → hub → tile proves annoying in
  dogfooding.
- **A tappable drag-lock pill that releases the lock** (D-14-07) — rejected as a
  mis-tap hazard beside the dismiss handle. The tap-the-pad release already
  works.
- **A `SemanticsAction.dismiss` alongside the button tap action** (D-14-10) —
  more semantically precise, less discoverable; one action is enough for SC4.
- **Deleting either hub tile (HUBF-01)** — explicitly deferred beyond v1.1 and
  must not be pulled forward. RET-03's satisfaction is the reason the Trackpad
  tile survives, not a reason to reconsider it.

</deferred>

---

*Phase: 14-Raised Trackpad*
*Context gathered: 2026-08-15*
