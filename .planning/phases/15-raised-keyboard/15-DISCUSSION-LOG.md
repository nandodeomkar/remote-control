# Phase 15: Raised Keyboard - Discussion Log

> **Audit trail only.** Do not use as input to planning, research, or execution agents.
> Decisions are captured in CONTEXT.md — this log preserves the alternatives considered.

**Date:** 2026-08-25
**Phase:** 15-Raised Keyboard
**Areas discussed:** Composition & geometry, System IME choreography, Deck extraction depth, The SafeArea source guard, Round 2 (controller collision, lifecycle, hardware gate)

---

## Composition & geometry

### What fills the Type pad's 263dp, where 183dp is otherwise empty?

| Option | Description | Selected |
|--------|-------------|----------|
| Bare dock — panel style | TypePad(showHint: false), matching the docked panel's mount | ✓ |
| Hint canvas — full-screen style | TypePad(showHint: true), centred onboarding paragraph | |
| Stretch the extras row | Let the 7 extras caps flex to fill all 263dp | |
| Reopen the fixed height — go per-pad | Reverse D-13-14/D-13-15, animate per-pad like the docked panel | |

**User's choice:** Bare dock — panel style.
**Notes:** Matches the milestone's "ship it looking empty" preference. → D-15-01.

### What tells the user the PC is not connected while the raised keyboard is up?

| Option | Description | Selected |
|--------|-------------|----------|
| A hint in the dead band, disconnected only | Centred muted "Not connected" line in the 183dp band | |
| Nothing — inherit D-14-04 verbatim | No connection chrome in any state | ✓ |
| Hint on every pad, not just Type | Same line on whichever pad is showing | |

**User's choice:** Nothing — inherit D-14-04 verbatim. → D-15-02.

### What should the raised keyboard do when the box clamps below what the showing pad needs?

| Option | Description | Selected |
|--------|-------------|----------|
| Caps degrade; pin it, spend nothing else | Rows keep Expanded flex, caps shrink below the 48dp floor | ✓ |
| Scroll the pad viewport | Vertical scroll when a pad doesn't fit | |
| Suppress the raise below a minimum box | Icon refuses to raise below a usable floor | |

**User's choice:** Caps degrade; pin it, spend nothing else. → D-15-03.

### Is the 183dp empty band on the Type pad inert, or does it do something?

| Option | Description | Selected |
|--------|-------------|----------|
| Inert, like every other dead space | Nothing there is tappable | ✓ |
| Tap the band to dismiss | A fourth, keyboard-only dismiss route | |
| Fill it with something useful | Recent-keys, shortcut strip, status line | |

**User's choice:** Inert, like every other dead space. → D-15-04.

---

## System IME choreography

### When is the hidden field focused on summon?

| Option | Description | Selected |
|--------|-------------|----------|
| At the tap, in parallel with the raise | requestFocus fires in the same handler that raises the surface | ✓ |
| Post-frame after the surface mounts | Copy the shipped mounts' addPostFrameCallback dance | |
| At raise animation end | Wait for the 200ms raise to settle first | |

**User's choice:** At the tap, in parallel with the raise. → D-15-05.

### When is focus dropped on dismiss?

| Option | Description | Selected |
|--------|-------------|----------|
| At the gesture, on the dismiss seam | Unfocus rides onSurfaceDismissed, same edge as SAFE-01 | ✓ |
| At lower animation end | Wait for the 150ms lower to finish | |
| Keep focus — leave the IME up | Do not unfocus at all | |

**User's choice:** At the gesture, on the dismiss seam. → D-15-06.

### What is acceptable on the very first summon after a cold app launch?

| Option | Description | Selected |
|--------|-------------|----------|
| Never a hop — hoist the read to app start | Summon pad read into a synchronous in-memory value at startup | ✓ |
| Hoist, and keep a pending-restore fallback | Same hoist plus a belt-and-braces pending path | |
| Accept a hop on the first cold summon only | Keep the shipped two-mount pattern verbatim | |

**User's choice:** Never a hop — hoist the read to app start. → D-15-07.

### A local text field takes focus while the raised keyboard is already up. What happens?

| Option | Description | Selected |
|--------|-------------|----------|
| Block only raising, never dismissing | blocked = local field focused AND nothing raised | ✓ |
| Auto-dismiss the keyboard on focus steal | Local focus lowers the raised keyboard automatically | |
| Leave it exactly as Phase 13 shipped | Icon blocks whenever a local field has focus, raised or not | |

**User's choice:** Block only raising, never dismissing. → D-15-08.

**Deferred during this area:** SC2's "no dead first key after pushing a new route" — a pushed route's FocusScope autofocus can silently steal focus from the shell-scope hidden field. Owner deferred to research/planning; not dropped.

---

## Deck extraction depth

### How far does the shared KeyboardDeck extraction go?

| Option | Description | Selected |
|--------|-------------|----------|
| Widget tree only — the roadmap's literal reading | Pads + chip row + tab bar; paging state stays per-mount | ✓ |
| Widget tree + the pure paging helpers | Also hoist _onTabSelected and the restore shape | |
| Everything except the IME rule | A shared KeyboardPadController each mount owns | |
| New mount only — no extraction | Write the summon deck fresh, touch neither shipped surface | |

**User's choice:** Widget tree only. → D-15-09.

### Where does the raised keyboard's pad viewport get its height?

| Option | Description | Selected |
|--------|-------------|----------|
| Expanded, plus a test-only expectation helper | Production uses Expanded; summonPadHeight exists only in tests | ✓ |
| Expanded only — no number anywhere | Pure layout, tests assert relationships not a figure | |
| An explicit summonPadHeight constant | A stated, production-consumed number | |

**User's choice:** Expanded, plus a test-only expectation helper. → D-15-10.

### What does the raised keyboard land on the very first time it is ever summoned?

| Option | Description | Selected |
|--------|-------------|----------|
| Type, fresh — no migration | A brand-new key with the existing unset→type fallback | ✓ |
| Seed once from the docked panel's key | One-time read of keyboard.panelPad | |
| Seed once from the full Keyboard screen's key | One-time read of keyboard.pad | |

**User's choice:** Type, fresh — no migration. → D-15-11.

### What counts as proof that the KeyboardDeck extraction is behaviour-neutral (SC5)?

| Option | Description | Selected |
|--------|-------------|----------|
| Assertions frozen, finder edits recorded, then mutation-checked | Both suites' assertions byte-identical; finder edits recorded; mutation-check the net | ✓ |
| Zero edits — the suites must pass untouched | No test file may be touched at all | |
| Re-run them and fix what breaks | Standard practice, repair fallout | |

**User's choice:** Assertions frozen, finder edits recorded, then mutation-checked. → D-15-12.

---

## The SafeArea source guard

### Where does the deferred generic SafeArea source guard land?

| Option | Description | Selected |
|--------|-------------|----------|
| Phase 18 — the tripwire phase | Already owns CHIP-02, guard quality is its theme | ✓ |
| Phase 15 — take it as assigned | Write it here, as 14-CONTEXT proposed | |
| Phase 16 — with the deletion | Land it alongside the BubbleScaffold delete | |
| Backlog — out of v1.1 entirely | File as a future requirement | |

**User's choice:** Phase 18 — the tripwire phase.
**Notes:** Verified during discussion that BubbleScaffold's body has no SafeArea to lose (bare Positioned.fill), so "before the delete, to protect it" was factually false. → D-15-13.

### How is F5 pinned — the load-bearing removePadding that only becomes load-bearing in this phase?

| Option | Description | Selected |
|--------|-------------|----------|
| Driven-viewport assertion + a source guard naming F5 | Both: a gesture-nav-inset test plus a narrow guard citing F5 by name | ✓ |
| Driven-viewport assertion only | Just the arithmetic test | |
| Source guard only | Just the construction scan | |
| Nothing new — the doc comment is enough | Leave it as prose | |

**User's choice:** Driven-viewport assertion + a source guard naming F5. → D-15-14.

---

## Round 2: collision, lifecycle, hardware gate

### Two live KeyboardInputControllers is now reachable. What stops it?

| Option | Description | Selected |
|--------|-------------|----------|
| One keyboard at a time — a mount-depth counter | SummonShellController gains a depth counter mirroring _suppressDepth | ✓ |
| Allow it, but restore focus on dismiss | No registry; remember and restore the previously-focused node | |
| Suppress the icon on the two keyboard-carrying screens | A screen-scoped suppressor, like the QR screen's | |
| Accept it and document it | Ship it, record it, let Phase 17 clean up what it can | |

**User's choice:** One keyboard at a time — a mount-depth counter. → D-15-15.

### You navigate to a keyboard-carrying screen while the summon keyboard is already raised. What gives?

| Option | Description | Selected |
|--------|-------------|----------|
| The arriving keyboard wins — the surface lowers | Depth 0→1 lowers the raised surface through the normal dismiss path | ✓ |
| The raised surface wins — the arriving screen defers | The arriving screen doesn't construct a controller while raised | |
| Leave the reverse direction unhandled | Counter blocks only the common direction | |

**User's choice:** The arriving keyboard wins — the surface lowers. → D-15-16 (documented narrow carve-out from the anti-feature list's auto-dismiss ban).

### Does Phase 15 handle a modifier locked when the app is backgrounded?

| Option | Description | Selected |
|--------|-------------|----------|
| No — file it as a future requirement | SAFE-01 is dismiss-scoped; hazard is pre-existing on both shipped surfaces | ✓ |
| Yes — in the shared controller, all three surfaces | AppLifecycleListener inside KeyboardInputController | |
| Yes — summon surface only | Wire it only to the shell-scope controller | |

**User's choice:** No — file it as a future requirement. → D-15-17.

### What must the hardware session actually answer for Phase 15?

| Option | Description | Selected |
|--------|-------------|----------|
| Three blocking items — band, motion, height | Dead-band read, one-motion perception, is 432 right loaded | ✓ |
| Two items — drop the height question | Judge band and motion only | |
| A full five-criteria hardware script | Walk all five success criteria on device | |
| Non-blocking — observe, don't gate | Record but don't block the phase | |

**User's choice:** Three blocking items — band, motion, height. → D-15-18.

### A trackpad→keyboard swap lands on the Type pad. When does the IME start rising?

| Option | Description | Selected |
|--------|-------------|----------|
| At swap start — one rule with the raise | Same instant as a plain raise, no new swap state | ✓ |
| At swap end — let the height settle first | Focus requested only after the 200ms swap completes | |
| Not on a swap — only on a plain raise | IME stays down until the user pages or taps | |

**User's choice:** At swap start — one rule with the raise. → D-15-19.

### A pre-existing bug surfaced during controller-multiplicity verification: two live KeyboardInputControllers are reachable today via Hub → Keyboard tile → expand bubble → ⤢ full-screen (independent of Phase 15). What should happen with it?

| Option | Description | Selected |
|--------|-------------|----------|
| Log it, don't touch it — Phase 16 deletes the path | Record with full evidence; FloatingTrackpadWindow/BubbleScaffold die in Phase 16 regardless | ✓ |
| Extend the mount-depth counter to actually block it | Have KeyboardPanel's construction check depth and refuse a second controller | |
| Flag it as a separate background task | Track independently of both Phase 15 and Phase 16 | |

**User's choice:** Log it, don't touch it — Phase 16 deletes the path.

---

## Claude's Discretion

- The mount-depth counter's exact implementation shape (plain int vs. wrapping `_suppressDepth`).
- The exact wording of the corrected `summon_surface.dart` doc comment (D-15-14) — only that "silently grow" is replaced with the real symptom.
- Whether `summonPadHeight` lives beside the production constants or in the test file itself, provided its test-only status is unambiguous.

## Deferred Ideas

- Per-pad raised-keyboard height (reversing D-13-14/D-13-15).
- Content in the 183dp dead band (recent keys, shortcut strip, status line) — candidate for v1.2.
- The generic SafeArea source guard — reassigned to Phase 18.
- Lifecycle-aware modifier release — filed as a future requirement beside KBDF-01.
- Split-view layout rethink (`.planning/notes/2026-08-24-redesign-idea-phase-14.md`) — explicitly scoped to a future milestone, not evaluated here.
- The pre-existing KeyboardScreen/KeyboardPanel co-mount bug — logged with full evidence in 15-CONTEXT.md's `<deferred>` section; closes with Phase 16's bubble deletion.
