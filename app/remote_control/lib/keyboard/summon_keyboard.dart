/// The raised keyboard (Phase 15, SURF-02, SURF-03, SURF-04, SAFE-01,
/// D-15-01..D-15-19, 15-UI-SPEC § Geometry → The composition).
///
/// The third mount of the same four-pad [KeyboardDeck], after the full
/// Keyboard screen and the trackpad-docked panel. It is split in two, and the
/// whole phase is about where that line is drawn.
///
/// # The split: a PERSISTENT host and a TRANSIENT mount
///
/// The shell unmounts everything inside `SummonSurface` at the lower's
/// animation end (`summon_shell.dart` `_onRaiseStatus` clears `_rendered` for
/// every kind, and must stay kind-agnostic). The trackpad wanted that. The
/// keyboard cannot afford it: its modifier FSM, its held-key set and its
/// platform text-input connection must survive a dismiss, or the first
/// keystroke after the next summon is dead (SURF-03) and a locked modifier has
/// no owner left to release it (SAFE-01). So:
///
///  * [SummonKeyboardHost] wraps the shell's `Stack` and **never unmounts**. It
///    owns the four long-lived resources — [KeyboardInputController], the
///    hidden field's [FocusNode], the [ImeDiffProducer] and a repaint tick —
///    plus the in-memory landing pad. It mounts nothing visible itself: the
///    [SummonKeyboardImeField] it publishes goes into the shell's hidden-IME
///    slot, a SIBLING of the animating chrome (PITFALLS P4).
///  * [SummonKeyboard] is the content `SummonSurface` mounts for the keyboard
///    kind. It comes and goes with every raise and lower, and owns only what
///    must be per-mount: the [PageController] (a `ScrollPosition` is seeded
///    from `initialPage` on every attach, so a persistent controller would
///    land on page 0 every time — 15-RESEARCH §R2) and the dismiss-seam
///    registration.
///
/// # Rule 1 — the dismiss seam is registered by the TRANSIENT mount (K-P3)
///
/// `SummonShellController.onSurfaceDismissed` is ONE nullable field, and
/// `SummonTrackpad` writes it on mount and nulls it (identity-guarded) on
/// unmount. A handler registered once by the persistent host would be
/// overwritten by the first trackpad raise and erased by the first trackpad
/// dismiss — SAFE-01 would work exactly until the owner touched the trackpad,
/// then silently never again. So [SummonKeyboard] registers in
/// `didChangeDependencies` and de-registers behind `identical()`, copying
/// `summon_trackpad.dart` literally; the *resources it calls* live in the host.
///
/// # Rule 2 — one dismiss, three effects, one call site (D-15-06, SAFE-01)
///
/// When the keyboard leaves the screen — lower OR swap, any of the three
/// dismiss routes — [SummonKeyboardResources.surfaceDismissed] runs at the
/// GESTURE, not at animation end:
///
///  1. `controller.dismissed()` — every held cap AND every locked modifier is
///     released on the PC (SAFE-01). Restore layout, reset input state:
///     restoring a locked Ctrl would be restoring a hazard;
///  2. `imeResetTick` — the IME buffer is purged back to the sentinel
///     (15-UI-SPEC E7). Under a host that never unmounts, `ImeDiffProducer`'s
///     committed baseline would otherwise hold everything typed — a pairing
///     PIN included — for the whole app session, where both shipped mounts
///     bounded it to one panel-open. The purge emits nothing;
///  3. `focusNode.unfocus()` — the system IME retracts in parallel with the
///     150ms lower, so the bar settles back as the surface leaves (one
///     microtask late, so it never cancels a route keyboard's own focus
///     request — see [SummonKeyboardResources.surfaceDismissed]).
///
/// # Rule 3 — first-frame correctness by CONSTRUCTION (SURF-04, D-15-07)
///
/// The host instantiates `summonPadProvider` when it mounts, which is app
/// start (the shell sits at `MaterialApp.builder`), and mirrors it into a
/// plain field. The transient mount reads that field ONCE, synchronously, into
/// `PageController(initialPage:)`. No `addPostFrameCallback`, no `jumpToPage`,
/// no pending-restore: a post-frame restore is one frame late by definition,
/// which is exactly the hop SC3 forbids. And no async read happens on the
/// summon path at all, so a cold device cannot race it.
///
/// # Rule 4 — focus at the TAP (D-15-05, D-15-19)
///
/// The hidden field is already attached at shell scope before any tap, so
/// [SummonKeyboard] requests focus synchronously in `initState` when it lands
/// on Type — in parallel with the 200ms raise, and identically on a swap,
/// because the shell flips the content at swap START. The two shipped mounts'
/// post-frame focus dance exists because THEIR field mounts with the surface;
/// that constraint is false here, so the dance is not copied.
///
/// # Rule 5 — never `setState` at shell scope (K-P2)
///
/// `KeyboardInputController.onChanged` fires on every chip tap. Both shipped
/// mounts answer it with `setState`, which is fine for a screen; at shell
/// scope it would rebuild the Navigator's `Positioned.fill` on every chip tap,
/// on every screen, on the trackpad's hot path. The host bumps a
/// `ValueNotifier<int>` instead, and only the raised deck listens.
///
/// # Rule 6 — tooltips are OFF on this mount, OUTSIDE the deck (15-UI-SPEC CR-1)
///
/// See [SummonKeyboard]'s build. Four of the Type pad's seven extras caps carry
/// a tooltip, so without the wrapper the DEFAULT pad throws on frame one.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../net/connection_providers.dart';
import '../net/connection_service.dart';
import '../settings/haptics.dart';
import '../shell/summon_scope.dart';
import 'diff_ops.dart';
import 'hidden_text_input.dart';
import 'key_rows.dart';
import 'keyboard_deck.dart';
import 'keyboard_input_controller.dart';

/// Key on the raised keyboard's [KeyboardDeck]. Tests locate the raised deck
/// through it — distinct from the two route-hosted decks a screen underneath
/// may be showing.
const Key kSummonKeyboardKey = Key('summon-keyboard');

/// The long-lived half of the raised keyboard, owned by [SummonKeyboardHost]
/// and published by [SummonKeyboardScope]. Outlives every raise and lower.
class SummonKeyboardResources {
  /// The shared stuck-key owner (D-95) — a THIRD instance of the class both
  /// shipped keyboards construct, never a fork.
  final KeyboardInputController controller;

  /// The hidden field's focus node. Assigned to
  /// `SummonShellController.hiddenImeNode`, which is what lets BAR-03's focus
  /// gate tell this field from a real local text field.
  final FocusNode focusNode;

  /// Committed-text diffing for the hidden field (emit → reliable path).
  final ImeDiffProducer producer;

  /// Bumped instead of `setState` whenever [controller] reports a change
  /// (Rule 5). Only the raised deck listens.
  final ValueNotifier<int> repaint;

  KeyboardPad _landingPad = KeyboardPad.type;

  SummonKeyboardResources._({
    required this.controller,
    required this.focusNode,
    required this.producer,
    required this.repaint,
  });

  /// The pad the next summon lands on, readable SYNCHRONOUSLY during layout.
  /// Kept current by the host's single `summonPadProvider` listener (Rule 3).
  KeyboardPad get landingPad => _landingPad;

  /// The keyboard left the screen (Rule 2). Called from the dismiss seam by the
  /// transient mount, at the gesture, for the lower and the swap alike.
  void surfaceDismissed() {
    // SAFE-01: every held cap and every LOCKED modifier is released on the PC.
    controller.dismissed();
    // 15-UI-SPEC E7: purge the IME buffer (producer + field) to the sentinel.
    // The reseed is the shipped CR-01 atomic write-back and emits nothing.
    controller.imeResetTick.value++;
    // D-15-06: the system IME retracts with the lower — one microtask after
    // the gesture, and only if this field still HOLDS focus by then. The hop
    // is for D-15-16: when a route keyboard arriving takes over, it has
    // already asked for focus for its own field, and `FocusNode.unfocus()`
    // re-points the manager's PENDING focus at the scope, silently cancelling
    // that request. The focus manager applies pending requests in a microtask
    // queued before this one, so by the time this runs a newcomer already
    // owns focus and this field has nothing to give up. On every ordinary
    // dismiss nothing else asked, and the field simply lets go.
    scheduleMicrotask(() {
      if (!_disposed && focusNode.hasFocus) focusNode.unfocus();
    });
  }

  bool _disposed = false;

  /// Runs the LIVE-only flush (exactly as both shipped mounts do on dispose)
  /// and releases the four resources. Called once, by the host.
  void _dispose() {
    _disposed = true;
    controller.dispose();
    focusNode.dispose();
    repaint.dispose();
  }
}

/// The persistent host. Wraps the shell's `Stack`; see the library doc.
class SummonKeyboardHost extends ConsumerStatefulWidget {
  /// The shell's layers. Rebuilt by the shell, never by this widget.
  final Widget child;

  /// Creates the host.
  const SummonKeyboardHost({super.key, required this.child});

  @override
  ConsumerState<SummonKeyboardHost> createState() => _SummonKeyboardHostState();
}

class _SummonKeyboardHostState extends ConsumerState<SummonKeyboardHost> {
  late final ConnectionService _service;
  late final SummonKeyboardResources _resources;

  /// The shell controller, cached so [dispose] needs no inherited lookup.
  SummonShellController? _shell;

  @override
  void initState() {
    super.initState();
    _service = ref.read(connectionServiceProvider);
    final repaint = ValueNotifier<int>(0);
    _resources = SummonKeyboardResources._(
      controller: KeyboardInputController(
        send: _service.sendReliable,
        changes: _service.changes,
        isDisconnected: () => _service.chipStatus == ChipStatus.disconnected,
        // Rule 5: a tick, never setState.
        onChanged: () => repaint.value++,
      ),
      focusNode: FocusNode(debugLabel: 'summon-ime'),
      producer: ImeDiffProducer(emit: _service.sendReliable),
      repaint: repaint,
    );

    // D-15-07 — THE HOIST. Instantiating the provider here, at app start, is
    // what starts the one async prefs read long before the first summon; the
    // listener mirrors every later value into the synchronous field the
    // transient mount reads for `initialPage`. Bound HERE rather than in
    // main.dart so the shell suites, which build their own app around the real
    // shell, exercise the same binding production does.
    //
    // A broken or absent prefs backend must never take the keyboard down
    // (T-10-04): an error leaves the landing pad on its Type default.
    ref.listenManual<KeyboardPad>(
      summonPadProvider,
      (_, next) => _resources._landingPad = next,
      onError: (_, _) {},
      fireImmediately: true,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_shell != null) return;
    // BAR-03's identity escape is only real once this is assigned: without it
    // the raised keyboard's own focused field would read as "a local text
    // field has focus" and disable the icon that dismisses it (D-13-17).
    _shell = SummonScope.of(context)..hiddenImeNode = _resources.focusNode;
  }

  @override
  void dispose() {
    final shell = _shell;
    if (shell != null && identical(shell.hiddenImeNode, _resources.focusNode)) {
      shell.hiddenImeNode = null;
    }
    _resources._dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Never rebuilds on its own (Rule 5) — the shell rebuilds `child`.
    return SummonKeyboardScope(resources: _resources, child: widget.child);
  }
}

/// Publishes [SummonKeyboardResources] to the shell subtree. The instance never
/// changes, so the lookup is non-subscribing and nothing rebuilds off it.
class SummonKeyboardScope extends InheritedWidget {
  /// The host's resources.
  final SummonKeyboardResources resources;

  /// Creates the scope.
  const SummonKeyboardScope({
    super.key,
    required this.resources,
    required super.child,
  });

  /// The resources, looked up **without creating a dependency**.
  static SummonKeyboardResources of(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<SummonKeyboardScope>();
    assert(scope != null, 'No SummonKeyboardScope above this context');
    return scope!.resources;
  }

  @override
  bool updateShouldNotify(SummonKeyboardScope oldWidget) => false;
}

/// The raised keyboard's hidden IME field, for the shell's hidden-IME slot.
///
/// ALWAYS mounted, from app start, whether or not anything is raised — which
/// is why there is no "field not attached yet" window on the first summon and
/// why focusing at the tap is legal (Rule 4). Never wrap it in `Offstage` or
/// `Visibility`: both detach the Android input connection
/// (`hidden_text_input.dart`, Pitfall 6; enforced by
/// `test/hidden_ime_mount_guard_test.dart`). Carries no semantics of its own —
/// `HiddenTextInput`'s `ExcludeSemantics` is the whole contract (T-13-04).
class SummonKeyboardImeField extends StatelessWidget {
  /// Creates the field.
  const SummonKeyboardImeField({super.key});

  @override
  Widget build(BuildContext context) {
    final resources = SummonKeyboardScope.of(context);
    // ITS OWN OVERLAY, and that is a correctness fix found by the first run
    // of the shell suites, not a taste call. A focused `EditableText` asserts
    // an `Overlay` ancestor (for its selection/magnifier layers) the moment it
    // takes focus, and this slot — like the surface — is a SIBLING of the
    // Navigator, so nothing above it is one. Every summon would throw on
    // focus. `Overlay.wrap` is the framework's own minimal answer: a private
    // overlay scoped to this 1x1 sliver. Nothing ever paints into it — the
    // field has no cursor, no selection and no toolbar — and the bar's overlay
    // is a separate layer, so neither can reach the other.
    return Overlay.wrap(
      child: HiddenTextInput(
        producer: resources.producer,
        focusNode: resources.focusNode,
        resetSignal: resources.controller.imeResetTick,
      ),
    );
  }
}

/// The raised keyboard's CONTENT — what `SummonSurface` mounts in its expanded
/// region for the keyboard kind. Transient: see the library doc.
class SummonKeyboard extends ConsumerStatefulWidget {
  /// Creates the content.
  const SummonKeyboard({super.key});

  @override
  ConsumerState<SummonKeyboard> createState() => _SummonKeyboardState();
}

class _SummonKeyboardState extends ConsumerState<SummonKeyboard> {
  late final SummonKeyboardResources _resources;

  /// Per mount, seeded from the host's synchronous landing pad (Rule 3).
  late final PageController _pageController;

  /// The visible page — drives the tab bar's selected state.
  late int _currentPage;

  /// The registered handler, stored so [dispose] can compare by **identity**.
  /// A fresh tear-off would be a different object every time it is written.
  late final void Function(SummonSurfaceKind) _handler = _onSurfaceDismissed;

  /// The shell controller, cached at registration so [dispose] needs no
  /// inherited lookup (illegal that late in the lifecycle).
  SummonShellController? _controller;
  bool _registered = false;

  @override
  void initState() {
    super.initState();
    _resources = SummonKeyboardScope.of(context);
    _currentPage = _resources.landingPad.index;
    // Rule 3: the restore IS the constructor argument. Nothing after this
    // line may move the page on its own.
    _pageController = PageController(initialPage: _currentPage);
    // Rule 4: focus at the tap, only on Type — the other three pads want the
    // height the IME would take.
    if (_currentPage == KeyboardPad.type.index) {
      _resources.focusNode.requestFocus();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Registered HERE, not in initState, and once — the `summon_trackpad.dart`
    // shape verbatim (Rule 1).
    if (_registered) return;
    _registered = true;
    _controller = SummonScope.of(context)..onSurfaceDismissed = _handler;
  }

  /// The single seam fires for whichever surface is LEAVING — the lower and the
  /// swap both route through it — so this branches on the outgoing kind.
  void _onSurfaceDismissed(SummonSurfaceKind outgoing) {
    if (outgoing != SummonSurfaceKind.keyboard) return;
    _resources.surfaceDismissed();
  }

  @override
  void dispose() {
    // De-register ONLY if the seam still holds OUR handler: on a swap Flutter
    // runs the INCOMING widget's didChangeDependencies BEFORE the OUTGOING
    // widget's dispose, so an unconditional clear here would erase the raised
    // trackpad's freshly-registered handler (14-02's identity guard, mirrored).
    final controller = _controller;
    if (controller != null &&
        identical(controller.onSurfaceDismissed, _handler)) {
      controller.onSurfaceDismissed = null;
    }
    _pageController.dispose();
    super.dispose();
  }

  /// Swipe settle and tab jumps land here: persist the pad (which also moves
  /// the host's landing pad, seeding the NEXT summon), raise the IME on Type,
  /// lower it elsewhere, update the tab bar.
  void _onPageChanged(int i) {
    ref.read(summonPadProvider.notifier).set(KeyboardPad.values[i]);
    if (i == KeyboardPad.type.index) {
      _resources.focusNode.requestFocus();
    } else {
      _resources.focusNode.unfocus();
    }
    setState(() => _currentPage = i);
  }

  /// Tab tap: haptic + the 200ms ease page animation; [_onPageChanged]
  /// handles persistence and the IME as the page settles.
  void _onTabSelected(KeyboardPad pad) {
    hapticTick();
    _pageController.animateToPage(
      pad.index,
      duration: const Duration(milliseconds: 200),
      curve: Curves.ease,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Transition-only snapshot (value-equal), read at the CONTENT and never at
    // the shell — the same rule `summon_trackpad.dart` states. No connection
    // chrome renders here in any state (D-15-02): disconnected mutes the caps
    // and chips and nothing else.
    final status = ref.watch(connectionStatusProvider);
    final authed = status.chip == ChipStatus.connected;

    // TOOLTIPS ARE OFF ON THIS MOUNT (15-UI-SPEC CR-1), and it is a frame-one
    // correctness fix, not a taste call. `KeyCap` wraps any cap with a tooltip
    // in a Material `Tooltip`, whose `RawTooltip` asserts an `Overlay`
    // ancestor. `SummonShell` sits at `MaterialApp.builder`, so this surface
    // is a SIBLING of the Navigator and has none — and four of the Type pad's
    // seven extras caps carry a tooltip, so the DEFAULT pad would throw on the
    // first frame of the first summon. Outside the deck, so the two
    // route-hosted mounts keep their tooltips. The rejected alternatives are
    // the trackpad's: a private `Overlay` would render the tooltip clipped
    // inside the slab, and the shell's surface `Positioned` carries no height
    // to hang one on. The caps' accessible names survive on the glyph itself
    // (`KeyCap`'s `semanticLabel`, CR-2).
    return TooltipVisibility(
      visible: false,
      child: ListenableBuilder(
        // Rule 5: the host's tick, consumed HERE and nowhere wider.
        listenable: _resources.repaint,
        builder: (context, _) => KeyboardDeck(
          key: kSummonKeyboardKey,
          controller: _resources.controller,
          pageController: _pageController,
          onPageChanged: _onPageChanged,
          current: KeyboardPad.values[_currentPage],
          onSelect: _onTabSelected,
          enabled: authed,
          // D-15-01: the docked panel's mount — 80dp of extras row docked at
          // the bottom of a 263dp viewport, the rest deliberately inert.
          showHint: false,
          // D-15-10: `Expanded`. The 263dp is a consequence, never a constant.
        ),
      ),
    );
  }
}
