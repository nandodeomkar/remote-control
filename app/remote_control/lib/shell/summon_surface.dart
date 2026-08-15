/// The raised surface slab (13-02, 14-01, SUM-01, SUM-02, SUM-03, SURF-01,
/// D-13-07, D-13-08, D-14-02, 13-UI-SPEC § Geometry → The raised surface,
/// 14-UI-SPEC § Geometry → The composition).
///
/// A [kSurface] slab with a square 1px [kHairline] top rule, holding the 48dp
/// handle band above the content box [summonSurfaceContentHeight] yields.
///
/// # Phase 14 fills the trackpad branch
///
/// The expanded region is no longer empty for [SummonSurfaceKind.trackpad]: it
/// holds [SummonTrackpad] — the pad plus its 56dp L/M/R bar. **The paragraph
/// below stays true for the keyboard kind only**, where Phase 15 fills the
/// same slot. The slab itself does not fork: one widget, one height from the
/// one shared derivation, a branch on [SummonSurface.kind] and nothing else.
///
/// Phase 13's emptiness rationale, still binding for the keyboard kind: **its
/// emptiness was the deliverable** (D-13-08) — no placeholder label, no hint,
/// no illustration, no debug height readout. An empty-state sentence would be
/// the only string in the phase that ships in order to be deleted, and it is
/// precisely the kind of throwaway artefact that can confuse a failure during
/// the geometry UAT that phase existed to run.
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
/// # load-bearing, even though nothing inside consumes padding yet
///
/// `KeyboardTabBar` carries its own `SafeArea` (`key_pads.dart:349-353`). In
/// the docked panel that inner `SafeArea` contributes exactly 0, because an
/// ancestor had already stripped the bottom padding. **Nothing has stripped it
/// here** — the surface is a `Positioned` sibling of the shell's injection, not
/// a descendant of any screen's `SafeArea` — so the moment Phase 15 mounts the
/// tab bar this surface would silently grow by the 24-48dp of the gesture-nav
/// inset. That is research failure mode F5: invisible in Phase 13, wrong in
/// Phase 15, and impossible to attribute by then.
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
  /// The difference is the height the shell hands over AND, since Phase 14,
  /// the content: [SummonSurfaceKind.trackpad] fills the expanded region with
  /// [SummonTrackpad], every other kind keeps Phase 13's empty region until
  /// Phase 15 fills it.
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
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
