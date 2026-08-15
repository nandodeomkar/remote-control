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

import 'package:remote_control/shell/summon_bar.dart';
import 'package:remote_control/shell/summon_geometry.dart';
import 'package:remote_control/shell/summon_icon_button.dart';
import 'package:remote_control/shell/summon_scope.dart';
import 'package:remote_control/shell/summon_surface.dart';
import 'package:remote_control/trackpad/summon_trackpad.dart';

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
}
