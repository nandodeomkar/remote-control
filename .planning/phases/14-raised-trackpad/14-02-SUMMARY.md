---
phase: 14-raised-trackpad
plan: 02
subsystem: ui
tags: [flutter, trackpad, gesture, drag-lock, keep-awake, summon-bar, safe-02]

requires:
  - phase: 13-summon-shell
    provides: "SummonShellController.onSurfaceDismissed — the single dismiss seam fired by the shell on BOTH the lower and the swap"
  - phase: 14-raised-trackpad
    provides: "14-01's SummonTrackpad content mounting the shared TrackpadCore inside the real shell, plus RecordingService.reliable in the shared harness"
provides:
  - "TrackpadCoreState.dismissed() — the explicit, named SAFE-02 seam"
  - "TrackpadCoreState._flush() — ONE idempotent owed-drag-end flush shared by dismissed() and dispose(), routed through TrackpadDriver.reset()"
  - "TrackpadCoreState._disposing — the guard that keeps reset()'s notification off a parent-owned notifier during finalizeTree"
  - "SummonTrackpad's GlobalKey<TrackpadCoreState> + identity-guarded onSurfaceDismissed registration"
  - "D-14-12 (unmount-on-dismiss) and D-14-13 (content flips at swap start) recorded in source"
  - "The D-14-16 keep-awake regression test (Presenter's hold survives a raise -> dismiss cycle)"
affects: [14-03-handle-band, 14-04-gesture-loops, 15-raised-keyboard, 16-bubble-retirement]

actuals:
  tokens: 29900
  tasks: 3
  commits: 4

tech-stack:
  added: []
  patterns:
    - "One idempotent private flush shared by an explicit gesture seam and the lifecycle teardown — idempotence inherited from the guard the flush already calls, never a second flag"
    - "Single-slot callback seam owned by the currently-mounted surface content: register in didChangeDependencies, de-register in dispose ONLY behind an identical() check"
    - "Mutation-checked regression tests: each new case verified red under a deliberate implementation mutation before being trusted green"

key-files:
  created: []
  modified:
    - app/remote_control/lib/trackpad/trackpad_core.dart
    - app/remote_control/lib/trackpad/summon_trackpad.dart
    - app/remote_control/lib/shell/summon_shell.dart
    - app/remote_control/test/trackpad/trackpad_core_test.dart
    - app/remote_control/test/shell/summon_trackpad_test.dart
    - app/remote_control/test/shell/summon_motion_test.dart

key-decisions:
  - "SAFE-02's flush is idempotent by INHERITANCE, not by a new flag: TrackpadDriver.reset() clears the _dragLocked the guard reads and is itself guarded, so a second _flush() finds nothing to send. No second piece of state to keep in sync."
  - "kSummonTrackpadPadKey moved off TrackpadCore onto a KeyedSubtree wrapper — a widget has ONE key and the core's must be the GlobalKey the dismiss seam needs. KeyedSubtree is a proxy, so every existing find.byKey rect/gesture read resolves to the same Listener."
  - "D-14-16's mechanism deviates from the locked decision (process-wide keepAwake singleton instead of an injected KeepAwake spy), substance preserved — the singleton IS the object a running Presenter shares, so the assertion tests the real collision rather than a private counter."
  - "summon_motion_test.dart case 5's dismiss spy now INTERPOSES over the seam instead of owning it. Production took the single slot in this plan; the old `controller.onSurfaceDismissed = log.add` silently stopped recording the moment the raised trackpad mounted."
  - "summon_shell.dart changed by comments only (0 non-comment added lines, verified by the plan's own grep) — D-14-12 and D-14-13 were RECORDED where the behaviour already lives, not re-implemented."

patterns-established:
  - "Explicit-seam-over-emergent-behaviour: when a safety property currently holds as a side effect of mount policy, give it a named method and a test, so the refactor that changes the policy breaks a test rather than the product."
  - "Interposing test spy: when production owns a single-slot callback, a test observes it by wrapping the live handler and forwarding, re-installed at every point where content mounts."

requirements-completed: [SAFE-02]

coverage:
  - id: D1
    description: "TrackpadCoreState.dismissed() exists as a named seam and shares ONE idempotent flush with dispose() — the four dragLocked x isAuthed quadrants, the double-call and the dismissed-then-unmount rows all hold"
    requirement: "SAFE-02"
    verification:
      - kind: unit
        ref: "app/remote_control/test/trackpad/trackpad_core_test.dart#TrackpadCore — SAFE-02 dismiss flush (D-14-14, CR-2)"
        status: pass
    human_judgment: false
  - id: D2
    description: "Dismissing the raised trackpad with drag-lock engaged releases the PC's left button exactly once, at the gesture rather than 150ms later, across both the lower and the swap"
    requirement: "SAFE-02"
    verification:
      - kind: integration
        ref: "app/remote_control/test/shell/summon_trackpad_test.dart#CR-2/SAFE-02: raise -> drag-lock -> swap -> swap back sends exactly ONE DragMsg(end, left) and the returning pad carries NO stale lock"
        status: pass
      - kind: integration
        ref: "app/remote_control/test/shell/summon_trackpad_test.dart#SAFE-02/D-14-14 + D-14-12: the lower releases the lock AT THE GESTURE, not 150ms later, and no TrackpadCore survives the lower"
        status: pass
    human_judgment: false
  - id: D3
    description: "The flush leaves no stale drag-lock indicator — a swap away and back renders a pad whose dragLock reads false (CR-2)"
    requirement: "SAFE-02"
    verification:
      - kind: integration
        ref: "app/remote_control/test/shell/summon_trackpad_test.dart#CR-2/SAFE-02: raise -> drag-lock -> swap -> swap back sends exactly ONE DragMsg(end, left) and the returning pad carries NO stale lock"
        status: pass
      - kind: unit
        ref: "app/remote_control/test/trackpad/trackpad_core_test.dart#CR-2: dismissed() takes the drag-lock notifier down"
        status: pass
    human_judgment: false
  - id: D4
    description: "A Presenter show running underneath keeps its keep-awake hold across a raise -> dismiss cycle; the process-wide ref count returns to 1, never 0 (D-14-16)"
    verification:
      - kind: integration
        ref: "app/remote_control/test/shell/summon_trackpad_test.dart#D-14-16: a Presenter show's keep-awake hold SURVIVES a raise -> dismiss cycle — the count returns to 1, never to 0"
        status: pass
    human_judgment: false
  - id: D5
    description: "The unmount split (trackpad unmounts on dismiss, Phase 15's keyboard will not) is recorded in source as a deliberate decision with its battery rationale, in both summon_trackpad.dart and summon_shell.dart (D-14-12, D-14-13)"
    verification:
      - kind: other
        ref: "git diff -U0 -- app/remote_control/lib/shell/summon_shell.dart | grep '^+' | grep -v '^+++' | grep -vcE '^\\+\\s*(//|///|\\s*$)'  ->  0"
        status: pass
    human_judgment: false
  - id: D6
    description: "The shipped full-screen and floating-window TrackpadCore mounts are unregressed by the new reset() inside dispose()'s flush"
    verification:
      - kind: unit
        ref: "cd app/remote_control && flutter test  ->  1009 passing, exit 0"
        status: pass
    human_judgment: false

duration: 34min
completed: 2026-08-15
status: complete
---

# Phase 14 Plan 02: The Dismiss Flush (SAFE-02) Summary

**SAFE-02 is now a thing the code names: `TrackpadCoreState.dismissed()` shares one idempotent `_flush()` with `dispose()`, routed through `TrackpadDriver.reset()` so the drag-lock pill cannot outlive the release it reported, wired to the shell's single dismiss seam behind an identity guard.**

## Performance

- **Duration:** 34 min
- **Started:** 2026-08-15T13:32Z
- **Completed:** 2026-08-15T14:06Z
- **Tasks:** 3
- **Files modified:** 6

## Accomplishments

- **The flush is one method, and it is idempotent by inheritance.** `_flush()` sends the guarded `DragMsg(end, left)` and then calls `_driver.reset()` unconditionally. `reset()` clears the `_dragLocked` the guard reads and is itself guarded by `if (_dragLocked)`, so a second `_flush()` sends nothing and notifies nothing. There is no second flag to drift.
- **The seam exists even though `dispose()` would cover it today.** That was the whole point of the plan: with the raised trackpad unmounting on dismiss, SAFE-02 would have been an emergent property of mount policy with no code naming it, and the refactor that unifies this split with Phase 15's stay-mounted keyboard would have welded the PC's left button down with nothing going red.
- **CR-2 is fixed, not merely avoided.** `reset()` is in the shared body specifically so the "Drag locked" indicator goes down with the release — `TrackpadDriver.dispose()` fires no callbacks by design, so without it a swap-back would render a lock for a button the PC does not hold, to the one person who is looking at the laptop rather than the phone.
- **The release lands at the gesture, not 150ms later.** Asserted directly: one frame after the lower tap, before `kSummonLowerDuration` has elapsed, the single `DragMsg(end, left)` is already recorded.
- **The Presenter's hold is pinned.** With a stand-in hold on the process-wide `keepAwake`, a full raise → dismiss cycle returns `activeCount` to **1**, asserted as `equals(1)` and explicitly not `equals(0)` — the plausible "fix" (release on dismiss, acquire in `initState`) now fails the build.
- **Every new regression case was mutation-checked.** Removing `_driver.reset()` turned the CR-2 and timing cases red; emptying `dismissed()` turned the same two red. Neither passes vacuously.
- Suite went **998 → 1009 green**, `flutter analyze` clean, `pubspec.yaml` byte-unchanged (milestone zero-new-dependency constraint held).

## Task Commits

1. **Task 1 (RED): pin the explicit dismiss flush and its idempotence** — `18c9032` (test)
2. **Task 1 (GREEN): one idempotent flush, shared by dismissed() and dispose()** — `e7b0e16` (feat)
3. **Task 2: wire the dismiss seam and record the unmount split** — `e142d7a` (feat)
4. **Task 3: pin CR-2's stale pill and the Presenter's dropped hold** — `11f3898` (test)

_Task 1 is TDD (`test` → `feat`, no refactor commit — the GREEN implementation needed no cleanup). Task 3 is regression-pinning over an implementation that landed in tasks 1–2, so it has no separate RED commit; its non-vacuity was established by mutation instead, recorded under Issues._

## Files Created/Modified

- `app/remote_control/lib/trackpad/trackpad_core.dart` — `_flush()`, `dismissed()`, `_disposing`; `dispose()` rewritten to delegate; the `onDragLockChanged` closure now returns early while disposing.
- `app/remote_control/lib/trackpad/summon_trackpad.dart` — `GlobalKey<TrackpadCoreState>`, `didChangeDependencies` registration of the dismiss handler, identity-guarded de-registration, and the "Why this content unmounts on dismiss" library-doc section.
- `app/remote_control/lib/shell/summon_shell.dart` — **comments only**: D-14-12 above `_onRaiseStatus`, D-14-13 at the `SummonSurface` render.
- `app/remote_control/test/trackpad/trackpad_core_test.dart` — the SAFE-02 group (8 cases) plus an optional `onDragLockChanged` on the inert-driver helper.
- `app/remote_control/test/shell/summon_trackpad_test.dart` — the CR-2 swap cycle, the gesture-timing + unmount case, and the D-14-16 keep-awake case, with a real long-press `engageDragLock()` helper that asserts its own precondition.
- `app/remote_control/test/shell/summon_motion_test.dart` — case 5's dismiss spy repaired to interpose rather than own the seam.

## Decisions Made

- **Idempotence is inherited, not added.** No `_flushed` bool. `reset()` already owns the state the guard reads, so making the flush safe to call twice cost nothing and left one source of truth.
- **`kSummonTrackpadPadKey` moved onto a `KeyedSubtree`.** A widget carries one key, and `TrackpadCore`'s must be the `GlobalKey` the seam reaches through. `KeyedSubtree` has no render object, so `find.byKey` still resolves to the pad's `Listener` and every existing rect/gesture read measures the same box. All four call sites verified green unchanged.
- **D-14-16's mechanism deviates from the locked decision; its substance does not.** See Deviations.
- **`summon_shell.dart` was documented, not modified.** The plan's own grep (`0` non-comment added lines) is in the acceptance criteria and passes — `_onRaiseStatus` already *was* D-14-12's unmount, so recording it was the correct action and re-implementing it would have been the error.

## Deviations from Plan

### Marked deviation from a locked decision (planned, carried forward)

**1. D-14-16 asserted on the process-wide `keepAwake` singleton, not an injected `KeepAwake` spy**
- **Found during:** Task 3 (as anticipated and pre-authorised in the plan's own action text)
- **Issue:** D-14-16 specifies the mechanism as "an injected `KeepAwake` spy (the seam `TrackpadCore` already exposes)". There is no injection route: `SummonShell` constructs `SummonSurface` itself, so reaching this core from a test would mean adding a parameter to two widgets purely for the test — which is why 14-01 deliberately gave `SummonTrackpad` no `KeepAwake` pass-through.
- **Fix:** The test acquires and asserts on the process-wide `keepAwake` singleton. The harness installs `NoopWakelock`, so the platform calls are inert while the ref count is real. The singleton IS the object a running Presenter shares, so this tests the actual collision D-14-16 exists to catch where a spy would only exercise a private counter.
- **Substance preserved:** *the Presenter's hold must survive a raise → dismiss cycle* is asserted unchanged, as `equals(1)`.
- **Committed in:** `11f3898`

### Auto-fixed Issues

**2. [Rule 3 - Blocking] `summon_motion_test.dart` case 5 owned the dismiss seam that production took over**
- **Found during:** Task 2 (Wire the dismiss seam)
- **Issue:** `onSurfaceDismissed` is a **single slot**. Phase 13's case 5 asserted on it by writing `controller.onSurfaceDismissed = log.add`. From this plan onward `SummonTrackpad` registers its own handler on every mount, overwriting the spy — the test went red, and worse, had it been "fixed" by chaining only once it would have gone green while recording nothing. Two distinct overwrite points exist: every raise, and the START of a swap (the shell flips `_rendered` to the incoming kind before the height finishes lerping — D-14-13).
- **Fix:** The spy now **interposes**: it wraps whatever handler is live and forwards to it, and is re-installed at every point where a surface's content mounts. Both the accounting assertion and the real drag-lock flush now run in the same pass.
- **Files modified:** `app/remote_control/test/shell/summon_motion_test.dart`
- **Verification:** `flutter test test/shell/` → 110 passing; the interposition was debugged against a scratch suite that printed slot identity per step, not guessed at.
- **Committed in:** `e142d7a` (part of the Task 2 commit)

---

**Total deviations:** 1 pre-authorised decision deviation + 1 auto-fixed blocking issue (Rule 3)
**Impact on plan:** No scope creep. The Rule 3 fix repairs a shipped Phase-13 test whose *mechanism* — not intent — was made obsolete by this plan's production wiring; without it the seam it guards would have gone silently untested.

## Issues Encountered

- **The two-key collision.** `TrackpadCore` already carried `kSummonTrackpadPadKey`, and the plan required a `GlobalKey` on the same widget. Resolved with a `KeyedSubtree` wrapper (see Decisions) rather than by relocating test locators, so no test assertion changed.
- **Non-vacuity of the new regression cases was verified by mutation, not assumed.** Task 3's tests pass against an implementation that already existed, so a green run proves little on its own. Two mutations were applied and reverted: deleting `_driver.reset()` from `_flush()` (CR-2 case + timing case go red) and emptying `dismissed()` (same two go red). `keepAwake` was restored to a clean tree afterwards, confirmed by `git status`.
- **The `_disposing` guard's cost is genuinely zero on the dismiss path** — `dismissed()` has already taken the lock down before the unmount, so the guarded write never had anything to say there. It earns its keep on the shipped full-screen pop, which is now covered by a real-driver unmount case asserting `takeException()` is null.

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness

- **14-03 (the 48dp handle band and drag-lock pill)** can proceed: the pill's source of truth is now trustworthy across a swap, which is exactly the guarantee CR-3/CR-2 asked 14-03 to render against. The parent-owned notifier contract is unchanged.
- **14-04 (the 30x gesture loops + ancestor guard)** is unaffected; the pointer route was not touched.
- **Phase 15 (Raised Keyboard)** inherits two things it must read before wiring `KeyboardInputController.dismissed()`: (a) the seam is a **single slot** and the mounted surface content owns it — register in `didChangeDependencies`, de-register **only** behind `identical(...)`, or the swap ordering will erase the incoming handler; (b) the unmount asymmetry is documented in `summon_trackpad.dart`'s library doc and `summon_shell.dart`'s `_onRaiseStatus`, and unifying it is the specific refactor SAFE-02's seam was built to survive.
- **No blockers.**

---
*Phase: 14-raised-trackpad*
*Completed: 2026-08-15*
