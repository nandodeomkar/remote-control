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
/// rather than visible text — the target itself renders no text.
const String kSummonHandleLabel = 'Dismiss';

/// Key on the drag-lock pill. Read by `test/shell/summon_trackpad_test.dart`:
/// the present/absent pair, the inertness tap, the CR-3 width measurement, and
/// the CR-2 case that asserts no pill survives a swap away and back.
const Key kSummonDragLockPillKey = Key('summon-drag-lock-pill');

/// The pill's label — the **compact** wording (D-14-07).
///
/// Deliberately NOT the full Trackpad screen's longer
/// `Drag locked — tap to drop`: that needs ~150dp at 12/400 and would not fit
/// the band's dead width at a 360dp viewport without a scale-down wrapper,
/// which is exactly what CR-3 refuses to ship. The wording itself is not new —
/// it is the retiring window's, promoted from an inline literal to a named
/// const on the move, per the house no-inline-copy rule.
const String kSummonDragLockLabel = 'Drag locked';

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
          // RIGHT dead width — equally inert, and it stays that way with the
          // pill in it: `IgnorePointer` is what keeps this side exactly as
          // dead as the left one.
          Expanded(child: _dragLockSlot()),
        ],
      ),
    );
  }

  /// The right dead width's contents: the drag-lock pill while locked, nothing
  /// otherwise — and nothing at all for a kind with no [dragLock].
  Widget _dragLockSlot() {
    final lock = dragLock;
    if (lock == null) return const SizedBox.shrink();

    return Center(
      // LOAD-BEARING, not tidy. A tappable target ~40dp from the dismiss
      // handle, in the band a thumb reaches for mid-drag, is a mis-tap that
      // lowers the surface while the PC's left button is still held — the
      // exact gesture SAFE-02 exists for. Tap-the-pad-to-release already
      // works, so a tappable pill buys nothing and costs that (D-14-07).
      child: IgnorePointer(
        // The conditional render IS the animation (Discretion D4). No animated
        // opacity, no fade, no cross-fade, for two reasons worth keeping
        // beside the code: a state colour that fades is a state you cannot
        // READ mid-transition, and an opacity animation forces a saveLayer per
        // frame inside the surface that carries the trackpad's hot path — one
        // of only two real jank sources the research names.
        //
        // The builder is also what keeps the rebuild local: only this subtree
        // rebuilds on a lock change, so the pad's `Listener` never does.
        child: ValueListenableBuilder<bool>(
          valueListenable: lock,
          builder: (context, locked, _) => locked
              ? const _SummonDragLockPill(key: kSummonDragLockPillKey)
              : const SizedBox.shrink(),
        ),
      ),
    );
  }
}

/// The inline drag-lock indicator — the retiring window's compact pill
/// (`floating_trackpad_window.dart:289-320`), re-homed with exactly three
/// changes: horizontal padding 10 -> 12, the label promoted to
/// [kSummonDragLockLabel], and **no scale-down wrapper**.
///
/// # Why there is no scale-down wrapper here (CR-3)
///
/// Recorded so a future test does not "discover" its absence as a bug. With
/// the shipped face at 12/400 the pill measures ~107dp, against a dead width
/// of 136dp even at a 320dp viewport — it fits everywhere, with headroom.
/// But under the **Flutter widget-test font** every glyph advances a full em,
/// so `Drag locked` measures ~132dp and the pill ~172dp, which exceeds the
/// 156dp dead width at a 360dp viewport and reports a `RenderFlex` overflow
/// that does not exist on any device. That is the same artefact as two other
/// confirmed non-existent overflows in this project. **Any test that renders
/// this pill must drive the 411dp reference viewport**, where even the test
/// font fits with room to spare. Adding a wrapper to silence a narrower test
/// would shrink a label the owner reads fine — Phase 18's C6 lesson.
///
/// (The banned wrapper and the banned opacity animation are described rather
/// than named throughout this file, because their absence is enforced by a
/// source grep and a doc comment that spells them trips it.)
///
/// The 12/4 padding makes the pill exactly 24dp tall — the same number as
/// [kSummonGlyphSize], leaving 12dp of clearance above and below it inside the
/// 48dp band. The 999 radius is a stadium, not a measurement, and is the
/// shipped form of both existing drag-lock pills.
class _SummonDragLockPill extends StatelessWidget {
  const _SummonDragLockPill({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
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
            kSummonDragLockLabel,
            style: TextStyle(
              color: kText,
              fontSize: 12,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}
