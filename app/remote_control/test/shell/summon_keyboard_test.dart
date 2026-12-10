// Phase 15 — the raised keyboard (SURF-02, SURF-03, SURF-04, SAFE-01) through
// the REAL shell at `MaterialApp.builder`, never a stand-in.
//
// Each numbered case names the requirement AND the wrong implementation it
// discriminates against, so a green run says something specific:
//
//  1. SC1 geometry, five driven devices — the pad viewport is EXACTLY the
//     test-only `summonPadHeight` (re-derived from named consts, never a
//     literal), and the chip row and tab bar sit fully inside the surface,
//     above the bar. Fails for a production `SizedBox(263)` that ignores the
//     clamp, and for any inner widget that eats height.
//  2. F5, device A with the IME DOWN (K-P5) — the tab bar is flush with the
//     surface bottom and the pad is not short by the gesture-nav inset. Fails
//     if `removePadding(removeBottom: true)` goes; invariant I1 would not.
//  3. CR-3, device D (101dp of pad) — Type and Numpad never overflow; Arrows
//     and Fn overflow by a BOUNDED, known amount (measured 11, asserted <=16).
//  4. CR-1 frame one — the DEFAULT Type pad and the Arrows pad both render
//     with no exception on the first frame of a summon. Fails without the
//     mount's TooltipVisibility (the tooltip needs an Overlay; there is none).
//  5. SC2 — the first keystroke after a summon reaches the PC, including the
//     first summon after launch and after a route push. Fails for any shape
//     whose field mounts with the surface (dead first key).
//  6. SC3 — the pad left on is the pad landed on, on the FIRST painted frame,
//     with a deliberately SLOW prefs fake and with a read-COUNTING one that
//     proves the read happened once, before the tap. Fails for a post-frame
//     `jumpToPage` restore (mutation-checked, see 15-02-SUMMARY).
//  7. SC4 / SAFE-01 — a locked Shift is released on the wire ONE frame after
//     the gesture, on all four routes (icon, back, handle, swap), and after a
//     trackpad raise/dismiss first (K-P3: a seam registered by the persistent
//     host would be dead by then).
//  8. E7 — dismiss purges the IME buffer back to the sentinel and the purge
//     itself sends nothing.
//  9. Stay-mounted — the hidden field's State survives raise/lower/re-raise
//     and a route push; `hiddenImeNode` is ASSIGNED (asserted directly).
// 10. D-15-08 — a local field stealing focus while the keyboard is raised
//     cannot disable the icon that dismisses it.
// 11. D-15-15/16 — a route keyboard blocks raising; arriving while raised it
//     lowers the surface and SAFE-01 fires.
// 12. D-15-19 — a swap from the trackpad onto Type focuses the field at swap
//     START, and the surface settles on the grown-IME height.
// 13. SUM-06 for the deck — 30 horizontal page swipes and 30 vertical drags on
//     the raised deck leave the surface raised, checked per iteration.
// 14. T-13-04 — the hidden field stays under ExcludeSemantics.
//
// LOCATION BY KEY, NEVER BY GLYPH: `Symbols.keyboard_rounded` is both the
// bar's keyboard icon and the Type tab's glyph inside the raised deck.
// `pumpAndSettle` is used for navigation settling only, never before a
// geometry or timing assertion.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remote_protocol/remote_protocol.dart';

import 'package:remote_control/keyboard/diff_ops.dart';
import 'package:remote_control/keyboard/hidden_text_input.dart';
import 'package:remote_control/keyboard/key_pads.dart';
import 'package:remote_control/keyboard/key_rows.dart';
import 'package:remote_control/keyboard/keyboard_screen.dart';
import 'package:remote_control/keyboard/summon_keyboard.dart';
import 'package:remote_control/shell/summon_back_guard.dart';
import 'package:remote_control/shell/summon_bar.dart';
import 'package:remote_control/shell/summon_geometry.dart';
import 'package:remote_control/shell/summon_handle.dart';
import 'package:remote_control/shell/summon_icon_button.dart';
import 'package:remote_control/shell/summon_scope.dart';
import 'package:remote_control/shell/summon_surface.dart';

import 'summon_test_harness.dart';

const Duration _tick = Duration(milliseconds: 16);

/// TEST-ONLY (D-15-10, 15-UI-SPEC D3): the pad viewport the raised keyboard
/// should get, re-derived from the driven `available` and the NAMED chrome
/// consts. Production never computes this number — `Expanded` produces it —
/// which is exactly why the test must, from an independent derivation.
double summonPadHeight({required double available}) =>
    summonSurfaceHeightFor(SummonSurfaceKind.keyboard, available) -
    kSummonHairline -
    kSummonHandleBandHeight -
    kKeyboardChipRowHeight -
    kKeyboardTabBarHeight;

class _Device {
  final String id;
  final Size size;
  final double top;
  final double bottom;
  final double ime;
  const _Device(this.id, this.size, this.top, this.bottom, [this.ime = 0]);
}

const _a = _Device('A 411x891 nav48', Size(411, 891), 24, 48);
const _b = _Device('B 360x640 nav24', Size(360, 640), 24, 24);
const _c = _Device('C 411x891 IME290', Size(411, 891), 24, 24, 290);
const _d = _Device('D 360x640 IME290 (clamp)', Size(360, 640), 24, 24, 290);
const _e = _Device('E 360x640 IME150', Size(360, 640), 24, 24, 150);

void _drive(WidgetTester t, _Device d) =>
    driveView(t, size: d.size, top: d.top, bottom: d.bottom, ime: d.ime);

double _availableFor(_Device d) =>
    availableOf(size: d.size, top: d.top, bottom: d.bottom, ime: d.ime);

Finder get _surface => find.byKey(kSummonSurfaceKey);
Finder get _deck => find.byKey(kSummonKeyboardKey);
Finder _inDeck(Finder f) => find.descendant(of: _deck, matching: f);

Finder _capOf(KeyboardPad pad) =>
    _inDeck(find.byKey(ValueKey('cap-${capsForPad(pad).first.code}')));

Future<void> _raise(WidgetTester t, {Key icon = kSummonKeyboardIconKey}) async {
  await t.tap(find.byKey(icon));
  await t.pump();
  await t.pump(kSummonRaiseDuration);
  await t.pump(_tick);
}

/// The frame that starts the reverse, then the lower, then one tick for the
/// status listener's unmount to build.
Future<void> _settleLower(WidgetTester t) async {
  await t.pump();
  await t.pump(kSummonLowerDuration);
  await t.pump(_tick);
}

/// Seeds the raised keyboard's store so a suite can choose the landing pad.
KeyboardPadStore _storeOver(FakePrefsKv prefs) =>
    KeyboardPadStore(prefs: prefs, key: kSummonPadPrefsKey);

Future<RecordingService> _pumpWithPad(
  WidgetTester t,
  KeyboardPad pad, {
  RecordingService? service,
}) {
  final prefs = FakePrefsKv()..backing[kSummonPadPrefsKey] = pad.name;
  return pumpShell(
    t,
    nav: GlobalKey<NavigatorState>(),
    service: service,
    overrides: [summonPadStoreProvider.overrideWithValue(_storeOver(prefs))],
  );
}

KeyboardPad _shownPad(WidgetTester t) =>
    t.widget<KeyboardTabBar>(_inDeck(find.byType(KeyboardTabBar))).current;

Iterable<KeyMsg> _keys(RecordingService s, String action) =>
    s.reliable.whereType<KeyMsg>().where((m) => m.action == action);

SummonShellController _shellOf(WidgetTester t) =>
    SummonScope.of(t.element(find.byType(SummonBar)));

FocusNode _hiddenNode(WidgetTester t) =>
    t.widget<HiddenTextInput>(find.byType(HiddenTextInput)).focusNode;

TextEditingController _hiddenText(WidgetTester t) => t
    .widget<EditableText>(find.descendant(
      of: find.byType(HiddenTextInput),
      matching: find.byType(EditableText),
    ))
    .controller;

/// Locks Shift through the REAL chip (long-press) and proves the physical
/// hold reached the wire — a tripwire, so an FSM change fails loudly here
/// instead of hollowing the SAFE-01 cases out.
Future<void> _lockShift(WidgetTester t, RecordingService s) async {
  await t.longPress(_inDeck(find.text('Shift')));
  await t.pump();
  // The LOCKED chip adds a lock glyph beside the label; under the widget-test
  // face that row overflows its quarter cell even at 411dp. Same shared chip
  // geometry as the screen and panel (CHIP-01/CHIP-02, Phase 18).
  drainChipRowOverflow(t);
  expect(
    _keys(s, 'down').where((m) => m.code == 'ShiftLeft'),
    hasLength(1),
    reason: 'tripwire: the lock must start a physical Shift hold on the PC',
  );
}

void main() {
  setUp(installSummonTestPlatforms);

  // ── 1. SC1 geometry ────────────────────────────────────────────────────
  group('1. SC1 — the pad takes exactly what the chrome leaves', () {
    for (final d in const [_a, _b, _c, _e]) {
      testWidgets(d.id, (t) async {
        _drive(t, d);
        final s = await pumpShell(t, nav: GlobalKey<NavigatorState>());
        s.setAuthed(true);
        await _raise(t);

        expect(
          t.getSize(_inDeck(find.byType(PageView))).height,
          closeTo(summonPadHeight(available: _availableFor(d)), 0.01),
          reason: 'D-15-10: Expanded in production; the expected figure is '
              're-derived here from kSummonKeyboardHeight, the hairline, the '
              'handle band and the two named chrome consts',
        );
        final surface = t.getRect(_surface);
        final bar = t.getRect(find.byKey(kSummonBarKey));
        final tabs = t.getRect(_inDeck(find.byType(KeyboardTabBar)));
        final chips = t.getRect(_inDeck(find.text('Ctrl')));
        expect(tabs.bottom, closeTo(surface.bottom, 0.01));
        expect(surface.bottom, closeTo(bar.top, 0.01),
            reason: 'I1: the tab bar is above the bar, never behind it');
        expect(chips.top, greaterThan(surface.top));
        drainChipRowOverflow(t);
      });
    }
  });

  // ── 2. F5 ──────────────────────────────────────────────────────────────
  testWidgets(
      '2. F5 — device A, IME DOWN: the tab bar is flush and the pad is not '
      'short by the gesture-nav inset', (t) async {
    _drive(t, _a); // K-P5: with the IME up this would measure nothing
    await pumpShell(t, nav: GlobalKey<NavigatorState>());
    await _raise(t);

    expect(
      t.getSize(_inDeck(find.byType(KeyboardTabBar))).height,
      kKeyboardTabBarHeight,
      reason: 'F5 — KeyboardTabBar carries its own SafeArea. If this is 56 + '
          'the gesture-nav inset, the MediaQuery.removePadding(removeBottom: '
          'true) in summon_surface.dart has been removed or bypassed. '
          'Invariant I1 stays GREEN through this failure.',
    );
    expect(
      t.getSize(_inDeck(find.byType(PageView))).height,
      closeTo(summonPadHeight(available: _availableFor(_a)), 0.01),
      reason: 'F5 — the pad viewport shrinks by exactly the inset the tab bar '
          'swallowed; the surface itself cannot grow',
    );
  });

  // ── 3. CR-3 device D ───────────────────────────────────────────────────
  group('3. CR-3 — device D, 101dp of pad', () {
    // 15-RESEARCH §R8.2, copied so nobody re-measures it: every pad is
    // Padding(all: 16) around a Column. Flexible cells shrink below KeyCap's
    // 48dp floor harmlessly; INFLEXIBLE children cannot:
    //   Type(showHint:false) 48 extras row            -> floor  80 -> OK
    //   Arrows 56 short row + 24 lg gap               -> floor 112 -> over 11
    //   Numpad 3 x 8 gaps                              -> floor  56 -> OK
    //   Fn     56 Esc row + 3 x 8 gaps                 -> floor 112 -> over 11
    // Device D: available 270 -> surface 270 -> content 221 -> pad 101.
    // Accepted (Option 1); the fix for all three surfaces is a deferred item.
    for (final pad in KeyboardPad.values) {
      testWidgets(pad.name, (t) async {
        _drive(t, _d);
        await _pumpWithPad(t, pad);
        // Capture every layout report: `takeException` collapses two or more
        // into one opaque "Multiple exceptions" error, and this device raises
        // the chip-row overflow alongside the pad's.
        final reports = <String>[];
        final previous = FlutterError.onError;
        FlutterError.onError = (d) => reports.add(d.exceptionAsString());
        try {
          await _raise(t);
        } finally {
          FlutterError.onError = previous;
        }
        expect(_shownPad(t), pad);
        expect(
          t.getSize(_inDeck(find.byType(PageView))).height,
          closeTo(summonPadHeight(available: _availableFor(_d)), 0.01),
        );

        final vertical = <double>[];
        for (final text in reports) {
          if (text.contains('on the right')) continue; // CHIP-01, Phase 18
          final m = RegExp(r'overflowed by ([\d.]+) pixels on the bottom')
              .firstMatch(text);
          expect(m, isNotNull, reason: 'unexpected exception: $text');
          vertical.add(double.parse(m!.group(1)!));
        }
        if (pad == KeyboardPad.type || pad == KeyboardPad.numpad) {
          expect(vertical, isEmpty,
              reason: '${pad.name} fits 101dp with zero overflow');
        } else {
          for (final px in vertical) {
            expect(px, lessThanOrEqualTo(16),
                reason: '${pad.name}: bounded and known (measured 11)');
          }
        }
      });
    }
  });

  // ── 4. CR-1 frame one ──────────────────────────────────────────────────
  for (final pad in const [KeyboardPad.type, KeyboardPad.arrows]) {
    testWidgets(
        '4. CR-1 — frame ONE of a summon on ${pad.name} throws nothing (the '
        'tooltip Overlay wall)', (t) async {
      _drive(t, _a);
      await _pumpWithPad(t, pad);
      await t.tap(find.byKey(kSummonKeyboardIconKey));
      await t.pump();
      expect(t.takeException(), isNull,
          reason: 'four of Type\'s seven extras caps carry a tooltip; without '
              'TooltipVisibility(visible: false) this is a red box');
      expect(_capOf(pad), findsOneWidget);
    });
  }

  // ── 5. SC2 first keystroke ─────────────────────────────────────────────
  group('5. SC2 — the first keystroke after a summon reaches the PC', () {
    Future<void> typeAndExpect(WidgetTester t, RecordingService s, String ch) async {
      s.reliable.clear();
      t.testTextInput.enterText('$kImeSentinel$ch');
      await t.pump();
      expect(
        s.reliable.whereType<TextMsg>().map((m) => m.ins),
        [ch],
        reason: 'a dead first key here is the SURF-03 defect',
      );
    }

    testWidgets('first summon after launch', (t) async {
      _drive(t, _a);
      final s = await pumpShell(t, nav: GlobalKey<NavigatorState>());
      s.setAuthed(true);
      await t.tap(find.byKey(kSummonKeyboardIconKey));
      await t.pump(); // ONE frame — no raise budget spent before typing
      expect(_hiddenNode(t).hasPrimaryFocus, isTrue,
          reason: 'D-15-05: focus at the tap, in parallel with the raise');
      await typeAndExpect(t, s, 'a');
    });

    testWidgets('after dismiss and re-summon, and after a route push',
        (t) async {
      _drive(t, _a);
      final nav = GlobalKey<NavigatorState>();
      final s = await pumpShell(t, nav: nav);
      s.setAuthed(true);
      await _raise(t);
      await t.tap(find.byKey(kSummonKeyboardIconKey));
      await _settleLower(t);
      expect(_hiddenNode(t).hasFocus, isFalse,
          reason: 'D-15-06: the IME retracts with the lower');

      await _raise(t);
      await typeAndExpect(t, s, 'b');
      await t.tap(find.byKey(kSummonKeyboardIconKey));
      await _settleLower(t);

      nav.currentState!.push(MaterialPageRoute<void>(
        builder: (_) => const SummonBackGuard(
          child: Scaffold(body: Text('pushed')),
        ),
      ));
      await t.pumpAndSettle(); // navigation settling only
      await _raise(t);
      await typeAndExpect(t, s, 'c');
    });

    testWidgets('exactly one focus gain per summon — no IME re-animation',
        (t) async {
      _drive(t, _a);
      await pumpShell(t, nav: GlobalKey<NavigatorState>());
      final node = _hiddenNode(t);
      var gains = 0;
      var had = node.hasFocus;
      void count() {
        if (node.hasFocus && !had) gains++;
        had = node.hasFocus;
      }

      node.addListener(count);
      await _raise(t);
      await t.pump(const Duration(seconds: 1));
      node.removeListener(count);
      expect(gains, 1,
          reason: 'D-15-07 kills the raise-then-lower double animation: the '
              'landing pad is known synchronously, so focus is asked for once');
    });
  });

  // ── 6. SC3 pad restore ─────────────────────────────────────────────────
  group('6. SC3 — lands on the pad it was left on, on the first frame', () {
    testWidgets('page to Numpad -> dismiss -> re-summon: Numpad on frame ONE',
        (t) async {
      _drive(t, _a);
      await pumpShell(t, nav: GlobalKey<NavigatorState>());
      await _raise(t);
      await t.tap(_inDeck(find.text('Numpad')));
      await t.pump();
      await t.pump(const Duration(milliseconds: 300));
      expect(_shownPad(t), KeyboardPad.numpad);
      await t.tap(find.byKey(kSummonKeyboardIconKey));
      await _settleLower(t);
      expect(_deck, findsNothing);

      await t.tap(find.byKey(kSummonKeyboardIconKey));
      await t.pump(); // K-P4: NOTHING between the tap and the assertion
      expect(_capOf(KeyboardPad.numpad), findsOneWidget,
          reason: 'SC3 — on the FIRST painted frame. A post-frame jumpToPage '
              'restore fails exactly here');
      expect(_shownPad(t), KeyboardPad.numpad);
    });

    testWidgets(
        'SC3-b: cold launch — the prefs read happens ONCE, before the tap, and '
        'frame one already shows the persisted pad', (t) async {
      _drive(t, _a);
      final prefs = CountingPrefsKv()
        ..backing[kSummonPadPrefsKey] = KeyboardPad.fn.name;
      await pumpShell(
        t,
        nav: GlobalKey<NavigatorState>(),
        overrides: [summonPadStoreProvider.overrideWithValue(_storeOver(prefs))],
      );
      expect(prefs.reads, [kSummonPadPrefsKey],
          reason: 'D-15-07: hoisted to app start — the read is already done');

      await t.tap(find.byKey(kSummonKeyboardIconKey));
      await t.pump();
      expect(_capOf(KeyboardPad.fn), findsOneWidget);
      await t.pump(kSummonRaiseDuration);
      expect(prefs.reads, hasLength(1),
          reason: 'the summon path performs zero prefs reads of its own');
    });

    testWidgets(
        'SC3-a: a SLOW prefs read landing mid-summon never hops the page',
        (t) async {
      _drive(t, _a);
      final prefs = SlowPrefsKv()
        ..backing[kSummonPadPrefsKey] = KeyboardPad.numpad.name;
      await t.pumpWidget(summonHost(
        nav: GlobalKey<NavigatorState>(),
        service: RecordingService(),
        overrides: [summonPadStoreProvider.overrideWithValue(_storeOver(prefs))],
      ));
      await t.pump();

      await t.tap(find.byKey(kSummonKeyboardIconKey));
      await t.pump();
      final first = _shownPad(t);
      prefs.release(); // the cold read lands while the keyboard is up
      await t.pump();
      await t.pump(const Duration(seconds: 2));
      expect(_shownPad(t), first,
          reason: 'the page on frame one is the page two seconds later');
      expect(find.byKey(ValueKey('cap-${capsForPad(first).first.code}')),
          findsOneWidget);
    });
  });

  // ── 7. SC4 / SAFE-01 ───────────────────────────────────────────────────
  group('7. SAFE-01 — a locked Shift is released at the GESTURE', () {
    final routes = <String, Future<void> Function(WidgetTester)>{
      'icon': (t) => t.tap(find.byKey(kSummonKeyboardIconKey)),
      'back': (t) async {
        await t.binding.handlePopRoute();
      },
      'handle': (t) => t.tap(find.byKey(kSummonHandleTargetKey)),
      'swap': (t) => t.tap(find.byKey(kSummonTrackpadIconKey)),
    };
    for (final MapEntry(key: name, value: dismiss) in routes.entries) {
      testWidgets(name, (t) async {
        _drive(t, _a);
        final s = await pumpShell(t, nav: GlobalKey<NavigatorState>());
        s.setAuthed(true);
        await _raise(t);
        await _lockShift(t, s);
        s.reliable.clear();

        await dismiss(t);
        await t.pump(); // ONE frame — long before the 150ms lower lands
        expect(
          _keys(s, 'up').where((m) => m.code == 'ShiftLeft'),
          hasLength(1),
          reason: 'the release rides the dismiss SEAM, not the unmount',
        );
        await t.pump(const Duration(milliseconds: 400));
        expect(_keys(s, 'up'), hasLength(1), reason: 'and exactly once');
      });
    }

    testWidgets(
        'K-P3: after a trackpad raise and dismiss, the keyboard seam is still '
        'live', (t) async {
      _drive(t, _a);
      final s = await pumpShell(t, nav: GlobalKey<NavigatorState>());
      s.setAuthed(true);
      await _raise(t, icon: kSummonTrackpadIconKey);
      await t.tap(find.byKey(kSummonTrackpadIconKey));
      await _settleLower(t);

      await _raise(t);
      await _lockShift(t, s);
      s.reliable.clear();
      await t.tap(find.byKey(kSummonKeyboardIconKey));
      await t.pump();
      expect(_keys(s, 'up').where((m) => m.code == 'ShiftLeft'), hasLength(1));
    });

    testWidgets('re-summon after the release shows no locked chip',
        (t) async {
      _drive(t, _a);
      final s = await pumpShell(t, nav: GlobalKey<NavigatorState>());
      s.setAuthed(true);
      await _raise(t);
      await _lockShift(t, s);
      await t.tap(find.byKey(kSummonKeyboardIconKey));
      await _settleLower(t);
      await _raise(t);
      expect(_inDeck(find.byIcon(Icons.lock)), findsNothing);
      s.reliable.clear();
      await t.tap(_inDeck(find.text('Shift'))); // arm, not unlock
      await t.pump();
      expect(_keys(s, 'up'), isEmpty,
          reason: 'restore layout, reset input state: nothing was left locked');
    });
  });

  // ── 8. E7 purge ────────────────────────────────────────────────────────
  testWidgets(
      '8. E7 — dismiss purges the IME buffer to the sentinel, emitting nothing',
      (t) async {
    _drive(t, _a);
    final s = await pumpShell(t, nav: GlobalKey<NavigatorState>());
    s.setAuthed(true);
    await _raise(t);
    t.testTextInput.enterText('${kImeSentinel}123456');
    await t.pump();
    expect(s.reliable.whereType<TextMsg>(), hasLength(1));
    s.reliable.clear();

    await t.tap(find.byKey(kSummonKeyboardIconKey));
    await t.pump();
    expect(_hiddenText(t).text, kImeSentinel,
        reason: 'a PIN must not stay resident in the field for the session');
    expect(s.reliable.whereType<TextMsg>(), isEmpty,
        reason: 'the purge is the atomic CR-01 reseed — it emits nothing');
    await _settleLower(t);

    await _raise(t);
    s.reliable.clear();
    t.testTextInput.enterText('${kImeSentinel}x');
    await t.pump();
    expect(s.reliable.whereType<TextMsg>().single.ins, 'x',
        reason: 'the producer baseline was purged too — no replay, no '
            'backspaces over text the PC never needs to see again');
  });

  // ── 9. Stay-mounted ────────────────────────────────────────────────────
  testWidgets(
      '9. the hidden field is ONE State for the whole session, and '
      'hiddenImeNode is assigned to it', (t) async {
    _drive(t, _a);
    final nav = GlobalKey<NavigatorState>();
    await pumpShell(t, nav: nav);
    State<HiddenTextInput> state() =>
        t.state<State<HiddenTextInput>>(find.byType(HiddenTextInput));

    final before = state();
    expect(identical(_shellOf(t).hiddenImeNode, _hiddenNode(t)), isTrue,
        reason: 'assigned DIRECTLY — not only inferred from a symptom');

    await _raise(t);
    expect(identical(state(), before), isTrue);
    await t.tap(find.byKey(kSummonKeyboardIconKey));
    await _settleLower(t);
    expect(find.byType(HiddenTextInput), findsOneWidget);
    expect(find.byType(KeyboardTabBar), findsNothing,
        reason: 'the CONTENT unmounted; only the state stayed');
    expect(identical(state(), before), isTrue);

    nav.currentState!.push(MaterialPageRoute<void>(
      builder: (_) => const SummonBackGuard(child: Scaffold()),
    ));
    await t.pumpAndSettle();
    await _raise(t);
    expect(identical(state(), before), isTrue);
  });

  // ── 10. D-15-08 ────────────────────────────────────────────────────────
  testWidgets(
      '10. D-15-08 — a local field stealing focus while the keyboard is up '
      'cannot disable the icon that dismisses it', (t) async {
    _drive(t, _a);
    final field = FocusNode();
    addTearDown(field.dispose);
    await pumpShell(
      t,
      nav: GlobalKey<NavigatorState>(),
      body: Scaffold(body: TextField(focusNode: field)),
    );
    await _raise(t);
    field.requestFocus();
    await t.pump();
    expect(
      t.widget<SummonIconButton>(find.byKey(kSummonKeyboardIconKey)).blocked,
      isFalse,
    );
    await t.tap(find.byKey(kSummonKeyboardIconKey));
    await _settleLower(t);
    expect(_shellOf(t).raised.value, isNull);
    expect(
      t.widget<SummonIconButton>(find.byKey(kSummonKeyboardIconKey)).blocked,
      isTrue,
      reason: 'BAR-03 still blocks RAISING while the local field has focus',
    );
  });

  // ── 11. D-15-15 / D-15-16 ──────────────────────────────────────────────
  group('11. one keyboard at a time', () {
    testWidgets('a full Keyboard screen blocks raising', (t) async {
      _drive(t, _a);
      final nav = GlobalKey<NavigatorState>();
      await pumpShell(t, nav: nav);
      nav.currentState!.push(MaterialPageRoute<void>(
        builder: (_) => const SummonBackGuard(child: KeyboardScreen()),
      ));
      await t.pumpAndSettle();
      // Leave the Type pad so the screen's own field is not what blocks.
      final screen = find.byType(KeyboardScreen);
      await t.tap(find.descendant(of: screen, matching: find.text('Numpad')));
      await t.pumpAndSettle();
      expect(FocusManager.instance.primaryFocus?.context?.widget is EditableText,
          isFalse);
      expect(
        t.widget<SummonIconButton>(find.byKey(kSummonKeyboardIconKey)).blocked,
        isTrue,
        reason: 'D-15-15: two live controllers would compete for the IME',
      );
      nav.currentState!.pop();
      await t.pumpAndSettle();
      expect(
        t.widget<SummonIconButton>(find.byKey(kSummonKeyboardIconKey)).blocked,
        isFalse,
      );
    });

    testWidgets(
        'a Keyboard screen arriving while raised lowers the surface and '
        'releases the lock', (t) async {
      _drive(t, _a);
      final nav = GlobalKey<NavigatorState>();
      final s = await pumpShell(t, nav: nav);
      s.setAuthed(true);
      await _raise(t);
      await _lockShift(t, s);
      s.reliable.clear();

      nav.currentState!.push(MaterialPageRoute<void>(
        builder: (_) => const SummonBackGuard(child: KeyboardScreen()),
      ));
      await t.pump();
      await t.pump();
      expect(_shellOf(t).raised.value, isNull,
          reason: 'D-15-16: the arriving keyboard wins');
      expect(_keys(s, 'up').where((m) => m.code == 'ShiftLeft'), hasLength(1),
          reason: 'and through the dismiss seam, so nothing stays held');
      await t.pumpAndSettle();
      expect(
        FocusManager.instance.primaryFocus,
        isNot(same(_shellOf(t).hiddenImeNode)),
        reason: 'the summon field let go; the screen\'s own field holds the IME',
      );
    });
  });

  // ── 12. D-15-19 ────────────────────────────────────────────────────────
  testWidgets(
      '12. D-15-19 — a swap onto Type focuses at swap START and settles on the '
      'grown-IME height', (t) async {
    _drive(t, _a);
    await pumpShell(t, nav: GlobalKey<NavigatorState>());
    await _raise(t, icon: kSummonTrackpadIconKey);
    await t.tap(find.byKey(kSummonKeyboardIconKey));
    await t.pump();
    expect(_hiddenNode(t).hasPrimaryFocus, isTrue,
        reason: 'one rule with D-15-05: focus when the content flips in');
    for (var ime = 50.0; ime <= 290; ime += 60) {
      _drive(t, _Device('grow', _a.size, _a.top, _a.bottom, ime));
      await t.pump(const Duration(milliseconds: 25));
    }
    _drive(t, const _Device('A + IME290', Size(411, 891), 24, 48, 290));
    await t.pump(kSummonSwapDuration);
    await t.pump(_tick);
    final available =
        availableOf(size: _a.size, top: _a.top, bottom: _a.bottom, ime: 290);
    expect(
      t.getSize(_surface).height,
      closeTo(summonSurfaceHeightFor(SummonSurfaceKind.keyboard, available),
          0.01),
    );
  });

  // ── 13. SUM-06 for the deck ────────────────────────────────────────────
  testWidgets(
      '13. 30 horizontal page swipes and 30 vertical drags never dismiss',
      (t) async {
    _drive(t, _a);
    await pumpShell(t, nav: GlobalKey<NavigatorState>());
    await _raise(t);
    final controller = _shellOf(t);
    for (var i = 0; i < 30; i++) {
      await t.drag(_inDeck(find.byType(PageView)),
          Offset(i.isEven ? -300 : 300, 0));
      await t.pump(const Duration(milliseconds: 400));
      expect(controller.raised.value?.surface, SummonSurfaceKind.keyboard,
          reason: 'horizontal swipe $i pages the deck — it is not a dismiss');
      await t.drag(_inDeck(find.byType(PageView)),
          Offset(0, i.isEven ? 250 : -250));
      await t.pump(const Duration(milliseconds: 50));
      expect(controller.raised.value?.surface, SummonSurfaceKind.keyboard,
          reason: 'vertical drag $i: the body has no dismiss gesture');
    }
  });

  // ── 14. T-13-04 ────────────────────────────────────────────────────────
  testWidgets('14. T-13-04 — the hidden field stays out of the semantics tree',
      (t) async {
    _drive(t, _a);
    await pumpShell(t, nav: GlobalKey<NavigatorState>());
    expect(
      find.descendant(
        of: find.byType(HiddenTextInput),
        matching: find.byType(ExcludeSemantics),
      ),
      findsOneWidget,
    );
    expect(
      find.ancestor(
        of: find.byType(HiddenTextInput),
        matching: find.byWidgetPredicate(
          (w) => w is Semantics && w.properties.label != null,
        ),
      ),
      findsNothing,
      reason: 'shell slot 3 carries no Semantics label of its own',
    );
  });

}
