// Task 1 (14-01, the phase's TRACER) — the raised trackpad, driven through the
// REAL shell at `MaterialApp.builder`. Pins the SURF-01 / D-14-01 / D-14-02 /
// D-14-03 / D-14-04 must_haves:
//
//  1. SURF-01 / SC1 END-TO-END — with the trackpad raised over another screen,
//     a pointer down/move/move/up stream inside the pad's rect reaches
//     `ConnectionService.sendMove`. This is the phase's tracer: bar icon tap →
//     raise → pointer stream → the wire, proven before any expansion task.
//     It discriminates against a surface that renders a pad-shaped box whose
//     pointer route is dead — swallowed by an ancestor recognizer, gated on a
//     flag nobody sets, or wired to a second engine that was never connected
//     to the service. A `findsOneWidget` on the pad would pass for all three.
//  2. D-14-02 — the rendered split on the 411x891 reference device is 231dp of
//     pad above a 56dp button bar, and the slab's height is the one shared
//     derivation's. Both are COMPUTED from driven metrics, never quoted, so an
//     assertion cannot drift away from the guarantee it stands for. It
//     discriminates against spending the owner's hardware-judged 231dp on the
//     new button bar — the exact regression D-14-02 grew the constant to
//     prevent, and one that is invisible without a measured assertion.
//  3. D-14-01 / SC1 — tapping `M` on the raised bar puts exactly ONE
//     `ClickMsg(button: 'middle')` on the reliable channel. It discriminates
//     against dropping the bar from this surface, which is tempting because it
//     costs 56dp of a slab whose pad is the protected number — and which would
//     make SC1 unsatisfiable, because a tap is left click and a two-finger tap
//     is right click (`gesture_classifier.dart:85-87`), so this bar is the
//     app's ONLY middle-click route. "Exactly one" also catches a
//     click-on-down bar that ALSO fires on up.
//  4. UI-SPEC E1/E4/E5 `error` + § offline behaviour — with the PC away the pad
//     renders `Not connected` and the L/M/R buttons render their muted,
//     non-interactive state; reconnecting the PC swaps the hint back. Nothing
//     in the surface paints `kError` while disconnected. It discriminates
//     against the two wrong readings of a disconnected PC: treating it as an
//     ERROR (red), and treating it as nothing at all (a live-looking pad that
//     silently drops every frame).
//  5. UI-SPEC E1/E4/E5 `loading` rows + D-14-03 + D-14-04 + § Non-Goals — the
//     deliberate absences, asserted in one place because a missing absence is
//     invisible by definition. No spinner or progress bar, no `AnimatedOpacity`
//     (which is how a "dimmed pending" variant would arrive), no connection
//     chrome, and no `IconButton` — the last being D-14-03's check, since both
//     floating affordances the retiring window carried (the pointer-speed tune
//     button and the open-full shortcut) are `IconButton`s.
//
// ── WHY CURSOR PARITY IS NOT RE-TESTED HERE ────────────────────────────────
//
// SURF-01 says cursor input on the raised surface behaves exactly as it does
// on the full Trackpad screen. That holds BY CONSTRUCTION: `SummonTrackpad`
// mounts the SAME `TrackpadCore` widget the full screen mounts, so there is
// one classifier, one driver and one service route. Re-running the gesture
// matrix here would test `trackpad_core_test.dart`'s subject a second time
// while proving nothing about this phase. What this suite owes instead is that
// the shared engine is actually REACHED through the shell — case 1 — and that
// the composition around it is right.
//
// RET-03 IS NOT RE-DERIVED IN THIS FILE, deliberately. Phase 13's UAT returned
// the verdict on hardware at this exact 231dp pad (`13-UAT-RECORD.md:118-123`)
// and D-14-00 makes it an inherited fact. The arithmetic half lives in
// `summon_geometry_test.dart`'s D-14-02 case.
//
// NO `pumpAndSettle`. It advances until no frames are scheduled, so a 200ms
// raise and a 900ms raise are indistinguishable; every advance below is an
// explicit `pump(Duration)`. The one legal exception is the harness's own
// navigation settle inside `pumpShell`.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:remote_protocol/remote_protocol.dart';

import 'package:remote_control/screens/connection_copy.dart';
import 'package:remote_control/shell/summon_bar.dart';
import 'package:remote_control/shell/summon_geometry.dart';
import 'package:remote_control/shell/summon_icon_button.dart';
import 'package:remote_control/shell/summon_scope.dart';
import 'package:remote_control/shell/summon_surface.dart';
import 'package:remote_control/theme/tokens.dart';
import 'package:remote_control/trackpad/summon_trackpad.dart';
import 'package:remote_control/widgets/connection_header.dart';

import 'summon_test_harness.dart';

/// The reference device: 411x891, gesture nav 48, status 24, IME down. Every
/// case in this file drives it — 14-UI-SPEC CR-3 requires the 411dp reference
/// viewport for anything rendering inside the handle band, and the pad
/// arithmetic D-14-02 protects is stated on this device.
const Size kRefSize = Size(411, 891);
const double kRefTop = 24;
const double kRefBottom = 48;

/// One frame past the animation's last, so the raise has LANDED rather than
/// been sampled on its final frame.
const Duration kTick = Duration(milliseconds: 16);

/// Longer than the driver's armed long-press one-shot Timer. Every case that
/// puts a pointer on the pad ends with this, or the test leaves a pending
/// timer and fails at teardown.
const Duration kLongPressDrain = Duration(seconds: 1);

/// The L/M/R bar's height on the raised surface (D-14-01) — 56, the retiring
/// window's, not the full screen's 64.
const double kButtonsBarHeight = 56;

/// Taps [icon] and lands the 200ms raise exactly.
Future<void> raiseAndLand(WidgetTester t, Key icon) async {
  await t.tap(find.byKey(icon));
  await t.pump();
  await t.pump(kSummonRaiseDuration);
  await t.pump(kTick);
}

void main() {
  setUp(installSummonTestPlatforms);

  testWidgets(
      'SURF-01/SC1: a pointer stream on the RAISED pad reaches sendMove — the '
      'raised surface drives the real PC cursor through the shared engine',
      (t) async {
    driveView(t, size: kRefSize, top: kRefTop, bottom: kRefBottom);
    final nav = GlobalKey<NavigatorState>();
    final service = await pumpShell(t, nav: nav);
    service.setAuthed(true);
    await t.pump();

    await raiseAndLand(t, kSummonTrackpadIconKey);

    final pad = find.byKey(kSummonTrackpadPadKey);
    expect(pad, findsOneWidget,
        reason: 'the raised trackpad surface must mount the shared '
            'TrackpadCore — a slab with an empty expanded region is Phase 13');

    final centre = t.getRect(pad).center;
    final gesture = await t.startGesture(centre);
    await gesture.moveBy(const Offset(40, 0));
    await gesture.moveBy(const Offset(40, 0));
    await gesture.up();
    // Flush the armed (then disarmed) long-press one-shot Timer.
    await t.pump(kLongPressDrain);

    expect(
      service.moves,
      isNotEmpty,
      reason: 'SURF-01 end to end: bar icon tap -> raise -> pointer stream -> '
          'ConnectionService.sendMove. An empty list means the pad rendered '
          'but its pointer route is dead — swallowed by an ancestor '
          'recognizer, or wired to something that is not the live service',
    );
  });

  testWidgets(
      'D-14-02: the rendered split on the reference device is 231dp of pad '
      'above a 56dp bar, inside a slab from the ONE shared derivation',
      (t) async {
    driveView(t, size: kRefSize, top: kRefTop, bottom: kRefBottom);
    final nav = GlobalKey<NavigatorState>();
    await pumpShell(t, nav: nav);
    await raiseAndLand(t, kSummonTrackpadIconKey);

    final available =
        availableOf(size: kRefSize, top: kRefTop, bottom: kRefBottom);
    final slab = t.getRect(find.byKey(kSummonSurfaceKey));
    final bar = t.getRect(find.byKey(kSummonBarKey));

    expect(
      slab.height,
      closeTo(
        summonSurfaceHeightFor(SummonSurfaceKind.trackpad, available),
        0.01,
      ),
      reason: 'the slab still takes its height from summonSurfaceHeight — '
          'D-14-02 changed the CONSTANT that formula clamps, never the formula '
          '(forking it per surface is what D-13-06 forbids)',
    );
    expect(
      slab.bottom,
      closeTo(bar.top, 0.01),
      reason: 'invariant I1 survives the new constant: the surface RESTS ON '
          'the bar, so a taller slab can never occlude it',
    );

    final buttons = t.getRect(find.byKey(kSummonTrackpadButtonsKey));
    expect(
      buttons.height,
      closeTo(kButtonsBarHeight, 0.01),
      reason: 'D-14-01 passes the retiring window\'s 56, not the full '
          'screen\'s default 64 — the bar is fixed and never absorbs a clamp',
    );

    final padHeight = t.getRect(find.byKey(kSummonTrackpadPadKey)).height;
    expect(
      padHeight,
      closeTo(
        summonSurfaceHeightFor(SummonSurfaceKind.trackpad, available) -
            kSummonHairline -
            kSummonHandleBandHeight -
            kButtonsBarHeight,
        0.01,
      ),
      reason: 'the pad is the content box minus the fixed bar — it is the '
          'surface\'s only flexible child and absorbs every clamp (CR-4)',
    );
    expect(
      padHeight,
      closeTo(231, 0.01),
      reason: 'THE PROTECTED NUMBER. 231dp is the only figure in this geometry '
          'a human judged on real hardware (13-UAT-RECORD.md:109-116), and '
          'D-14-02 grew kSummonTrackpadHeight 280 -> 336 precisely so adding '
          'the 56dp button bar did not spend it. A pad shorter than this on '
          'the reference device means the bar was paid for out of the one '
          'validated measurement in the phase',
    );
  });

  testWidgets(
      'D-14-01/SC1: the M button is the app\'s ONLY middle-click route, and '
      'one tap sends exactly one ClickMsg(middle) on the reliable channel',
      (t) async {
    driveView(t, size: kRefSize, top: kRefTop, bottom: kRefBottom);
    final nav = GlobalKey<NavigatorState>();
    final service = await pumpShell(t, nav: nav);
    service.setAuthed(true);
    await t.pump();

    await raiseAndLand(t, kSummonTrackpadIconKey);

    await t.tap(
      find.descendant(
        of: find.byKey(kSummonTrackpadButtonsKey),
        matching: find.text('M'),
      ),
    );
    await t.pump();

    final middles = service.reliable
        .whereType<ClickMsg>()
        .where((m) => m.button == 'middle')
        .toList();
    expect(
      middles.length,
      1,
      reason: 'D-14-01\'s decisive fact: a tap on the pad is a LEFT click and '
          'a two-finger tap is a RIGHT click (gesture_classifier.dart:85-87), '
          'so no gesture anywhere in the app produces a middle click. This bar '
          'is the only route, and omitting it from the raised surface makes '
          'SC1 ("left/middle/right behave exactly as on the full Trackpad '
          'screen") unsatisfiable. Exactly ONE, not merely non-empty: the bar '
          'is click-on-DOWN for benchmark feel, so a second send on tap-up '
          'would double every click the owner makes on the PC',
    );
  });

  testWidgets(
      'UI-SPEC E4/E5 error: a disconnected PC is STATE, not an error — the pad '
      'reads "Not connected", the buttons mute, and nothing paints kError',
      (t) async {
    driveView(t, size: kRefSize, top: kRefTop, bottom: kRefBottom);
    final nav = GlobalKey<NavigatorState>();
    final service = await pumpShell(t, nav: nav);
    await raiseAndLand(t, kSummonTrackpadIconKey);

    final surface = find.byKey(kSummonSurfaceKey);
    expect(
      find.descendant(
        of: surface,
        matching: find.text(kTrackpadHintNotConnected),
      ),
      findsOneWidget,
      reason: 'the disconnected surface says so, once, in the pad\'s own hint '
          '— TrackpadCore already renders this and the raised mount adds no '
          'second announcement (D-14-04)',
    );
    final middleLabel = find.descendant(
      of: find.byKey(kSummonTrackpadButtonsKey),
      matching: find.text('M'),
    );
    expect(
      t.widget<Text>(middleLabel).style?.color,
      kMuted,
      reason: 'MUTED: the gated bar is the same all-muted treatment both '
          'existing mounts already ship, driven by `enabled: authed`',
    );

    await t.tap(middleLabel);
    await t.pump();
    expect(
      service.reliable.whereType<ClickMsg>(),
      isEmpty,
      reason: 'AND NON-INTERACTIVE, asserted behaviourally rather than by '
          'colour alone: mouse_buttons.dart nulls every tap callback when '
          '`enabled` is false. A bar that still fired while the PC was away '
          'would queue clicks the owner never sees land',
    );
    expect(
      find.descendant(of: surface, matching: find.byWidgetPredicate(_paintsError)),
      findsNothing,
      reason: '"MUTED, NOT RED." A PC that is off, asleep or on another network '
          'is an ordinary state of this app, not a failure the user must act '
          'on — kError here would cry wolf on the most common condition the '
          'surface is in, and there is no next step to name (§ Copywriting → '
          'No Destructive or Error Copy)',
    );

    service.setAuthed(true);
    await t.pump();

    expect(
      find.descendant(of: surface, matching: find.text(kTrackpadHintAuthed)),
      findsOneWidget,
      reason: 'the hint is a two-valued read off the value-equal '
          'connectionStatusProvider, taken at the CONTENT — if this half fails '
          'while the first half passed, the surface rendered its disconnected '
          'state once and then stopped listening',
    );
    expect(
      find.descendant(
        of: surface,
        matching: find.text(kTrackpadHintNotConnected),
      ),
      findsNothing,
    );
  });

  testWidgets(
      'D-14-03/D-14-04 + UI-SPEC E1/E4/E5 loading: the raised surface renders '
      'NO spinner, no dimmed-pending variant, no connection chrome and no '
      'floating affordance', (t) async {
    driveView(t, size: kRefSize, top: kRefTop, bottom: kRefBottom);
    final nav = GlobalKey<NavigatorState>();
    final service = await pumpShell(t, nav: nav);
    service.setAuthed(true);
    await t.pump();

    await raiseAndLand(t, kSummonTrackpadIconKey);
    final surface = find.byKey(kSummonSurfaceKey);

    const absences = <Type, String>{
      CircularProgressIndicator: 'the surface has NO loading state: its height '
          'is computed synchronously from driven metrics and the content '
          'mounts on the raise\'s first frame, awaiting nothing',
      LinearProgressIndicator: 'same — and the 200ms raise is MOTION, which '
          'must never be dressed as a loading affordance',
      AnimatedOpacity: 'how a "dimmed pending" variant arrives. There is no '
          'third rendering between connected and disconnected; reconnecting '
          'renders exactly as disconnected (UI-SPEC E1 partial). It is also '
          'a per-frame saveLayer over the trackpad\'s hot path, one of only '
          'two real jank sources research P9 names',
      ConnectionHeaderChip: 'D-14-04: the screen UNDERNEATH keeps its own chip '
          '(nothing beneath reflows — SUM-02), and a second one here would '
          'double its 500ms poll cadence for no new information',
      ReconnectingBannerSlot: 'D-14-04: the shell already owns a top-anchored '
          'banner slot, so one here is a third banner-shaped thing on one '
          'screen',
      IconButton: 'D-14-03: BOTH floating affordances the retiring window '
          'carried — the pointer-speed tune button and the open-full shortcut '
          '— are IconButtons. The raised surface is the quick-access pad and '
          'the full Trackpad screen keeps the knobs, which is precisely the '
          'distinction RET-03 was confirmed on. Sensitivity is a shared '
          'provider, so tuning it on the full screen already applies here',
    };

    absences.forEach((type, why) {
      expect(
        find.descendant(of: surface, matching: find.byType(type)),
        findsNothing,
        reason: why,
      );
    });
  });
}

/// True when [w] paints [kError] anywhere a reader would see it.
///
/// Written as a predicate over the widget tree rather than a golden, because
/// the claim is "no element in this subtree is red", and a golden would also
/// pass or fail on a hundred things this case is not about.
bool _paintsError(Widget w) {
  if (w is Text) return w.style?.color == kError;
  if (w is Icon) return w.color == kError;
  if (w is ColoredBox) return w.color == kError;
  if (w is Container) {
    return w.color == kError || _decorationPaintsError(w.decoration);
  }
  if (w is DecoratedBox) return _decorationPaintsError(w.decoration);
  return false;
}

bool _decorationPaintsError(Decoration? d) {
  if (d is! BoxDecoration) return false;
  if (d.color == kError) return true;
  final border = d.border;
  return border is Border &&
      <BorderSide>[border.top, border.right, border.bottom, border.left]
          .any((side) => side.color == kError);
}
