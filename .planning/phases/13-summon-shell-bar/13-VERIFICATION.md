---
phase: 13-summon-shell-bar
verified: 2026-08-15T02:30:00Z
status: passed
# status was passed-with-concerns until 2026-12-01. Normalised on the owner's instruction because gsd-core now accepts only passed, gaps_found or human_needed. The non-blocking concerns below are unchanged.
score: 10/10 requirements delivered · 5/5 success criteria met
blocks_phase_14: false
verification_mode: initial
suite:
  command: "cd app/remote_control && flutter test"
  result: "991 passed, exit 0 — run by the verifier, not quoted from a SUMMARY"
  phase_suites: "flutter test test/shell test/push_sites_guard_test.dart test/browser/browser_back_priority_test.dart — 108 passed, exit 0"
  analyze: "flutter analyze --no-fatal-infos — No issues found! (73.5s)"
hardware_only_coverage: 6   # every one observed; see § Covered ONLY by hardware
concerns:                   # none blocking — all documentation / evidence-shape
  - id: C1
    severity: low
    blocks_phase: false
    statement: "The phase's own documented COVERAGE GAP is overstated — the test it recommends already exists"
  - id: C2
    severity: low
    blocks_phase: false
    statement: "STATE.md, ROADMAP.md and 13-VALIDATION.md all understate completion (say 9/10; 13-10 is done and committed)"
  - id: C3
    severity: low
    blocks_phase: false
    statement: "13-UAT-RECORD.md frontmatter `device:` is still the literal placeholder"
  - id: C4
    severity: low
    blocks_phase: false
    statement: "SC4's first half is proven by mechanism + type inference; no test composes the real pairing sheet with the bar, and it was not looked at on hardware"
not_gaps:                   # checked, and deliberately NOT reported as gaps
  - "The empty overlay — Phases 14/15 fill it (phase boundary, D-13-08)"
  - "The inert 48dp handle — D-13-07; SUM-05 is mapped to Phase 14, not here"
---

# Phase 13: Summon Shell & Bar — Verification Report

**Phase Goal:** A permanent two-icon bar rides every screen including the hub, and tapping an
icon raises a correctly-sized *empty* overlay in place with a complete dismiss vocabulary —
settling the host shape, the inset arithmetic, the bar's scope and the motion constants while
the overlay still contains nothing that can confuse a failure.

**Verified:** 2026-08-15 · initial verification · goal-backward, not task-forward
**Verdict:** **PASSED WITH CONCERNS** — every requirement is in shipped code with named
tests; every hardware item is observed; all four concerns are documentation or
evidence-shape, none of them block Phase 14.

---

## How this was verified

Nothing below is taken from a SUMMARY. Every row was resolved by reading the shipped file at
the named line, or by running the named test. The two suite runs were executed by the
verifier:

| Check | Command | Result |
|---|---|---|
| Full suite | `cd app/remote_control && flutter test` | **991 passed, exit 0** |
| Phase suites only | `flutter test test/shell test/push_sites_guard_test.dart test/browser/browser_back_priority_test.dart` | **108 passed, exit 0** |
| Static analysis | `flutter analyze --no-fatal-infos` | **No issues found!** |
| Debt-marker scan | `TODO\|FIXME\|XXX\|TBD\|HACK\|PLACEHOLDER` over `lib/shell/`, `lib/main.dart`, `test/shell/` | **zero** (one prose match: `summon_handle.dart:15` says the handle has *no* "coming soon" treatment) |

The 991 matches the number `13-10-SUMMARY.md` reported — but it is recorded here because it
was re-run, not because it was claimed.

---

## Per-requirement verification

| Req | Delivered? | Where it lives in shipped code | What proves it |
|---|---|---|---|
| **BAR-01** — permanent two-icon bar on the hub and every tool screen | ✓ YES | `lib/main.dart:122` mounts `SummonShell` at `MaterialApp.builder`, so its subtree is an **ancestor of the Navigator** and reaches all 14 screens with zero per-screen edits. Bar band: `lib/shell/summon_bar.dart:132-179` | `summon_shell_test.dart` — *"BAR-01: the bar renders on the root route and on a pushed tool route, with a byte-identical Rect on both"*. Hardware: UAT item 6 (bar present over Browser and over the Power confirm dialog) |
| **BAR-02** — bar stays visible and tappable while a surface is raised; surface on top of it, never under | ✓ YES | `summon_shell.dart:381-511` — five-child `Stack` with **the bar last**, so it paints over the sliding surface and (reverse paint order) wins hit tests in its own rect on every frame | `summon_shell_test.dart` — *"BAR-02/I1: the surface rests ON the bar — surfaceRect.bottom equals barRect.top"*, *"BAR-02/I2: 56dp full-width band …"*, *"BAR-02: the bar wins taps in its own rect MID-ANIMATION, while the sliding surface geometrically covers it"*. `summon_geometry_test.dart` re-asserts I1/I2 on all five driven viewports. Hardware: UAT item 6 note — *"in every frame with a surface raised, the bar remains fully visible below it with both glyphs intact"* |
| **BAR-03** — keyboard icon disabled whenever a local text field holds focus | ✓ YES | `summon_bar.dart:105-112` `localTextFieldHasFocus()` — a property of the **focused node**, naming no screen; wrapped by a `ListenableBuilder` scoped to **one 56×56 slot** (`summon_bar.dart:161-174`). Disabled rendering: `summon_icon_button.dart:151-154` (glyph swap to `keyboard_off_rounded`, `onTap: null`) | `summon_bar_focus_gate_test.dart` — 9 cases, including *"with NOTHING focused the keyboard icon is enabled — the case the milestone's absent-focus predicate would fail"*, *"focusing a text field in the body disables the keyboard icon and leaves the trackpad icon live"*, *"the disabled icon's tap does nothing and produces no ripple"*, *"a focus change rebuilds ONLY the keyboard icon subtree"*. See **C4** for the one evidence-shape caveat |
| **BAR-04** — bar suppressed entirely on the QR scan screen | ✓ YES | `lib/shell/summon_bar_suppressor.dart` (depth-**counted**, both edges deferred to end-of-frame), mounted at exactly one site: `lib/screens/pairing_dialog.dart:372` `SummonBarSuppressor(child: QrScanScreen())` | `summon_bar_scope_test.dart` — 7 cases, including *"under suppression the bar is ABSENT — its key resolves to nothing, not to a hidden or zero-sized bar"*, *"THE FLICKER PROOF: across a full push/pop pair …"*, *"releasing ONE suppressor while another is still mounted leaves the bar suppressed — the case a boolean gets wrong"* |
| **BAR-05** — every screen's content stays fully reachable | ✓ YES | **One** injection, zero per-screen edits: `summon_shell.dart:388-395` adds `kSummonBarHeight` to both `padding.bottom` and `viewPadding.bottom` and leaves `viewInsets` untouched; each screen's existing `SafeArea` consumes it | `summon_shell_test.dart` — the three named 640dp reach cases (browser TAB LIST, browser BOOKMARKS, the already-scrolling HUB GRID), each asserting the last row is above `barRect.top` **and** still hit-testable, plus `expectFooterAboveBar` (`:817-825`) on the browser's pinned macro grid. Hardware: UAT item 6 — frame evidence, PASS |
| **SUM-01** — tapping a bar icon raises that surface without navigating away | ✓ YES | `summon_shell.dart:221-284` `_onRaisedChanged` drives controllers only; `summon_icon_button.dart:179` `onTap` is the controller toggle and nothing else | `summon_shell_test.dart` — *"SUM-01/SUM-03: tapping the trackpad icon raises a surface in place and tapping it again lowers it"* and *"SUM-01: raising navigates NOWHERE — no push, pop, replace or remove crosses a raise or a lower"* (a `NavigatorObserver` proves the negative) |
| **SUM-02** — nothing beneath resizes or reflows; outside taps still land | ✓ YES | The surface is a `Positioned` **sibling** of the `Navigator` (`summon_shell.dart:460-497`), never an ancestor | `summon_shell_test.dart` — *"SUM-02: a tappable widget in the body outside the surface still receives its tap"*, *"… INSIDE the raised surface's rect does not receive the tap"* (the negative control that makes the positive meaningful), *"SUM-02: nothing beneath the surface RESIZES — a body widget's Rect is identical before and after a raise"* (the probe is **bottom-aligned**, so a resize contract would move it) |
| **SUM-03** — tapping the same icon dismisses | ✓ YES | Same seam; reverse from the **live** value, no queue, no input lockout | `summon_motion_test.dart` — *"SUM-03/D-13-10 case 3: the swap is ONE motion — the surface never leaves the bar and the raise controller never moves"*, *"SUM-03 case 4: a tap landing mid-animation reverses from the LIVE value"*, *"D-13-10 case 5: the ONE dismiss seam fires on the lower edge AND the swap edge, and each surface reports exactly once"* |
| **SUM-04** — Android back dismisses a raised surface before popping | ✓ YES | `lib/shell/summon_back_guard.dart` — per-route `PopScope` with `canPop: !(raised && ownerGuardId == id)` (`:140`), lower deferred by one microtask (`:165`) so every voter reads identical state. `pushGuarded` (`:68-72`) is the one route-construction seam, used at **7 call sites** (hub tile, hub→settings, device-list→hub, pairing→QR, settings→device-list, settings→updates, bubble expand) | `summon_back_guard_test.dart` — 6 cases (ownership D-13-02; the orphan D-13-03; no-retained-route; by-value stack; no `Route` type named; modal routes stay un-guarded). `summon_back_guard_spike_test.dart` — S1/S2/**S3** (*"a PopScope in the builder itself is a SILENT no-op"* — the test that stops a future "simplification" up into the shell). `browser_back_priority_test.dart` — D-13-05. `push_sites_guard_test.dart` — source-scanning ban on bare `MaterialPageRoute`, verified by me: **zero** bare constructions outside `lib/shell/`. Hardware: UAT item 5 — *"Back from raised surface lowers the surface"*, across two sessions |
| **MOT-01** — 200ms summon, 150ms dismiss | ✓ YES | `summon_geometry.dart:155-163` — `kSummonRaiseDuration` 200 / `kSummonLowerDuration` 150 / `kSummonSwapDuration` 200; one controller, two budgets (`summon_shell.dart:118-122`) | `summon_motion_test.dart` — *"MOT-01 case 1: the summon takes 200ms — not a cut, and not longer than 250ms"* and *"MOT-01 case 2: the dismiss takes 150ms — and a 200ms dismiss fails the 160ms mark"* (**falsifiable**: the t=160 assertion is deliberately tight enough to fail a 200ms dismiss; `pumpAndSettle` is banned in these files). Hardware: UAT item 1 — raise/lower/swap all "nicely", **no tuning requested** |

**Requirements score: 10/10 delivered.** No requirement is present-in-summary-only.

---

## Per-success-criterion verification

| SC | Status | Evidence |
|---|---|---|
| **SC1** — bar visible and geometrically identical on the hub and all nine tool screens; nothing clipped or stranded, including the browser tab list and bookmarks at 640dp and the already-scrolling hub grid | ✓ **MET** | Rect identity: *"BAR-01: … byte-identical Rect on both"*. The three named 640dp cases exist by name and pass, each with a hit-test as well as a geometry assertion. Hardware item 6 read off frames: bookmarks scrolled to `n.eko`, the hint line, the **complete 7-action macro grid**, then the bar in its own strip. **Evidence-shape note (not a gap):** "all nine tool screens" is closed by construction (one app-scope injection, zero per-screen edits) plus the full-suite backstop, not by nine enumerated assertions — an explicitly owner-directed shape recorded at `summon_shell_test.dart:705-723` |
| **SC2** — raises an empty surface in 200ms without navigating away; nothing beneath resizes/reflows/scrolls; an outside widget still gets its tap; bar stays visible and tappable because the surface sits on top of it; same icon lowers in 150ms | ✓ **MET** | Every clause has its own test: 200ms (motion case 1) · no navigation (`NavigatorObserver`, SUM-01 case) · no reflow (bottom-aligned Rect identity) · outside tap lands **and** inside tap does not · bar wins taps mid-animation · 150ms with a falsifiable t=160 mark. Hardware item 1 confirms the felt result |
| **SC3** — back lowers a raised surface instead of leaving the screen; with nothing raised, back still exits from the hub and predictive back still animates | ✓ **MET**, with its evidentiary limit stated | Framework claim truth-table pinned in `predictive_back_baseline_test.dart` (false on the hub with nothing raised → true while raised → false again after lowering), plus case 4: *"the phase enables nothing: no back-invoked-callback attribute and no page-transitions builder"* (D-13-01, verified). Hardware item 5: back from a raised surface lowers it; back from the hub with nothing raised closes the app. **The "still animates" clause is a recorded BASELINE, not an observed animation** — the record says so itself: the owner reported the outcome, not the compositor's behaviour, so this reads as *"no peek noticeable in ordinary use"*. Nothing regressed because in-app route peeking never existed in this app; enabling it properly is a filed deferred idea with its evidence attached. I accept SC3 as met on intent (the guard did not change system back), and record that the literal animation clause is unproven **and unprovable at this phase's scope** |
| **SC4** — on the pairing sheet and the device list the keyboard icon is visibly disabled while the PIN field holds focus; bar absent entirely from the QR scan screen | ✓ **MET** | Second half is airtight: one suppressor, one mount site, 7 tests including the flicker proof. First half: the predicate is node-based and all three fields in question are real `TextField`s (`pairing_dialog.dart:244`, `device_list_screen.dart:488,506`) which delegate to `EditableText`, and *"the bar RENDERS OVER an open modal route — SC4 requires it"* is separately pinned. Also verified: the disabled state is a **glyph** swap, not a tint change (CR-2) — which is what makes it visible on exactly the two screens SC4 names, both of which are disconnected-and-therefore-already-muted. See **C4** |
| **SC5** — on the owner's device, summon and dismiss feel quick at the frequency a permanent bar invites (closes OQ-A1 sub-question 1) | ✓ **MET — hardware only, legitimately** | `13-UAT-RECORD.md` item 1, on the **v1.7.0 RELEASE build (AOT)** rather than the debug APK the plan specified — a stricter surface. Raise/lower/swap all judged "nicely"; **tuning requested: none**. OQ-A1 sub-question 1 is closed |

**Success-criteria score: 5/5 met.**

---

## Covered ONLY by hardware observation

These six are legitimately unprovable by any test in this tree. Five were designed as
manual-only in `13-VALIDATION.md § Manual-Only Verifications`; the sixth and seventh
(CR-1, CR-3) were carried in by the UI review. **All are observed** — none is an open slot.

| # | What | Requirement / decision | Hardware verdict |
|---|---|---|---|
| 1 | Felt latency of 200 / 150 / 200ms | SC5, MOT-01, OQ-A1 sub-q 1 | Observed — "raises / lowers / swaps nicely", **no tuning** |
| 2 | Trackpad surface height 280 → 231dp of pad vs the retiring bubble's 234 | D-13-14, CR-3, **RET-03** | Observed — 3dp deficit does **not** read as a downgrade; full-screen Trackpad still clearly larger. **RET-03 SATISFIED** |
| 3 | Keyboard surface height 432 → 383dp of content | D-13-14, D-13-15 | Observed — "looks good", not too tall. **No tuning** |
| 4 | Resting-and-connected glyph tint is `kText` | CR-1 (a reinterpretation of D-13-11/D-13-13) | Observed — "grey when disconnected, white when connected, blue when raised". Three-way comparison run in one pass |
| 5 | System back baseline from the hub with nothing raised | SC3, D-13-01 | Recorded as a **baseline, not a pass** — closes the app, no peek the owner noticed; the record states its own limit |
| 6 | Browser at real device height + the power double-confirm vs the bar | BAR-05 / SC1 / BAR-01, threat **T-13-03** | Observed — PASS on all three, **read off a 103s screen recording**, not off prose. T-13-03 discharged with evidence |

The record's own methodological correction is worth preserving: the owner's first *verbal*
report on item 6 read as a BAR-05 defect and was not one — the frame showed the **raised
surface** covering the macro grid, which is SUM-01 working. *An occlusion question gets a
frame, not a sentence.*

---

## Honesty check — do the SUMMARYs match the code?

I spot-checked every load-bearing claim rather than the easy ones. **No SUMMARY claims
something that does not exist in the code.** Confirmed by reading:

- 13-01/13-02's "mounted at `MaterialApp.builder`, ancestor of the Navigator" → `main.dart:122`. Real.
- 13-02's "the bar is LAST in the Stack so it paints over and hit-tests before the surface" → `summon_shell.dart:498-511`. Real, and the ordering is commented as load-bearing.
- 13-03's "one motion, never a 150 lower then a 200 raise" → `_swap` controller, `_raise` untouched at 1 during a swap (`summon_shell.dart:262-284`). Real, and pinned by motion case 3.
- 13-07's "**seven** call sites" → exactly seven `pushGuarded` calls outside `lib/shell/`. Counted. Real.
- 13-07's "zero bare page-route constructions in `lib/`" → verified independently by grep. Real; the guard's allowlist is genuinely empty and its one exempt prefix carries a written reason.
- 13-09's "the milestone's original absent-focus predicate would have shipped a permanently dead button" → the corrected predicate is at `summon_bar.dart:105-112` **and** the falsifying case is a named test. Real, and the correction is recorded rather than hidden.
- 13-09's "reference identity against the shell's own hidden IME node, shipped in Phase 13 even though the field arrives in Phase 15" → `summon_bar.dart:108` `identical(node, shellImeNode)`. Real.
- UI-SPEC's three BINDING items → CR-1 `tint = kText` (`summon_icon_button.dart:161`); CR-2 glyph swap to `keyboard_off_rounded` (`:152`); the `Tooltip` as an **ancestor** of the `InkWell`, not `IconButton.tooltip` on a disabled button (`:171-186`). All three real.
- Every one of the ten SUMMARYs carries `## Self-Check: PASSED`. None carries a FAILED that a file count would have papered over.

**The two intentional non-gaps, checked and deliberately not reported as gaps:**

- **The overlay is empty.** `summon_surface.dart:107-115` renders exactly the hairline, the handle band and an `Expanded(SizedBox.shrink())`. That is the phase boundary and D-13-08, and there is a test named for it (*"D-13-08: the raised surface is EMPTY — its only descendants are the 48dp handle band and an empty expanded region"*). Phases 14 and 15 fill it.
- **The 48dp handle is inert.** D-13-07 — no gesture recognizer at all; SUM-05 is mapped to **Phase 14** in `REQUIREMENTS.md:106`. The owner reaching for a drag unprompted during UAT is recorded as a *positive* signal for Phase 14, with the arena warning attached.

---

## Concerns

None of these block the phase. All four are documentation or evidence-shape.

### C1 — LOW — the documented "COVERAGE GAP" is overstated; the test it recommends already exists

`13-10-SUMMARY.md` finding 2 and `deferred-items.md` both state: *"No test asserts that any
screen's pinned bottom content clears the bar … nothing pins 'the Browser macro grid sits
above the bar'"*, and recommend *"a widget test at a real device viewport that pumps the
Browser screen inside `SummonShell` and asserts the macro grid's bottom edge is above the
bar's top edge."*

**That test exists.** `test/shell/summon_shell_test.dart:817-825` defines
`expectFooterAboveBar`, which asserts exactly
`getRect(BrowserMacroGrid).bottom <= bar.top`, and it is called from **both** browser reach
cases (`:862`, `:908`) at 360×640 under the production shell. It was added by 13-08
(commit `df0c67c`), before the UAT that reported the gap. Its own doc comment records the
hand-falsification that motivated it: with the reservation deleted the two browser cases
stayed green and only the footer assertion would have gone red.

**The residual gap is real but much narrower than written:** there is no *generic* guard that
a **future** bottom-pinned screen without a `SafeArea` would fail. Browser — today's only
pinned-footer screen — is pinned twice over, by test and by frame.

**Why this matters rather than being pedantry:** `deferred-items.md` hands this to Phase 14
or 15 as work. Left as written, that phase spends effort writing a test it already has, and
misses the generic guard that is the actual exposure. **Action:** correct the wording in
`deferred-items.md` and `13-10-SUMMARY.md` to name the residual generic risk, not the
already-covered specific one. Not blocking.

### C2 — LOW — the tracking files understate what shipped

- `.planning/STATE.md`: `completed_plans: 9`, `percent: 90`, `stopped_at: Completed 13-09-PLAN.md`, and `last_activity_desc` still says *"the record is on disk with every slot blank … awaiting the owner's six observations"*.
- `.planning/ROADMAP.md`: *"Plans: 9/10 plans executed"*, `- [ ] 13-10-PLAN.md` unchecked.
- `13-VALIDATION.md`: `status: draft`, `wave_0_complete: false`, and every row of the Per-Task Verification Map still `⬜ pending` — while all eleven Wave-0 files exist and pass.

Reality: 13-10 is complete and committed (`47dd24e`), `13-UAT-RECORD.md` has all six slots
filled and is tracked, and the working tree is clean.

This is the **inverse** of this project's recorded eight-week failure — here the counter
understates rather than overstates, which is the safe direction — but it will still misroute
`/gsd-next` and will make the phase look unfinished to the next reader. **Action:** tick
13-10, set `completed_plans: 10 / percent: 100`, and flip `13-VALIDATION.md` to
`status: validated` / `wave_0_complete: true` with its rows marked green. Not blocking.

### C3 — LOW — the hardware record does not name the device

`13-UAT-RECORD.md` frontmatter still reads `device: <fill in: model + Android version>`. Two
of the six judgements (280dp trackpad, 432dp keyboard) are explicitly *device-dependent design
choices*, and Phase 14 inherits the first as a fact. Partial information exists elsewhere
(`deferred-items.md` records the recording as 576×1280 on the v1.7.0 release build), but the
record's own slot is a placeholder. **Action:** fill the slot. One line, and it protects the
one file this phase built to outlive the transcript (T-13-17). Not blocking.

### C4 — LOW — SC4's first half is proven by mechanism, not by composition

The focus gate is thoroughly tested against fields the suite creates itself, and
`summon_bar_focus_gate_test.dart:46-50` states plainly *why* it does not pump the pairing
sheet or the device list: *"the predicate under test is a property of the focused node and
must hold for a screen that does not exist yet. A suite that proved the gate only on today's
screens would pass for an allowlist too."* That is sound reasoning and I endorse it.

But it does leave SC4's literal claim — *on the pairing sheet and the device list* — resting
on inference (those screens use `TextField`, and the bar is separately proven to render over
a modal route). It was **not** looked at on hardware either; the UAT record says so directly:
*"the fourth [state] (keyboard icon blocked by local field focus) is covered by the widget
suite, not by eye."*

**Action (cheap, either as a test or as one hardware glance):** open the pairing sheet, tap
the PIN field, confirm the keyboard glyph goes to `keyboard_off_rounded`. This is the one
security control in the phase; a 15-second look would convert an inference into an
observation. Not blocking — the mechanism is tested behaviourally and the screens are
type-compatible by construction.

---

## Can Phase 14 safely start on what this phase shipped?

**Yes.** The host shape — the expensive-to-change half this phase exists to settle — is
settled, exercised and, where no test could reach, observed on hardware:

1. **The mount point is fixed and proven.** App-scope at `MaterialApp.builder`, one
   `MediaQuery` injection, zero per-screen edits, five-child `Stack` with the ordering
   asserted rather than assumed.
2. **The inset arithmetic is pinned on five driven viewports** with four invariants (I1-I4)
   and the F1-F5 discriminators, every expected number *computed* from the driven metrics by
   an independent harness rather than quoted.
3. **The dismiss vocabulary is complete and enforced.** `pushGuarded` is the one seam, and
   `push_sites_guard_test.dart` fails the build on a bare page route — so a screen Phase 14
   adds is guarded by construction, not by memory.
4. **The motion budgets are owner-approved unchanged.** Phase 14's raised trackpad reuses
   this one controller; it declares no budget of its own.
5. **RET-03 is SATISFIED as a fact, not an assumption** — the exact thing `13-CONTEXT.md`
   warned Phase 14 must not assume. Phase 14 inherits 231dp of pad, judged on hardware
   against the bubble's 234, and inherits the confirmed verdict that the full-screen Trackpad
   is still the larger, more precise surface.

**Three things Phase 14 must carry in, verbatim from this phase's record:**

- **The handle's gesture recognizer must be a SIBLING of the surface content, never an
  ancestor** (the `floating_trackpad_window.dart:245-257` rule). Otherwise the trackpad's raw
  pointer listener loses the gesture arena uncontested and every dismiss nudges the PC cursor
  invisibly. The owner reaching for a drag unprompted at UAT means this path will be used.
- **On the Browser screen a raised surface hides that screen's own macro grid.** Inherent to
  raising in place, recorded as a known property so it is not rediscovered as a defect.
- **C1's correction:** the browser-footer test already exists. Write the *generic* guard, not
  the one that is already there.

---

## Gaps

**None blocking.** No requirement is unmet, no artifact is a stub, no key link is unwired, no
debt marker is unreferenced, and the full suite plus static analysis are clean at 991/0.

The four concerns above are documentation and evidence-shape items. The correct next action
is a short bookkeeping pass (C1, C2, C3) and, optionally, one 15-second hardware glance (C4)
— **not** a gap-closure planning cycle.

---

_Verified: 2026-08-15 · goal-backward against ROADMAP SC1-SC5 and BAR-01..05 / SUM-01..04 / MOT-01_
_Suites re-run by the verifier: 991 passed (full), 108 passed (phase), analyze clean_
_Verifier: Claude (gsd-verifier)_
