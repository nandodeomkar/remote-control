# Phase 13 — deferred items

Out-of-scope discoveries found while executing this phase. Logged, **not fixed**
(the executor's scope boundary: only issues directly caused by the current
task's changes are auto-fixed).

---

## D1 — `BrowserMacroGrid` overflows horizontally by 12px at 360dp width

**Found:** 13-08 Task 1, writing the two browser reach cases at 360x640.

**Symptom:** `A RenderFlex overflowed by 12 pixels on the right.` — one macro
key's `Row` (`lib/browser/browser_screen.dart:377`), laid out in a 158dp cell.

**It is pre-existing and it is not the bar.** Verified by hand against a bare
`MaterialApp(home: BrowserScreen())` at the same 360x640 viewport with **no
shell mounted at all**: identical overflow, identical 12px, exactly one
reported exception. The summon reservation is vertical only and changes no
horizontal constraint, so it cannot have caused this.

**It was very likely never real.** Widget tests render in the test font, where
every glyph is a full em — the same measurement trap `13-UI-SPEC` already flags
for Phase 18's chip row (its 7.3px may not exist with the shipped face). The
existing browser suite never exercised it because
`browser_screen_test.dart::_pumpScreen` drives 800x1600.

**Why not fixed here:** BAR-05 is reserved through one injection with **zero
per-screen edits**, and 13-08's verify asserts `git diff --name-only -- lib/`
is empty for exactly that reason. Editing `browser_screen.dart` to silence this
would destroy the property the plan is testing.

**How 13-08 handles it:** `drainPreExistingHorizontalOverflow` in
`test/shell/summon_shell_test.dart` drains it and **asserts what it swallows** —
the message must say `on the right`. A vertical overflow, which is the failure
the reach cases exist to catch, does not match and fails the test.

**Suggested owner:** whoever next touches the browser macro row, or Phase 18
if it takes the same measurement pass over the chip row. Confirm on hardware
at 360dp before spending anything on it.

---

## The browser macro row's horizontal overflow — RESOLVED ON HARDWARE, not deferred

The item above suspected the browser macro row's overflow was an artifact of the
800x1600 test viewport and the widget-test font, and asked whoever next touched
it to "confirm on hardware at 360dp before spending anything on it."

**That confirmation now exists.** Plan 13-10's hardware UAT captured the Browser
screen on the owner's real device (screen recording, 2026-08-15, v1.7.0 release
build, 576x1280). At ~0:89 and ~0:95 the complete 7-action macro grid renders
cleanly — Back · Forward · New tab · Close tab · Refresh · Zoom out · Zoom in —
with no visible horizontal overflow, no clipped label, and the whole grid clear
of the summon bar.

**Spend nothing on it.** It was the test font, exactly as suspected.

---

## COVERAGE GAP — nothing pins "pinned bottom content clears the bar"

Surfaced by plan 13-10's UAT, and deliberately not absorbed into it (a new test
file is not a one-constant change).

BAR-05 is reserved by ONE injection: `summon_shell.dart:388-395` adds
`kSummonBarHeight` to both `padding.bottom` and `viewPadding.bottom`, and each
screen's `SafeArea` consumes it. That is a good design — zero per-screen edits —
but it has an unguarded failure mode:

> **A screen that pins content to the bottom WITHOUT a `SafeArea` silently fails
> BAR-05, and no test in the suite would notice.**

The geometry suite pins the inset arithmetic across five driven viewports;
`push_sites_guard_test.dart` pins the route guard. Neither pins the composition.
The only thing that ever checked it was a human looking at a screen.

`browser_screen.dart` is the app's only pinned-footer screen today (its macro
grid at `:648-658`, inside the `SafeArea` at `:600`), and it is correct — proven
on hardware above. **The exposure is not today's screen; it is the next one.**

**Suggested fix:** a widget test at a real device viewport that pumps the Browser
screen inside `SummonShell` and asserts the macro grid's bottom edge is above the
bar's top edge. Cheap, and it converts the one thing this phase could only verify
by eye into something the build verifies forever.

**Suggested owner:** Phase 14 or 15 — both mount real content into the surface and
will be reasoning about this exact geometry anyway.
