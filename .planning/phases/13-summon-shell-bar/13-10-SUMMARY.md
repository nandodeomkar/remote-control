---
phase: 13-summon-shell-bar
plan: 10
subsystem: hardware-uat
tags: [uat, hardware, SC5, MOT-01, BAR-01, BAR-05, RET-03, SC3, CR-1, CR-3, T-13-03, T-13-17, D-13-09, D-13-14]
status: complete

requires:
  - "13-04: the five-driven-viewport geometry pins — the arithmetic this plan judged on a real device"
  - "13-05: the dismiss-vocabulary suite, including the two predictive-back observations it deferred to hardware"
  - "13-06: the browser's back-priority resolution — the screen this plan eyeballed at real device height"
  - "13-08: the overlay contracts and the named reach cases"
  - "13-09: the focus gate and the QR suppressor — the last code landing before UAT"
provides:
  - "13-UAT-RECORD.md — six hardware observations, every slot filled, as facts Phases 14/15/17/18 inherit"
  - "RET-03 SATISFIED: the full-screen Trackpad tile is justified, confirmed by the owner on hardware"
  - "The SC3 predictive-back BASELINE, with its own evidentiary limit written into it"
  - "T-13-03 discharged with frame evidence rather than an assertion"
  - "CR-1 validated: resting-and-connected is kText, confirmed against kMuted and kAccent in one pass"
  - "Two deferred findings, one of them a real coverage gap"
affects:
  - "Phase 14 (raised trackpad): inherits RET-03 as SATISFIED and 231dp as a judged number. Do NOT re-derive either. Also inherits the motion budgets unchanged — 200ms raise / 150ms lower are owner-approved and the raised trackpad reuses this controller."
  - "Phase 15 (raised keyboard): sizes its four pads inside a CONFIRMED 432dp box (383dp of content, ~15dp headroom). The box is no longer provisional."
  - "Phase 16 (bubble retirement): the bubble's 234dp was compared against on hardware BEFORE deletion. That comparison is now impossible to make again — it is recorded here or it is lost."
  - "Phase 17 (bar identity): builds state styling on a resting tone that was looked at, not assumed."
  - "Phase 18 (chip row): the browser macro row's suspected horizontal overflow is RESOLVED on hardware — it was the widget-test font. The same measurement trap is flagged for the chip row's 7.3px; expect the same answer."

tech-stack:
  added: []
  patterns:
    - "An occlusion question is answered with a frame, never with prose — the two failure modes are indistinguishable in a sentence and obvious in a screenshot"
    - "A hardware record states its own evidentiary limit, so a later reader knows the strength of what it is comparing against"
    - "Constants declared tunable are shipped at derived values and then judged; 'no tuning needed' is a result, not an absence of one"
---

# Plan 13-10 — Hardware UAT

**Six observations no test can make, all six made. No constant changed.**

## Outcome

| # | Item | Verdict | Tuning |
|---|------|---------|--------|
| 1 | Felt latency — 200/150/200ms | raises, lowers and swaps "nicely" | **none** |
| 2 | Trackpad height — 280 → 231dp | beats the bubble's 234; full screen still clearly larger | **none** |
| 3 | Keyboard height — 432 → 383dp | "looks good", not too tall | **none** |
| 4 | Resting connected tint (CR-1) | grey → white → blue, all three distinct | **none** |
| 5 | System back (SC3) | baseline recorded: closes the app, no peek noticed | n/a — baseline |
| 6 | Browser at device height · power dialog | both PASS, from frame evidence | **none** |

`summon_geometry.dart` is byte-unchanged by this plan. Six constants were declared tunable,
shipped at values derived from arithmetic rather than from a device, and every one survived
contact with the hardware — judged on the **v1.7.0/v1.7.1 release build** (AOT), a stricter
surface than the debug APK this plan specified.

## What this closes downstream

**RET-03 is SATISFIED.** The owner confirms the full-screen Trackpad screen is still clearly
the larger, more precise surface, so the raised 231dp pad does not replace it. Phase 14
inherits a verdict, not an assumption — which is exactly what `13-CONTEXT.md` demanded when
it warned "do not let Phase 14 assume RET-03 passes". The 3dp deficit against the retired
bubble window was judged directly and does not read as a downgrade.

**The SC3 baseline exists, and states its own limit.** Back from the hub closes the app with
no peek the owner noticed — the expected consequence of D-13-01, which enabled nothing. The
record says plainly that this is "no peek noticeable in ordinary use", NOT a frame-level
assertion about the compositor, so any future comparison is made on the same footing.

**T-13-03 is discharged with evidence.** The power double-confirm renders centred with Cancel
and Restart well clear of the bar, read off a frame.

## The one thing that nearly went in wrong

The owner's first report on item 6 was *"the browser control buttons exist at the bottom so
an unraised bar covers those buttons"* — which reads as a BAR-05 defect, and would have been
recorded as one. A screen recording showed the opposite: with nothing raised, the complete
7-action macro grid renders fully, cleanly stacked above the bar. What the owner saw was the
**raised surface** covering the macro grid, which is SUM-01 working as specified.

"The bar covers X" and "the raised surface covers X" are indistinguishable in prose and
obvious in a frame. Recorded as a practice: **an occlusion question gets a frame, not a
sentence.**

The recording also confirmed **OQ-3** for free — in every raised frame the bar stays fully
visible below the surface with both glyphs intact. Vertical stacking, not z-order, and the
bar is never occluded. That clarification is now written into the record so a later reader
does not re-litigate it.

## Findings deferred — NOT absorbed here

1. **In-app route peeking has never existed in this app.** Filed as a deferred *idea* with
   its evidence, not as work. Nothing regressed because there was never anything there.

2. **GAP: no GENERIC guard that a bottom-pinned screen reserves for the bar.** *(This item
   was first written as "nothing pins that pinned bottom content clears the bar" and that was
   wrong — `expectFooterAboveBar` at `test/shell/summon_shell_test.dart:817-825` already
   pins the Browser macro grid, shipped by 13-08 before this UAT. Corrected by
   `13-VERIFICATION.md`; the original is left visible in the record with the reason.)*
   The real exposure is narrower: BAR-05 rides one injection (`summon_shell.dart:388-395`)
   consumed by each screen's `SafeArea`, and every existing assertion names a screen that
   already exists — so a **future** bottom-pinned screen without a `SafeArea` fails silently.
   Fix is a source guard in the `push_sites_guard_test.dart` style, not another per-screen
   rect assertion. Recommended to Phase 14 or 15. Not absorbed: a new test file is not a
   one-constant change.

3. **The browser macro row's suspected horizontal overflow is RESOLVED** — it was the
   widget-test font, exactly as `deferred-items.md` suspected. Spend nothing on it.

## Verification

- `flutter test` — **991 passed, all green**, run as the phase's closing gate (exit 0).
  Identical to 13-09's count, which is the expected result: this plan changed no `lib/` code,
  so a moved number would itself have been the finding.
- `summon_geometry.dart` unchanged, so the geometry and motion suites cannot have moved
- Every observation is durable in `13-UAT-RECORD.md`, in the phase directory, with the
  downstream consumer named per item — T-13-17 satisfied
