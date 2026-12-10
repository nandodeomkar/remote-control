---
gsd_state_version: "1.0"
milestone: v1.1
milestone_name: The Summon Bar (Phases 13-18)
current_phase: 15
current_phase_name: Raised Keyboard
status: executing
stopped_at: Phase 15 executed (3/3 plans) — awaiting D-15-18 hardware checkpoint
last_updated: "2026-12-10T12:00:00.000Z"
state_head: 70588bc7b2af2ed5b25462bf46e610d7570bdecf
progress:
  total_phases: 6
  completed_phases: 2
  total_plans: 17
  completed_plans: 17
  percent: 33
last_activity: 2026-12-10
last_activity_desc: "Phase 15 (Raised Keyboard) PLANNED AND EXECUTED — 3 plans, 3 serial waves (15-01 shared KeyboardDeck extraction, behaviour-neutral, frozen panel/screen suites green; 15-02 the raised keyboard: persistent SummonKeyboardHost at shell scope owning the controller, IME node and an always-mounted hidden field in shell slot 3, transient SummonKeyboard deck in the surface, first-frame pad restore from keyboard.summonPad via PageController(initialPage:), E7 purge on dismiss; 15-03 SAFE-01 at every dismiss route, one-keyboard-at-a-time depth counter, D-15-08 BAR-03 relaxation, main suite + source guards). Suite 1029 -> 1073 green, flutter analyze clean, pubspec byte-unchanged, zero server/protocol change. Mutation-checked: SC3 post-frame restore, CR-1 tooltip wall, dismiss seam, F5 removePadding. CR-2 semanticLabel edit implemented (owner-declinable). New finding: the hidden field above the Navigator needs Overlay.wrap. Outstanding: D-15-18 hardware questions (183dp dead band, two-clock summon, 263dp pad / 432 height). GSD skills were unavailable in the executing session; artifacts follow the GSD formats by hand. Before that: Quick task 261201-mue COMPLETED — replaced the blue-tinted palette with true-neutral greys and a hand-written Material ColorScheme, reversing the palette clause of D-12 on the owner's daily-use verdict (the UI felt AI generated, purple bluish everything). kBg #0F0F0F, kSurface #181818, kHairline #2D2D2D, kText #E8E8E8, all R=G=B at the old tones; kMuted #6B7280 → #919191 so grey text passes WCAG AA on every surface (it failed at 3.67–3.96:1); kAccent #4C8DFF kept by owner choice. ColorScheme.fromSeed is gone and surfaceTint is transparent; theme_tokens_guard_test now fails if tinted greys, retired literals or a seeded scheme return. Suite 1022 → 1029 green, analyze clean, independently re-run by the orchestrator. On-device look is the owner's call (Key Decisions row Pending). Before that: Phase 15 UI design contract APPROVED — 15-UI-SPEC.md written and verified 6/6 (5 PASS, 1 non-blocking Visuals FLAG). Zero new colours, font sizes, gaps, icons, strings or dependencies: the phase re-composes shipped widgets into the 432dp slab Phase 13 pinned, via a shared KeyboardDeck extracted from the two existing mounts. Three conflicts resolved that no upstream doc states correctly — CR-1 (the Overlay-less tooltip crash reaches the DEFAULT Type pad on frame one, not just Arrows as 15-RESEARCH K-P1 claims: four of the seven kTypeExtrasCaps carry tooltip:, so TooltipVisibility(visible:false) is mandatory and the frame-one test must cover Type AND Arrows), CR-2 (closes OQ-4 and REVERSES its recommendation: KeyCap.build renders Icon(...) with no semanticLabel, so suppressing tooltips strips the only accessible name from EIGHT icon-only caps — fixed with one layout-neutral semanticLabel line, owner-declinable with a Phase 18 fallback), CR-3 (closes OQ-1, which 15-VALIDATION says blocks the SC1-D row: D-15-03 premise that nothing overflows is measurably false on device D — zero overflow for Type/Numpad at 101dp, bounded <=16 measured 11 for Arrows/Fn, painting downward into the chip row). UI-consideration probe (post-verification): 34 applicable, 34 resolved, 0 unresolved — 32 explicit, 1 backstop (E3 chip-row overflow -> Phase 18 CHIP-01/02), 1 dismissed with reason (E2 long-text). Element kinds author-confirmed via propose-then-confirm: nav ADDED to E2, static-content to E3/E5/E7; media REJECTED for E4/E5 and list-collection for E6 as classifier false positives. THE PROBE RAISED 11 CONSIDERATIONS THE AUTHORED TABLE MISSED, one of which is NEW SCOPE: E7 long-text — ImeDiffProducer._committed ACCUMULATES (onChanged ends with _committed = next; needsReseed fires only on a boundary backspace, never on length), and because Phase 15 keeps the host State MOUNTED across dismiss, the buffer lifetime becomes the whole APP SESSION where both shipped mounts bounded it to one panel-open — leaving a pairing PIN or password resident in _committed and in the live TextEditingController long after the surface is hidden. OWNER DECIDED: PURGE ON DISMISS — fire imeResetTick from the host visibility transition at the same call site D1 already requires for dismissed(), reusing the shipped atomic reseed. This REVISITS the explicit decision at keyboard_input_controller.dart:141 (deliberately does NOT fire imeResetTick), which was made when dismiss meant the docked panel collapsing; that doc comment must be updated too. Carried as planner item 7 of 7. Two smaller items for the planner: promote _kPanelChipRowHeight (64) and _kTabBarHeight (56) to public consts so the test-only summonPadHeight derives 263 from named constants; and the tab bar InkWell ripple is already invisible on all three mounts (inherited, explicitly NOT this phase bug). Three items are owner-visible at review: CR-2 shared-file edit, CR-3 correction to D-15-03 stated premise, and D-15-18 three blocking hardware questions. Next: /gsd-plan-phase 15. Before that: Phase 14 plan 03 (THE HANDLE BAND + DRAG-LOCK PILL, SUM-05) EXECUTED — the 48dp band Phase 13 shipped as inert chrome is now SUM-05's third dismiss route, and drag-lock finally has a signal the owner can see. THE RULE THE PHASE EXISTS FOR HELD: the GestureDetector is a DIRECT CHILD of the band's Row and a spatial SIBLING of the pad's raw Listener (which lives under the Expanded BELOW the band) — never an ancestor, so the 18dp-slop arena win against cursor motion that starts at 10dp cannot happen. Center became a Row of TWO EQUAL-FLEX Expanded dead widths around the SAME 48x48 box, so the target's rect is byte-identical to Phase 13's and an Expanded sizes from its constraints rather than its child — which is what makes the pill unable to displace it. SC4 is a direct falsifiable read: Semantics(button, 'Dismiss', onTap) over a GestureDetector with excludeFromSemantics yields exactly ONE node carrying role + label + SemanticsAction.tap, and the test fires that action through the node's own SemanticsOwner and asserts the surface lowered. Both dead widths stay inert (asserted at BOTH edges). The pill is the retiring window's, re-homed with exactly three changes: horizontal padding 10 -> 12 (24dp tall, on grid), the label promoted to kSummonDragLockLabel, and the scale-down wrapper NOT ported (CR-3 — under the widget-test font the pill measures ~172dp against ~107dp on device, and a wrapper added to silence a phantom overflow shrinks a label the owner reads fine). CR-2 is now asserted AT THE PIXEL, closing 14-02's notifier-only half. THREE DEVIATIONS, all recorded: (1) Rule 3 — summon_shell_test located the surface's content box by Expanded INDEX, which the band's two new dead widths broke; replaced with a band-EXCLUDING finder rather than an index bump, so it cannot re-break the day either subtree gains a flexible child. (2) Rule 1 — the plan's acceptance asked for ABSOLUTE Rect equality across all three states including the keyboard kind, which is unsatisfiable: the keyboard rides the 432dp slab against the trackpad's 336dp, so its band starts 96dp higher BY DESIGN. Split along the axis it is actually about — absolute across the two trackpad states, band-relative across all three. (3) Rule 2 — the pill's inertness case was VACUOUS as specified (a Container hit-tests nothing, so the tap does nothing with or without IgnorePointer); the wrapper is now also pinned structurally. TWO TOOLING TRAPS WORTH CARRYING TO 14-04: three acceptance criteria are SOURCE GREPS, and a doc comment that quotes the banned token (FittedBox, AnimatedOpacity, Dismissible) trips its own guard — the file now DESCRIBES rather than spells them and records why; and two of the plan's literal API spellings (SemanticsData.hasFlag, binding.pipelineOwner) are DEPRECATED in Flutter 3.44 and analyze as info, so a run that only checked tests would have shipped two new analyzer issues into a project whose standing bar is zero. All four new regression claims were MUTATION-CHECKED, not trusted green: full-band GestureDetector, IgnorePointer -> SizedBox, Expanded(flex: 2), and deleting _driver.reset() each turned exactly one case red. Suite 1009 -> 1017 green, flutter analyze clean, pubspec byte-unchanged, mouse_buttons.dart untouched (CR-1). Next: /gsd-execute-phase 14 --wave 4 (the 30x SUM-06 gesture loops plus the source-scanning gesture-ancestor guard, ending in a blocking hardware checkpoint). Before that: Phase 14 plan 02 (SAFE-02 DISMISS FLUSH) EXECUTED — SAFE-02 is now a thing the code NAMES rather than an emergent property of unmount policy: TrackpadCoreState.dismissed() shares ONE idempotent private _flush() with dispose(), and idempotence is INHERITED (TrackpadDriver.reset() clears the _dragLocked the guard reads and is itself guarded) rather than bought with a second flag that could drift. reset() is inside the shared body specifically to fix CR-2 — TrackpadDriver.dispose() fires no callbacks by design, so without it a swap-back renders a 'Drag locked' pill for a button the PC does not hold, to the one person who is looking at the laptop and not the phone. The seam is wired from SummonShellController.onSurfaceDismissed through a GlobalKey<TrackpadCoreState>, registered in didChangeDependencies and de-registered ONLY behind identical() — the seam is a SINGLE SLOT and on a swap Flutter runs the incoming widget's didChangeDependencies BEFORE the outgoing widget's dispose, so an unguarded clear would erase Phase 15's keyboard handler the instant the trackpad left. Release lands AT THE GESTURE, asserted one frame after the lower tap and before kSummonLowerDuration elapses, not 150ms later. summon_shell.dart changed by COMMENTS ONLY (D-14-12, D-14-13; the plan's own grep for non-comment added lines returns 0) — _onRaiseStatus already WAS the unmount, so recording it was correct and re-implementing it would have been the error. TWO HAZARDS THE PLAN DID NOT PREDICT: (1) the two-key collision — TrackpadCore already carried kSummonTrackpadPadKey and a widget has ONE key, so the pad key moved onto a KeyedSubtree proxy (no render object, so every existing find.byKey rect/gesture read still resolves to the same Listener); (2) summon_motion_test.dart case 5 OWNED the dismiss seam production then took over — it wrote controller.onSurfaceDismissed = log.add, and from this plan on SummonTrackpad overwrites that on every mount AND at the START of every swap; the spy now INTERPOSES (wraps the live handler and forwards) and is re-installed at each mount point, because a naive one-time chain would have gone green while recording nothing. D-14-16 deviates from its locked mechanism, substance intact: asserted on the process-wide keepAwake singleton instead of an injected KeepAwake spy, because SummonShell constructs SummonSurface itself so there is no injection route without adding a parameter to two widgets purely for a test — and the singleton IS the object a running Presenter shares, so it tests the real collision. activeCount returns to 1, asserted equals(1) and explicitly NOT equals(0). Task 3's cases were MUTATION-CHECKED rather than trusted green (they pin an implementation that already existed): deleting _driver.reset() and emptying dismissed() each turned the CR-2 and timing cases red. Suite 998 -> 1009 green, flutter analyze clean, pubspec byte-unchanged. NOTE: the executor agent was killed by a session usage limit immediately after writing SUMMARY.md; all four task commits had already landed, and the orchestrator closed out the plan after independently re-running the full suite (1009 green, exit 0) and flutter analyze (no issues) rather than trusting the dead agent's report. Before that: Phase 14 plan 01 (TRACER) EXECUTED — the raised surface now mounts the SAME TrackpadCore the full Trackpad screen mounts, and a pointer stream on it reaches sendMove end to end through the real shell. kSummonTrackpadHeight 280 -> 336 so the 231dp of pad the owner judged on hardware survived the L/M/R bar; the formula was NOT forked. RET-03 is closed IN THE SOURCE (the constant doc states the inherited verdict) and was not re-derived. Suite 998 green, analyze clean, pubspec byte-unchanged. THE TRACER EARNED ITS KEEP: MouseButtonsBar crashed the surface on frame one (RawTooltip needs an Overlay ancestor; SummonShell sits at MaterialApp.builder so the surface layer is a SIBLING of the Navigator) — fixed with TooltipVisibility(visible: false), and any later Material widget on this surface needing an overlay (DropdownButton, PopupMenuButton, SnackBar) will hit the same wall. Two suites went red the plan did not predict: the SUM-02 hit-testing case (its centred body target was swallowed by the 56dp-taller slab) and the analyzer (two suites shadowed the reliable recorder promoted into the shared harness) — both repaired, not reverted. Before that: Phase 14 (Raised Trackpad) PLANNED — 4 plans, 4 serial waves, tracer-first (14-01 leads with a type=tracer slice). Research deliberately SKIPPED per ROADMAP ('the gesture rule is already recorded and implemented in this codebase'), so there is no 14-RESEARCH.md and no 14-VALIDATION.md; validation requirements were authored directly into task acceptance_criteria and must_haves instead. Wave split: 14-01 surface mounts and drives the cursor (SURF-01, RET-03) — kSummonTrackpadHeight 280 → 336; 14-02 the dismiss flush (SAFE-02) — TrackpadCoreState.dismissed() sharing one idempotent private flush with dispose(); 14-03 the 48dp handle and drag-lock pill (SUM-05); 14-04 the 30x gesture loops plus a source-scanning gesture-ancestor guard (SUM-06), ending in a blocking hardware checkpoint. Plan-checker passed on iteration 2: iteration 1 returned 2 blockers + 7 warnings, all fixed with no regressions. The substantive blocker was that the ancestor guard scanned only TrackpadCore-mounting files, so summon_surface.dart — the exact file where 14-01 inserts the Expanded, and where an ancestor GestureDetector would silently nudge the PC cursor — was never scanned; the guard now walks the full mount chain (TrackpadCore/SummonTrackpad/SummonSurface) with a doubled negative control. Gates: 5/5 requirements, 17/17 CONTEXT decisions. Two planning-tool hazards hit and worked around: the decision-coverage parser is single-line and silently failed on 5 wrapped/second-colon D-NN bullets (reformatted in 14-CONTEXT.md, presentational only — it then revealed a REAL gap, D-14-00 uncited in any scanned surface, now cited in 14-01's must_haves), and state.planned-phase again wrote only total_plans while silently rewriting percent, leaving status/Current Position to be hand-edited. Before that: Phase 14 UI design contract approved — 14-UI-SPEC.md written and verified 6/6 (5 PASS, 1 non-blocking Spacing FLAG, since applied). Zero new tokens, glyphs, packages or measurements: the phase re-composes shipped widgets into the slab Phase 13 left empty. Four conflicts resolved that no upstream doc names — CR-1 (40dp L/M/R buttons, knowing exception + one UAT line), CR-2 (a real defect: a stale 'Drag locked' pill survives a swap-back; the shared flush must route through TrackpadDriver.reset()), CR-3 (pill fits the dead width with no FittedBox; pill tests must drive 411dp), CR-4 (pad is the first flexible child above a fixed 56dp bar — assert contentHeight − 56 > 0). UI-consideration probe: 18 applicable, 18 resolved explicit, 0 unresolved, after correcting the classifier's spurious form/list-collection tags on the gesture surfaces. Before that: Phase 14 context gathered — 14-CONTEXT.md, 16 decisions across four areas. Headline: the L/M/R bar rides the raised surface (middle click has no gesture), so kSummonTrackpadHeight grows 280 → 336 to protect the 231dp of pad the owner judged on hardware. RET-03 is inherited SATISFIED and must not be re-derived. Two stale upstream claims corrected in CONTEXT (ROADMAP's 363px pad figure; the deferred SafeArea GAP item). Before that: Phase 13 CLOSED — verified passed-with-concerns (10/10 requirements, 5/5 success criteria, 0 blocking gaps), all six hardware UAT items observed and no constant tuned. Shipped v1.7.0 (pre-release) and v1.7.1 (Latest, auto-updatable)"
---

> ✅ **2026-08-08 — THE 100% IS NOW REAL.** It stopped being a file count on
> 2026-08-08: the PC self-update was observed working end to end on hardware
> (`1.6.2` → `1.6.3`, three seconds spawn-to-back-up), the extension reloaded
> itself and the phone reconnected on its own. **SC5 and SC7 are observed met**,
> `12-18-SUMMARY.md`'s `requirements-not-met` is empty, and `todos/pending/` is
> empty. Recorded by quick `260808-waa`.
>
> The history is kept below deliberately. For eight weeks this counter read 100%
> while `12-18-SUMMARY.md` carried `## Self-Check: FAILED` — **a SUMMARY on disk
> is not an outcome**, and the lesson survives the defect that taught it.

# Project State

## Project Reference

See: .planning/PROJECT.md (updated 2026-08-12 after starting milestone v1.1)

**Core value:** Phone controls the laptop over WiFi with zero friction: instant cursor response, full keyboard, and the control-center extras — all free.
**Current focus:** Phase 15 — Raised Keyboard (executed, awaiting hardware checkpoint). v1.1 The Summon Bar: trackpad and keyboard raised in place from a permanent bottom bar on every screen. Design: `notes/summon-bar-trackpad-keyboard.md`.

**Where v1.0 went:** the milestone record is `.planning/MILESTONES.md`; the full
phase detail, requirements and audit are under `.planning/milestones/`, including
all 12 phase directories at `milestones/v1.0-phases/`.

## Current Position

Phase: 15 — Raised Keyboard
Plan: 3 of 3 executed (15-01, 15-02, 15-03)
Status: Awaiting D-15-18 hardware checkpoint — the owner answers three questions on the
release build (183dp dead band above Type extras; does summon read as one motion with the
IME on its own clock; is 263dp of pad / 432 total enough for Numpad and Fn). Record in
`phases/15-raised-keyboard/15-UAT-RECORD.md`, then verify and close the phase.
Suite 1073 green, `flutter analyze` clean, pubspec byte-unchanged.
Plans were written and executed in one session without a separate plan-checker pass (GSD
skills unavailable there); deviations are recorded in each 15-0N-SUMMARY.md.

Prior: Phase 13 (Summon Shell & Bar) — ✅ COMPLETE and VERIFIED (2026-08-15). 10 of 10 plans.
`13-VERIFICATION.md` — **passed with concerns**, 10/10 requirements, 5/5 success criteria,
**0 blocking gaps**. Suites re-run by the verifier rather than quoted: 991 green,
`flutter analyze` clean.

**All six hardware UAT items observed, and NOT ONE CONSTANT WAS TUNED** — six values shipped
from arithmetic and every one survived a real device, judged on the release (AOT) build.
`RET-03 is SATISFIED`: the owner confirms the full-screen Trackpad is still clearly the
larger surface, so **Phase 14 inherits a verdict where CONTEXT explicitly warned it must not
assume one**, and Phase 17 may move the hub tiles on its strength. Phase 15 gets a confirmed
432dp box, not a provisional one.

Four non-blocking concerns are recorded in the verification. The instructive one: the
coverage gap this phase's UAT reported was **wrong as first filed** — `expectFooterAboveBar`
(`test/shell/summon_shell_test.dart:817`) already pins the Browser footer above the bar, and
13-08 shipped it before the UAT ran. The corrected, narrower gap is that no *generic* guard
stops a FUTURE bottom-pinned screen from omitting its `SafeArea`. Phase 14/15 must read the
correction in `deferred-items.md` before acting, or they will rewrite a test that exists and
miss the real exposure.

Shipped during this phase: **v1.7.0** (pre-release, owner UAT) and **v1.7.1** (Latest,
auto-updatable — carries the tray-flyout sizing fix from quick task 260815-a27).
The keyboard icon is now disabled for exactly as long as a local text field holds focus,
by a predicate that is a property of the FOCUSED NODE and names no screen — so the
pairing sheet, both device-list fields and any future screen that grows a field are all
covered with nothing to remember. The milestone's original predicate (gate on the focused
node being absent) is falsified in the suite: focus reverts to the root scope, so that
version would have shipped a permanently dead button. Phase 15's escape ships today —
reference identity against the shell's own hidden IME node — so a raised keyboard cannot
disable the affordance that dismisses it. The bar is also gone entirely on the QR scanner,
depth-counted at one mount site. ONE FRAMEWORK CORRECTION, recorded rather than hidden:
the suppressor cannot mutate the shell's notifier inline at either lifecycle edge —
`initState` runs mid-build and `dispose` runs under `finalizeTree`'s `lockState`, and the
bar's layer is a SIBLING subtree — so both edges apply in a post-frame callback. The cost
is one frame at each boundary and neither is observable (on push the incoming route is
still fully off the viewport; on pop the bar returns after the screen has gone), which is
asserted frame-by-frame rather than assumed

> **Phase numbering continues from v1.0.** v1.1 runs Phases **13-18**; it does not
> reset to 1. The `total_phases: 6` in frontmatter counts v1.1's phases only.

## Performance Metrics

**Velocity:**

- Total plans completed: 39 (the per-phase table below is partial — it only
  counts the phases whose summaries carried duration frontmatter)

- Average duration: -
- Total execution time: 0.0 hours

**By Phase:**

| Phase | Plans | Total | Avg/Plan |
|-------|-------|-------|----------|
| 01 | 8 | - | - |
| 05 | 7 | - | - |
| 06 | 7 | - | - |
| 07 | 13 | - | - |
| 14 | 4 | - | - |

**Recent Trend:**

- Last 5 plans: -
- Trend: -

*Updated after each plan completion*
| Phase 01 P01 | 10min | 3 tasks | 23 files |
| Phase 01 P02 | 10min | 2 tasks | 24 files |
| Phase 01 P03 | 6min | 2 tasks | 2 files |
| Phase 01 P04 | 13min | 2 tasks | 4 files |
| Phase 01 P05 | 12min | 2 tasks | 3 files |
| Phase 01 P06 | 13min | 2 tasks | 4 files |
| Phase 01 P07 | 16min | 2 tasks | 0 files |
| Phase 01 P08 | 18min | 3 tasks | 13 files |
| Phase 02 P01 | 45min | 3 tasks | 8 files |
| Phase 02 P02 | 28min | 3 tasks | 31 files |
| Phase 02 P03 | 11min | 3 tasks | 10 files |
| Phase 02 P04 | manual | 1 task | 1 file |
| Phase 03 P02 | 8min | 2 tasks | 4 files |
| Phase 03 P03 | 8min | 2 tasks | 4 files |
| Phase 03 P01 | 15min | 3 tasks | 17 files |
| Phase 03 P04 | 11min + checkpoint | 3 tasks | 8 files |
| Phase 03 P05 | ~25min (2 sessions) | 2 tasks | 5 files |
| Phase 03 P06 | 17min | 3 tasks | 6 files |
| Phase 04 P01 | 10min | 2 tasks | 3 files |
| Phase 04 P03 | 16min | 3 tasks | 7 files |
| Phase 04 P02 | 6min | 2 tasks | 4 files |
| Phase 04 P04 | 25min (2 sessions) | 3 tasks | 6 files |
| Phase 04 P05 | 18min | 3 tasks | 6 files |
| Phase 04 P06 | 13min | 3 tasks | 8 files |
| Phase 04 P09 | 3min | 2 tasks | 2 files |
| Phase 04 P10 | 11min | 2 tasks | 2 files |
| Phase 05 P01 | 7min | 3 tasks | 14 files |
| Phase 05 P02 | 8min | 3 tasks | 5 files |
| Phase 05 P03 | 9min | 2 tasks | 6 files |
| Phase 05 P04 | 12min | 2 tasks | 4 files |
| Phase 05 P05 | 12min | 3 tasks | 8 files |
| Phase 05 P06 | ~7min | 2 tasks | 5 files |
| Phase 05 P07 | ~20min | 2 tasks | 5 files |
| Phase 06 P01 | ~20min | 3 tasks | 12 files |
| Phase 06 P02 | 25min | 3 tasks | 7 files |
| Phase 06 P03 | ~30min | 3 tasks | 8 files |
| Phase 06 P04 | ~30min | 3 tasks | 11 files |
| Phase 06 P05 | ~30min | 3 tasks | 6 files |
| Phase 07 P01 | 4min | 2 tasks | 1 files |
| Phase 07 P02 | 15min | 2 tasks | 6 files |
| Phase 07 P03 | 8min | 3 tasks | 5 files |
| Phase 07 P09 | 12min | 3 tasks | 5 files |
| Phase 07 P04 | 5min | 2 tasks | 1 files |
| Phase 07 P05 | 12min | 3 tasks | 6 files |
| Phase 07 P10 | ~30min | 2 tasks | 18 files |
| Phase 07 P11 | ~20min | 2 tasks | 3 files |
| Phase 07 P06 | ~50min | 3 tasks | 6 files |
| Phase 07 P12 | 25min | 2 tasks | 8 files |
| Phase 07 P07 | ~15min | 2 tasks | 6 files |
| Phase 07 P13 | ~20min | 2 tasks | 8 files |
| Phase 07 P08 | ~55min | 2 tasks | 7 files |
| Phase 08 P01 | 9min | 2 tasks | 4 files |
| Phase 08 P02 | 22min | 3 tasks | 5 files |
| Phase 08 P03 | ~12min | 2 tasks | 2 files |
| Phase 08 P04 | ~10min | 2 tasks | 2 files |
| Phase 08 P05 | 12min | 2 tasks | 2 files |
| Phase 08 P06 | ~15min + UAT | 2 tasks | 5 files |
| Phase 09 P01 | 6min | 3 tasks | 5 files |
| Phase 09 P02 | 2min | 2 tasks | 2 files |
| Phase 09 P03 | 8min | 2 tasks | 3 files |
| Phase 09 P04 | 12min | 2 tasks | 2 files |
| Phase 09 P05 | 4min | 2 tasks | 0 files |
| Phase 09 P06 | 5min | 2 tasks | 0 files |
| Phase 09 P09 | 18min | 3 tasks | 32 files |
| Phase 10 P01 | 7min | 2 tasks | 3 files |
| Phase 10 P02 | 14min | 3 tasks | 5 files |
| Phase 10 P04 | ~14min | 2 tasks | 4 files |
| Phase 10 P05 | ~17min | 2 tasks | 2 files |
| Phase 11 P01 | 22min | 3 tasks | 17 files |
| Phase 11 P02 | 23min | 3 tasks | 5 files |
| Phase 11 P05 | 7min | 3 tasks | 2 files |
| Phase 11 P07 | 5min | 3 tasks | 2 files |
| Phase 11 P03 | 7min | 3 tasks | 3 files |
| Phase 11 P06 | 6min | 3 tasks | 2 files |
| Phase 11 P08 | 18min | 3 tasks | 5 files |
| Phase 11 P04 | 14min | 2 tasks | 5 files |
| Phase 11 P09 | 8min | 3 tasks | 5 files |
| Phase 11 P10 | 12min | 3 tasks | 3 files |
| Phase 11 P11 | 35min | 3 tasks | 2 files |
| Phase 12 P01 | 35min | 3 tasks | 2 files |
| Phase 12 P02 | 30min | 3 tasks | 16 files |
| Phase 12 P09 | 25min | 3 tasks | 3 files |
| Phase 12 P03 | 45min | 3 tasks | 5 files |
| Phase 12 P10 | 42min | 2 tasks | 7 files |
| Phase 12 P11 | 32min | 3 tasks | 4 files |
| Phase 12 P12 | 18min | 3 tasks | 9 files |
| Phase 12 P14 | 35min | 3 tasks | 5 files |
| Phase 12 P18 | 7h 15m | 4 tasks | 4 files |
| Phase 13 P01 | 50m | 3 tasks | 6 files |
| Phase 13 P02 | 70m | 3 tasks | 9 files |
| Phase 13 P03 | 55m | 2 tasks | 3 files |
| Phase 13 P05 | 45m | 2 tasks | 2 files |
| Phase 13 P06 | 40m | 2 tasks | 3 files |
| Phase 13 P07 | 35m | 2 tasks | 9 files |
| Phase 13 P08 | 50m | 2 tasks | 3 files |
| Phase 13 P04 | 45m | 2 tasks | 1 files |
| Phase 13 P09 | 25m | 2 tasks | 6 files |
**Per-Plan Metrics:**

| Plan | Duration | Tasks | Files |
|------|----------|-------|-------|
| Phase 14 P01 | 23min | 3 tasks | 8 files |
| Phase 14 P03 | 35min | 3 tasks | 4 files |

## Accumulated Context

> This section spans all of v1.0 and is kept deliberately: several entries are
> live constraints for whatever comes next (the ship-server-with-APK rule, the
> stale `protoVersion` the client advertises, the presenter F5 limitation). The
> canonical decision-outcome table now lives in PROJECT.md ## Key Decisions;
> this is the working log behind it.

### Roadmap Evolution

- Phase 8 added: Floating trackpad bubble — replace quick-bar with draggable bubble + floating trackpad window (spec: docs/superpowers/specs/2026-07-15-trackpad-bubble-design.md)
- Phase 10 added: Keyboard rethink + Shortcuts tile — full-screen swipeable keyboard pads (Type w/ system IME + slim extras row, Arrows, Numpad, Fn) with persistent modifier chips + bottom tabs replacing the bottom-docked panel/switcher; new Shortcuts hub tile of one-tap Windows shortcut buttons (show desktop, snip/screenshots, task manager, explorer, settings, snap, refresh, tabs, find, zoom, edit ops) via existing key tap+mods path; keymap.rs CLIENT_KEY_CODES + Dart mirror extended (letters, PrintScreen, etc). Excluded by user: Alt+Tab (Apps remote exists), Win+L lock, Ctrl+Alt+Del (uninjectable)
- Phase 9 added: UI refinement to design prototype — visual pass across all screens to match the Claude Design handoff (spec: docs/superpowers/specs/2026-07-16-ui-refinement-prototype/Prototype.dc.html). User-decided: dot-grid trackpad texture only — NO fake cursor dot, NO tap ripple. Palette untouched (7 D-12 tokens already byte-identical to prototype).
- Phase 12 added: In-App Updates — a "check for updates" surface that self-updates all three components (Flutter app, Windows server, browser extension), driven from the phone. Design spec approved 2026-08-01: `docs/superpowers/specs/2026-08-01-in-app-updates-design.md` (commit 3e0135f) — read it before planning; its Decisions table IS the acceptance surface. LOCKED decisions: (a) a second, PUBLIC repo `nandodeomkar/remote-control-releases` holds the 3 release assets so no auth token ships inside any artifact — the private repo keeps source and `.planning/`; (b) the phone is the control surface for all three, PC settings keeps a fallback check; (c) one unified `X.Y.Z` across `server-windows/Cargo.toml`, `pubspec.yaml`, and `extension/manifest.json`, with NO update manifest file — the public releases API already returns tag, asset names, and per-asset sha256 `digest`; (d) protoVersion 1.7 → 1.8 adds `update.check` / `update.status` / `update.apply` / `update.progress` plus srv→ext `ext.reload`; (e) the server resolves asset URL + hash itself from a compiled-in constant and NEVER accepts one from the wire (a wire-supplied URL is RCE on the PC — this is not negotiable for convenience); (f) PC apply = silent Inno install + detached relaunch helper + an `update-result.json` marker read at startup, because the process that would report a failed install has already exited; (g) the extension rides the installer (it is already bundled at `{app}\extension`) and reloads in place via `chrome.runtime.reload()`, guarded to one attempt per target version per process run. Entry-scan notes for planning, NOT locked: new deps look like `ureq` 3.3 server-side (blocking + rustls, off the tokio runtime like the other worker threads) and `crypto` app-side (Dart has no built-in sha256); the Android install channel should mirror the hand-written `platform/multicast_lock.dart` MethodChannel pattern rather than take a plugin. Sequencing constraint: `tools/release.ps1` and the mirror repo come FIRST — nothing client-side is testable end-to-end until a real release exists to check against. Owner action outstanding: the public mirror repo does not exist yet and must be created by the owner. Known one-time cost: every already-installed client predates this, so the first upgrade onto it is still a manual install for both users.
- Phase 11 added: Browser bookmarks — view the PC browser's bookmarks on the Browser tile, open one in a new tab, and star/unstar the current tab. Extends the existing Tab Bridge extension leg (SPEC §15) with a `bookmarks` permission and a new `bm.*` phone-facing family (proto minor bump 1.6 — 1.0–1.5 clients stay accepted). Entry-scan notes for planning, NOT locked decisions: (a) the §7 "no `url` ever crosses the phone-facing wire" invariant is preserved by keeping URL resolution extension-side — the phone sends `bm.open {id}` and the extension does `bookmarks.get(id)` → `tabs.create({url})`; (b) a full flattened `bm.state` push snapshot mirrors `tabs.state`, avoiding request-correlation machinery on the push-only ext leg, but needs node/title caps against the 56 KB frame budget; (c) the bookmarks-bar parent for new bookmarks must be resolved via `getTree()`, not the hardcoded id `"1"`; (d) a per-TabEl `bookmarked` flag would drive the star state; (e) tab rows already spend tap-down (activate), long-press and swipe (close), so a star needs a trailing button, not another row gesture. Open scope questions for discuss-phase: whether `bm.remove` (destructive, no undo) is in v1 at all, and Tabs/Bookmarks segmented control vs a separate screen.

**v1.1 The Summon Bar — roadmapped 2026-08-13 (Phases 13-18, 6 phases, 25/25 requirements mapped).**
Derived from `research/SUMMARY.md` `## Implications for Roadmap`; grouping and ordering
adopted as written, phase numbers continued from v1.0 rather than reset.

- Phase 13 added: **Summon Shell & Bar** — `SummonShell` at `MaterialApp.builder`, the two-icon bar on every screen incl. the hub, `SummonBackGuard`, the derived inset arithmetic + `kSummonBarHeight = 56`, the rehomed `UipiBanner` slot, the unconditional hidden IME field, and a correctly-sized **empty** overlay. Covers BAR-01..05, SUM-01..04, MOT-01. **Opens with the D5 spike:** `PopScope` registers with the enclosing `ModalRoute`, and above the Navigator there is no route — so a shell-level `PopScope` is a silent no-op. If the per-route guard does not intercept back, the host shape changes, and this is the cheapest place to find out. Research flag: **yes**
- Phase 14 added: **Raised Trackpad** — the novel half (no prior art, all the gesture risk, no IME entanglement), unmount-on-dismiss, `TrackpadCoreState.dismissed()` for the drag-lock flush, the 48dp handle as a `Listener` **sibling**, visibility-driven keep-awake. Covers SURF-01, SUM-05, SUM-06, SAFE-02, RET-03. Carries SUM-06's falsifiable form verbatim. Research flag: no
- Phase 15 added: **Raised Keyboard** — extracted `KeyboardDeck`, `summonPadProvider` (a **third** pad key), controller at shell scope, `summonPadHeight`, synchronous pad restore landing on frame one. Covers SURF-02..04, SAFE-01. **D1: SAFE-01 is NOT already satisfied** — `dismissed()` has exactly one call site in `lib/` and `KeyboardScreen` never calls it. **D6: pad restore is uncovered by any test** and depends on `PageStorage` rather than explicit code. Research flag: **yes**
- Phase 16 added: **Bubble Retirement** — deletion of `TrackpadBubble`, `FloatingTrackpadWindow`, `BubbleScaffold`, `window_position.dart`, `bubble_position.dart`, `kBubbleSize`/`kBubbleEdgeInset`/`_bubbleAnchor`; 4 test suites deleted, `bubble_scaffold_test.dart` rewritten into `summon_shell_test.dart`; the orphaned-prefs decision recorded. Covers RET-01, SAFE-03. **D3: `bubble_scaffold.dart:181` is the ONLY production mount of `UipiBanner`** — deleting the scaffold without rehoming it silently deletes the SRV-05 advisory from the product and no test catches it. That is why SAFE-03 is in this phase and not Phase 13. Sequenced after Phase 14 so the owner never loses fast trackpad access. Research flag: no
- Phase 17 added: **Hub Tiles & Bar Identity** — `SummonSurface` + `activeSurfaceProvider`, `HubTileSpec.showBubble` deleted, Trackpad and Keyboard moved to the **end** of `kHubTiles` (neither deleted). Covers RET-02. **D4: `test/hub/hub_screen_test.dart:22-35` carries an unlisted order pin whose rationale is already stale** — it will fail for the right reason with a wrong explanation, which is exactly how a migration gets "fixed" by re-pinning Trackpad to index 0 and quietly reverting RET-02. Kept as its own phase against the one-requirement compression heuristic, deliberately. Research flag: no
- Phase 18 added: **Chip Row & Measured Motion** — covers CHIP-01, CHIP-02, MOT-02. **C6: opens with VERIFICATION, not implementation** — the 7.3px is measured under the widget-test font (`Shift` = 5 x 16px = 80dp in a 74dp cell) and may not exist with the shipped face; "no fix needed" is a legitimate outcome. **D2: the tripwire is at `test/trackpad/trackpad_screen_test.dart:291-304`, NOT in a keyboard suite**, and it is INVERTED (`expect(overflows, greaterThan(0))`) — when the row is fixed that test fails, and the failure is the PASS signal. Research flag: no

Milestone-wide constraints recorded in ROADMAP.md: **zero new dependencies**
(`pubspec.yaml` unchanged — a plan proposing to edit it has drifted); no server,
protocol or extension change; and **not** an IME-style resize contract (nothing on the
phone is the input target, so there is no field to keep visible).

### Decisions

Decisions are logged in PROJECT.md Key Decisions table.
Recent decisions affecting current work:

- [Roadmap]: Research phases 1+2 merged into Phase 1 (protocol contract + server core — both pure foundation); control-center split into Phase 5 (thin key-macro executors) and Phase 6 (fiddly push-driven Apps/Clipboard)
- [Roadmap]: Phase 2 is a hard gate — <30ms cursor budget on real WiFi must pass before Phase 3, else transport decision (UDP channel) is revisited
- [Roadmap]: Two spec amendments from research are wire-format decisions settled in Phase 1: challenge-response auth (HMAC-SHA256 of server nonce) and diff-ops text messages (IME-safe)
- [Roadmap]: REQUIREMENTS.md said "36 total" but contains 38 REQ-IDs; coverage corrected to 38/38
- [Phase ?]: Auth construction locked: HMAC key = SHA-256(raw token), message = nonce bytes — verifiable from stored hash; fixes design spec §4 unimplementable literal text
- [Phase ?]: 05-auth-proof.json macHex computed by independent .NET crypto — cross-language byte-identity anchor for Rust and Dart codecs
- [Phase ?]: Nonfinite binary fixture uses canonical quiet NaN bits 0x7fc00000 per plan (not .NET's negative-NaN variant)
- [Phase 01]: Enum-valued wire fields (button/action/reason) are plain Strings in codec payload structs: codec stays value-lenient (version-2 hello must decode), semantic validation lives in the router
- [Phase 01]: Canonical-form serde attributes (skip_serializing_if on every Option field) locked in Wave 2 so Plan 03 encode round-trip needs no struct changes
- [Phase 01]: Every todo!() body names its implementing plan (01-03..01-06) so red-test panics identify the responsible wave
- [Phase 01]: encode_msg always emits p (as {} for empty payloads): fixture expect envelopes carry p unconditionally, overriding the plan's omit-empty-p wording
- [Phase 01]: MissingField is reserved for payload-level required fields; envelope-level serde failures map to BadJson
- [Phase 01]: rand 0.10 renamed RngCore → Rng at crate root; hmac 0.13 requires explicit KeyInit import for new_from_slice (RESEARCH snippets predate these majors)
- [Phase 01]: pending_power uses tokio::time::Instant so start_paused tests drive the 10s confirm window; mismatched confirm clears the pending action (single-shot take)
- [Phase 01]: Router drops semantic-invalid values silently (bad button/action/mods, setvol > 100): SPEC defines no err code for bad enum values and inventing one creates a probing surface
- [Phase 01]: Post-auth JSON decode errors reply err{internal} and keep the connection; SPEC err table defines no decode-failure code, pre-auth decode errors stay silent per SPEC section 6
- [Phase 01]: Unparseable protoVersion major treated as versionMismatch (err + close) per D-06 reject-by-default; session FSM owns hello/pin/auth and ignores post-auth handshake replays
- [Phase 01]: Zero-Windows-deps verified against Linux target tree: windows-sys on the host tree is tokio/mio/socket2 platform plumbing only
- [Phase 02]: Default WebSocket port 17777 with RC_PORT env override (spec names no numeric default; settings UI is Phase 7)
- [Phase 02]: DEV_PIN dev shortcut not implemented — AuthManager has no fixed-PIN API and the console-printed real PIN serves the owner's test loop (T-02-EP surface never created)
- [Phase 02]: enigo::set_dpi_awareness() helper (re-exported at crate root in 0.6.1) used for DPI awareness; windows-crate fallback not needed
- [Phase 02]: Enigo injection failures on the input thread are dropped (send-and-forget hot path), never panic
- [Phase 02]: A2 resolved: ConnectionTask.fromSocket is public in Dart 3.12.2 — RESEARCH TCP_NODELAY construction used verbatim, no fallback idiom
- [Phase 02]: connectNoDelay awaits channel.ready so WebSocket connect failures surface at the call site, not only on the stream
- [Phase 02]: MoveSender.sink typed StreamSink<dynamic> so IOWebSocketChannel.sink plugs in directly; tests substitute a recording fake
- [Phase 02]: Client handshake is a pure IO-free FSM (HandshakeFsm) mirroring session.rs exactly (hello -> always challenge -> pin|auth branch on in-memory token); a thin HandshakeDriver does all channel IO — transitions proven without a socket
- [Phase 02]: Reconnect/auth path reuses authProof(hexDecode token, hexDecode nonce) verbatim — no client-side crypto invented; asserted byte-equal in the FSM test
- [Phase 02]: Latency measured round-trip-UNDER-move-load (ping every K moves OR ~250ms), not idle RTT — the faithful proxy for ack-less move frames (D-06); nearest-rank percentile (rank = ceil(p/100*N), clamped)
- [Phase 02]: Single channel-stream listener decodes each frame once and routes handshake -> driver, pong -> probe (no double-subscribe); hot move path never rebuilds the HUD (timer-polled on a throttle)
- [Phase 02]: ws:// LAN needs AndroidManifest INTERNET permission + usesCleartextTraffic=true; scoped network-security-config deferred to Phase 3
- [Phase 02]: Hard gate judged PASS with the pointer-accel workaround (Windows "Enhance pointer precision" disabled): the suppressed slow deltas are OS-injection fidelity downstream of the correct sub-pixel accumulator, not transport/latency — absolute-injection fix (enigo Coordinate::Abs) deferred to a pending todo (Phase 4 candidate)
- [Phase 03-02]: Backoff cap is 10s (design spec §8) over D-06 discretionary ~30s; delay = base(1/2/4/8/10s) x (0.8 + 0.4*random()) rounded to ms, injectable random for deterministic tests
- [Phase 03-02]: authRejected for ANY reason lands in needPairing with AuthStopEffect + CloseEffect and never a retry; ClearTokenEffect + revoked explanation only for noPairing/badMac
- [Phase 03-02]: beaconSighted short-circuit also resets the attempt counter — consistent D-06 fresh-start semantics with appResumed/retryNowPressed
- [Phase 03-03]: loadDevices returns Map keyed by deviceKey; DeviceMeta.toJson excludes the key so the prefs devices JSON byte-matches RESEARCH Pattern 7
- [Phase 03-03]: SharedPrefsKv wraps SharedPreferencesAsync (2.5.x current API), thin adapter so DeviceStore never sees the API choice
- [Phase 03-03]: Every SecureKv read/delete is Pitfall-5-wrapped (deleteToken swallows PlatformException like reads); writes stay raw so pairing save failures surface
- [Phase 03-01]: SERVER_PROTO_VERSION widened to pub(crate) and referenced by encode_beacon — proto literal never duplicated
- [Phase 03-01]: MachineGuid registry-read failure degrades to stable "name-<device_name>" id with a warn — identity failure never crashes the server
- [Phase 03-01]: if-addrs in server-core (cross-platform, preserves zero-Windows-deps); winreg + tauri-winrt-notification isolated in server-windows; toast attributed to "Windows PowerShell" is the accepted v1 quirk (AUMID lands with Phase-7 tray)
- [Phase 03-04]: Beacon.host is always the datagram source address — payload fields can never redirect where the client dials (T-03-13 spoof containment)
- [Phase 03-04]: BeaconListener pairs MulticastLock with the socket lifecycle: acquire before bind, release on stop AND bind failure (retryable); broadcast stream survives stop/start
- [Phase 03-04]: MulticastLock MethodChannel no-ops on MissingPluginException — OEM insurance, not a requirement; tests and non-Android hosts need no fakes
- [Phase 03-04]: network_security_config.xml keeps base-config cleartext (Android XML has no CIDR scoping); real LAN-only enforcement is the ConnectionService RFC1918 guard in 03-05 (D-10 split documented in-file)
- [Phase 03-05]: Liveness is a generation-guarded tick chain on the injected schedule seam (no Timer.periodic) — probe stays timer-free, tests deterministic; probe.reset() keeps the RTT window so the header shows last-known latency through teardown
- [Phase 03-05]: Guard refusal (non-RFC1918 dial) is a terminal user-input error -> idle with lastDialError; transportFailed is reserved for real transport blips (backoff would hammer a public host)
- [Phase 03-05]: Reliable queue survives transport blips (teardown drops only volatile gating); AuthStopEffect is the sole queue-clearing path — a revoked target re-pairs before anything flushes
- [Phase 03-05]: ConnectionStatus snapshot is value-equal (== / hashCode) so the Riverpod Notifier suppresses no-op rebuilds on changes pings; D-10 enforcement split now COMPLETE (XML + code guard both shipped)
- [Phase 03-06]: DeviceListEntry equality excludes lastSeenMillis: anti-churn falls out of listEquals — unchanged beacons publish nothing, rows never blink per packet
- [Phase 03-06]: Pairing sheet rebuilds via StreamBuilder over service.changes — needPin/failure transitions never alter the value-equal ConnectionStatus snapshot, so a provider watch alone would miss them
- [Phase 03-06]: Post-authFail retry is one tap: the sheet stores the PIN as pending, fires a fresh connectTo, and auto-feeds it when the new handshake reaches needPin
- [Phase 03-06]: Firewall-blocked copy requires BOTH a failed manual dial AND a currently-live beacon row at that host; otherwise the generic transport copy with ip:port renders
- [Phase 03-07]: Header chip + banner poll their own Timer.periodic(kHudReadThrottle 500ms) — decoupled from the hot move path (Pitfall 9); the single latency/status surface for every connected-capable screen
- [Phase 03-07]: attachBeacons wired into DeviceListNotifier so the D-06 beacon short-circuit is live end-to-end (03-05's attachBeacons had no caller otherwise); trackpad hint strings centralized in connection_copy.dart
- [Phase 03-07]: D-01 launch kick runs post-first-frame in DeviceListScreen initState — silent reconnect to lastDeviceKey, NO nav on success (user stays on the list); explicit row-tap is the only path that navigates to the trackpad
- [Phase 04-03]: ScrollIntent carries delta/2 per move event (per-event average of the two pointers' deltas); fling velocity = in-window sample sum / (lift - oldest sample ts) so a pause naturally cancels the fling
- [Phase 04-03]: Drag-lock edges: onLongPressFire while locked is a no-op, onPointerCancel keeps the lock (only reset() or tap-to-drop clears), second finger during a drag is ignored
- [Phase 04-03]: Pre-slop pointer travel (<=kTapSlopPx) emits nothing — tap candidate preserved, <=10px startup motion intentionally dropped (standard trackpad behavior)
- [Phase 04-02]: Open Q3 resolved: terse key.code vocabulary locked in keymap.rs CLIENT_KEY_CODES (Esc/Tab/Home/End/PgUp/PgDn/Del, Up/Down/Left/Right, F1..F12, Num0..Num9 + NumEnter + NumDot, ControlLeft/AltLeft/ShiftLeft/WinLeft) — 04-06 kClientKeyCodes must mirror byte-for-byte
- [Phase 04-02]: Router Phase-1 browser/present macro codes (BrowserBack/BrowserForward/T/W/B/Plus/Minus) mapped in map_key via Key::Unicode so already-routed actions execute instead of silently no-opping
- [Phase 04-02]: KeyTap with an unknown code drops the WHOLE command — modifiers never pressed around a key that will not fire; Cmd dropped Copy (heap-owning variants, mpsc send moves)
- [Phase 04-04]: Long-press verdicts round-trip through the classifier (onLongPressElapsed -> onLongPressFire -> driver.handle) so drag-start vs stale-fire logic stays in the pure FSM
- [Phase 04-04]: D-05 sensitivity bridged to the hot path via ref.listenManual(fireImmediately) updating a cached double — never a per-event provider lookup; store clamps read+write and degrades to default on platform read failure
- [Phase 04-04]: Tune sheet is a Consumer-scoped modal route outside the Listener subtree — tuning never rebuilds the trackpad surface or header chip
- [Phase ?]: 04-05: IME-revision diff follows fixture 02 / computeDiff semantics (bs:1, ins:'e ') — plan's bs:3 expectation was a typo; computeDiff stays the only diff engine
- [Phase ?]: 04-05: hidden IME field rides a ZWSP sentinel (8 x U+200B) so boundary backspaces keep emitting bs frames; HiddenTextInput mounted OUTSIDE the panel's AnimatedSize so toggling never detaches the input connection
- [Phase 04-06]: LOCKED modifier = physical hold via keymap.rs hold codes (KeyMsg down/up) excluded from modsForTap (Pitfall 7 double-apply avoidance); ARMED rides the mods array of the next non-modifier tap only, then auto-resets
- [Phase 04-06]: D-12: ModifierFsm.disconnected() resets with ZERO effects and the panel forgets its held key cap — CONN-07 release_all already freed real keys; a queued stale up must never flush into a NEW session
- [Phase 04-06]: keyboard.rowGroup store rides the PrefsKv seam (device_store pattern) instead of raw SharedPreferencesAsync — its constructor throws StateError in tests without a platform instance
- [Phase 04]: 04-09: Phase-04-03 scroll decision refined: ScrollIntent carries delta/n over LIVE tracked pointers (n=2 both fingers down — byte-identical averaging; n=1 after a lift = full rate, WR-04 closed); no new tuning constant, classifier stays pure FSM
- [Phase 04-10]: Liveness deadline via sleep_until(last_inbound + LIVENESS_TIMEOUT 10s) select! branch in run_session — expiry breaks 'read onto the EXISTING CONN-07 cleanup; last_inbound refreshes on ANY inbound frame (Text/Binary/WS control), never on pause toggles
- [Phase 04-10]: Half-open socket tests keep the client alive and silent (drop/close emits FIN/RST on loopback); paused clock for the deadline wait, tokio::time::resume() before real-IO session-end assertions (auto-advance races kernel FIN)
- [Phase 05-01]: VolChangedPayload uses u64 value + bool muted with NO Option — serde missing-field is the hard decode error fixture 03 demands
- [Phase 05-01]: clientProtoVersion in handshake_fsm.dart references the remote_protocol protoVersion constant so minor bumps cannot leave a stale lib literal; remaining '1.0' test literals are commented historical wire pins (Pitfall 10)
- [Phase ?]: 05-02: Browser grid rows derive from kBrowserActions with a data-driven pairing rule (refresh full-width) — the 7-action list stays the single source of truth vs router.rs
- [Phase ?]: 05-02: kHubTiles ordered registry IS the hub render order (Trackpad first, full-width primary); later plans insert HubTileSpec entries with zero grid changes
- [Phase ?]: 05-02: Hub tiles + browser keys fire callbacks on tap-down via the MouseButtonsBar house pattern — widget tests never touch the Navigator or a service fake
- [Phase 05-04]: PresenterTimer is a pure clock-injected FSM (stopped/running/paused) over nowMillis — elapsed excludes paused gaps (accumulated + live span while running); startShow resets from ANY state; no timers/IO/Flutter in the FSM (D-08, Pitfall 13)
- [Phase 05-04]: The presenter mm:ss ticker is a widget-local 1s Timer.periodic created LAZILY on first Start show (no rebuild loop before a show) and cancelled in dispose; the timer text tap/long-press stays interactive even when disconnected because the elapsed clock is strictly client-local (D-08)
- [Phase 05-04]: PresenterScreen gates only the present-sending controls (zones, Start/End/Blank) on auth (muted, never red); Blank is optimistic local state (no wire readback) rendered with the armed-chip outline; WakelockPlus scoped initState->dispose (D-09); Presenter tile inserted between Trackpad and Browser in kHubTiles
- [Phase 05-05]: First COM usage in the repo — dedicated audio thread owns the apartment (CoInitializeEx MTA), re-acquires MMDeviceEnumerator→default endpoint→IAudioEndpointVolume FRESH every 250ms pass so default-device switches survive with zero notification plumbing (Pitfall 6); every HRESULT `.ok()?`-drops, never unwraps
- [Phase 05-05]: IMMDevice::Activate is feature-gated on Win32_System_Com_StructuredStorage + Win32_System_Variant (PROPVARIANT param) beyond the 7 RESEARCH-listed windows features — cargo surfaced both (A3)
- [Phase 05-05]: enable_shutdown_privilege() checks GetLastError() != ERROR_NOT_ALL_ASSIGNED so a silent partial grant is failure (Pitfall 1); every WinPower method thread::spawns (SetSuspendState may block until resume — never a tokio worker, Pitfall 4); sleep=SetSuspendState(false)=SUSPEND not hibernate (SC2); shutdown=EWX_POWEROFF|EWX_FORCEIFHUNG + non-zero planned dwReason (never the unconditional force flag — data loss)
- [Phase 05-05]: WinMedia holds only two senders (input_tx media taps MED-01, audio_tx volume MED-02) — send-and-forget, no COM on the caller (Pitfall 5); pct_from_scalar rounds+clamps for a lossless 0..=100 round trip (Pitfall 7); StubMedia/StubPower gone, only StubApps/StubClipboard remain for Phase 6
- [Phase 05-06]: ConfirmTrackFsm is a pure per-track slide-to-confirm FSM (idle→dragging(progress)→completed) — sealed effects (SendPower/SendConfirm/OpenCountdown/SpringBack) carry only the action string, no Flutter/IO/timers/wire types; 0.9 completion threshold, spring-back below (T-05-13)
- [Phase 05-06]: The single-action-path gate (T-05-12/PWR-03) is structural: SendPower is always effect[0], a single `if (isDestructive)` picks the second effect, so the FSM can never emit SendConfirm for restart/shutdown — unit-proven; PowerMsg is sent from exactly one screen site, ConfirmMsg from exactly two (lock/sleep effect + dialog button)
- [Phase 05-06]: D-05 lock/sleep completion sends power+confirm same-tick (FIFO held by the reliable queue); D-06 restart/shutdown open the app's ONE modal — a red countdown dialog with a dialog-local 1s ticker seeded from kPowerConfirmWindowSeconds=10 (server CONFIRM_WINDOW mirror); auto-dismiss at 0 / Cancel / barrier send nothing, late confirm's err{noPendingAction} silently ignored, post-confirm disconnect is banner-only (RESEARCH Pattern 5)
- [Phase 05-06]: Power hub tile (Icons.power_settings_new) inserted between Trackpad and Presenter → order Trackpad, Power, Presenter, Browser; the bare-grid hub test surface was enlarged to 800x1400 for the 4th tile (production HubScreen scrolls the grid)
- [Phase 05-07]: VolumeSliderPolicy is a pure clock-injected D-04 finger-wins policy — leading-edge kSetvolThrottleMs=50 throttle, dragStart resets throttle bookkeeping so each fresh drag's first update sends, dragEnd flushes final iff it differs from last sent ([10,30] no-dup / [10,30,45] throttled-tail both unit-proven), unauthed drops-never-queues (Pitfall 12); injected seams are public fields per presenter_timer convention
- [Phase 05-07]: VolChangedMsg parks a value-equal VolumeSnapshot on ConnectionService (branch after PongMsg, before driver routing, no payload logged) → changes ping → VolumeNotifier (cloned from ConnectionStatusNotifier); Media screen renders slider + mute from the pushed snapshot only (mute has NO optimistic flip, follows next push); Media hub tile (Icons.music_note) inserted ahead of Power → FINAL 5-tile order Trackpad, Media, Power, Presenter, Browser (D-01 complete)
- [Phase 06-01]: WindowInfo.icon/path are additive Option<String> with serde default + skip_serializing_if (mirrors the Phase-5 1.1 vol amendment) → legacy windows still decode and re-encode without the keys, Eq derive preserved; SERVER_PROTO_VERSION 1.1→1.2 (additive minor, 1.0/1.1 clients accepted) and the shared beacon fixture proto bumped in lockstep (D-09 single source of truth)
- [Phase 06-01]: apps.changed has NO after-auth snapshot (unlike vol.changed) — the client pulls the initial list via apps.list on screen open, so the authed-gated select! branch is the SOLE apps-push site; the == AuthState::Authed guard is the T-06-01 privacy backstop (clone of the volume branch)
- [Phase 06-01]: Apps::focus/close/launch return bool → router emits err{windowGone} (focus/close) / err{launchFailed} (launch) on false, silent on true; err msg strings are operator-facing prose that NEVER embed the HWND id or exe path (T-06-12), asserted in the FailingApps router test
- [Phase 06-01]: A pending pre-auth apps watch change is delivered as the FIRST post-auth push once the authed-gated branch enables (after the D-03 vol snapshot) — used as the positive control in apps_no_push_preauth proving the pre-auth silence was the auth gate, not a dead channel
- [Phase ?]: [Phase 06-02]: Apps enumeration runs on a dedicated OS thread (audio_thread clone) — EnumWindows Z-order + 5-point Alt-Tab filter (visible/titled/tool-app/owner-root/DWM-uncloaked); pure is_alt_tab_window predicate unit-tested without OS calls; list capped 50 + push_if_changed anti-flood (APPS-03)
- [Phase ?]: [Phase 06-02]: Icon pipeline SHGetFileInfoW(by exe path, owned->DestroyIcon) with WM_GETICON/class-icon fallback(borrowed->kept) -> GetDIBits 32bpp BGRA -> RGBA -> png -> hand-rolled base64, cached by exe path; encodes the bitmap's ACTUAL dims (GetObjectW) since GetDIBits cannot rescale
- [Phase ?]: [Phase 06-02]: WinApps validates focus/close ids against the current snapshot BEFORE sending (stale id -> false -> err{windowGone}); the apps thread's own IsWindow is the second-line same-tick-recycle guard (T-06-13 accept); UWP/ApplicationFrameHost/WindowsApps paths -> path=None (non-pinnable, focus/close still work)
- [Phase 06-03]: Dart WindowInfo mirrors protocol 1.2 (optional icon/path via _opt tolerant parse + skip-none toJson + value ==); ConnectionService parks a value-equal AppsSnapshot from apps.changed AND the apps.list reply, plus _lastError from err — the err arm is parked but NOT returned early so err{versionMismatch} still reaches handshake_fsm's terminal-fail path
- [Phase 06-03]: AppsSnapshot/AppsViewState equality is hand-rolled element-wise — no package:collection dependency added (not a direct dep; T-06-SC no-new-packages held); FavoritesStore.load returns a GROWABLE list (never const []) so pin/unpin mutate in place (bug caught by the RED suite)
- [Phase 06-03]: FavoritesStore (PrefsKv key apps.favorites, non-secret D-02) pins ONLY a running window's server-resolved WindowInfo.path (T-06-04, no manual-path field), rejects UWP path==null (Flag 1), dedupes by path, corruption-tolerant; Apps screen surfaces err toasts off the raw service.changes stream (identity-tracked) because the value-equal view never rebuilds on an err park
- [Phase 06-03]: Apps hub tile (Icons.apps) inserted after Media, before Power -> order Trackpad, Media, Apps, Power, Presenter, Browser (06-UI-SPEC placement)
- [Phase 06-04]: clip.changed has NO after-auth snapshot AND no unconditional snapshot analog (volume drains one even at default) — the PC clipboard is never dumped implicitly; a freshly-authed phone gets nothing until a real external change, pulling current value via clip.get (Pitfall 8 / T-06-05). Tested by leaving the watch at default and asserting silence (contrast with the drained vol snapshot)
- [Phase 06-04]: ClipCmd::Set NEVER pushes to the watch — the clip thread writes arboard + records the set fingerprint, and the next poll's read-back is echo-suppressed when its sha2 fingerprint matches (Pitfall 5, D-05). Consequence (plan-mandated): WinClipboard::get() returns the last EXTERNAL mirrored value, not the just-set value (harmless — the phone already holds what it set)
- [Phase 06-04]: Sensitive-clip skip is fail-open — a 0 exclude_id (RegisterClipboardFormatW failure) or a source app that sets no ExcludeClipboardContentFromMonitorProcessing format is treated non-sensitive (RESEARCH A3 residual risk); >16 KiB skip uses String::len() UTF-8 bytes with > 16384 (exactly 16 KiB allowed). No CoInitializeEx on the clip thread (arboard needs no COM, unlike the audio thread)
- [Phase 06-04]: StubClipboard removed + stubs.rs deleted — all five server_core executor traits (MouseKeys/Media/Power/Apps/Clipboard) now have real Windows backends
- [Phase 06]: [Phase 06-05]: clipFetchReply stays a String? getter but is identity-tracked by ClipNotifier — each clip.set reply decodes to a fresh String, so an unrelated changes ping (identical reference) is never consumed as a Fetch reply; no seq/counter added
- [Phase 06]: [Phase 06-05]: HistoryStore.record does move-to-head dedupe (remove existing equal, prepend, cap 5) — the only design satisfying BOTH consecutive dedupe AND reuse-moves-to-head (D-06); clipTextTooLarge caps on UTF-8 BYTES not code units (T-06-16b); Clipboard hub tile after Apps -> Trackpad, Media, Apps, Clipboard, Power, Presenter, Browser
- [Phase 07-02]: input.blocked (proto 1.3, SRV-05/D-07) added to BOTH codecs as an additive S→C push cloning the vol.changed precedent (InputBlockedPayload{reason} + Msg::InputBlocked / InputBlockedMsg + decodeText arm); reason is a fixed vocabulary ("elevated"), never window title/exe/PII. SERVER_PROTO_VERSION deliberately NOT bumped here (still 1.2) — the version bump + authed-gated session push land in 07-05 which owns session.rs. input.blocked routed to the router S→C-only no-op group (client sending it is ignored silently). A NEW fixture family needs a matching test fn in BOTH hard-coded harnesses (Rust codec_fixtures_input_blocked + Dart input_blocked group) — neither globs dirs; the shared golden fixture proves byte-identical decode.
- [Phase ?]: [Phase 07-01]: AuthManager grown to Vec<PairedDevice{hash,name,paired_at}> with from_paired/revoke/complete_pairing_named/verify_auth_hash/paired_records + a watch::Sender<u64> change-signal; existing complete_pairing/is_paired/verify_auth signatures preserved (complete_pairing delegates to complete_pairing_named phone, verify_auth to verify_auth_hash().is_some()) so server-windows still builds; hash-only invariant unit-enforced
- [Phase ?]: [Phase 07-03]: firewall::inbound_allowed keeps read-only INetFwRules enumeration (not just FirewallEnabled+DefaultInboundAction) — Windows default inbound action IS Block on standard profiles so getters-only would false-positive BlockedNoRule everywhere; port-only rule match is the single-host heuristic (A3), Unknown fails quiet (caller must not warn)
- [Phase ?]: [Phase 07-03]: windows 0.62 — VARIANT cfg-gated on all(Win32_System_Com, Win32_System_Ole), IEnumVARIANT lives in Win32::System::Ole not ::Com; autostart/firewall/notify_firewall_warning are unwired primitives (scoped allow(dead_code)) consumed by 07-06/07-08
- [Phase ?]: 07-09: haptics hot-path cache uses ref.listenManual(fireImmediately) not ref.listen (Riverpod 3)
- [Phase ?]: 07-09: keep-awake shipped as ref-counted KeepAwake + shared singleton to pre-empt the Pitfall-8 quick-bar leak (D-14)
- [Phase ?]: [Phase 07-04]: RID constants defined as plain crate-local u32 consts (not windows::Win32::System::SystemServices) so is_blocking_il stays a zero-OS-dependency pure predicate; values (0x2000/0x3000) match the real Win32 constants
- [Phase ?]: [Phase 07-04]: foreground_blocked() degrades BOTH the foreground and our own RID reads to SECURITY_MANDATORY_MEDIUM_RID on failure (fail-quiet), never manufacturing a spurious block from an uncertain read
- [Phase ?]: 07-05: revoke select! arm is a sibling (not authed-gated) — the if let Some(h) = authed_hash guard inside filters; input.blocked mirrors apps/clip (no after-auth snapshot); handle_text grew a third return element (newly-authed hash) captured at the existing D-03 was_authed transition guard
- [Phase 07-10]: grep-guard test (test/theme_tokens_guard_test.dart) scans the WHOLE lib/ tree, not just the plan's named 12 screens, per the plan's own acceptance criteria (`grep -rn "0xFF16181D" lib` must return ONLY tokens.dart); migrated 5 additional palette offenders under Rule 2 (key_rows.dart, modifier_chip.dart, pairing_dialog.dart, mouse_buttons.dart, dev/beacon_smoke_main.dart)
- [Phase 07-10]: connection_header.dart keeps two local Color consts (_reconnectingColor #E8A33D amber, _chipFill translucent #CC0E0F12) uninverted — neither is one of the seven D-12 locked tokens, so the guard test intentionally does not forbid them
- [Phase 07-10]: bindHapticsCache(ref) installed once in main.dart's RemoteControlApp.initState (before the D-01 launch kick and D-06 resume listener) so the haptics hot-path cache is primed before the very first tap; all ~19 HapticFeedback call sites now route through hapticTick()/hapticTickMedium(); Trackpad and Presenter route keep-awake through the shared keepAwake ref-counted singleton instead of raw WakelockPlus calls
- [Phase 07-11]: InputBlockedSnapshot equality includes the timestamp (not just reason) so a repeated elevated-window block still notifies the banner as a fresh event
- [Phase 07-11]: UipiBanner mount-time seed guard: a snapshot already parked before mount is not shown, only a strictly newer transition opens the banner
- [Phase 07-06]: tray-icon 0.24 confirmed (vendored source read) to auto-handle TaskbarCreated re-registration internally -- no manual rebuild() needed — verified against platform_impl/windows/mod.rs's tray_proc S_U_TASKBAR_RESTART handler rather than trusting the RESEARCH [ASSUMED] tag
- [Phase 07-06]: rustc toolchain pinned to 1.97.0 via server/rust-toolchain.toml — egui/ecolor/emath/epaint 0.35 require rustc >= 1.92; the prior default 1.89 toolchain hard-failed the build (Rule 3 blocking fix)
- [Phase 07-06]: UIPI foreground probe (maybe_check_uipi) adds a 250ms time throttle on top of the plan's transition debounce — foreground_blocked() walks two OpenProcess/OpenProcessToken chains, too costly to run unthrottled on every Move event without risking the locked <30ms cursor-latency budget (PAD-05)
- [Phase 07-12]: trackpad_screen.dart wiring for scroll_direction added under Rule 2 (not in plan file list) so the D-11 pref has real effect, not just an isolated driver seam
- [Phase 07-12]: TrackpadDriver scrollReversed seam is optional (defaults Natural) so every pre-existing driver test call site compiles unchanged; scroll_direction.dart's hot-path cache lives module-level (haptics-style), not screen-local
- [Phase 07-07]: Config::default() keeps clipboard_sync ON (manual Default impl): a derived false default would silently regress Phase-6 always-on clipboard sync on fresh installs; port field uses a lenient toml::Value codec so a hand-edited garbage port drops field-local instead of failing the whole document and wiping the paired list
- [Phase 07-07]: RC_PORT env override is never baked into config.toml (save subscription re-serializes cfg.port, the loaded value); invalid RC_PORT now warns + falls through via config::resolve_port instead of aborting startup (T-07-27 fail-safe)
- [Phase 07-07]: clip-sync gate is an Arc<AtomicBool> checked on the clip thread's poll tick only — clip.set (explicit phone action) keeps working with sync off; beacon guid fallback stays COMPUTERNAME-based while display name follows cfg.device_name (rename must not change discovery identity)
- [Phase 07]: 07-08: egui-on-winit via EguiGlow + glutin 0.32/glutin-winit 0.5 — eframe cannot share the tray loop (Pitfall 4)
- [Phase 07]: 07-08: SharedSettings live handle — settings edits and pairing/revoke config saves share one source of truth (no clobbering)
- [Phase 07]: 07-08: device-name change also restart-to-apply (beacon identity binds once at startup, same as port — Open Q3)
- [Phase ?]: [Phase 08-01]: bubble/window positions each serialize as a single JSON string, degrade corrupt/unknown reads to their default (bubble right/70%, window unset sentinel), and clamp fractions to [0,1] on read+write (T-08-01 off-screen guard); window uses a bool isSet sentinel via .at/.unset const ctors, independent of the bubble key (SC4)
- [Phase ?]: [Phase 08-02]: TrackpadCore extracted as the shared zero-setState hot-path engine; the full screen and the 08-04 window mount the SAME core so cursor parity holds by construction
- [Phase ?]: [Phase 08-02]: drag-lock surfaced via a parent-owned ValueNotifier injected into TrackpadCore and re-exposed as ValueListenable<bool> dragLocked (D8-04 injected-notifier discretion); TrackpadScreen keeps its _service read for chrome only
- [Phase 08]: 08-03: TrackpadBubble is a full-bleed Stack with the 56dp circle in a Positioned child; drag/tap gestures target the circle (not the widget center) and commit yFraction from the release top-left dy (matching the store clamp), snapping to the nearest edge via a 200ms easeOut controller that commits on completion
- [Phase 08]: 08-04: FloatingTrackpadWindow is a self-positioning single Positioned card — header-only drag (⠿ handle GestureDetector, a disjoint SIBLING of the TrackpadCore Listener) clamps offset to [0, screen−card] and commits clamped [0,1] fractions to windowPositionProvider; surface touches stay pure mouse input (Pitfall 2, T-08-06/SC3)
- [Phase 08]: 08-04: the window owns its drag-lock ValueNotifier (fed to TrackpadCore, read by the inline header pill) unless a test injects one; keepAwake is a forwarded-only seam since TrackpadCore is the sole hold owner (Pitfall 4); first-open anchors from initialTopLeft (bubble spot) else screen-center
- [Phase ?]: [Phase 08]: 08-05: PopScope wraps a ValueListenableBuilder<bool> (not the reverse) so canPop stays reactive to _expanded while the Material/Stack subtree is passed as the builder's cached child, preserving the body-never-rebuilds-off-expand invariant
- [Phase ?]: [Phase 08]: 08-05: FloatingTrackpadWindow is rendered UNWRAPPED (no ScaleTransition/Opacity) in the expanded branch since it returns a bare Positioned that must be a direct Stack child (Transform/Opacity break the Positioned<->Stack ParentData contract when interposed) -- the 200ms AnimationController instead drives only the bubble's FadeTransition
- [Phase 08]: 08-06: central wrapper migration — renaming HubTileSpec.showQuickBar->showBubble and swapping the _open wrap in hub_screen.dart alone migrated all 7 tool screens (D8-05); quick-bar deleted outright with no restore toggle (D8-06)
- [Phase 08]: 08-06: `flutter install` reuses the last-built APK without rebuilding — on-device UAT of any migration REQUIRES an explicit `flutter build apk --release` first (burned: stale 07-15 APK installed with a fresh install timestamp, phone showed the old quick-bar)
- [Phase ?]: [Phase 09-01]: dot-grid is a leaf CustomPaint (no child, no hitTest) mounted UNDER the Listener as Stack child[0], hint in IgnorePointer above — decoration cannot swallow input; drag still moves, tap still left-clicks (T-09-01 proven)
- [Phase ?]: [Phase 09-01]: MouseButtonsBar per-button minHeight = height-16 (64->48 byte-identical, 56->40 window, no overflow); kTrackpadHintColor #4A505C a local non-token const so the D-12 seven-literal guard stays untripped
- [Phase 09]: 09-02: Status chip+banner and Hub confirmed As-is vs 09-UI-SPEC; parity pinned by tests, zero source/palette change — Confirm-pass plan: every named spec value already matched source, so deltas closed were test-coverage gaps only
- [Phase ?]: 09-03: Keyboard hint copy added (#4a505c local const _kKeyboardHintColor, not a token); switcher/caps/chips confirmed at-spec — source unchanged, deltas closed were test-coverage only
- [Phase ?]: 09-04: Media + Browser screens already matched 09-UI-SPEC; closed as pure test-pinning (transport 64/48/48, tabular readout, full-width Refresh, accent press-flash)
- [Phase 10-01]: key.code vocabulary extended by 18 codes (letters A C D E F I R S V X Y Z, main-row 0, PrintScreen, promoted T W Plus Minus) with NO SERVER_PROTO_VERSION bump — the accepted vocabulary grows, message shape unchanged, unknown codes still drop silently (T-04-02). keymap.rs CLIENT_KEY_CODES is the single source of truth; Dart kClientKeyCodes mirrors byte-for-byte, both coverage gates green
- [Phase 10-01]: Key::PrintScr confirmed the enigo 0.6.1 VK_SNAPSHOT variant by reading vendored src (keycodes.rs:525 variant / :1010 -> VK_SNAPSHOT); letters ride Key::Unicode(lowercase) reusing the T/W/B precedent so Ctrl/Win chords resolve via VkKeyScanW. T/W/Plus/Minus promoted OUT of ROUTER_MACRO_CODES (now BrowserBack/BrowserForward/B) keeping the two lists disjoint; B stays router-only (present_macro blank). Plus->'=' Pitfall-11 fix preserved, Equal never introduced
- [Phase 10-02]: kShortcutCatalog is the single ordered source of truth (4 sections / 25 buttons, kBrowserActions/kHubTiles pattern) driving BOTH the render and the vocabulary coverage test; every ShortcutSpec.code cross-checked against kClientKeyCodes (drift fails the build, T-10-03), excluded combos (Alt+Tab/Win+L/Ctrl+Alt+Del) asserted absent. Buttons fire ONE KeyMsg(action:'tap', mods) on the reliable path via the media _TransportButton press-DOWN + 100ms accent-flash + muted-not-red pattern — no new network surface, no protocol change (T-10-02 accept). All 26 Symbols.*_rounded glyphs verified present in material_symbols_icons 4.2951.0 (zero substitutions). Shortcuts HubTileSpec (bolt_rounded) at kHubTiles index 2 → 9-tile grid, HubTileGrid odd-tail chunker renders the 9th half-width tile with zero grid change
- [Phase ?]: [Phase 09-09]: Full Material Symbols Rounded migration — all client glyphs are Symbols.<name>_rounded (material_symbols_icons 4.2951.0), axes pinned once via buildAppTheme IconThemeData (opsz 24/wght 400/FILL 0/GRAD 0); classic Icons.* banned in lib/ by icons_guard_test. Owner overrode 09-UI-SPEC line-28 skew acceptance. Release APK grew only +61.7 KB (Symbols font tree-shaken 99.4%).
- [Phase 10]: Type-row cap relaxation is the padding seam, not minWidth — Under an Expanded cell BoxConstraints.enforce already clamps KeyCap's 48px minWidth floor to the parent's tight width, so the predicted 'fight' cannot occur and minWidth is inert there. The real squeeze at ~40dp is the 12px horizontal padding (16px left for a 25px 'Esc'), so the Type row passes 4px. minWidth still ships: UI-SPEC names the relaxation and it does bind under the docked panel's loose Wrap constraints.
- [Phase 10]: KeyCap's 48px HEIGHT floor stays hard-coded; only width is parameterized — UI-SPEC relaxes width only ('Height stays >=48dp'). The height floor is what actually keeps a cap tappable, so it must not be call-site relaxable.
- [Phase 10]: kKeyboardHint moved (not copied) to key_pads.dart — A duplicate const would break the house one-named-const rule and, blocking, would leave 10-05 unable to import both key_pads.dart and keyboard_screen.dart (kKeyboardTitle) without an ambiguous-name collision.
- [Phase 10]: KeyboardTabBar reports selection only — no haptic, no page animation, no enabled param — The screen owner (10-05) runs hapticTick() + the 200ms PageView animate on onSelect, so swipe-settle can reuse the selection path without double-firing a haptic (UI-SPEC: no extra haptic on settle). Tabs are navigation and must work offline, so no gated variant exists.
- [Phase ?]: [Phase 11-01]: protoVersion 1.6 locked in SPEC.md — six bm.* rows, flat BmEl {id,parentId,title,folder?,count?,locked?,truncated?} with NO url and NO icon, root 0 virtual (D-08), nodeId (string) vs tabId (integer) named apart because Chrome bookmark ids are strings and a value-lenient codec would let a swap fail silently at the extension
- [Phase 11-01]: TabEl.bookmarked is TRI-STATE — reuses the icon/groupId serde+Dart shape but absence means UNKNOWN not false (the extension could not read the tree), so the phone renders NO star rather than an empty one (D-11 forbids misreporting). Shipped in BOTH codecs in 11-01 (Rule 3) because tabs/09-tabs-changed-bookmarked.json goes live immediately in the already-registered tabs harness — 11-02 task 1 step 5 and 11-07 task 1 step 3 are now no-ops
- [Phase 11-01]: SPEC section 15 accepted-residual ESCALATED — the ext leg now carries bookmark create+delete, the first ext-leg capability with a persistent non-self-healing effect (a closed tab is recoverable from history, a deleted bookmark is not and the phone has no undo); still accepted because the blast radius is bounded by never calling removeTree (D-14). Caps fixed at 500 nodes / 48-char titles / 56 KB measured in UTF-8 BYTES not UTF-16 code units
- [Phase 11-02]: Executors.bookmarks landed in the same commit as BookmarksRelay (not the plan's task 1): adding the field alone breaks server-windows' struct literal, so field + sole production implementor ship together and no intermediate commit is red
- [Phase 11-02]: ExtCmd drops Copy (String-carrying bm variants); the four bm frames are built from a LOCAL serde_json::json! envelope, not the phone-facing codec — run_ext already parses this leg with a local tolerant ExtFrame, so egress stays local and run_ext takes no dependency on the bm codec landing in 11-03
- [Phase 11-02]: reset_relay_watches is the ONE session-death cleanup point called at all three sites (Pitfall 2), mutation-verified: deleting the bm_tx reset fails ext_disconnect_resets_both_watches and only that test. bm.state takes the STRICT posture (parse failure keeps the last good tree) unlike the lenient groups array; nodeId/tabId asserted by TYPE (is_string/is_i64) because a swap decodes fine and fails silently at the extension
- [Phase ?]: [Phase 11-05]: Every frame budget in extension/background.js now measures UTF-8 BYTES via bytesOf (TextEncoder) — frame.length appears zero times. The shipped tabs icon-strip loop carried the same latent bug since 260716-oi2 and was fixed in place with its body, bound and exit condition byte-identical; a 900-node CJK+emoji tree the old measurement would have shipped at ~170 KB (session kill) now lands at 57172 bytes
- [Phase 11]: [Phase 11-05]: buildBmSnapshot walks BFS from tree[0].children (root 0 never emitted) because a DFS truncation can spend the whole budget inside the first root's first deep subtree, leaving Other/Mobile bookmarks unreachable — a direct D-08 violation. Truncation flags are applied INSIDE the serialize closure the drop loop re-runs, so the bytes measured are the bytes sent (the flags themselves cost ~18 B/node)
- [Phase 11]: [Phase 11-05]: capBmTitle trims a trailing lone high surrogate after the 48-char slice (Rule 2) — JSON.stringify of an emoji split by the cap emits a bare lone-surrogate escape, serde_json rejects it as a hard decode error, and 11-02 made bm.state ingest STRICT, so one such title would silently cost the phone its whole bookmark tree. The shipped 32-char group-title cap has the same hazard on the leniently-parsed groups array: logged in deferred-items.md, not fixed
- [Phase 11]: [Phase 11-05]: An unreadable bookmark tree sends NO bm.state frame (bmUrlSet=null), never an empty one — an empty snapshot tells the phone 'you have no bookmarks', while no frame leaves BookmarksState connected:false and the phone on the honest install hint. buildAndSendAll is the single debounce target and on-open push: one settling gap, one getTree walk, two frames, bookmarks first so the tab snapshot reads a fresh URL set
- [Phase 11-07]: Dart codec mirrors the bm.* family: BmNode/_bmList with String nodeId vs integer tabId enforced by _req<String>/_req<int>, so a type swap is a FormatException in BOTH languages instead of a silent extension-side failure (T-11-10). Six Bm*Msg classes + six decodeText arms; no package:collection, no url and no icon on BmNode
- [Phase 11-07]: group('bookmarks fixtures') hard-registered in the Dart harness and PROVEN real by a corrupt-to-RED-then-revert experiment (Pitfall 7) — a fixture family neither harness globs yields zero coverage and zero failures silently (the 07-02 input.blocked lesson). _bmList shipped with its consumers in task 2 because a caller-less private Dart helper is an unused_element warning that fails the analyze gate
- [Phase 11-03]: bm.list read arm ALWAYS emits truncated (Some(state.truncated)) mirroring the 1.5 always-emit-groups posture — older clients drop the unknown key per D-05, and a 1.6 client never disambiguates absent-because-old from absent-because-false
- [Phase 11-03]: Fixture-family registration proven, not assumed: corrupting 03-bm-open.json's expect turned codec_fixtures_bookmarks RED, then reverted (fixtures byte-clean). The pause gate was mutation-verified the same way — deleting the is_executor_bound bm entry failed exactly paused_drops_every_executor_bound_family_silently
- [Phase ?]: [Phase 11-06]: TabEl.bookmarked is a strict tri-state — one guarded assignment (bmUrlSet !== null && tab.url) emitting explicit true/false, key absent from EVERY tab when the tree was unreadable; raw exact URL equality with ZERO normalization because widening 'matches' widens bm.unstar's delete-every-match blast radius, not for fidelity
- [Phase ?]: [Phase 11-06]: bookmarksBarId() resolves via folderType === 'bookmarks-bar' (D-10), roots[0] then null fallback, and bm.star creates NOTHING on null rather than an unparented bookmark. server-core/tests/extension_guard.rs (comment-stripped, mutation-proven RED) makes removeTree, a hardcoded parentId '1', a url on a snapshot element, and a missing bookmarks permission each fail cargo test --workspace — CI-visible with zero new tooling since the repo has no JS runner
- [Phase 11]: 11-08: the D-12 optimistic star overlay reconciles on snapshot IDENTITY, not value equality — ConnectionService parks a brand-new TabsSnapshot per push, so identical() is the exact definition of 'new authoritative data'; value equality would keep a flip alive across a disagreeing snapshot, and clearing on every changes ping would defeat the optimism (volume/apps/clipboard ping too)
- [Phase 11]: 11-08: bookmark folder navigation lives on the notifier, never on the wire — D-06 gives drill-down no wire representation; keeping _currentFolderId and _backStack on BookmarksNotifier is what makes a pushed snapshot unable to move the user (D-04), and a vanished folder self-heals to the virtual root '0' silently
- [Phase ?]: [Phase 11-04]: ServerDeps.bookmarks push arm is authed-gated (bookmarks_alive && ctx.auth_state == AuthState::Authed) and is the ONLY bookmarks push site — mutation-proven by deleting the guard, watching the pre-auth silence assertion go RED, then restoring session.rs byte-identical
- [Phase ?]: [Phase 11-04]: the no-after-auth-snapshot assertion (T-11-12/D-03) needs a connection authed BEFORE the watch ever advances — on the pre-auth-silence connection the pending watch delivery is byte-indistinguishable from a snapshot, so the test opens authed_client() first and asserts silence there
- [Phase ?]: [Phase 11-04]: Harness.bm_tx stays a struct field despite a one-commit dead-code warning — a local _bm_tx in start_server() would drop at function exit, flip bookmarks_alive false and silently disable the branch under test
- [Phase 11-09]: Trailing bookmark lines (folder truncation + long-press hint) render only when connected — a delete hint under the install-hint card would advertise an affordance no visible row has
- [Phase 11-09]: D-14 is enforced as an AFFORDANCE gate, not a refusal: onLongPress is null (no visual tell, nothing to discover) unless BookmarksViewState.isDeletable — 11-08's shared predicate, deliberately not re-derived in the row
- [Phase 11-09]: confirmDestructive returns result == true so a barrier dismissal collapses into the cancel branch; kError appears in exactly one place in the phase (the confirm button fill)
- [Phase ?]: [Phase 11-10]: D-02 pixel-pinning is achieved by LAYOUT — the macro grid moved out of the swapped scroll region into a Column footer, so identical rects hold by construction and tester.getRect equality only witnesses it
- [Phase ?]: [Phase 11-10]: the D-03 bm.list prime fires from build off the segment about to render (guarded by _bmPrimed), not from onSelect — a segment restored from prefs is displayed with no tap, and an onSelect-only prime would never fire for that user
- [Phase ?]: [Phase 11-10]: bookmarksStateProvider is watched on BOTH segments so PopScope.canPop sees the folder depth in the frame the back gesture arrives; system back and the folder-bar button share one callback (haptic included)
- [Phase ?]: [Phase 11-11]: the tab-row star is tri-state — UNKNOWN (bookmarked == null) renders NO slot and NO semantics node, so an unreadable bookmark state can never be misreported as not-bookmarked
- [Phase ?]: [Phase 11-11]: an icon-only button whose onTap can be null needs Semantics(container: true, enabled: ...) — otherwise the disabled state has no a11y node at all and a screen reader hears nothing instead of a disabled button
- [Phase ?]: [Phase 11-11]: nested-recognizer isolation is asserted by observation (zero TabsActivateMsg on a star tap), never inferred from TapGestureRecognizer deadlines — and the deadline caveat that survives is press-and-hold, logged as deferred item 2
- [Phase 12]: release.ps1 probes /repos/<mirror> AND /releases/latest -- a lone latest 404 also means 'no releases yet', which would block the first-ever publish
- [Phase 12]: dry-run degrades environment-state refusals (dirty tree, unreachable mirror) to warnings; argument refusals (bad format, version at or below published latest) still throw
- [Phase 12]: the version bump is committed as chore(release): vX.Y.Z before tagging, so the tag names the source the artifacts were built from
- [Phase 12]: SPEC.md documents the protoVersion 1.8 update.* family but line 3 still declares 1.7 — 12-13 flips the version declaration atomically with SERVER_PROTO_VERSION so the spec never runs ahead of the code
- [Phase 12]: additionalProperties:false appears on exactly one payload in messages.schema.json (updateApply) — the schema-level restatement of D-14; D-05 ignore-unknown leniency stays permissive everywhere else
- [Phase 12]: protocol/fixtures/update/ mixes kinds: 01-09 are standard wire fixtures, 10-12 are special cases needing their own Rust and Dart loaders; README numbers them special cases 3/4/5 because 1 and 2 predate the phase
- [Phase 12]: 12-09: update.log truncates at 64 KiB on server startup (RESEARCH Open Question 4 resolved to truncate, not accept-unbounded) because the cmd helper cannot join tracing-appender rotation
- [Phase 12]: 12-09: the marker file is validated on read as untrusted input - a malformed target is discarded and an out-of-vocabulary error collapses to installer, because its contents travel to the phone via update.status
- [Phase 12]: 12-03: v1.5.0 is live on the public mirror -- three digest-bearing assets, anonymous 200, produced by tools/release.ps1. D-21 satisfied: every client-side plan now has a real release to check against.
- [Phase 12]: 12-03: the mirror repo was created bare, so gh release create returned 422 'Repository is empty' AFTER the tag was already pushed. Recovery seeded main with a README (53f310a), then ran the script's own printed gh line. release.ps1 has NO empty-mirror preflight and is non-idempotent once the tag is pushed -- 12-18 must not delete-and-rerun on a failed publish.
- [Phase 12]: 12-11: the update refusal ladder is three pure functions with zero I/O; a forged URL-shaped target refuses as stale with no network activity, and the ORDER is asserted by a test — SC6/T-12-01; is_valid_target is re-exported from download.rs and ordering uses server_core::version::compare_versions so there is only one version regex and one comparator
- [Phase 12]: 12-11: the update thread exits via the crate's existing std::process::exit path after a 750 ms flush grace, not a plumbed graceful shutdown — the detached helper is already counting down its bounded 30-poll wait; the grace window lets the session loop flush the restarting stage before the socket drops (D-17)
- [Phase 12]: 12-11: UpdateCmd::Check terminates on uptodate in BOTH outcomes, carrying the resolved version only when it is strictly newer — D-10 is a closed vocabulary with no available stage; version-present is therefore the available signal for 12-17, and inventing a stage would mean amending SPEC 7, the schema and both codecs first
- [Phase ?]: 12-12: ExtInfo is NOT a ServerDeps field — those fields exist to drive session push arms and ExtInfo drives none; WinUpdate takes its own Receiver clone in main.rs
- [Phase ?]: 12-12: the update.progress watch Sender is an Arc shared by the update thread AND WinUpdate, so a busy/downgrade/stale refusal reaches the phone without queueing behind an in-flight 5 MB download
- [Phase ?]: 12-14: UpdateRowState is one value-equal class over an exhaustive UpdateRowKind enum, not 15 sealed subclasses - the enum IS the UI-SPEC matrix, one operator== covers every variant, and 'actionable' being part of the value makes D-18 assertable
- [Phase ?]: 12-14: pcDidNotReturn (D-25) reads the EXISTING reconnect FSM attempt counter (>=5) instead of starting a timer, honouring D-17's ban on a second reconnect path
- [Phase ?]: D5 spike passed first run against the real SummonShell + SummonBackGuard — app-scope host shape settled, D-13-04 failure branch not taken
- [Phase ?]: BAR-05 +56 injection is transparent: full suite 882 -> 888, delta is exactly the 6 new spike tests, zero pre-existing status changes
- [Phase 13]: 13-02: the summon bar rides its OWN full-screen Overlay inside the shell's Stack — Tooltip calls debugCheckHasOverlay at BUILD time, and shell chrome is a sibling of the Navigator, so the Navigator's overlay is out of reach; without it the shell throws on its first frame
- [Phase 13]: 13-02: a Border on a bare DecoratedBox is painted, not laid out — the raised surface needs an explicit Padding(top: kSummonHairline) or the inherited content box is height-48 instead of the height-1-48 Phases 14/15 were handed
- [Phase 13]: 13-02: the shell's Stack children list must stay CONSTANT length (the surface slot collapses to zero height rather than dropping out) — a Stack matches children by position, and a shifting index re-parents the bar's OverlayEntry into a second Overlay, which asserts
- [Phase 13]: 13-02: the keyboard surface's clamp binds on TWO of the five worked devices (short-with-IME and mid-fall), not one — the 432dp choice runs out of room sooner than the 280dp trackpad; the plan's "device D and only there" was true of the trackpad only
- [Phase 13]: 13-02: full suite 888 -> 936 with the bar RENDERED (not merely reserved); delta is exactly the 48 new declarations, zero pre-existing status changes
- [Phase 13]: 13-03: The dismiss seam's two call expressions live in SummonShell, not SummonShellController — the seam reports a surface LEAVING THE SCREEN and the shell is what holds the animation state; the controller's two invocations were removed so each departing surface reports exactly once (D-13-10, T-13-08)
- [Phase 13]: 13-03: Both swap lerp endpoints are stored as SummonSurfaceKinds and re-derived from the live 'available' every build — never a cached dp figure, so an IME metric change retargets the surface at rest AND mid-swap (RESEARCH F4, verified in both regimes)
- [Phase 13]: 13-03: MOT-01's budgets are pinned by assertions, not constants — confirmed by hand-mutation (lower 150→200 reds cases 2+4; raise 200→300 reds case 1; a _raise.reverse() in the swap path reds cases 3+5)
- [Phase 13-05]: The predictive-back baseline test must drive the app lifecycle to resumed BEFORE the first pump — WidgetsApp latches lifecycleState once in initState and nothing re-dispatches the startup NavigationNotification, so the research-documented after-pump ordering leaves the channel capture empty
- [Phase 13-05]: debugDefaultTargetPlatformOverride rides a TargetPlatformVariant, never a setUp/tearDown pair — flutter_test verifies foundation debug vars at the end of the test BODY, before any tearDown runs
- [Phase 13-05]: Ownership is proven as an ABSENT id, not a cleared one — the orphan case asserts the raise still records the dead guard id, plus a source scan that neither shell file names a Route type in code (D-13-19)
- [Phase 13-06]: two back handlers on one route resolve by mutually-exclusive predicates over one shared state; the pop dispatch is a pure READ phase — the guard defers its lower() one microtask so it cannot destroy the state the browser's callback reads. Not a latch: nothing records which callback ran first
- [Phase 13-07]: Every page route in lib/ is minted by one helper (`pushGuarded<T>`, generic so the QR push keeps its awaited PairQrData) and a source scan fails the build on a bare construction — SUM-04 fails SILENTLY on an un-guarded route, so it must be enforced by the build rather than remembered by the author (D-13-16)
- [Phase 13-07]: The push-site guard exempts lib/shell/ by PATH PREFIX, never by a line number that the next edit invalidates; both exemption maps are location→reason and a second case asserts every reason is non-empty, because a bare exemption is indistinguishable from a silenced failure
- [Phase 13-07]: Test-host fidelity is scoped to the case that needs it — mounting SummonShell in settings_screen_test's SHARED host reserved 56px, shortened the lazily-built ListView and redded two unrelated Accent-chip cases that no longer laid out the row they assert on
- [Phase 13-08]: A reach case is not trusted until the reservation it guards is deleted and it goes red. Doing that caught two of the three SC1 browser cases sitting green for a reason unrelated to the bar — the browser's scroll region is bounded by its PINNED macro footer, not by the safe area, so its last row cannot be stranded; the footer is what a lost reservation actually buries, and both cases now assert it
- [Phase 13-08]: A negative hit-test case carries a nothing-raised CONTROL tap first — without it, a target that was mis-placed, zero-sized or behind the bar passes the negative for entirely the wrong reason
- [Phase 13-08]: A tolerated exception is drained by a helper that ASSERTS what it swallows. The 360dp macro-grid overflow is horizontal ("on the right") and pre-existing (it reproduces with no shell mounted at all); a VERTICAL overflow — the failure under test — does not match and still reds. Logged to deferred-items.md rather than fixed, because a screen edit would destroy BAR-05's zero-per-screen-edit property
- [Phase 13-08]: test/widget_test.dart is the BAR-01 end-to-end anchor — the only test that pumps main.dart, so removing the SummonShell mount reds it while the harness-built shell suite stays fully green. Phase 16 RE-RUNS it, never deletes it
- [Phase 13-09]: BAR-03's gate is a property of the FOCUSED NODE, never of the screen — non-null, not the shell's hidden IME node BY REFERENCE IDENTITY, has a build context, has an exact-type EditableText ancestor. The milestone's "primaryFocus == null" version is falsified in the suite, not just corrected in prose: focus reverts to the root scope, so it would have shipped a permanently disabled button (D-13-17)
- [Phase 13-09]: The Phase-15 escape ships in Phase 13 with a test that focuses a REAL EditableText the shell owns — the trap is that a raised keyboard focuses a genuine text field, so without reference identity the keyboard icon would disable its own dismiss affordance and back would be the only way out
- [Phase 13-09]: The focus listener wraps ONE 56x56 slot, proved by a rebuild counter (debugOnRebuildDirtyWidget) asserting the bar and the trackpad icon do not rebuild on a focus change — rebuild scope on the trackpad's hot path is a latency contract, so it is asserted rather than reviewed
- [Phase 13-09]: A route-scoped wrapper CANNOT mutate an app-scope notifier inline at either lifecycle edge: initState runs mid-build and dispose runs under finalizeTree's lockState (framework.dart:3344), and the listener lives in a sibling subtree. Both edges apply in a post-frame callback; the one-frame cost is unobservable at both boundaries and is asserted frame-by-frame, not assumed
- [Phase 13-09]: SummonShellController ignores suppress/release once disposed — with a deferred release, a shell torn down in the same frame would otherwise reach a dead notifier and throw during teardown. Mutating a dead controller is a no-op, not a crash
- [Phase 13-09]: The bar over modal routes is a REQUIREMENT, not an oversight, and now carries a test saying so — SC4 needs the keyboard icon visibly disabled ON the pairing sheet, which is only observable if the bar is drawn there. There is exactly one suppression site in the app and a source gate fails the build on a second
- [Phase 14-01]: kSummonTrackpadHeight 280 -> 336 (D-14-02) — the box grew so the 231dp of pad the owner judged on hardware survived the L/M/R bar; summonSurfaceHeight/ContentHeight NOT forked, they recompute
- [Phase 14-01]: TooltipVisibility(visible: false) wraps SummonTrackpad — MouseButtonsBar's RawTooltip asserts 'No Overlay widget found' because SummonShell sits at MaterialApp.builder, making the surface layer a SIBLING of the Navigator. A real first-frame crash the tracer caught; a local Overlay would render the tooltip inside the 336dp slab and the shell's surface Positioned carries no height by design
- [Phase 14-01]: RecordingService gains setAuthed() over an overridden changes stream — ConnectionService._notify is private, so a double that flips authed by hand left every mounted connectionStatusProvider watcher on a stale snapshot
- [Phase 14-03]: The band's tap recognizer is a direct child of the Row and a spatial SIBLING of the pad's Listener (which lives under the Expanded BELOW the band) — never an ancestor. The 48x48 target's key sits on the Semantics wrapper, whose explicit onTap paired with excludeFromSemantics on the detector yields ONE node carrying isButton + 'Dismiss' + SemanticsAction.tap, so SC4 is a direct read.
- [Phase 14-03]: D-14-06's Rect equality is asserted ABSOLUTE across the two trackpad states and BAND-RELATIVE against the keyboard kind — the keyboard rides the 432dp slab against the trackpad's 336dp, so its band starts 96dp higher by design and absolute equality there would assert something false about surface heights rather than anything about the pill.
- [Phase 14-03]: Banned constructs are DESCRIBED, not spelled, in summon_handle.dart's doc comments (no scale-down wrapper, no animated opacity, no swipe-to-dismiss wrapper) — three acceptance criteria are source greps, and a doc comment quoting the banned token trips its own guard. 14-04's source guard has the same property.

### Pending Todos

**0 pending.** `todos/pending/` is empty.

- ~~PC self-update helper wedges before Setup runs~~ — DONE 2026-08-08 (in `todos/done/`).
  Fixed in code by quick `260805-axr` (`fad11fe`/`e585784`/`65ddf91`), then its **Delivery
  constraint** discharged by quick `260808-waa`: `1.6.2` installed by hand, `1.6.3` published,
  12-18 Task 4 re-run green. All four Solution items proven on hardware.

- ~~Absolute pointer injection~~ — DONE in 04-01 (raw SendInput ABSOLUTE|VIRTUALDESK; in todos/done/)
- ~~Server supports ONE pairing per process run~~ — DONE; closed by Phase 7's persistent token
  storage exactly as predicted (in todos/done/). STATE listed it as pending until 2026-07-31.

- ~~`noPairing` reason is overloaded~~ — DONE 2026-07-31, quick task 260731-d45 (in todos/done/).
  **The todo's own fix sketch turned out to be stale and was NOT followed.** It proposed a new wire
  reason `noPinWindow` plus server, fixture and protocol changes; in fact the server already
  distinguishes the two cases (`session.rs:626` emits `noPairing` only from `PinOutcome::NoPairing`,
  `:645` emits `badMac` only from the token path). The collapse was purely the client's fallthrough
  arm, so the fix was Dart-copy-only with ZERO wire change: new `kNoPinWindowCopy` in
  `connection_copy.dart`, `badMac` left on `kRevokedExplanation`.
  **Still open, deliberately:** `reconnect_fsm.dart:333` continues to treat `noPairing` as revoked
  and fire `ClearTokenEffect` — arguably wrong for a PIN-window problem, but a D-05 behaviour change
  with its own test surface, and invisible to the user because a live `FailedEffect` outranks
  `explanation` in `_errorCopy`.

### Blockers/Concerns

- [quick 260805-axr — SC5 DELIVERY ✅ RESOLVED 2026-08-08]: all three steps ran. `v1.6.2` was
  installed by hand (exit 0; local digest equal to the published asset byte-for-byte), `v1.6.3` was
  published as a normal release (`f0d1aaa`, tag `v1.6.3`, anonymous `latest` = `v1.6.3`), and
  Update PC completed in three seconds. **SC5 and SC7 observed met**; todo moved to `todos/done/`.
  Recorded by quick `260808-waa`.

- [quick 260805-axr — ROOT CAUSE STILL INFERENTIAL, and STAYS THAT WAY]: the flag half is observed
  (`CREATE_NO_WINDOW` is ignored beside `DETACHED_PROCESS`; a visible `find "7556"` window proved it),
  but the causal link from that to the blocked `find` **did not reproduce in-harness**. Under
  `cargo test` the full shipped combination — flag pair AND `tasklist | find` — passes in 0.82 s,
  because the parent process stays alive there; on hardware the parent exited immediately after the
  spawn. Both halves were fixed regardless, so the repair does not depend on which one was
  load-bearing. **The 2026-08-08 re-run proves the REPAIR, not the mechanism** — it did not isolate
  which half mattered, and nobody should later read it as having done so.

- [Phase 12 — RESEARCH OQ-1 STILL OPEN]: the Chrome extension file-lock question is unexercised at
  every version tried. Neither 12-16 Task 1 (1.5.1/1.5.2) nor the 2026-08-08 `1.6.3` install
  scheduled a `restartreplace` or hit `ErrorReplacingExistingFile`, so `RemoteControl.iss`'s
  deferred-replacement path has never actually run. Not a defect — untested code on a path that only
  arms when Chrome holds the file, which has never reproduced on this machine.

- [quick 260731-euq — SHIP-TOGETHER]: protoVersion is now **1.7** (binary opcode `0x03`, zoom). The next release MUST ship the server exe alongside the APK. An old server does NOT break — `UnknownOpcode` is dropped and counted per SPEC §9 rule 4, the handshake compares only the major component, so the session stays up and move/scroll/click keep working — but **pinch silently does nothing** until the server is updated. Same rule as the phase-10 keymap growth, same reason.
- [quick 260731-euq — KNOWN EDGE, accepted]: a keyboard-panel sticky Ctrl held at the instant of a pinch is dropped by the zoom arm's `Direction::Release` without updating `dispatch/held.rs` bookkeeping. Self-corrects on the next modifier interaction; consulting held state from the input thread was out of scope.
- [quick 260731-euq — STALE, unfixed]: `app/packages/remote_protocol/lib/src/version.dart` still declares `protoVersion = '1.1'` (stale since phase 1), aliased into `clientProtoVersion` at `handshake_fsm.dart:23`, so the phone advertises `"1.1"` in `hello` while the server is at `"1.7"`. Harmless (major-only comparison) but wrong. Left unfixed deliberately — changing what the client advertises is a handshake-path behaviour change with its own test surface.

- [Phase 3 — RESOLVED 2026-07-08]: Android UDP broadcast reception CONFIRMED on the owner's Xiaomi 25080RABDI (Android 16 / HyperOS) at the 03-04 early on-device checkpoint — beacons listed within seconds, continuous 2s-interval reception, no MulticastLock failure, no OEM filtering. Cleartext ws:// also proven under the new network_security_config. See 03-04-SUMMARY.md.
- [Phase 6]: apps.focus foreground-lock workarounds and EnumWindows filtering flagged as highest-fiddliness area — research recommends a phase-level spike during planning
- [Phase 2 — RESOLVED 2026-07-08]: Hard transport gate PASSED on-device (p50 = 6ms, p95 = 10ms on real WiFi, all four PAD-05 criteria). TCP_NODELAY empirical verification also resolved — sub-6ms p50 under continuous load with no traffic-pattern-dependent hitching. UDP-channel reconsideration NOT triggered. See 02-04-GATE-RESULT.md.
- [Phase 05 — KNOWN LIMITATION]: The presenter "start show" macro sends F5, which starts the slideshow in the PowerPoint desktop app (the locked SC4 target — works) but reloads the page in a web browser. Google Slides' present shortcut is Ctrl+F5, so starting a show from web Google Slides is out of scope for v1. This is a known limitation, not a bug — PowerPoint desktop is the supported presenter surface. (from quick task 260711-huz)

### Quick Tasks Completed

| # | Description | Date | Commit | Directory |
|---|-------------|------|--------|-----------|
| 260708-ejx | Fix WR-01 — pairing window re-pair loop | 2026-07-08 | 54cfcff | [260708-ejx-fix-wr-01-pairing-window-re-pair-loop](./quick/260708-ejx-fix-wr-01-pairing-window-re-pair-loop/) |
| 260711-huz | Fix browser zoom-in keymap (Plus → '=') + doc Google Slides presenter limitation | 2026-07-11 | b27f617 | [260711-huz-fix-browser-zoom-in-keymap-plus-document](./quick/260711-huz-fix-browser-zoom-in-keymap-plus-document/) |
| 260716-kba | Add QR pairing scanner to Flutter app | 2026-07-16 | c294a8b | [260716-kba-add-qr-pairing-scanner-to-flutter-app](./quick/260716-kba-add-qr-pairing-scanner-to-flutter-app/) |
| 260716-lp5 | Distribution prep: appId rename, release signing scaffold, DISTRIBUTION.md | 2026-07-16 | a6eaf8a | [260716-lp5-distribution-prep-appid-rename-release-s](./quick/260716-lp5-distribution-prep-appid-rename-release-s/) |
| 260716-n9e | README rework: user-facing install guide | 2026-07-16 | 840ed84 | [260716-n9e-readme-rework-user-facing-install-sectio](./quick/260716-n9e-readme-rework-user-facing-install-sectio/) |
| 260716-ns1 | App branding: pointer logo, exe icon, Android launcher icons | 2026-07-16 | 1279415 | [260716-ns1-app-branding-pointer-logo-exe-icon-embed](./quick/260716-ns1-app-branding-pointer-logo-exe-icon-embed/) |
| 260716-oi2 | Browser tab list + switching via Chrome extension (Tab Bridge, protocol 1.4) | 2026-07-16 | 44629e4 | [260716-oi2-browser-tab-list-and-switching-via-chrom](./quick/260716-oi2-browser-tab-list-and-switching-via-chrom/) |
| 260716-sme | Tab-group visibility — view-only group headers in the phone tab list (protocol 1.5) | 2026-07-16 | a08d992 | [260716-sme-add-tab-group-visibility-to-browser-tabs](./quick/260716-sme-add-tab-group-visibility-to-browser-tabs/) |
| 260729-38z | Windows installer for the tray server (Inno Setup, shortcuts, autostart migration, single-instance guard) | 2026-07-29 | 9b10180 | [260729-38z-windows-installer-for-tray-server](./quick/260729-38z-windows-installer-for-tray-server/) |
| 260729-42w | App version identity (1.3.0+4) + Settings About row | 2026-07-29 | cf7005c | [260729-42w-app-version-identity-and-about-row](./quick/260729-42w-app-version-identity-and-about-row/) |
| 260729-4rg | No console window on launch + rolling file logging | 2026-07-29 | 564a744 | [260729-4rg-hide-console-window-and-add-file-logging](./quick/260729-4rg-hide-console-window-and-add-file-logging/) |
| 260729-58x | Tab-group visual hierarchy — grouped runs contained in a tinted `_GroupBlock` | 2026-07-29 | 088c53b | [260729-58x-fix-tab-group-visual-hierarchy-on-the-br](./quick/260729-58x-fix-tab-group-visual-hierarchy-on-the-br/) |
| 260730-bm0 | Ship v1.4.0-rc1 prerelease with phase 11 bookmarks artifacts (server 1.4.0, app 1.4.0+7, extension 1.2.0) | 2026-07-30 | 2fca0cb | [260730-bm0-ship-v1-4-0-rc1-prerelease-with-phase-11](./quick/260730-bm0-ship-v1-4-0-rc1-prerelease-with-phase-11/) |
| 260731-d45 | Close 2 deferred items: `noPairing` gets its own copy (client-only, zero wire change); group titles trimmed of lone surrogates via a shared `capTitle(s, max)` | 2026-07-31 | 0cd5104, 081df65 | [260731-d45-close-deferred-nopairing-copy-and-group-title-cap](./quick/260731-d45-close-deferred-nopairing-copy-and-group-title-cap/) |
| 260731-euq | Pinch-to-zoom: binary opcode `0x03` executed as a Ctrl-held wheel tick, spread-vs-translation gesture arbitration locked per episode (protoVersion 1.7) | 2026-07-31 | d2900af, 3a7b0c8 | [260731-euq-add-pinch-zoom-to-trackpad-binary-opcode](./quick/260731-euq-add-pinch-zoom-to-trackpad-binary-opcode/) |
| 260801-r8x | Stage `server/Cargo.lock` in the release commit — Codex P1 on PR #1: cargo rewrites the lockfile during the installer build, so leaving it out made the tag name a stale tree (`cargo build --locked` fails) and left dirt that tripped the next run's preflight | 2026-08-01 | 8b875b1 | [260801-r8x-stage-server-cargo-lock-in-the-release-c](./quick/260801-r8x-stage-server-cargo-lock-in-the-release-c/) |
| 260805-axr | Fix the PC self-update helper wedge — `CREATE_NO_WINDOW` alone (not the invalid `DETACHED_PROCESS` pair), a pipe-free exe-lock wait, a timeout that relaunches instead of jumping past it, a `%TEMP%` orphan sweep, and the first tests that actually execute `spawn_helper` | 2026-08-05 | fad11fe, e585784, 65ddf91 | [260805-axr-fix-the-pc-self-update-helper-wedge-spaw](./quick/260805-axr-fix-the-pc-self-update-helper-wedge-spaw/) |
| 260808-waa | Record the phase 12 SC5/SC7 closure — `1.6.2` hand-installed, `1.6.3` published, PC self-update observed working on hardware in three seconds; 12-18's `requirements-not-met` emptied and the helper todo closed | 2026-08-08 | c728a30, 0858013, 096cef5 | [260808-waa-record-the-phase-12-sc5-sc7-closure-on-h](./quick/260808-waa-record-the-phase-12-sc5-sc7-closure-on-h/) |
| 260809-ipc | Unify the trackpad's docked keyboard panel with the full keyboard — ONE `KeyboardInputController` owns the stuck-key model for both surfaces, the panel becomes the same four swipeable pads with the shared tab bar and an inset-correct per-pad height that keeps the trackpad live, and the Nav/Fn/Num row-group surface is retired (863 tests, was 832; analyze clean) | 2026-08-09 | 5c544f5, af8dec4, 9838bdf, da105c6 | [260809-ipc-unify-the-trackpad-docked-keyboard-panel](./quick/260809-ipc-unify-the-trackpad-docked-keyboard-panel/) |
| 260811-wxr | Close the v1.0 audit's gaps — CONN-04's beacon binding moved to app scope (`attachBeacons` was screen-scoped and unreachable on a cold start landing on the dashboard, so the D-06 short-circuit could never fire), plus the stale requirement tracing and a SUPERSEDED banner on 02-VERIFICATION.md (865 tests, was 863; analyze clean) | 2026-08-11 | ab51477, 776e290, 620b2a8 | [260811-wxr-close-v1-0-audit-gaps-conn-04-beacon-bin](./quick/260811-wxr-close-v1-0-audit-gaps-conn-04-beacon-bin/) |
| 260812-tsw | Release a LOCKED modifier when the keyboard panel is dismissed — `dispose()` and a new `dismissed()` share one LIVE-only flush in the D-95 owner, called from the panel's collapse edge, so a dismiss no longer leaves a modifier welded down on the PC with no chip to release it; semantic recorded (release, not keep-and-indicate) (872 tests, was 865; analyze clean) | 2026-08-12 | 2779ecf | [260812-tsw-release-a-locked-modifier-when-the-keybo](./quick/260812-tsw-release-a-locked-modifier-when-the-keybo/) |
| 260812-uge | Drop reliable frames sent while disconnected — `SendPolicy.channelUp` makes a no-socket send a DROP instead of a deferred delivery, so nothing typed, clicked or confirmed during an outage is replayed into whatever window is focused at re-auth (`power`+`confirm` rode this queue too); knowingly reverses the phase-3 lossless-blip rule, handshake window still queues (877 tests, was 872; analyze clean) | 2026-08-12 | 991860f | [260812-uge-drop-reliable-frames-sent-while-disconne](./quick/260812-uge-drop-reliable-frames-sent-while-disconne/) |
| 260812-uq8 | Replace the no-socket drop with a 5s reliable-queue TTL — takes the option `260812-uge` rejected: `SendPolicy` loses `channelUp`, gains the house `nowMillis` seam + a 5s `ttl`, and ages frames out by their queued-at stamp (expiry runs before the `maxQueue` bound so corpses cannot overflow a live frame). Backoff being 1/2/4/8s ±20%, 5s covers a blip recovering on redial #1–#2 and stops short of #3, restoring the phase-3 lossless-blip rule; a late replay stays impossible. The queue now outlives a teardown, so it gained an owner — `_queuedForKey` clears it on a target switch and `CloseEffect` clears it on explicit disconnect, or a frame typed at PC A would land on PC B (882 tests, was 877; analyze clean) | 2026-08-12 | 18346b3 | [260812-uq8-replace-the-no-socket-drop-with-a-5s-rel](./quick/260812-uq8-replace-the-no-socket-drop-with-a-5s-rel/) |
| 260815-a27 | Size the tray flyout to its measured content instead of a hardcoded 398px — the connected-device card is conditional (~60px), so with a phone connected the fixed non-resizable window clipped its own bottom: `Settings` was sliced in half and `Quit` was unreachable, meaning the tray offered no way to quit during any UAT session. `next_height`/`anchor_bottom_right` are pure and tested (7 tests); the re-anchor is load-bearing rather than polish because winit's `request_inner_size` passes `SWP_NOMOVE`, so sizing alone would grow the window downward under the taskbar. Confirmed on hardware against the v1.7.1 install (130 server-windows tests, 327 workspace; release build zero warnings) | 2026-08-15 | 8cb9fd5, 33b15d5 | [260815-a27-fix-tray-flyout-clipping-its-bottom-rows](./quick/260815-a27-fix-tray-flyout-clipping-its-bottom-rows/) |
| 261201-mue | Replace the blue-tinted palette with neutral greys and a hand-written Material scheme (reverses D-12) | 2026-12-01 | 70588bc | [261201-mue-replace-the-blue-tinted-palette-with-neu](./quick/261201-mue-replace-the-blue-tinted-palette-with-neu/) |

## Deferred Items

Items acknowledged and deferred at the v1.0 milestone close on 2026-08-12.
None is a blocker; each is recorded so it leaves the live tree triaged rather
than silently archived. The pre-close audit reported 19 open items — 15 were
stale or missing frontmatter, corrected in `b28f32a`; these are the remainder
plus the audit's own tech-debt list.

| Category | Item | Status | Deferred At |
|----------|------|--------|-------------|
| verification | Phase 02 — `02-VERIFICATION.md` reads `gaps_found` and is left that way ON PURPOSE. It is stale, not failing: it was never re-run after 02-03 built the client half it complained was missing, and it is superseded by `02-04-GATE-RESULT.md` (hard gate PASS, p50 6ms / p95 10ms on real WiFi). The file carries a SUPERSEDED banner pointing there. | accepted | 2026-08-12 |
| verification | Phases 06, 08, 09 and 12 have no `VERIFICATION.md`. Outcome evidence exists for each — 06-UAT.md (complete, SC1-SC5 pass), 08-06-SUMMARY.md (UAT-gated), 09-08-SUMMARY.md (owner-approved on-device visual UAT), and the 2026-08-08 on-hardware SC5/SC7 observation for 12. Documentation debt, not unproven work. | open | 2026-08-12 |
| design decision | Phase 04 — offline input queueing. Text typed DURING a disconnect still flushes into the PC on re-auth. Reported at the 2026-07-10 UAT, never decided. **RESOLVED 2026-08-12 by quick `260812-uge`** (commit `991860f`): decided DROP, not defer — `SendPolicy.channelUp` made a no-socket send a drop, covering the sharper cases the UAT never named (`power`+`confirm`, `tabs.close`/`bm.remove`). **SUPERSEDED the same day by quick `260812-uq8`** (commit `18346b3`), which took the TTL option `-uge` had rejected: `channelUp` is gone and the queue is bounded in time at 5s instead. Backoff being 1/2/4/8s ±20%, that covers a blip recovering on redial #1 or #2 and stops short of #3 — so the phase-3 lossless-blip rule is restored while the minutes-later replay stays impossible. Cost: a frame may be replayed up to 5s late. | resolved | 2026-08-12 |
| ux | Phase 11 item 2 — press-and-HOLD on a tab-row star for >100ms also fires the row's `onTapDown` → `tabs.activate`. Benign tab switch that self-heals on the next `tabs.changed`; a fix changes the shipped press-down feel. | open | 2026-08-12 |
| ux | Phase 11 item 3 — bookmark truncation copy reads as unintuitive. Production behaviour, not an edge case: the owner's collection is 538 nodes against a 500 cap, so the line is always on screen. Owner: "mark as open problem and keep for later to solve." | open | 2026-08-12 |
| ux | Phase 11 item 4 — the 100ms press flash is imperceptible on bookmark LINK rows. Pre-existing perceptual issue; changing flash duration is a motion-budget change against 11-UI-SPEC. | open | 2026-08-12 |
| test coverage | Keymap cross-language lockstep (`CLIENT_KEY_CODES` ↔ `kClientKeyCodes`, 57/57 exact today) has NO automated gate, unlike the fixture tree. A one-sided edit would fail no build and surface as a dead key. | open | 2026-08-12 |
| test coverage | Nyquist validation — 0 of 12 phases carry `status: validated`. Coverage TODO, not a compliance failure. | open | 2026-08-12 |
| enhancement | Multicast foreground gating (from quick 260811-wxr) — needs a generation counter in `BeaconListener` first, since `start`/`stop` have no guard and an interleaved pair silently strands the listener. | open | 2026-08-12 |
| research | Phase 12 RESEARCH OQ-1 — the Chrome extension file lock is still UNEXERCISED. No install to date scheduled a `restartreplace`, so `RemoteControl.iss`'s deferred-replacement path has never run. Not a defect; still unproven. | open | 2026-08-12 |

## Session Continuity

Last session: 2026-08-25T02:20:47.168Z
Stopped at: Phase 15 UI-SPEC approved
Resume file: .planning/phases/15-raised-keyboard/15-UI-SPEC.md

Previous session: 2026-08-12T16:20:00.000Z — quick 260812-tsw closed the last pending
todo (a dismissed keyboard panel releases a locked modifier on the PC); v1.0 was closed
and archived, and v1.1 was started.

## Operator Next Steps

- Review `.planning/ROADMAP.md` (Phases 13-18) and `.planning/REQUIREMENTS.md` `## Traceability`
- Plan the first phase with `/gsd-plan-phase 13 --research-phase`
- **Phase 13's first plan must be the D5 back-dismiss spike.** `SummonBackGuard` is
  unproven: `PopScope` registers with the enclosing `ModalRoute`, and above the Navigator
  there is no route, so it is a silent no-op — no error, no warning, no log. If it does
  not intercept back from a route below a `MaterialApp.builder` shell, the host shape
  changes, and Phase 13 is the cheapest place in the milestone for that to happen

- Two cheap pre-planning checks named by research: does `AndroidManifest.xml` already
  declare `android:enableOnBackInvokedCallback="true"` (2 min), and how many existing
  `PopScope`/`WillPopScope` usages are there (5 min — they AND with the bar's)

- Research flags: Phases 13 and 15 want `--research-phase`; 14, 16, 17 and 18 use
  established patterns and should skip it

- The ten v1.0 deferred items above stay deferred through v1.1
