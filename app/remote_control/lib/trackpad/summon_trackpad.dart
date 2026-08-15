/// The raised trackpad surface's CONTENT — the pad plus its L/M/R bar
/// (14-01, SURF-01, SAFE-02, D-14-01, D-14-03, D-14-04, D-14-12, D-14-15,
/// 14-UI-SPEC § Geometry → The composition).
///
/// This is the third parent of [TrackpadCore], after the full Trackpad screen
/// and the retiring floating window. It owns no cursor logic of its own: it
/// composes an `Expanded` pad above a fixed 56dp [MouseButtonsBar] inside the
/// content box `summonSurfaceContentHeight` hands it, and reads `authed` for
/// both.
///
/// # Rule 1 — this widget mounts the SAME engine the full screen mounts
///
/// SURF-01's "cursor input on the raised surface behaves exactly as it does on
/// the full Trackpad screen" holds **by construction**, because there is one
/// [TrackpadCore] and this file only positions it. Never copy-and-adapt the
/// pad, never fork the classifier, never add a second `Listener`: a forked pad
/// would pass every test in this phase on the day it shipped and drift
/// silently afterwards, with the symptom appearing on the PC where nobody is
/// looking. The only thing this file may ever change about the pad is the box
/// it is laid out in.
///
/// # Rule 2 — the raised surface adds NO connection chrome (D-14-04)
///
/// No `ConnectionHeaderChip`, no `ReconnectingBannerSlot`, no status dot, no
/// latency readout, no spinner, no skeleton, no shimmer, no dimmed-pending
/// variant, and no `kError` anywhere — in any connection state. A disconnected
/// PC is **state**, not an error: [TrackpadCore]'s hint flips to
/// `Not connected` and the button bar mutes through `enabled: authed`
/// ("muted, not red"). The surface covers only the bottom ~336dp, so the
/// screen underneath keeps its own chip and banner visible, and a second
/// `ConnectionHeaderChip` here would double a 500ms poll cadence for no new
/// information.
///
/// Two more absences, recorded so nobody "improves" them later:
///
///  * **No floating affordance over the pad** (D-14-03) — no pointer-speed
///    (tune) button, no keyboard-panel toggle, no open-full shortcut. This is
///    the quick-access pad; the full Trackpad screen keeps the knobs, which is
///    precisely the distinction RET-03 was confirmed on. Sensitivity is a
///    shared provider, so tuning it on the full screen applies here.
///  * **No card chrome** — no `Container` border, no corner radius, no shadow,
///    no rounded clip, and no hairline between the pad and the bar. Those
///    belong to the floating card that is being retired; the slab is flush to
///    both screen edges and rests on the bar. The composition SHAPE is copied
///    from that retiring window, but its file is never imported here — Phase
///    16 deletes it, and an import would block the deletion.
///
/// # Rule 3 — `authed` is read HERE, at the content, never at the shell
///
/// The value-equal `connectionStatusProvider` watch below is the same snapshot
/// `trackpad_screen.dart:141-145` takes. Never a `ConnectionService.changes`
/// subscription and never a `Timer.periodic`: pulling connection state up into
/// the shell's build would break the shell's cached-child rule, which is what
/// keeps the slab built once through a plain raise (research P9, rebuild
/// scope).
///
/// The drag-lock [ValueNotifier] is **parent-owned** — `SummonSurface` creates
/// and disposes it, this widget only passes it down. [TrackpadCore.dragLock]
/// is a required parameter, and keeping ownership at the widget that mounts
/// both the band and the content is what lets plan 14-03's pill rebuild
/// locally while the `Listener` subtree never rebuilds off drag-lock.
///
/// # Why this content unmounts on dismiss (D-14-12)
///
/// The raised trackpad's content **unmounts** at the lower's animation end,
/// while Phase 15's raised keyboard will stay mounted. That asymmetry is
/// deliberate, and it is not a tidiness preference.
///
/// [TrackpadCore] acquires a **process-wide, ref-counted keep-awake hold** in
/// `initState` and releases it in `dispose` (D-14, RESEARCH Pitfall 4). Left
/// mounted-but-hidden, this widget would therefore keep the phone's screen from
/// ever sleeping — on every screen, for the whole session, whether or not the
/// surface is up. That is a battery drain with **no symptom until the phone is
/// hot**: nothing on screen changes, no test fails, and the owner discovers it
/// as "this app kills my battery". There is nothing visual to preserve across
/// the gap either — the content is a dot grid, a hint `Text` and three buttons,
/// all rebuilt in one frame — so the split costs nothing and buys the hold back.
/// The keyboard has the opposite trade (an attached IME and pad-page state that
/// is expensive and visible to lose), which is why the two policies differ.
///
/// **Unifying the two policies is exactly what SAFE-02's explicit seam exists to
/// survive.** If a later refactor makes this content stay mounted, the dismiss
/// flush must still run — which is why it is `TrackpadCoreState.dismissed()`,
/// called from the registration below, rather than an unmount side effect.
///
/// One "fix" is specifically forbidden: calling `keepAwake.release()` on dismiss
/// while leaving `acquire()` in `initState` **is not symmetric** — it drops a
/// hold this core never took a second time, so a Presenter show running
/// underneath loses the hold keeping its screen alive mid-talk. It passes a
/// naive "does the screen sleep after dismiss?" check and fails silently in the
/// one situation that matters. The pairing lives inside [TrackpadCore]'s own
/// lifecycle; leave it there.
library;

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

/// Key on the wrapper immediately around the raised surface's [TrackpadCore]
/// (the core itself carries the `GlobalKey` the dismiss seam needs). Tests read
/// its rendered rect to assert the protected 231dp of pad, and drive pointer
/// streams at its centre — both resolve to the pad's own `Listener`.
const Key kSummonTrackpadPadKey = Key('summon-trackpad-pad');

/// Key on the raised surface's [MouseButtonsBar]. Tests read its rendered
/// height (56) and locate the `M` button — the app's only middle-click route.
const Key kSummonTrackpadButtonsKey = Key('summon-trackpad-buttons');

/// The raised trackpad surface's content. See the library doc for the contract.
class SummonTrackpad extends ConsumerStatefulWidget {
  /// Parent-owned drag-lock state, created and disposed by `SummonSurface` and
  /// passed straight down to [TrackpadCore] (which drives it). This widget
  /// never reads it — plan 14-03's pill in the handle band does.
  ///
  /// Required rather than optional because [TrackpadCore.dragLock] is
  /// required, and because an owner-optional notifier is how two mounts end up
  /// disposing the same object.
  final ValueNotifier<bool> dragLock;

  /// Creates the raised surface's content over a parent-owned [dragLock].
  const SummonTrackpad({
    super.key,
    required this.dragLock,
  });

  @override
  ConsumerState<SummonTrackpad> createState() => _SummonTrackpadState();
}

class _SummonTrackpadState extends ConsumerState<SummonTrackpad> {
  /// Cached once for the button bar's clicks — the hot path's own service read
  /// lives inside [TrackpadCore] and never pays a provider lookup per event.
  late final ConnectionService _service;

  /// The handle onto the live [TrackpadCoreState], so the dismiss seam can
  /// reach [TrackpadCoreState.dismissed] — the core's class doc says it is
  /// public precisely so a parent may do this.
  ///
  /// Created ONCE here and **never rebuilt**. A re-keyed subtree recreates
  /// `TrackpadCoreState`, which would churn the ref-counted keep-awake hold and
  /// re-run `initState`'s subscriptions on something as ordinary as a
  /// connection blip (14-UI-SPEC § Discretion D3's one binding constraint).
  final GlobalKey<TrackpadCoreState> _coreKey = GlobalKey<TrackpadCoreState>();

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
    _service = ref.read(connectionServiceProvider);
  }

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

  /// SAFE-02: the single dismiss seam (D-13-10) fires for whichever surface is
  /// LEAVING — the lower and the swap both route through it — so this branches
  /// on the outgoing kind rather than assuming it is ours.
  void _onSurfaceDismissed(SummonSurfaceKind outgoing) {
    if (outgoing != SummonSurfaceKind.trackpad) return;
    _coreKey.currentState?.dismissed();
  }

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

  /// L/M/R bar press: reliable click + the same haptic tick as tap-clicks —
  /// the `trackpad_screen.dart:93-96` body, verbatim. `middle` reaches the PC
  /// through here and nowhere else (D-14-01): a tap is left click and a
  /// two-finger tap is right click, so no gesture produces a middle click.
  void _onMouseButton(String button) {
    _service.sendReliable(ClickMsg(button: button));
    hapticTick();
  }

  @override
  Widget build(BuildContext context) {
    // Transition-only snapshot (value-equal): rebuilds on lifecycle changes,
    // NEVER on the move path (Phase-2 invariant, research P9). Read at the
    // CONTENT — see library doc rule 3.
    final status = ref.watch(connectionStatusProvider);
    final authed = status.chip == ChipStatus.connected;

    // TOOLTIPS ARE OFF ON THIS MOUNT, and it is a correctness fix rather than
    // a taste call. `MouseButtonsBar`'s per-button `Tooltip` builds a
    // `RawTooltip`, which asserts "No Overlay widget found" unless an
    // `Overlay` is an ancestor. Both existing mounts sit under a route, so the
    // Navigator's overlay serves them; this one does NOT — `SummonShell` is
    // installed at `MaterialApp.builder`, so the surface layer is a SIBLING of
    // the Navigator and nothing above it is an `Overlay`. Without this wrapper
    // the raised trackpad throws on its first frame.
    //
    // The two rejected alternatives, recorded so nobody re-litigates them:
    // giving this subtree its own `Overlay` would render the tooltip INSIDE
    // the 336dp slab, clipped and useless, and adding one to the shell's
    // surface layer is impossible without a height (the `Positioned` carries
    // none by design — the slab sizes itself). Editing `mouse_buttons.dart` is
    // forbidden by 14-UI-SPEC CR-1. `TooltipVisibility` is the framework's own
    // lever for exactly this, and it costs nothing here: the labels are the
    // single characters L / M / R, the bar is click-on-DOWN (a long press is
    // already a press), and a popup over the pad is chrome the § Non-Goals
    // list rules out anyway.
    return TooltipVisibility(
      visible: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The pad is the content box's ONLY flexible child, so it absorbs
          // every clamp (14-UI-SPEC CR-4). The bar and the handle band never
          // shrink: a 30dp pad is still a pad, a squeezed button bar is not,
          // and a hidden one loses middle click. If this ever overflows, the
          // sanctioned fix is kSummonTrackpadHeight — never a scroll view, a
          // FittedBox, a minimum-height fallback, or hiding the bar.
          Expanded(
            // A widget has ONE key, and the core's must be the `_coreKey` that
            // reaches its State for the dismiss flush — so the test-facing
            // locator moves one level out onto this `KeyedSubtree`. It is a
            // proxy with no render object of its own, so `find.byKey` still
            // resolves to the pad's `Listener` and every rect/gesture read
            // against `kSummonTrackpadPadKey` measures the same box it did
            // before.
            child: KeyedSubtree(
              key: kSummonTrackpadPadKey,
              child: TrackpadCore(
                key: _coreKey,
                authed: authed,
                dragLock: widget.dragLock,
                // 22px window-surface dot grid: the raised slab is the retiring
                // window's size class, not the full screen's (D-14 discretion).
                dotTile: kTrackpadDotTileWindow,
              ),
            ),
          ),
          // 56dp, the retiring window's bar height rather than the full
          // screen's 64 (D-14-01). `enabled: authed` is the muted-not-red gate
          // both existing mounts already use; mouse_buttons.dart derives its
          // 40dp per-button floor from this height, so there is no overflow.
          MouseButtonsBar(
            key: kSummonTrackpadButtonsKey,
            onPress: _onMouseButton,
            enabled: authed,
            height: 56,
          ),
        ],
      ),
    );
  }
}
