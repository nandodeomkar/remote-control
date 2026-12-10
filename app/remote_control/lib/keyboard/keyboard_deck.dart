/// The shared keyboard deck (Phase 15, D-15-09, D-15-10, 15-UI-SPEC § Geometry
/// → The composition) — the four pads, the modifier chip row and the bottom
/// tab bar, built ONCE for all three keyboard mounts.
///
/// Before Phase 15 the full Keyboard screen and the trackpad-docked panel each
/// built this tree inline, byte-identical but for four values. The raised
/// keyboard is the third mount, and a third copy is exactly what quick
/// `260809-ipc` existed to delete — so the tree moved here, and the four values
/// became parameters:
///
/// | Parameter     | Full screen          | Docked panel             | Raised keyboard |
/// |---------------|----------------------|--------------------------|-----------------|
/// | [padHeight]   | `null` (`Expanded`)  | `panelPadHeight(...)`    | `null`          |
/// | [showHint]    | `true`               | `false`                  | `false`         |
/// | [enabled]     | `authed`             | `widget.enabled`         | `authed`        |
/// | [imeSlot]     | its `HiddenTextInput`| `null`                   | `null`          |
///
/// # This widget is the TREE only — never paging state (D-15-09)
///
/// The [PageController], the page-changed handler and the tab-select handler
/// stay with each mount and are injected. That is forced, not a preference:
/// the docked panel's deck leaves the tree on collapse and the raised
/// keyboard's leaves it at every lower, while each mount's paging state must
/// outlive (or deliberately not outlive) that. A `StatelessWidget` with no
/// state of its own is what lets one tree serve three different lifecycles.
///
/// # Three things that must NEVER move in here
///
///  * **`TooltipVisibility`.** The raised mount needs tooltips off (there is no
///    `Overlay` above the shell's surface layer — 15-UI-SPEC CR-1). Inside the
///    deck it would strip the arrow caps' tooltips from the two shipped mounts
///    too, which sit under a route and keep theirs.
///  * **`HiddenTextInput` construction.** Each mount owns its field and its
///    `FocusNode`; the full screen hands its field in through [imeSlot] only
///    so its element order stays byte-identical to what shipped.
///  * **Any keep-alive.** `allowImplicitScrolling: false` is hard-wired below:
///    leaving a pad must DISPOSE its caps, because that dispose IS the CR-01
///    release for a key held across a swipe.
///
/// # `Expanded` in production — never a computed pad height (D-15-10)
///
/// With [padHeight] null the pad is the column's only flexible child, so the
/// chip row and the tab bar lay out at their natural heights and the pad takes
/// the rest. The raised keyboard's 263dp is therefore a CONSEQUENCE, never a
/// constant: its test-only `summonPadHeight` re-derives it from the named
/// chrome consts ([kKeyboardChipRowHeight], [kKeyboardTabBarHeight]), and
/// nothing in production consumes that figure.
library;

import 'package:flutter/material.dart';

import '../settings/haptics.dart';
import 'key_pads.dart';
import 'key_rows.dart';
import 'keyboard_input_controller.dart';
import 'modifier_chip.dart';
import 'modifier_fsm.dart';

/// The four pads + chip row + tab bar. See the library doc for the contract.
class KeyboardDeck extends StatelessWidget {
  /// The mount's shared stuck-key owner (D-95). Every cap and chip closes over
  /// this one object — the deck never constructs one.
  final KeyboardInputController controller;

  /// The mount's paging controller. Owned by the mount (D-15-09).
  final PageController pageController;

  /// Swipe settle AND tab/restore jumps land here — the mount persists the
  /// pad and applies its own IME rule.
  final ValueChanged<int> onPageChanged;

  /// The pad the tab bar shows as selected.
  final KeyboardPad current;

  /// Tab tap — the mount runs the haptic and animates [pageController].
  final void Function(KeyboardPad pad) onSelect;

  /// False renders every cap and chip in the gated, muted state ("muted, not
  /// red"). The tab bar stays interactive regardless — it is navigation.
  final bool enabled;

  /// Whether the Type pad renders its centred hint canvas. Only the full
  /// screen shows it.
  final bool showHint;

  /// `null` ⇒ the pad viewport is `Expanded` (the full screen and the raised
  /// keyboard). A number ⇒ an exact box of that height inside a
  /// `MainAxisSize.min` column (the docked panel's `panelPadHeight`).
  final double? padHeight;

  /// An always-mounted widget placed between the pad viewport and the chip
  /// row. The full screen passes its `HiddenTextInput` here so its element
  /// order is the one it shipped with; the other two mounts pass `null`.
  final Widget? imeSlot;

  /// Creates the deck.
  const KeyboardDeck({
    super.key,
    required this.controller,
    required this.pageController,
    required this.onPageChanged,
    required this.current,
    required this.onSelect,
    required this.enabled,
    this.showHint = true,
    this.padHeight,
    this.imeSlot,
  });

  static const _chipMods = [
    (Mod.ctrl, 'Ctrl'),
    (Mod.alt, 'Alt'),
    (Mod.shift, 'Shift'),
    (Mod.win, 'Win'),
  ];

  /// The persistent modifier chip row (visible on EVERY pad — equal Expanded
  /// widths, sm gaps, md horizontal / sm vertical padding). Its rendered
  /// height is [kKeyboardChipRowHeight].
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
                state: controller.stateOf(mod),
                enabled: enabled,
                onTap: () => controller.chipTap(mod),
                onLongPress: () => controller.chipLongPress(mod),
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// The swipeable deck: the four pads, each on the same six-field cap
  /// contract closing over [controller].
  Widget _pages() {
    return PageView(
      controller: pageController,
      // Leaving a pad disposes its caps — CR-01's release mechanism. Implicit
      // scrolling would pre-build neighbours and retain the outgoing page's
      // State; never enable it.
      allowImplicitScrolling: false,
      onPageChanged: onPageChanged,
      children: [
        TypePad(
          showHint: showHint,
          enabled: enabled,
          onKeyDown: controller.keyDown,
          onKeyUp: controller.keyUp,
          onKeyTapWithMods: controller.keyTapWithMods,
          hasArmedMods: controller.hasArmedMods,
          onPressHaptic: hapticTick,
        ),
        ArrowsPad(
          enabled: enabled,
          onKeyDown: controller.keyDown,
          onKeyUp: controller.keyUp,
          onKeyTapWithMods: controller.keyTapWithMods,
          hasArmedMods: controller.hasArmedMods,
          onPressHaptic: hapticTick,
        ),
        NumpadPad(
          enabled: enabled,
          onKeyDown: controller.keyDown,
          onKeyUp: controller.keyUp,
          onKeyTapWithMods: controller.keyTapWithMods,
          hasArmedMods: controller.hasArmedMods,
          onPressHaptic: hapticTick,
        ),
        FnPad(
          enabled: enabled,
          onKeyDown: controller.keyDown,
          onKeyUp: controller.keyUp,
          onKeyTapWithMods: controller.keyTapWithMods,
          hasArmedMods: controller.hasArmedMods,
          onPressHaptic: hapticTick,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final height = padHeight;
    return Column(
      mainAxisSize: height == null ? MainAxisSize.max : MainAxisSize.min,
      children: [
        if (height == null)
          Expanded(child: _pages())
        else
          SizedBox(height: height, child: _pages()),
        ?imeSlot,
        _chipRow(),
        // Bottom pad selector — always interactive (navigation, not sends;
        // the caps and chips carry the gating).
        KeyboardTabBar(current: current, onSelect: onSelect),
      ],
    );
  }
}
