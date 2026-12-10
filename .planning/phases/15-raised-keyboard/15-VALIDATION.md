---
phase: 15
slug: raised-keyboard
# status lifecycle: draft (seeded by plan-phase) → validated (set by validate-phase §6)
# audit-milestone §5.5 distinguishes NOT-VALIDATED (draft) from PARTIAL (validated + nyquist_compliant: false) (#2117)
status: draft
nyquist_compliant: false
wave_0_complete: true
created: 2026-08-25
---

# Phase 15 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.
> Derived from `15-RESEARCH.md` `## Validation Architecture` and `## Security Domain`.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | `flutter_test` from the pinned SDK — Flutter 3.44.5. `integration_test` is **not** used |
| **Config file** | none — no `dart_test.yaml`, no `flutter_test_config.dart`; `test/` layout is the convention |
| **Quick run command** | `flutter test test/shell test/keyboard` (from `app/remote_control`) |
| **Full suite command** | `flutter test` (from `app/remote_control`) — ≈1017 cases as of Phase 14's close |
| **Estimated runtime** | quick ~seconds · full suite ~2-4 min |

**Standing bar (every commit):** full suite green **and** `flutter analyze` with zero issues **and** `pubspec.yaml` byte-unchanged (`git diff --stat -- pubspec.yaml` empty — this phase adds zero dependencies).

**Shared harness:** `test/shell/summon_test_harness.dart` — `installSummonTestPlatforms()`, `pumpShell()`, `driveView()`, `availableOf()`, `summonSurfaceHeightFor()`, `RecordingService` (with `.reliable` / `.moves`), `RecordingNavigatorObserver`.

**Banned:** `pumpAndSettle` before any geometry or motion assertion (navigation settling only).

---

## Sampling Rate

- **After every task commit:** `flutter test test/shell test/keyboard test/trackpad` + `flutter analyze`
- **After every plan wave:** `flutter test` (full suite) + `flutter analyze` + `git diff --stat -- pubspec.yaml` must be empty
- **Before `/gsd-verify-work`:** full suite green, analyze clean, **and every mutation check recorded with which case caught which mutation**
- **Max feedback latency:** ~10 seconds for the quick run

---

## Per-Task Verification Map

> Task IDs are assigned when PLAN.md files are written. This table maps each success
> criterion to its automated command and Wave-0 dependency. **Task ID / Plan / Wave are
> left `TBD` until the PLAN.md files are committed** — fill them then, in the Phase 13
> house style (`{phase}-{plan}-T{task}`, both IDs listed in commit order where a file is
> created by one task and extended by a later one).
>
> **Threat Ref** cites `15-RESEARCH.md` `## Security Domain` patterns; the planner assigns
> `T-15-NN` IDs in its `<threat_model>` block — re-key this column against them once plans exist.

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 15-02 | 15-02 | 2 | SURF-02 (SC1) | — | N/A | widget, driven viewport ×5 (A/B/C/D/E) | `flutter test test/shell/summon_keyboard_test.dart` | ✅ | ✅ green |
| 15-02 | 15-02 | 2 | SURF-02 (SC1-F5) | — | N/A | widget, device A, **`ime: 0`** (K-P5) | `flutter test test/shell/summon_keyboard_test.dart` | ✅ | ✅ green |
| 15-03 | 15-03 | 3 | SURF-02 (SC1-guard) | — | N/A | source scan — failure message must name **F5** | `flutter test test/hidden_ime_mount_guard_test.dart` | ✅ | ✅ green |
| 15-03 | 15-03 | 3 | SURF-02 (SC1-D) | — | N/A | widget, device D — OQ-1 resolved: Type/Numpad 0 overflow, Arrows/Fn ≤16 (measured 11) | `flutter test test/shell/summon_keyboard_test.dart` | ✅ | ✅ green |
| 15-02 | 15-02 | 2 | SURF-03 (SC2) | V5 — codes constrained to `kClientKeyCodes` | Third mount constructs `KeyboardInputController`, never a fork | widget, e2e via `pumpShell` + `RecordingService.reliable` | `flutter test test/shell/summon_keyboard_test.dart` | ✅ | ✅ green |
| 15-02 | 15-02 | 2 | SURF-03 (SC2-b) | — | N/A | widget — no IME re-animation; exactly one `requestFocus` per summon | `flutter test test/shell/summon_keyboard_test.dart` | ✅ | ✅ green |
| 15-02 | 15-02 | 2 | SURF-04 (SC3-a) | — | N/A | widget — `pump()` once then `pump(2s)`, **slow prefs fake** | `flutter test test/shell/summon_keyboard_test.dart` | ✅ | ✅ green |
| 15-02 | 15-02 | 2 | SURF-04 (SC3-b) | — | N/A | widget + **read-counting** `PrefsKv` fake | `flutter test test/shell/summon_keyboard_test.dart` | ✅ | ✅ green |
| 15-03 | 15-03 | 3 | SURF-04 (SC3-mut) | — | N/A | mutation check (manual, recorded) — post-frame `jumpToPage` must turn SC3-a red | — | — | ✅ green |
| 15-03 | 15-03 | 3 | SAFE-01 (SC4) | Modifier left physically held on the PC (Tampering) | `KeyMsg(up)` on the wire within one frame of dismiss | widget, 4 cases (back · handle · swap · bar) in one body | `flutter test test/shell/summon_keyboard_test.dart` | ✅ | ✅ green |
| 15-03 | 15-03 | 3 | SAFE-01 (SC4-interleave) | Same (guards K-P3 / §C3) | Trackpad raise→dismiss→keyboard raise→lock→dismiss still reaches the wire | widget | `flutter test test/shell/summon_keyboard_test.dart` | ✅ | ✅ green |
| 15-03 | 15-03 | 3 | SAFE-01 (SC4-grep) | Same | `grep -rn "dismissed()" lib` returns the summon-keyboard file **in addition to** `keyboard_panel.dart` | source scan | `flutter test test/hidden_ime_mount_guard_test.dart` | ✅ | ✅ green |
| 15-01 | 15-01 | 1 | SC5 (behaviour-neutral) | — | N/A | existing suites, **byte-identical assertions** | `flutter test test/keyboard test/trackpad` | ✅ exists (frozen) | ✅ green |
| 15-01 | 15-01 | 1 | SC5-mut | — | N/A | mutation check (manual, recorded) — 3 extraction mutations, each ≥1 **panel** case red | — | — | ✅ green |
| 15-02 | 15-02 | 2 | SURF-03 (stay-mounted) | Hidden-field identity escape never wired (self-inflicted DoS) | `SummonShellController.hiddenImeNode` **assigned** — assert directly, not only downstream | widget — `State` identity across pre-raise → raised → dismissed → re-raised → route push | `flutter test test/shell/summon_keyboard_test.dart` | ✅ | ✅ green |
| 15-03 | 15-03 | 3 | SURF-03 (stay-mounted-guard) | — | N/A | source scan, **two-stage, non-vacuous** — no `Offstage(`/`Visibility(` in any `lib/` file constructing `HiddenTextInput(` | `flutter test test/hidden_ime_mount_guard_test.dart` | ✅ | ✅ green |
| 15-03 | 15-03 | 3 | BAR-03 (D-15-08) | Pairing PIN forwarded to the PC (Information disclosure) | Icon blocked when a **local** field has focus and nothing is raised; relaxation covers *dismiss* only and must be shown not to widen exposure | widget | `flutter test test/shell/summon_keyboard_test.dart` (case 10) | ✅ | ✅ green |
| 15-03 | 15-03 | 3 | SURF-02 (D-15-15/16) | — | N/A | widget — depth>0 blocks; depth 0→1 while raised lowers through the dismiss path and SAFE-01 fires | `flutter test test/shell/summon_keyboard_test.dart` | ✅ | ✅ green |
| 15-03 | 15-03 | 3 | SURF-02 (D-15-19) | — | N/A | widget, **no `pumpAndSettle`** — swap→Type raises the IME at swap *start* | `flutter test test/shell/summon_keyboard_test.dart` (case 12) | ✅ | ✅ green |
| 15-02 | 15-02 | 2 | SURF-04 (prefs isolation) | — | N/A | unit — seeding `keyboard.pad` and `keyboard.panelPad` to `fn` leaves the summon store on `type` | `flutter test test/keyboard/key_pads_store_test.dart` | ✅ extended | ✅ green |
| 15-02 | 15-02 | 2 | SC5 / T-13-04 | Typed text reaching the semantics tree or a log (Information disclosure) | Shell slot 3 carries **no** `Semantics` label of its own; `ExcludeSemantics` intact; no focus/text logging | widget | `flutter test test/shell/summon_keyboard_test.dart` | ✅ | ✅ green |

*Status: ⬜ pending · ✅ green · ❌ red · ⚠️ flaky*

---

## Wave 0 Requirements

- [x] `test/shell/summon_keyboard_test.dart` — the phase's main suite (SC1–SC4, stay-mounted, D-15-15/16, T-13-04)
- [x] `test/hidden_ime_mount_guard_test.dart` — the two source scans (`Offstage`/`Visibility` ban + F5 guard) plus the `dismissed()`-call-site assertion, in the `gesture_ancestor_guard_test.dart` style **including its non-vacuity assertion**
- [x] `test/keyboard/keyboard_deck_test.dart` — the extraction's own contract (all four pads mount; `padHeight: null` ⇒ flexible; `padHeight: n` ⇒ exact box; `imeSlot` placement)
- [x] A **read-counting** `PrefsKv` fake and a **deliberately slow** `PrefsKv` fake — both belong in `summon_test_harness.dart` beside `FakePrefsKv`, **not copied per suite**
- [x] `summonPadHeight` test helper (D-15-10) with unambiguous test-only status
- [x] Framework install: **not needed** — no new framework, no new dependency, no config file

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| D-15-18's three hardware questions | SURF-02, SURF-03 | Irreducibly subjective — real IME animation, real inset timing, felt latency on the owner's device | Run on the owner's physical Android device at `/gsd-verify-work`; record in `15-UAT-RECORD.md` |
| SC3-mut — post-frame `jumpToPage` negative control | SURF-04 | A mutation check: deliberately break the implementation, confirm SC3-a goes red while the settled assertion stays green | Apply the mutation, run `flutter test test/shell/summon_keyboard_test.dart`, record **which case** caught it in the plan SUMMARY, revert |
| SC5-mut — three extraction mutations | SC5 | Same: proves the frozen panel suite is a real regression net, not a vacuous one | Apply each mutation, confirm ≥1 **panel** case goes red, record which, revert |

---

## Open Questions Blocking Validation

- **OQ-1 (blocks the device-D task):** `ArrowsPad` and `FnPad` each overflow by **exactly 11 pixels** at the 101dp device-D pad viewport (measured this session; all four clean at 112dp). D-15-03's choice stands but its "nothing overflows" premise and the test it prescribes do not. Needs an owner decision — accept + narrow the assertion (research's recommendation), make the two fixed rows flexible (also fixes the docked panel's latent case, but edits shared pads inside the SC5 behaviour-neutral phase), or a fourth path. **The SC1-D row above cannot be written until this is resolved.**
- **OQ-3:** D-15-16's auto-lower fires from a build-phase lifecycle edge — must follow `SummonBarSuppressor`'s post-frame precedent (`summon_scope.dart:138-144`) or it will assert.

---

## Validation Sign-Off

- [x] All tasks have `<automated>` verify or Wave 0 dependencies
- [x] Task ID / Plan / Wave columns filled from the committed PLAN.md files
- [ ] Threat Ref column re-keyed against the planner's `T-15-NN` IDs
- [x] OQ-1 resolved and the SC1-D row written
- [x] Sampling continuity: no 3 consecutive tasks without automated verify
- [x] Wave 0 covers all ❌ W0 references
- [x] No watch-mode flags
- [ ] Feedback latency < 10s for the quick run
- [x] Both mutation checks recorded with **which case caught which mutation**
- [ ] `nyquist_compliant: true` set in frontmatter

**Approval:** pending — automated rows green (suite 1073, analyze clean, mutation checks recorded in 15-01/15-03 SUMMARY); D-15-18 hardware questions outstanding
