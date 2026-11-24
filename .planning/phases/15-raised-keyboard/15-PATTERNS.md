# Phase 15: Raised Keyboard - Pattern Map

**Mapped:** 2026-11-10
**Files analyzed:** 19 (5 new, 14 modified) + 2 frozen suites
**Analogs found:** 19 / 19 (three partial — see § No Analog Found)

All paths are repo-relative from `app/remote_control/` unless prefixed otherwise.
Every excerpt below is a real in-tree excerpt read this session; line numbers are
current as of the mapping date. Where `15-CONTEXT.md`, `15-RESEARCH.md` and
`15-UI-SPEC.md` disagree on a name or a shape, **UI-SPEC is the latest and is
followed here**, and the disagreement is called out in § Planner Flags.

---

## File Classification

| New/Modified File | Role | Data Flow | Closest Analog | Match Quality |
|-------------------|------|-----------|----------------|---------------|
| **NEW** `lib/keyboard/keyboard_deck.dart` | component (shared stateless tree) | event-driven (injected callbacks) | `lib/keyboard/keyboard_panel.dart:296-375, 439-454` + `lib/keyboard/keyboard_screen.dart:204-233, 275-333` (the two trees it is extracted from) | exact (it IS these two, parameterised) |
| **NEW** `lib/keyboard/summon_keyboard.dart` — transient mount `SummonKeyboard` | component (content composition) | event-driven | `lib/trackpad/summon_trackpad.dart:139-287` | exact (same slot, same seam, same tooltip wall) |
| **NEW** `lib/keyboard/summon_keyboard.dart` — persistent host + `SummonKeyboardScope` | provider (inherited scope + resource owner) | event-driven | `lib/shell/summon_scope.dart:228-269` (`SummonScope`) + `lib/keyboard/keyboard_screen.dart:74-143, 164-174` (resource ownership) | role-match (two analogs composed) |
| `lib/keyboard/keyboard_screen.dart` | component (screen) | event-driven | itself `:275-333` — swap the inline tree for a `KeyboardDeck` call | in-place |
| `lib/keyboard/keyboard_panel.dart` | component (docked panel) | event-driven | itself `:439-454` — swap for a `KeyboardDeck` call; `:228-251` gains the depth edge | in-place |
| `lib/keyboard/key_rows.dart` (third prefs key, notifier, provider, app-start cache; one-line `semanticLabel`) | store + provider | CRUD (prefs) | itself `:318-353` (`panelPadStoreProvider` / `PanelPadNotifier` / `panelPadProvider`) + `lib/settings/haptics.dart:99-125` (cache) | exact |
| `lib/keyboard/key_pads.dart` (promote two private consts) | config (constants) | — | itself `:113, :149, :161-162` | in-place |
| `lib/keyboard/keyboard_input_controller.dart` (doc comment at `:141-142`; UI-SPEC item 7) | service/state | event-driven | itself `:122-146` | in-place |
| `lib/shell/summon_shell.dart` (host wrapper; fill slot 3) | provider/host | event-driven | itself `:400-404` (`SummonScope` wrap) and `:455-461` (slot 3) | in-place |
| `lib/shell/summon_scope.dart` (keyboard mount-depth counter) | store (plain controller) | event-driven | itself `:90-96, :136-144, :204-216` (`_suppressDepth`) | exact |
| `lib/shell/summon_surface.dart` (keyboard branch; corrected F5 doc) | component (slab) | request-response | itself `:167-171` (the branch) and `:40-50` (the doc to correct) | in-place |
| `lib/shell/summon_bar.dart` (BAR-03 predicate, depth gate) | component (chrome) | event-driven | itself `:161-174` | in-place |
| `lib/main.dart` (bind the pad cache) | config (app root wiring) | — | itself `:56-66` (`bindHapticsCache` / `bindBeacons`) | exact |
| **NEW** `test/shell/summon_keyboard_test.dart` | test | event-driven / request-response | `test/shell/summon_trackpad_test.dart:283-332, 589-669` + `test/keyboard/keyboard_panel_test.dart:130-152` | exact |
| **NEW** `test/hidden_ime_mount_guard_test.dart` | test (source guard) | batch (file scan) | `test/gesture_ancestor_guard_test.dart:85-282` | exact |
| **NEW** `test/keyboard/keyboard_deck_test.dart` | test | event-driven | `test/keyboard/pad_widgets_test.dart:25-91` | role-match |
| `test/shell/summon_test_harness.dart` (counting + slow `PrefsKv` fakes; overrides) | test (harness) | — | itself `:71-83` (`FakePrefsKv`), `:247-286` (`summonHost` / `pumpShell`) | in-place |
| `test/shell/summon_bar_focus_gate_test.dart` (extend) | test | event-driven | itself `:63-118` (helpers) and header entry 7 (`:27-31`) | in-place |
| `test/shell/summon_motion_test.dart` (extend, D-15-19) | test | event-driven | itself `:221-275` (swap frame loop) | in-place |
| `test/keyboard/key_pads_store_test.dart` (extend, prefs isolation) | test | CRUD | itself `:20-30, :84-88` | in-place |
| `test/keyboard/keyboard_panel_test.dart`, `test/keyboard/keyboard_screen_test.dart` | test | — | **FROZEN** (D-15-12) — assertions byte-identical; finder re-points recorded with reason | do not edit assertions |

---

## Pattern Assignments

### `lib/keyboard/summon_keyboard.dart` — the TRANSIENT mount (component, event-driven)

**Analog:** `lib/trackpad/summon_trackpad.dart`. Copy the State shape literally;
this is the file 14-02 fixed "as a latent Phase-15 bug".

**Imports pattern** (`summon_trackpad.dart:95-106`) — relative imports inside
`lib/`, `package:` only for third parties and `remote_protocol`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:remote_protocol/remote_protocol.dart';

import '../net/connection_providers.dart';
import '../net/connection_service.dart';
import '../settings/haptics.dart';
import '../shell/summon_scope.dart';
import 'dot_grid.dart';
import 'mouse_buttons.dart';
import 'trackpad_core.dart';
```

**Seam registration — fields** (`summon_trackpad.dart:154-161`):

```dart
  /// The registered handler, stored so [dispose] can compare by **identity**.
  /// A fresh tear-off would be a different object every time it is written.
  late final void Function(SummonSurfaceKind) _handler = _onSurfaceDismissed;

  /// The shell controller, cached at registration so [dispose] needs no
  /// inherited lookup (illegal that late in the lifecycle).
  SummonShellController? _controller;
  bool _registered = false;
```

**Seam registration — `didChangeDependencies` behind the one-shot flag**
(`summon_trackpad.dart:169-180`):

```dart
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Registered HERE, not in initState: `SummonScope.of` is an inherited
    // lookup and inherited widgets are unreachable from `initState`. This is
    // the same reason `SummonBackGuard` registers its guard id from
    // `didChangeDependencies` (summon_scope.dart:149-151). The flag keeps it to
    // once — `didChangeDependencies` runs again on any dependency change.
    if (_registered) return;
    _registered = true;
    _controller = SummonScope.of(context)..onSurfaceDismissed = _handler;
  }
```

**The handler branches on the outgoing kind** (`summon_trackpad.dart:182-188`).
Phase 15's version tests `SummonSurfaceKind.keyboard` and calls the HOST's
`controller.dismissed()` (SAFE-01), `focusNode.unfocus()` (D-15-06), and — per
UI-SPEC "Seven things" item 7 — the IME buffer purge:

```dart
  void _onSurfaceDismissed(SummonSurfaceKind outgoing) {
    if (outgoing != SummonSurfaceKind.trackpad) return;
    _coreKey.currentState?.dismissed();
  }
```

**Identity-guarded de-registration** (`summon_trackpad.dart:190-204`) — copy
verbatim, including the comment's reasoning:

```dart
  @override
  void dispose() {
    // De-register ONLY if the seam still holds OUR handler. The identity guard
    // is a latent Phase-15 bug fix, not a style point: on a swap Flutter runs
    // the INCOMING widget's `didChangeDependencies` before the OUTGOING
    // widget's `dispose`, so an unconditional clear here would erase the raised
    // keyboard's freshly-registered handler the instant the trackpad went away
    // — and a Shift left locked on the PC would have no chip to release it.
    final controller = _controller;
    if (controller != null &&
        identical(controller.onSurfaceDismissed, _handler)) {
      controller.onSurfaceDismissed = null;
    }
    super.dispose();
  }
```

**`authed` read at the CONTENT, never at the shell** (`summon_trackpad.dart:217-221`):

```dart
    // Transition-only snapshot (value-equal): rebuilds on lifecycle changes,
    // NEVER on the move path (Phase-2 invariant, research P9). Read at the
    // CONTENT — see library doc rule 3.
    final status = ref.watch(connectionStatusProvider);
    final authed = status.chip == ChipStatus.connected;
```

**`TooltipVisibility(visible: false)` wrapper + its comment register**
(`summon_trackpad.dart:223-245`). UI-SPEC CR-1 makes this binding and puts it
OUTSIDE `KeyboardDeck`. Copy the comment's structure (what throws, why this mount
and not the other two, the two rejected alternatives):

```dart
    // TOOLTIPS ARE OFF ON THIS MOUNT, and it is a correctness fix rather than
    // a taste call. `MouseButtonsBar`'s per-button `Tooltip` builds a
    // `RawTooltip`, which asserts "No Overlay widget found" unless an
    // `Overlay` is an ancestor. Both existing mounts sit under a route, so the
    // Navigator's overlay serves them; this one does NOT — `SummonShell` is
    // installed at `MaterialApp.builder`, so the surface layer is a SIBLING of
    // the Navigator and nothing above it is an `Overlay`. Without this wrapper
    // the raised trackpad throws on its first frame.
    // ...
    return TooltipVisibility(
      visible: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
```

**Paging callbacks stay per-mount (D-15-09)** — copy the two handlers from
`keyboard_screen.dart:182-202`, retargeted to `summonPadProvider` and the host's
focus node, and **minus** `_padRestoreDone` (research §R3.4):

```dart
  void _onPageChanged(int i) {
    _padRestoreDone = true; // user (or restore) navigation wins over a late load
    ref.read(keyboardPadProvider.notifier).set(KeyboardPad.values[i]);
    if (i == KeyboardPad.type.index) {
      _imeFocusNode.requestFocus();
    } else {
      _imeFocusNode.unfocus();
    }
    setState(() => _currentPage = i);
  }

  /// Tab tap: haptic + 200ms ease page animation (UI-SPEC §Bottom tab bar);
  /// [_onPageChanged] handles persistence + IME as the page settles.
  void _onTabSelected(KeyboardPad pad) {
    hapticTick();
    _pageController.animateToPage(
      pad.index,
      duration: const Duration(milliseconds: 200),
      curve: Curves.ease,
    );
  }
```

**What NOT to copy from either shipped mount** — the async-restore machinery.
`keyboard_screen.dart:98-102, 113-121, 134-162` and
`keyboard_panel.dart:130-146, 159-167, 181-225` exist because those mounts seed
from an async read. The summon mount constructs
`PageController(initialPage: summonPadCached.index)` in `initState` and nothing
else (research §R2.3, Pattern 3). No `addPostFrameCallback`, no `jumpToPage`, no
`hasClients`, no `_pendingRestore`.

**Focus at the tap (D-15-05)** differs from both shipped mounts' post-frame dance
(`keyboard_screen.dart:134-142`) — the hidden field is already attached at shell
scope, so `requestFocus()` is legal synchronously in the mount's `initState` /
first `didChangeDependencies` when the cached pad is Type.

**Key-const convention** (`summon_trackpad.dart:108-116`) — one public `const Key`
per test-reachable node, doc naming what tests read from it:

```dart
/// Key on the raised surface's [MouseButtonsBar]. Tests read its rendered
/// height (56) and locate the `M` button — the app's only middle-click route.
const Key kSummonTrackpadButtonsKey = Key('summon-trackpad-buttons');
```

---

### `lib/keyboard/summon_keyboard.dart` — the PERSISTENT host + scope (provider)

**Analog A — the inherited-scope shape:** `lib/shell/summon_scope.dart:228-269`.
Non-subscribing lookup, `updateShouldNotify => false` because the published
object never changes:

```dart
class SummonScope extends InheritedWidget {
  /// The app-scope controller. The instance never changes.
  final SummonShellController controller;

  const SummonScope({
    super.key,
    required this.controller,
    required super.child,
  });

  static SummonShellController of(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<SummonScope>();
    assert(scope != null, 'No SummonScope above this context');
    return scope!.controller;
  }
  // ...
  @override
  bool updateShouldNotify(SummonScope oldWidget) => false;
}
```

**Analog B — the four owned resources and their construction/disposal order:**
`lib/keyboard/keyboard_screen.dart:76-89, 108-132, 164-174`. The host owns the
same set (service, `FocusNode`, `ImeDiffProducer`, `KeyboardInputController`)
minus the `PageController`:

```dart
  late final ConnectionService _service;
  final FocusNode _imeFocusNode = FocusNode(debugLabel: 'keyboard-screen-ime');
  late final ImeDiffProducer _imeProducer;
  late final KeyboardInputController _controller;
// ...
    _service = ref.read(connectionServiceProvider);
    _imeProducer = ImeDiffProducer(emit: _service.sendReliable);
// ...
    _controller = KeyboardInputController(
      send: _service.sendReliable,
      changes: _service.changes,
      isDisconnected: () => _isDisconnected,
      onChanged: () {
        if (mounted) setState(() {});
      },
    );
// ...
  @override
  void dispose() {
    _padSub?.close();
    _controller.dispose();
    _pageController.dispose();
    _imeFocusNode.dispose();
    super.dispose();
  }
```

`_isDisconnected` is `keyboard_screen.dart:104-105`:
`_service.chipStatus == ChipStatus.disconnected`.

**The ONE line that must differ (K-P2):** `onChanged` must NOT be `setState`.
Replace with a `ValueNotifier<int>` tick (`onChanged: () => _repaintTick.value++`)
consumed by a `ListenableBuilder` inside the transient mount. The in-tree
precedent for both the rule and the builder is `summon_bar.dart:154-163`:

```dart
            // ... the listener
            // wraps ONE 56x56 slot — not the Row, not the bar, not the shell,
            // not the Navigator. A wider scope here is a cursor-latency
            // regression on the trackpad's hot path, not a tidiness question.
            ListenableBuilder(
              listenable: FocusManager.instance,
              builder: (context, _) => SummonIconButton(
```

and the `Listenable`-tick idiom already exists on the controller itself
(`keyboard_input_controller.dart:77`, `imeResetTick = ValueNotifier<int>(0)`,
consumed by `hidden_text_input.dart:60`).

**Mounting `HiddenTextInput`** — the three-argument call both shipped mounts make
(`keyboard_screen.dart:321-325`):

```dart
            HiddenTextInput(
              producer: _imeProducer,
              focusNode: _imeFocusNode,
              resetSignal: _controller.imeResetTick,
            ),
```

**Assigning `hiddenImeNode`** — the field is `summon_scope.dart:104`
(`FocusNode? hiddenImeNode;`), declared and never assigned in `lib/` today.
The host assigns it (and should null it in `dispose`). This is one of UI-SPEC's
two "one-line omissions that each disable the raised keyboard's own dismiss icon".

---

### `lib/keyboard/keyboard_deck.dart` — NEW (shared stateless component)

**Analog:** the two shipped trees. Research §R6.1 is the parameterisation table;
UI-SPEC § Geometry → "The composition" is the binding target shape.

**`_chipMods` — moves into the deck as a private const** (identical at
`keyboard_screen.dart:204-209` and `keyboard_panel.dart:296-301`):

```dart
  static const _chipMods = [
    (Mod.ctrl, 'Ctrl'),
    (Mod.alt, 'Alt'),
    (Mod.shift, 'Shift'),
    (Mod.win, 'Win'),
  ];
```

**Chip row — moves into the deck; `enabled` becomes a parameter**
(`keyboard_panel.dart:306-326`; the screen's twin at `keyboard_screen.dart:213-233`
differs only in `enabled: authed`):

```dart
  Widget _chipRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          for (final (mod, label) in _chipMods) ...[
            if (mod != Mod.ctrl) const SizedBox(width: 8),
            Expanded(
              child: ModifierChip(
                label: label,
                state: _controller.stateOf(mod),
                enabled: widget.enabled,
                onTap: () => _controller.chipTap(mod),
                onLongPress: () => _controller.chipLongPress(mod),
              ),
            ),
          ],
        ],
      ),
    );
  }
```

**The four-pad `PageView` — the six-field cap contract, four times**
(`keyboard_panel.dart:332-375`). `showHint` is the only per-mount difference on
`TypePad` (screen omits it → default `true`; panel and summon pass `false`):

```dart
    return PageView(
      controller: _pageController,
      allowImplicitScrolling: false,
      onPageChanged: _onPageChanged,
      children: [
        TypePad(
          showHint: false,
          enabled: widget.enabled,
          onKeyDown: _controller.keyDown,
          onKeyUp: _controller.keyUp,
          onKeyTapWithMods: _controller.keyTapWithMods,
          hasArmedMods: _controller.hasArmedMods,
          onPressHaptic: hapticTick,
        ),
        ArrowsPad( /* same six fields */ ),
        NumpadPad( /* same six fields */ ),
        FnPad( /* same six fields */ ),
      ],
    );
```

Keep the `allowImplicitScrolling: false` rationale comment with it
(`keyboard_screen.dart:278-281`): leaving a pad must dispose its caps — that
dispose IS CR-01's release.

**The two sizing shapes the `double? padHeight` parameter selects between:**

- `null` → the screen's shape, `keyboard_screen.dart:275-276`:
  `Expanded(child: PageView(...))` in a `Column` with default `mainAxisSize.max`.
- non-null → the panel's shape, `keyboard_panel.dart:439-448`:

```dart
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        height: panelPadHeight(_pad, columnHeight),
                        child: _deck(),
                      ),
                      _chipRow(),
                      KeyboardTabBar(
                        current: _pad,
                        onSelect: _onTabSelected,
                      ),
                    ],
                  ),
```

**`Widget? imeSlot` (research §R6.2)** — the screen's `HiddenTextInput` sits
between the `PageView` and the chip row (`keyboard_screen.dart:319-325`); the
panel's sits above the `AnimatedSize` (`keyboard_panel.dart:413-420`) and stays
there. Screen passes its field as `imeSlot`; panel and summon pass `null`. This
keeps the screen's element order byte-identical.

**Must stay OUT of the deck:** `PageController` ownership, `_onPageChanged`,
`_onTabSelected` (D-15-09 — per-mount, injected as `pageController` /
`onPageChanged` / `onSelect`), `TooltipVisibility` (UI-SPEC CR-1), and any
`HiddenTextInput` construction.

---

### `lib/keyboard/key_rows.dart` — third prefs key, provider, cache (store + provider, CRUD)

**Analog for the key + store provider + notifier + provider:** `:196-208` (the
doc register for a mount-point key) and `:318-353`. Clone the panel triple with
`migrateRetiredPanelKey` left at its `false` default (D-15-11):

```dart
final panelPadStoreProvider = Provider<KeyboardPadStore>(
  (ref) => KeyboardPadStore(
    key: kPanelPadPrefsKey,
    migrateRetiredPanelKey: true,
  ),
);

class PanelPadNotifier extends Notifier<KeyboardPad> {
  @override
  KeyboardPad build() {
    // Seed synchronously with the default so the first frame renders;
    // replace with the persisted (or migrated) value as soon as it loads.
    unawaited(_load(ref.watch(panelPadStoreProvider)));
    return KeyboardPad.type;
  }

  Future<void> _load(KeyboardPadStore store) async {
    state = await store.load();
  }

  void set(KeyboardPad pad) {
    state = pad;
    unawaited(ref.read(panelPadStoreProvider).save(pad));
  }
}

final panelPadProvider = NotifierProvider<PanelPadNotifier, KeyboardPad>(
  PanelPadNotifier.new,
);
```

`KeyboardPadStore` itself (`:234-282`) needs **no change** — it is already
parameterised by `key` and `migrateRetiredPanelKey`.

**Analog for the app-start cache:** `lib/settings/haptics.dart:99-125` — a
top-level private cache, a `bindXCache(WidgetRef)` installing one
`listenManual(..., fireImmediately: true)`, and `@visibleForTesting` accessors:

```dart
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

Phase 15's twin needs a **non-test** getter too (`summonPadCached`), because the
transient mount reads it in `initState` — haptics has no such reader outside the
file (`hapticTick` at `:130-132` reads the private directly).

**The one-line `semanticLabel` (UI-SPEC CR-2, owner-declinable)** — the site is
`key_rows.dart:516-517`:

```dart
    final Widget face = widget.def.icon != null
        ? Icon(widget.def.icon, size: widget.iconSize, color: faceColor)
```

and the tooltip it shadows is `:554-556`. This is the phase's only edit inside
`KeyCap`.

---

### `lib/keyboard/key_pads.dart` — promote two consts (config)

**Analog:** itself. UI-SPEC § Geometry rule 2 names both:

```dart
/// The bottom tab bar's height (excluding the bottom SafeArea inset).
const double _kTabBarHeight = 56;                         // :113
// ...
/// The panel's modifier-chip row: ModifierChip's 48px floor + 8px top and
/// bottom padding.
const double _kPanelChipRowHeight = 64;                   // :149
// ...
const double kPanelChromeHeight =
    _kPanelHairline + _kPanelChipRowHeight + _kTabBarHeight;   // :161-162
```

Rename to public (UI-SPEC's suggested names: `kKeyboardChipRowHeight`,
`kKeyboardTabBarHeight`) and keep `kPanelChromeHeight` defined in terms of them.
Pure visibility change. `kPanelPadHeights` / `panelPadHeight` /
`kPanelColumnOverhead` / `kPanelMinPadHeight` are **not touched** and **never
consumed by the summon mount** (D-13-15, D-15-10).

The `SafeArea(top: false)` F5 is about is at `:349-354` (inside
`KeyboardTabBar.build`); do not edit it.

---

### `lib/shell/summon_scope.dart` — keyboard mount-depth counter (store, event-driven)

**Analog:** `_suppressDepth` in the same file. Copy all four parts.

**The published notifier + the flicker rationale** (`:90-96`):

```dart
  /// False while any route has suppressed the bar (BAR-04 — the QR scanner).
  ///
  /// Backed by [_suppressDepth], not a bool: on push the incoming route's
  /// `initState` runs while the outgoing route is still mounted, and on pop
  /// `dispose` runs after the transition completes. A bool flickers at both
  /// boundaries; a depth counter does not.
  final ValueNotifier<bool> barVisible = ValueNotifier<bool>(true);
```

**The private depth + the `_disposed` guard** (`:136-144`):

```dart
  int _suppressDepth = 0;

  /// True once [dispose] has run. Both suppression mutators check it, because
  /// a suppressor releases its count from a **post-frame callback** (its own
  /// lifecycle edges land inside the build phase, where notifying a listener in
  /// a sibling subtree is illegal). If the whole shell is torn down in that
  /// same frame, that callback would otherwise reach a disposed notifier and
  /// throw during teardown. Mutating a dead controller is a no-op, not a crash.
  bool _disposed = false;
```

**The two mutators** (`:204-216`):

```dart
  void suppressBar() {
    if (_disposed) return;
    _suppressDepth++;
    barVisible.value = _suppressDepth == 0;
  }

  void releaseBar() {
    if (_disposed) return;
    if (_suppressDepth > 0) _suppressDepth--;
    barVisible.value = _suppressDepth == 0;
  }
```

**Dispose** (`:219-223`) — any new notifier must be disposed here beside
`raised` and `barVisible`.

**The post-frame mutation helper the registrants need (research OQ-3, UI-SPEC D1(b))**
— `lib/shell/summon_bar_suppressor.dart:110-141`. A route-scope keyboard surface
registering during build must defer exactly like this, because depth 0→1 calls
`lower()` (D-15-16), which notifies `raised` listeners in a sibling subtree:

```dart
  @override
  void initState() {
    super.initState();
    _controller = SummonScope.of(context);
    _atEndOfFrame(_controller.suppressBar);
  }

  @override
  void dispose() {
    _atEndOfFrame(_controller.releaseBar);
    super.dispose();
  }

  void _atEndOfFrame(VoidCallback mutate) {
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) => mutate());
    } else {
      mutate();
    }
  }
```

Note the suppressor's own comment at `:113-119`: it registers in `initState`
(not `didChangeDependencies`) precisely because the lookup is non-subscribing
and a count taken twice and released once is permanent. The same applies to a
depth count.

Also update the doc on `hiddenImeNode` (`:98-103`, "Always null in Phase 13") and
on the seam (`:123-128`, which names `KeyboardInputController.dismissed()` as a
*future* consumer) so neither contradicts the code after this phase.

---

### `lib/shell/summon_shell.dart` (provider/host)

**Slot 3 — the `const Positioned` to fill** (`:455-461`). `const` must drop:

```dart
            const Positioned(
              left: 0,
              bottom: 0,
              width: 1,
              height: 1,
              child: SizedBox.shrink(),
            ),
```

Its comment block `:439-454` (the sibling constraint and the T-13-04 security
paragraph) stays and is updated from "Empty in Phase 13" to what now fills it.

**Where the host wraps** — beside the existing scope, `:400-404`:

```dart
    return SummonScope(
      controller: _controller,
      child: Material(
        color: kBg,
        child: Stack(
          children: [
```

The host must sit above the `Stack` (so slot 3 AND `SummonSurface` can both
reach it) and below `SummonScope` (it needs `SummonScope.of` to assign
`hiddenImeNode`). It must be placed so that `HiddenTextInput` keeps the
`Material` ancestor at `:402` (a `TextField` requires one).

**Do not touch** — `_onRaiseStatus` (`:309-313`) stays kind-agnostic; the two
seam call sites (`:237`, `:264`) stay the only two; the swap lerp (`:497-509`)
gains no state (D-15-19). The doc at `:296-300` ("Phase 15's raised keyboard will
deliberately do the OPPOSITE and stay mounted") should be tightened to what
actually ships: the keyboard's *content* unmounts here too — its **state** lives
above this listener's reach.

**Shell rebuild-scope rule** (`:360-364`): the shell deliberately watches no
connection status. The host must not add a `setState` or a status watch at this
scope.

---

### `lib/shell/summon_surface.dart` (component/slab)

**The branch to fill** (`:164-171`):

```dart
                Expanded(
                  child: widget.kind == SummonSurfaceKind.trackpad
                      ? SummonTrackpad(dragLock: _dragLock)
                      : const SizedBox.shrink(),
                ),
```

The handle band (`:159-163`) already passes `dragLock: null` for the keyboard
kind — inherit, do not edit.

**The doc comment to correct** (D-15-14, UI-SPEC D2) is `:40-50`; the false
sentence is `:47-49` ("this surface would silently grow by the 24-48dp of the
gesture-nav inset"). Also stale: the `key_pads.dart:349-353` citation is still
right, but `# Phase 14 fills the trackpad branch` (`:8-21`) describes the keyboard
branch as empty and must be superseded, not left contradicting the code.

**Register template for the corrected comment:** `lib/shell/summon_geometry.dart`
"HONESTY ABOUT THE NUMBERS" block (cited in 14-PATTERNS as the house template) —
say which numbers are derived and which are chosen, and state the real symptom
(tab bar grows past 56dp; the `Expanded` pad viewport shrinks; the fixed-height
`SizedBox` at `:131-134` cannot grow; I1 stays green).

**Load-bearing, keep verbatim** (`:128-130`):

```dart
    return MediaQuery.removePadding(
      context: context,
      removeBottom: true,
```

---

### `lib/shell/summon_bar.dart` (component/chrome)

**The one expression D-15-08 and D-15-15 both change** (`:161-174`):

```dart
            ListenableBuilder(
              listenable: FocusManager.instance,
              builder: (context, _) => SummonIconButton(
                key: kSummonKeyboardIconKey,
                kind: SummonSurfaceKind.keyboard,
                raised: raise?.surface == SummonSurfaceKind.keyboard,
                connected: connected,
                // Read live, every rebuild: the shell's hidden field is null
                // until Phase 15 sets it, and the predicate must see whatever
                // it is at the moment focus changed.
                blocked: localTextFieldHasFocus(controller.hiddenImeNode),
                onTap: () => controller.toggle(SummonSurfaceKind.keyboard),
              ),
            ),
```

`raise` is already in scope from the enclosing
`ValueListenableBuilder<SummonRaise?>` (`:140-142`), so "AND nothing is raised"
(`raise == null`) costs no new subscription. The depth gate (D-15-15) needs the
icon to rebuild when depth changes: `ListenableBuilder.listenable` takes one
`Listenable` — use `Listenable.merge([FocusManager.instance, <depth notifier>])`
and keep the scope at this one 56x56 slot (the comment at `:154-160` is the rule).

`localTextFieldHasFocus` itself (`:105-112`) is **not edited** — the new clauses
compose at the call site.

---

### `lib/main.dart` (app-root wiring)

**Analog:** the two existing bindings, `:56-66`:

```dart
    // D-13: install the haptics hot-path cache ONCE at app start, before any
    // tap can fire — mirrors the trackpad sensitivity-cache seam
    // (listenManual, fireImmediately) so hapticTick()/hapticTickMedium() are
    // gated correctly from the very first frame.
    bindHapticsCache(ref);
    // CONN-04: attach the one app-scope beacon listener to the service now, ...
    bindBeacons(ref);
```

Add `bindSummonPadCache(ref)` in the same block with a comment in the same
register (decision id, why app start, what breaks if it moves). See Planner
Flag 1 before fixing this as the *only* binding site.

---

### `lib/keyboard/keyboard_screen.dart` and `lib/keyboard/keyboard_panel.dart` (in-place)

**Deck call-site swap.** Screen: replace `:275-333` (`Expanded(PageView)` +
`HiddenTextInput` + `_chipRow(authed)` + `KeyboardTabBar`) with one `KeyboardDeck`
passing `padHeight: null`, `showHint: true`, `imeSlot: HiddenTextInput(...)`.
Panel: replace `:445-453` with one `KeyboardDeck` passing
`padHeight: panelPadHeight(_pad, columnHeight)`, `showHint: false`,
`imeSlot: null`. `_chipMods`, `_chipRow`, `_deck` leave both files.
Everything else in both States is untouched (D-15-09, SC5).

**Depth registration (D-15-15).** Screen: on mount / dispose. Panel: on the
`expanded` edges — the edge detector already exists at `keyboard_panel.dart:228-251`,
and its `else` branch is the only `dismissed()` call site in `lib/` today:

```dart
    if (widget.expanded != oldWidget.expanded) {
      if (widget.expanded) {
        // ...
      } else {
        widget.imeFocusNode.unfocus();
        // ...
        _controller.dismissed();
      }
    }
```

The panel can also mount already-expanded (`initState` checks `widget.expanded`
at `:183`) and be disposed while expanded — both must balance the count.
**See Planner Flag 2: neither shipped suite pumps a `SummonScope`.**

---

### `lib/keyboard/keyboard_input_controller.dart` (doc + UI-SPEC item 7)

**The decision UI-SPEC item 7 revisits** (`:141-146`):

```dart
  /// Deliberately does NOT fire [imeResetTick]: that wipe is the CR-01 answer
  /// to a dead socket, not something hiding the keys earns.
  void dismissed() {
    _flushHolds();
    onChanged();
  }
```

`imeResetTick` is a public `ValueNotifier<int>` (`:77`); the disconnect path
bumps it at `:110`. UI-SPEC says fire it "from the host's visibility transition,
at the same call site … for `dismissed()`" — i.e. the summon mount's seam handler
bumps the host controller's `imeResetTick`, leaving `dismissed()`'s body (and so
the docked panel's behaviour, SC5) unchanged; only this doc comment is updated.

---

### `test/shell/summon_keyboard_test.dart` — NEW (test)

**Harness analog:** `test/shell/summon_test_harness.dart` — import, never re-roll.

- `installSummonTestPlatforms()` (`:239-243`) from `setUp`.
- `pumpShell(t, nav:, service:, body:, observers:)` (`:273-286`).
- `driveView(t, size:, top:, bottom:, ime:)` (`:191-204`) — already models the
  `padding.bottom → 0` collapse when `ime > 0` (`:201`), which is why the F5 case
  must drive `ime: 0` (K-P5).
- `availableOf(...)` (`:212-221`), `summonSurfaceHeightFor(kind, available)`
  (`:225-230`) — the compute-from-driven-metrics idiom; header `:13-17` states why.
- `RecordingService.reliable` (`:110`) and `setAuthed` (`:137-140`).

**Raise/swap helpers to reuse or lift into the harness**
(`test/shell/summon_trackpad_test.dart:282-296`):

```dart
Future<void> raiseAndLand(WidgetTester t, Key icon) async {
  await t.tap(find.byKey(icon));
  await t.pump();
  await t.pump(kSummonRaiseDuration);
  await t.pump(kTick);
}

Future<void> swapAndLand(WidgetTester t, Key icon) async {
  await t.tap(find.byKey(icon));
  await t.pump();
  await t.pump(kSummonSwapDuration);
  await t.pump(kTick);
}
```

**SAFE-01 "at the gesture" analog** — the SAFE-02 case,
`summon_trackpad_test.dart:627-669`. Same skeleton: `setAuthed(true)` → raise →
arm the held state for real → tap the icon → **one `pump()`** → assert on the
wire → pump the lower → assert no second release:

```dart
    await t.tap(find.byKey(kSummonTrackpadIconKey)); // lower starts
    await t.pump();

    expect(
      dragEndsOn(service),
      hasLength(1),
      reason: 'ALREADY SENT, one frame after the tap and long before the 150ms '
          'lower completes. ... the release rides '
          'the dismiss SEAM, not the unmount. ...',
    );

    await t.pump(kSummonLowerDuration);
    await t.pump(kTick);

    expect(dragEndsOn(service), hasLength(1), reason: '... no second release ...');
```

**Wire-filter helper analog** (`summon_trackpad_test.dart:326-329`) — the
keyboard twin filters `KeyMsg` with `action == 'up'`:

```dart
Iterable<DragMsg> dragEndsOn(RecordingService service) => service.reliable
    .whereType<DragMsg>()
    .where((m) => m.action == 'end' && m.button == 'left');
```

**"Arm it for real, with a tripwire" analog** (`summon_trackpad_test.dart:298-324`)
— lock Shift through real chip taps and assert the `down` reached the wire before
the dismiss, so a later FSM change fails loudly here rather than hollowing the
SAFE-01 cases out.

**Swap-cycle analog** — `summon_trackpad_test.dart:589-625` (CR-2: raise → arm →
swap → swap back → exactly one release). The interleaved K-P3 case
(trackpad raise → dismiss → keyboard raise → lock → dismiss) is new but uses the
same parts.

**Stay-mounted State-identity analog** (`test/keyboard/keyboard_panel_test.dart:130-152`):

```dart
    final collapsedState =
        tester.state<State<HiddenTextInput>>(find.byType(HiddenTextInput));
    // ...
    // Same State object — the input connection is never detached.
    expect(identical(collapsedState, expandedState), isTrue);
```

Pair it with `expect(find.byType(KeyboardTabBar), findsNothing)` after the lower
settles (research §R5.4(b)). Note that suite's `pumpAndSettle` is NOT copied —
banned in `test/shell/` for anything but navigation settling (harness `:270-272`).

**Header contract block analog:** `test/shell/summon_bar_focus_gate_test.dart:1-50`
— a numbered list where each entry names the requirement AND the wrong
implementation it discriminates against, plus "LOCATION BY KEY, NEVER BY GLYPH"
(`:42-44`), which **becomes live in this phase**: `Symbols.keyboard_rounded` now
collides with `KeyboardTabBar`'s Type tab inside the raised surface.

**`summonPadHeight` (D-15-10, UI-SPEC D3)** lives in the test tree, derived from
`availableOf` → `summonSurfaceHeightFor` → minus `kSummonHairline`,
`kSummonHandleBandHeight`, and the two promoted `key_pads.dart` consts. Never a
literal `120` or `263`.

---

### `test/hidden_ime_mount_guard_test.dart` — NEW (test, batch)

**Analog:** `test/gesture_ancestor_guard_test.dart` (the two-stage scan), not the
single-stage `push_sites_guard_test.dart`.

**Stage-1 collector + stage-2 ban regexes** (`:131-140`) — leading character
class, trailing `[(<]`:

```dart
final RegExp _mountsChainWidget = RegExp(
  r'(^|[^A-Za-z0-9_$])(TrackpadCore|SummonTrackpad|SummonSurface)\s*[(<]',
);

final RegExp _recognizerConstruction = RegExp(
  r'(^|[^A-Za-z0-9_$])(GestureDetector|RawGestureDetector|InkWell|InkResponse|'
  r'Dismissible|Draggable|LongPressDraggable|InteractiveViewer)\s*[(<]',
);
```

**File walk + comment skip** (`:144-170`) — copy both helpers verbatim
(`_libDartFiles`, `_scannableLines`); forward-slash normalisation matters on this
Windows repo.

**The non-vacuity test** (`:173-210`) — `isNotEmpty` plus one membership-by-path
assertion per expected file:

```dart
    expect(
      chain,
      isNotEmpty,
      reason: 'a source guard that silently matches NOTHING is worse than no '
          'guard: it reports green forever while enforcing nothing. ...',
    );
    for (final required in const <String>[
      'lib/trackpad/summon_trackpad.dart',
      'lib/shell/summon_surface.dart',
      'lib/shell/summon_shell.dart',
    ]) {
      expect(chain, contains(required), reason: '...');
    }
```

**The offenders loop + attributable failure message** (`:212-252`) — the message
names the requirement, the mechanism, and the sanctioned fix. D-15-14 requires
the F5 guard's message to **name F5**; the Offstage/Visibility guard's message
names Pitfall 6 and quotes `hidden_text_input.dart:8-12`.

Three tests in this file per research §R5.4(c) + VALIDATION: (1) no `Offstage(` /
`Visibility(` in any file constructing `HiddenTextInput(`; (2) the F5 guard;
(3) the `dismissed()` call-site assertion. See Planner Flags 3 and 4 for two
traps in (2) and (3).

---

### `test/keyboard/keyboard_deck_test.dart` — NEW (test)

**Analog:** `test/keyboard/pad_widgets_test.dart:25-91` — injected recording
callbacks, no service fake, a bare `MaterialApp(home: Scaffold(body: ...))` host,
caps located by `ValueKey('cap-<code>')`:

```dart
  Widget host(KeyboardPad pad, {bool enabled = true}) => MaterialApp(
        home: Scaffold(body: padFor(pad, enabled: enabled)),
      );

  /// The cap's identity-bearing GestureDetector (set by [KeyCap] itself).
  Finder capOf(String code) => find.byKey(ValueKey('cap-$code'));
```

The deck takes a `KeyboardInputController`-shaped set of callbacks; construct a
real controller the way `test/keyboard/keyboard_panel_test.dart:47-73` builds its
seams (`sent.add`, a broadcast `StreamController<void>`, a `disconnected` bool).

---

### Extended suites (in-place)

**`test/shell/summon_test_harness.dart`** — add the read-counting and
deliberately-slow `PrefsKv` fakes beside `FakePrefsKv` (`:71-83`), same shape
(public class, `backing` map, doc line stating provenance). `summonHost`
(`:247-266`) currently overrides only `connectionServiceProvider`; it needs an
`overrides` passthrough for `summonPadStoreProvider` (override idiom:
`keyboard_panel_test.dart:80-83`, `panelPadStoreProvider.overrideWithValue(padStore)`).

**`test/shell/summon_bar_focus_gate_test.dart`** — reuse `_body({shellNode})`
(`:72-90`), `_enabled` (`:110-115`), `_controllerOf` (`:117-118`). Header entry 7
(`:27-31`) is the existing escape case; D-15-08 adds "blocked only when nothing
is raised". Extend the numbered header list, do not append unnumbered cases.

**`test/shell/summon_motion_test.dart`** — D-15-19 follows the per-frame swap
loop at `:221-275` (explicit `pump(const Duration(milliseconds: 25))` marks, an
assertion on every frame, a settled-height assertion at the end), with
`driveView` re-driven mid-loop to grow `ime`.

**`test/keyboard/key_pads_store_test.dart`** — the isolation case mirrors
`:84-88`:

```dart
    test("save() never writes the docked panel's key", () async {
      await store.save(KeyboardPad.fn);
      expect(prefs.map.containsKey(kPanelPadPrefsKey), isFalse);
      expect(prefs.map.keys, [kKeyboardPadPrefsKey]);
    });
```

using the file-local `_FakePrefsKv` (`:20-30`) whose `map` survives across store
instances.

---

## Shared Patterns

### Library doc block as contract
**Source:** `lib/trackpad/summon_trackpad.dart:1-93`, `lib/shell/summon_surface.dart:1-69`,
`lib/shell/summon_scope.dart:1-33`
**Apply to:** both new `lib/` files and every substantially edited one.
`library;`-terminated doc comment carrying requirement ids + decision ids,
`# `-headed sections per non-obvious rule ("Rule 1 — …"), and an explicit
"recorded so nobody 'improves' it later" list of rejected alternatives.
`summon_trackpad.dart:63-92` ("Why this content unmounts on dismiss") is the
direct counterpart `summon_keyboard.dart` must answer: why its state does NOT.

### The transient registrant on a single-writer seam
**Source:** `lib/trackpad/summon_trackpad.dart:154-161, 169-180, 190-204`
**Apply to:** `SummonKeyboard` (dismiss seam). The seam is ONE nullable field
(`summon_scope.dart:129`); the trackpad both writes and identity-nulls it. A
registration from the persistent host dies on the first trackpad dismiss
(research §R4.2 / K-P3).

### Depth counter, never a bool; mutate post-frame; guard on `_disposed`
**Source:** `lib/shell/summon_scope.dart:90-96, 136-144, 204-216` +
`lib/shell/summon_bar_suppressor.dart:110-141`
**Apply to:** the keyboard mount-depth counter and all three of its registrants.

### Non-subscribing inherited lookup
**Source:** `lib/shell/summon_scope.dart:239-249`
**Apply to:** `SummonKeyboardScope.of` and every `SummonScope` read added this
phase. `getInheritedWidgetOfExactType`, never `dependOn…`; reactivity is opt-in
through notifiers.

### Rebuild scope is a latency contract
**Source:** `lib/shell/summon_bar.dart:154-163`, `lib/shell/summon_shell.dart:360-364`
**Apply to:** the host (no `setState`, no status watch), the bar's depth gate,
the `ListenableBuilder` around the deck.

### Value-equal `authed` snapshot, "muted, not red"
**Source:** `lib/trackpad/summon_trackpad.dart:217-221`; gates at
`keyboard_panel.dart:317, 342` (`enabled: widget.enabled`)
**Apply to:** `SummonKeyboard` → `KeyboardDeck.enabled`. No `kError`, no
`ConnectionHeaderChip`, no `ReconnectingBannerSlot` on the raised keyboard
(D-15-02). Tabs stay always-interactive (`key_pads.dart:319-323`).

### Named consts, public iff a test asserts them; no inline copy literals
**Source:** `lib/trackpad/summon_trackpad.dart:108-116`,
`lib/keyboard/keyboard_screen.dart:62-63`, `lib/keyboard/key_pads.dart:113, 149`
**Apply to:** new `Key`s, the third prefs key, the two promoted chrome consts.

### Riverpod 3 unified `Notifier` over the `PrefsKv` seam
**Source:** `lib/keyboard/key_rows.dart:234-282, 318-353`
**Apply to:** `summonPadStoreProvider` / `SummonPadNotifier` / `summonPadProvider`.
Never `StateNotifier`; never `flutter_secure_storage`; never `SharedPreferences`
directly.

### Computed expectations, explicit pumps
**Source:** `test/shell/summon_test_harness.dart:13-17, 206-230, 268-272`
**Apply to:** every geometry and timing assertion in the new shell suite.

---

## Planner Flags

Things found while reading the analogs that the three upstream documents do not
state, or state differently. Each is grounded in a line read this session.

1. **The test harness does not mount `main.dart`.** `summonHost`
   (`summon_test_harness.dart:247-266`) builds its own `ProviderScope` +
   `MaterialApp` and never constructs `RemoteControlApp`, so a
   `bindSummonPadCache(ref)` call living only at `main.dart:60-66` is **never
   executed in any shell suite**. SC3-b ("exactly one prefs read, before the bar
   tap") is then untestable through `pumpShell` unless either (a) the binding also
   runs from the shell-scope host's `initState` (which mounts at app start in
   production and in the harness alike), or (b) the harness host calls the binder
   itself. Also: the cache is a top-level global, so it leaks between tests —
   reset it via the `@visibleForTesting` setter in `setUp`
   (`test/haptics_gate_test.dart` is the existing consumer of that idiom).

2. **Neither frozen suite has a `SummonScope` ancestor.**
   `keyboard_panel_test.dart:80-111` and the screen suite pump a bare
   `ProviderScope > MaterialApp`. `SummonScope.of` **asserts** non-null
   (`summon_scope.dart:245-249`). D-15-15's registration in `KeyboardScreen` and
   `KeyboardPanel` must therefore use the nullable form —
   `context.getInheritedWidgetOfExactType<SummonScope>()` with a null check, the
   shape `SummonScope.ownsRaisedSurface` already uses at `:259-261` — or all 34
   frozen cases throw, and D-15-12 forbids fixing that in the tests.

3. **The F5 guard as research words it would flag the very `SafeArea` it exists
   to protect.** Research §R5.4(c) asks the guard to assert "no file on the
   surface's content chain constructs a bottom-consuming `SafeArea(`". But
   `KeyboardTabBar`'s own `SafeArea(top: false)` (`key_pads.dart:351-352`) is on
   that chain by definition. The scanned chain must be defined as the *mounting*
   files (`summon_surface.dart`, `summon_keyboard.dart`, `keyboard_deck.dart`)
   and exclude `key_pads.dart`, or carry one reasoned allowlist entry for it in
   the `kGestureAncestorGuardAllowlist` style (`gesture_ancestor_guard_test.dart:109-126`).

4. **The `dismissed()` grep assertion is ambiguous across controllers.**
   `TrackpadCoreState.dismissed()` is also called `.dismissed()`
   (`summon_trackpad.dart:187`). A scan for `dismissed()` in the new file passes
   trivially if anything else matches; scope the pattern to the keyboard
   controller call, and skip `//` lines (the new file's doc will mention it in
   prose).

5. **Constant names differ between RESEARCH and UI-SPEC.** Research's code
   example uses `kSummonChipRowHeight` / `kSummonTabBarHeight`; UI-SPEC § Geometry
   rule 2 (later, binding) promotes the existing `_kPanelChipRowHeight` (`:149`)
   and `_kTabBarHeight` (`:113`) in `key_pads.dart` to
   `kKeyboardChipRowHeight` / `kKeyboardTabBarHeight`. Follow UI-SPEC; do not add
   a second pair in `summon_geometry.dart`.

6. **UI-SPEC adds scope CONTEXT does not have.** "Seven things" item 7 (purge the
   IME buffer on dismiss via `imeResetTick`) and CR-2 (`Icon(semanticLabel:)` in
   `key_rows.dart:517`) are both UI-SPEC-only, and CR-2 is explicitly
   owner-declinable. `keyboard_input_controller.dart:141-142` currently documents
   the opposite of item 7 as a deliberate choice.

7. **`_onRaiseStatus`'s doc promises something the design no longer does.**
   `summon_shell.dart:296-300` says the raised keyboard "will deliberately do the
   OPPOSITE and stay mounted". Under the research split the keyboard's *content*
   unmounts through this same line; only the host survives. The method body stays
   untouched (CONTEXT requires kind-agnostic) but the comment must be corrected or
   it will mislead exactly like the F5 comment did.

8. **Phase 14's guard keeps scanning the files this phase edits.**
   `summon_surface.dart` and `summon_shell.dart` are on the raised pad's mount
   chain (`gesture_ancestor_guard_test.dart:193-197`), so a `GestureDetector` /
   `InkWell` constructed directly in either — e.g. while wiring the host or the
   keyboard branch — fails the build. `KeyboardDeck`, `ModifierChip` and `KeyCap`
   live in other files and are unaffected.

9. **Line-number drift in upstream citations.** CONTEXT cites the F5 doc comment
   at `summon_surface.dart:47-53`; the block is `:40-50`. RESEARCH cites
   `keyboard_input_controller.dart:116-120, 165-175` and `summon_scope.dart:93-95,
   104, 129, 136` — all verified current. `summon_shell.dart:237, 264, 309-313,
   455-461, 483-539` verified current.

---

## No Analog Found

| File / concern | Role | Data Flow | Reason |
|----------------|------|-----------|--------|
| First-frame pad seeding with **no** async-restore machinery | component | event-driven | Both shipped mounts carry the post-frame restore (`keyboard_screen.dart:145-162`, `keyboard_panel.dart:201-225`); nothing in-tree constructs a `PageController` from a synchronous cache and stops there. Use research §R2.3 / Pattern 3 and the "first-painted-frame restore" code example. |
| A State that owns platform resources and **never** calls `setState` (repaint via `ValueNotifier` tick + scoped `ListenableBuilder`) | provider | event-driven | Both analogs for the four resources answer `onChanged` with `setState` (`keyboard_screen.dart:129-131`, `keyboard_panel.dart:176-178`). The tick idiom exists only piecewise (`imeResetTick`, the bar's `ListenableBuilder`). Use research §R5.3 / K-P2. |
| Read-counting and deliberately-slow `PrefsKv` fakes | test | CRUD | Every in-tree `PrefsKv` fake resolves immediately and counts nothing (`summon_test_harness.dart:72-83`, `key_pads_store_test.dart:20-40`). `_ThrowingPrefsKv` (`:33-40`) is the nearest "behavioural" fake; the counting/`Completer`-gated ones are new. |
| Depth 0→1 while raised **auto-lowers** the surface (D-15-16) | store | event-driven | `_suppressDepth` only flips a visibility bool; no existing counter triggers `lower()`. Compose `suppressBar`'s shape with `lower()` (`summon_scope.dart:186-190`), post-frame per `summon_bar_suppressor.dart:134-141`. |
| Swap test that grows the IME inset mid-swap (D-15-19) | test | event-driven | `summon_motion_test.dart:221-275` loops frames at fixed metrics. Re-driving `driveView` inside the loop is a new construction; note `driveView` registers `addTearDown(t.view.reset)` on every call (`:203`), which is harmless but repeats. |

---

## Metadata

**Analog search scope:** `app/remote_control/lib/{shell,keyboard,trackpad,settings}/`,
`app/remote_control/lib/main.dart`, `app/remote_control/test/{,shell,keyboard}/`
**Files read in full:** 6 (`summon_trackpad.dart`, `summon_scope.dart`,
`summon_surface.dart`, `hidden_text_input.dart`, `summon_test_harness.dart`,
`14-PATTERNS.md`)
**Files read by targeted range:** 17
**Upstream docs read:** `15-CONTEXT.md` (full), `15-RESEARCH.md` (full),
`15-UI-SPEC.md` (CR-1..CR-3, § Geometry, § Discretion Resolved, "Seven things"),
`15-VALIDATION.md` (file references only)
**Not verified this session:** `test/keyboard/keyboard_screen_test.dart` and
`test/haptics_gate_test.dart` contents (cited by path from grep/upstream only);
`15-UI-SPEC.md` sections outside the ranges above
**Pattern extraction date:** 2026-11-10
