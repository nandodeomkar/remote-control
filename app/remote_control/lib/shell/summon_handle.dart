/// The raised surface's 48dp handle band — **SUM-05's third dismiss route**
/// since Phase 14 (13-02, 14-03, D-13-07, D-14-05..D-14-10, SUM-05, SUM-06,
/// 14-UI-SPEC § Geometry → The handle band, with the pill).
///
/// D-13-07 shipped the band in Phase 13 so the geometry this phase pins is the
/// geometry that ships: Phase 14 attaches behaviour to a box that already
/// reserves the space, with no re-derivation and no second round of five-device
/// viewport tests. The band is [kSummonHandleBandHeight] tall and full width;
/// the tap target inside it is a **real 48x48 box**, not an icon-sized hit
/// region, so an accessibility service has something to drive (SUM-05).
///
/// # Where the recognizer is — the rule this phase existed to get right
///
/// There is now exactly one gesture recognizer here, and **where** it sits
/// matters more than what it does. It is a `GestureDetector` that is a **child
/// of the band's [Row]** — a spatially-disjoint SIBLING of the pad's raw
/// `Listener`, which is a descendant of the `Expanded` *below* the band. It is
/// never an ancestor of that `Listener`, and nothing in the widget path from
/// the `Listener` up to the slab root may become one.
///
/// The reason is invisible until the trackpad is actually inside the surface:
/// the trackpad is a raw pointer listener that never enters the gesture arena,
/// so an ancestor recognizer would win uncontested after ~18dp of slop while
/// the cursor has been moving since 10dp — and every dismiss would nudge the PC
/// cursor invisibly, because the user is looking at the laptop rather than at
/// the phone. That is the `floating_trackpad_window.dart:245-257` rule verbatim,
/// and plan 14-04's source guard is what keeps it true against a future
/// refactor.
///
/// # Tap only, and the dead width stays dead (D-14-08, D-14-09)
///
/// No pan, no vertical or horizontal drag, no fling, no long-press, no
/// double-tap, and no swipe-to-dismiss wrapper. A second recognizer 48dp above
/// a raw pointer surface is the exact risk SUM-06 exists to retire, and tap is
/// the only variant an accessibility service drives natively — which is
/// SUM-05's literal requirement. (Named without their API spellings on purpose:
/// this file's ban on those recognizers is enforced by a source grep, and a
/// doc comment that quotes them trips it.)
///
/// Both `Expanded` dead widths carry **no recognizer and no opaque hit-test
/// wrapper of their own**. A thumb landing near the surface's top edge does
/// *nothing* rather than dismissing: a full-width tap band 0dp above a 231dp
/// pad is SUM-06's failure mode arriving through the front door instead of
/// through the gesture arena.
///
/// # Why the target cannot move (D-14-06)
///
/// Two **equal-flex** [Expanded] siblings put the 48x48 target at
/// `[(W-48)/2, (W+48)/2]` — byte-identical to the rect `Center` produced in
/// Phase 13 — and an `Expanded` sizes from its *constraints*, never from its
/// child. So the pill in the right dead width can neither displace nor resize
/// the target, in any state. Nothing on a dismiss affordance may shift under
/// the thumb; the failure mode is reaching for the handle mid-drag and hitting
/// something else.
///
/// # Why this glyph
///
/// `drag_handle_rounded`, not the six-dot grip the floating window uses. That
/// one means "drag me around the screen" — the wrong verb for a dismiss handle.
/// And not a hand-drawn pill, which would be a new off-grid measurement for a
/// glyph that already exists in the pinned icon family. The glyph is always
/// [kMuted], with no enabled / disabled / raised / connected / pressed
/// variation, because it is an affordance rather than a state.
library;

import 'package:flutter/widgets.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../theme/tokens.dart';
import 'summon_geometry.dart';
import 'summon_scope.dart';

/// Key on the 48dp band.
const Key kSummonHandleKey = Key('summon-handle');

/// Key on the 48x48 dismiss target — the [Semantics] node that carries the
/// button role, the label and the tap action, and whose rendered rect IS the
/// target's rect.
///
/// Read by `test/shell/summon_trackpad_test.dart`: the real-tap case, the
/// `SemanticsOwner`-driven case, and the `Rect`-equality case that pins the
/// target immovable across pill-absent, pill-present and the keyboard kind's
/// pill-free band.
const Key kSummonHandleTargetKey = Key('summon-handle-target');

/// The handle's screen-reader name. Phase 13 shipped the label on an **inert**
/// target; Phase 14 wires the action to it (SUM-05). It is a semantics label
/// rather than visible text — the band renders no text at all.
const String kSummonHandleLabel = 'Dismiss';

/// The 48dp handle band. See the library doc for the contract.
class SummonHandle extends StatelessWidget {
  /// The parent-owned drag-lock state the band's right dead width READS, or
  /// null for a kind with no drag-lock concept.
  ///
  /// Nullable on purpose: `SummonSurface` passes its notifier for the trackpad
  /// and null for every other kind, which is how Phase 15's raised keyboard
  /// keeps a pill-free band without a second band widget. This widget never
  /// drives the notifier — `TrackpadCore` does, from the content BELOW the
  /// band — so the pill's rebuild stays local and the pad's `Listener` subtree
  /// never rebuilds off drag-lock.
  final ValueNotifier<bool>? dragLock;

  /// Creates the handle band.
  const SummonHandle({super.key, this.dragLock});

  @override
  Widget build(BuildContext context) {
    // The dismiss callback is the shell's ONE lower path, reached through the
    // scope the band is already inside (`summon_shell.dart:377`) — nothing is
    // injected. Routing through `lower()` is what makes the handle fire the
    // same seam the bar icon and the back gesture fire, so SAFE-02's dismiss
    // flush covers this route for free rather than needing its own wiring.
    void dismiss() => SummonScope.of(context).lower();

    return SizedBox(
      key: kSummonHandleKey,
      height: kSummonHandleBandHeight,
      width: double.infinity,
      child: Row(
        children: [
          // LEFT dead width — permanently inert. No recognizer, no opaque
          // hit-test wrapper, nothing to tap (D-14-09).
          const Expanded(child: SizedBox.shrink()),
          Semantics(
            key: kSummonHandleTargetKey,
            // D-14-10: button + tap action, so TalkBack announces
            // "Dismiss, button" and a double-tap fires it — the most
            // discoverable form on a linear sweep. A `SemanticsAction.dismiss`
            // -only variant was considered and rejected as a menu action.
            //
            // The explicit `onTap` here PAIRED with `excludeFromSemantics: true`
            // on the detector is deliberate: it produces exactly ONE node
            // carrying the flag, the label and the action together, so SC4 is a
            // direct falsifiable read rather than a question about how two
            // nodes merged.
            button: true,
            label: kSummonHandleLabel,
            onTap: dismiss,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTap: dismiss,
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
          // RIGHT dead width — equally inert. Plan 14-03 task 2 fills it with
          // the drag-lock pill, which is `IgnorePointer` and therefore leaves
          // this side exactly as dead as the left one.
          const Expanded(child: SizedBox.shrink()),
        ],
      ),
    );
  }
}
