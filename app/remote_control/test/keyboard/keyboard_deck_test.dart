/// KeyboardDeck — the extraction's own contract (Phase 15, plan 15-01,
/// D-15-09, D-15-10, 15-VALIDATION Wave 0).
///
/// The two shipped mounts' frozen suites (`keyboard_panel_test.dart`,
/// `keyboard_screen_test.dart`) prove the extraction is behaviour-neutral FOR
/// THEM. This suite pins what the deck promises to any mount, including the
/// raised keyboard that has no suite of its own until plan 15-02:
///
///  1. all four pads are reachable through the one `PageView`, and the chip
///     row and tab bar render on every pad;
///  2. `padHeight: null` ⇒ the pad viewport is FLEXIBLE: it takes exactly the
///     box minus the two named chrome consts, so the 263dp a raised keyboard
///     gets is a consequence of `Expanded`, never a constant;
///  3. `padHeight: n` ⇒ an exact `n`-tall viewport in a column that sizes to
///     its content (the docked panel's shape);
///  4. `imeSlot` lands BETWEEN the pad viewport and the chip row, and is
///     absent when null;
///  5. `enabled: false` mutes the chips (a tap sends nothing) while the tab bar
///     stays interactive — navigation is never gated;
///  6. 15-UI-SPEC CR-2: icon-only caps carry their accessible name on the
///     glyph itself, so it survives `TooltipVisibility(visible: false)`.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:remote_control/keyboard/key_pads.dart';
import 'package:remote_control/keyboard/key_rows.dart';
import 'package:remote_control/keyboard/keyboard_deck.dart';
import 'package:remote_control/keyboard/keyboard_input_controller.dart';
import 'package:remote_control/keyboard/modifier_chip.dart';
import 'package:remote_protocol/remote_protocol.dart';

void main() {
  late List<RemoteMessage> sent;
  late StreamController<void> changes;
  late KeyboardInputController controller;
  late PageController pages;
  late List<KeyboardPad> selected;

  setUp(() {
    sent = <RemoteMessage>[];
    changes = StreamController<void>.broadcast();
    controller = KeyboardInputController(
      send: sent.add,
      changes: changes.stream,
      isDisconnected: () => false,
      onChanged: () {},
    );
    pages = PageController();
    selected = <KeyboardPad>[];
  });

  tearDown(() {
    pages.dispose();
    controller.dispose();
    changes.close();
  });

  Widget deck({
    double? padHeight,
    Widget? imeSlot,
    bool enabled = true,
    double boxHeight = 383,
  }) =>
      MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              key: const Key('deck-box'),
              width: 411,
              height: padHeight == null ? boxHeight : null,
              child: KeyboardDeck(
                controller: controller,
                pageController: pages,
                onPageChanged: (_) {},
                current: KeyboardPad.type,
                onSelect: selected.add,
                enabled: enabled,
                showHint: false,
                padHeight: padHeight,
                imeSlot: imeSlot,
              ),
            ),
          ),
        ),
      );

  testWidgets('1. all four pads are reachable, chips + tab bar on every pad',
      (t) async {
    await t.pumpWidget(deck());
    for (final pad in KeyboardPad.values) {
      pages.jumpToPage(pad.index);
      await t.pump();
      for (final def in capsForPad(pad)) {
        expect(find.byKey(ValueKey('cap-${def.code}')), findsOneWidget,
            reason: '${pad.name} must render its declared cap ${def.code}');
      }
      expect(find.byType(ModifierChip), findsNWidgets(4));
      expect(find.byType(KeyboardTabBar), findsOneWidget);
    }
  });

  testWidgets(
      '2. padHeight: null ⇒ the pad viewport is flexible — box minus the two '
      'named chrome consts', (t) async {
    for (final box in const <double>[383, 221]) {
      await t.pumpWidget(deck(boxHeight: box));
      expect(
        t.getSize(find.byType(PageView)).height,
        box - kKeyboardChipRowHeight - kKeyboardTabBarHeight,
        reason: 'the pad is the ONLY flexible child (D-15-10)',
      );
      expect(t.getSize(find.byType(KeyboardTabBar)).height,
          kKeyboardTabBarHeight);
    }
  });

  testWidgets('3. padHeight: n ⇒ an exact n-tall viewport, column sized to fit',
      (t) async {
    await t.pumpWidget(deck(padHeight: 80));
    expect(t.getSize(find.byType(PageView)).height, 80);
    expect(
      t.getSize(find.byType(KeyboardDeck)).height,
      80 + kKeyboardChipRowHeight + kKeyboardTabBarHeight,
    );
  });

  testWidgets('4. imeSlot sits between the pad viewport and the chip row',
      (t) async {
    const slotKey = Key('ime-slot');
    await t.pumpWidget(
      deck(imeSlot: const SizedBox(key: slotKey, width: 1, height: 1)),
    );
    final pad = t.getRect(find.byType(PageView));
    final slot = t.getRect(find.byKey(slotKey));
    final chip = t.getRect(find.byType(ModifierChip).first);
    expect(slot.top, pad.bottom);
    expect(chip.top, greaterThanOrEqualTo(slot.bottom));

    await t.pumpWidget(deck());
    expect(find.byKey(slotKey), findsNothing);
  });

  testWidgets('5. enabled: false mutes the chips; the tab bar stays live',
      (t) async {
    await t.pumpWidget(deck(enabled: false));
    await t.tap(find.text('Shift'));
    await t.pump();
    expect(sent, isEmpty, reason: 'a gated chip sends nothing');

    await t.tap(find.text('Numpad'));
    await t.pump();
    expect(selected, [KeyboardPad.numpad],
        reason: 'tabs are navigation and are never gated');
  });

  testWidgets(
      '6. CR-2: icon-only caps keep an accessible name with tooltips OFF',
      (t) async {
    final semantics = t.ensureSemantics();
    await t.pumpWidget(
      TooltipVisibility(visible: false, child: deck()),
    );
    // The Type pad's extras row carries the four arrow glyphs.
    for (final name in const ['Left', 'Up', 'Down', 'Right']) {
      expect(find.bySemanticsLabel(name), findsOneWidget,
          reason: '$name must stay announced without its tooltip');
    }
    semantics.dispose();
  });
}
