---
phase: 14-raised-trackpad
plan: 03
subsystem: ui
tags: [flutter, trackpad, gesture, semantics, accessibility, drag-lock, summon-bar, sum-05]

requires:
  - phase: 13-summon-shell
    provides: "The inert 48dp handle band (D-13-07) — the exact 48x48 box, label and glyph this plan attaches behaviour to, so no geometry was re-derived"
  - phase: 14-raised-trackpad
    provides: "14-01's parent-owned dragLock notifier on SummonSurface, and 14-02's dismiss flush routed through TrackpadDriver.reset() — the truth the pill renders"
provides:
  - "kSummonHandleTargetKey — the 48x48 dismiss target, keyed on the Semantics node that carries the button role, the label and the tap action"
  - "SummonHandle's tap recognizer: a spatially-disjoint SIBLING of the pad's Listener, a direct child of the band's Row"
  - "SummonHandle.dragLock — a nullable ValueNotifier<bool>, null for kinds with no drag-lock concept (Phase 15's pill-free band)"
  - "kSummonDragLockPillKey, kSummonDragLockLabel ('Drag locked') and _SummonDragLockPill — the compact, instant, inert, unwrapped indicator"
  - "The band's two equal-flex Expanded dead widths — what makes the 48x48 target immovable"
  - "_contentRegionOf in summon_shell_test.dart — a band-excluding finder for the surface's content Expanded"
affects: [14-04-gesture-loops, 15-raised-keyboard, 16-bubble-retirement, 17-hub-tiles]

actuals:
  tokens: 28690
  tasks: 3
  commits: 5

tech-stack:
  added: []
  patterns:
    - "Spatially-disjoint sibling recognizer: a GestureDetector placed as a child of the chrome's Row, never as an ancestor of a raw pointer surface that does not enter the gesture arena"
    - "Explicit Semantics(onTap:) paired with excludeFromSemantics on the detector — ONE node carrying role + label + action, so an accessibility claim is a direct read rather than a question about node merging"
    - "Two equal-flex Expanded siblings as an immovability guarantee: an Expanded sizes from its constraints, never from its child, so a sibling's content cannot displace a fixed-size centre child"
    - "Banned APIs described rather than named in doc comments, because their absence is enforced by a source grep that a doc comment would trip"

key-files:
  created: []
  modified:
    - app/remote_control/lib/shell/summon_handle.dart
    - app/remote_control/lib/shell/summon_surface.dart
    - app/remote_control/test/shell/summon_trackpad_test.dart
    - app/remote_control/test/shell/summon_shell_test.dart

key-decisions:
  - "The key lives on the Semantics wrapper, not the inner SizedBox: it is the direct child of the band's Row that the acceptance criteria describe, its rendered rect IS the 48x48 target's rect, and t.getSemantics resolves it without walking ancestors."
  - "D-14-06's Rect equality is asserted ABSOLUTE across the two trackpad states and BAND-RELATIVE against the keyboard kind. The keyboard rides the 432dp slab against the trackpad's 336dp, so its band starts 96dp higher by design — absolute equality there would assert that two surfaces of different heights begin at the same y."
  - "The pill's inertness case was strengthened beyond the plan: a tap on a pill carrying no recognizer does nothing with or without IgnorePointer, so the behavioural half is vacuous today. The wrapper is now also pinned structurally."
  - "The semantics action is fired through node.owner!.performAction rather than binding.pipelineOwner.semanticsOwner (deprecated) or SemanticsController.performAction (takes a semantics finder, which cannot address a node by widget Key)."
  - "SemanticsFlag/hasFlag was replaced by data.flagsCollection.isButton — hasFlag is deprecated in Flutter 3.44 and `flutter analyze` must stay at zero issues."

patterns-established:
  - "Grep-safe documentation: when a file's contract is enforced by a source-scanning guard, the doc comment names the banned construct in prose ('no swipe-to-dismiss wrapper', 'no animated opacity') and records WHY it is spelled that way, so the guard keeps meaning what it says."
  - "Structural + behavioural pairing for defensive wrappers: assert the behaviour AND the wrapper, and say in the reason string which half is the guard and which is the live claim."

requirements-completed: [SUM-05]

coverage:
  - id: D1
    description: "A real finger tap on the 48x48 handle target lowers the raised surface through the shell's one lower path, and the lower completes (no SummonSurface survives)"
    requirement: "SUM-05"
    verification:
      - kind: integration
        ref: "app/remote_control/test/shell/summon_trackpad_test.dart#SUM-05/SC4: a real tap on the 48x48 handle target LOWERS the raised surface — the band Phase 13 shipped inert is now the third dismiss route"
        status: pass
    human_judgment: false
  - id: D2
    description: "The handle is drivable by an accessibility service: one node carries isButton, the label 'Dismiss' and SemanticsAction.tap, and firing that action through the node's SemanticsOwner produces the same lower a finger produces (SC4)"
    requirement: "SUM-05"
    verification:
      - kind: integration
        ref: "app/remote_control/test/shell/summon_trackpad_test.dart#SUM-05/SC4: the handle is a BUTTON named \"Dismiss\" carrying SemanticsAction.tap, and firing that action lowers the surface"
        status: pass
    human_judgment: false
  - id: D3
    description: "The band's dead width is inert on BOTH sides — a tap 8dp from either edge leaves the surface raised; no full-width tap-to-dismiss band exists 0dp above the pad (D-14-09)"
    requirement: "SUM-05"
    verification:
      - kind: integration
        ref: "app/remote_control/test/shell/summon_trackpad_test.dart#D-14-09: the band's dead width is INERT on BOTH sides — a tap 8dp from either edge leaves the surface raised"
        status: pass
      - kind: other
        ref: "mutation: wrapping the band in one GestureDetector(onTap: dismiss) turns this case red"
        status: pass
    human_judgment: false
  - id: D4
    description: "A REAL long-press drag-lock renders exactly one compact 'Drag locked' pill in the band; releasing removes it instantly — absent from the tree, not held at opacity 0 (D-14-05, D-14-07, Discretion D4)"
    requirement: "SUM-05"
    verification:
      - kind: integration
        ref: "app/remote_control/test/shell/summon_trackpad_test.dart#D-14-05/D-14-07: a REAL drag-lock puts exactly one compact \"Drag locked\" pill in the band, and releasing takes it away"
        status: pass
    human_judgment: false
  - id: D5
    description: "The pill is inert — a tap on its centre does not lower the surface, and it is structurally wrapped in IgnorePointer so a recognizer added inside it later still cannot take a pointer 40dp from the dismiss handle (D-14-07)"
    verification:
      - kind: integration
        ref: "app/remote_control/test/shell/summon_trackpad_test.dart#D-14-07: the pill is INERT — a tap on its centre does not lower the surface"
        status: pass
      - kind: other
        ref: "mutation: replacing IgnorePointer with SizedBox turns this case red"
        status: pass
    human_judgment: false
  - id: D6
    description: "CR-3: at the 411dp reference viewport the pill is narrower than the band's rendered dead width, and no FittedBox exists anywhere in the band's subtree"
    verification:
      - kind: integration
        ref: "app/remote_control/test/shell/summon_trackpad_test.dart#CR-3: the pill fits the band's dead width at the 411dp reference viewport with NO scale-down wrapper anywhere in the band"
        status: pass
      - kind: other
        ref: "grep -c 'FittedBox' app/remote_control/lib/shell/summon_handle.dart  ->  0"
        status: pass
    human_judgment: false
  - id: D7
    description: "D-14-06: the 48x48 dismiss target is 48 on both axes and sits in the same place inside the band across pill-absent, pill-present and the keyboard kind's pill-free band; its absolute rect is identical across the two trackpad states"
    verification:
      - kind: integration
        ref: "app/remote_control/test/shell/summon_trackpad_test.dart#D-14-06: the 48x48 dismiss target is IMMOVABLE — same size and same place in the band with the pill absent, with it present, and on the keyboard kind's pill-free band"
        status: pass
      - kind: other
        ref: "mutation: Expanded(flex: 2) on the left dead width turns this case red"
        status: pass
    human_judgment: false
  - id: D8
    description: "CR-2 at the pixel: after raise -> drag-lock -> swap away -> swap back, no widget carrying the pill's key is in the tree — the rendered half of what 14-02 could only assert at the notifier (T-14-04)"
    verification:
      - kind: integration
        ref: "app/remote_control/test/shell/summon_trackpad_test.dart#CR-2 AT THE PIXEL: raise -> drag-lock -> swap -> swap back leaves NO \"Drag locked\" pill on the returning surface"
        status: pass
      - kind: other
        ref: "mutation: deleting _driver.reset() from TrackpadCoreState._flush() turns this case red"
        status: pass
    human_judgment: false
  - id: D9
    description: "The whole app is unregressed by the band's new Row composition and the new recognizer"
    verification:
      - kind: unit
        ref: "cd app/remote_control && flutter test  ->  1017 passing, exit 0"
        status: pass
      - kind: other
        ref: "cd app/remote_control && flutter analyze  ->  No issues found"
        status: pass
    human_judgment: false

duration: 35min
completed: 2026-08-15
status: complete
---

# Phase 14 Plan 03: The Handle Band and the Drag-Lock Pill Summary

**SUM-05's third dismiss route is live and TalkBack-drivable, and drag-lock finally has a signal the owner can see — with the recognizer placed BESIDE the pad's raw `Listener` rather than above it, and the 48x48 target pinned immovable across every state it can be in.**

## Performance

- **Duration:** 35 min
- **Started:** 2026-08-15T17:19Z
- **Completed:** 2026-08-15T17:54Z
- **Tasks:** 3
- **Files modified:** 4

## Accomplishments

- **The band Phase 13 shipped as inert chrome is now a working dismiss route, and it changed no geometry doing it.** `Center` became a `Row` of two equal-flex `Expanded` dead widths around the *same* 48x48 box, so the target's rect is byte-identical to Phase 13's — which was D-13-07's whole purpose.
- **The recognizer's placement is stated as source geometry, not as a comment saying "be careful".** The `GestureDetector` is a direct child of the band's `Row`; the pad's `Listener` is a descendant of the `Expanded` **below** the band. They are spatial siblings that share no ancestor recognizer, which is the only arrangement in which a raw pointer surface that never enters the gesture arena is safe from an 18dp-slop arena win against cursor motion that started at 10dp.
- **SC4 is a direct falsifiable read rather than an inference.** `Semantics(button: true, label: 'Dismiss', onTap: …)` over a `GestureDetector` with `excludeFromSemantics: true` produces exactly **one** node carrying the flag, the label and the action together — and the test fires that action through the node's own `SemanticsOwner` and asserts the surface lowered. Advertising an action and honouring it are different claims; both are now pinned.
- **The dead width is dead on both sides, asserted at both edges.** The cheap way to pass the dismiss cases is one `GestureDetector` around the whole band — which would make a full-width tap-to-dismiss strip sitting 0dp above a 231dp pad. Mutation-verified: that implementation turns the inertness case red.
- **The pill is compact, instant, inert and unwrapped.** `Drag locked` from a named const, `horizontal: 12, vertical: 4` (exactly 24dp tall, on grid), conditional render with no fade and no `saveLayer` over the trackpad's hot path, behind `IgnorePointer`, with **no scale-down wrapper** — and the widget-test-font trap that would tempt a future reader to add one is recorded on the class so it is not "discovered" as a bug.
- **CR-2 is now asserted at the pixel.** 14-02 could only prove the notifier read `false` after a swap cycle; this plan proves no pill widget is in the tree. Mutation-verified against the 14-02 implementation: deleting `_driver.reset()` from the shared flush turns it red.
- **Nothing on the dismiss affordance can shift under the thumb.** The target is 48x48 and identically placed inside the band with the pill absent, with it present, and on the keyboard kind's pill-free band. Mutation-verified: `Expanded(flex: 2)` on one dead width turns it red.
- Suite went **1009 → 1017 green**, `flutter analyze` clean (zero issues, including zero deprecation infos), `pubspec.yaml` byte-unchanged, and `mouse_buttons.dart` untouched (CR-1).

## Task Commits

1. **Task 1 (RED): pin the handle as SUM-05's third dismiss route** — `fb0bdcf` (test)
2. **Task 1 (GREEN): the handle becomes a dismiss route, beside the pad and never above it** — `c0fd709` (feat)
3. **Task 2 (RED): pin the drag-lock pill — present, absent, inert, and unwrapped** — `4fc1c41` (test)
4. **Task 2 (GREEN): the inline drag-lock pill — compact, instant, inert, unwrapped** — `5df8ae4` (feat)
5. **Task 3: prove the target never moves and the pill never lies** — `d0ffbcf` (test)

_Tasks 1 and 2 are TDD (`test` → `feat`, no refactor commit — neither GREEN implementation needed cleanup). Both REDs are compile failures naming the missing symbol, which is the strongest available red for "this API does not exist". Task 3 pins claims whose implementation landed in tasks 1–2, so it has no separate RED; its non-vacuity was established by mutation instead._

## Files Created/Modified

- `app/remote_control/lib/shell/summon_handle.dart` — the `Row` composition, the keyed `Semantics`/`GestureDetector` target, the nullable `dragLock` parameter, `kSummonHandleTargetKey`, `kSummonDragLockPillKey`, `kSummonDragLockLabel`, `_SummonDragLockPill`, and a library doc rewritten so the superseded Phase-13 "no gesture recognizer at all" section is replaced by **where** the recognizer is.
- `app/remote_control/lib/shell/summon_surface.dart` — passes `_dragLock` to `SummonHandle` for the trackpad kind and `null` for every other kind.
- `app/remote_control/test/shell/summon_trackpad_test.dart` — nine new header-contract entries (10–18) and eight new cases; `_targetInBand` helper.
- `app/remote_control/test/shell/summon_shell_test.dart` — `_contentRegionOf` / `_insideHandleBand`, replacing two index-based `Expanded` reads (see Deviations).

## Decisions Made

- **The key goes on the `Semantics` wrapper.** It is the widget the acceptance criteria describe as "a direct child of that `Row`, positioned between the two `Expanded`s", its rendered rect is the target's rect (the `GestureDetector` and `SizedBox` beneath it size to the same 48x48), and `t.getSemantics` resolves it without walking ancestors.
- **Two non-deprecated APIs were substituted for the plan's literal spellings**, because `flutter analyze` must stay at zero issues and the plan's versions are deprecated in Flutter 3.44: `data.flagsCollection.isButton` for `hasFlag(SemanticsFlag.isButton)`, and `node.owner!.performAction(...)` for `t.binding.pipelineOwner.semanticsOwner!.performAction(...)`. The latter is the *same call* `SemanticsController.performAction` makes internally (`flutter_test/controller.dart:409`); the controller's own API takes a semantics finder and cannot address a node by widget `Key`.
- **Semantics handles are disposed inline, not via `addTearDown`.** The plan specified `addTearDown(semantics.dispose)`, but this project already recorded the opposite lesson at `settings_screen_test.dart:360-363`: the framework's end-of-test handle check runs **before** tear-downs, so a deferred dispose fails the test it was meant to clean up after. The house idiom (`summon_bar_focus_gate_test.dart:400`) is an inline `semantics.dispose()`.
- **Banned constructs are described, not spelled, in this file's doc comments.** Three acceptance criteria are source greps (`FittedBox`, `AnimatedOpacity|FadeTransition|Opacity(`, and the recognizer family), and a doc comment that quotes the banned token trips its own guard. The doc now says "no scale-down wrapper", "no animated opacity", "no swipe-to-dismiss wrapper" — and records in one line *why* it is written that way, so a later reader does not "restore" the precise names and silently blind the guard.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking] `summon_shell_test.dart` read the surface's content box by `Expanded` index**

- **Found during:** Task 1 (GREEN)
- **Issue:** Two shipped assertions located the surface's content region with `find.descendant(of: surface, matching: find.byType(Expanded))` — one taking `.first`, one asserting `findsOneWidget`. The band's two new dead-width `Expanded`s are descendants of the surface and come **first** in depth-first order, so `.first` began measuring the band's left dead width (height 0) and the keyboard case found 3 widgets where it expected 1. Both went red.
- **Fix:** A `_contentRegionOf(surface)` finder that **excludes** anything inside the band (`byElementPredicate` + an ancestor walk for `kSummonHandleKey`), rather than indexing past the new siblings. An index-based repair would have re-broken the day either subtree gained a flexible child; this one keeps meaning "the content region".
- **Files modified:** `app/remote_control/test/shell/summon_shell_test.dart`
- **Verification:** `flutter test test/shell/` → 116 passing at that point (113 baseline + 3 new).
- **Committed in:** `c0fd709` (part of the Task 1 GREEN commit)

**2. [Rule 1 - Bug in the plan's acceptance criterion] D-14-06's absolute `Rect` equality is unsatisfiable across all three states**

- **Found during:** Task 3
- **Issue:** The plan asks that `t.getRect(find.byKey(kSummonHandleTargetKey))` be equal within 0.01 across three states, the third being **the keyboard kind's band**. That cannot hold: `kSummonKeyboardHeight` is 432 against `kSummonTrackpadHeight`'s 336, and both slabs rest on the bar — so the keyboard's band starts **96dp higher on screen**. The assertion as written would fail for a reason that has nothing to do with the pill, and the natural "fix" (loosening the tolerance) would hollow out the case entirely.
- **Fix:** The claim is split along the axis it is actually about. **Absolute** `Rect` equality is asserted across the two states the *same* surface can be in — pill absent and pill present — which is D-14-06's literal "nothing shifts under the thumb". **Band-relative** equality (`target.shift(-band.topLeft)`) is asserted across all three, which is what "the pill occupies dead width and can neither displace nor resize the target" means when one of the three lives on a different-height slab. Both loops use the house `for (final pair in <List<Rect>>[...])` shape, and the reason is recorded at the assertion so a later reader does not "restore" the stricter, false version.
- **Files modified:** `app/remote_control/test/shell/summon_trackpad_test.dart`
- **Verification:** mutation — `Expanded(flex: 2)` on the left dead width turns the case red.
- **Committed in:** `d0ffbcf`

### Deliberate strengthening beyond the plan

**3. [Rule 2 - Missing critical assertion] The pill's inertness case was vacuous as specified**

- **Found during:** Task 2 (GREEN)
- **Issue:** The plan's behaviour line is "tapping the centre of the rendered pill leaves `raised.value` unchanged". The pill carries no recognizer, and `Container`/`DecoratedBox`/`Padding` do not hit-test themselves — so that tap does nothing **whether or not `IgnorePointer` is there**. The case would have passed against a build with the wrapper deleted, which is precisely the regression D-14-07 exists to prevent.
- **Fix:** The behavioural assertion is kept (it is the honest statement of the user-visible claim) and a structural one added beside it: `find.ancestor(of: pill, matching: find.byType(IgnorePointer))` is `findsOneWidget`. The reason strings say which half is the live claim and which is the guard.
- **Files modified:** `app/remote_control/test/shell/summon_trackpad_test.dart`
- **Verification:** mutation — replacing `IgnorePointer` with `SizedBox` turns the case red.
- **Committed in:** `5df8ae4`

---

**Total deviations:** 1 blocking auto-fix (Rule 3), 1 correction to a plan acceptance criterion (Rule 1), 1 assertion strengthened (Rule 2)
**Impact on plan:** No scope creep and no architectural change. Deviation 1 repairs a shipped Phase-13 test whose *mechanism* was made obsolete by this plan's composition change — the same category as 14-02's `summon_motion_test.dart` repair. Deviation 2 preserves D-14-06's substance while making it true. Deviation 3 makes an existing requirement testable rather than adding a new one.

## Issues Encountered

- **Three acceptance criteria are source greps, and prose about the banned construct trips them.** `grep -cE 'onPan|…|Dismissible'` returned 1 on a doc sentence reading "no `Dismissible`"; `FittedBox` and `AnimatedOpacity` returned 1 and 2 the same way. Resolved by describing rather than naming, with the reason recorded in-file. Worth carrying to 14-04, whose source-scanning guard will have the same property: **a guard written over raw source text is tripped by the documentation that explains it.**
- **Two of the plan's literal API spellings are deprecated in Flutter 3.44** (`SemanticsData.hasFlag`, `binding.pipelineOwner`). They analyze as `info`, not `error`, so a run that only checked tests would have shipped two new analyzer issues into a project whose standing bar is "no issues found". Substitutions are recorded under Decisions.
- **Every new regression case was mutation-checked, not trusted green.** Four mutations applied and reverted, each confirming exactly one case: full-band `GestureDetector` (dead-width inertness), `IgnorePointer` → `SizedBox` (pill inertness), `Expanded(flex: 2)` (target immovability), and deleting `_driver.reset()` from `_flush()` (rendered CR-2). `git status` confirmed a clean tree after each restore.
- **The two TDD REDs are compile failures.** `kSummonHandleTargetKey` and `kSummonDragLockPillKey` did not exist, so the suite would not load. That is a real red — and a stronger one than a behavioural failure for the claim "this API is not there" — but it means the RED commits do not leave a runnable suite, which is worth knowing before bisecting across them.

## Threat Flags

None. This plan added no network endpoint, no auth path, no file access and no schema change. Both threats it touches (**T-14-02** recognizer placement, **T-14-04** stale pill) are mitigated as the plan's register predicted; T-14-02's remaining half — proving no ancestor recognizer can be *reintroduced* — is 14-04's source guard.

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness

- **14-04 (the 30x SUM-06 loops + the gesture-ancestor source guard)** can proceed and now has a concrete second target: the guard must walk the mount chain and see that `summon_handle.dart`'s `GestureDetector` is a **sibling**, not an ancestor, of `TrackpadCore` — this plan is exactly the change that would have tripped a naive "no `GestureDetector` in the shell" rule. It should also expect the grep-trips-its-own-docs problem described under Issues.
- **Phase 15 (Raised Keyboard)** inherits a pill-free band for free: `SummonHandle.dragLock` is nullable and `SummonSurface` already passes `null` for every non-trackpad kind, so the keyboard's band renders Phase 13's composition with the dismiss route attached and no `ValueListenableBuilder` at all. The band's `Row` also means any future band content must go in a dead width — never around the target.
- **A note for anyone touching the band's composition:** `summon_shell_test.dart` now locates the surface's content region by *excluding* the band. If the band's internals change again, that helper is the join to check first.
- **No blockers.**

## Self-Check: PASSED

All four modified source files exist on disk, all five task commits plus the docs
commit resolve in `git log --all`, and the working tree is clean.

---
*Phase: 14-raised-trackpad*
*Completed: 2026-08-15*
