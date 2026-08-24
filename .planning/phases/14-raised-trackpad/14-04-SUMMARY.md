---
phase: 14-raised-trackpad
plan: 04
subsystem: testing
tags: [flutter, trackpad, gesture, source-guard, sum-06, hardware-checkpoint]

requires:
  - phase: 14-raised-trackpad
    provides: "14-01's kSummonTrackpadPadKey, RecordingService.scrolls harness field and the shell scope; 14-02's dismiss-flush plumbing; 14-03's summon_handle.dart sibling recognizer, which this plan's guard must NOT flag"
provides:
  - "Two 30x widget tests proving the present tree cannot be dismissed by a one-finger throw or a two-finger scroll, asserted per iteration"
  - "test/gesture_ancestor_guard_test.dart — a source-scanning guard that fails the build if a recognizer is ever constructed in summon_trackpad.dart, summon_surface.dart or summon_shell.dart"
  - "kGestureAncestorGuardAllowlist — the two-entry, path-prefix, written-reason exemption list"
  - "The phase's hardware checkpoint verdict: approved, CR-1 discharged as 'buttons fine', RET-03 correctly not re-asked"
affects: [15-raised-keyboard, 16-bubble-retirement, 17-hub-tiles]

actuals:
  tokens: 6751
  tasks: 3
  commits: 2

tech-stack:
  added: []
  patterns:
    - "Two-stage source guard: stage 1 collects the mount-chain file set by constructor name (not just the leaf widget), stage 2 scans only that set for recognizer constructions — closing the hole a single-stage, leaf-only scan would leave at the ancestor files"
    - "Anti-vacuity via membership assertion: a guard asserts its own collected set isNotEmpty AND contains each expected chain file by path, so a rename cannot silently narrow the guard's scope while it keeps reporting green"
    - "Per-iteration state assertion inside a stress loop, not after it — the only way to distinguish 'never regressed' from 'regressed and recovered before the loop ended'"

key-files:
  created:
    - app/remote_control/test/gesture_ancestor_guard_test.dart
  modified:
    - app/remote_control/test/shell/summon_trackpad_test.dart

key-decisions:
  - "CR-1 is discharged as 'buttons fine' on hardware — the 40dp L/M/R bar height stays as shipped, no constant change. The owner's secondary remark (make M, or all three, uniformly bigger since gestures cover most interaction) is out of CR-1's scope and filed as a later-polish candidate, not implemented here."
  - "Item 1's redesign idea (permanent top/bottom split between the several remotes and a switchable keyboard/mouse half) is out of scope for this checkpoint and was already captured separately by the orchestrator as .planning/notes/2026-08-24-redesign-idea-phase-14.md — not re-filed here, not actioned in this plan."
  - "Item 3's 'is this a derivative of the full trackpad' concern is resolved by source fact, not opinion: summon_trackpad.dart's TrackpadCore mount is the same widget trackpad_screen.dart mounts (same class, same file, different host chrome) — the raised pad is a smaller MOUNT of the original engine, not a fork of it."
  - "RET-03 (Success Criterion 5) was deliberately not re-asked on this checkpoint, per the plan's flagged_assumptions — it was answered on hardware in Phase 13 (13-UAT-RECORD.md:118-123, YES) and Phase 14 inherits that verdict as fact."

patterns-established:
  - "Mount-chain source guard: when a raw-pointer surface (Listener, never entering the gesture arena) has multiple ancestor files between it and its shell, the guard must collect ALL of them by constructor name, not just the leaf widget's own file — a leaf-only scan misses the file a future ancestor recognizer would actually land in."

requirements-completed: [SUM-06]

coverage:
  - id: D1
    description: "30 consecutive full-height downward one-finger cursor throws across the raised pad produce zero dismissals, asserted after every single iteration"
    requirement: "SUM-06"
    verification:
      - kind: integration
        ref: "app/remote_control/test/shell/summon_trackpad_test.dart — header contract entry 19, one-finger 30x loop"
        status: pass
    human_judgment: false
  - id: D2
    description: "30 consecutive two-finger downward scrolls across the raised pad produce zero dismissals, asserted after every single iteration, with RecordingService.scrolls proven non-empty after the first iteration so the loop cannot pass on a gesture that never reached the wire"
    requirement: "SUM-06"
    verification:
      - kind: integration
        ref: "app/remote_control/test/shell/summon_trackpad_test.dart — header contract entry 20, two-finger 30x loop"
        status: pass
    human_judgment: false
  - id: D3
    description: "The mount-chain scan is non-vacuous: it collects a non-empty file set and that set contains summon_trackpad.dart, summon_surface.dart and summon_shell.dart by path, so a rename or move cannot silently drop an ancestor out of scope"
    verification:
      - kind: unit
        ref: "app/remote_control/test/gesture_ancestor_guard_test.dart#the mount-chain scan is not vacuous — it collects all three ancestors"
        status: pass
    human_judgment: false
  - id: D4
    description: "No gesture recognizer is constructed in any lib/ file on the raised pad's mount chain outside the two-entry, written-reason allowlist; negative control proven at both ends of the chain (TrackpadCore's own file and its true ancestor, summon_surface.dart) and reverted"
    requirement: "SUM-06"
    verification:
      - kind: unit
        ref: "app/remote_control/test/gesture_ancestor_guard_test.dart#no gesture recognizer is constructed on the raised pad's mount chain (SUM-06, T-14-02)"
        status: pass
      - kind: other
        ref: "negative control (reverted): GestureDetector wrapped around TrackpadCore in summon_trackpad.dart:263, and around Expanded(child: SummonTrackpad(...)) in summon_surface.dart:167 — both failed naming file, line, construction and the allowlist key, per commit ae9a09f trailer"
        status: pass
    human_judgment: false
  - id: D5
    description: "The owner has judged the fully-populated raised surface on real hardware, exercised right-click and two-finger scroll, and answered CR-1"
    requirement: "SUM-06"
    verification: []
    human_judgment: true
    rationale: "Feel, comfort and visual judgment on physical hardware cannot be automated. Owner's verbatim answers are recorded in this SUMMARY's Hardware Checkpoint section."

duration: 12min
completed: 2026-08-16
status: complete
---

# Phase 14 Plan 04: Retiring the Dismissal Risk Summary

**Sixty synthesized pad gestures (30 one-finger throws, 30 two-finger scrolls) prove today's tree never dismisses under a pad gesture, a two-stage source guard proves tomorrow's tree can't regress it, and the hardware checkpoint approved the populated surface with CR-1 discharged as "buttons fine."**

## Performance

- **Duration:** 12 min (task 1-2 execution) + checkpoint round-trip
- **Started:** 2026-08-16T06:30Z (approx, from commit timestamps)
- **Completed:** 2026-08-24 (checkpoint answered on hardware after a gap; see Issues Encountered)
- **Tasks:** 3 (2 auto + 1 checkpoint)
- **Files modified:** 2 (1 new, 1 appended)

## Accomplishments

- **SUM-06 now reads in its own falsifiable wording.** Two 30x widget-test loops — one one-finger, one two-finger — each assert `SummonScope.of(...).raised.value` unchanged *inside* the loop body after every iteration, not once at the end, so the test can distinguish "never dismissed" from "dismissed on iteration 7 and re-raised by 30." Header contract entries 19 and 20 name the requirement and the wrong implementation each discriminates against.
- **The two-finger loop is observed, not assumed.** After the first two-finger iteration, `RecordingService.scrolls` is asserted non-empty — the synthesized stream demonstrably reached `sendScroll`, closing the vacuity hole where a stream the classifier read as two sequential taps would also never dismiss.
- **A source guard makes the mount chain regression-proof, not just today-proof.** `test/gesture_ancestor_guard_test.dart` walks `lib/` in two stages: stage 1 collects every file constructing `TrackpadCore(`, `SummonTrackpad(` or `SummonSurface(` (the full ancestor chain, not just the core's own file); stage 2 bans eight recognizer constructors in exactly those files. A `TrackpadCore`-only scan would never open `summon_surface.dart` — precisely the file a future ancestor `GestureDetector` would actually land in.
- **Negative control proven at both ends of the chain, not just the near end.** Per the task-2 commit trailer: wrapping `TrackpadCore` in `summon_trackpad.dart:263` in a `GestureDetector` failed the guard, naming that file, line, construction and the allowlist key that would exempt it; wrapping `Expanded(child: SummonTrackpad(...))` in `summon_surface.dart:167` did the same. Both were reverted. Probe (b) is the one that matters — it is the shape a real future regression takes, and exactly what a core-only scan would have missed.
- **Anti-vacuity is structural, not aspirational.** A separate test asserts the collected mount-chain set is non-empty and contains all three chain files by path, so a rename or move cannot quietly narrow the guard's scope while it keeps reporting green. A third test asserts every allowlist entry carries a written reason and that none of the three chain files can ever be allowlisted.
- **The sibling rule is enforced as file separation.** `summon_handle.dart` — which mounts nothing on the chain — is deliberately not collected, so the tap-to-dismiss `GestureDetector` plan 14-03 shipped there (a spatial sibling of the pad's `Listener`, never an ancestor) is never scanned and never needs an allowlist entry.
- **Hardware checkpoint approved.** Full transcript and resolution below.

## Task Commits

1. **Task 1: SUM-06 in its own words — 30 one-finger throws, 30 two-finger scrolls, zero dismissals** — `67a79ec` (test)
2. **Task 2: The guard against the future — no recognizer anywhere on the pad's mount chain** — `ae9a09f` (test)
3. **Task 3: Hardware checkpoint — judge the populated surface (and NOT RET-03)** — no code commit (verification-only; approved, see below)

**Plan metadata:** this commit (docs: complete plan)

## Files Created/Modified

- `app/remote_control/test/gesture_ancestor_guard_test.dart` — new file: the two-stage mount-chain source guard, `kGestureAncestorGuardAllowlist`, and the three tests (non-vacuity, no-recognizer, allowlist-reason).
- `app/remote_control/test/shell/summon_trackpad_test.dart` — appended the two 30x SUM-06 loops and header contract entries 19-20.

## Decisions Made

- See `key-decisions` in frontmatter for the four decisions made resolving the hardware checkpoint (CR-1 verdict, the two out-of-scope notes, RET-03 correctly excluded).

## Hardware Checkpoint (Task 3)

Verified on a release APK (`flutter build apk --release`), installed via `adb install -r`, against `server-windows.exe` v1.7.1 running and paired.

**Owner's verbatim transcript, across two messages:**

1. Overall feel is good. A good chunk of the content from several different remotes lays below the expanded mouse and keyboard which now makes me think if I should re-think the design of the app again to have the lower half always switchable between keyboard and mouse and the top half of the screen will be the several different remotes.
2. Buttons fine. Middle button can be a little bigger for people with bigger fingers. The buttons are labelled and gestures are enabled so people hardly use the buttons so all three can be same size as well.
3. All three work fine. I just want to make sure this is just a smaller version of the original fully featured trackpad and not a derivative of it.
4. Works.
5. Works.
6. Works.
7. (After more time) Checked battery, screen slept fine.

**Resolution:**

- **CR-1 (the one owed yes/no) — discharged as "buttons fine."** No constant change; the bar stays 56dp tall, the buttons stay 40dp. This satisfies the `must_haves.truths` backstop item recorded in the plan frontmatter.
- **Item 1's bigger redesign idea** (a permanent top/bottom split — switchable keyboard/mouse on the bottom, the several remotes above) is out of scope for this checkpoint and was already captured separately as `.planning/notes/2026-08-24-redesign-idea-phase-14.md`. Not re-filed here; not actioned in this plan.
- **Item 2's secondary, non-blocking suggestion** — make the middle button bigger, or make all three L/M/R buttons uniform size, since gestures cover most real interaction — is not part of CR-1's scope and was not implemented. Filed here as a candidate for later polish (e.g. Phase 18); implementing a UI change was never in this task's `<how-to-verify>` and would be scope creep on a checkpoint-only task.
- **Item 3's "is this a derivative" concern** is resolved by source fact: `summon_trackpad.dart`'s `TrackpadCore` mount is the literal same widget class `trackpad_screen.dart` mounts for the full Trackpad screen — same engine, different host chrome, not a fork.
- **Items 4-7** all confirmed working with no blocking issues.
- **RET-03 / Success Criterion 5 was correctly not re-asked**, per the plan's explicit instruction — it remains discharged by the Phase 13 hardware verdict (`13-UAT-RECORD.md:118-123`, YES).

The checkpoint is **approved**. No rework, no code changes required for this task.

## Deviations from Plan

None - plan executed exactly as written. The hardware checkpoint surfaced two out-of-scope ideas (item 1's redesign, item 2's button-sizing suggestion); neither was actioned, per the checkpoint's own resolution rules above — recording and deferring an out-of-scope idea is not a deviation from the plan.

## Issues Encountered

None blocking. The checkpoint's verification (item 7, battery/screen-sleep) required leaving the phone idle for a period, so the owner's final confirmation arrived after a gap from the initial six answers — both messages are captured verbatim above.

## Threat Flags

None. T-14-02 (the pad's raw `Listener` vs. any future ancestor recognizer) is now fully mitigated: the 60 synthesized gestures prove the present tree, the two-stage source guard with negative control at both chain ends proves the future tree, and the hardware checkpoint confirms it under real slop and velocity. No new network endpoint, auth path, file access or schema surface was introduced.

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness

- **Phase 14 is complete.** All five requirements (SURF-01, SUM-05, SUM-06, SAFE-02, RET-03) are now covered; T-14-02, the phase's one `high` threat, is fully discharged.
- **Phase 15 (Raised Keyboard)** inherits the mount-chain guard pattern directly usable as a template if the raised keyboard surface needs the same protection, and inherits `SummonHandle.dragLock`'s nullable, pill-free path for non-trackpad kinds (already proven in 14-03).
- **A redesign idea was raised and filed, not actioned:** `.planning/notes/2026-08-24-redesign-idea-phase-14.md` — a permanent top/bottom split layout (switchable keyboard/mouse below, several remotes above). This is a scope question for a future milestone, not a Phase 14/15 concern.
- **A non-blocking polish candidate was raised and filed, not actioned:** middle button (or all three L/M/R buttons) could be made larger on the raised pad's button bar, since gesture use dominates. Candidate for Phase 18 or a dedicated polish pass.
- **No blockers.**

## Self-Check: PASSED

Both task commits (`67a79ec`, `ae9a09f`) resolve in `git log --all`. Both files
(`app/remote_control/test/gesture_ancestor_guard_test.dart`,
`app/remote_control/test/shell/summon_trackpad_test.dart`) exist on disk with the
described content, confirmed by direct read during this plan's continuation.

---
*Phase: 14-raised-trackpad*
*Completed: 2026-08-16 (execution) / 2026-08-24 (hardware checkpoint)*
