/// The raised surface slab (13-02, 14-01, SUM-01, SUM-02, SUM-03, SURF-01,
/// D-13-07, D-13-08, D-14-02, 13-UI-SPEC § Geometry → The raised surface,
/// 14-UI-SPEC § Geometry → The composition).
///
/// A [kSurface] slab with a square 1px [kHairline] top rule, holding the 48dp
/// handle band above the content box [summonSurfaceContentHeight] yields.
///
/// # Phases 14 and 15 fill the two branches
///
/// The expanded region holds [SummonTrackpad] for [SummonSurfaceKind.trackpad]
/// — the pad plus its 56dp L/M/R bar — and, since Phase 15, [SummonKeyboard]
/// for [SummonSurfaceKind.keyboard] — the shared four-pad deck, its chip row
/// and its tab bar. The slab itself does not fork: one widget, one height from
/// the one shared derivation, a branch on [SummonSurface.kind] and nothing
/// else. Both contents unmount with the slab at the lower's animation end; the
/// keyboard survives that only because its STATE lives above this widget, in
/// the shell-scope `SummonKeyboardHost` (`summon_keyboard.dart`).
///
/// # This widget owns the drag-lock notifier
///
/// [TrackpadCore.dragLock] is a **required** parameter, and 14-UI-SPEC
/// § Geometry rule 4 puts ownership on the widget that mounts both the band
/// and the content — which is this one. The `ValueNotifier<bool>` is created
/// in `initState`, disposed in `dispose`, passed DOWN to [SummonTrackpad]
/// (which forwards it to the core that drives it) and, from plan 14-03,
/// ACROSS to the handle band's pill (which reads it). That is what keeps the
/// pill's rebuild localised so the pad's `Listener` subtree never rebuilds off
/// drag-lock.
///
/// The surface has no loading state (its height is computed synchronously from
/// the ancestor metrics and it awaits nothing — the 200ms translate is motion
/// and must never be dressed as a loading affordance) and no error state (a
/// pathologically small `available` yields a short *clamped* surface, not a
/// failure).
///
/// # `MediaQuery.removePadding(removeBottom: true)` is mandatory and
/// # load-bearing — research failure mode F5
///
/// `KeyboardTabBar` carries its own `SafeArea(top: false)`
/// (`key_pads.dart`, inside `KeyboardTabBar.build`). In the docked panel that
/// inner `SafeArea` contributes exactly 0, because an ancestor had already
/// stripped the bottom padding. **Nothing has stripped it here** — the surface
/// is a `Positioned` sibling of the shell's injection, not a descendant of any
/// screen's `SafeArea` — and Phase 15 is the phase that mounts the tab bar.
///
/// The symptom, stated precisely (Phase 13 wrote it down wrong, and a
/// plausible wrong symptom sends the next reader to the wrong widget): the
/// surface itself CANNOT grow. Its height is a fixed `SizedBox` computed
/// OUTSIDE this widget, by the shell, before this widget is even constructed,
/// and the shell's `Positioned` carries no height. What happens instead is
/// that the tab bar pads itself taller than its 56dp by the gesture-nav inset
/// (24-48dp), and the `Expanded` pad viewport in the same fixed-height column
/// SHRINKS by exactly that much. Invariant I1 (`surfaceRect.bottom ==
/// barRect.top`) stays green throughout and does not catch it. It bites with
/// the IME DOWN only — with the IME up the engine has already collapsed
/// `padding.bottom` to 0 — which is the normal state on three of the four
/// pads. Pinned by a driven device-A test (`summon_keyboard_test.dart`) and a
/// source guard whose failure message names F5
/// (`test/hidden_ime_mount_guard_test.dart`).
///
/// The derived/chosen split, in `summon_geometry.dart`'s register: the slab
/// height is DERIVED (`summonSurfaceHeight`), the 1dp rule and 48dp band are
/// CHOSEN chrome, and the pad viewport is neither — it is whatever `Expanded`
/// leaves after the chip row and tab bar, and nothing inside this widget may
/// read `MediaQuery` to compute it.
///
/// # Square top edge — no radius, no shadow, no rounded clip
///
/// Four reasons, recorded so nobody "improves" it later:
///
///  1. a radius on a slab that is flush to both screen edges and resting on the
///     bar reads as a broken card, not a sheet;
///  2. honouring a radius means clipping the child, and a per-frame clip on the
///     surface that will hold the trackpad's hot path is exactly the
///     `saveLayer` cost research P9 names as one of only two real jank sources
///     here;
///  3. the in-tree precedent for this exact component — the docked keyboard
///     panel's 1px top rule — is square;
///  4. a drop shadow is a per-frame blur on a half-screen animating surface for
///     no information gain.
///
/// The `FloatingTrackpadWindow`'s 16px radius and shadow are correct **for a
/// floating card** and that card is being retired; do not port them.
library;

import 'package:flutter/widgets.dart';

import '../keyboard/summon_keyboard.dart';
import '../theme/tokens.dart';
import '../trackpad/summon_trackpad.dart';
import 'summon_geometry.dart';
import 'summon_handle.dart';
import 'summon_scope.dart';

/// Key on the surface slab. Tests read `surfaceRect` from this and assert
/// invariant I1 — `surfaceRect.bottom == barRect.top` — against it.
const Key kSummonSurfaceKey = Key('summon-surface');

/// The raised surface. See the library doc for the contract.
class SummonSurface extends StatefulWidget {
  /// Which surface this is.
  ///
  /// The difference is the height the shell hands over AND the content:
  /// [SummonTrackpad] for the trackpad (Phase 14), [SummonKeyboard] for the
  /// keyboard (Phase 15).
  final SummonSurfaceKind kind;

  /// The slab's height, from the shell's [summonSurfaceHeight] — the one shared
  /// derivation. Never computed here: a second derivation site is how the two
  /// numbers drift apart.
  final double height;

  /// Creates the slab.
  const SummonSurface({
    super.key,
    required this.kind,
    required this.height,
  });

  @override
  State<SummonSurface> createState() => _SummonSurfaceState();
}

class _SummonSurfaceState extends State<SummonSurface> {
  /// The parent-owned drag-lock handle — see the library doc. Created here,
  /// disposed here, passed DOWN only.
  late final ValueNotifier<bool> _dragLock;

  @override
  void initState() {
    super.initState();
    _dragLock = ValueNotifier<bool>(false);
  }

  @override
  void dispose() {
    _dragLock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MediaQuery.removePadding(
      context: context,
      removeBottom: true,
      child: SizedBox(
        key: kSummonSurfaceKey,
        height: widget.height,
        width: double.infinity,
        // NOT const since Phase 14: the subtree now holds the live trackpad.
        child: DecoratedBox(
          decoration: const BoxDecoration(
            color: kSurface,
            border: Border(
              top: BorderSide(color: kHairline, width: kSummonHairline),
            ),
          ),
          // A `Border` on a `DecoratedBox` is PAINTED, not laid out — it costs
          // zero height unless something reserves it. The content box Phases 14
          // and 15 inherit is `height - kSummonHairline -
          // kSummonHandleBandHeight`, so the rule must actually cost its 1dp
          // here or the expanded region is 1dp taller than the number those
          // phases were handed, and the handle band sits under the rule instead
          // of below it.
          child: Padding(
            padding: const EdgeInsets.only(top: kSummonHairline),
            child: Column(
              children: [
                // The notifier passes ACROSS to the band (which READS it for
                // the pill) as well as DOWN to the content (which DRIVES it) —
                // one source, two readers. Null for every other kind: the
                // keyboard has no drag-lock concept, and that is how Phase 15
                // gets a pill-free band without a second band widget.
                SummonHandle(
                  dragLock: widget.kind == SummonSurfaceKind.trackpad
                      ? _dragLock
                      : null,
                ),
                // The one branch. The trackpad's content is a SIBLING below
                // the band, never an ancestor of it — the pad's raw `Listener`
                // must never sit under a gesture recognizer (SUM-06).
                Expanded(
                  child: widget.kind == SummonSurfaceKind.trackpad
                      ? SummonTrackpad(dragLock: _dragLock)
                      : const SummonKeyboard(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
