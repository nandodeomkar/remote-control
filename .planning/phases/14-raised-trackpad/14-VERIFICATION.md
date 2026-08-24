---
phase: 14-raised-trackpad
verified: 2026-08-24T15:15:44Z
status: passed
score: 5/5 must-haves verified
behavior_unverified: 0
overrides_applied: 0
---

# Phase 14: Raised Trackpad Verification Report

**Phase Goal:** The trackpad is raised over any other screen and drives the PC cursor exactly as the full Trackpad screen does — the novel half of the milestone, with the gesture risk retired and nothing left welded down on the PC when it is dismissed
**Verified:** 2026-08-24T15:15:44Z
**Status:** passed
**Re-verification:** No — initial verification

## Goal Achievement

### Observable Truths

| # | Truth | Status | Evidence |
|---|-------|--------|----------|
| 1 | SURF-01 — the raised trackpad moves, clicks, scrolls and drags the PC cursor exactly as the full Trackpad screen does | ✓ VERIFIED | `lib/trackpad/summon_trackpad.dart` mounts the SAME `TrackpadCore` class the full Trackpad screen mounts (verified by reading the file — no forked engine, no second `Listener`). `test/shell/summon_trackpad_test.dart` "SURF-01/SC1: a pointer stream on the RAISED pad reaches sendMove" passes; middle-click case asserts exactly one `ClickMsg(button:'middle')`. Hardware checkpoint (14-04-SUMMARY.md) confirms right-click and two-finger scroll work identically on the raised pad, and explicitly confirms (owner's own words, item 3) "this is just a smaller version of the original fully featured trackpad and not a derivative of it." |
| 2 | SUM-05 — a 48dp drag handle offers a third dismiss route that assistive services can drive | ✓ VERIFIED | `lib/shell/summon_handle.dart` contains `kSummonHandleTargetKey`, `Semantics(button: true, ...)`, `excludeFromSemantics: true`, tap-only (`grep` for `onPan\|onVerticalDrag\|...\|Dismissible` returns 0 matches). Tests fire `SemanticsAction.tap` through the node's `SemanticsOwner` and assert the surface lowers; dead-width taps on both sides leave the surface raised. Hardware checkpoint item 4 confirms TalkBack behavior ("Works"). |
| 3 | SUM-06 — no gesture on the surface body dismisses it; 30 one-finger throws + 30 two-finger scrolls produce zero dismissals | ✓ VERIFIED | Two dedicated tests in `test/shell/summon_trackpad_test.dart` ("30 consecutive full-height downward one-finger cursor throws produce zero dismissals" and the two-finger equivalent) directly executed and pass, each asserting `raised.value` unchanged **inside** the loop body after every iteration, and the two-finger case asserts `RecordingService.scrolls` is non-empty (proves the gesture reached the wire, not vacuous). `test/gesture_ancestor_guard_test.dart` (source-scanning guard over the full mount chain `TrackpadCore → SummonTrackpad → SummonSurface → SummonShell`) executed directly and passes 3/3 cases, including the non-vacuity membership assertions. Hardware checkpoint item 6 confirms real-device gesture stress ("Works"). |
| 4 | SAFE-02 — dismissing the trackpad with drag-lock engaged releases the PC's left mouse button | ✓ VERIFIED | `lib/trackpad/trackpad_core.dart` contains `void dismissed()`, `void _flush()`, exactly 2 call sites of `_flush();` (one from `dismissed()`, one from `dispose()`), `_driver.reset()` inside `_flush`, and 5 occurrences of `_disposing` (field, dispose-assignment, guard). `summon_trackpad.dart` wires `TrackpadCoreState.dismissed()` through `SummonScope.onSurfaceDismissed` via a stable `GlobalKey`. CR-2 swap-cycle test and the "releases at gesture time, not 150ms later" test both pass. Hardware checkpoint item 5 confirms on real hardware, both dismiss routes. |
| 5 | RET-03 — the full Trackpad screen remains a meaningfully larger cursor surface than the raised one | ✓ VERIFIED | `kSummonTrackpadHeight = 336` in `summon_geometry.dart`, doc comment states `336 = 48 + 1 + 231 + 56` and explicitly records RET-03 as SATISFIED, citing the inherited Phase 13 hardware verdict (`13-UAT-RECORD.md:118-123`). `summon_geometry_test.dart` pins 231dp via arithmetic (D-14-02 case) rather than re-deriving the hardware question. Correctly not re-asked on the Phase 14 hardware checkpoint (14-04-SUMMARY.md explicitly records "RET-03 / Success Criterion 5 was correctly not re-asked"). |

**Score:** 5/5 truths verified (0 present-but-behavior-unverified)

### Required Artifacts

| Artifact | Expected | Status | Details |
|----------|----------|--------|---------|
| `app/remote_control/lib/trackpad/summon_trackpad.dart` | Raised trackpad content, one shared `TrackpadCore` mount | ✓ VERIFIED | Exists, contains `class SummonTrackpad`, `dotTile: kTrackpadDotTileWindow`, `height: 56`, `enabled: authed`; zero `floating_trackpad_window` imports; zero `ClipRRect\|boxShadow\|borderRadius` occurrences |
| `app/remote_control/lib/shell/summon_surface.dart` | `StatefulWidget` owning drag-lock, branches on kind | ✓ VERIFIED | `class SummonSurface extends StatefulWidget`, `ValueNotifier<bool> _dragLock`, branches to `SummonTrackpad(dragLock: _dragLock)` for the trackpad kind and passes `_dragLock` across to `SummonHandle` |
| `app/remote_control/lib/shell/summon_geometry.dart` | `kSummonTrackpadHeight = 336` with rewritten doc | ✓ VERIFIED | Confirmed by direct read; obsolete IME-height rationale gone, RET-03-satisfied rationale present |
| `app/remote_control/lib/shell/summon_handle.dart` | Working dismiss route + drag-lock pill | ✓ VERIFIED | `kSummonHandleTargetKey`, `kSummonDragLockPillKey`, `kSummonDragLockLabel = 'Drag locked'`, `_SummonDragLockPill`, tap-only recognizer confirmed |
| `app/remote_control/lib/trackpad/trackpad_core.dart` | `dismissed()` / shared `_flush()` seam | ✓ VERIFIED | Confirmed by grep — exact counts match acceptance criteria |
| `app/remote_control/test/shell/summon_trackpad_test.dart` | End-to-end + composition + SUM-06 test suite | ✓ VERIFIED | Exists; SUM-06 tests directly executed and pass |
| `app/remote_control/test/gesture_ancestor_guard_test.dart` | Source-scanning ancestor guard | ✓ VERIFIED | Exists; directly executed, 3/3 tests pass; mount-chain collection includes all three chain files, allowlist has exactly 2 entries neither of which is a chain file |

### Key Link Verification

| From | To | Via | Status | Details |
|------|----|----|--------|---------|
| `SummonSurface.build` | `SummonTrackpad` | `Expanded(child: SummonTrackpad(dragLock: _dragLock))` branched on `kind` | ✓ WIRED | Confirmed by direct read of `summon_surface.dart` |
| `SummonShellController.onSurfaceDismissed` | `TrackpadCoreState.dismissed()` | `GlobalKey<TrackpadCoreState>` registered in `didChangeDependencies`, identity-guarded de-registration in `dispose` | ✓ WIRED | Confirmed by direct read; matches SUMMARY claims exactly |
| `SummonHandle`'s `GestureDetector` | `SummonScope.of(context).lower()` | tap callback | ✓ WIRED | Confirmed by grep for `lower()` inside `summon_handle.dart`; SUM-05 tap test passes |
| `SummonSurface._dragLock` | `SummonHandle.dragLock` and `TrackpadCore.dragLock` | one notifier, passed across and down | ✓ WIRED | Confirmed by direct read — one source, two readers |
| Raised pad pointer stream | `ConnectionService.sendMove` | `TrackpadCore`'s raw `Listener` → `TrackpadDriver` → service | ✓ WIRED | `SURF-01/SC1` test directly asserts `RecordingService.moves` is non-empty after a driven pointer stream |

### Behavioral Spot-Checks

| Behavior | Command | Result | Status |
|----------|---------|--------|--------|
| SURF-01 end-to-end pointer→sendMove | `flutter test test/shell/summon_trackpad_test.dart` | 18 tests passed | ✓ PASS |
| SUM-06 one-finger 30x loop | (same run) "30 consecutive full-height downward one-finger cursor throws produce zero dismissals" | passed | ✓ PASS |
| SUM-06 two-finger 30x loop | (same run) "30 consecutive full-height downward two-finger scrolls produce zero dismissals" | passed | ✓ PASS |
| Gesture-ancestor source guard | `flutter test test/gesture_ancestor_guard_test.dart` | 3/3 passed | ✓ PASS |
| pubspec unchanged (zero new deps) | `git diff --exit-code -- pubspec.yaml pubspec.lock` | exit 0 | ✓ PASS |
| Full regression suite | `flutter test` (run once) | 1022/1022 passed, exit 0 | ✓ PASS |
| Static analysis | `flutter analyze --no-pub` | No issues found | ✓ PASS |

### Requirements Coverage

| Requirement | Source Plan | Description | Status | Evidence |
|-------------|-------------|--------------|--------|----------|
| SURF-01 | 14-01 | Raised trackpad drives PC cursor exactly as full screen | ✓ SATISFIED | See Truth #1 |
| SUM-05 | 14-03 | 48dp drag handle, third dismiss route, assistive-service drivable | ✓ SATISFIED | See Truth #2 |
| SUM-06 | 14-04 | No surface-body gesture dismisses the raised trackpad | ✓ SATISFIED (code) — ⚠️ REQUIREMENTS.md not updated | See Truth #3 and note below |
| SAFE-02 | 14-02 | Dismissing with drag-lock engaged releases PC's left button | ✓ SATISFIED | See Truth #4 |
| RET-03 | 14-01 | Full Trackpad screen remains meaningfully larger/more precise | ✓ SATISFIED | See Truth #5 |

**Orphaned requirements:** None. `.planning/REQUIREMENTS.md` traceability table maps exactly these 5 requirement IDs to Phase 14, and all 5 are covered by the four plans' `requirements:` frontmatter (14-01: SURF-01, RET-03; 14-02: SAFE-02; 14-03: SUM-05; 14-04: SUM-06).

**Documentation discrepancy found (non-blocking):** `.planning/REQUIREMENTS.md` line 32 still shows `- [ ] **SUM-06**` (unchecked) and its traceability table row (line 107) still reads `Pending`, even though SUM-06 is fully implemented, tested (60 synthesized gestures + source guard, all passing), and hardware-verified per `14-04-SUMMARY.md`. Every other plan in this phase (14-01, 14-02, 14-03) updated its own requirement's checkbox and traceability row as part of its `docs(NN-NN): complete ... plan` commit (confirmed via `git log -p -- .planning/REQUIREMENTS.md`); plan 14-04's completion commit (`a9f6df0`) only added the SUMMARY.md and did not touch REQUIREMENTS.md. This is a pure documentation-sync gap — the underlying functional truth is fully verified — but it should be closed before the milestone is marked complete, since a later reader of REQUIREMENTS.md would see SUM-06 as "Pending" for a phase this VERIFICATION.md is certifying as done.

### Anti-Patterns Found

None. Scanned all phase-touched files (`summon_trackpad.dart`, `summon_surface.dart`, `summon_geometry.dart`, `summon_handle.dart`, `trackpad_core.dart`, `summon_trackpad_test.dart`, `gesture_ancestor_guard_test.dart`) for `TBD|FIXME|XXX|TODO|HACK|PLACEHOLDER` — zero matches. No stub returns, no hardcoded empty data flowing to render, no debt markers.

### Human Verification Required

None outstanding. The phase's one blocking hardware checkpoint (14-04 Task 3) was already completed and approved by the owner on a release build against real hardware (`14-04-SUMMARY.md`), covering: overall feel, CR-1 buttons (answered "buttons fine"), middle-click/right-click/two-finger-scroll parity with the full Trackpad screen (explicitly confirmed as the same engine, not a derivative), handle dismiss + dead-width inertness, SAFE-02 drag-lock release via both dismiss routes, SUM-06 gesture-throw stress, and battery/keep-awake sanity. Per the task instructions, these items are treated as answered and were not re-asked.

### Gaps Summary

No functional gaps. All 5 phase requirements (SURF-01, SUM-05, SUM-06, SAFE-02, RET-03) are implemented, wired, tested (1022/1022 tests green, `flutter analyze` clean), and hardware-verified. The only finding is the non-blocking REQUIREMENTS.md documentation-sync gap described above (SUM-06's checkbox and traceability row not updated to reflect completion) — this is a one-line-and-one-table-row fix, not a rework of any delivered code, and does not affect the phase's goal achievement.

---

_Verified: 2026-08-24T15:15:44Z_
_Verifier: Claude (gsd-verifier)_
