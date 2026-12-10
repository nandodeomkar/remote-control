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

## GAP — no GENERIC guard that a bottom-pinned screen reserves for the bar

> **CORRECTED 2026-08-15, after 13-VERIFICATION.md checked it by looking.**
> This item was first filed claiming "nothing pins that pinned bottom content
> clears the bar," recommending a widget test asserting the browser macro grid
> sits above the bar. **That test already exists** — `expectFooterAboveBar` at
> `test/shell/summon_shell_test.dart:817-825` asserts
> `getRect(BrowserMacroGrid).bottom <= bar.top`, called from both named browser
> reach cases at 360x640, and 13-08 shipped it (`df0c67c`) *before* the UAT that
> reported it missing. Acting on the original wording would have had Phase 14
> rewrite a test it already owns and miss the real exposure. The corrected item
> is below.

BAR-05 is reserved by ONE injection: `summon_shell.dart:388-395` adds
`kSummonBarHeight` to both `padding.bottom` and `viewPadding.bottom`, and each
screen's `SafeArea` consumes it. Zero per-screen edits — which is the design's
whole virtue, and also where its one unguarded failure mode lives:

> **A FUTURE screen that pins content to the bottom WITHOUT a `SafeArea` fails
> BAR-05 silently.** Its bottom content is buried under the bar, there is no
> error, no assert and no log, and no test in the suite would notice — because
> every existing assertion names a screen that already exists.

What IS covered today: `expectFooterAboveBar` pins the Browser macro grid
specifically, at two named reach cases. `browser_screen.dart` is the app's only
pinned-footer screen (macro grid at `:648-658`, inside the `SafeArea` at `:600`),
it is guarded by that test, and it was independently confirmed on hardware in
13-10's UAT.

What is NOT covered: the composition rule itself. The guarantee is per-screen and
hand-written, so it protects the screens someone remembered.

**Suggested fix — a source guard, not another per-screen widget test.** The house
already has three of these (`push_sites_guard_test.dart`, `icons_guard_test.dart`,
`theme_tokens_guard_test.dart`) and `push_sites_guard_test.dart` is the closest
analog: it scans `lib/` for a construction that must never appear bare, with a
deliberate allowlist. The equivalent here asserts every screen-level `Scaffold`
body either sits inside a `SafeArea` or is explicitly allowlisted. That catches
the screen nobody remembered, which is the actual risk; a fourth per-screen rect
assertion does not.

**Suggested owner:** Phase 14 or 15 — both mount real content into the surface and
will be reasoning about this geometry anyway. **Read the correction above first**:
do not re-add `expectFooterAboveBar`.

## From Phase 15 (raised keyboard)

- **CR-3 Option 2 — make ArrowsPad's short row/gap and FnPad's Esc row flexible.** At device
  D's 101dp pad viewport both overflow by 11px (accepted, asserted ≤16). Fixing it edits
  shared pads, so it also fixes the docked panel's latent case at ~96dp. Not done in Phase 15
  because the extraction had to stay behaviour-neutral (SC5).
