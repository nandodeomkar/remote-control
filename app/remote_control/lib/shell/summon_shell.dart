/// The app-scope summon host (13-01/13-02, BAR-01, BAR-02, BAR-05, SUM-01,
/// SUM-02, SUM-03, SAFE-03, MOT-01).
///
/// Mounted **once**, at `MaterialApp.builder`, so its subtree is an ancestor of
/// the `Navigator` and therefore reaches all 14 screens including `home:` with
/// zero per-screen edits. The alternative — a per-route shell — was rejected
/// because it yields N `KeyboardInputController`s, so a Shift locked on the hub
/// would stay physically held on the PC with no chip anywhere to release it.
///
/// Because there is **no route above the `Navigator`**, this widget deliberately
/// contains **no `PopScope`**: `PopScope` registers with `ModalRoute.of(context)`
/// and that is null here, making a shell-level `PopScope` a silent no-op — no
/// error, no assert, no log (`widgets/pop_scope.dart:196-201`). Back handling
/// lives one scope down, in the per-route [SummonBackGuard]. Test S3 in
/// `test/shell/summon_back_guard_spike_test.dart` exists precisely so that
/// anyone who later "simplifies" the guard up into this file gets a red test
/// naming the reason.
///
/// **The BAR-05 reservation.** The `Navigator` is wrapped in one `MediaQuery`
/// that adds [kSummonBarHeight] to `padding.bottom` **and** `viewPadding.bottom`
/// and leaves `viewInsets` **deliberately untouched**. That last part is the
/// load-bearing half: `Scaffold` strips `viewInsets.bottom` from its body
/// (`resizeToAvoidBottomInset`, default true) but passes `padding` through
/// unchanged when there is no `bottomNavigationBar` or `persistentFooterButtons`
/// — and no screen in `lib/` has either. So the Scaffold still shrinks by the
/// real IME while every screen's `SafeArea` additionally consumes the injected
/// 56. Both IME states land on the bar's top edge with no conditional logic:
///
/// | IME  | padding.bottom here | injected | Scaffold body bottom | after SafeArea |
/// |------|---------------------|----------|----------------------|----------------|
/// | down | Pbot (e.g. 48)      | Pbot + 56| window bottom        | bottom − 48 − 56 |
/// | up   | 0 (engine-collapsed)| 0 + 56   | IME top              | IME top − 56     |
///
/// Every screen's child order is byte-identical before and after this
/// injection — nothing is inserted into any screen's tree, only the inherited
/// metrics change.
///
/// # The five-child `Stack`, and why the ordering is load-bearing
///
/// 1. the injected-`MediaQuery` `Navigator`; 2. the rehomed banner slot;
/// 3. the hidden-IME slot; 4. the raised surface; 5. **the bar, last**.
///
/// Later `Stack` children **paint on top**, so the bar occludes the surface
/// while the surface slides up from behind it — that is what makes the
/// "emerges from behind the bar" effect free, with no clip and no offscreen
/// layer (research P9 names `saveLayer` as one of only two real jank sources
/// here). And `Stack` hit-tests in **reverse paint order**, so the bar wins
/// taps inside its own rect on every frame of a raise and a lower, which is
/// BAR-02's "stays visible and tappable the whole time".
///
/// The surface is a `Positioned` **sibling** of the `Navigator` and never an
/// ancestor of it, so nothing beneath it is re-laid-out, resized, reflowed or
/// scrolled (SUM-02). This is not an IME-style resize contract.
///
/// # Why the bar layer is an `Overlay`
///
/// `SummonIconButton` carries a `Tooltip` as an ancestor of its `InkWell` —
/// binding, because a disabled button does not surface its own tooltip and
/// BAR-03's blocked label is the one string this phase spends words on. A
/// `Tooltip` asserts on an `Overlay` ancestor **at build time**, and the shell's
/// chrome is a *sibling* of the `Navigator`, so the `Navigator`'s own overlay is
/// below it and out of reach. The bar therefore rides in its own full-screen
/// `Overlay`: full-screen so a tooltip is positioned against the window rather
/// than squeezed into the 56dp band, and its own so nothing about the
/// `Navigator` changes. The layer passes hit tests through everywhere except
/// the bar's rect, which is asserted in `summon_shell_test.dart`.
///
/// The bar's offset is re-read inside that layer from the layer's own context.
/// That context is a sibling of the injection, not a descendant of it, so it
/// sees the same raw ancestor metrics this widget reads — and it registers its
/// own dependency, so the bar retargets across an IME animation on its own.
/// Both sites call [summonBarBottomOffset], so they cannot disagree; invariant
/// I1 (`surfaceRect.bottom == barRect.top`) is the executable proof.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../keyboard/summon_keyboard.dart';
import '../net/connection_providers.dart';
import '../theme/tokens.dart';
import '../widgets/uipi_banner.dart';
import 'summon_bar.dart';
import 'summon_geometry.dart';
import 'summon_scope.dart';
import 'summon_surface.dart';

/// The app-scope host for the summon bar and its raised surface.
///
/// Takes the `Navigator` as [child] (that is what `MaterialApp.builder` hands
/// it) and renders it as a `Positioned.fill` **sibling** of the shell's own
/// chrome — never an ancestor of it. That is SUM-02: raising a surface
/// re-lays-out nothing beneath it, and a tappable widget in the body outside
/// the surface's rect keeps receiving taps.
class SummonShell extends ConsumerStatefulWidget {
  /// The `Navigator` subtree handed over by `MaterialApp.builder`.
  final Widget child;

  /// Creates the shell.
  const SummonShell({super.key, required this.child});

  @override
  ConsumerState<SummonShell> createState() => _SummonShellState();
}

class _SummonShellState extends ConsumerState<SummonShell>
    with TickerProviderStateMixin {
  /// The app-lifetime controller. Created here and never replaced, which is why
  /// [SummonScope.updateShouldNotify] can return false — all reactivity rides
  /// the controller's notifiers, not the inherited widget's identity.
  late final SummonShellController _controller = SummonShellController();

  /// The one raise controller: **one controller, two budgets**. 200ms up
  /// (MOT-01), 150ms down as the reverse duration. `TickerProviderStateMixin`
  /// rather than the single-ticker mixin because plan 13-03 adds the swap
  /// controller (D-13-10) to this same `State`.
  late final AnimationController _raise = AnimationController(
    vsync: this,
    duration: kSummonRaiseDuration,
    reverseDuration: kSummonLowerDuration,
  );

  /// Enter decelerates, exit accelerates — the house vocabulary, and no new
  /// curve type. A tap landing mid-animation reverses from the **live** value
  /// with no queue and no input lockout, which is the framework default: a
  /// 150ms reverse from 0.5 settles in ~75ms because the duration scales by the
  /// remaining distance.
  ///
  /// **No reduced-motion branch, and that is a decision rather than an
  /// omission** (13-UI-SPEC § Motion Budgets rule 7). A 200/150ms translate
  /// with no parallax, no scale, no blur and no opacity is already inside every
  /// reduced-motion guideline, so gating it on the platform's
  /// remove-animations accessibility flag would buy nothing — and it would
  /// double the timing surface MOT-01 has to pin, because every budget below
  /// would then exist in two variants and only one of them would be tested.
  late final CurvedAnimation _curvedRaise = CurvedAnimation(
    parent: _raise,
    curve: Curves.easeOut,
    reverseCurve: Curves.easeIn,
  );

  /// The swap controller — D-13-10's **one motion** (plan 13-03).
  ///
  /// Rests at 1, which is the "the surface is showing [_toKind]" position. A
  /// swap runs it 0 → 1 while [_raise] stays untouched at 1, so the surface
  /// resizes to the other surface's height **without ever detaching from the
  /// bar**. There is no lower-then-raise anywhere in this file, and a 150ms
  /// lower followed by a 200ms raise is exactly what this controller exists to
  /// make impossible.
  late final AnimationController _swap = AnimationController(
    vsync: this,
    duration: kSummonSwapDuration,
    value: 1,
  );

  /// Which surface is on screen, including while it animates back down. Null
  /// only once the lower has fully settled, so the slab is never yanked out
  /// from under its own exit animation.
  SummonSurfaceKind? _rendered;

  /// The swap's two lerp endpoints — **kinds, never dp figures**.
  ///
  /// This is the whole point of storing them this way. The rendered height is a
  /// build-time derivation of the live ancestor metrics (plan 13-02), so an IME
  /// inset change retargets the surface on the very next frame; caching either
  /// endpoint as a number at raise time or at swap time would reintroduce
  /// exactly the snapshot 13-RESEARCH §5 files as an anti-pattern. The damage
  /// is worst at **rest**, where [_swap] sits at 1 and the rendered height
  /// would be a frozen figure that no longer tracks `available` at all.
  SummonSurfaceKind _fromKind = SummonSurfaceKind.trackpad;

  /// The endpoint the swap is heading to; equal to [_fromKind] at rest, which
  /// makes the lerp an identity that is still *evaluated* every build.
  SummonSurfaceKind _toKind = SummonSurfaceKind.trackpad;

  /// True only while a swap is being armed at its starting value.
  ///
  /// Rewinding the swap controller to 0 to start a fresh forward reports a
  /// transient `dismissed` — the same status a *settled reverse* reports, and
  /// [_onSwapStatus] would read it as "the swap ended where it began" and
  /// collapse both endpoints onto the outgoing kind. The swap would then run
  /// its whole 200ms between two identical heights and the surface would never
  /// resize. This flag is what tells the two apart.
  bool _armingSwap = false;

  /// The bar's own layer. Created once — an `OverlayEntry` must not be rebuilt
  /// into existence per frame.
  late final OverlayEntry _barLayer = OverlayEntry(builder: _buildBarLayer);

  @override
  void initState() {
    super.initState();
    _controller.raised.addListener(_onRaisedChanged);
    _raise.addStatusListener(_onRaiseStatus);
    _swap.addStatusListener(_onSwapStatus);
  }

  @override
  void dispose() {
    _controller.raised.removeListener(_onRaisedChanged);
    _raise.removeStatusListener(_onRaiseStatus);
    _swap.removeStatusListener(_onSwapStatus);
    _curvedRaise.dispose();
    _swap.dispose();
    _raise.dispose();
    _controller.dispose();
    super.dispose();
  }

  /// Drives the two controllers off the controller's own notifier. The bar's
  /// tap handler calls `SummonShellController.toggle(kind)` and nothing else —
  /// the summon path pushes, pops and replaces no route.
  ///
  /// Exactly three transitions land here, and the dismiss seam fires on two of
  /// them. **The shell owns the seam, not `SummonShellController`**: the seam
  /// reports a surface *leaving the screen*, and the screen is what this widget
  /// knows about. Firing it from the state object as well would report every
  /// surface twice, which is worse than reporting it zero times — Phase 15
  /// would release a modifier that a later frame re-holds.
  void _onRaisedChanged() {
    final raise = _controller.raised.value;
    final showing = _rendered;

    // ── LOWER ────────────────────────────────────────────────────────────
    // Reverse from the LIVE value: no queue, no input lockout. A reverse from
    // a half-raised surface settles in roughly half the lower duration because
    // the controller scales by the remaining distance.
    //
    // A mid-swap tap on the DESTINATION icon lands here too, and deliberately:
    // by then the shell is already committed to the destination kind, so under
    // D-13-10 the showing surface's own icon lowers it. `_swap` is left running
    // underneath — cancelling it would snap the rendered height on the tap
    // frame, and holding the lower until it finished would be the input lockout
    // this file refuses everywhere else.
    if (raise == null) {
      if (showing != null) _controller.onSurfaceDismissed?.call(showing);
      unawaited(_raise.reverse());
      return;
    }

    // ── RAISE ────────────────────────────────────────────────────────────
    // Both endpoints are the raised kind, so the lerp is an identity — but it
    // is still evaluated in `build`, so the resting surface keeps tracking the
    // live `available`.
    if (showing == null) {
      setState(() {
        _rendered = raise.surface;
        _fromKind = raise.surface;
        _toKind = raise.surface;
      });
      _swap.value = 1;
      unawaited(_raise.forward());
      return;
    }

    // A no-op re-raise of the surface already showing. `raise()` already
    // guards this; the guard is repeated because the shell must never restart
    // a motion that nothing asked for.
    if (showing == raise.surface) return;

    // ── SWAP ─────────────────────────────────────────────────────────────
    // `_raise` is UNTOUCHED and stays at 1. One motion.
    _controller.onSurfaceDismissed?.call(showing);
    setState(() => _rendered = raise.surface);
    if (_swap.isAnimating) {
      // Mid-swap, a tap on the ORIGIN icon is a swap back. There are only two
      // kinds, so serve it by reversing (or re-forwarding) from the live value
      // rather than by reassigning the endpoints — which is what keeps the
      // motion continuous without ever capturing a size mid-flight.
      unawaited(
        raise.surface == _fromKind ? _swap.reverse() : _swap.forward(),
      );
      return;
    }
    setState(() {
      _fromKind = showing;
      _toKind = raise.surface;
    });
    _armingSwap = true;
    _swap.value = 0;
    _armingSwap = false;
    unawaited(_swap.forward());
  }

  /// **D-14-12 — clearing `_rendered` here IS the raised trackpad's unmount,
  /// and Phase 14 made that load-bearing.**
  ///
  /// This line predates Phase 14 and reads like housekeeping. It is not: at the
  /// lower's animation end it takes the whole surface subtree out of the tree,
  /// which is what runs `TrackpadCore.dispose` — releasing the **process-wide,
  /// ref-counted keep-awake hold** that core acquires on mount. Left mounted,
  /// the raised trackpad would keep the phone's screen alive on every screen for
  /// the whole session, a drain with no symptom until the phone is hot.
  ///
  /// Phase 15's raised keyboard keeps its STATE mounted (an attached IME, the
  /// modifier FSM and the landing pad are expensive and visible to lose) — but
  /// not by teaching this method about kinds. Its CONTENT unmounts here
  /// exactly like the trackpad's; its state lives above this listener's reach,
  /// in `SummonKeyboardHost`. Keep this method kind-agnostic: the reasoning for
  /// both halves lives in `summon_trackpad.dart`'s library doc ("Why this
  /// content unmounts on dismiss") and `summon_keyboard.dart`'s ("The split").
  ///
  /// Because the unmount lands at animation END, the hold is held for the
  /// ~150ms of the lower. That cost is accepted knowingly: unmounting at the
  /// gesture would slide a bare slab off screen instead of the surface the
  /// owner is watching leave. The **drag-lock release** is NOT deferred with it
  /// — SAFE-02 fires at the gesture through
  /// `SummonShellController.onSurfaceDismissed`, which is exactly why that seam
  /// exists rather than relying on this unmount.
  void _onRaiseStatus(AnimationStatus status) {
    if (status == AnimationStatus.dismissed && _rendered != null) {
      setState(() => _rendered = null);
    }
  }

  /// Collapses the two endpoints onto the kind now showing once a swap settles,
  /// so there is exactly one resting representation. Both branches are
  /// identity-preserving: the rendered height before and after the collapse is
  /// the same number, re-derived from the same live `available`.
  void _onSwapStatus(AnimationStatus status) {
    if (_armingSwap || _fromKind == _toKind) return;
    if (status == AnimationStatus.completed) {
      setState(() => _fromKind = _toKind);
    } else if (status == AnimationStatus.dismissed) {
      setState(() => _toKind = _fromKind);
      _swap.value = 1;
    }
  }

  /// The bar layer, built inside its own `Overlay` — see the library doc.
  Widget _buildBarLayer(BuildContext context) {
    // Sibling of the injection, so this is the RAW ancestor query, and reading
    // it here registers the layer's own metrics dependency.
    final viewPadding = MediaQuery.viewPaddingOf(context);
    final viewInsets = MediaQuery.viewInsetsOf(context);
    final barBottomOffset = summonBarBottomOffset(
      viewPaddingBottom: viewPadding.bottom,
      viewInsetsBottom: viewInsets.bottom,
    );

    // BAR-04's suppression (the QR scanner) rebuilds ONLY this Positioned; the
    // cached child means the bar itself is not rebuilt by a suppression change,
    // and the rest of the shell never hears about it at all.
    return ValueListenableBuilder<bool>(
      valueListenable: _controller.barVisible,
      builder: (context, visible, child) => visible
          ? Positioned(
              left: 0,
              right: 0,
              bottom: barBottomOffset,
              height: kSummonBarHeight,
              child: child!,
            )
          : const SizedBox.shrink(),
      child: const SummonBar(),
    );
  }

  @override
  Widget build(BuildContext context) {
    // App-lifetime singleton — watching a plain Provider never rebuilds. The
    // shell sits on the trackpad's hot path on every screen, so it deliberately
    // does NOT watch connectionStatusProvider: the bar watches the value-equal
    // connectionStatusProvider itself, keeping that rebuild scoped to the bar.
    final service = ref.watch(connectionServiceProvider);

    // The RAW, UN-INJECTED ancestor query — read into locals BEFORE any
    // MediaQuery wrap is constructed below, and BEFORE any geometry is
    // computed. Reading the injected (+56) copy back for arithmetic is a silent
    // 56px error on the reference device with the IME down (RESEARCH F3, the
    // nastiest discriminator: nothing looks broken, there is just dead space).
    //
    // MediaQuery.of subscribes to ALL metrics on purpose: the shell must
    // rebuild across the whole IME animation. Building the data straight off
    // `View.of(context)` is banned here for exactly that reason — it registers
    // no dependency, so the shell would freeze at whatever metrics it first saw
    // (RESEARCH F4). For the same reason this widget installs NO metrics
    // observer at all: at this scope the query is not value-equal across the
    // IME animation, so rebuilds are already automatic. The docked panel's
    // observer is deleted, not ported.
    final mq = MediaQuery.of(context);
    // viewPaddingOf, never paddingOf: `padding.bottom` collapses to 0 while the
    // IME is up (the engine subtracts the inset) and `viewPadding` does not, so
    // the bar's own offset arithmetic must ride viewPadding. Same rule the
    // docked panel states at keyboard_panel.dart:399-403.
    final viewPadding = MediaQuery.viewPaddingOf(context);

    final barBottomOffset = summonBarBottomOffset(
      viewPaddingBottom: viewPadding.bottom,
      viewInsetsBottom: mq.viewInsets.bottom,
    );
    final available = summonAvailableHeight(
      windowHeight: mq.size.height,
      viewPaddingTop: viewPadding.top,
      viewPaddingBottom: viewPadding.bottom,
      viewInsetsBottom: mq.viewInsets.bottom,
    );

    final rendered = _rendered;

    return SummonScope(
      controller: _controller,
      // Phase 15: the raised keyboard's PERSISTENT half — controller, hidden
      // field focus node, IME producer, landing pad. Above the Stack so both
      // the hidden-IME slot (3) and the surface (4) can reach it; below
      // SummonScope because it assigns `hiddenImeNode`. It never calls
      // setState, so wrapping here adds no rebuild to this subtree.
      child: SummonKeyboardHost(
        child: Material(
          color: kBg,
          child: Stack(
            children: [
              // 1. The Navigator, with the bar reserved. `viewInsets` is
              //    deliberately NOT modified here — see the library doc: the
              //    Scaffold must keep shrinking by the real IME, and only
              //    padding/viewPadding carry the bar's reservation.
              Positioned.fill(
                child: MediaQuery(
                  data: mq.copyWith(
                    padding: mq.padding.copyWith(
                      bottom: mq.padding.bottom + kSummonBarHeight,
                    ),
                    viewPadding: viewPadding.copyWith(
                      bottom: viewPadding.bottom + kSummonBarHeight,
                    ),
                  ),
                  child: widget.child,
                ),
              ),
              // 2. The rehomed UIPI-banner slot (SAFE-03). Copied from
              //    bubble_scaffold.dart:175-183, which is the sole production
              //    mount in lib/ today. Phase 16 moves that mount here when it
              //    deletes BubbleScaffold — without this slot the deletion
              //    silently removes the SRV-05 advisory and no test catches it.
              //    Top-anchored, IgnorePointer inside UipiBanner, never steals a
              //    body touch.
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: SafeArea(
                  bottom: false,
                  child: UipiBanner.forService(service),
                ),
              ),
              // 3. The hidden-IME slot. Since Phase 15 it holds the raised
              //    keyboard's `HiddenTextInput` (via `SummonKeyboardImeField`),
              //    mounted from app start and NEVER unmounted — which is why the
              //    first keystroke after any summon is never dead (SURF-03).
              //
              //    THE CONSTRAINT (RESEARCH OQ-2 / PITFALLS P4, and the reason
              //    the host shape is a one-way door): the hidden field must be a
              //    SIBLING of the animating chrome, never a descendant of it. A
              //    field inside a Transform/animated subtree loses its connection
              //    to the platform text input while that subtree animates or
              //    rebuilds, and the IME closes mid-gesture.
              //
              //    SECURITY (T-13-04): this slot carries no Semantics label and
              //    the shell logs nothing about focus. `HiddenTextInput`'s
              //    existing ExcludeSemantics / no-logging contract must NOT be
              //    weakened now that Phase 15 fills the slot — a pairing PIN
              //    typed on the phone is a credential that must never leave the
              //    phone, and must never reach the semantics tree either.
              const Positioned(
                left: 0,
                bottom: 0,
                width: 1,
                height: 1,
                child: SummonKeyboardImeField(),
              ),
              // 4. The raised surface. Its bottom edge rests exactly on the bar's
              //    top edge (invariant I1), and it slides in with a translate and
              //    nothing else: an opacity wrapper would force an offscreen
              //    layer per frame and an implicitly-animated position would
              //    re-lay-out per frame. The chrome is passed as AnimatedBuilder's
              //    cached `child`, so it is built once per raise rather than once
              //    per frame.
              //
              //    The slot is ALWAYS present and collapses to a zero-height box
              //    when nothing is up, rather than dropping out of the children
              //    list: a `Stack` matches its children by position, so a slot
              //    that appears and disappears shifts the bar's layer onto a
              //    fresh element and its already-mounted `OverlayEntry` is then
              //    re-inserted into a second `Overlay`, which asserts. The keys
              //    below are the belt to that braces.
              //
              //    The `Positioned` carries no `height`: the slab sizes itself
              //    from the swap lerp below, and left+right+bottom already fix
              //    everything else. Stating a height here as well would be a
              //    second derivation site, and a second site is how two numbers
              //    drift apart.
              Positioned(
                key: const ValueKey<String>('summon-surface-layer'),
                left: 0,
                right: 0,
                bottom: barBottomOffset + kSummonBarHeight,
                child: rendered == null
                    ? const SizedBox.shrink()
                    : AnimatedBuilder(
                        // OUTER = the swap, so it runs only while the height is
                        // actually changing. Through a plain raise the swap sits
                        // at rest, this builder does not run, and the slab is
                        // built exactly once per raise — the cached-child rule
                        // 13-02 established, preserved.
                        animation: _swap,
                        builder: (context, _) {
                          // BOTH endpoints re-derived from the live `available`
                          // on EVERY build, from KINDS rather than from stored
                          // numbers. This is what makes an IME metric change
                          // retarget the surface at rest and mid-swap alike; a
                          // cached dp figure here is 13-RESEARCH F4 going red.
                          final fromHeight =
                              summonSurfaceHeight(_fromKind, available);
                          final toHeight =
                              summonSurfaceHeight(_toKind, available);
                          final slab = fromHeight +
                              (toHeight - fromHeight) *
                                  Curves.easeOut.transform(_swap.value);
                          return AnimatedBuilder(
                            animation: _curvedRaise,
                            builder: (context, child) => Transform.translate(
                              offset:
                                  Offset(0, (1 - _curvedRaise.value) * slab),
                              child: child,
                            ),
                            // D-14-13 — THE CONTENT FLIPS AT SWAP START, NOT AT
                            // SWAP END, and that is the decision rather than an
                            // oversight. `rendered` takes the incoming kind the
                            // moment the swap is committed (`_rendered` is set
                            // before `_swap.forward()` above), while only the
                            // HEIGHT lerps. So for the ~200ms of a swap the
                            // incoming surface renders inside a still-resizing
                            // box — the raised trackpad briefly lays out at the
                            // keyboard's height and back.
                            //
                            // Flipping at swap END would need a THIRD kind
                            // variable beside `_fromKind`/`_toKind` — the kind
                            // currently PAINTED, distinct from both endpoints —
                            // and a fourth state to reconcile when a swap is
                            // reversed mid-flight (which `_onSwap` explicitly
                            // supports). DO NOT ADD ONE. The cost of the current
                            // behaviour is bounded by CR-4: the pad is the only
                            // flexible child, so a shorter box shrinks the pad
                            // and never the 56dp button bar.
                            child: SummonSurface(kind: rendered, height: slab),
                          );
                        },
                      ),
              ),
              // 5. The bar — LAST, so it paints over the sliding surface and
              //    hit-tests before it. See the library doc for why the layer is
              //    an Overlay rather than a bare Positioned.
              //
              //    The bar renders over modal routes — the pairing sheet, the
              //    sensitivity sheet, the power confirm dialog. That is an
              //    accepted consequence of an app-scope host AND SC4 requires it
              //    (the keyboard icon must be visibly disabled ON the pairing
              //    sheet, which is only possible if the bar is there). Do not add
              //    a second suppressor for it.
              Positioned.fill(
                key: const ValueKey<String>('summon-bar-layer'),
                child: Overlay(initialEntries: [_barLayer]),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
