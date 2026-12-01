---
quick_id: 261201-mue
phase: quick-261201-mue
plan: 01
type: execute
wave: 1
depends_on: []
autonomous: true
files_modified:
  - app/remote_control/lib/theme/tokens.dart
  - app/remote_control/test/theme_tokens_guard_test.dart
  - app/remote_control/test/connection_header_test.dart
  - app/remote_control/test/shortcuts/shortcuts_screen_test.dart
  - app/remote_control/lib/keyboard/key_pads.dart
  - app/remote_control/lib/trackpad/dot_grid.dart
  - app/remote_control/lib/widgets/connection_header.dart
  - app/remote_control/test/trackpad/dot_grid_test.dart
  - .planning/PROJECT.md
  - CLAUDE.md
  - .planning/phases/15-raised-keyboard/15-UI-SPEC.md
requirements: [UI-02] # quick task; amends the archived v1.0 UI-02 theme requirement (milestone doc NOT edited)

estimate:
  tokens: 65000
  raw_tokens: 65000
  tasks: 3
  confidence: low

must_haves:
  truths:
    - "OD-2: every grey token (kBg, kSurface, kHairline, kText, kMuted) is a true neutral (R = G = B) at its previous tone, and kMuted (#919191) reaches WCAG AA (>= 4.5:1) on kBg, kSurface and every surfaceContainer step. A test asserts this; it is not merely claimed."
    - "OD-3: buildAppTheme() hands Material a hand-written ColorScheme. No colour is generated: the only chromatic roles are primary (kAccent), the error pair and inversePrimary, and surfaceTint is transparent so raised M3 surfaces are not tinted blue."
    - "OD-1: kAccent stays #4C8DFF and kError stays #FF6B6B, byte for byte."
    - "The reversal cannot regress silently: test/theme_tokens_guard_test.dart fails if any retired palette literal returns in non-comment code under lib/, if a seeded scheme is called anywhere under lib/, or if a grey regains chroma or kMuted drops below AA."
    - "Every commit is green: flutter analyze matches the orchestrator's pre-change baseline count, and flutter test has the baseline's failures and skips, with passed = baseline + the new guard cases."
    - "OD-4: a future planner reading PROJECT.md Key Decisions, CLAUDE.md, the Phase 15 UI-SPEC or the tokens.dart header learns that D-12's palette clause was reversed on purpose and must not be restored."
  artifacts:
    - path: app/remote_control/lib/theme/tokens.dart
      provides: "Seven public tokens (names unchanged, greys neutral), private scheme-step consts, and buildAppTheme() with a hand-written const ColorScheme"
    - path: app/remote_control/test/theme_tokens_guard_test.dart
      provides: "Locked-literal guard (new values), retired-literal guard, no-seeded-scheme guard, palette invariants (neutral, AA, transparent tint, token-bound roles)"
    - path: .planning/PROJECT.md
      provides: "Key Decisions row recording the D-12 palette reversal, with an explicit do-not-restore instruction"
  key_links:
    - from: app/remote_control/lib/main.dart
      to: app/remote_control/lib/theme/tokens.dart
      via: "theme: buildAppTheme() (main.dart:117). Every stock widget (AlertDialog, SnackBar, TextField, Switch, FilledButton, TextButton, bottom sheets, spinners) reads its colours from this scheme"
      pattern: "buildAppTheme\\(\\)"
    - from: app/remote_control/test/theme_tokens_guard_test.dart
      to: app/remote_control/lib/
      via: "One comment-skipping recursive scan of lib/**/*.dart, shared by the locked, retired and seeded-scheme checks"
      pattern: "kRetiredPaletteLiterals"
---

# Neutral greys and a hand-written Material scheme (reverses D-12's palette clause)

The owner uses the app daily and says it "feels so AI generated. Purple bluish everything." The orchestrator measured why (material_color_utilities 0.13.0 HCT, WCAG 2.x):

- Every grey carries the accent's blue: the five grey tokens sit at HCT hue 234-266 with chroma 4-13. kMuted is byte-identical to Tailwind gray-500.
- `buildAppTheme()` seeds the scheme from kAccent, so Material **generates** every stock widget colour: periwinkle primary, a lavender-pink tertiary (the only real purple in the app), blue-tinted surfaces, and `surfaceTint` defaulting to primary.
- kMuted fails WCAG AA for text today: 3.96:1 on kBg, 3.67:1 on kSurface.
- kAccent #4C8DFF is HCT hue 266. That is the same hue as Google blue and Tailwind blue-500, so it is a normal blue, not violet. Any earlier claim that it is violet is wrong.

**Locked owner decisions (used verbatim; tagged for traceability):**
- **OD-1**: keep kAccent #4C8DFF ("Keep the blue"). kError #FF6B6B unchanged.
- **OD-2**: greys become true neutral (HCT chroma ~ 0) at today's tones. The one exception is kMuted, lifted from tone 48 to 60 so it passes AA on every surface.
- **OD-3**: replace the seeded scheme with a hand-written `ColorScheme` so no colour is generated.
- **OD-4**: record the reversal of D-12 so future planners do not restore the old palette.

D-12 (Phase 7) did two things: it consolidated the palette into `tokens.dart`, and it locked the hex values as "lifted verbatim, do not redesign". **The consolidation stands. Only the palette clause is reversed.**

## Verified against the tree before planning

- The old greys appear as Dart literals only at `tokens.dart:19-31`, `key_pads.dart:51`, `dot_grid.dart:42` and `connection_header.dart:34`. A seeded scheme is called only at `tokens.dart:48`.
- The brief missed one test pin: **`test/trackpad/dot_grid_test.dart:97` asserts `kTrackpadHintColor == Color(0xFF4A505C)`**. It changes in Task 2, the same commit as the hint literal.
- No new value (`0xFF0F0F0F`, `0xFF181818`, `0xFF2D2D2D`, `0xFFE8E8E8`, `0xFF919191`, `0xFF505050`, nor any private scheme step) appears anywhere in lib/ or test/ today. So the updated locked-literal guard cannot collide with an existing literal.
- No test reads a theme-derived colour (`Theme.of`, `colorScheme`, `thumbColor` and the like). `predictive_back_baseline_test.dart` mentions `buildAppTheme()` only in a comment, about `pageTransitionsTheme`, which this plan does not touch.
- In the Flutter 3.44.5 SDK (`material/color_scheme.dart`), unset container roles and `surfaceTint` fall back to `primary`. That is why every role must be set. The twelve `*Fixed` / `*FixedDim` / `on*Fixed*` roles fall back to primary/onPrimary/secondary/onSecondary/tertiary/onTertiary, which are all hand-written values. **Leave them unset**: nothing is generated through them.
- The brief's contrast figures were recomputed independently. They all agree within rounding: kMuted on kBg is ~6.1:1, and the tightest pair is kMuted on surfaceContainerHighest at 4.55:1.

## Source coverage audit

| Source | Item | Covered by |
|---|---|---|
| GOAL | Neutral palette and generated-colour-free theme | Task 1 |
| REQ | UI-02 (dark minimal theme, blue accent) | Tasks 1 and 3 |
| CONTEXT | OD-1 keep accent / error | Task 1 (values) + Task 2 (`scheme.primary == kAccent`, `error == kError` asserted) |
| CONTEXT | OD-2 neutral greys, kMuted to AA | Task 1 (values) + Task 2 (invariants) |
| CONTEXT | OD-3 hand-written scheme, every role, transparent tint | Task 1 + Task 2 (no-seeded-scheme guard, tint check) |
| CONTEXT | OD-4 record the reversal | Task 1 (tokens.dart header) + Task 3 (PROJECT.md, CLAUDE.md, 15-UI-SPEC note) |
| Brief | Stray literals (hint x2, chip fill) | Task 2 |
| Brief | Tests that pin old values | Task 1 (guard list, connection_header, shortcuts) + Task 2 (dot_grid_test) |
| Brief | Guard hardening | Task 2 |
| Excluded | PC tray palette (`server/server-windows/src/shell/style.rs`), Rust, protocol/, extension/, installer/, `.planning/milestones/**`, Phase 14 docs, hint-text tone | Out of scope per brief; recorded in SUMMARY |

<objective>
Replace the blue-tinted greys with true neutrals at the same tones, lift kMuted to WCAG AA (OD-2), keep the #4C8DFF accent and the error colour (OD-1), and replace the seeded scheme with a hand-written ColorScheme in which every role is explicit and surfaceTint is transparent (OD-3). Then harden the palette guard so the reversal sticks, and record the reversal of D-12 wherever a future planner would look (OD-4).

Purpose: the owner's daily-use verdict. The blue cast on every neutral, and the generated periwinkle and lavender, are what read as "AI generated". The kMuted contrast failure is a real accessibility defect.
Output: three green commits. (1) Palette + scheme + the tests that pin old values. (2) Hardened guard + the stray literals it catches. (3) Decision records.
</objective>

<execution_context>
@~/.claude/gsd-core/workflows/execute-plan.md
@~/.claude/gsd-core/templates/summary.md
</execution_context>

<context>
@.planning/STATE.md
@.planning/PROJECT.md
@app/remote_control/lib/theme/tokens.dart
@app/remote_control/test/theme_tokens_guard_test.dart
</context>

<tasks>

<task type="tracer">
  <name>Task 1 (tracer): neutral tokens + hand-written ColorScheme, with the tests that pin old values, in one green commit</name>
  <files>app/remote_control/lib/theme/tokens.dart, app/remote_control/test/theme_tokens_guard_test.dart, app/remote_control/test/connection_header_test.dart, app/remote_control/test/shortcuts/shortcuts_screen_test.dart</files>
  <read_first>app/remote_control/lib/theme/tokens.dart (all 67 lines), app/remote_control/test/theme_tokens_guard_test.dart:16-27, app/remote_control/test/connection_header_test.dart:1-27, app/remote_control/test/shortcuts/shortcuts_screen_test.dart:338-343</read_first>
  <action>
This is the end-to-end slice. The token values flow through buildAppTheme() (main.dart:117) into every screen and every stock Material widget. The full suite proves the whole app still renders.

1. In `app/remote_control/lib/theme/tokens.dart`, set the seven public tokens. Keep the names unchanged and keep exactly seven public consts (OD-1, OD-2):
   - kBg = Color(0xFF0F0F0F)
   - kSurface = Color(0xFF181818)
   - kHairline = Color(0xFF2D2D2D)
   - kText = Color(0xFFE8E8E8)
   - kMuted = Color(0xFF919191)
   - kAccent stays Color(0xFF4C8DFF)
   - kError stays Color(0xFFFF6B6B)

   Rewrite each token's `///` doc comment to its new hex. kMuted's comment should say it was lifted to tone 60 so it passes AA on every surface (~6.1:1 on kBg, 4.55:1 on the highest container).

2. Add PRIVATE (underscore) consts in tokens.dart for the non-token scheme steps, so the public API stays at seven:
   - 0xFF474747: the container grey, used for primary, secondary and tertiary containers
   - 0xFFC6C6C6: the secondary/tertiary grey
   - 0xFF512928: errorContainer
   - 0xFF1B1B1B: surfaceContainer
   - 0xFF1F1F1F: surfaceContainerHigh
   - 0xFF2A2A2A: surfaceContainerHighest and surfaceBright
   - 0xFF005AC3: inversePrimary

   Choose names in the file's `_k...` style. Each gets a one-line `///` saying which role uses it.

3. Replace the seeded scheme in buildAppTheme() with the unnamed `const ColorScheme(...)` constructor, inline as the `colorScheme:` argument (OD-3). Set every one of these roles explicitly. Unset container roles and surfaceTint fall back to primary, which would bring the blue back:
   - brightness: Brightness.dark
   - primary: kAccent; onPrimary: kBg; primaryContainer: 0xFF474747; onPrimaryContainer: kText
   - secondary: 0xFFC6C6C6; onSecondary: kBg; secondaryContainer: 0xFF474747; onSecondaryContainer: kText
   - tertiary: 0xFFC6C6C6; onTertiary: kBg; tertiaryContainer: 0xFF474747; onTertiaryContainer: kText
   - error: kError; onError: kBg; errorContainer: 0xFF512928; onErrorContainer: kText
   - surface: kBg; onSurface: kText; onSurfaceVariant: kMuted
   - surfaceDim: kBg; surfaceBright: 0xFF2A2A2A
   - surfaceContainerLowest: kBg; surfaceContainerLow: kSurface; surfaceContainer: 0xFF1B1B1B; surfaceContainerHigh: 0xFF1F1F1F; surfaceContainerHighest: 0xFF2A2A2A
   - outline: kMuted; outlineVariant: kHairline; shadow: 0xFF000000; scrim: 0xFF000000
   - inverseSurface: kText; onInverseSurface: kBg; inversePrimary: 0xFF005AC3
   - surfaceTint: Color(0x00000000), i.e. transparent

   Every raw hex above is a private const from step 2 (black and transparent may be written inline or via Colors.black / Colors.transparent).

   Constraints:
   - Do NOT pass the deprecated `background`, `onBackground` or `surfaceVariant` parameters.
   - Leave the twelve *Fixed roles unset. Their SDK getters fall back to the hand-written primary/secondary/tertiary pairs, so nothing is generated.
   - Keep `brightness: Brightness.dark`, `scaffoldBackgroundColor: kBg` and the whole 09-09 `iconTheme` block (comment included) exactly as they are.

4. Rewrite the tokens.dart library doc comment (lines 1-13) and the buildAppTheme() doc comment (lines 39-43). Write the current truth, not the D-12 "lifted verbatim / do not redesign" narrative:
   - This file is the single source of truth (UI-02). The D-12 consolidation (07-10) stands.
   - Quick 261201-mue (2026-12-01) reversed D-12's palette clause on the owner's daily-use verdict:
     - The greys were blue-tinted (HCT hue 234-266).
     - The seeded scheme generated periwinkle, lavender and blue-tinted surfaces.
     - The old muted grey failed WCAG AA.
     - The greys are now R = G = B. The scheme is written by hand with a transparent surfaceTint, and the #4C8DFF accent was kept by owner choice.
   - An explicit do-not-restore note: do not reintroduce tinted greys or a seeded scheme. test/theme_tokens_guard_test.dart enforces this, and PROJECT.md Key Decisions is the canonical record.

   Keep every such mention inside `///` or `//` lines. The guard skips comment lines, but NOT trailing comments after code on the same line.

5. Update the tests that pin the old values, in this same commit, so the commit stays green:
   - In test/theme_tokens_guard_test.dart, change the `kLockedPaletteLiterals` entries for kBg, kSurface, kHairline, kText and kMuted to the five new 0xFF... values. Keep the kAccent and kError entries. Update the example literal in the header comment (line 5) to the new kBg value. Do NOT restructure this file yet; that is Task 2.
   - In test/connection_header_test.dart, change `_disconnectedColor` (line 26) to Color(0xFF919191) and the doc comment on line 6 to `#919191`. `_connectedColor` stays 0xFF4C8DFF, and `_reconnectingColor` stays 0xFFE8A33D.
   - In test/shortcuts/shortcuts_screen_test.dart, change line 342's expectation to Color(0xFF919191).

6. Run `flutter analyze` and the full `flutter test` from app/remote_control. Read the final tally line of the test output: + passed, ~ skipped, - failed. Analyzer issues must equal the orchestrator's baseline; the standing bar is "No issues found!".

   Avoid deprecated Color APIs: `.value`, `.red`, `.green`, `.blue`, `.opacity`, `withOpacity`. Flutter 3.44 reports them as info, and they would raise the count.

   If a test fails, find why before changing it. A stock-widget colour can legitimately differ now; a token value cannot.

7. Commit message: `fix(quick-261201-mue): neutral greys + hand-written ColorScheme (reverses D-12 palette)`.
  </action>
  <verify>
    <automated>cd app/remote_control && grep -q "Color(0xFF919191)" lib/theme/tokens.dart && grep -q "Color(0xFF0F0F0F)" lib/theme/tokens.dart && grep -q "Color(0xFF4C8DFF)" lib/theme/tokens.dart && grep -v '^\s*//' lib/theme/tokens.dart | grep -q "ColorScheme(" && grep -v '^\s*//' lib/theme/tokens.dart | grep -q "surfaceTint" && flutter analyze && flutter test test/theme_tokens_guard_test.dart test/connection_header_test.dart test/shortcuts/shortcuts_screen_test.dart</automated>
    <human-check>Owner, on device (release build), at end of task, not blocking: backgrounds, cards and borders read as neutral charcoal with no blue or purple cast. Muted labels (gated buttons, the disconnected chip, the unselected keyboard tabs) read lighter than before. The power-confirm and settings AlertDialogs have a neutral grey background. The pairing-PIN and device-list TextFields show a #4C8DFF cursor and focus line, not periwinkle. The Clipboard and Settings Switches look right. The Apps and Clipboard SnackBars are light grey with dark text. FilledButtons are blue with a dark label. Bottom sheets are neutral.</human-check>
  </verify>
  <done>
- The seven public tokens hold the new values, and kAccent and kError are byte-unchanged.
- buildAppTheme() builds a const hand-written ColorScheme with every listed role set and surfaceTint transparent, plus the unchanged scaffold and iconTheme.
- The tokens.dart header records the reversal and the do-not-restore note.
- The three pinning tests expect the new values.
- `flutter analyze` equals baseline, and the full `flutter test` has 0 failures beyond baseline.
- One commit.
  </done>
</task>

<task type="auto" tdd="true">
  <name>Task 2: harden the guard (retired literals, no seeded scheme, palette invariants), red first, then neutralise the stray literals it catches</name>
  <files>app/remote_control/test/theme_tokens_guard_test.dart, app/remote_control/lib/keyboard/key_pads.dart, app/remote_control/lib/trackpad/dot_grid.dart, app/remote_control/lib/widgets/connection_header.dart, app/remote_control/test/trackpad/dot_grid_test.dart</files>
  <read_first>app/remote_control/test/theme_tokens_guard_test.dart (whole file, as left by Task 1), app/remote_control/lib/keyboard/key_pads.dart:44-51, app/remote_control/lib/trackpad/dot_grid.dart:1-62, app/remote_control/lib/widgets/connection_header.dart:26-48 and :174-178, app/remote_control/test/trackpad/dot_grid_test.dart:91-98</read_first>
  <behavior>
    - The retired-literal scan finds none of the seven retired literals in any non-comment line of any lib/**/*.dart file, tokens.dart included.
    - The seeded-scheme scan finds the token `fromSeed` in no non-comment line under lib/.
    - kBg, kSurface, kHairline, kText and kMuted each have r == g == b.
    - These roles of buildAppTheme().colorScheme each have r == g == b: surface, surfaceDim, surfaceBright, all five surfaceContainer steps, onSurface, onSurfaceVariant, outline, outlineVariant, inverseSurface, onInverseSurface, the secondary, tertiary and primaryContainer families (including their on- roles), onPrimary, onError, onErrorContainer, shadow and scrim.
    - scheme.surfaceTint has alpha 0.
    - Token-bound roles: scheme.primary == kAccent, error == kError, surface == kBg, surfaceContainerLow == kSurface, onSurface == kText, onSurfaceVariant == kMuted, outlineVariant == kHairline.
    - WCAG contrast is at least 4.5 for:
      - kMuted on kBg, kSurface, surfaceContainer, surfaceContainerHigh and surfaceContainerHighest
      - kText on kBg
      - onPrimary on primary
      - onError on error
    - The existing locked-literal test still passes, now against the new values.
  </behavior>
  <action>
RED first:

1. Restructure test/theme_tokens_guard_test.dart around ONE shared scan. Reuse the existing loop rather than writing a second scanner. Extract it into a private helper that takes a needle list and an optional path-exemption predicate, and returns `path:line contains needle` offenders. It keeps the current behaviour exactly:
   - `Directory('lib')` recursive
   - `.dart` filter
   - backslash-to-slash normalisation
   - skip a line when its trimmed text starts with `//`

2. Use that one helper in three tests:
   - **(a)** The existing locked-literal test, unchanged in meaning, exempting lib/theme/tokens.dart.
   - **(b)** A new retired-literal test over a new `kRetiredPaletteLiterals` list, with NO exemption (tokens.dart is scanned too). The list has seven entries, each commented with what it was:
     - '0xFF0E0F12' (old kBg)
     - '0xFF16181D' (old kSurface)
     - '0xFF2A2D34' (old kHairline)
     - '0xFFE6E8EB' (old kText)
     - '0xFF6B7280' (old kMuted, Tailwind gray-500)
     - '0xFF4A505C' (old keyboard and trackpad hint)
     - '0xCC0E0F12' (old chip fill)
   - **(c)** A new no-seeded-scheme test over the needle 'fromSeed', with NO exemption. It covers all of lib/, which includes tokens.dart, the brief's minimum.

3. Rewrite the file's header comment to describe all the guards:
   - the D-12 consolidation guard
   - the quick 261201-mue reversal guards, and why they exist (so a future change cannot restore the tinted palette or the generated scheme)

4. Add a `group('palette invariants (quick 261201-mue)')` implementing the behavior list above. Build the scheme with `buildAppTheme().colorScheme`, imported from `package:remote_control/theme/tokens.dart`.
   - Neutrality: compare the `.r`, `.g` and `.b` getters (or `toARGB32()` byte shifts). Do NOT use the deprecated `.red`, `.green`, `.blue`, `.value` or `.opacity`, which analyze as info.
   - Contrast: use Color.computeLuminance() with the WCAG ratio (lighter + 0.05) / (darker + 0.05).
   - Every failure reason names the role or token and the measured ratio.
   - Add `package:flutter/material.dart` only if the analyzer needs it, and drop it if it reports unnecessary_import.

5. Run `flutter test test/theme_tokens_guard_test.dart`. It MUST fail, and the retired-literal test must report exactly three offenders:
   - lib/keyboard/key_pads.dart:51
   - lib/trackpad/dot_grid.dart:42
   - lib/widgets/connection_header.dart:34

   The doc comment at dot_grid.dart:22 quotes the hint literal but must NOT be reported; that proves the comment skip still works. Copy the red output into the SUMMARY.

GREEN:

6. Neutralise the stray literals, keeping each one local, as quick 07-10 decided:
   - key_pads.dart:51 `_kKeyboardHintColor` becomes Color(0xFF505050). Update its doc comment (line 47) to say the prototype's `#4a505c` was neutralised to `#505050` at the same tone by quick 261201-mue.
   - dot_grid.dart:42 `kTrackpadHintColor` becomes Color(0xFF505050). Update the library doc comment where it quotes the old background (line 4), the old hint (lines 12-13 and 21-24) and the old background literal (line 24). Also update the inline comment on line 60 and the const's own doc on lines 40-41.
   - connection_header.dart:34 `_chipFill` becomes Color(0xCC0F0F0F), which is kBg at 80% alpha and must track kBg. Update the comment hexes in this same file to the new values: disconnected `#919191` (line 46), and the drop strip's surface and hairline (line 176).
   - Leave `_reconnectingColor` 0xFFE8A33D unchanged (semantic amber, 8.89:1 on the new kBg).
   - test/trackpad/dot_grid_test.dart:97 expects Color(0xFF505050), with a short comment that the hint was neutralised by quick 261201-mue.

7. Do NOT change the hint tone. Both hints paint real text at ~2.4:1 (key_pads.dart:446, trackpad_core.dart:323) and already failed at 2.37:1 before this change. That faint look is deliberate and out of scope; record it in the SUMMARY.

8. Do NOT touch the two 0x66000000 scrims or the Chrome tab-group colours in browser_screen.dart.

9. Re-run the guard file (all green), then `flutter analyze` and the full `flutter test`.

10. MUTATION-CHECK the new cases. Do not trust them green, and do NOT commit any mutation:
    - (i) temporarily set kMuted back to its retired literal: the retired-literal, AA and neutrality cases must go red.
    - (ii) temporarily delete the surfaceTint argument: the tint case must go red.
    - (iii) temporarily reinstate a seeded scheme in buildAppTheme(): the no-seeded-scheme case must go red.

    Restore after each one, and confirm with `git diff --stat` that only the intended edits remain. Record each mutation and its result in the SUMMARY.

11. Commit message: `test(quick-261201-mue): guard retired palette + seeded scheme; neutralise hint and chip literals`.
  </action>
  <verify>
    <automated>cd app/remote_control && grep -q "kRetiredPaletteLiterals" test/theme_tokens_guard_test.dart && grep -q "Color(0xFF505050)" lib/keyboard/key_pads.dart && grep -q "Color(0xFF505050)" lib/trackpad/dot_grid.dart && grep -q "Color(0xCC0F0F0F)" lib/widgets/connection_header.dart && flutter test test/theme_tokens_guard_test.dart test/trackpad/dot_grid_test.dart test/connection_header_test.dart && flutter analyze</automated>
  </verify>
  <done>
- The guard file holds one shared comment-skipping scan, used by the locked, retired and seeded-scheme checks, plus the invariants group.
- The red run showed exactly the three stray-literal offenders.
- All three mutations went red and were reverted.
- The two hints and the chip fill are neutral.
- dot_grid_test pins the new hint.
- `flutter analyze` equals baseline, and the full `flutter test` has 0 failures beyond baseline; passed rose by exactly the number of new test cases.
- One commit.
  </done>
</task>

<task type="auto">
  <name>Task 3: record the D-12 palette reversal in PROJECT.md, CLAUDE.md and the Phase 15 UI-SPEC</name>
  <files>.planning/PROJECT.md, CLAUDE.md, .planning/phases/15-raised-keyboard/15-UI-SPEC.md</files>
  <read_first>.planning/PROJECT.md:88-112 (Constraints + Key Decisions), CLAUDE.md:17, .planning/phases/15-raised-keyboard/15-UI-SPEC.md:123-140, .planning/notes/summon-bar-trackpad-keyboard.md:61-70 (the precedent for recording a deliberate reversal)</read_first>
  <action>
This follows the project's precedent for deliberate reversals (D-10 and D8-06 in notes/summon-bar-trackpad-keyboard.md and the "Summon bar replaces the bubble" Key Decisions row). Record this one the same way, so that no later planner "restores" the old palette (OD-4). Use Edit with scoped replacements only, never a whole-file Write.

1. **.planning/PROJECT.md, Constraints, UI line (line 94).**
   - Change the parenthetical to name the neutral background `#0F0F0F` and the `#4C8DFF` blue accent.
   - Keep the existing D8-06 "Amended" sentence word for word.
   - Append a second amendment: in quick 261201-mue (2026-12-01) the mockup palette's blue-tinted greys and the seeded ColorScheme were retired for true-neutral greys and a hand-written scheme, the accent was kept, `app/remote_control/lib/theme/tokens.dart` is the source of truth, and the reader should see Key Decisions.

2. **.planning/PROJECT.md, Key Decisions.** Append ONE new row at the end of the table. It is a single physical line with no pipe characters inside cells.
   - **Decision cell:** "Neutral greys + hand-written Material scheme (quick 261201-mue, 2026-12-01)".
   - **Rationale cell** must state:
     - It reverses D-12's palette clause, not its consolidation into tokens.dart.
     - The owner's verdict, quoted: "feels so AI generated. Purple bluish everything".
     - The measurements:
       - every grey carried the accent's hue (HCT 234-266, chroma 4-13), and the old muted grey was Tailwind gray-500 byte for byte
       - ColorScheme.fromSeed generated every stock widget colour (periwinkle primary, a lavender-pink tertiary, blue-tinted surfaces, surfaceTint = primary)
       - the old muted grey failed WCAG AA at 3.96:1
     - What changed: greys are now R = G = B at the same tones, kMuted was lifted to #919191 (>= 4.5:1 on every surface), the scheme is hand-written with a transparent surfaceTint, and the #4C8DFF accent was kept by owner choice.
     - The instruction verbatim: "A planner must not restore the tinted greys or ColorScheme.fromSeed — test/theme_tokens_guard_test.dart fails if either returns".
   - **Outcome cell:** "— Pending (owner to judge on device)".

3. **.planning/PROJECT.md, the existing "Dark minimal visual style" row (line 106).** Amend only its Outcome cell. Keep "✓ Good — survived a full prototype-matching pass in Phase 9 with zero palette changes", then add that the style holds but its palette did not: superseded by the neutral-greys row (quick 261201-mue).

4. **CLAUDE.md (repo root), line 17, the UI constraint in the GSD-generated Project section.** Replace only the background hex in the parenthetical with `#0F0F0F`, so it reads "(#0F0F0F, blue accent)". Change nothing else in the file.

5. **.planning/phases/15-raised-keyboard/15-UI-SPEC.md.** Insert a short blockquote note directly above the colour table, between the "**Zero palette changes...**" paragraph (line 127-128) and the `| Role | Value | Token |` header. The note says:
   - Superseded hex values (quick 261201-mue, 2026-12-01): the hexes in this section predate the neutral palette.
   - The tokens are unchanged by NAME, so consume them by name (kBg, kSurface, kHairline, kText, kMuted, kAccent, kError) and never by hex.
   - `app/remote_control/lib/theme/tokens.dart` is the source of truth.
   - Current values: kBg #0F0F0F, kSurface #181818, kHairline #2D2D2D, kText #E8E8E8, kMuted #919191; kAccent and kError unchanged.

   Do not edit the table, the "Fixed non-accent" paragraph, or anything else in the approved spec.

6. Do NOT edit `.planning/milestones/**` (including the archived v1.0 UI-02 requirement and 07-CONTEXT's D-12) or any Phase 14 document. The Key Decisions row is the canonical record.

7. Commit message: `docs(quick-261201-mue): record the D-12 palette reversal`.
  </action>
  <verify>
    <automated>grep -q "261201-mue" .planning/PROJECT.md && grep -q "must not restore" .planning/PROJECT.md && grep -q "Pending (owner to judge on device)" .planning/PROJECT.md && grep -q "#0F0F0F" CLAUDE.md && ! grep -q "#0E0F12" CLAUDE.md && grep -q "261201-mue" .planning/phases/15-raised-keyboard/15-UI-SPEC.md && git diff --quiet HEAD -- .planning/milestones .planning/phases/14-raised-trackpad</automated>
  </verify>
  <done>
- PROJECT.md has the amended UI constraint, the new Key Decisions row (with the do-not-restore instruction and Pending outcome) and the amended "Dark minimal visual style" outcome.
- CLAUDE.md quotes #0F0F0F.
- 15-UI-SPEC has the superseded note above its colour table and is otherwise byte-unchanged.
- No milestone archive or Phase 14 file is touched.
- One commit.
  </done>
</task>

</tasks>

<threat_model>
## Trust Boundaries

| Boundary | Description |
|----------|-------------|
| none crossed | This plan changes only compile-time presentation constants, a test and docs. It adds no input handling, network, storage, auth or dependency, and no wire or protocol change. |

## STRIDE Threat Register

| Threat ID | Category | Component | Severity | Disposition | Mitigation Plan |
|-----------|----------|-----------|----------|-------------|-----------------|
| T-mue-01 | Spoofing (state misread) | ConnectionHeaderChip + gated controls | low | mitigate | Connected (kAccent blue), reconnecting (amber 0xFFE8A33D) and disconnected (kMuted grey) remain three distinct hues. kMuted now passes AA, so gated and disconnected text is legible. The Task 2 invariants pin AA, and connection_header_test pins the three state colours. |
| T-mue-02 | Tampering (destructive-action affordance) | power_screen / bookmark_confirm AlertDialog + FilledButton | low | accept | Power actions stay double-confirmed by flow (SPEC lock). Only colours derived from the scheme change, and kError is byte-unchanged. Covered by the owner's on-device check item. |
| T-mue-SC | Tampering | pub/npm/cargo installs | low | accept | No package installs. pubspec.yaml and pubspec.lock must be byte-unchanged (checked in verification). |
</threat_model>

<verification>
Run from the checkout root after all three commits:

1. `cd app/remote_control && flutter analyze`: the issue count equals the orchestrator's pre-change baseline (the standing bar is "No issues found!").
2. `cd app/remote_control && flutter test 2>&1 | tail -n 3`: record the exact final tally (passed / skipped / failed). Failed and skipped equal baseline. Passed equals baseline plus the number of test cases Task 2 added (state that number).
3. `git diff --stat <pre-task HEAD>..HEAD` lists only the 11 files in files_modified, plus this quick dir's SUMMARY. It shows nothing under server/, protocol/, extension/, installer/, .planning/milestones/ or .planning/phases/14-raised-trackpad/, and app/remote_control/pubspec.yaml and pubspec.lock are unchanged.
4. `grep -c "^const Color k" app/remote_control/lib/theme/tokens.dart` is 7: the public token API is still seven.
</verification>

<success_criteria>
- OD-1..OD-4 are implemented exactly as the brief specifies: values verbatim, every scheme role explicit, transparent surfaceTint, reversal recorded.
- Three commits, each green on its own (analyzer at baseline, no new test failures).
- The hardened guard demonstrably fails on a reintroduced retired literal, a seeded scheme, a tinted grey or a sub-AA muted grey (the mutation-check record is in the SUMMARY).
- On-device visual confirmation belongs to the owner. No phone is attached, so the Task 1 human-check list goes into the SUMMARY for the owner.
</success_criteria>

<output>
Create `.planning/quick/261201-mue-replace-the-blue-tinted-palette-with-neu/261201-mue-SUMMARY.md` when done. It MUST record:

1. Exact `flutter analyze` issue count and `flutter test` passed/skipped/failed, before (orchestrator baseline) and after, with the delta explained.
2. Task 2's RED output (the three offenders) and the three mutation-check results.
3. The owner's on-device check list from Task 1.
4. **Known, out of scope:**
   - Both hint colours (key_pads.dart:446, trackpad_core.dart:323) paint text at ~2.38:1 on kBg. That is a pre-existing failure (2.37:1 before), and the faint look was kept deliberately.
   - The PC tray windows (server/server-windows/src/shell/style.rs) still use their own Tailwind-gray palette and a #38BDF8 accent. That is a separate follow-up.
   - `///` doc comments in screens this plan did not touch still quote the retired hexes in `#RRGGBB` form. The code is correct; the prose is stale. List them with `grep -rn` over app/remote_control/lib for the five retired grey hexes, as a follow-up.
</output>
