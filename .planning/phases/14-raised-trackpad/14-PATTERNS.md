# Phase 14: Raised Trackpad - Pattern Map

**Mapped:** 2026-08-15
**Files analyzed:** 9 (2 new, 7 modified)
**Analogs found:** 9 / 9 (one partial — multi-pointer test synthesis has no in-tree analog)

All paths are repo-relative from `app/remote_control/` unless prefixed otherwise.
This phase has **no RESEARCH.md** by design (ROADMAP records the gesture rule as
already implemented here). Every pattern below is a real in-tree excerpt.

---

## File Classification

| New/Modified File | Role | Data Flow | Closest Analog | Match Quality |
|-------------------|------|-----------|----------------|---------------|
| **NEW** `lib/trackpad/summon_trackpad.dart` | component (content composition) | event-driven (pointer) | `lib/trackpad/floating_trackpad_window.dart:194-238` | exact (same composition, same size class) |
| **NEW** `test/shell/summon_trackpad_test.dart` (+ SUM-06 30x, keep-awake, swap-cycle cases) | test | request-response / event-driven | `test/shell/summon_shell_test.dart` + `test/shell/summon_test_harness.dart` + `test/trackpad/trackpad_core_test.dart:157-190` | exact (shell harness) / partial (multi-pointer) |
| `lib/shell/summon_handle.dart` | component (chrome) | event-driven | `lib/trackpad/floating_trackpad_window.dart:240-286` (`_header()` Row: sibling recognizer + pill in `Expanded(Center(...))`) | exact |
| `lib/shell/summon_surface.dart` | component (slab) | request-response | itself `:107-115` — branch the existing `Expanded(SizedBox.shrink())` slot on `kind` | in-place |
| `lib/shell/summon_geometry.dart` | config (constants) | — | itself `:106-130` — the honesty-comment template | in-place |
| `lib/trackpad/trackpad_core.dart` | service/state (hot path) | event-driven | itself `:197-211` (`dispose()`) — extract to shared private flush; `TrackpadDriver.reset()` `trackpad_driver.dart:167-180` | in-place |
| `lib/shell/summon_shell.dart` | provider/host | event-driven | itself `:286-290` (`_onRaiseStatus`) and `:493` (`SummonSurface(kind: rendered, ...)`) | in-place |
| **NEW/OPT** `test/gesture_ancestor_guard_test.dart` | test (source guard) | batch (file scan) | `test/push_sites_guard_test.dart:1-62` | exact |
| `lib/trackpad/mouse_buttons.dart` | component | request-response | **no change** — `height: 56` is already a supported parameter (`:43`, `:48-51`) | n/a — do not edit |

---

## Pattern Assignments

### `lib/trackpad/summon_trackpad.dart` — NEW (component, event-driven)

**Analog:** `lib/trackpad/floating_trackpad_window.dart` — the closest prior art
in the tree (338dp card vs the new 336dp slab, identical internal split).
**Copy the shape, never import the file** (Phase 16 deletes it).

**Parent-owned drag-lock notifier — ownership + injection seam**
(`floating_trackpad_window.dart:85-89, 115-118, 129-144`):

```dart
  /// Test seam: inject the drag-lock notifier so a test can drive the inline
  /// pill without a live gesture. When null the window owns (and disposes) its
  /// own notifier and passes it to [TrackpadCore].
  @visibleForTesting
  final ValueNotifier<bool>? dragLock;

  /// Test seam: forwarded to [TrackpadCore] so tests inject a spy instead of
  /// the wakelock platform singleton.
  @visibleForTesting
  final KeepAwake? keepAwake;
// ...
  late final ValueNotifier<bool> _dragLock;
  bool _ownsDragLock = false;

  @override
  void initState() {
    super.initState();
    if (widget.dragLock != null) {
      _dragLock = widget.dragLock!;
    } else {
      _dragLock = ValueNotifier<bool>(false);
      _ownsDragLock = true;
    }
  }

  @override
  void dispose() {
    if (_ownsDragLock) _dragLock.dispose();
    super.dispose();
  }
```

**Core composition pattern — `Expanded(TrackpadCore)` above a fixed
`MouseButtonsBar(height: 56)`** (`floating_trackpad_window.dart:211-236`).
Phase 14 drops the `ClipRRect`/`Container` card chrome (UI-SPEC § Non-Goals) and
keeps only the inner `Column`:

```dart
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _header(),
            // The SAME hot-path engine the full screen mounts → cursor parity
            // by construction (SC2). HitTestBehavior.opaque (from 08-02) keeps
            // surface touches from bubbling to the header.
            Expanded(
              child: TrackpadCore(
                authed: widget.authed,
                dragLock: _dragLock,
                keepAwake: widget.keepAwake,
                // 22px window-surface dot grid (Prototype line 405).
                dotTile: kTrackpadDotTileWindow,
              ),
            ),
            // L/M/R buttons (PAD-02), muted when not authed ("muted, not red").
            // 56px window bar (Prototype line 412) vs the 64px full-screen bar.
            MouseButtonsBar(
              onPress: widget.onMouseButton,
              enabled: widget.authed,
              height: 56,
            ),
          ],
        ),
```

Note this analog already uses `dotTile: kTrackpadDotTileWindow` (22) — UI-SPEC D1
resolves to the same value, so this line is copied verbatim.

**`authed` read pattern — value-equal provider watch at the CONTENT, never at the
shell** (`lib/trackpad/trackpad_screen.dart:141-145`; UI-SPEC § Geometry rule 3
requires this exact shape via a `Consumer` inside the content subtree):

```dart
    // Transition-only snapshot (value-equal): rebuilds on lifecycle changes,
    // NEVER on the move path (Phase-2 invariant, RESEARCH Pitfall 9).
    final status = ref.watch(connectionStatusProvider);
    final authed = status.chip == ChipStatus.connected;
```

**`onMouseButton` wiring:** `FloatingTrackpadWindow` takes it as an injected
callback (`:78-79`) because its parent scaffold owns the service. The raised
trackpad has no such parent — read the service the way `TrackpadCore` does
(`trackpad_core.dart:139`, `ref.read(connectionServiceProvider)`) and send
`ClickMsg`, or keep the injected-callback seam for testability. Either is
consistent with the tree.

**The drag-lock pill widget to re-home** (`floating_trackpad_window.dart:289-320`)
— copy this class into the new file with three changes: `horizontal: 10` → `12`
(UI-SPEC § Spacing), **drop the `FittedBox` wrapper** at `:265-268` (CR-3), and
promote `'Drag locked'` to a named `const String` (Copywriting Contract):

```dart
class _WindowDragLockPill extends StatelessWidget {
  const _WindowDragLockPill({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: kSurface,
        border: Border.all(color: kAccent),
        borderRadius: BorderRadius.circular(999),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Symbols.lock_rounded, size: 12, color: kAccent),
          SizedBox(width: 4),
          Text(
            'Drag locked',
            style: TextStyle(
              color: kText, fontSize: 12, fontWeight: FontWeight.w400),
          ),
        ],
      ),
    );
  }
}
```

**Key-const convention** (`floating_trackpad_window.dart:57-61`) — a public
`const Key` per test-reachable node, with the doc comment naming what it is:

```dart
/// Key on the inline header drag-lock pill (visible only while locked).
const Key kWindowDragLockPillKey = Key('window-drag-lock-pill');
```

---

### `lib/shell/summon_handle.dart` (component/chrome, event-driven)

**Analog for the recognizer:** `floating_trackpad_window.dart:243-272` — the
`Row` whose first child is the recognizer and whose pill rides an `Expanded`
sibling. **This is the sibling-not-ancestor rule stated as source geometry.**

```dart
      child: Row(
        children: [
          // The ⠿ drag handle — its OWN GestureDetector (a SIBLING of the core
          // Listener below, never an ancestor). A pan here moves + clamps the
          // window; a touch on the surface never reaches this detector.
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onPanStart: _onPanStart,
            ...
          ),
          // The inline drag-lock pill — visible ONLY while the core reports a
          // drag-lock (localized rebuild; the surface never rebuilds off it).
          Expanded(
            child: Center(
              child: ValueListenableBuilder<bool>(
                valueListenable: _dragLock,
                builder: (context, locked, _) => locked
                    ? const FittedBox(
                        fit: BoxFit.scaleDown,
                        child: _WindowDragLockPill(key: kWindowDragLockPillKey),
                      )
                    : const SizedBox.shrink(),
              ),
            ),
          ),
```

Phase 14's band differs in three pinned ways (UI-SPEC § The handle band):
`onTap` instead of pan; the pill is wrapped in `IgnorePointer` and takes the
RIGHT `Expanded` with a matching empty `Expanded` on the LEFT to preserve the
target's `Rect`; no `FittedBox`.

**The existing 48x48 target Phase 14 attaches to** (`summon_handle.dart:59-79`):

```dart
    return SizedBox(
      key: kSummonHandleKey,
      height: kSummonHandleBandHeight,
      width: double.infinity,
      child: Center(
        child: Semantics(
          label: kSummonHandleLabel,
          child: const SizedBox(
            // Square: the band's height is also the app's 48dp touch-target
            // floor, so the target is the band height on both axes.
            width: kSummonHandleBandHeight,
            height: kSummonHandleBandHeight,
            child: Icon(
              Symbols.drag_handle_rounded,
              size: kSummonGlyphSize,
              color: kMuted,
            ),
          ),
        ),
      ),
    );
```

Changes: `Center` → `Row` of `[Expanded, Semantics(...), Expanded]` (equal flex
preserves the identical rect), `Semantics(button: true, ...)`, and the child
becomes `GestureDetector(behavior: HitTestBehavior.opaque, onTap: ...)`.
The dismiss call is `SummonScope.of(context).lower()` — `lower()` is at
`lib/shell/summon_scope.dart:186`.

**The library doc already states this phase's rule** (`summon_handle.dart:19-28`)
— the new doc must supersede "In Phase 13 this widget has no gesture recognizer
at all" (`:11-17`) rather than leave it contradicting the code.

---

### `lib/shell/summon_surface.dart` (component/slab, request-response)

**Analog:** itself. The slot to fill is `:107-115`:

```dart
          child: Padding(
            padding: EdgeInsets.only(top: kSummonHairline),
            child: Column(
              children: [
                SummonHandle(),
                Expanded(child: SizedBox.shrink()),
              ],
            ),
          ),
```

Branch the `Expanded`'s child on `kind` (the field's doc at `:65-70` already says
"Phases 14 and 15 branch their content on it"). The `const` on the `DecoratedBox`
at `:93` must drop, and `MediaQuery.removePadding` at `:86-88` stays (its 20-30
line rationale is load-bearing for Phase 15).

---

### `lib/shell/summon_geometry.dart` (config)

**Analog:** the honesty-comment block immediately above the constant
(`:106-130`) is the template the rewritten doc comment must match:

```dart
// ── The two surface heights ──────────────────────────────────────────────
//
// HONESTY ABOUT THE NUMBERS: every constant above is REAL — it is what the
// chrome actually lays out with, and each is fixed by 13-UI-SPEC. The two
// numbers below are NOT. They are declared design choices tuned on hardware at
// this phase's UAT (D-13-09, D-13-14), and a later reader must not treat them
// as arithmetic and go looking for the formula that produced them. There is no
// such formula. What IS arithmetic is the clamp they pass through —
// [summonSurfaceHeight] — and that is shared by both.

/// The raised trackpad surface's height — a **design choice**, not a derived
/// number (D-13-14).
///
/// 280 is what "standard Android IME height" means, ...
const double kSummonTrackpadHeight = 280;
```

The whole doc block `:117-130` (including the now-obsolete "CR-3, the number
Phase 14 inherits" paragraph, which reads as an open question) is replaced;
`summonSurfaceHeight` `:219-225` and `summonSurfaceContentHeight` `:233-236` are
**not touched** — they recompute automatically.

---

### `lib/trackpad/trackpad_core.dart` (service/state, event-driven)

**Analog:** its own `dispose()` (`:197-211`) — the method whose body becomes the
shared idempotent private flush that `dismissed()` also calls:

```dart
  @override
  void dispose() {
    _changesSub?.cancel();
    // CR-01: if drag-lock is engaged and the session is still live (the surface
    // was popped/collapsed mid-drag), the PC's left button stays held —
    // _driver.dispose() deliberately sends nothing. Flush the owed drag end
    // here first, on a live socket only (a dropped session was freed by
    // CONN-07 release_all). This fires on both window collapse AND screen pop.
    if (_driver.dragLocked && _service.isAuthed) {
      _service.sendReliable(const DragMsg(action: 'end', button: 'left'));
    }
    _driver.dispose();
    _keep.release();
    super.dispose();
  }
```

**Confirmed: `TrackpadDriver.dispose()` deliberately sends nothing**
(`lib/trackpad/trackpad_driver.dart:182-187`):

```dart
  /// Permanently stops the driver: no callback fires after this.
  void dispose() {
    _disposed = true;
    _momentumGen++;
    _longPressGen++;
  }
```

**The `reset()` UI-SPEC CR-2 requires the shared flush to also call**
(`trackpad_driver.dart:167-180`) — clears the lock, notifies the pill down, sends
nothing:

```dart
  /// Disconnect hygiene (D-12-adjacent): cancels the momentum loop and any
  /// pending long-press, clears drag-lock (notifying the pill down), and
  /// resets the classifier via the [onReset] hook. Sends NOTHING — the
  /// server's held state is CONN-07 `release_all`'s job, and there is no
  /// live session to send on anyway.
  void reset() {
    _momentumGen++;
    _longPressGen++;
    if (_dragLocked) {
      _dragLocked = false;
      _onDragLockChanged(false);
    }
    _onReset?.call();
  }
```

Note `reset()` is **already idempotent** on the lock (guarded by `if
(_dragLocked)`), so `_flush()` inherits idempotence for free once the send is
inside the same `if (_driver.dragLocked && _service.isAuthed)` guard. The
`TrackpadCoreState` class is **already public** (`:108-110`) precisely so a
parent can reach it by `GlobalKey` — the doc comment says so:

```dart
/// Public so a parent (e.g. the floating window) may read [dragLocked] via a
/// [GlobalKey] if it does not own the notifier itself.
class TrackpadCoreState extends ConsumerState<TrackpadCore> {
```

**The keep-awake acquire this phase must NOT move** (`:191-194`):

```dart
    // Keep the screen awake so it never dims mid-drag (D-14: ref-counted so a
    // Presenter -> window -> back excursion never drops the other's hold —
    // Pitfall 4/8). This core is the SOLE owner of the hold.
    _keep.acquire();
```

**The raw `Listener` that must never sit under a recognizer** (`:236-267`) and
the childless non-hit-testing `CustomPaint` + `IgnorePointer` rule it documents —
read once, add nothing inside it.

---

### `lib/shell/summon_shell.dart` (provider/host, event-driven)

**D-14-12 unmount hook — the existing method to extend** (`:286-290`):

```dart
  void _onRaiseStatus(AnimationStatus status) {
    if (status == AnimationStatus.dismissed && _rendered != null) {
      setState(() => _rendered = null);
    }
  }
```

**D-14-13 swap-start flip — already what ships** (`:486-495`); no change needed,
`SummonSurface(kind: rendered, height: slab)` takes the new kind immediately
while only `slab` lerps:

```dart
                        return AnimatedBuilder(
                          animation: _curvedRaise,
                          builder: (context, child) => Transform.translate(
                            offset: Offset(0, (1 - _curvedRaise.value) * slab),
                            child: child,
                          ),
                          child: SummonSurface(kind: rendered, height: slab),
                        );
```

**The two — and only two — dismiss-seam call sites** (`:237` lower, `:264` swap):

```dart
      if (showing != null) _controller.onSurfaceDismissed?.call(showing);
      unawaited(_raise.reverse());
...
    _controller.onSurfaceDismissed?.call(showing);
    setState(() => _rendered = raise.surface);
```

The seam's contract (`lib/shell/summon_scope.dart:106-129`) already names
`TrackpadCoreState.dismissed()` as this phase's consumer — do not add a third
firing site.

**Cached-child rule** (`:468-472`): the OUTER `AnimatedBuilder` is `_swap`, so
through a plain raise the slab is built **once**. New content must not introduce
a per-frame rebuild here.

---

### `test/shell/summon_trackpad_test.dart` — NEW (test)

**Harness analog:** `test/shell/summon_test_harness.dart` — import it; do not
re-roll doubles.

- `installSummonTestPlatforms()` (`:184-188`) — installs `NoopWakelock` +
  in-memory prefs. Call from `setUp`.
- `pumpShell(t, nav: ..., service: ...)` (`:215-228`) — pumps the **real** shell
  at `MaterialApp.builder`.
- `driveView(t, size:, top:, bottom:, ime:)` (`:139-155`) — the viewport driver.
  **CR-3: any test that renders the pill must drive the 411dp reference
  viewport.**
- `availableOf(...)` / `summonSurfaceHeightFor(...)` (`:164-181`) — the
  **compute-from-driven-metrics** idiom CR-4's `contentHeight − 56 > 0`
  assertion must use. The header states why: *"an expectation that simply called
  the production function would pass for any formula"* (`:13-17`).
- `RecordingService` (`:80-99`) — settable `authed` flipping both `isAuthed` and
  `chipStatus`.

**Keep-awake spy analog** (`test/trackpad/trackpad_core_test.dart:114`, and the
4-quadrant runner at `:157-181`) — the exact seam D-14-16 needs:

```dart
      final keep = KeepAwake(enable: () async {}, disable: () async {});
      ...
        TrackpadCore(authed: true, dragLock: dragLock, keepAwake: keep),
```

For the Presenter-hold assertion use `keep.acquire()` before the raise and assert
`keep.activeCount` returns to **1**, not 0 (`lib/widgets/keep_awake.dart:44`
exposes `activeCount`).

**Flush-assertion analog** (`trackpad_core_test.dart:157-190`) — the
`runQuadrant` helper shape, including the unmount-by-`pumpWidget(const SizedBox())`
trick and the `whereType<DragMsg>().where((m) => m.action == 'end' && m.button ==
'left')` filter. CR-2's swap-cycle assertion ("exactly one `DragMsg(end,left)`")
is the same filter with a `.length` of 1.

**Timing-assertion analog:** `test/shell/summon_motion_test.dart:1-30` header
contract + the explicit `await t.pump(Duration(...))` marks at `:145-203`.
`pumpAndSettle` is banned for timing (harness `:210-213` states the one legal
navigation-settling exception).

**Header contract block analog:** `test/shell/summon_shell_test.dart:1-30` — a
numbered list where each entry states the requirement AND the wrong
implementation it discriminates against. D-14-11 requires SUM-06's falsifiable
form to live here and in the test name.

**GAP — no in-tree analog for multi-finger widget-level pointer synthesis.** The
only widget-level gesture driver in the tree is single-pointer
(`trackpad_core_test.dart:122`, `trackpad_screen_test.dart:243`):

```dart
      final gesture = await t.startGesture(const Offset(150, 300));
      await gesture.moveBy(const Offset(40, 0));
      await gesture.up();
      // Flush the armed (then disarmed) long-press one-shot Timer.
      await t.pump(const Duration(seconds: 1));
```

The 30x two-finger loop must use `t.startGesture(offset, pointer: N)` with
distinct pointer ids — a new construction. Note the trailing
`await t.pump(const Duration(seconds: 1))` **long-press timer drain** in the
excerpt: omit it per-iteration and the 30x loop leaks 30 pending timers.

---

### `test/gesture_ancestor_guard_test.dart` — NEW/optional (test, batch)

**Analog:** `test/push_sites_guard_test.dart:1-62` — the house source-scanning
guard idiom, complete with the four conventions to copy: a `RegExp` with a
leading character class (not `contains`), skipping `//` lines before scanning, a
**path-prefix** allowlist (never line numbers — "which drifts on the next edit"),
and a written reason string per entry:

```dart
/// Directories under `lib/` exempt from the ban, each with the reason it is
/// exempt. Prefix-matched against the forward-slash-normalised path, so an
/// edit inside an exempt file can never invalidate the entry.
const Map<String, String> kPushSitesGuardExemptPrefixes = <String, String>{
  'lib/shell/': 'holds pushGuarded — the one sanctioned construction site',
};

/// Individual `lib/…/foo.dart:<line>` exceptions, each with a written reason.
const Map<String, String> kPushSitesGuardAllowlist = <String, String>{};
```

Siblings with the same shape: `test/icons_guard_test.dart`,
`test/theme_tokens_guard_test.dart`.

---

## Shared Patterns

### Library doc block as contract
**Source:** `lib/shell/summon_surface.dart:1-49`, `lib/shell/summon_handle.dart:1-36`,
`lib/trackpad/trackpad_core.dart:1-37`
**Apply to:** every file this phase creates or substantially edits.
Every `lib/shell/` and `lib/trackpad/` file opens with a `library;`-terminated doc
comment carrying: the requirement ids, the decision ids (`D-13-07`), `# ` headed
sections for each non-obvious rule, and an explicit "recorded so nobody
'improves' it later" rationale list. `summon_surface.dart:34-48` is the
four-numbered-reasons template.

### Named consts, public iff a test asserts them
**Source:** `lib/shell/summon_handle.dart:44-50`, `floating_trackpad_window.dart:54-61`
```dart
/// Key on the 48dp band.
const Key kSummonHandleKey = Key('summon-handle');

/// The handle's screen-reader name. ...
const String kSummonHandleLabel = 'Dismiss';

/// The fixed header-bar height in logical pixels (holds the ~48px icon buttons).
const double _kHeaderHeight = 48;
```
Public `kFoo` when a test reads it, private `_kFoo` otherwise. No inline copy
literals — the pill's `'Drag locked'` must be promoted on the move.

### `@visibleForTesting` constructor seams
**Source:** `lib/trackpad/trackpad_core.dart:82-91`, `floating_trackpad_window.dart:85-94`
```dart
  /// Test seam: inject a driver so `dragLocked` can be set by hand (the CR-01
  /// 4-quadrant test). Production callers pass none → the real driver wired to
  /// the service is built.
  @visibleForTesting
  final TrackpadDriver? driver;
```
Nullable field, `@visibleForTesting`, doc naming the test it serves, and
`widget.x ?? realThing` at the use site (`trackpad_core.dart:140, 156, 160`).

### Localised-rebuild drag-lock plumbing
**Source:** `trackpad_core.dart:167` (drive) + `floating_trackpad_window.dart:260-271` (read)
**Apply to:** the new content widget and the handle band.
`onDragLockChanged: (locked) => widget.dragLock.value = locked` on the driver;
`ValueListenableBuilder<bool>` at the pill. The `Listener` subtree never rebuilds
off it.

### Muted-not-red offline gate
**Source:** `floating_trackpad_window.dart:229-233` (`enabled: widget.authed`),
`mouse_buttons.dart:48-51`
**Apply to:** `MouseButtonsBar` on the raised surface. Never `kError`.
`buttonMinHeight = height - 16` is written for exactly the 56 → 40 case:
```dart
    // The per-button touch floor tracks the bar height minus the 16px vertical
    // padding (64→48 unchanged; 56→40 for the window bar) so a shorter bar has
    // no RenderFlex overflow.
    final buttonMinHeight = height - 16;
```
CR-1 forbids editing this file.

---

## No Analog Found

| File / concern | Role | Data Flow | Reason |
|----------------|------|-----------|--------|
| Two-finger (multi-pointer) widget-test synthesis for the 30x SUM-06 loop | test | event-driven | The tree has **zero** widget-level multi-pointer gestures — `grep "pointer:"` across `test/` returns only a prose comment in `gesture_classifier_test.dart:254`. Two-finger behaviour is unit-tested against the pure classifier, never through a widget. New construction: `t.startGesture(o, pointer: N)`. Follow `trackpad_core_test.dart:122-128` for the single-pointer half and the timer drain. |
| `TrackpadCoreState.dismissed()` public instance method | service/state | event-driven | `TrackpadCoreState` currently exposes only the `dragLocked` getter (`trackpad_core.dart:134`). No existing "external lifecycle nudge" method exists on any State in the tree to copy — but `dispose()` `:197-211` is the exact body to factor into the shared `_flush()`. |
| Shell → content-state reach (`GlobalKey` vs registration) | provider | event-driven | UI-SPEC D3 leaves the shape open. Nearest in-tree precedent is the `GlobalKey` route the `TrackpadCoreState` doc at `:108-110` was written for. Constraint: the content widget's position and type must not change between rebuilds, or the keep-awake hold churns. |

---

## Metadata

**Analog search scope:** `app/remote_control/lib/{shell,trackpad,widgets}/`,
`app/remote_control/test/{,shell,trackpad}/`
**Files read in full:** 5 (`floating_trackpad_window.dart`, `trackpad_core.dart`,
`summon_handle.dart`, `summon_surface.dart`, `keep_awake.dart`)
**Files read by targeted range:** 8
**Pattern extraction date:** 2026-08-15
