# Phase 15: Raised Keyboard — Research

**Researched:** 2026-08-25
**Domain:** Flutter (Android) — mounting an existing four-pad keyboard deck as a *third* mount point inside an app-scope raised surface, with a persistent IME connection, first-frame pad restore, and a guaranteed modifier release on dismiss
**Confidence:** HIGH (every framework claim read from the pinned SDK on disk at `C:/dev/flutter` @ **Flutter 3.44.5**, framework revision `f94f4fc76b`, Dart 3.12.2 — `[VERIFIED: flutter --version, run this session]`; every codebase claim read from the working tree this session with `path:line` cited; one claim **measured by running a probe test**, see §R8)

> **Scope discipline.** `15-CONTEXT.md` (D-15-01..D-15-19) is authoritative and its decisions are **not re-opened here**. Phase 13's research (`13-RESEARCH.md` §6, §7) is the inset and motion baseline and is **not re-derived** — it is *extended* for the third mount. This document closes the seven questions the ROADMAP flagged as unresearched, and reports **four corrections** to inherited documents (§ Corrections), one of which falsifies the stated premise of a locked decision and needs an owner call.

---

<user_constraints>
## User Constraints (from CONTEXT.md)

Source: `.planning/phases/15-raised-keyboard/15-CONTEXT.md` `## Implementation Decisions`.

> **Transcription note (deliberate).** Each decision's **bold statement is copied verbatim** — that sentence *is* the decision. The multi-paragraph rationale and the rejected-alternatives list for each are **not** re-transcribed: they run ~200 lines, the planner reads `15-CONTEXT.md` directly, and a paraphrased rationale is exactly how a locked decision drifts. Where this document disagrees with a decision's *premise* (never its choice), it says so explicitly in § Corrections.

### Locked Decisions

**The Type pad's 263dp**

- **D-15-01: `TypePad(showHint: false)` — the docked panel's mount, not the full screen's.** 432 → content 383 (`− 1` hairline `− 48` handle band) → minus 120dp of chrome (64 chip row + 56 tab bar) → **263dp of pad viewport**, identical on every pad. That leaves **183dp genuinely empty** above the extras row.
- **D-15-02: No connection chrome on the raised keyboard, in any state.** D-14-04 inherited verbatim: no `ConnectionHeaderChip`, no `ReconnectingBannerSlot`, no hint line, on any of the four pads, connected or not.
- **D-15-03: A clamped box degrades caps below the 48dp floor; nothing else spends anything on it.** Device D (360×640, `viewInsetsBottom` 290) yields `available = 270` → content `221` → pad viewport **101dp**. `Expanded` rows plus `KeyCap`'s existing `minHeight: 48` constraint enforcement already produce this outcome with zero new code — caps shrink below 48dp and nothing overflows. Pin it with a driven device-D viewport test asserting zero overflow at 101dp. **⚠ See § Corrections C1 — the "nothing overflows" clause is measurably false for two of the four pads.**
- **D-15-04: The 183dp dead band is inert, like every other dead space in this milestone.** No tap-to-dismiss on the band, no content in it.

**System IME choreography**

- **D-15-05: Focus at the tap, in parallel with the 200ms raise.** Legal here specifically because the hidden field mounts at **shell scope** (`summon_shell.dart:455-461`), already attached before any tap happens.
- **D-15-06: Unfocus at the gesture, on the `onSurfaceDismissed` seam** — the same edge SAFE-01's modifier release rides, so one seam carries both and neither can be wired to only one dismiss route.
- **D-15-07: The summon pad's prefs read is hoisted to app start, into a synchronous in-memory value.** Every summon path — including the very first, cold — reads memory and lays out correctly on frame one. A pending-restore fallback belt was considered and rejected.
- **D-15-08: BAR-03 blocks only *raising*, never *dismissing*.** **`blocked` becomes "a local field has focus AND nothing is raised"** — the icon stays tappable whenever a surface is up.

**Deck extraction depth**

- **D-15-09: `KeyboardDeck` is the widget tree only — pads + chip row + tab bar — never paging state.** Paging state is **forced** to stay per-mount.
- **D-15-10: `Expanded` in production; `summonPadHeight` is a TEST-ONLY expectation helper.** Honours D-13-15 literally in production; `summonPadHeight` exists **only** in tests, computing the expected 263dp figure from the same named constants.
- **D-15-11: A brand-new third prefs key, seeded fresh at `Type`, no migration.** `KeyboardPadStore`'s existing unset → `KeyboardPad.type` fallback applies with `migrateRetiredPanelKey: false`.
- **D-15-12: SC5 proof = frozen assertions + recorded finder edits + mutation-check.** Every assertion in `keyboard_panel_test.dart` (24 cases) and `keyboard_screen_test.dart` (10 cases) stays byte-identical; a finder may be re-pointed **only** where the extraction inserted a wrapper, each edit recorded with its reason; then mutate the extraction and confirm the panel suite goes red.

**The SafeArea source guard, and the phase's own geometry exposure**

- **D-15-13: The generic deferred `SafeArea` source guard is reassigned from Phase 15 to Phase 18.**
- **D-15-14: F5 (the load-bearing `MediaQuery.removePadding`) is pinned by a driven gesture-nav-inset viewport assertion PLUS a narrow source guard naming F5.** The doc comment's stated symptom ("silently GROW") is imprecise and must be corrected: the real failure is that `KeyboardTabBar`'s un-stripped `SafeArea` pads the tab bar taller than 56dp, **shrinking the `Expanded` pad-viewport sibling**; invariant I1 stays green and does not catch it.

**Controller multiplicity**

- **D-15-15: A keyboard-mount DEPTH counter on `SummonShellController` — one keyboard at a time, by construction.** Mirrors the `_suppressDepth` pattern at `summon_scope.dart:93-95`. `KeyboardScreen` registers on mount, `KeyboardPanel` registers on expand / releases on collapse, the shell-scope surface registers on raise; the bar's keyboard icon blocks while depth > 0. — *Reversibility: costly.*
- **D-15-16: On the reverse direction — navigating to a keyboard-carrying screen while the summon keyboard is already raised — the arriving keyboard wins and the raised surface lowers through the normal dismiss path.** A documented, narrow carve-out from the anti-feature list's auto-dismiss ban.

**Deliberately out of scope**

- **D-15-17: A modifier locked when the app is backgrounded is NOT handled by this phase — filed as a future requirement beside `KBDF-01`.**

**Hardware gate**

- **D-15-18: The hardware session must answer three BLOCKING, irreducibly subjective questions** — (1) does the 183dp dead band read as intentional or broken; (2) does summon read as **one motion** with two clocks running; (3) is 263dp of pad enough for real Numpad/Fn use, i.e. is 432 right now that it holds content.
- **D-15-19: A trackpad→keyboard swap landing on Type raises the IME at swap START — one rule with D-15-05, not a second one for swaps.** Adds **no state to the swap**.

### Claude's Discretion

- Whether the mount-depth counter (D-15-15) is a plain `int` or wraps the existing `_suppressDepth` machinery structurally — an implementation shape, not a decision the owner needs to make.
- The exact wording of the corrected doc comment in `summon_surface.dart` (D-15-14) — the owner cares that "silently grow" is replaced with the real symptom, not the exact sentence.
- Whether `summonPadHeight` (D-15-10) lives beside the production constants or in the test file itself, provided its test-only status is unambiguous (e.g. a `@visibleForTesting` annotation or file placement makes it impossible to accidentally import into production).

### Deferred Ideas (OUT OF SCOPE)

- **Per-pad raised-keyboard height (reversing D-13-14/D-13-15)** — rejected in D-15-01's discussion; would fork `summonSurfaceHeight`, pinned by five-device discriminator tests.
- **Content in the 183dp dead band** (recent keys, a shortcut strip, a status line) — a new capability; candidate for v1.2 if the empty band reads badly on hardware (D-15-18 item 1).
- **The generic `SafeArea` source guard** — reassigned from Phase 15 to Phase 18 (D-15-13); do not re-add `expectFooterAboveBar` (now at `summon_shell_test.dart:942-950`, not `:817-825`).
- **Lifecycle-aware modifier release** (app backgrounded/paused with a modifier locked) — filed as a future requirement beside `KBDF-01` (D-15-17). Pre-existing on both shipped surfaces today; `CONN-07 release_all` is the backstop.
- **A locked-modifier indicator on the summon bar** (`KBDF-01`) — unchanged by this discussion.
- **Split-view layout rethink** — `.planning/notes/2026-08-24-redesign-idea-phase-14.md`, explicitly scoped to a future milestone.
- **The pre-existing two-live-`KeyboardInputController`s bug** via `BubbleScaffold._openFullTrackpad` — logged, deliberately not fixed here; dies with Phase 16 (RET-01). Evidence trail in `15-CONTEXT.md` `<deferred>`.
</user_constraints>

---

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| **SURF-02** | The raised keyboard offers the same four pads — Type, Arrows, Numpad, Fn | §R6 (the extraction diff, derived line-by-line from the two shipped mounts); §R1 (the 263dp content box that holds them); **§R8 (the two pads that overflow at the device-D clamp — the one thing standing between SURF-02 and a green driven test)** |
| **SURF-03** | Re-summoning restores which pad was showing, correct on the first frame with no visible hop — including the first summon after app launch | §R2 (`PageController.initialPage` is the *only* seed that survives a remount — proven from `page_view.dart` + `page_storage.dart`, and `keepPage` is **inert** in this codebase); §R3 (the app-start hoist, and the honest split of SC3 into *no-hop* and *correct-pad*) |
| **SURF-04** | Typing from a raised keyboard works on any screen with no dead first keystroke after a summon | §R5 (where the persistent state must live so the IME connection is never rebuilt); §R1.4 (`viewInsets` tracks the *visible* IME, never the connection — do not branch geometry on focus) |
| **SAFE-01** | Dismissing the keyboard releases every held *and locked* modifier on the PC | §R4 — the `dismissed()` grep re-verified, **plus the single-slot seam collision that a shell-scope registration would silently create**, and the mount-agnostic controller test that runs the bar's own dismiss path |

</phase_requirements>

---

## Summary

Phase 15 is not a new-capability phase. Every part it needs already ships: the four pads, the chip row, the tab bar, `KeyboardInputController`, `HiddenTextInput`, the 432dp slab, the motion, the dismiss seam. The phase's whole risk is **lifecycle**: the raised surface's subtree is *torn out of the tree* at the lower's animation end (`summon_shell.dart:309-313` clears `_rendered`; `:488-489` then renders `SizedBox.shrink()`), while the keyboard's FSM, held-key set and platform text-input connection must survive that. Nothing in Phase 13 or 14 has this shape — the trackpad *wanted* to unmount. So the central design act is **splitting the keyboard into a persistent half and a transient half**, and every one of the five success criteria is a consequence of where that line is drawn.

Three findings change what a plan must do. **First, the deck's `PageController` cannot be kept alive to preserve the page.** A `PageView`'s page lives in its `ScrollPosition`, which is created fresh on every remount and seeded from `_pageToUseOnStartup = initialPage` (`page_view.dart:342, 474`); the `keepPage`/`PageStorage` restore path is a **no-op in this codebase** because `PageStorageBucket.writeState` silently drops data when no `PageStorageKey` exists in the ancestor chain (`page_storage.dart:104-113`) and the repo contains **zero** `PageStorageKey`s. So a `PageController` seeded once in a persistent host and re-attached on each summon lands on page 0, every time — and a post-frame `jumpToPage` is by definition one frame late, which is SC3's assertion going red. The only construction that satisfies "correct on the **first painted frame**" is a **fresh `PageController(initialPage: <persisted pad>.index)` built in the transient mount's `initState`**. **Second, the dismiss seam is a single field, not a listener list** (`summon_scope.dart:129`), and `SummonTrackpad` both writes and (identity-guarded) *nulls* it (`summon_trackpad.dart:179, 198-202`). A keyboard handler registered once at shell scope would be overwritten by the first trackpad raise and then cleared to `null` on the first trackpad dismiss — SAFE-01 would work exactly once, before any trackpad use, and silently die after. The keyboard must register from the **transient, surface-mounted** wrapper, copying `summon_trackpad.dart:170-204` literally; the *controller it calls* is what lives at shell scope. **Third, `ArrowsPad` and `FnPad` each overflow by exactly 11 pixels at the device-D pad viewport of 101dp** — measured, not inferred (§R8). D-15-03's choice is still right; its stated premise ("nothing overflows … pin it with a driven device-D viewport test asserting zero overflow at 101dp") is falsified, and the test it prescribes cannot pass as written.

Two smaller traps are worth naming up front because both crash or degrade on **frame one** rather than failing a test. `ArrowsPad`'s icon caps are wrapped in `Tooltip` (`key_rows.dart:555`), and `RawTooltipState.build` asserts `debugCheckHasOverlay(context)` (`widgets/raw_tooltip.dart`) — the raised surface is a `Stack` **sibling** of the Navigator, so nothing above it is an `Overlay`. This is byte-for-byte the wall 14-01 hit with `MouseButtonsBar`, and the same lever fixes it: `TooltipVisibility(visible: false)`, applied by the **summon mount wrapper**, never inside the shared deck (inside the deck it would silently strip tooltips from both shipped surfaces and break SC5). And `KeyboardInputController.onChanged` is a raw callback that both shipped mounts answer with `setState(() {})`; answered at shell scope it would rebuild the whole shell — including the Navigator's `Positioned.fill` — on every chip tap, on the trackpad's hot path. It must be answered with a `ValueNotifier` tick consumed by a `ListenableBuilder` *inside* the raised subtree.

**Primary recommendation:** structure the phase as **persistent host (shell scope) + transient mount (surface scope) + shared stateless deck**, in that dependency order. Land the extraction first against the two shipped mounts with their suites frozen (SC5 is cheapest to prove while nothing else has changed), then the shell-scope host and the hidden-field assignment (which is what makes BAR-03's identity escape real and SURF-04 possible at all), then the transient mount with its per-mount `PageController` and its `summon_trackpad.dart`-shaped seam registration, and only then the depth counter. Resolve §R8 with the owner before writing the device-D task.

---

## Corrections to Inherited Documents

| # | Inherited claim | Correction | Evidence |
|---|---|---|---|
| **C1** | **D-15-03:** "`Expanded` rows plus `KeyCap`'s existing `minHeight: 48` constraint enforcement already produce this outcome with **zero new code** — caps shrink below 48dp and **nothing overflows**. Pin it with a driven device-D viewport test asserting **zero overflow at 101dp**." | **False for `ArrowsPad` and `FnPad`.** Both hold **inflexible** children totalling 80dp inside a 32dp-padded `Column` (`ArrowsPad`: `SizedBox(height: _kShortRowHeight 56)` + `SizedBox(height: _kGapLg 24)`; `FnPad`: `SizedBox(height: 56)` + three `SizedBox(height: _kGap 8)`), so each needs a **112dp** viewport minimum. At 101dp each overflows by **exactly 11 pixels**. `TypePad(showHint:false)` (48 inflexible → 80dp floor) and `NumpadPad` (24 inflexible → 56dp floor) are clean. **Measured, not derived.** The decision itself (degrade caps, do not scroll, do not suppress the raise) is unaffected; only its "zero new code" premise and the test it prescribes are. See §R8 for the three options and the exact numbers. | `[VERIFIED: probe test run this session — "PROBE Arrows @ 101.0 -> A RenderFlex overflowed by 11 pixels on the bottom", "PROBE Fn @ 101.0 -> …11 pixels…", all four OK at 112.0 and 263.0; probe deleted after reading]`; `[VERIFIED: app/remote_control/lib/keyboard/key_pads.dart:73,76,79,85 (`_kPadPadding = 16`, `_kGap = 8`, `_kGapLg = 24`, `_kShortRowHeight = 56`), :505-568 ArrowsPad, :670-708 FnPad]` |
| **C2** | **ROADMAP D6:** "whether it lands on `_currentPage` depends on `PageStorage`/`keepScrollOffset`." | It depends on **neither**, in this codebase. `keepPage` writes through `PageStorageBucket.writeState`, which **silently discards** the value when `_computeIdentifier(context)` finds no `PageStorageKey` in the ancestor chain — *"If an explicit identifier is not provided and no `PageStorageKey`s are found, then the `data` is not saved."* The repo contains **zero** `PageStorageKey`, `PageStorage` or `restorationId` occurrences in `lib/` **or** `test/`. So the restore path is inert and the landing page is **always** `PageController.initialPage`, a `final` field fixed at construction. The remedy is therefore *not* "make the restore explicit" as an either/or — it is specifically the **construction-time** branch. | `[VERIFIED: C:/dev/flutter/packages/flutter/lib/src/widgets/page_storage.dart:104-113, 131-132]`; `[VERIFIED: page_view.dart:130 (`final int initialPage`), :342 (`_pageToUseOnStartup = initialPage.toDouble()`), :440-447 (`restoreScrollOffset`), :469-476 (`page = _pageToUseOnStartup` when `oldPixels == null`)]`; `[VERIFIED: grep -rn "PageStorageKey\|PageStorage\|restorationId" lib test → no matches]` |
| **C3** | **`summon_scope.dart:106-129` doc:** "**The single dismiss seam** … One seam, not two seams, precisely so a later phase cannot wire its dismiss handling to only one of them." | The *seam* is single; the **registration slot** is also single — `void Function(SummonSurfaceKind outgoing)? onSurfaceDismissed` is one nullable field, and `SummonTrackpad` sets it on mount and sets it to `null` on unmount. That is safe **only** because the trackpad's registrant is transient and no second registrant exists. A permanently-registered shell-scope keyboard handler is overwritten by the first trackpad raise and destroyed by the first trackpad dismiss. Phase 15's registrant must be transient too. 14-02's own SUMMARY already anticipated the swap-ordering half of this; the *shell-scope* half is new. | `[VERIFIED: lib/shell/summon_scope.dart:129]`; `[VERIFIED: lib/trackpad/summon_trackpad.dart:169-180 (`didChangeDependencies` → `..onSurfaceDismissed = _handler`), :190-204 (`dispose` → `controller.onSurfaceDismissed = null` behind `identical`)]` |
| **C4** | **`summon_surface.dart:47-53` doc:** "the moment Phase 15 mounts the tab bar this surface would silently **grow** by the 24-48dp of the gesture-nav inset." | Already flagged by D-15-14 as imprecise; this research adds *when* it bites. `MediaQueryData.removePadding` sets `padding.bottom → 0` and `viewPadding.bottom → max(0, viewPadding.bottom − padding.bottom)`. **With the IME up, the engine has already collapsed `padding.bottom` to 0**, so `KeyboardTabBar`'s `SafeArea` contributes 0 with or without `removePadding`. **F5 is an IME-DOWN failure only** — which is 3 of the 4 pads' normal state (`_onPageChanged` unfocuses on Arrows/Numpad/Fn). D-15-14's "driven test at a gesture-nav inset" must therefore be driven with **`ime: 0`**, or it measures nothing. | `[VERIFIED: C:/dev/flutter/packages/flutter/lib/src/widgets/media_query.dart, `MediaQueryData.removePadding` body]`; `[VERIFIED: test/shell/summon_test_harness.dart `driveView` — `padding: FakeViewPadding(top: top, bottom: ime > 0 ? 0 : bottom)`, i.e. the harness already models the collapse]`; `[VERIFIED: lib/keyboard/key_pads.dart:351-354]` |

---

## Architectural Responsibility Map

| Capability | Primary Tier | Secondary Tier | Rationale |
|------------|-------------|----------------|-----------|
| Persistent IME connection (`HiddenTextInput` + its `FocusNode`) | **Shell scope** (`summon_shell.dart` slot 3, `:455-461`) | — | Must be a `Stack` **sibling** of the animating chrome and must survive dismiss; it is `findsOneWidget` while dismissed by construction. This is the one-way door PITFALLS P4 names. |
| Modifier FSM + held-key set (`KeyboardInputController`) | **Shell scope** | — | Its whole value is that it outlives the surface. Rebuilding it on each summon *is* the SAFE-01 defect. |
| Committed-text diffing (`ImeDiffProducer`) | **Shell scope** | — | Owns the diff baseline that `HiddenTextInput`'s `TextEditingController` mirrors; the pair must not desync, so they share a lifetime. |
| Which pad is showing (persisted) | **Riverpod provider + app-start cache** | Shell scope | The value must be readable **synchronously during layout on frame one** of a cold-start summon (D-15-07). The `bindHapticsCache` idiom is the in-house answer. |
| `PageController` / page position | **Transient surface mount** | — | A `ScrollPosition` is created fresh on every remount and seeded only from `initialPage`; a persistent controller therefore *cannot* carry the page (§R2). Per-mount is not a preference, it is the only working shape. |
| Dismiss-seam registration (SAFE-01, unfocus) | **Transient surface mount** | — | The seam is a single-writer field that the trackpad nulls on unmount (§C3). A transient registrant is the only shape that composes with it. |
| `TooltipVisibility(visible: false)` suppression | **Transient surface mount** | — | Must not be inside the shared deck: the two shipped mounts sit under routes with a real `Overlay` and keep their tooltips (SC5). |
| Pads + chip row + tab bar rendering | **Shared stateless deck** (`KeyboardDeck`) | — | Three mounts, one tree. A third copy is what quick `260809-ipc` existed to delete. |
| Surface geometry (height, insets, clamp) | **Shell** (`summon_geometry.dart` + `summon_shell.dart:380-396`) | — | Inherited unchanged from Phase 13. Phase 15 consumes it; it must not re-derive a single number of it. |
| Keyboard-mount exclusivity (D-15-15) | **`SummonShellController`** | Both shipped keyboard surfaces | Mirrors `_suppressDepth`; app-scope by definition, because the collision is between an app-scope surface and a route-scope one. |

---

## Project Constraints (from CLAUDE.md)

Actionable directives extracted from `./CLAUDE.md`. The planner must verify every plan against these.

| Directive | Source | Phase-15 consequence |
|---|---|---|
| **GSD workflow enforcement** — no direct repo edits outside a GSD workflow | `## GSD Workflow Enforcement` | All edits land through `/gsd-execute-phase 15`. |
| **Flutter 3.44 stable; Android-first client** | `## Technology Stack` | Confirmed on disk: 3.44.5 / Dart 3.12.2. |
| **`flutter_riverpod` 3.x — unified `Notifier`; never `StateNotifier`, `AutoDisposeNotifier` or `FamilyNotifier`** | `## What NOT to Use` | The third pad provider must be `Notifier<KeyboardPad>` + `NotifierProvider`, cloning `KeyboardPadNotifier` (`key_rows.dart:292-316`). |
| **`shared_preferences` for non-secrets; never `flutter_secure_storage`** | `## What NOT to Use` | The third pad key is a non-secret → `PrefsKv`/`SharedPrefsKv`, exactly like the two existing ones. |
| **Do NOT wrap the hidden field in `Offstage` / `Visibility(maintainState: false)`** | `hidden_text_input.dart:8-12` (library doc, project-authored) | Enforced by a new source-scanning guard (§R5.4). |
| **Zero new dependencies; no server, protocol or extension change** | ROADMAP `## Milestone-Wide Constraints`, echoed in 15-CONTEXT | `pubspec.yaml` must be **byte-unchanged** — an acceptance criterion Phase 14 used on all four plans. |
| **`pumpAndSettle` banned for every timing assertion in the summon suites** | 15-CONTEXT `## Already Locked Upstream` | Use explicit `pump(Duration)` sequences (13-RESEARCH §7.6). Navigation settling is the only permitted use, as `summon_test_harness.dart` documents. |
| **Only the seven locked theme tokens; const `Symbols.*_rounded` icons only** | `theme_tokens_guard_test.dart`, `icons_guard_test.dart` | Build-failing guards. The deck extraction moves existing widgets and introduces no token or glyph. |
| **No inline string literals for user-visible copy** | `keyboard_screen.dart:62-63` house rule | The phase ships no new user-visible strings (D-15-02: no hint, no chrome). |

---

## Standard Stack

### Core (all already present — this phase adds nothing)

| Library | Version (pinned) | Purpose | Why standard here |
|---------|------------------|---------|-------------------|
| Flutter SDK | **3.44.5** (Dart 3.12.2) | Client framework | `[VERIFIED: flutter --version, run this session]` |
| `flutter_riverpod` | `^3.3.2` | State management | `[VERIFIED: app/remote_control/pubspec.yaml:47]`. The third pad provider clones the two existing `Notifier`s. |
| `shared_preferences` | `^2.5.5` | Non-secret persistence | `[VERIFIED: pubspec.yaml:55]`. Reached through the project's own `PrefsKv` seam (`lib/store/device_store.dart:50-56`), never directly. |
| `shared_preferences_platform_interface` | `^2.4.2` (dev) | `InMemorySharedPreferencesAsync` for tests | `[VERIFIED: pubspec.yaml:95]`; used by `installSummonTestPlatforms()` (`test/shell/summon_test_harness.dart`). |

### Supporting (already present; used only if the planner chooses)

| Widget / API | Where it already lives | When to use |
|---|---|---|
| `TooltipVisibility` | `lib/trackpad/summon_trackpad.dart:242` | **Mandatory** around the raised keyboard's deck — see § Common Pitfalls K-P1. |
| `ListenableBuilder` | `lib/shell/summon_bar.dart:161` | Scoping the controller's `onChanged` repaint to the raised subtree (§R5.3). |
| `ValueListenableBuilder` | `lib/shell/summon_shell.dart:343`, `:140` (bar) | Same, if a `ValueNotifier<int>` tick is preferred. |
| `ref.listenManual(..., fireImmediately: true)` | `lib/settings/haptics.dart:110-116` | The app-start prefs hoist (§R3). |
| `WidgetsBinding.instance.addPostFrameCallback` | `keyboard_screen.dart:137`, `keyboard_panel.dart:184` | **Not** for pad restore (§R2 — one frame late). Still correct for the two shipped mounts' focus dance, which must not change. |

### Alternatives Considered

| Instead of | Could use | Tradeoff |
|---|---|---|
| Fresh `PageController(initialPage:)` per mount | `PageStorageKey` on the `PageView` + `keepPage: true` | Would work (it re-enables the `_PagePosition` save/restore path) but requires a `PageStorage`/`PageStorageBucket` ancestor. The raised surface is a `Stack` sibling of the Navigator, so it has **none** — a bucket would have to be added at shell scope purely for this. Strictly more machinery for the same first-frame guarantee, and it changes the two shipped mounts' behaviour if applied inside the shared deck. Rejected. |
| Fresh `PageController` per mount | `PageView(restorationId:)` + `RestorationScope` | Flutter's OS state-restoration path (`_PagePosition.restoreOffset`, `page_view.dart:458-465`). Requires `MaterialApp.restorationScopeId` and a restoration bucket hierarchy the app does not have. A whole new subsystem for one integer. Rejected. |
| A shell-scope `SummonKeyboardScope` inherited widget | Fields on `SummonShellController` | Cheaper (the controller is already reachable via `SummonScope.of(context)` from inside the surface, and D-15-15 already adds keyboard state to it) but couples `lib/shell/summon_scope.dart` to `lib/keyboard/` types and gives an app-lifetime plain object four disposable resources. See §R5.2 for the full three-way comparison. |
| `ValueNotifier<int>` repaint tick | `_SummonShellState.setState` | Rebuilds the Navigator's `Positioned.fill` on every chip tap, on every screen, on the trackpad's hot path. Forbidden by the same reasoning that scopes the bar's `ListenableBuilder` to one 56×56 slot (`summon_bar.dart:154-160`). |

**Installation:** none. `pubspec.yaml` must be byte-unchanged.

---

## Package Legitimacy Audit

**This phase installs no packages.** No `npm install` / `flutter pub add` / dependency edit is in scope; ROADMAP `## Milestone-Wide Constraints` and 15-CONTEXT both state "zero new dependencies", and Phase 14 enforced it with a byte-unchanged `pubspec.yaml` acceptance criterion on all four plans.

| Package | Registry | Verdict | Disposition |
|---------|----------|---------|-------------|
| *(none)* | — | — | Audit not applicable — zero package additions |

**Packages removed due to [SLOP] verdict:** none.
**Packages flagged as suspicious [SUS]:** none.
**Planner obligation:** carry the byte-unchanged-`pubspec.yaml` acceptance criterion forward, unchanged from 14-01..14-04.

---

## Architecture Patterns

### System architecture — where the keyboard's state lives, and what the dismiss does to it

```
                    ┌──────────────────────────────────────────────────────────┐
  bar icon tap ────► │  SummonShellController  (app-lifetime, summon_scope.dart)│
  back gesture ────► │   raised: ValueNotifier<SummonRaise?>                     │
  handle tap   ────► │   onSurfaceDismissed: void Function(kind)?   ◄── ONE SLOT │
                    │   hiddenImeNode: FocusNode?   ◄── Phase 15 ASSIGNS this   │
                    │   [NEW] keyboardMountDepth: int  (D-15-15)                │
                    └──────────────────────┬───────────────────────────────────┘
                                           │ raised.value changes
                                           ▼
                    ┌──────────────────────────────────────────────────────────┐
                    │ _SummonShellState._onRaisedChanged  (summon_shell.dart)   │
                    │   raise==null  → fire seam(showing); _raise.reverse()      │  :236-239
                    │   showing==null→ _rendered = kind; _raise.forward()        │  :246-254
                    │   swap         → fire seam(showing); _rendered = incoming  │  :264-283
                    └──────────────────────┬───────────────────────────────────┘
                                           │
   ══════════════════ PERSISTENT (never unmounts) ══════════════╪══ TRANSIENT (unmounts at lower-END) ══
                                           │                     │
  ┌────────────────────────────────────────┴──────┐              │
  │  SHELL-SCOPE KEYBOARD HOST                     │             ▼
  │  ▸ KeyboardInputController  (FSM, held set)    │   ┌────────────────────────────────┐
  │  ▸ FocusNode('summon-ime')  → hiddenImeNode    │   │ SummonSurface (kind, height)   │
  │  ▸ ImeDiffProducer(emit: service.sendReliable) │   │  :128 removePadding(bottom)    │
  │  ▸ ValueNotifier<int> repaintTick              │   │  :159 SummonHandle(dragLock:   │
  │  ▸ mounts HiddenTextInput in shell slot 3      │   │            null for keyboard)  │
  │       (summon_shell.dart:455-461)              │   │  :167 Expanded ─────────────┐  │
  └──────────────────┬─────────────────────────────┘   └─────────────────────────────┼──┘
                     │ read by                                                       │
                     │                          ┌────────────────────────────────────▼─────────┐
                     └─────────────────────────►│ SummonKeyboard   ◄── the TRANSIENT mount      │
                                                │  ▸ PageController(initialPage: cachedPad)     │
                                                │  ▸ registers onSurfaceDismissed (didChangeDep)│
                                                │  ▸ de-registers behind identical() (dispose)  │
                                                │  ▸ TooltipVisibility(visible: false)          │
                                                │  ▸ ListenableBuilder(repaintTick)             │
                                                │            │                                  │
                                                │            ▼                                  │
                                                │   ┌──────────────────────────────────────┐    │
                                                │   │ KeyboardDeck  (SHARED, stateless)    │    │
                                                │   │  padHeight==null → Expanded(PageView)│    │
                                                │   │  imeSlot (screen only)               │    │
                                                │   │  chip row (64)                       │    │
                                                │   │  KeyboardTabBar (56)                 │    │
                                                │   └──────────────────────────────────────┘    │
                                                └───────────────────────────────────────────────┘
                                                        ▲                        ▲
   the SAME KeyboardDeck is mounted by ─────────────────┘                        └──── keyboard_panel.dart
   keyboard_screen.dart (padHeight: null, imeSlot: HiddenTextInput, showHint: true)
                                                             (padHeight: panelPadHeight(...), showHint: false)

  DISMISS TIMELINE (the thing the split exists for):
   t=0     gesture  → seam fires → controller.dismissed()   [SAFE-01: every held+locked mod released]
                              → focusNode.unfocus()         [D-15-06: IME retracts with the lower]
   t=0     _raise.reverse() starts (150ms, kSummonLowerDuration)
   t=150   AnimationStatus.dismissed → _rendered = null → SummonSurface + SummonKeyboard + KeyboardDeck
           LEAVE THE TREE.  HiddenTextInput, the controller, the FocusNode and the producer DO NOT.
```

### Recommended file structure

```
lib/
├── shell/
│   ├── summon_shell.dart        # + wrap Stack in the host; fill slot 3 (:455-461)
│   ├── summon_scope.dart        # + keyboard mount-depth counter (D-15-15)
│   ├── summon_surface.dart      # + KeyboardDeck branch at :167-171; corrected F5 doc comment
│   └── summon_bar.dart          # + one-line BAR-03 predicate change at :171 (D-15-08)
├── keyboard/
│   ├── keyboard_deck.dart       # NEW — the shared tree (pads + chip row + tab bar)
│   ├── summon_keyboard.dart     # NEW — the persistent host + the transient mount
│   ├── keyboard_screen.dart     # deck call site swapped in; assertions frozen
│   ├── keyboard_panel.dart      # deck call site swapped in; assertions frozen
│   └── key_rows.dart            # + kSummonPadPrefsKey / summonPadStore / summonPadProvider
│                                #   + bindSummonPadCache + the top-level cache (haptics idiom)
└── main.dart                    # + bindSummonPadCache(ref) beside bindHapticsCache(ref) (:60)

test/
├── keyboard/
│   ├── keyboard_deck_test.dart          # NEW — the extraction's own contract
│   ├── keyboard_panel_test.dart         # FROZEN (24 cases, assertions byte-identical)
│   └── keyboard_screen_test.dart        # FROZEN (10 cases, assertions byte-identical)
├── shell/
│   └── summon_keyboard_test.dart        # NEW — geometry, restore, SAFE-01, stay-mounted
└── hidden_ime_mount_guard_test.dart     # NEW — source scan: no Offstage/Visibility, F5 named
```

### Pattern 1 — Persistent owner, transient view, injected values

**What:** the object that owns platform state (a text-input connection, an FSM holding physical keys down on another machine) is mounted where it can never be torn down, and the widget that *renders* that state is free to come and go.
**When:** whenever a subtree's unmount is driven by an animation status rather than by a user leaving the feature.
**Why here:** `summon_shell.dart:309-313` clears `_rendered` at `AnimationStatus.dismissed` and `:488-489` then renders `SizedBox.shrink()`. That listener is deliberately **kind-agnostic** and 15-CONTEXT requires it stay that way (the trackpad's keep-awake release depends on it). So the keyboard cannot avoid unmounting — it can only arrange to have nothing important down there.

### Pattern 2 — The transient registrant on a single-writer seam

**What:** the widget that registers with `SummonShellController.onSurfaceDismissed` registers in `didChangeDependencies` behind a one-shot flag and clears in `dispose` **only** behind `identical(controller.onSurfaceDismissed, _handler)`.
**When:** every consumer of that seam, forever, because Flutter runs the incoming widget's `didChangeDependencies` before the outgoing widget's `dispose`.
**Source:** `lib/trackpad/summon_trackpad.dart:169-180, 190-204` — copy the shape literally, including the cached `_controller` field (an inherited lookup is illegal in `dispose`) and the `late final _handler = _onSurfaceDismissed` tear-off (a fresh tear-off is a different object every time it is written, so `identical` would never match).

### Pattern 3 — First-frame correctness by construction, never by callback

**What:** a value that must be right on the first painted frame is passed to a constructor, not applied in `addPostFrameCallback`.
**When:** any assertion phrased as "on the first painted frame".
**Why:** a post-frame callback runs *after* the frame it follows. `PageController.jumpToPage` additionally asserts `_debugCheckPageControllerAttached()` (`page_view.dart:222`) and is a no-op-with-side-effect when the position has no viewport dimension (`:235-238`), which is exactly the state a just-mounted deck is in. Both shipped mounts already carry the callback shape and its `hasClients` dance (`keyboard_screen.dart:149-162`, `keyboard_panel.dart:205-225`); Phase 15 must **not** copy it.

### Pattern 4 — The hot-path cache bound once at app start

**What:** a top-level cached value, a `bindXCache(WidgetRef)` function calling `ref.listenManual(provider, ..., fireImmediately: true)` from `initState` near the app root, and `@visibleForTesting` get/set accessors so the cache can be driven without a provider container.
**Source:** `lib/settings/haptics.dart:99-125`, bound at `lib/main.dart:60`. This is the in-house answer to D-15-07 and needs no invention.

### Anti-Patterns to Avoid

- **Making `_onRaiseStatus` kind-aware** to keep the keyboard mounted. It would keep the *trackpad's* subtree logic branching on kind, and 15-CONTEXT explicitly requires that listener stay kind-agnostic. The keyboard stays "mounted" by having its state live above the listener's reach, not by teaching the listener about it.
- **Putting `TooltipVisibility`, the `imeSlot`, or the `PageController` inside `KeyboardDeck`.** Each would change one or both shipped surfaces and put SC5 at risk for no gain.
- **Answering `KeyboardInputController.onChanged` with `setState` at shell scope.** See § Common Pitfalls K-P2.
- **Reading `MediaQuery.viewInsetsOf` from inside `SummonSurface` and padding by it.** `removePadding` does not touch `viewInsets`, so the full IME height (~290dp) is still visible there and would be consumed a second time inside a 383dp box. Nothing does this today; the F5 guard should ban the construction, not just the deletion of the `removePadding` line (D-15-14 already says so).
- **Branching geometry or focus policy on "is the hidden field focused".** `viewInsets` reports what is *obscured*, not what is *connected* (§R1.4).

---

## R1 — The inset arithmetic for a third mount context

### R1.1 Nothing is re-derived. Four MediaQuery scopes, and what each one holds

| Scope | Where | `padding.bottom` | `viewPadding.bottom` | `viewInsets.bottom` |
|---|---|---|---|---|
| **Raw ancestor** (what the shell computes from) | `summon_shell.dart:380` `MediaQuery.of`, `:385` `viewPaddingOf` | `Pbot` (IME down) / `0` (IME up — engine collapses it) | `Pbot` always | **`Ibot`** — the real IME |
| **Injected, Navigator only** | `summon_shell.dart:411-419` | `Pbot + 56` | `Pbot + 56` | **untouched** — deliberate (`:406-409`), so each `Scaffold` still shrinks by the real IME |
| **Inside `SummonSurface`** | `summon_surface.dart:128-130` `removePadding(removeBottom: true)` | `0` | `max(0, Pbot − padding.bottom)` | **untouched — still the full `Ibot`** |
| **Inside `KeyboardTabBar`'s own `SafeArea(top:false)`** | `key_pads.dart:351-354` | consumes `padding.bottom` ⇒ **0** thanks to the row above | — | — |

The geometry itself is unchanged and Phase 15 consumes it verbatim:

```
barBottomOffset = max(Pbot, Ibot)                                   summon_geometry.dart:194-198
available       = S − Ptop − max(Pbot, Ibot) − kSummonBarHeight      :207-219
surfaceHeight   = min(available, 432)                                :237-243   (kSummonKeyboardHeight :164)
contentHeight   = surfaceHeight − 1 − 48                             :251-254
padViewport     = contentHeight − 64 (chip row) − 56 (tab bar)       Phase 15's own consumption
```

`[VERIFIED: app/remote_control/lib/shell/summon_geometry.dart:164, 194-198, 207-219, 237-254]`
Chip row 64 = `ModifierChip`'s `BoxConstraints(minWidth: 48, minHeight: 48)` `[VERIFIED: lib/keyboard/modifier_chip.dart:69]` inside `EdgeInsets.symmetric(horizontal: 16, vertical: 8)` `[VERIFIED: keyboard_screen.dart:215, keyboard_panel.dart:308]` ⇒ 48 + 16.
Tab bar 56 = `_kTabBarHeight` `[VERIFIED: lib/keyboard/key_pads.dart:113]`, described in its own doc as *"The bottom tab bar's height (excluding the bottom SafeArea inset)"*.

### R1.2 Worked values, five devices, keyboard kind only

| # | Device / state | S | Ptop | Pbot | Ibot | `available` | surface | content | **pad viewport** |
|---|---|---|---|---|---|---|---|---|---|
| **A** | 411×891, gesture nav 48, IME **down** — reference | 891 | 24 | 48 | 0 | 763 | 432 | 383 | **263** |
| **B** | 360×640, nav 24, IME down — short | 640 | 24 | 24 | 0 | 536 | 432 | 383 | **263** |
| **C** | 411×891, nav 24, IME **up 290** | 891 | 24 | 24 | 290 | 521 | 432 | 383 | **263** |
| **D** | 360×640, nav 24, IME up 290 — **clamp binds** | 640 | 24 | 24 | 290 | **270** | **270** | 221 | **101** ⚠ |
| **E** | 360×640, nav 24, IME **mid-fall 150** | 640 | 24 | 24 | 150 | 410 | **410** | 361 | **241** |

All five recomputed from the production formula this session; A/D match the figures already recorded in `summon_geometry.dart:229-232` and `13-UI-SPEC.md` § "The content box Phases 14 and 15 inherit" exactly. **E is new to this document** and is worth carrying: mid-IME-animation the surface clamps to 410 and the pad drops to 241, momentarily below the ~248 a crushed Numpad wants — a transient degrade the `Expanded` absorbs, and a reminder that the clamp is exercised on *every* IME animation on a short device, not only at the extreme.

### R1.3 The two opposite failure modes, named

**FM-K1 — "chrome swallowed": the surface ignores `Ibot` and its bottom 120dp of interactive chrome renders behind the system IME.**
Mechanism: reading `paddingOf` instead of `viewPaddingOf`, or dropping `Ibot` from `barBottomOffset`. This is 13-RESEARCH **F1/F1b**, and the arithmetic that prevents it already ships. What is **new in Phase 15** is the *consequence*: in Phases 13 and 14 the failure was "a slab is the wrong height"; now the swallowed region is exactly the chip row and the tab bar, so SC1 ("fully reachable above the Android IME and never rendered behind it") is what goes red. Discriminators: device **C** (naive `available` 811 vs correct 521 ⇒ the bar and the bottom 290dp of surface sit under the IME) and device **D**. Guarded by invariant **I1** (`surfaceRect.bottom == barRect.top`, `test/shell/summon_shell_test.dart:409-419`) plus the five-device suite that already exists.

**FM-K2 — "double-padded and floating": content inside the surface re-consumes an inset the box has already accounted for.**
Two distinct instances, with very different magnitudes:

- **F5, the shipped one (24–48dp).** `KeyboardTabBar` carries its own `SafeArea(top: false)` (`key_pads.dart:351-354`). Without `MediaQuery.removePadding(removeBottom: true)` at `summon_surface.dart:128-130` it would consume `padding.bottom`. **Corrected symptom (D-15-14, refined by C4):** the surface is a fixed-height `SizedBox(height: widget.height)` whose height is computed *externally* in `SummonShell` (`summon_shell.dart:483-488, 535`), so nothing inside can grow it — the **tab bar** grows instead, and the `Expanded` pad-viewport sibling in the same `Column` shrinks by the inset. **I1 stays green throughout.** And per C4, `padding.bottom` is already 0 while the IME is up, so **F5 only bites with the IME down** — which is the normal state on Arrows, Numpad and Fn, because `_onPageChanged` unfocuses on those three (`keyboard_screen.dart:185-189`, `keyboard_panel.dart:275-281`). D-15-14's driven test must therefore run at `ime: 0` with `bottom: 48`.
- **The unshipped one (up to ~290dp).** Any widget added inside the surface that reads `MediaQuery.viewInsetsOf(context)` and pads by it. `removePadding` touches `padding`/`viewPadding` only; `viewInsets` inside the surface is still the full IME height. On a 383dp content box that is not a 48dp defect, it is a blank surface. Nothing does this today. D-15-14's guard should ban the *construction*, not merely detect deletion of the `removePadding` line.

### R1.4 Which inset is live while `HiddenTextInput` holds a connection

**Answer: `viewInsets.bottom` tracks the *visible* IME and nothing else.** The SDK is explicit: *"The parts of the display that are **completely obscured** by system UI, typically by the device's keyboard. When a mobile device's keyboard is **visible** `viewInsets.bottom` corresponds to the top of the keyboard."* `[VERIFIED: C:/dev/flutter/packages/flutter/lib/src/widgets/media_query.dart:478-482]`

So the state Phase 15 creates — a focused field whose IME the user has dismissed with the system back gesture — reports `viewInsets.bottom == 0` while the input connection stays open. This is the exact scenario in `flutter/flutter#95374` `[CITED: https://github.com/flutter/flutter/issues/95374]`.

**Two consequences for the plan.** (1) The geometry is already correct and needs no focus awareness — the shell rebuilds off `MediaQuery.of` (`summon_shell.dart:380`) which subscribes to all metrics, and it re-derives both swap endpoints from *kinds* on every build (`:498-509`), so an IME that appears or disappears under a resting surface retargets it on the next frame. That is 13-RESEARCH **F4** staying green. (2) **Never** write `if (focusNode.hasFocus) { ...assume the IME is up... }`. Focus is not a proxy for inset, in either direction: focused-with-no-IME is reachable by the user, and (briefly) IME-up-with-focus-just-released is reachable during the retraction D-15-06 starts at the gesture.

---

## R2 — `PageView` / `PageController` restore across remount

### R2.1 What the framework actually does (all four links verified in the pinned SDK)

1. `PageController.initialPage` is a **`final int`** `[VERIFIED: C:/dev/flutter/packages/flutter/lib/src/widgets/page_view.dart:130]` — it can never be updated on a live controller.
2. `PageController.createScrollPosition` builds a `_PagePosition(initialPage: initialPage, keepPage: keepPage, …)` `[VERIFIED: page_view.dart:258-270]`, and `_PagePosition`'s constructor sets `_pageToUseOnStartup = initialPage.toDouble()` `[VERIFIED: :342]`.
3. `_PagePosition.applyViewportDimension` uses `_pageToUseOnStartup` **whenever the position has no pixels yet** — i.e. on every freshly created position: `if (oldPixels == null) { page = _pageToUseOnStartup; }` `[VERIFIED: :469-476]`.
4. The only thing that can override `_pageToUseOnStartup` is `restoreScrollOffset`, called from `ScrollPosition`'s constructor when `keepScrollOffset` is true `[VERIFIED: scroll_position.dart:202-203]`, which reads `PageStorage.maybeOf(context.storageContext)?.readState(context.storageContext)` `[VERIFIED: page_view.dart:440-447]`.

### R2.2 The restore path is **inert in this codebase** — verified, not assumed

`PageStorageBucket.writeState`'s own doc says it: *"If an explicit identifier is not provided and no `PageStorageKey`s are found, then the `data` is not saved."* `[VERIFIED: C:/dev/flutter/packages/flutter/lib/src/widgets/page_storage.dart:97-113]`, and `readState` returns null under the same condition `[VERIFIED: :131-132]`. The identifier is computed by walking ancestors collecting `PageStorageKey`s `[VERIFIED: :71-91]`.

```
$ grep -rn "PageStorageKey\|PageStorage\|restorationId" lib test
(no matches)
```
`[VERIFIED: grep run this session over app/remote_control/lib and app/remote_control/test]`

**Therefore `keepPage` buys nothing today, on any of the three mounts, and a `PageController` kept alive across an unmount lands on `initialPage`.** The ROADMAP's D6 note ("depends on `PageStorage`/`keepScrollOffset`") is answered: it depends on neither, because neither is wired.

### R2.3 The two candidate remedies, judged against SC3's exact wording

SC3: *"Paging to Numpad, dismissing, then re-summoning lands on Numpad **on the first painted frame** with no hop."*

| Remedy | First painted frame shows | Verdict |
|---|---|---|
| Post-frame `jumpToPage(_currentPage)` | **Type** (page 0), then Numpad on frame two | **Fails SC3 by construction.** A post-frame callback runs after the frame it follows — this is not a tuning question, it is the definition of the callback. It is also *exactly the visible hop* SC3 forbids, just a fast one. Additionally `jumpToPage` asserts the controller is attached (`page_view.dart:222`) and silently degrades to mutating `_pageToUseOnStartup` when the position has no viewport dimension yet (`:235-238`) — the state a first-frame deck is in. |
| **`PageController(initialPage: pad.index)` constructed in the transient mount's `initState`** | **Numpad** | **Satisfies SC3.** The seed is consumed by `applyViewportDimension` during the *first* layout, before the first paint. No callback, no `hasClients` guard, no `_pendingRestore`. |

**Recommendation: construction-time, unconditionally.** The controller belongs to the transient `SummonKeyboard` mount (created per raise, disposed per lower), and its `initialPage` comes from the synchronous cache of §R3. This also honours D-15-09 literally — paging state is per-mount and is *not* in `KeyboardDeck` — while giving the per-mount owner the one property a persistent controller cannot have.

**A second, free property worth stating because it decouples the two halves of SC3:** because nothing ever jumps the page after construction, the raised keyboard **can never hop**, regardless of when the prefs value lands. A late-arriving value simply applies to the *next* summon. So "no hop" is an unconditional structural guarantee, and "correct pad" is the separate claim §R3 addresses. Two claims, two tests.

### R2.4 The negative control that proves the test bites

Mutate the mount to `PageController(initialPage: 0)` + a post-frame `jumpToPage(pad.index)`. The first-frame assertion must go **red** and the after-settle assertion must stay **green** — if both stay green, the test is pumping too far and is measuring nothing (D-15-12's mutation-check discipline, applied here).

---

## R3 — The cold-start restore race

### R3.1 The race, stated precisely

Both shipped notifiers seed synchronously and replace asynchronously:

```dart
KeyboardPad build() {
  unawaited(_load(ref.watch(keyboardPadStoreProvider)));   // async platform channel
  return KeyboardPad.type;                                  // the synchronous seed
}
```
`[VERIFIED: app/remote_control/lib/keyboard/key_rows.dart:292-303, and its twin PanelPadNotifier at :329-340]`

Each mount then compensates with a one-shot late-restore jump (`keyboard_screen.dart:98-102, 145-162`; `keyboard_panel.dart:130-146, 201-225`). The provider is only *instantiated* when something first watches it — today, when the surface first mounts. So the window between "seed" and "persisted value" straddles the first summon exactly when the device is cold and the plugin channel has not warmed.

### R3.2 The hoist — the in-house idiom, verified

`main.dart:53-76` already performs three app-start bindings, and one of them is precisely this pattern:

```dart
// lib/main.dart:56-60
// D-13: install the haptics hot-path cache ONCE at app start, before any
// tap can fire — mirrors the trackpad sensitivity-cache seam
// (listenManual, fireImmediately) …
bindHapticsCache(ref);
```
```dart
// lib/settings/haptics.dart:99-125
bool _hapticsCached = kHapticsDefault;

void bindHapticsCache(WidgetRef ref) {
  ref.listenManual<bool>(
    hapticsEnabledProvider,
    (_, next) => _hapticsCached = next,
    fireImmediately: true,
  );
}

@visibleForTesting
bool get debugHapticsCached => _hapticsCached;
@visibleForTesting
set debugHapticsCached(bool value) => _hapticsCached = value;
```
`[VERIFIED: app/remote_control/lib/settings/haptics.dart:99-125; app/remote_control/lib/main.dart:60]`

Phase 15's version is a direct clone over `KeyboardPad`, bound beside it. `fireImmediately: true` primes the cache with the synchronous seed **and**, critically, *instantiating the provider at app start is what starts the async read at app start*.

### R3.3 What the hoist does and does not guarantee — say this plainly in the plan

**It does not make the read synchronous.** `PrefsKv.getString` returns a `Future` (`lib/store/device_store.dart:50-56`) and `SharedPrefsKv` wraps `SharedPreferencesAsync` (`:79-92`). What the hoist changes is *when the read starts*: at `runApp` rather than at first summon. The remaining window is `[app start → first bar tap]`, which in production is bounded below by the time it takes to paint the hub and for a human to see and hit a 56×56 target — hundreds of milliseconds against a single platform-channel round trip.

So SC3 decomposes into two claims with two different proof obligations:

| Claim | Mechanism | How it is made falsifiable |
|---|---|---|
| **SC3-a — no hop, ever** | Construction-time seeding (§R2.3); nothing jumps the page after mount | Drive a *deliberately slow* prefs fake. Assert the rendered pad on the first painted frame of a summon **equals** the rendered pad after 2 seconds of pumping, for every pad — i.e. the page never changes after frame one. Holds even when the value arrives mid-summon. |
| **SC3-b — correct pad after a cold launch** | The read is in flight from app start; the summon path performs **zero** prefs reads of its own | Count reads on the fake `PrefsKv`. Assert (i) the count is **exactly 1**, (ii) it happened **before** the bar tap, and (iii) frame one of the first summon shows the persisted pad. Assertion (ii) is what actually pins "hoisted"; a regression that moves the read back into the summon path fails it even if timing luck keeps (iii) green. |

This is strictly stronger than a timing measurement, which is what the ROADMAP means by "measurement is the wrong tool".

### R3.4 One simplification the hoist unlocks

With a synchronous cache and construction-time seeding, the summon mount needs **none** of `_padRestoreDone`, `_padSub`, `_restorePad`, `_pendingRestore` or `_applyPendingRestore`. It reads the cache once in `initState` for `initialPage`, and watches the provider for the tab bar's `current`. `_onPageChanged` calls `set(pad)`, which updates the provider, which updates the cache through the app-start listener, which seeds the *next* mount. One direction of flow, no reconciliation state. (The two shipped mounts keep their machinery untouched — that is SC5.)

---

## R4 — SAFE-01 and the single-slot dismiss seam

### R4.1 D1 re-verified against the live tree

```
$ grep -rn "dismissed()" lib
lib/keyboard/keyboard_input_controller.dart:143:  void dismissed() {            ← the declaration
lib/keyboard/keyboard_panel.dart:248:        _controller.dismissed();          ← the ONLY keyboard call site
lib/shell/summon_scope.dart:125-126                                            ← prose
lib/trackpad/summon_trackpad.dart:83, :187                                     ← the TRACKPAD's (SAFE-02)
lib/trackpad/trackpad_core.dart:27, :183, :259                                 ← the trackpad's declaration + prose
```
`[VERIFIED: grep -rn "dismissed()" lib, run this session]`

**D1 is accurate and stands.** `KeyboardInputController.dismissed()` has exactly one call site in `lib/`, at `keyboard_panel.dart:248`, inside `didUpdateWidget`'s `expanded` true→false branch (`:227-251`). `KeyboardScreen` never calls it.

**One nuance the plan should record so it does not over-scope:** `KeyboardScreen` is *not* defective today. Its surface only goes away by the route being popped, which runs `dispose()` → `_controller.dispose()` → `_flushHolds()` (`keyboard_screen.dart:164-174`; `keyboard_input_controller.dart:116-120, 165-175`). The gap D1 names — "State survives while the surface is gone" — is a state `KeyboardScreen` never enters. Phase 15 should therefore **not** add a `dismissed()` call to `KeyboardScreen`; the ROADMAP's warning sign is satisfied by the new summon mount's call site.

### R4.2 The finding the ROADMAP does not name: the seam has one writer slot

```dart
// lib/shell/summon_scope.dart:129
void Function(SummonSurfaceKind outgoing)? onSurfaceDismissed;
```
```dart
// lib/trackpad/summon_trackpad.dart:177-180
if (_registered) return;
_registered = true;
_controller = SummonScope.of(context)..onSurfaceDismissed = _handler;
```
```dart
// lib/trackpad/summon_trackpad.dart:198-202
final controller = _controller;
if (controller != null && identical(controller.onSurfaceDismissed, _handler)) {
  controller.onSurfaceDismissed = null;
}
```
`[VERIFIED: lib/shell/summon_scope.dart:129; lib/trackpad/summon_trackpad.dart:177-180, 198-202]`

If Phase 15 registers the keyboard's handler from the **persistent shell-scope host** (the intuitive place, since that is where the controller lives), the sequence is:

1. app start — keyboard handler registered. SAFE-01 works.
2. first trackpad raise — `SummonTrackpad.didChangeDependencies` **overwrites** the field. Keyboard handler lost, silently.
3. first trackpad dismiss — `SummonTrackpad.dispose` sees `identical(field, _handler)` → sets the field to **`null`**.
4. every subsequent keyboard dismiss — `onSurfaceDismissed?.call(...)` is a no-op. **A locked Shift stays physically held on the PC, with no chip on screen, for the rest of the session.**

That is SAFE-01's exact defect, reintroduced by a registration site, and it would pass a test suite that only ever raises the keyboard.

**Resolution: register from the transient mount, exactly like the trackpad.** `SummonKeyboard` (inside `SummonSurface`) registers in `didChangeDependencies` and de-registers behind `identical` in `dispose`; its handler branches on the outgoing kind and calls through to the shell-scope host's controller. Every existing property is preserved: at most one registrant at a time; the swap ordering (incoming `didChangeDependencies` before outgoing `dispose`) is already handled by the identity guard 14-02 shipped; and the deck is provably still mounted when the seam fires, because the shell fires it *before* `_raise.reverse()` while `_rendered` is still non-null (`summon_shell.dart:236-239`) and before `setState(() => _rendered = incoming)` on the swap (`:264-265`).

*(Rejected: converting the field to a listener list. It changes a shipped seam, widens the SC5 diff, and the seam's own doc reasons explicitly about being one slot. Not needed once the registrant is transient.)*

### R4.3 The mount-agnostic controller test the ROADMAP asks for

The ROADMAP: *"add a mount-agnostic controller test that runs the **bar's** dismiss path end to end."* Concretely, in `test/shell/`:

```
pumpShell(...)                                   // the REAL shell at MaterialApp.builder
tap kSummonKeyboardIconKey                       // raise
pump()                                           // deck mounted, controller reachable
tap the Shift chip TWICE (arm → lock)            // or long-press, per the FSM
assert service.reliable contains KeyMsg(ShiftLeft, 'down')
service.reliable.clear()
tap kSummonKeyboardIconKey                       // DISMISS — through the bar, not a widget parameter
pump(const Duration(milliseconds: 16))           // ONE frame — release is AT THE GESTURE
assert service.reliable contains KeyMsg(ShiftLeft, 'up')
assert elapsed < kSummonLowerDuration            // not "eventually", not after the lower
```

Three properties make it mount-agnostic in the sense that matters: it drives the **bar icon**, not `dismissed()` and not a widget parameter; it asserts on the **wire** (`RecordingService.reliable`, `summon_test_harness.dart`) rather than on chip pixels; and it asserts the release lands *within one frame of the gesture*, which is what distinguishes the seam from an unmount side-effect. Repeat the same body for **back** and for the **handle tap** (the other two dismiss routes) and for a **swap** to the trackpad (D-13-10) — four cases, one body. 14-02's SAFE-02 cases at `test/shell/summon_trackpad_test.dart` are the structural template.

**Warning sign to design against, restated as an executable check:** after this phase, `grep -rn "dismissed()" lib` must return the new summon-keyboard file in addition to `keyboard_panel.dart`. Worth an assertion in the source-scan guard suite, since it costs one line there.

---

## R5 — Stay-mounted invariants and how to assert them

### R5.1 The constraint, stated as a fact about the shell rather than a preference

```dart
// summon_shell.dart:309-313 — kind-agnostic, and 15-CONTEXT requires it stay that way
void _onRaiseStatus(AnimationStatus status) {
  if (status == AnimationStatus.dismissed && _rendered != null) {
    setState(() => _rendered = null);
  }
}
```
```dart
// summon_shell.dart:488-489
child: rendered == null
    ? const SizedBox.shrink()
    : AnimatedBuilder( … SummonSurface(kind: rendered, height: slab) … )
```
`[VERIFIED: lib/shell/summon_shell.dart:309-313, 483-539]`

So **everything inside `SummonSurface` unmounts at the lower's animation end**, and additionally on a swap the `Expanded` branch (`summon_surface.dart:167-171`) swaps widget type, unmounting the keyboard deck immediately. "The keyboard host State stays MOUNTED" can only mean: the host is **not** inside `SummonSurface`.

### R5.2 Three candidate homes for the persistent half

| Shape | How the transient mount reaches it | Cost | Notes |
|---|---|---|---|
| **A. `SummonKeyboardHost` + `SummonKeyboardScope` inherited widget wrapping the shell's `Stack`** | `SummonKeyboardScope.of(context)` — a plain inherited lookup, valid from both slot 3 and inside `SummonSurface` | one new file; `summon_shell.dart` gains one wrapper + fills slot 3 | **Recommended.** Mirrors `SummonScope`'s own shape (`summon_shell.dart:400-404`) exactly, keeps all keyboard concerns in `lib/keyboard/`, adds **no parameters** to `SummonSurface`, and gives the four disposable resources a real `State` with a real `dispose`. Must be a `ConsumerStatefulWidget` (it needs `connectionServiceProvider`). |
| **B. Fields on `SummonShellController`** | `SummonScope.of(context)` — already available everywhere in the shell subtree | smallest diff; D-15-15 already edits this file | Couples `lib/shell/summon_scope.dart` to `lib/keyboard/` types, and hands an app-lifetime plain object four resources whose disposal it must now sequence in `_SummonShellState.dispose` (`summon_shell.dart:200-209`). Viable; slightly worse layering. |
| **C. `_SummonShellState` owns them and threads them into `SummonSurface`** | constructor parameters | no new inherited widget | Puts keyboard parameters on a widget whose entire virtue is that it takes `kind` and `height` and nothing else, and forces every `SummonSurface` construction site (including tests) to supply them. **Not recommended.** |

Whichever is chosen, the persistent half owns exactly four things: `KeyboardInputController`, `FocusNode` (assigned to `SummonShellController.hiddenImeNode`, `summon_scope.dart:104`), `ImeDiffProducer`, and a repaint `ValueNotifier`. It mounts `HiddenTextInput` into slot 3 and **never calls `setState`**.

### R5.3 The `onChanged` rebuild-scope trap

`KeyboardInputController` takes a bare `onChanged` callback, and both shipped mounts answer it with `setState(() {})` (`keyboard_screen.dart:129-131`, `keyboard_panel.dart:176-178`) — correct there, because "the whole screen" and "the whole panel" are small. At shell scope, `setState` rebuilds `SummonScope → Material → Stack`, including the Navigator's `Positioned.fill` — on **every chip tap**, on **every screen**, on the trackpad's hot path. That is the precise regression the bar's `ListenableBuilder` comment forbids: *"The listener wraps ONE 56x56 slot — not the Row, not the bar, not the shell, not the Navigator. A wider scope here is a cursor-latency regression on the trackpad's hot path, not a tidiness question."* `[VERIFIED: lib/shell/summon_bar.dart:154-160]`

**Shape:** `onChanged: () => _repaintTick.value++` on the host; `ValueListenableBuilder`/`ListenableBuilder` inside `SummonKeyboard`, wrapping the deck. `HiddenTextInput` already demonstrates the `Listenable` seam in this codebase (`resetSignal` / `imeResetTick`, `hidden_text_input.dart:30-35, 60`), so the idiom is in-house.

### R5.4 The assertions

**(a) `HiddenTextInput` State identity across dismiss/re-summon and across a route push.** The idiom already exists, twice:

```dart
// test/keyboard/keyboard_panel_test.dart:136-151 (and keyboard_screen_test.dart:419-433)
final collapsedState =
    tester.state<State<HiddenTextInput>>(find.byType(HiddenTextInput));
…
expect(identical(collapsedState, expandedState), isTrue);
```
`[VERIFIED: test/keyboard/keyboard_panel_test.dart:136-151; test/keyboard/keyboard_screen_test.dart:419-433]`

Phase 15's version is a transplant into `test/shell/`, with four capture points: **before first raise → raised → dismissed → re-raised**, plus a fifth after `nav.currentState!.push(...)`. The private State class is no obstacle: the `State<HiddenTextInput>` type parameter is enough for `tester.state`.

**(b) `findsOneWidget` while dismissed.** Direct: after the lower settles, `expect(find.byType(HiddenTextInput), findsOneWidget)` **and** `expect(find.byType(KeyboardTabBar), findsNothing)` in the same case — the pair is what proves the split rather than proving the surface never lowered.

**(c) The `Offstage`/`Visibility` source guard.** House idiom: `test/gesture_ancestor_guard_test.dart`, a two-stage scan (collect the mount chain by constructor regex, then scan exactly those files) with a leading-character-class regex, a `//`-comment skip, and a **non-vacuity assertion** that the collected chain is `isNotEmpty` and contains each expected path by name. `[VERIFIED: test/gesture_ancestor_guard_test.dart:85-200]` Phase 15's instance:

- **Stage 1** collects every `lib/**.dart` constructing `HiddenTextInput(` (expected: `keyboard_screen.dart`, `keyboard_panel.dart`, the new summon host, and `hidden_text_input.dart` itself, which self-collects on its declaration).
- **Stage 2** bans `Offstage(` / `Visibility(` in exactly those files, with a failure message naming Pitfall 6 and quoting `hidden_text_input.dart:8-12`.
- Same suite, second test: the **F5 guard** D-15-14 asks for — assert `summon_surface.dart` still contains a `removeBottom: true` `removePadding`, **and** that no file on the surface's content chain constructs a bottom-consuming `SafeArea(` or reads `viewInsetsOf` — with a failure message that names F5 explicitly, because "impossible to attribute" is F5's defining property.
- Both must carry the non-vacuity assertion. A guard that matches nothing reports green forever.

---

## R6 — `KeyboardDeck` extraction, derived from the real diff

### R6.1 The measured diff between the two shipped mounts

Read side by side this session. The regions are `keyboard_screen.dart:204-233, 275-333` and `keyboard_panel.dart:296-326, 332-375, 439-454`.

| Element | `KeyboardScreen` | `KeyboardPanel` | Parameterisation |
|---|---|---|---|
| Pad sizing | `Expanded(child: PageView(...))` (`:275-318`) | `SizedBox(height: panelPadHeight(_pad, columnHeight), child: _deck())` (`:445-448`) | **`double? padHeight`** — `null` ⇒ `Expanded` + `mainAxisSize.max`; non-null ⇒ `SizedBox` + `mainAxisSize.min` |
| `TypePad.showHint` | default `true` (`:284`) | `false` (`:341`) | **`bool showHint`** |
| `enabled` source | `authed`, a local cached once in `build` (`:239`) | `widget.enabled` at each call site (`:342, 350, 358, 366`) | **`bool enabled`** — the two are value-identical within a build |
| `hasArmedMods` source | `final hasArmedMods = _controller.hasArmedMods;` hoisted (`:243`) | `_controller.hasArmedMods` at each call site | **`bool Function() hasArmedMods`** — note this is a **method tear-off, not a bool** `[VERIFIED: key_pads.dart:274 `final bool Function() hasArmedMods`; key_rows.dart:420, :466]`. Both mounts pass tear-offs of the same method on the same object, so they are behaviourally identical; the "cached vs fresh" difference 15-CONTEXT records is tear-off identity only |
| Chip row `enabled` | `authed` parameter (`_chipRow(bool authed)`, `:213`) | `widget.enabled` (`:317`) | same `bool enabled` |
| `_chipMods` | `:204-209` | `:296-301` | **identical** — moves into the deck as a private const |
| Chip row padding / gaps | `EdgeInsets.symmetric(horizontal: 16, vertical: 8)`, `SizedBox(width: 8)` | identical | moves into the deck |
| Tab-select handler | `:195-202` | `:287-294` | **byte-identical** — stays per-mount per D-15-09; the deck takes `void Function(KeyboardPad) onSelect` |
| `allowImplicitScrolling` | `false` (`:281`) | `false` (`:335`) | hard-wired `false` in the deck; both mounts document why (CR-01 release on page leave) |
| `onPressHaptic` | `hapticTick` | `hapticTick` | hard-wired |
| **`HiddenTextInput` position** | **inside** the deck column, between `PageView` and chip row (`:319-325`) | **outside** the animating chrome, above `AnimatedSize` (`:413-420`) | ⚠ **`Widget? imeSlot`** — see R6.2 |

### R6.2 The one structural difference that needs a decision

The screen's `HiddenTextInput` sits *between* the `PageView` and the chip row; the panel's sits *above* the animating chrome, deliberately (`keyboard_panel.dart:413-415`: *"ALWAYS mounted (both states, every pad): a 1x1 invisible sliver outside the animating chrome"*). A deck that owns all three of pads/chips/tabs therefore cannot leave the screen's tree byte-identical.

| Option | Effect on `KeyboardScreen`'s tree | SC5 exposure |
|---|---|---|
| **`Widget? imeSlot`, inserted between the pad viewport and the chip row** (screen passes its `HiddenTextInput`; panel and summon pass `null`) | **none** — identical element order | **Lowest.** One nullable parameter, one line of doc. **Recommended.** |
| Move the screen's `HiddenTextInput` above the deck | Element order changes; the widget is 1×1 and the sibling `Expanded` absorbs it, so **layout is unchanged**, but the `State` is recreated once at the code change and any finder relying on sibling order shifts | Low but non-zero, and it spends SC5 risk to save a parameter |

**Recommendation: `imeSlot`.** It also keeps the three mounts' IME-placement rationale readable in one place instead of splitting it across the deck and two call sites.

### R6.3 `TooltipVisibility` must be outside the deck

See § Common Pitfalls K-P1. Inside the deck it would strip `ArrowsPad`'s tooltips from the full-screen keyboard and the docked panel — a user-visible a11y regression on two shipped surfaces, i.e. SC5 red. It belongs on the summon mount only.

### R6.4 Proving behaviour-neutrality (D-15-12, operationalised)

1. `test/keyboard/keyboard_panel_test.dart` (**24** cases) and `test/keyboard/keyboard_screen_test.dart` (**10** cases) — `[VERIFIED: grep -c "testWidgets(\|  test(" run this session]` — every `expect` byte-identical. Diff the files and assert only finder lines changed.
2. `test/trackpad/trackpad_screen_test.dart:225-307` — the docked-panel geometry guards `[VERIFIED: range confirmed; :225-250 read this session]` — must stay green untouched. `panelPadHeight` and `kPanelPadHeights` are **not** touched (D-13-15, D-15-10).
3. **Mutation-check**, because green alone is not evidence (14-03's lesson): drop a pad from the deck's `children`; swap the chip row's `enabled` source to a literal `true`; delete the `showHint` parameter's plumbing. Each must turn at least one *panel* case red. Record which case caught which mutation.
4. Any finder re-pointed because the extraction inserted a wrapper is recorded with its reason, and the replacement must be **structure-proof** rather than an index bump — 14-03's Rule-3 precedent.

---

## R7 — The third prefs key

Two keys exist and no more:

```dart
const String kKeyboardPadPrefsKey = 'keyboard.pad';        // key_rows.dart:194
const String kPanelPadPrefsKey    = 'keyboard.panelPad';   // key_rows.dart:208
const String _kRetiredPanelPrefsKey = 'keyboard.rowGroup'; // key_rows.dart:214 — private, panel-only migration
```
`[VERIFIED: app/remote_control/lib/keyboard/key_rows.dart:194, 208, 214]`

`KeyboardPadStore` is already parameterised by `key` and `migrateRetiredPanelKey` (`:234-250`), so the third key needs **no store change** — only a third `Provider`, a third `Notifier`, and a third `NotifierProvider`, cloning `:320-353` with `migrateRetiredPanelKey` left at its `false` default (D-15-11: zero coupling to the retired-key migration):

```dart
/// The shared_preferences key holding the RAISED keyboard's last-open pad.
/// A THIRD key, never shared with [kKeyboardPadPrefsKey] or
/// [kPanelPadPrefsKey] — see those constants for why the surfaces persist
/// independently. Seeded fresh at [KeyboardPad.type]; no migration.
const String kSummonPadPrefsKey = 'keyboard.summonPad';

final summonPadStoreProvider = Provider<KeyboardPadStore>(
  (ref) => KeyboardPadStore(key: kSummonPadPrefsKey),   // migrateRetiredPanelKey: false (default)
);

class SummonPadNotifier extends Notifier<KeyboardPad> {
  @override
  KeyboardPad build() {
    unawaited(_load(ref.watch(summonPadStoreProvider)));
    return KeyboardPad.type;
  }
  Future<void> _load(KeyboardPadStore store) async => state = await store.load();
  void set(KeyboardPad pad) {
    state = pad;
    unawaited(ref.read(summonPadStoreProvider).save(pad));
  }
}

final summonPadProvider =
    NotifierProvider<SummonPadNotifier, KeyboardPad>(SummonPadNotifier.new);
```

**Test override idiom** (already used by both shipped suites): `summonPadStoreProvider.overrideWithValue(KeyboardPadStore(prefs: fake, key: kSummonPadPrefsKey))` `[VERIFIED: test/keyboard/keyboard_screen_test.dart:121-126; test/keyboard/keyboard_panel_test.dart:67-82]`.

**One assertion worth adding to `key_pads_store_test.dart`'s style:** seeding `keyboard.pad` and `keyboard.panelPad` to `fn` must leave the summon store returning `type` — the "no yanking" property stated as a test rather than as a comment.

---

## R8 — The 101dp clamp: D-15-03's premise, measured

### R8.1 What was measured

A throwaway probe rendered each pad in a fixed-width 360dp box at three heights and captured `tester.takeException()`:

```
PROBE Type(showHint:false) @ 101.0 -> OK
PROBE Arrows              @ 101.0 -> A RenderFlex overflowed by 11 pixels on the bottom.
PROBE Numpad              @ 101.0 -> OK
PROBE Fn                  @ 101.0 -> A RenderFlex overflowed by 11 pixels on the bottom.
PROBE <all four>          @ 112.0 -> OK
PROBE <all four>          @ 263.0 -> OK
```
`[VERIFIED: probe test written, run and deleted this session; working tree left clean]`

### R8.2 Why — the arithmetic that predicts it exactly

Each pad is `Padding(all: 16)` around a `Column`. `KeyCap`'s `BoxConstraints(minHeight: 48)` (`key_rows.dart:542`) is enforced against the incoming constraints, so **flexible** cells shrink harmlessly. The overflow comes from **inflexible** siblings, which no clamp can shrink:

| Pad | Inflexible children | Minimum viewport | At 101dp |
|---|---|---|---|
| `TypePad(showHint:false)` | extras row 48 (`_kTypeRowHeight`) | 32 + 48 = **80** | OK (21dp spare, `mainAxisAlignment.end`) |
| `ArrowsPad` | `SizedBox(56)` + `SizedBox(24)` = 80 | 32 + 80 = **112** | **overflow 11** |
| `NumpadPad` | 3 × `SizedBox(8)` = 24 | 32 + 24 = **56** | OK |
| `FnPad` | `SizedBox(56)` + 3 × `SizedBox(8)` = 80 | 32 + 80 = **112** | **overflow 11** |

`[VERIFIED: lib/keyboard/key_pads.dart:73 `_kPadPadding = 16`, :76 `_kGap = 8`, :79 `_kGapLg = 24`, :82 `_kTypeRowHeight = 48`, :85 `_kShortRowHeight = 56`; ArrowsPad :505-568; NumpadPad :600-648; FnPad :670-708]`

Inverting through the geometry: a pad viewport of 112 needs `contentHeight = 232`, hence `surfaceHeight = 281`, hence **`available ≥ 281`**. Device D supplies **270** — short by exactly 11.

### R8.3 Three options, none of which reverses D-15-03's choice

| Option | What it costs | What it buys |
|---|---|---|
| **1. Accept and narrow the test.** Assert zero overflow at 101dp for `Type` + `Numpad`; for `Arrows`/`Fn` assert the overflow is **bounded and known** (e.g. record 11dp and assert `≤ 16`), with a comment carrying this arithmetic. | The test no longer says "nothing overflows". In debug an overflowing widget paints the yellow/black stripe; in release it simply paints outside its box — on a 360×640 device with the IME up, over the handle band. | Zero production change; zero SC5 exposure. Honest about a real edge case on a device the owner does not have. |
| **2. Make the two fixed rows flexible below a threshold** (e.g. `_kShortRowHeight` row wrapped so it can shrink, or `_kGapLg` collapsing under a `LayoutBuilder`). | Edits `key_pads.dart` — a file **all three** surfaces share. Directly in SC5's blast radius, and needs its own panel/screen regression proof. | Genuinely fixes it everywhere, **including the docked panel's own latent case**: `kPanelMinPadHeight = 96` (`key_pads.dart:215`) is below the 112dp threshold, so the shipped panel has the same exposure at its documented floor today. |
| **3. Raise the floor.** Give the surface a minimum height so the pad viewport never drops below 112 — i.e. re-introduce something like Phase 13's retired `kSummonMinSurfaceHeight`. | Reverses `summonSurfaceHeight`'s `math.min`-only shape and would push the surface past `available` on device D, overlapping the bar. **Violates BAR-02 / invariant I1.** | — |

**Recommendation: Option 1 for Phase 15, with the arithmetic recorded in the test's own comment and the panel's latent case filed as a deferred item.** Option 2 is the correct fix but it edits the shared pads in the one phase whose fifth success criterion is "the shared extraction is behaviour-neutral" — the wrong phase to spend that risk in. Option 3 is unavailable.

**This needs an owner decision** and is listed in § Open Questions as OQ-1. It is cheap to resolve (a sentence), and expensive to discover during execution as a red test on a locked decision.

---

## Don't Hand-Roll

| Problem | Don't build | Use instead | Why |
|---|---|---|---|
| Restoring the pad across a remount | A `_pendingRestore` / `_padRestoreDone` pair for the summon mount | `PageController(initialPage: cachedPad.index)` in the transient mount's `initState` | The shipped machinery exists because *those* mounts have an async seed and a controller that outlives the deck. With the app-start hoist neither is true here, and D-15-07 explicitly rejects "a second path meant never to run". |
| Reading a pref synchronously at app start | An `await SharedPreferences.getInstance()` before `runApp`, or a bespoke cache | `bindHapticsCache`'s `listenManual(fireImmediately: true)` + top-level cache + `@visibleForTesting` accessors (`haptics.dart:99-125`) | Third instance of a pattern this codebase already documents as the house answer; a pre-`runApp` await buys a blank first frame. |
| Registering with the dismiss seam | A fresh `didChangeDependencies` implementation | `summon_trackpad.dart:169-180, 190-204` verbatim (one-shot flag, cached controller, `late final` handler, `identical`-guarded clear) | 14-02 already paid for the swap-ordering bug this shape fixes, and called it "a latent Phase-15 bug" while fixing it. |
| Suppressing a tooltip that has no `Overlay` | A local `Overlay`, or editing `key_rows.dart` to drop the tooltip | `TooltipVisibility(visible: false)` on the summon mount (`summon_trackpad.dart:225-242` is the precedent, with its rejected alternatives already recorded) | A local `Overlay` renders the tooltip clipped inside the 432dp slab; editing the shared caps changes both shipped surfaces. |
| One-keyboard-at-a-time tracking | A bool, or a screen allowlist | The `_suppressDepth` depth-counter shape (`summon_scope.dart:93-95, 136`) | Its own comment states the reason: *"a bool flickers at both boundaries; a depth counter does not."* D-15-15 already names this. |
| Asserting a State survived | Comparing widget instances, or a `GlobalKey` added for the test | `tester.state<State<HiddenTextInput>>(find.byType(...))` + `identical` | Already the idiom at `keyboard_panel_test.dart:136-151` and `keyboard_screen_test.dart:419-433`; needs no production key. |
| Banning a construction in source | A lint rule or an analyzer plugin | A two-stage source-scanning guard test in the `gesture_ancestor_guard_test.dart` style | Four such guards already exist; they fail the build, carry written reasons, and skip `//` lines so the doc explaining the ban does not trip it. |

**Key insight:** essentially nothing in Phase 15 is new. Every mechanism it needs has exactly one in-tree precedent with its rationale already written down. The failure mode for this phase is not "we built the wrong thing" — it is "we built a fifth thing that looks like the four that exist."

---

## Runtime State Inventory

Phase 15 is partly a refactor (the `KeyboardDeck` extraction) and introduces one new persisted key.

| Category | Items found | Action required |
|---|---|---|
| **Stored data** | One **new** `shared_preferences` key, `keyboard.summonPad` (name at the planner's discretion; must be distinct from `keyboard.pad` and `keyboard.panelPad`). It is **written for the first time by this phase** — there is no existing data under it and no migration (D-15-11). `keyboard.rowGroup` (retired) is untouched: the summon store sets `migrateRetiredPanelKey: false`. | **Code only.** No data migration. Zero reads of the two existing keys from the new store. |
| **Live service config** | **None.** The phone-side surface sends the same `KeyMsg`/`TextMsg` frames the two shipped keyboards send, through the same `KeyboardInputController`. No `protoVersion` bump, no server change (ROADMAP `## Milestone-Wide Constraints`). Verified: the phase touches no file under `server/` and no file in `app/packages/remote_protocol/`. | None. |
| **OS-registered state** | **None.** No Android manifest change, no service, no notification channel, no `AndroidManifest.xml` edit (D-13-01's no-manifest-edit rule remains in force and this phase gives no reason to break it). | None. |
| **Secrets / env vars** | **None.** The hidden field's `ExcludeSemantics` / no-logging contract (`hidden_text_input.dart:14-15`, T-04-03) is preserved, not extended. No new secret, no new env var. Note the *inverse* obligation: the shell must keep logging nothing about focus (T-13-04, `summon_shell.dart:449-454`). | None — but see § Security Domain. |
| **Build artifacts** | **None.** No `pubspec.yaml` change ⇒ no lockfile churn, no regenerated plugin registrant. No codegen in this project (`freezed`/`json_serializable` are not adopted). | None. |

**Refactor-specific runtime concern (the one that is not a category above):** the `KeyboardDeck` extraction changes element *identity* in two shipped trees on the code-change frame. That is a one-time cost at build, not a runtime migration — but it means any test holding a captured `State` across the extraction boundary would need re-capturing. None do; the three that capture `State` re-capture per case.

---

## Common Pitfalls

### K-P1 — `ArrowsPad`'s tooltips crash the raised surface on frame one

**What goes wrong:** paging (or restoring) to the Arrows pad on the raised keyboard throws *"No Overlay widget found"* and the surface renders a red error box.
**Root cause:** `key_rows.dart:555` wraps icon caps in `Tooltip(message: widget.def.tooltip!, …)` (the "Up"/"Down"/"Left"/"Right" caps, `key_rows.dart:79`). Material `Tooltip` constructs a `RawTooltip` whenever `TooltipVisibility.of(context)` is true (`material/tooltip.dart:420, 539-540`), and `RawTooltipState.build` runs `assert(debugCheckHasOverlay(context))` before returning an `OverlayPortal` (`widgets/raw_tooltip.dart`). `SummonShell` is installed at `MaterialApp.builder`, so the surface layer is a `Stack` **sibling** of the Navigator and nothing above it is an `Overlay` — the shell's own `Overlay` at `summon_shell.dart:550-553` is the *bar's*, also a sibling.
**Prevention:** `TooltipVisibility(visible: false)` on the summon mount, **outside** `KeyboardDeck`. `_visible == false` short-circuits before `RawTooltip` is constructed (`material/tooltip.dart:539-540`), so the Overlay lookup never happens.
**Warning signs:** a red box on the Arrows pad only; a green suite that never pages the raised deck past Type.
**Precedent:** identical failure and identical fix at `lib/trackpad/summon_trackpad.dart:225-242`, whose comment already records the two rejected alternatives.
**Accepted consequence to record:** with tooltips suppressed, the raised Arrows caps lose their semantic tooltip label. The trackpad accepted the same for L/M/R. Worth one line in the UI spec, and note the caps still carry their own semantics through `KeyCap`.
`[VERIFIED: lib/keyboard/key_rows.dart:79, 555; C:/dev/flutter/packages/flutter/lib/src/material/tooltip.dart:403, 420, 539-540; C:/dev/flutter/packages/flutter/lib/src/widgets/raw_tooltip.dart RawTooltipState.build; lib/trackpad/summon_trackpad.dart:225-242]`

### K-P2 — Answering `onChanged` with `setState` at shell scope

**What goes wrong:** every modifier chip tap rebuilds the whole shell, including the Navigator's `Positioned.fill`. No test fails; the symptom is cursor latency on the trackpad, on a device, invisibly.
**Root cause:** `KeyboardInputController(onChanged: …)` is a bare callback; the natural translation of both shipped mounts is `setState(() {})`, and at shell scope that is a very different subtree.
**Prevention:** a `ValueNotifier<int>` tick on the host, consumed by a `ListenableBuilder` inside the raised subtree (§R5.3).
**Warning signs:** a `setState` anywhere in the persistent host; the host being anything other than a widget whose `build` returns `child` plus an inherited widget.

### K-P3 — Registering the dismiss seam from the persistent host

**What goes wrong:** SAFE-01 works until the first trackpad raise, then silently stops for the rest of the session. Full mechanism in §R4.2.
**Prevention:** register from the transient mount, copying `summon_trackpad.dart` verbatim.
**Warning signs:** an `onSurfaceDismissed = …` assignment in a widget that never unmounts; a SAFE-01 suite that never raises the trackpad first. **Add the interleaved case:** raise trackpad → dismiss → raise keyboard → lock Shift → dismiss → assert the `up` reached the wire.

### K-P4 — A post-frame pad restore that "works" in every test

**What goes wrong:** SC3 passes because the test pumps past frame one before asserting.
**Prevention:** assert after a single `await t.pump()` following the tap, and mutation-check with a deliberately post-frame implementation (§R2.4).
**Warning signs:** `pumpAndSettle` (banned in these suites anyway), or any `pump(Duration)` between the raise tap and the pad assertion.

### K-P5 — Driving the F5 test with the IME up

**What goes wrong:** the D-15-14 test is green and measures nothing, because `padding.bottom` is already 0 while the IME is raised, so `KeyboardTabBar`'s `SafeArea` contributes 0 with or without `removePadding` (§C4).
**Prevention:** drive `bottom: 48, ime: 0` — the `driveView` harness already models the collapse correctly (`summon_test_harness.dart`).
**Warning signs:** the F5 case reusing device C or D. It must be device **A**.

### K-P6 — Reading the injected MediaQuery inside the surface

**What goes wrong:** any new arithmetic inside `SummonSurface` that reads `viewPaddingOf`/`paddingOf` sees the `removePadding`-stripped copy, and anything reading `viewInsetsOf` sees the **full** IME height (untouched by `removePadding`). This is 13-RESEARCH **F3**'s cousin: nothing looks broken, there is just dead space — or, in the `viewInsets` case, an almost-empty surface.
**Prevention:** Phase 15 computes **no geometry inside the surface**. The one number it needs (the pad viewport) is produced by `Expanded`, and the *expected* value is re-derived in the test by `summonPadHeight` (D-15-10). Keep it that way.

### K-P7 — Assuming `KeyboardScreen` needs a `dismissed()` call

**What goes wrong:** scope creep into a shipped surface, with SC5 exposure, to fix a state that surface cannot enter (§R4.1). Its `dispose` already flushes.
**Prevention:** the ROADMAP's warning-sign grep is satisfied by the new summon file; do not add a third call site to satisfy it literally.

### K-P8 — A source guard that matches nothing

**What goes wrong:** the new guards report green forever while enforcing nothing.
**Prevention:** the non-vacuity assertion the existing guard already carries — *"a source guard that silently matches NOTHING is worse than no guard"* (`gesture_ancestor_guard_test.dart:180-200`) — plus membership-by-path assertions for each expected file.

---

## Code Examples

### The transient mount's seam registration (copy this shape, do not re-derive it)

```dart
// Source: lib/trackpad/summon_trackpad.dart:154-204 — the shape 14-02 shipped
//         explicitly as "a latent Phase-15 bug" fix.
/// The registered handler, stored so [dispose] can compare by **identity**.
/// A fresh tear-off would be a different object every time it is written.
late final void Function(SummonSurfaceKind) _handler = _onSurfaceDismissed;

/// The shell controller, cached at registration so [dispose] needs no
/// inherited lookup (illegal that late in the lifecycle).
SummonShellController? _controller;
bool _registered = false;

@override
void didChangeDependencies() {
  super.didChangeDependencies();
  if (_registered) return;              // didChangeDependencies runs again on any dep change
  _registered = true;
  _controller = SummonScope.of(context)..onSurfaceDismissed = _handler;
}

void _onSurfaceDismissed(SummonSurfaceKind outgoing) {
  if (outgoing != SummonSurfaceKind.keyboard) return;   // the seam fires for BOTH kinds
  host.controller.dismissed();          // SAFE-01 — every held AND locked modifier
  host.imeFocusNode.unfocus();          // D-15-06 — the IME retracts with the lower
}

@override
void dispose() {
  // De-register ONLY if the seam still holds OUR handler: on a swap Flutter runs
  // the INCOMING widget's didChangeDependencies BEFORE the OUTGOING widget's
  // dispose, so an unconditional clear erases the incoming surface's handler.
  final controller = _controller;
  if (controller != null && identical(controller.onSurfaceDismissed, _handler)) {
    controller.onSurfaceDismissed = null;
  }
  super.dispose();
}
```

### The app-start prefs hoist (D-15-07)

```dart
// Source: lib/settings/haptics.dart:99-125 (the house idiom), retargeted.
KeyboardPad _summonPadCached = KeyboardPad.type;

/// The pad the raised keyboard lands on, readable SYNCHRONOUSLY during layout.
/// Kept current by the single listener [bindSummonPadCache] installs at app
/// start, so the summon path never performs a prefs read of its own and frame
/// one of a cold-start summon is already correct.
KeyboardPad get summonPadCached => _summonPadCached;

void bindSummonPadCache(WidgetRef ref) {
  ref.listenManual<KeyboardPad>(
    summonPadProvider,
    (_, next) => _summonPadCached = next,
    fireImmediately: true,
  );
}

@visibleForTesting
set debugSummonPadCached(KeyboardPad value) => _summonPadCached = value;
```
```dart
// lib/main.dart — beside the existing bindings (currently :60, :66)
bindHapticsCache(ref);
bindBeacons(ref);
bindSummonPadCache(ref);   // NEW — must precede the first frame, like its two siblings
```

### The first-painted-frame restore (SC3-a)

```dart
// In the TRANSIENT mount's State — created per raise, disposed per lower.
late final PageController _pageController =
    PageController(initialPage: summonPadCached.index);
// NO addPostFrameCallback. NO jumpToPage. NO _pendingRestore.
// _PagePosition seeds _pageToUseOnStartup from initialPage at construction
// (page_view.dart:342) and applyViewportDimension consumes it during the FIRST
// layout (page_view.dart:469-476), before the first paint.
```

### The deck's pad-sizing branch (the only real parameterisation)

```dart
// lib/keyboard/keyboard_deck.dart
// padHeight == null  ⇒ the full-screen / raised shape: the pad is the flexible
//                      child and absorbs every clamp (D-13-15, D-15-10).
// padHeight != null  ⇒ the docked panel's shape: an exact box from
//                      panelPadHeight(), which the raised surface NEVER uses.
@override
Widget build(BuildContext context) {
  final deck = PageView(
    controller: pageController,
    allowImplicitScrolling: false,   // leaving a pad MUST dispose its caps (CR-01)
    onPageChanged: onPageChanged,
    children: [ TypePad(showHint: showHint, …), ArrowsPad(…), NumpadPad(…), FnPad(…) ],
  );
  return Column(
    mainAxisSize: padHeight == null ? MainAxisSize.max : MainAxisSize.min,
    children: [
      if (padHeight == null) Expanded(child: deck)
      else SizedBox(height: padHeight, child: deck),
      if (imeSlot != null) imeSlot!,   // the full screen mounts it HERE; see R6.2
      _chipRow(),
      KeyboardTabBar(current: pad, onSelect: onSelect),
    ],
  );
}
```

### A driven-viewport assertion in the house style (computed, never quoted)

```dart
// Source idiom: test/shell/summon_test_harness.dart (driveView / availableOf /
// summonSurfaceHeightFor) and test/trackpad/trackpad_screen_test.dart:143-176.
// EVERY expected number is re-derived from the DRIVEN metrics — an expectation
// that called the production function would pass for any formula.
@visibleForTesting
double summonPadHeight({required double available}) =>
    summonSurfaceHeightFor(SummonSurfaceKind.keyboard, available)
    - kSummonHairline
    - kSummonHandleBandHeight
    - kSummonChipRowHeight      // 64 — ModifierChip 48 floor + 2×8 padding
    - kSummonTabBarHeight;      // 56 — _kTabBarHeight

testWidgets('F5: at a gesture-nav inset with the IME DOWN, the tab bar is flush '
    'and the pad viewport is exactly summonPadHeight', (t) async {
  const size = Size(411, 891);
  driveView(t, size: size, top: 24, bottom: 48, ime: 0);   // device A — see K-P5
  await pumpShell(t, nav: nav);
  await t.tap(find.byKey(kSummonKeyboardIconKey));
  await t.pump(kSummonRaiseDuration);

  final expected = summonPadHeight(
    available: availableOf(size: size, top: 24, bottom: 48),
  );
  expect(t.getSize(find.byType(PageView)).height, closeTo(expected, 0.01),
      reason: 'F5 — if this is short by the 24-48dp gesture-nav inset, the '
          'MediaQuery.removePadding(removeBottom: true) at summon_surface.dart:128 '
          'has been removed or an inner SafeArea has been added. Invariant I1 '
          'stays GREEN through this failure and will not tell you.');
  expect(t.getRect(find.byType(KeyboardTabBar)).bottom,
      closeTo(t.getRect(find.byKey(kSummonSurfaceKey)).bottom, 0.01));
});
```

---

## State of the Art

| Old approach | Current approach | When changed | Impact on this phase |
|---|---|---|---|
| `Tooltip` built its overlay through `Overlay.of` inside `TooltipState` | `Tooltip` delegates to `RawTooltip`, which asserts `debugCheckHasOverlay` and uses `OverlayPortal.overlayChildLayoutBuilder` | Flutter 3.4x (`widgets/raw_tooltip.dart` is a widgets-layer extraction) | The failure is an **assert at build**, not a lazy failure on hover — so it fires on frame one. K-P1. |
| `PageView` state restoration via `PageStorage` only | `PageView` additionally supports `restorationId` + `RestorationScope` (`_PagePosition.restoreOffset`) | Flutter 1.22+ | An alternative to the recommended fix, rejected as disproportionate (§ Alternatives). |
| Riverpod 2 `StateNotifier` + `AutoDispose*`/`Family*` variants | Riverpod 3 unified `Notifier` | riverpod 3.0 | Already the codebase's shape; the third pad notifier must not reintroduce the legacy forms (CLAUDE.md `## What NOT to Use`). |
| `SharedPreferences.getInstance()` (sync-after-warmup singleton) | `SharedPreferencesAsync` (no singleton, every read async) | shared_preferences 2.3+ | This is *why* D-15-07's hoist is needed at all: there is no synchronous read to fall back on, so the cache is the mechanism. |

**Deprecated / outdated in this repo's context:**
- `pumpAndSettle` for any timing assertion in `test/shell/` — banned by house rule; navigation settling only.
- `SemanticsData.hasFlag` and `binding.pipelineOwner` — deprecated in Flutter 3.44 and analyze as `info`. 14-03 hit both; a phase that only runs `flutter test` will ship analyzer regressions into a project whose standing bar is zero issues. Run `flutter analyze` in every plan's verification.

---

## Assumptions Log

| # | Claim | Section | Risk if wrong |
|---|---|---|---|
| **A1** | The persistent host is best expressed as a `SummonKeyboardScope` inherited widget wrapping the shell's `Stack` (Shape A) rather than as fields on `SummonShellController` (Shape B). | §R5.2 | Low. Both work; this is a layering preference. If the planner prefers B, nothing else in this document changes — the *split* is what matters, not the container. Marked assumed because the owner expressed no preference and 15-CONTEXT's discretion list does not cover it. |
| **A2** | `keyboard.summonPad` is an acceptable name for the third prefs key. | §R7 | None functionally — it is a fresh key with no data behind it. Named for symmetry with `keyboard.panelPad`; the planner may choose otherwise. |
| **A3** | A user can reach "hidden field focused, IME dismissed" on the raised keyboard via the Android system back gesture. | §R1.4 | Low. The *framework* claim (`viewInsets` tracks visibility, not connection) is verified from the SDK doc and corroborated by flutter#95374. Whether Android's back gesture reaches the IME *before* `SummonBackGuard` on this surface is not verified — but the design consequence (never branch geometry on focus) is correct either way. |
| **A4** | The docked panel has the same latent 112dp overflow at its `kPanelMinPadHeight = 96` floor. | §R8.3 | Low, and out of scope. Arithmetically it follows from the same inflexible-80 measurement, but it was **not** probed at 96dp in a real panel tree, so the reachability of that floor on a real device is unverified. Filed as a deferred observation, not as work. |
| **A5** | `flutter analyze` is currently clean, so a new analyzer `info` would be a regression. | § State of the Art | Low. Asserted from 14-02/14-03 SUMMARY records ("flutter analyze clean") rather than re-run this session. |

---

## Open Questions

1. **OQ-1 (blocking a task, not the phase) — how should the device-D overflow be handled?**
   - *What we know:* `ArrowsPad` and `FnPad` each overflow by exactly 11px at the 101dp pad viewport device D produces; all four pads are clean at ≥112dp; the minimum `available` for a clean raised keyboard is **281dp** (§R8). Measured, not inferred.
   - *What's unclear:* whether the owner wants Option 1 (accept, narrow the assertion, record the arithmetic), Option 2 (make the two fixed rows flexible — which also fixes the docked panel's latent case but edits shared pads in the SC5 phase), or a fourth path.
   - *Recommendation:* **Option 1 for Phase 15**, with Option 2 filed as a deferred item alongside A4's panel observation. Raise it in planning as a one-sentence decision; do **not** discover it as a red test mid-execution against a locked decision.

2. **OQ-2 (cheap, resolve in planning) — where does the persistent host live?**
   - *What we know:* it must be above the `Stack`'s children so both slot 3 and `SummonSurface` can reach it; three shapes are viable (§R5.2).
   - *Recommendation:* Shape A (`SummonKeyboardScope`), mirroring `SummonScope`. Shape B is acceptable and has the smaller diff since D-15-15 already opens `summon_scope.dart`.

3. **OQ-3 (record, do not resolve) — does D-15-15's depth counter interact with D-15-16's auto-lower cleanly on the *first frame* of a route push?**
   - *What we know:* D-15-16 says depth 0→1 lowers the raised summon keyboard through the normal dismiss path, so SAFE-01 fires through the same seam.
   - *What's unclear:* the arriving screen registers in `initState`/`didChangeDependencies`, which runs **during a build**. Calling `controller.lower()` there mutates a `ValueNotifier` other widgets are listening to, mid-build. `SummonBarSuppressor` already faced exactly this and solved it with a **post-frame** release (`summon_scope.dart:138-144` documents the reasoning: *"a suppressor releases its count from a post-frame callback … its own lifecycle edges land inside the build phase, where notifying a listener in a sibling subtree is illegal"*).
   - *Recommendation:* the depth-counter increment that triggers the lower must follow the suppressor's post-frame precedent, and the `_disposed` guard must be mirrored. This is an implementation note for the planner, not an open design question.

4. **OQ-4 (for the UI spec, not for research) — the a11y cost of `TooltipVisibility(visible: false)`.**
   - *What we know:* the raised Arrows caps lose their "Up"/"Down"/"Left"/"Right" tooltip label; the trackpad accepted the same trade for L/M/R.
   - *Recommendation:* record it in `15-UI-SPEC.md` as a knowing exception with the same one-line rationale, and confirm `KeyCap`'s own semantics still name the caps.

---

## Environment Availability

| Dependency | Required by | Available | Version | Fallback |
|---|---|---|---|---|
| Flutter SDK | everything | ✓ | **3.44.5** stable, framework `f94f4fc76b` (2026-07-06) | — |
| Dart SDK | everything | ✓ | 3.12.2 (pubspec constraint `^3.12.2`) | — |
| `flutter test` | the whole validation architecture | ✓ | ran a 12-case probe suite this session in ~2s | — |
| `flutter analyze` | the zero-issues standing bar | ✓ (assumed clean — A5) | bundled | — |
| `shared_preferences_platform_interface` (`InMemorySharedPreferencesAsync`) | prefs fakes in shell suites | ✓ | `^2.5.5`-transitive, pinned `^2.4.2` | — |
| Rust toolchain / `cargo` | **not needed** | n/a | — | Phase 15 is Flutter-only; no file under `server/` is touched |
| A physical Android device | D-15-18's three blocking hardware questions | ✓ (owner's device; used for every prior phase's UAT) | — | None — D-15-18 items are irreducibly subjective |

**Missing dependencies with no fallback:** none.
**Missing dependencies with fallback:** none.

---

## Validation Architecture

### Test Framework

| Property | Value |
|---|---|
| Framework | `flutter_test` (bundled with Flutter 3.44.5) + `integration_test` not used |
| Config file | none — Flutter convention (`test/**_test.dart`) |
| Quick run command | `cd app/remote_control && flutter test test/shell test/keyboard` |
| Full suite command | `cd app/remote_control && flutter test` (≈1017 cases as of Phase 14's close) |
| Standing bar | full suite green **and** `flutter analyze` with zero issues; `pubspec.yaml` byte-unchanged |
| Shared harness | `test/shell/summon_test_harness.dart` — `installSummonTestPlatforms()`, `pumpShell()`, `driveView()`, `availableOf()`, `summonSurfaceHeightFor()`, `RecordingService` (with `.reliable` / `.moves`), `RecordingNavigatorObserver` |
| Banned | `pumpAndSettle` before any geometry or motion assertion (navigation settling only) |

### Success Criteria → Test Map

| SC | Behaviour | Test type | Automated command | File |
|---|---|---|---|---|
| **SC1** | Four pads present, swipeable and tappable; chip row + tab bar fully above the IME, never behind it | widget, driven viewport ×5 (A/B/C/D/E) | `flutter test test/shell/summon_keyboard_test.dart -x` | ❌ new |
| **SC1-F5** | Tab bar flush with the surface bottom and pad viewport == `summonPadHeight`, at a gesture-nav inset with **`ime: 0`** (K-P5) | widget, device A | same file | ❌ new |
| **SC1-guard** | `removePadding` still present; no bottom-consuming `SafeArea` and no `viewInsetsOf` read on the surface content chain; failure message names **F5** | source scan | `flutter test test/hidden_ime_mount_guard_test.dart` | ❌ new |
| **SC1-D** | Device-D clamp: pad viewport == 101dp; overflow behaviour per **OQ-1's resolution** | widget, device D | `test/shell/summon_keyboard_test.dart` | ❌ new — **blocked on OQ-1** |
| **SC2** | First keystroke after a summon reaches the wire, on the hub **and** after a route push, including the first summon after app launch | widget, end-to-end through `pumpShell` + `RecordingService.reliable` | same file | ❌ new |
| **SC2-b** | No visible IME re-animation: `viewInsets` is not driven down and back up across a summon on the Type pad; exactly one `requestFocus` per summon | widget | same file | ❌ new |
| **SC3-a** | **No hop, ever:** the pad rendered on the first painted frame of a summon equals the pad rendered 2s later, for all four pads, **even with a deliberately slow prefs fake** | widget, `pump()` once then `pump(2s)` | same file | ❌ new |
| **SC3-b** | **Correct pad after cold launch:** exactly **one** prefs read, occurring **before** the bar tap, and frame one shows the persisted pad | widget + read-counting `PrefsKv` fake | same file | ❌ new |
| **SC3-mut** | Negative control: a post-frame `jumpToPage` implementation turns SC3-a red and leaves the settled assertion green | mutation check (manual, recorded) | — | recorded in SUMMARY |
| **SC4** | Lock Shift → dismiss **through the bar** → `KeyMsg(up)` on the wire within one frame; repeated for **back**, the **handle**, and a **swap** | widget, 4 cases, one body | same file | ❌ new |
| **SC4-interleave** | Raise trackpad → dismiss → raise keyboard → lock → dismiss ⇒ the `up` still reaches the wire (guards K-P3 / §C3) | widget | same file | ❌ new |
| **SC4-grep** | `grep -rn "dismissed()" lib` returns the summon-keyboard file in addition to `keyboard_panel.dart` | source scan | `test/hidden_ime_mount_guard_test.dart` | ❌ new |
| **SC5** | 24 panel cases + 10 screen cases pass with **byte-identical assertions**; `trackpad_screen_test.dart:225-307` green | existing suites, unchanged | `flutter test test/keyboard test/trackpad` | ✅ exists (frozen) |
| **SC5-mut** | Three extraction mutations each turn ≥1 **panel** case red | mutation check (manual, recorded) | — | recorded in SUMMARY |
| **stay-mounted** | `HiddenTextInput` `State` identity across pre-raise → raised → dismissed → re-raised → after a route push; `findsOneWidget` while dismissed paired with `KeyboardTabBar` `findsNothing` | widget | `test/shell/summon_keyboard_test.dart` | ❌ new |
| **stay-mounted-guard** | No `Offstage(` / `Visibility(` in any `lib/` file that constructs `HiddenTextInput(` | source scan, two-stage, non-vacuous | `test/hidden_ime_mount_guard_test.dart` | ❌ new |
| **BAR-03** | The keyboard icon is tappable while a surface is raised even with the hidden field focused; still blocked when a **local** field has focus and nothing is raised (D-15-08) | widget | `test/shell/summon_bar_focus_gate_test.dart` (extend) | ✅ exists — extend |
| **D-15-15** | Depth > 0 ⇒ the bar's keyboard icon blocks; depth 0→1 while raised lowers through the dismiss path (D-15-16) and SAFE-01 fires | widget | `test/shell/summon_keyboard_test.dart` | ❌ new |
| **D-15-19** | A trackpad→keyboard swap landing on Type raises the IME at swap **start**; drive a swap while the inset grows and assert the settled height | widget, no `pumpAndSettle` | `test/shell/summon_motion_test.dart` (extend) | ✅ exists — extend |
| **prefs isolation** | Seeding `keyboard.pad` and `keyboard.panelPad` to `fn` leaves the summon store on `type` | unit | `flutter test test/keyboard/key_pads_store_test.dart` | ✅ exists — extend |

### Sampling rate

- **Per task commit:** `flutter test test/shell test/keyboard test/trackpad` + `flutter analyze`
- **Per wave merge:** `flutter test` (full suite) + `flutter analyze` + `git diff --stat -- pubspec.yaml` must be empty
- **Phase gate:** full suite green, analyze clean, all mutation checks **recorded with which case caught which mutation**, then `/gsd-verify-work` with D-15-18's three hardware questions as the blocking checkpoint

### Wave 0 gaps

- [ ] `test/shell/summon_keyboard_test.dart` — the phase's main suite (SC1–SC4, stay-mounted, D-15-15/16)
- [ ] `test/hidden_ime_mount_guard_test.dart` — the two source scans (Offstage/Visibility ban + F5 guard) plus the `dismissed()`-call-site assertion, in the `gesture_ancestor_guard_test.dart` style **including its non-vacuity assertion**
- [ ] `test/keyboard/keyboard_deck_test.dart` — the extraction's own contract (all four pads mount; `padHeight: null` ⇒ flexible; `padHeight: n` ⇒ exact box; `imeSlot` placement)
- [ ] A read-counting `PrefsKv` fake and a **deliberately slow** `PrefsKv` fake — both belong in `summon_test_harness.dart` beside `FakePrefsKv`, not copied per suite
- [ ] `summonPadHeight` test helper (D-15-10) with unambiguous test-only status
- [ ] Framework install: **not needed**

*No new framework, no new dependency, no config file.*

---

## Security Domain

`security_enforcement: true`, `security_asvs_level: 1`. This phase mounts a **text input** at app scope, which is the only reason it has a security surface at all.

### Applicable ASVS categories

| ASVS category | Applies | Standard control here |
|---|---|---|
| V2 Authentication | **no** | The phase adds no auth path. BAR-03's gate is *adjacent* to auth (it prevents a pairing PIN reaching the PC) and is covered under V5/V8 below. |
| V3 Session Management | no | No session concept changes; the socket and its token are untouched. |
| V4 Access Control | no | No new capability is exposed; the raised keyboard sends the same frames the two shipped keyboards send. |
| V5 Input Validation | **yes** | Every keystroke leaves through `KeyboardInputController` → `ImeDiffProducer` → `ConnectionService.sendReliable`, with codes constrained to `kClientKeyCodes` (`key_rows.dart:180`). **The third mount must construct the same class, never a fork** — 15-CONTEXT states this and it is a security property, not only a tidiness one. |
| V6 Cryptography | no | No crypto. Tokens remain in `SecureKv`; nothing in this phase reads them. |
| V7 Error Handling & Logging | **yes** | **T-13-04 / T-04-03:** the shell logs nothing about focus (`summon_shell.dart:449-454`) and `HiddenTextInput` logs no text (`hidden_text_input.dart:14-15`). Filling slot 3 must not weaken either. |
| V8 Data Protection | **yes** | `ExcludeSemantics` around the hidden field keeps typed content — possibly a pairing PIN — out of the accessibility tree (`hidden_text_input.dart:115`). BAR-03 (`summon_bar.dart:105-112`) keeps the raised keyboard from being summoned while a *local* field holds focus. **D-15-08 narrows that gate**, and the narrowing must be shown not to widen the exposure. |

### Known threat patterns for this change

| Pattern | STRIDE | Mitigation, and where it is asserted |
|---|---|---|
| A pairing PIN typed on the phone is forwarded to the PC | **Information disclosure** | BAR-03 blocks *raising* while a local field has focus. **D-15-08 changes the predicate to `nothing raised && localFieldHasFocus`** — it relaxes the gate only for *dismissing* an already-raised surface. Assert the original property explicitly: with the PIN field focused and nothing raised, the icon is blocked; and with the keyboard raised, focusing a local field does **not** silently start routing that field's text to the PC (the hidden field loses focus, so `ImeDiffProducer` receives nothing). `test/shell/summon_bar_focus_gate_test.dart` is the existing home. |
| The hidden field's identity escape is never wired, disabling the keyboard's own dismiss | **Denial of service (self-inflicted)** | `SummonShellController.hiddenImeNode` is declared at `summon_scope.dart:104` and **never assigned anywhere in `lib/` today** — verified. Phase 15 assigning it is what makes `localTextFieldHasFocus`'s `identical` clause (`summon_bar.dart:108`) real. Assert the assignment directly, not only its downstream effect. |
| Typed text reaching the semantics tree or a log | **Information disclosure** | `ExcludeSemantics` + no logging, both already in `HiddenTextInput`. Add a case asserting the shell's slot 3 carries **no** `Semantics` label of its own (T-13-04), mirroring the existing hidden-field semantics cases. |
| A modifier left physically held on the PC after the surface is gone | **Tampering (on the host machine)** | SAFE-01, §R4. The interleaved trackpad→keyboard case (K-P3) is the one that catches the realistic regression. |
| Pre-existing: two live `KeyboardInputController`s via `BubbleScaffold._openFullTrackpad` | Tampering | **Out of scope, logged with evidence** in 15-CONTEXT `<deferred>`; the reaching code is deleted by Phase 16 (RET-01). Phase 15 must not be planned as if it closes this. |

**No new attack surface is introduced** beyond mounting the existing hidden field at a wider scope — and that widening is precisely what BAR-03's already-shipped gate and its identity escape were built for in Phase 13.

---

## Sources

### Primary (HIGH confidence — read from the pinned SDK on disk or from the working tree this session)

- `C:/dev/flutter/packages/flutter/lib/src/widgets/page_view.dart:130, 258-270, 342, 425-447, 466-500` — `initialPage` finality, `_PagePosition` construction, `saveScrollOffset`/`restoreScrollOffset`, `applyViewportDimension`, `jumpToPage`/`animateToPage` guards
- `C:/dev/flutter/packages/flutter/lib/src/widgets/page_storage.dart:41-46, 71-91, 97-113, 131-132` — the `PageStorageKey` identifier requirement and the silent-drop behaviour
- `C:/dev/flutter/packages/flutter/lib/src/widgets/scroll_position.dart:195-226, 1050-1058` — `keepScrollOffset` → `restoreScrollOffset()` in the constructor
- `C:/dev/flutter/packages/flutter/lib/src/widgets/media_query.dart:478-496` + `MediaQueryData.removePadding` body — `viewInsets` semantics and the exact `removePadding` transform
- `C:/dev/flutter/packages/flutter/lib/src/widgets/app.dart:1721-1734, 1815-1856` — `MaterialApp.builder`'s output is a **descendant** of `Localizations`, so a `TextField` at shell scope satisfies `debugCheckHasMaterialLocalizations`
- `C:/dev/flutter/packages/flutter/lib/src/material/tooltip.dart:403, 420, 539-540` and `.../widgets/raw_tooltip.dart` (`RawTooltipState.build`) — `TooltipVisibility` short-circuit and `assert(debugCheckHasOverlay(context))`
- `C:/dev/flutter/packages/flutter/lib/src/material/text_field.dart:1531-1532` — `debugCheckHasMaterial` + `debugCheckHasMaterialLocalizations`
- Working tree, `app/remote_control/`: `lib/shell/{summon_shell,summon_surface,summon_scope,summon_bar,summon_geometry}.dart`; `lib/keyboard/{keyboard_screen,keyboard_panel,key_pads,key_rows,keyboard_input_controller,hidden_text_input,modifier_chip}.dart`; `lib/trackpad/summon_trackpad.dart`; `lib/settings/haptics.dart`; `lib/main.dart`; `lib/store/device_store.dart`; `test/shell/summon_test_harness.dart`; `test/gesture_ancestor_guard_test.dart`; `test/keyboard/{keyboard_panel,keyboard_screen,key_pads_store}_test.dart`; `test/trackpad/trackpad_screen_test.dart`; `test/shell/summon_shell_test.dart`
- **A probe test written, run and deleted this session** — the 11-pixel overflow measurement in §R8

### Secondary (MEDIUM confidence)

- `.planning/phases/13-summon-shell-bar/13-RESEARCH.md` §6 (the inset formula, five devices, F1–F5) and §7 (the animation shape) — inherited, spot-checked against the shipped code this session
- `.planning/phases/13-summon-shell-bar/13-UI-SPEC.md` § "The content box Phases 14 and 15 inherit" — the 383/263 table, confirmed arithmetically
- `.planning/STATE.md` `last_activity_desc` — 14-01's `RawTooltip`/`Overlay` incident and 14-02's single-slot-seam note; corroborating, not primary
- [flutter/flutter#95374](https://github.com/flutter/flutter/issues/95374) — `viewInsets.bottom == 0` with a focused field and a dismissed keyboard

### Tertiary (LOW confidence — flagged, not relied on)

- [flutter/flutter#174790](https://github.com/flutter/flutter/issues/174790), [#146726](https://github.com/flutter/flutter/issues/146726), [#64859](https://github.com/flutter/flutter/issues/64859) — Android `viewInsets` staleness / edge-to-edge / targetSdk 35 reports. **Not used** for any claim in this document; recorded only so a future reader knows the neighbourhood has known Android-specific noise. If a real device shows the surface at the wrong height mid-IME-animation, start here.

---

## Metadata

**Confidence breakdown:**

| Area | Level | Reason |
|---|---|---|
| Standard stack | **HIGH** | Zero new dependencies; every version read from `pubspec.yaml` and `flutter --version` this session |
| Inset arithmetic (§R1) | **HIGH** | Formula read from the shipped source; all five device rows recomputed; `removePadding` semantics read from the SDK; two of the five rows cross-check against numbers already recorded in-tree |
| `PageView` restore (§R2) | **HIGH** | Four independent SDK line citations plus a repo-wide grep proving the alternative path is unwired |
| The cold-start hoist (§R3) | **HIGH** on the mechanism (the idiom is in-tree and cited), **MEDIUM** on the guarantee — the hoist narrows the race to `[app start → first tap]` rather than eliminating it, which §R3.3 states plainly rather than papering over |
| SAFE-01 / the seam (§R4) | **HIGH** | The `dismissed()` grep re-run; the single-writer collision derived from three cited line ranges and corroborated by 14-02's own SUMMARY |
| Stay-mounted (§R5) | **HIGH** on the constraint (read from `summon_shell.dart:309-313, 483-539`), **MEDIUM** on the recommended container shape (A1) |
| Deck extraction (§R6) | **HIGH** | Diff read line by line across both files; test-case counts re-counted |
| The 101dp overflow (§R8) | **HIGH** | **Measured**, with the arithmetic that predicts the measurement exactly |
| Pitfalls | **HIGH** | Each has either an SDK assert citation or an in-tree precedent that already hit it |

**Research date:** 2026-08-25
**Valid until:** ~2026-09-25 (30 days). Every framework claim is pinned to Flutter 3.44.5 on disk; re-verify §R2 and K-P1 if the SDK is upgraded, since both rest on framework internals rather than on public API contracts.
