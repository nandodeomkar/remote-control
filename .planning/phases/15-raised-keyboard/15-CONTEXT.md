# Phase 15: Raised Keyboard - Context

**Gathered:** 2026-08-25
**Status:** Ready for planning

<domain>
## Phase Boundary

Fill the raised surface — whose host, 432dp geometry, motion and dismiss
vocabulary Phases 13 and 14 already settled — with the **keyboard**: the same
four-pad deck (Type / Arrows / Numpad / Fn), drop `HiddenTextInput` into the
shell slot that has sat empty since Phase 13, keep the keyboard's State
**mounted** across dismiss (the deliberate opposite of Phase 14's trackpad),
restore the pad on the first painted frame including the first summon after a
cold launch, and release every held *and locked* modifier on dismiss.

Covers SURF-02, SURF-03, SURF-04, SAFE-01.

**Not this phase:** bubble/window deletion (Phase 16), hub tile order and the
bar's "you are here" identity (Phase 17), the chip-row overflow fix and the
20-cycle motion trace (Phase 18) — **and, new to this discussion, the generic
`SafeArea` source guard that 14-CONTEXT deferred to Phase 15 is reassigned to
Phase 18** (D-15-13; see rationale below — the deletion Phase 16 performs
touches no body `SafeArea`, so "land it before the delete" was never actually
true).

</domain>

<decisions>
## Implementation Decisions

Decisions D-15-01..D-15-19 are **new** to this discussion, in the order they
were discussed. Everything under "Already Locked Upstream" was settled before
this discussion and is repeated only so a planner does not re-open it. Every
numeric and structural claim below was independently verified against the live
tree (not just against upstream docs) before this file was written — file:line
citations are current as of 2026-08-25.

### The Type pad's 263dp

- **D-15-01: `TypePad(showHint: false)` — the docked panel's mount, not the
  full screen's.** The raised keyboard's content box is one fixed number for
  all four pads: `kSummonKeyboardHeight` 432 → content 383 (`− 1` hairline
  `− 48` handle band) → minus 120dp of chrome (64 chip row + 56 tab bar,
  verified: `ModifierChip`'s 48dp floor + 16dp of padding = 64,
  `_kTabBarHeight` = 56) → **263dp of pad viewport**, identical on every pad.
  `TypePad`'s own content at `showHint: false` is `2×16 + 48 = 80dp` (verified
  by reading `TypePad.build`: the hint block is omitted entirely, not just
  hidden, and `mainAxisAlignment: MainAxisAlignment.end` docks the extras row
  at the bottom with no `Expanded`/`Flexible` reserving flex). That leaves
  **183dp genuinely empty** above the extras row — the largest inert region
  anywhere in the milestone. Rejected: the hint canvas (onboarding copy seen
  dozens of times a session), stretching the extras row (would make the same
  seven caps ~230dp tall here against ~48dp on both shipped surfaces — exactly
  the drift the shared-deck extraction exists to prevent), and reopening the
  fixed-height design (forks `summonSurfaceHeight`, pinned by five-device
  discriminator tests).

- **D-15-02: No connection chrome on the raised keyboard, in any state.**
  D-14-04 inherited verbatim: no `ConnectionHeaderChip`, no
  `ReconnectingBannerSlot`, no hint line, on any of the four pads, connected or
  not. The 183dp band stays empty either way. The chips and extras caps
  already mute ("muted, not red"), both bar icons mute when disconnected
  (D-13-13), and the screen underneath keeps its own chip and banner visible
  (SUM-02 — nothing beneath reflows). A hint line specifically for the Type
  pad's disconnected state was considered and rejected: it would be the only
  connection chrome on any raised surface, for one pad, in one state.

- **D-15-03: A clamped box degrades caps below the 48dp floor; nothing else
  spends anything on it.** `summonSurfaceHeight` clamps to `available`
  (`math.min`), so on a short viewport with the system IME up the box shrinks
  — **verified**: device D (360×640, `viewPaddingTop` 24, `viewPaddingBottom`
  24, `viewInsetsBottom` 290) yields `available = 270` → content `221` → pad
  viewport **101dp**, against a Numpad that needs **248dp** even crushed to
  `KeyCap.minHeight: 48` (recomputed: `4×48 + 3×8 + 2×16 = 248`). SC1 makes the
  chip row and tab bar non-negotiable, so only the pad can yield. `Expanded`
  rows plus `KeyCap`'s existing `minHeight: 48` constraint enforcement already
  produce this outcome with zero new code — caps shrink below 48dp and nothing
  overflows. Pin it with a driven device-D viewport test asserting zero
  overflow at 101dp. Rejected: scrolling the pad body (a vertical drag
  recognizer on the surface body is exactly the class of thing SUM-06 exists
  to keep off, live on every device to serve one that doesn't exist here), and
  suppressing the raise below a floor (a bar icon that sometimes does nothing
  is worse than a cramped keyboard, and needs a state nothing else in the
  shell has).

- **D-15-04: The 183dp dead band is inert, like every other dead space in this
  milestone.** No tap-to-dismiss on the band, no content in it. Keeps the
  dismiss vocabulary at exactly three routes (icon tap, back, the 48dp handle)
  identically on both surfaces, honours the Out-of-Scope entry banning a
  dismiss gesture on the surface body as written (its trackpad-specific
  reasoning — a raw `Listener` losing the gesture arena — genuinely does not
  transfer to an empty band above a keyboard, but the milestone's recurring
  "nothing there is tappable" preference wins anyway). A keyboard-only fourth
  dismiss route was considered and rejected: it would make dismiss
  surface-dependent, and the band shrinks to zero on the other three pads, so
  the route would silently vanish on page.

### System IME choreography

- **D-15-05: Focus at the tap, in parallel with the 200ms raise.** Legal here
  specifically because the hidden field mounts at **shell scope**
  (`summon_shell.dart:455-461`), already attached before any tap happens — the
  `addPostFrameCallback` dance both shipped mounts need (their field mounts
  *with* the surface) does not apply. The bar itself rides up on the growing
  IME inset (`summonBarBottomOffset = max(viewPaddingBottom, viewInsetsBottom)`),
  and the shell already re-derives `available` on every build from *kinds*
  rather than cached numbers, specifically so an IME metric change retargets
  the surface mid-motion (13-RESEARCH F4). Rejected: post-frame (buys nothing
  here — the constraint it satisfies is already false at shell scope) and
  waiting for the raise to settle (~450ms to first keystroke on the surface
  whose whole point is one tap away).

- **D-15-06: Unfocus at the gesture, on the `onSurfaceDismissed` seam** — the
  same edge SAFE-01's modifier release rides, so one seam carries both and
  neither can be wired to only one dismiss route. Symmetric with D-15-05: the
  150ms lower, the IME retraction and the bar settling back onto the nav inset
  all overlap. Fires correctly on a swap too, for free (D-13-10). Rejected:
  unfocusing at lower-animation-end (the bar would visibly drop ~250dp *after*
  the surface has already gone — a second, unexplained motion on the most
  frequent gesture in the app — and needs a second hook beside the seam, the
  exact split D-14-14 warns against) and never unfocusing (rejected on sight;
  listed so the reasoning is on record).

- **D-15-07: The summon pad's prefs read is hoisted to app start, into a
  synchronous in-memory value.** Every summon path — including the very first,
  cold — reads memory and lays out correctly on frame one; SC3
  ("...including the first summon after a cold launch") becomes a first-frame
  assertion rather than a timing hope. This also kills the Type-pad
  IME-raise-then-lower double-animation SC2 forbids, for free: today both
  shipped mounts seed a synchronous default (`KeyboardPad.type`) in `initState`
  and jump when the async prefs read lands later — a race that passes on a
  warm device and fails on a cold one, exactly the failure mode the roadmap
  names. A pending-restore fallback belt was considered and rejected: a second
  path meant never to run is the kind that rots untested.

- **D-15-08: BAR-03 blocks only *raising*, never *dismissing*.** A local text
  field can take focus while the raised keyboard is already up (a pushed
  route's autofocusing field, or a field on a screen the surface doesn't
  cover) — verified `localTextFieldHasFocus`
  (`lib/shell/summon_bar.dart:105-112`) would then flip the icon's `blocked`
  to true with the surface still on screen, making tap-to-dismiss (SUM-03)
  impossible and leaving only back and the handle. **`blocked` becomes "a
  local field has focus AND nothing is raised"** — the icon stays tappable
  whenever a surface is up. BAR-03's stated purpose ("a pairing PIN can never
  be typed into the PC") is about raising and typing, not about getting out.
  Rejected: auto-dismissing on focus steal (an auto-dismiss the anti-feature
  list is adjacent to banning, firing on any incidental future focus change)
  and leaving Phase 13's rule as shipped (a visibly dead primary dismiss route
  while the thing it toggles is on screen — recoverable via back/handle, but
  a regression in feel).

### Deck extraction depth

- **D-15-09: `KeyboardDeck` is the widget tree only — pads + chip row + tab
  bar — never paging state.** Verified by diff: the tab-select handler is
  **byte-identical** between `keyboard_screen.dart:195-202` and
  `keyboard_panel.dart:287-294`; the chip row differs only in whether `enabled`
  reads a bool parameter (`keyboard_screen.dart`) or `widget.enabled`
  (`keyboard_panel.dart`); the `_chipMods` list is identical; the four-pad
  block is identical except `showHint`, **plus two more real differences
  verification surfaced**: `enabled`'s source (a cached `authed` local vs.
  `widget.enabled`) and `hasArmedMods` (cached once as a local on the screen,
  read fresh at each call site on the panel) — both already covered by the
  deck taking `enabled` and `hasArmedMods`/`controller` as injected parameters,
  so no new decision follows from the correction. Paging state is **forced**
  to stay per-mount, not a preference: the `PageController` must outlive a
  deck that leaves the tree entirely on collapse (panel) and on dismiss
  (`_onRaiseStatus` clears `_rendered` for every kind, verified — no
  kind-specific branch exists in that listener today). Rejected: also hoisting
  the paging helpers (touches both shipped surfaces' method bodies for ~15
  lines of gain, widening the diff SC5 is judged over) and full consolidation
  into a shared `KeyboardPadController` (fixing the panel's `_pendingRestore`
  latent-restore shape *is* a behaviour change — the opposite of what SC5
  asks) and a fresh third copy (exactly what 260809-ipc existed to delete;
  Phase 18's CHIP-01 would then have three places to fix).

- **D-15-10: `Expanded` in production; `summonPadHeight` is a TEST-ONLY
  expectation helper.** Resolves a real conflict between D-13-15 ("pads size
  inside the fixed box with `Expanded`, the `keyboard_screen.dart:275-318`
  shape") and the ROADMAP's phrasing ("Introduce `summonPadHeight`"). Honours
  D-13-15 literally in production — the chip row and tab bar lay out at their
  natural heights and the pad takes the rest, so Phase 18 changing the chip
  row's height cannot desync anything. `summonPadHeight` exists **only** in
  tests, computing the expected 263dp figure from the same named constants
  (`kSummonKeyboardHeight`, `kSummonHairline`, `kSummonHandleBandHeight`, the
  chip row and tab bar heights) — the house rule that a second derivation
  site is how two numbers drift apart, applied to the test rather than
  skipped. Rejected: an explicit `summonPadHeight` **constant** consumed by
  production via a `SizedBox` (a second derivation site for the 120dp of
  chrome, silently wrong the moment Phase 18 touches the chip row) and pure
  layout with no assertable number anywhere (drift-proof but a silent 40dp
  regression from an unrelated change would pass every test).

- **D-15-11: A brand-new third prefs key, seeded fresh at `Type`, no
  migration.** The ROADMAP's `summonPadProvider` is genuinely a **third** key
  (verified: `keyboard.pad` and `keyboard.panelPad` are the only two existing
  ones, `key_rows.dart:194,208`), not shared with either existing surface —
  sharing would let the surfaces yank each other's landing pad, which is the
  documented reason the panel and the full screen already use separate keys.
  `KeyboardPadStore`'s existing unset → `KeyboardPad.type` fallback applies
  with `migrateRetiredPanelKey: false`: **zero coupling** to the retired
  `keyboard.rowGroup` migration the panel still carries. Rejected: seeding
  once from the panel's key (inherits the rowGroup migration transitively —
  could land a brand-new surface on Fn or Numpad on first open, the worst
  first impression of the four) and seeding from the full screen's key (the
  ROADMAP's stated reason for a third key is precisely that the full screen's
  usage profile is the *wrong* one for this surface).

- **D-15-12: SC5 proof = frozen assertions + recorded finder edits +
  mutation-check.** Every assertion in `test/keyboard/keyboard_panel_test.dart`
  (24 cases) and `test/keyboard/keyboard_screen_test.dart` (10 cases) stays
  byte-identical. A finder may be re-pointed **only** where the extraction
  inserted a wrapper, and each such edit is recorded with its reason — the
  precedent is 14-03's Rule-3 deviation, where a legitimate handle-band
  insertion broke an `Expanded`-**index** finder with no behaviour change, and
  the fix was a structure-proof finder rather than an index bump. Then prove
  the net still bites: mutate the extraction (drop a pad, swap the chip row's
  `enabled` source) and confirm the panel suite goes red. Green alone is not
  the evidence — the same failure mode 14-03 hit. Rejected: zero edits allowed
  (can force contortions in production code purely to satisfy a finder's
  structural assumption) and "re-run and fix what breaks" (how a weakened
  assertion ships without anyone deciding to weaken it).

### The SafeArea source guard, and the phase's own geometry exposure

- **D-15-13: The generic deferred `SafeArea` source guard is reassigned from
  Phase 15 to Phase 18.** 14-CONTEXT proposed Phase 15 (or 16) on the theory
  that Phase 16's `BubbleScaffold` deletion needs it landed first. **Verified
  and refuted**: `BubbleScaffold` puts `widget.body` in a bare
  `Positioned.fill` (`bubble_scaffold.dart:168`) with its only `SafeArea`
  wrapping the `UipiBanner` slot (`:176`) — the deletion removes **no** body
  `SafeArea` from any screen, so "before the delete, to protect it" was never
  actually true. What's left is the honest picture: the guard protects a
  *future* screen, no new screens land in v1.1 (verified: all 11 existing
  screens wrap their `Scaffold` body in `SafeArea`), and Phase 18 already
  owns CHIP-02 ("correct a guard that asserts the wrong thing") — guard
  quality is already its theme, and it is last, so a guard written there
  codifies the tree the milestone actually shipped rather than a mid-milestone
  one Phase 16's later work churns. Rejected: writing it here (unrelated to
  this phase's four requirements, and an allowlist Phase 16 immediately
  invalidates), with the Phase 16 delete (verified above to protect nothing),
  and the backlog (the moment a new screen is added is exactly the moment
  nobody remembers a guard exists to be written).

- **D-15-14: F5 (the load-bearing `MediaQuery.removePadding`) is pinned by a
  driven gesture-nav-inset viewport assertion PLUS a narrow source guard
  naming F5.** `summon_surface.dart`'s own doc comment calls
  `removePadding(removeBottom: true)` "mandatory and load-bearing, even though
  nothing inside consumes padding yet," because `KeyboardTabBar` carries its
  own `SafeArea(top: false)` (verified, `key_pads.dart:351-352`) and Phase 15
  is the phase that finally mounts it — research failure mode F5. **The doc
  comment's own stated symptom is imprecise, and this must be corrected when
  Phase 15 touches the file**: it claims the surface would "silently GROW by
  the 24-48dp of the gesture-nav inset." Verified false for this widget tree —
  the surface is a fixed-height `SizedBox` (`widget.height`, computed
  *externally* in `SummonShell`'s build before `SummonSurface` is even
  constructed) positioned by a `Positioned` with no `height:` argument
  (`summon_shell.dart:483-488`); nothing inside `SummonSurface`'s own
  `MediaQuery` scope can grow it. The real failure: `KeyboardTabBar`'s
  un-stripped `SafeArea` would pad the tab bar taller than its nominal 56dp,
  **shrinking the `Expanded` pad-viewport sibling** in the same fixed-height
  `Column` — invariant I1 (`surfaceRect.bottom == barRect.top`) stays green
  throughout and does not catch this. Pin it with: (1) a driven test at a
  gesture-nav inset asserting the pad viewport matches D-15-10's
  `summonPadHeight` expectation AND the tab bar sits flush with the surface's
  bottom edge; (2) a narrow source guard (in the
  `test/gesture_ancestor_guard_test.dart` style — a scan, not an allowlist)
  whose failure message names F5 by name, because "impossible to attribute"
  is F5's defining property and a bare arithmetic mismatch does not tell the
  next reader what broke. Rejected: the viewport assertion alone (reports a
  48dp mismatch and leaves the reader to rediscover F5, the exact cost the doc
  comment exists to avoid), the guard alone (only catches deletion of the
  exact `removePadding` line — an equivalent regression through a new inner
  `SafeArea` passes clean), and the doc comment alone (I1 provably does not
  catch this).

### Controller multiplicity — a hazard Phase 15 creates, and one it does not

- **D-15-15: A keyboard-mount DEPTH counter on `SummonShellController` — one
  keyboard at a time, by construction.** Phase 15 makes a genuinely new
  collision reachable: raise the summon keyboard while standing on the full
  Keyboard screen (Numpad pad — icon not blocked) or over the Trackpad screen
  with the docked panel open, and **two live `KeyboardInputController`s**
  compete for the IME — two FSMs, two held-key sets, a modifier locked on the
  covered screen with its chip row now hidden under the 432dp surface. D-13-04
  called one-controller-at-a-time "a **correctness** requirement, not
  tidiness." Mirrors the `_suppressDepth` pattern already in
  `summon_scope.dart` (chosen there specifically because "a bool flickers at
  both boundaries; a depth counter does not," verified at `:93-95`).
  `KeyboardScreen` registers on mount, `KeyboardPanel` registers on
  expand/releases on collapse, the shell-scope surface registers on raise; the
  bar's keyboard icon blocks while depth > 0. — **Reversibility:** costly —
  threads into `SummonShellController` and both shipped keyboard surfaces,
  mirroring D-13-02's own note that ownership-tracking state is expensive to
  re-shape once threaded through. Rejected: allow-and-restore-focus (leaves the
  window where a locked modifier under a covered surface has no reachable
  chip — the exact defect the app-scope shell was chosen to prevent),
  screen-scoped suppression (reintroduces the allowlist D-13-17 deliberately
  rejected in favour of focus gating), and accept-and-document (Phase 17's
  "you are here" only ever covers the full Keyboard screen — the docked-panel
  case happens while standing on the *Trackpad* screen, which nothing in the
  roadmap ever revisits).

  **Verification surfaced a related, pre-existing, OUT-OF-SCOPE finding,
  independently confirmed by two passes: two live `KeyboardInputController`s
  are reachable TODAY, with zero involvement from Phase 15 or the summon bar
  at all.** Path: Hub → Keyboard tile (its `BubbleScaffold` shows the floating
  trackpad bubble by default) → tap the bubble to expand
  `FloatingTrackpadWindow` → tap its "⤢" button → `_openFullTrackpad`
  (`bubble_scaffold.dart:113-121`) pushes a *second* route
  (`BubbleScaffold(showBubble: false, body: TrackpadScreen())`) via
  `pushGuarded`'s plain `MaterialPageRoute` (`summon_back_guard.dart:69-71`,
  `maintainState` defaulting true) — stacked on top **without popping** the
  Keyboard route. `KeyboardScreen`'s controller (with FocusNode
  `'keyboard-screen-ime'`) stays alive underneath while the pushed
  `TrackpadScreen`'s docked `KeyboardPanel` constructs a second controller
  (FocusNode `'hidden-ime'`) on top. This is D-13-04's named defect, reachable
  in production today. **Decision: log it, do not touch it.** It is not one of
  SURF-02/03/04 or SAFE-01, the depth counter above does not close it (it only
  gates the *bar's* icon, not this route-stacking path), and the exact code
  that makes it reachable — `FloatingTrackpadWindow`'s "⤢" button and
  `BubbleScaffold` itself — is deleted outright by Phase 16 (RET-01), closing
  this path within the milestone regardless of anything Phase 15 does. See
  `<deferred>` for the full evidence trail.

- **D-15-16: On the reverse direction — navigating to a keyboard-carrying
  screen while the summon keyboard is already raised — the arriving keyboard
  wins and the raised surface lowers through the normal dismiss path.**
  Reachable because D-13-02 keeps a raised surface alive across navigation
  (raise on the hub → tap a tile → the surface rides along); depth going 0→1
  here lowers the summon surface, so SAFE-01 fires through the same seam and
  nothing is left held. One invariant now holds in both directions ("depth > 0
  ⇔ no raised keyboard") instead of a rule plus an unhandled exception. **This
  is a documented, narrow carve-out from the anti-feature list's ban on
  auto-dismiss "on inactivity/disconnect/screen change"** — record it as
  deliberate, not silent: the trigger here is "a full keyboard-carrying screen
  took over," not "the screen changed" in general, and it is symmetric with
  every other dismiss route in the app (icon tap, back, handle) in that it
  always leaves the PC holding nothing. Rejected: the arriving screen defers
  (a shipped screen behaving differently depending on shell state is exactly
  the SC5 risk this phase works hardest to avoid, and would render a visibly
  dead keyboard with no explanation) and leaving it unhandled (the invariant
  would then be "usually true," and the one path that breaks it is the one
  that leaves a locked modifier under a covered chip row).

### Deliberately out of scope

- **D-15-17: A modifier locked when the app is backgrounded is NOT handled by
  this phase — filed as a future requirement beside `KBDF-01`.** SAFE-01 is
  dismiss-scoped by its own wording; the hazard (nothing in `lib/keyboard/` or
  `lib/shell/` handles `AppLifecycleState` today, verified by grep, though
  `AppLifecycleListener` is an established house pattern —
  `main.dart:68`, `clipboard_screen.dart:81`) is pre-existing and identical on
  **both** shipped surfaces, not something Phase 15 introduces. `CONN-07`
  `release_all` is the real backstop once the socket eventually drops.
  Lifecycle-aware release is a new capability, not a clarification of this
  phase's four requirements. Rejected: wiring it into the shared
  `KeyboardInputController` for all three surfaces (changes shipped behaviour
  on two surfaces mid-extraction, widening the diff SC5 is judged over) and
  wiring it only into the summon mount (three surfaces with three different
  safety guarantees — the exact drift D-95/the shared-controller extraction
  exists to prevent).

### Hardware gate

- **D-15-18: The hardware session must answer three BLOCKING, irreducibly
  subjective questions** — everything else in this phase turned into a
  falsifiable test during this discussion (restore is a first-frame
  assertion, the modifier release rides a named seam, the geometry is
  computed), so the hardware budget is spent on what genuinely can't be:
  (1) does the 183dp dead band above the Type extras row read as intentional
  or as broken layout; (2) does summon read as **one motion** when the bar
  rides up on the system IME (its own clock) while the surface raises on the
  app's 200ms clock — no other surface in the app has two animating clocks at
  once; (3) is 263dp of pad actually enough for real Numpad/Fn use — i.e. is
  432 the right height now that it holds content, given `kSummonKeyboardHeight`
  has **never** been judged loaded (Phase 13's UAT tuned no constant, but it
  judged an *empty* slab). Each is a one-constant or one-decision reversal if
  it fails. Rejected: dropping the height question (432 was derived with
  ~15dp of headroom against a crushed Numpad and has never been judged
  loaded — exactly the "invisibly wrong until a real device" failure the
  phase ordering exists to prevent), a full five-criteria script (SC2/SC3/SC4/
  SC5 all became test assertions in this discussion — re-asking them on
  hardware re-asks what the suite already answers falsifiably, and D-14-11
  preferred a test over a UAT signature precisely because the signature
  disappears the moment it's signed off), and non-blocking observation
  (all three are height/layout/motion decisions, cheap to change now and
  expensive after Phase 16 deletes the bubble and Phase 18 measures the
  motion).

- **D-15-19: A trackpad→keyboard swap landing on Type raises the IME at swap
  START — one rule with D-15-05, not a second one for swaps.** The shell
  already re-derives both lerp endpoints from *kinds* on every build
  specifically so an IME metric change retargets the surface mid-swap
  (13-RESEARCH F4's "going red" warning is about exactly this not happening).
  Adds **no state to the swap** — D-14-13's comment block explicitly warns
  against a third kind variable or a fourth swap-reconciliation state, and a
  swap-end IME hook would need both. Pin it with a test that drives a swap
  while the inset grows and asserts the settled height. Rejected: raising the
  IME at swap end (only one thing moves at a time, but costs ~450ms on a path
  used constantly, and needs a swap-end hook naming both the incoming kind and
  its restored pad — the extra state D-14-13 says not to add) and never
  raising it on a swap (fails SURF-04's "no dead first keystroke after a
  summon" for the swap path specifically, and makes the surface's behaviour
  depend on what was showing before it — hidden state the dismiss/summon
  vocabulary has avoided everywhere else).

### Claude's Discretion

- Whether the mount-depth counter (D-15-15) is a plain `int` or wraps the
  existing `_suppressDepth` machinery structurally — an implementation shape,
  not a decision the owner needs to make.
- The exact wording of the corrected doc comment in `summon_surface.dart`
  (D-15-14) — the owner cares that "silently grow" is replaced with the real
  symptom, not the exact sentence.
- Whether `summonPadHeight` (D-15-10) lives beside the production constants or
  in the test file itself, provided its test-only status is unambiguous (e.g.
  a `@visibleForTesting` annotation or file placement makes it impossible to
  accidentally import into production).

### Already Locked Upstream — do not re-open

- `kSummonKeyboardHeight = 432` (verified, `summon_geometry.dart:164`), one
  height for all four pads, from the one shared derivation
  (`summonSurfaceHeight`) — never a per-pad clamp (D-13-14/D-13-15).
- All four pads survive on the raised surface (D-13-15) — Type / Arrows /
  Numpad / Fn, the modifier chip row and the tab bar all appear exactly as
  SURF-02 says. No requirement is amended.
- The hidden-IME slot already exists: a `const Positioned(left: 0, bottom: 0,
  width: 1, height: 1, child: SizedBox.shrink())` at
  `summon_shell.dart:455-461`, a **sibling** of the Navigator's
  `Positioned.fill` (never a descendant of the animating chrome — the reason
  the host shape is a one-way door, PITFALLS P4). Phase 15 drops
  `HiddenTextInput` in here. It carries no semantics label and the shell logs
  nothing about focus (T-13-04) — that contract must not weaken.
- BAR-03's focus gate already ships the identity escape
  (`localTextFieldHasFocus`, `summon_bar.dart:105-112`, verified): it returns
  `false` when the focused node is `identical` to
  `controller.hiddenImeNode`. **That field is declared
  (`summon_scope.dart:104`) but never assigned anywhere in `lib/` today** —
  Phase 15 assigning it (to the `HiddenTextInput`'s `FocusNode`) is what makes
  the escape real. Skipping the assignment means the raised keyboard disables
  its own dismiss icon the instant it's raised (D-13-17, RESEARCH X1).
- `dismissed()` must fire on the **swap** edge too (D-13-10), not only a full
  dismiss — the seam (`SummonShellController.onSurfaceDismissed`) already
  fires with the outgoing kind on both the lower and the swap
  (`summon_shell.dart:237`, `:264`, verified).
- Seam registration shape, already fixed by 14-02 as "a latent Phase-15 bug":
  register in `didChangeDependencies` behind a one-shot flag, de-register in
  `dispose` **only** behind `identical(controller.onSurfaceDismissed,
  _handler)` — verified in `summon_trackpad.dart:170-180,191-204` as the
  template to follow. An unconditional clear on a swap would erase the
  incoming surface's freshly-registered handler (Flutter runs the incoming
  widget's `didChangeDependencies` before the outgoing widget's `dispose`).
- A **third** pad prefs key (`summonPadProvider`), never shared with
  `keyboard.pad` or `keyboard.panelPad` (ROADMAP note; D-15-11 above settles
  its seeding).
- The handle band is already pill-free for the keyboard kind:
  `SummonHandle.dragLock` is nullable and `summon_surface.dart:159-163`
  already passes `null` for every non-trackpad kind (verified) — Phase 15
  inherits this for free, no new band widget.
- `MediaQuery.removePadding(removeBottom: true)` around the overlay
  (`summon_surface.dart:128-130`) is load-bearing **specifically because**
  Phase 15 mounts `KeyboardTabBar`'s own `SafeArea` — see D-15-14 for the
  corrected failure mode.
- Zero new dependencies. No server, protocol or extension change. Not an
  IME-style resize contract. No scrim, no swipe-down-anywhere-to-dismiss, no
  haptics on summon/dismiss, no auto-dismiss on
  inactivity/disconnect/screen-change **except the narrow, documented
  carve-out in D-15-16**.
- Motion is settled and inherited unchanged: 200ms raise / 150ms lower / 200ms
  swap, one controller. The raised keyboard declares no durations of its own.
- Guards that fail the build if ignored: `theme_tokens_guard_test.dart` (only
  the seven locked tokens), `icons_guard_test.dart` (const `Symbols.*_rounded`
  only), and `test/gesture_ancestor_guard_test.dart` — Phase 14's mount-chain
  source-scanning guard (verified exact filename), the template style for the
  new F5 guard in D-15-14.
- `pumpAndSettle` remains banned for every timing assertion in the summon
  suites.

### A correction to an inherited document

- **`13-summon-shell-bar/deferred-items.md` and `14-CONTEXT.md` both cite
  `expectFooterAboveBar` at `test/shell/summon_shell_test.dart:817-825`. That
  line range is stale** — verification found it at **`:942-950`** today (tests
  added to the file since those docs were written have shifted it). The
  assertion itself is unchanged (`BrowserMacroGrid` clears the bar), only the
  location moved. Do not cite the old range.

</decisions>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### The content-box arithmetic this phase owes its own decisions to
- `app/remote_control/lib/shell/summon_geometry.dart` — `kSummonKeyboardHeight`
  (`:164`), `summonSurfaceHeight`/`summonSurfaceContentHeight` (`:237-254`),
  the device-D worked example in the doc comment (`:229-232`, verified
  arithmetically exact: `available=270`, content=`221`, pad viewport=`101`
  after 120dp of chrome).
- `.planning/phases/13-summon-shell-bar/13-UI-SPEC.md` §"The content box
  Phases 14 and 15 inherit" — the 383/263 table and the explicit "Warning to
  carry into Phase 15" about the device-D clamp and the `Expanded`-not-
  `panelPadHeight` requirement.
- `.planning/phases/13-summon-shell-bar/13-RESEARCH.md` §6 (inset arithmetic,
  five worked devices, six named failure modes including F5) and §7 (the swap
  animation shape D-15-19 relies on).

### Upstream decisions this phase extends
- `.planning/phases/13-summon-shell-bar/13-CONTEXT.md` — D-13-02/03/04 (route
  ownership, the orphan case, the correctness-not-tidiness framing D-15-15
  quotes), D-13-10 (swap fires dismiss), D-13-13 (`_suppressDepth` pattern
  D-15-15 mirrors), D-13-14/15 (the two heights, all-four-pads,
  `Expanded`-not-copy), D-13-17 (the corrected BAR-03 predicate).
- `.planning/phases/14-raised-trackpad/14-CONTEXT.md` — D-14-04 (no connection
  chrome, inherited verbatim by D-15-02), D-14-12/13/14 (the unmount asymmetry
  this phase deliberately reverses — the keyboard stays mounted — and the
  explicit-seam reasoning D-15-06/15 extend).
- `.planning/phases/14-raised-trackpad/14-02-SUMMARY.md` — the exact seam
  registration shape (identity-guarded de-registration) this phase must copy,
  already fixed as "a latent Phase-15 bug."
- `.planning/phases/13-summon-shell-bar/deferred-items.md` — read the
  corrected preamble (`:61-72`) before the GAP item body; the item is now
  reassigned again, this time from 15 to Phase 18 (D-15-13).

### Requirements and scope
- `.planning/REQUIREMENTS.md` — SURF-02, SURF-03, SURF-04, SAFE-01 are this
  phase; §"Out of Scope" is binding (the body-gesture-dismiss ban D-15-04
  honours, the "restore layout, reset input state" line SAFE-01 rests on); the
  Future Requirements section is where D-15-17 files.
- `.planning/ROADMAP.md` §"Phase 15: Raised Keyboard" — success criteria and
  the "Notes the plan must carry" block (D1 on `dismissed()`'s single call
  site — verified still accurate, `keyboard_panel.dart:248` only; D6 on the
  unverified pad-restore race).
- `.planning/ROADMAP.md` §"Milestone-Wide Constraints" — zero new
  dependencies, no server/protocol change, not an IME resize contract, the
  anti-feature list D-15-16 carves a narrow, documented exception into.

### Code this phase touches or must not break
- `app/remote_control/lib/shell/summon_surface.dart` — `:128-130`
  `removePadding`, `:159-163` the nullable drag-lock band, `:167-171` the
  `Expanded`/`SizedBox.shrink()` branch Phase 15 fills, and the doc comment
  D-15-14 corrects.
- `app/remote_control/lib/shell/summon_shell.dart` — `:455-461` the hidden-IME
  slot, `:483-539` the surface layer and swap lerp, `:237`/`:264` the two
  `onSurfaceDismissed` call sites, `:309-313` `_onRaiseStatus` (kind-agnostic
  today — must stay that way for the trackpad, gain no equivalent unmount for
  the keyboard).
- `app/remote_control/lib/shell/summon_scope.dart` — `:104` `hiddenImeNode`
  (declared, never assigned — Phase 15 assigns it), `:129` the single
  `onSurfaceDismissed` field, `:131-158` the guard-id stack, `:136`
  `_suppressDepth` and its flicker-rationale comment (`:93-95`) — the pattern
  D-15-15's new depth counter mirrors.
- `app/remote_control/lib/shell/summon_bar.dart` — `:105-112`
  `localTextFieldHasFocus` (note: parameter is `FocusNode?`, nullable),
  `:150` the trackpad icon's `blocked: false`, `:161-174` the
  `ListenableBuilder`-scoped keyboard icon D-15-08 changes.
- `app/remote_control/lib/keyboard/keyboard_screen.dart` (339 lines) and
  `app/remote_control/lib/keyboard/keyboard_panel.dart` (462 lines) — the two
  surfaces `KeyboardDeck` extracts from; `keyboard_panel.dart:228-251`
  `didUpdateWidget`'s true→false edge, the only `dismissed()` call site
  anywhere; `keyboard_panel.dart:146,220` `_pendingRestore`/
  `_applyPendingRestore`, absent from the screen, not to be copied per D-15-09.
- `app/remote_control/lib/keyboard/key_pads.dart` — `:113` `_kTabBarHeight`,
  `:351-353` `KeyboardTabBar`'s `SafeArea(top: false)`, `:417-471` `TypePad`'s
  `showHint` branch, `:190-208` `kPanelPadHeights`/`panelPadHeight` — **never**
  reused here (D-13-15, reaffirmed by D-15-10).
- `app/remote_control/lib/keyboard/key_rows.dart` — `:194,208` the two
  existing prefs keys, `:212-237` the retired-key migration shape D-15-11
  deliberately does not adopt, `:292-360` the `Notifier`/provider pattern the
  third key's store and provider must follow.
- `app/remote_control/lib/keyboard/keyboard_input_controller.dart` — the
  single D-95 owner both existing surfaces construct; the third mount
  constructs a **third** instance of this same class (never a fork).
- `app/remote_control/lib/keyboard/hidden_text_input.dart` — the widget Phase
  15 mounts into the shell slot; its `ExcludeSemantics`/no-logging contract
  (T-13-04) must not weaken.
- `app/remote_control/lib/trackpad/summon_trackpad.dart:170-204` — the
  registration/de-registration template D-15-15's mount-depth counter and the
  keyboard's seam registration both follow.
- `app/remote_control/lib/widgets/bubble_scaffold.dart:113-121,168,176` — the
  `_openFullTrackpad` push path behind the pre-existing bug in D-15-15's
  deferred finding; dies with Phase 16.
- `app/remote_control/test/shell/summon_shell_test.dart` — `:942-950`
  `expectFooterAboveBar` (corrected location), `:414-419` invariant I1.
- `app/remote_control/test/keyboard/keyboard_panel_test.dart` (24 cases) and
  `test/keyboard/keyboard_screen_test.dart` (10 cases) — frozen per D-15-12.
- `app/remote_control/test/trackpad/trackpad_screen_test.dart:225-307` — the
  docked-panel geometry guards (confirmed exact range) that must stay green as
  a regression net through the extraction.
- `app/remote_control/test/gesture_ancestor_guard_test.dart` — Phase 14's
  mount-chain source-scanning guard; the style template for D-15-14's new F5
  guard.

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- **`KeyboardInputController`** (D-95, `keyboard_input_controller.dart`) — the
  whole stuck-key model, already extracted and already constructed by two
  different parents (`keyboard_screen.dart:125`, `keyboard_panel.dart:172`,
  verified exactly two sites). SURF-04's typing parity holds by construction:
  mount a third instance, never fork the FSM.
- **`HiddenTextInput`** — already mounted at two sites
  (`keyboard_screen.dart:321`, `keyboard_panel.dart:416`, verified exactly
  two), each with its own `FocusNode` (`'keyboard-screen-ime'`,
  `'hidden-ime'`). The shell's empty slot is built for a third.
- **`summon_trackpad.dart`'s registration pattern** — `didChangeDependencies`
  + a one-shot flag + `identical()`-guarded de-registration. Phase 14 already
  fixed the ordering bug this phase would otherwise hit; copy the shape
  verbatim for both the dismiss seam and the new mount-depth counter.
- **`summon_scope.dart`'s `_suppressDepth` counter** — the exact pattern
  ("a bool flickers at push/pop boundaries; a depth counter does not") D-15-15
  reuses for keyboard-mount tracking.

### Established Patterns
- **Chrome constants are public exactly when a test asserts against them**
  (`kSummonKeyboardHeight` public; contrast a hypothetical private
  `_kSomething`) — the house rule `summon_geometry.dart` already documents and
  D-15-10's test-only `summonPadHeight` should follow.
- **Honesty comments distinguish derived numbers from design choices** — the
  `summon_geometry.dart` doc comment for `kSummonKeyboardHeight` is the
  template; D-15-14's corrected `summon_surface.dart` comment should match
  that register (state the real symptom, not the plausible-sounding one).
- **Source-scanning guards are the house idiom for "this construction must
  never appear"** — four now exist (`push_sites_guard_test.dart`,
  `icons_guard_test.dart`, `theme_tokens_guard_test.dart`,
  `gesture_ancestor_guard_test.dart`); D-15-14's F5 guard is a fifth in the
  same genre, deliberately narrow rather than allowlist-bearing.

### Integration Points
- `SummonSurface.build`'s `Expanded` branch
  (`summon_surface.dart:167-171`) — the slot Phase 15 fills for every
  non-trackpad kind, currently `SizedBox.shrink()`.
- `SummonShellController.hiddenImeNode` (`summon_scope.dart:104`) — declared,
  never assigned; Phase 15's `HiddenTextInput`'s `FocusNode` is what fills it.
- `SummonShellController.onSurfaceDismissed` (`summon_scope.dart:129`) — the
  single slot Phase 15's keyboard content registers into, following
  `summon_trackpad.dart`'s exact shape.
- The shell's hidden-IME `Positioned` (`summon_shell.dart:455-461`) — the
  mount point for `HiddenTextInput`.

</code_context>

<specifics>
## Specific Ideas

- **"Nothing there is tappable" is the milestone's load-bearing aesthetic, and
  it survives contact with a 183dp dead band.** The bar ships looking empty,
  the handle band's dead width stays dead, the trackpad's drag-lock pill is
  `IgnorePointer`, and now the largest inert region in the milestone (the
  Type pad's empty band) stays inert too, even though its trackpad-specific
  justification for banning a body gesture doesn't literally transfer.
- **Everything in this phase that could be "tune it on hardware" got converted
  into a falsifiable test during discussion** — restore is a first-frame
  assertion, the modifier release rides a named seam, degraded caps are pinned
  by a device-D test, F5 gets its own guard. The three items left for hardware
  (D-15-18) are exactly the residue: things a test cannot judge because they
  are about how something *reads*, not whether it's correct.
- **Two clocks moving at once is new to this phase.** No other raised surface
  has the system IME and the app's own 200ms controller both animating the
  same geometry simultaneously — D-15-05/06/19 all resolve to "one rule, no
  new state," but whether it *reads* as one motion is D-15-18's second
  hardware item, not something arithmetic can answer.

</specifics>

<deferred>
## Deferred Ideas

- **Per-pad raised-keyboard height (reversing D-13-14/D-13-15)** — rejected in
  D-15-01's discussion; would fork `summonSurfaceHeight`, pinned by five-device
  discriminator tests.
- **Content in the 183dp dead band** (recent keys, a shortcut strip, a status
  line) — a new capability, not a clarification of this phase; candidate for
  v1.2 if the empty band reads badly on hardware (D-15-18 item 1).
- **The generic `SafeArea` source guard** — reassigned from Phase 15 to Phase
  18 (D-15-13); read the correction in `13-summon-shell-bar/deferred-items.md`
  first, and do not re-add `expectFooterAboveBar` (now at
  `summon_shell_test.dart:942-950`, not `:817-825`).
- **Lifecycle-aware modifier release** (app backgrounded/paused with a
  modifier locked) — filed as a future requirement beside `KBDF-01` in
  `REQUIREMENTS.md`'s Future section (D-15-17). Pre-existing on both shipped
  surfaces today; `CONN-07 release_all` is the backstop.
- **A locked-modifier indicator on the summon bar** (`KBDF-01`, already in
  REQUIREMENTS' Future section) — unchanged by this discussion.
- **Split-view layout rethink** (a permanent bottom pane switchable between
  trackpad and keyboard, replacing the raise-in-place overlay) —
  `.planning/notes/2026-08-24-redesign-idea-phase-14.md`, raised during Phase
  14's hardware checkpoint, explicitly scoped to a future milestone (it would
  change the host shape the whole v1.1 milestone is built on). Not evaluated
  in this discussion; noted so it isn't lost.

### A pre-existing bug, found during this discussion, deliberately not fixed here

**Two live `KeyboardInputController`s are reachable in the shipped app TODAY,
with no involvement from Phase 15, the summon bar, or the shell-scope
keyboard.** Independently confirmed twice during verification, with concrete
file:line evidence:

- **Path:** Hub → tap the Keyboard tile (its `BubbleScaffold` shows the
  floating trackpad bubble, `showBubble` defaulting true) → tap the bubble to
  expand `FloatingTrackpadWindow` → tap its "⤢" header button
  (`floating_trackpad_window.dart:276`, wired to `onExpandFull`) →
  `BubbleScaffold._openFullTrackpad` (`bubble_scaffold.dart:113-121`) calls
  `pushGuarded(context, const BubbleScaffold(showBubble: false, body:
  TrackpadScreen()))` — a **second** `Navigator.push` via `pushGuarded`'s
  plain `MaterialPageRoute` (`summon_back_guard.dart:69-71`, `maintainState`
  defaulting `true`) — **stacked on top without popping** the still-mounted
  Keyboard route.
- **Consequence:** `KeyboardScreen`'s State — its own `KeyboardInputController`
  and `FocusNode('keyboard-screen-ime')` (`keyboard_screen.dart:79,89,125`) —
  stays alive underneath while the newly pushed `TrackpadScreen`'s docked
  `KeyboardPanel` constructs a **second** `KeyboardInputController` fed by
  `TrackpadScreen`'s own `FocusNode('hidden-ime')`
  (`trackpad_screen.dart:69`, `keyboard_panel.dart:121,172`). This is D-13-04's
  named defect ("a Shift locked... stays physically held on the PC with no
  chip anywhere to release it"), reachable in the shipped app right now.
- **Why it's not fixed here:** it is not SURF-02/03/04 or SAFE-01. D-15-15's
  new mount-depth counter does not close it — that counter only gates the
  *bar's* keyboard icon, and neither `KeyboardScreen` nor `KeyboardPanel`
  registering with a shared counter would itself refuse a second
  construction. **The exact code that makes this path reachable —
  `FloatingTrackpadWindow`'s "⤢" button and `BubbleScaffold` itself — is
  deleted outright by Phase 16 (RET-01)**, closing this path within the
  milestone regardless of anything Phase 15 does.
- **Owner decision (this discussion):** log it, do not touch it. If Phase 16
  slips or the path is hit in dogfooding before it lands, this section is the
  evidence trail to act on.

</deferred>

---

*Phase: 15-Raised Keyboard*
*Context gathered: 2026-08-25*
