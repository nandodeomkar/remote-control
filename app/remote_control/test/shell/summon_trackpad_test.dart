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
// Task 3 (14-02) extends the contract with SAFE-02's two silent regressions:
//
//  6. CR-2 / SAFE-02 SWAP CYCLE — raise, engage drag-lock FOR REAL, swap to the
//     keyboard and swap back: exactly ONE `DragMsg(end, left)` crosses the
//     reliable channel across the whole cycle, and the returning pad's
//     drag-lock notifier reads `false`. It discriminates against two opposite
//     defects that both look fine on the phone. Sending TWICE presses the PC's
//     left button back down on the second release. Sending once but leaving the
//     notifier set renders a "Drag locked" indicator over a button the PC does
//     not hold — and that indicator exists precisely because the owner is
//     looking at the LAPTOP, so a lying one is worse than none.
//  7. SAFE-02 / D-14-14 GESTURE TIMING — lowering with the lock engaged records
//     the single release BEFORE the 150ms lower has finished. It discriminates
//     against relying on `TrackpadCore.dispose()`, which is what the unmount at
//     animation end would give: correct in the end, 150ms late, and silently
//     wrong the day a refactor keeps the content mounted.
//  8. D-14-12 UNMOUNT — after the lower settles no `TrackpadCore` remains in
//     the tree. This is the keep-awake half of the split; without it the pad
//     holds the screen awake on every screen for the whole session.
//  9. D-14-16 THE PRESENTER'S HOLD — with a hold already taken on the
//     process-wide `keepAwake`, a full raise -> dismiss cycle returns the count
//     to 1, NEVER to 0. It discriminates against the plausible "fix" for case 8
//     — calling `keepAwake.release()` on dismiss while leaving `acquire()` in
//     `initState`. That passes a naive "does the screen sleep after dismiss?"
//     check and drops a running Presenter show's hold, so the phone sleeps
//     mid-talk. Nothing about using the app normally reveals it.
//
// Task 1 (14-03) turns the band Phase 13 shipped as inert chrome into SUM-05's
// third dismiss route:
//
// 10. SUM-05 / SC4 THE HANDLE DISMISSES — a real tap at the centre of the
//     48x48 target lowers the raised surface: `raised.value` goes null on the
//     next frame and no `SummonSurface` survives the 150ms lower. It
//     discriminates against the band Phase 13 shipped, which renders a
//     pixel-identical, fully-labelled 48x48 target that swallows nothing and
//     does nothing — a screenshot, a `findsOneWidget` and even the existing
//     rect assertion all pass on the inert version, so only firing it proves
//     the third route exists.
// 11. SUM-05 / SC4 DRIVABLE BY AN ACCESSIBILITY SERVICE — the target's
//     semantics node carries `isButton`, the label `Dismiss` and
//     `SemanticsAction.tap`, and firing that action through the
//     `SemanticsOwner` produces the SAME lower a finger produces. SC4's words
//     are that an accessibility service can drive it, and a bare
//     `GestureDetector` satisfies a finger while announcing nothing: TalkBack
//     would sweep past a labelled box with no button role and no tap action,
//     and the third dismiss route would exist for sighted users only. The
//     action is fired through the owner rather than simulated, because the
//     question is whether the node the platform sees is wired to `lower()`.
// 12. D-14-09 THE DEAD WIDTH IS INERT ON BOTH SIDES — a tap 8dp from the
//     band's left edge and a tap 8dp from its right edge both leave
//     `raised.value` untouched. It discriminates against the cheapest
//     implementation of case 10 — one `GestureDetector` wrapped around the
//     whole band — which passes cases 10 and 11 while turning the 48dp strip
//     0dp above a 231dp pad into a full-width dismiss band: SUM-06's failure
//     mode arriving through the front door instead of through the arena.
//
// Task 2 (14-03) gives drag-lock a signal the owner can see:
//
// 13. D-14-05 / D-14-07 THE PILL IS PRESENT AND READS "Drag locked" — with a
//     REAL lock engaged, exactly one widget keyed `kSummonDragLockPillKey`
//     is in the tree and it renders the compact label. SAFE-02 exists because
//     "lock, then dismiss" is the normal way a long drag ends, and the owner
//     is looking at the LAPTOP — so an accidental lock is invisible without
//     this. Driven through the long-press helper rather than the notifier,
//     because a pill wired to a notifier nobody sets would pass a poke test
//     and show nothing on the phone.
// 14. Discretion D4 THE PILL IS ABSENT, NOT TRANSPARENT — with no lock, no
//     widget carrying that key exists at all. It discriminates against the
//     full screen's shape (a permanently-mounted pill held at opacity 0),
//     which is the more expensive form in the one place research P9 says a
//     per-frame `saveLayer` actually costs: the surface carrying the
//     trackpad's hot path.
// 15. D-14-07 THE PILL IS INERT — a tap on its centre leaves `raised.value`
//     untouched. `IgnorePointer` is load-bearing rather than tidy: a live
//     target ~40dp from the dismiss handle is a mis-tap that lowers the
//     surface MID-DRAG, and tap-the-pad-to-release already works.
// 16. CR-3 THE PILL FITS THE DEAD WIDTH WITH NO SCALE-DOWN WRAPPER — at the
//     411dp reference viewport the rendered pill is narrower than
//     `(bandWidth - 48) / 2`, and no `FittedBox` exists anywhere in the
//     band's subtree. It discriminates against porting the retiring window's
//     wrapper: under the widget-test font every glyph advances a full em, so
//     the pill measures ~172dp here against ~107dp on the device, and a
//     `FittedBox` added to satisfy that phantom would shrink a label the
//     owner reads fine — the identical artefact as two previously-confirmed
//     non-existent overflows in this project.
//
// Task 3 (14-03) pins the two claims the first two tasks can only assert one
// state at a time:
//
// 17. D-14-06 THE TARGET NEVER MOVES — the 48x48 dismiss target is 48 on both
//     axes and sits in the same place inside the band across three states:
//     pill absent, pill present, and the keyboard kind's band, which receives
//     a null notifier and is therefore Phase 13's inert composition still
//     living in the tree. Its absolute rect is additionally identical across
//     the two trackpad states. It discriminates against the layout that
//     "obviously works" until drag-lock engages — a `Row` whose target is
//     sized or positioned by what sits beside it, so the pill's arrival
//     shoves it left. The failure mode is the user reaching for the handle
//     MID-DRAG, when the pill is by definition present, and anything that
//     shifts under the thumb at that moment is a mis-tap on the one safety
//     affordance the whole SAFE-02 story rests on.
// 18. CR-2 AT THE PIXEL — after raise, lock, swap away and swap back, no
//     widget carrying the pill's key is in the tree. 14-02 could only assert
//     this at the notifier; this is the rendered half. The composed defect it
//     names: the pill lives in CHROME that survives a swap, while the core
//     that owns the lock's truth unmounts at swap start — so without the
//     shared flush routing through `reset()`, the returning pad would render
//     a lock indicator for a PC button that was correctly released, to the
//     one person who is looking at the laptop rather than the phone.
//
// Task 1 (14-04) carries SUM-06 into the suite in the requirement's OWN
// falsifiable wording, split into two cases per 14-UI-SPEC § Discretion D2 —
// one per gesture, because the requirement names two distinct claims and two
// names read as two lines in a failure report:
//
// 19. SUM-06 / SC2 — 30 CONSECUTIVE FULL-HEIGHT DOWNWARD ONE-FINGER CURSOR
//     THROWS PRODUCE ZERO DISMISSALS. Each iteration runs a pointer stream
//     from 10dp below the pad's top edge to 10dp above its bottom, and
//     `raised.value` is re-checked INSIDE the loop body immediately after the
//     lift. It discriminates against the one defect this phase actually
//     risks: a gesture recognizer that became an ANCESTOR of the pad's raw
//     `Listener`. The pad never enters the gesture arena, so an ancestor
//     recognizer wins uncontested at its own ~18dp slop while the cursor has
//     been moving since 10dp — and the surface would drop out from under a
//     throw that was already driving the PC. Per-iteration is the
//     requirement's own wording rather than a style preference: a single
//     assertion after the loop cannot tell "never dismissed" from "dismissed
//     on iteration 7 and re-raised by iteration 30".
// 20. SUM-06 / SC2 — 30 CONSECUTIVE FULL-HEIGHT DOWNWARD TWO-FINGER SCROLLS
//     PRODUCE ZERO DISMISSALS, asserted per iteration the same way. Two
//     distinct pointer ids go down together BEFORE either moves, so the
//     classifier sees one two-finger episode rather than two sequential
//     single-finger ones. It additionally asserts `RecordingService.scrolls`
//     is non-empty after its FIRST iteration, and that one line does two
//     jobs. It upgrades the two-finger half of SC1 from by-construction to
//     OBSERVED — a two-finger drag on the raised pad demonstrably reaches
//     `sendScroll`, which nothing else in this phase asserts. And it stops
//     the loop from passing VACUOUSLY: a synthesized stream the classifier
//     read as two sequential taps, or as nothing at all, would never dismiss
//     the surface either, so without it "zero dismissals" is satisfiable by a
//     gesture that never happened. Case 19 carries the same non-vacuity line
//     against `moves` for the identical reason.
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
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:remote_protocol/remote_protocol.dart';

import 'package:remote_control/screens/connection_copy.dart';
import 'package:remote_control/shell/summon_bar.dart';
import 'package:remote_control/shell/summon_geometry.dart';
import 'package:remote_control/shell/summon_handle.dart';
import 'package:remote_control/shell/summon_icon_button.dart';
import 'package:remote_control/shell/summon_scope.dart';
import 'package:remote_control/shell/summon_surface.dart';
import 'package:remote_control/theme/tokens.dart';
import 'package:remote_control/trackpad/summon_trackpad.dart';
import 'package:remote_control/trackpad/trackpad_core.dart';
import 'package:remote_control/trackpad/tuning.dart';
import 'package:remote_control/widgets/connection_header.dart';
import 'package:remote_control/widgets/keep_awake.dart';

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

/// SUM-06's own number: how many consecutive pad gestures each loop runs.
const int kSumO6Iterations = 30;

/// How far inside the pad's top and bottom edges each throw starts and ends.
/// Short enough that the stream is a FULL-HEIGHT throw, long enough that a
/// rounding wobble in the rendered rect cannot put the first `down` outside
/// the `Listener` and turn the whole loop into 30 no-ops.
const double kPadEdgeInset = 10;

/// Half the horizontal gap between the two fingers of a two-finger scroll.
///
/// 30dp apart is a realistic two-finger posture AND it keeps the pinch
/// arbitration honest: moving both fingers straight down changes their
/// separation by ~1.5px per step against ~7px of midpoint translation, which
/// is nowhere near `kPinchMinSpreadPx` (6) — so the episode classifies as a
/// SCROLL at the first move past slop and locks there. Fingers closer together
/// would make the same absolute wobble a larger fraction of their separation.
const double kTwoFingerHalfGapPx = 30;

/// Drain for a stream that ends with two fingers lifting.
///
/// Longer than [kLongPressDrain] because a two-finger lift can seed a FLING,
/// and the momentum loop is a self-rescheduling 16ms tick chain that decays by
/// 0.92 per tick — up to ~100 ticks from the largest velocity these synthesized
/// streams can produce. The classifier reads the WALL clock
/// (`trackpad_core.dart:165`), not the test's fake one, so whether a fling
/// seeds at all depends on which real millisecond the events land in: draining
/// past the whole chain is what keeps this loop from failing on a pending timer
/// once in a hundred runs. `pump(Duration)` elapses fake time, so the entire
/// chain fires inside this one call.
const Duration kScrollDrain = Duration(seconds: 3);

/// Taps [icon] and lands the 200ms raise exactly.
Future<void> raiseAndLand(WidgetTester t, Key icon) async {
  await t.tap(find.byKey(icon));
  await t.pump();
  await t.pump(kSummonRaiseDuration);
  await t.pump(kTick);
}

/// Taps [icon] and lands the 200ms swap exactly.
Future<void> swapAndLand(WidgetTester t, Key icon) async {
  await t.tap(find.byKey(icon));
  await t.pump();
  await t.pump(kSummonSwapDuration);
  await t.pump(kTick);
}

/// Engages drag-lock on the raised pad **for real** and returns with the finger
/// lifted and the lock still held.
///
/// A real long-press, never a poke at the notifier: the flush guard reads
/// `TrackpadDriver.dragLocked`, which only the classifier's long-press verdict
/// sets. Setting `dragLock.value` by hand would leave the driver unlocked, the
/// flush would correctly send nothing, and every case below would pass
/// VACUOUSLY while asserting the opposite of what it claims.
///
/// The lock deliberately survives the lift — that is the entire reason SAFE-02
/// exists. The assertion inside is a tripwire: if a later classifier change
/// stops arming the lock, this fails loudly here instead of quietly hollowing
/// out the CR-2 case downstream.
Future<void> engageDragLock(WidgetTester t) async {
  final centre = t.getRect(find.byKey(kSummonTrackpadPadKey)).center;
  final gesture = await t.startGesture(centre);
  await t.pump(const Duration(milliseconds: kLongPressMs + 50));
  await gesture.up();
  await t.pump(kLongPressDrain);

  expect(
    t.widget<TrackpadCore>(find.byType(TrackpadCore)).dragLock.value,
    isTrue,
    reason: 'the helper must leave a REAL drag-lock engaged — the flush guard '
        'reads the driver, so a case built on an un-armed lock asserts nothing',
  );
}

/// Every `DragMsg(action: end, button: left)` the surface has sent.
Iterable<DragMsg> dragEndsOn(RecordingService service) => service.reliable
    .whereType<DragMsg>()
    .where((m) => m.action == 'end' && m.button == 'left');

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

  testWidgets(
      'CR-2/SAFE-02: raise -> drag-lock -> swap -> swap back sends exactly ONE '
      'DragMsg(end, left) and the returning pad carries NO stale lock',
      (t) async {
    driveView(t, size: kRefSize, top: kRefTop, bottom: kRefBottom);
    final nav = GlobalKey<NavigatorState>();
    final service = await pumpShell(t, nav: nav);
    service.setAuthed(true);
    await t.pump();

    await raiseAndLand(t, kSummonTrackpadIconKey);
    await engageDragLock(t);

    await swapAndLand(t, kSummonKeyboardIconKey); // trackpad leaves
    await swapAndLand(t, kSummonTrackpadIconKey); // and comes back

    expect(
      dragEndsOn(service),
      hasLength(1),
      reason: 'ONE release across the whole cycle. Zero welds the PC\'s left '
          'button down behind a surface that is no longer on screen; two '
          'presses it back down on the second send. The dismiss seam and the '
          'unmount both run on the swap, which is exactly why they must share '
          'one idempotent flush rather than each own a send',
    );
    expect(
      t.widget<TrackpadCore>(find.byType(TrackpadCore)).dragLock.value,
      isFalse,
      reason: 'THE OBSERVABLE DEFECT CR-2 NAMES: engage the lock, swap away, '
          'swap back — and a fresh pad renders a "Drag locked" indicator over '
          'a PC whose button was correctly released. The flush routes through '
          'TrackpadDriver.reset() precisely so the indicator goes down with '
          'the release; TrackpadDriver.dispose() fires no callbacks by design, '
          'so a flush that skipped reset() would leave the pill lying to the '
          'one person who is looking at the laptop instead of the phone',
    );
  });

  testWidgets(
      'SAFE-02/D-14-14 + D-14-12: the lower releases the lock AT THE GESTURE, '
      'not 150ms later, and no TrackpadCore survives the lower', (t) async {
    driveView(t, size: kRefSize, top: kRefTop, bottom: kRefBottom);
    final nav = GlobalKey<NavigatorState>();
    final service = await pumpShell(t, nav: nav);
    service.setAuthed(true);
    await t.pump();

    await raiseAndLand(t, kSummonTrackpadIconKey);
    await engageDragLock(t);

    await t.tap(find.byKey(kSummonTrackpadIconKey)); // lower starts
    await t.pump();

    expect(
      dragEndsOn(service),
      hasLength(1),
      reason: 'ALREADY SENT, one frame after the tap and long before the 150ms '
          'lower completes. This is D-14-14\'s timing half: the release rides '
          'the dismiss SEAM, not the unmount. A build that leaned on '
          'TrackpadCore.dispose() would still be holding the PC\'s left button '
          'here, and would pass any assertion taken after the animation',
    );

    await t.pump(kSummonLowerDuration);
    await t.pump(kTick);

    expect(
      dragEndsOn(service),
      hasLength(1),
      reason: 'and the unmount that follows does NOT send a second release — '
          'dispose() shares the same idempotent flush',
    );
    expect(
      find.byType(TrackpadCore),
      findsNothing,
      reason: 'D-14-12: the content UNMOUNTS at the lower\'s animation end. '
          'Left mounted, this core keeps its process-wide keep-awake hold and '
          'the phone\'s screen never sleeps again this session — a drain with '
          'no symptom until the phone is hot',
    );
  });

  testWidgets(
      'D-14-16: a Presenter show\'s keep-awake hold SURVIVES a raise -> '
      'dismiss cycle — the count returns to 1, never to 0', (t) async {
    driveView(t, size: kRefSize, top: kRefTop, bottom: kRefBottom);
    final nav = GlobalKey<NavigatorState>();
    await pumpShell(t, nav: nav);

    // Stand in for a Presenter show already running underneath. The harness
    // installs NoopWakelock, so the singleton's platform calls are inert while
    // its ref count is real. The tear-down is registered in the same breath so
    // a failing expectation cannot leak a hold into the next test.
    keepAwake.acquire();
    addTearDown(keepAwake.release);
    final baseline = keepAwake.activeCount;
    expect(baseline, equals(1), reason: 'the Presenter is the only holder');

    await raiseAndLand(t, kSummonTrackpadIconKey);
    expect(
      keepAwake.activeCount,
      equals(2),
      reason: 'the raised pad takes its OWN hold on top of the Presenter\'s — '
          'ref-counted, so neither owns the other\'s',
    );

    await t.tap(find.byKey(kSummonTrackpadIconKey)); // lower
    await t.pump();
    await t.pump(kSummonLowerDuration);
    await t.pump(kTick);

    expect(
      keepAwake.activeCount,
      equals(1),
      reason: 'THE REGRESSION THIS CASE EXISTS FOR, stated as 1 and never as '
          '0: a "fix" that calls keepAwake.release() on dismiss while leaving '
          'acquire() in initState releases a hold this core never took twice, '
          'and the count lands on 0 — the Presenter show underneath loses the '
          'hold keeping its screen alive, mid-talk. It passes a naive "does '
          'the screen sleep after dismiss?" check and is invisible in every '
          'other situation',
    );
  });

  testWidgets(
      'SUM-05/SC4: a real tap on the 48x48 handle target LOWERS the raised '
      'surface — the band Phase 13 shipped inert is now the third dismiss route',
      (t) async {
    driveView(t, size: kRefSize, top: kRefTop, bottom: kRefBottom);
    final nav = GlobalKey<NavigatorState>();
    await pumpShell(t, nav: nav);

    await raiseAndLand(t, kSummonTrackpadIconKey);
    final scope = SummonScope.of(contextOf(t, kHarnessRootText));
    expect(
      scope.raised.value,
      isNotNull,
      reason: 'the precondition, asserted so a dismiss case cannot pass by '
          'never having raised anything',
    );

    await t.tap(find.byKey(kSummonHandleTargetKey));
    await t.pump();

    expect(
      scope.raised.value,
      isNull,
      reason: 'SUM-05\'s third route. Phase 13 shipped this exact 48x48 box, '
          'labelled and inert (D-13-07), so every cheaper assertion — it '
          'exists, it is 48x48, it carries a label — ALREADY PASSED before '
          'this plan. Only firing it separates the affordance from the '
          'behaviour, and an affordance that swallows a tap and does nothing '
          'is worse than one that visibly does nothing',
    );

    await t.pump(kSummonLowerDuration);
    await t.pump(kTick);
    expect(
      find.byKey(kSummonSurfaceKey),
      findsNothing,
      reason: 'and the lower COMPLETES — the handle fires the shell\'s one '
          'lower path (the same seam the bar icon and the back gesture fire), '
          'not a local visibility flag that would leave the slab parked '
          'off-screen still holding its keep-awake',
    );
  });

  testWidgets(
      'SUM-05/SC4: the handle is a BUTTON named "Dismiss" carrying '
      'SemanticsAction.tap, and firing that action lowers the surface',
      (t) async {
    // Disposed inline, never via addTearDown: the framework's end-of-test
    // handle check runs BEFORE tear-downs, so a deferred dispose fails the
    // test it was meant to clean up after (settings_screen_test.dart:360-363).
    final semantics = t.ensureSemantics();

    driveView(t, size: kRefSize, top: kRefTop, bottom: kRefBottom);
    final nav = GlobalKey<NavigatorState>();
    await pumpShell(t, nav: nav);

    await raiseAndLand(t, kSummonTrackpadIconKey);
    final scope = SummonScope.of(contextOf(t, kHarnessRootText));

    final node = t.getSemantics(find.byKey(kSummonHandleTargetKey));
    final data = node.getSemanticsData();

    expect(
      data.flagsCollection.isButton,
      isTrue,
      reason: 'D-14-10: TalkBack announces "Dismiss, BUTTON" — the role is '
          'what tells a linear sweep this box is actionable at all. A labelled '
          'node with no role reads as decoration that happens to have a name',
    );
    expect(
      data.label,
      kSummonHandleLabel,
      reason: 'the handle renders no visible text anywhere, so this label is '
          'the ONLY name the third dismiss route has',
    );
    expect(
      data.hasAction(SemanticsAction.tap),
      isTrue,
      reason: 'SC4\'s direct falsifiable read. `excludeFromSemantics: true` on '
          'the detector paired with an explicit `onTap` on the Semantics is '
          'deliberate: it produces exactly ONE node carrying the button flag, '
          'the label and the action together, so this is an assertion about '
          'the node the platform sees rather than a question about how two '
          'nodes merged',
    );

    // Fired through the node's own `SemanticsOwner` — the same call
    // `SemanticsController.performAction` makes (flutter_test
    // controller.dart:409) — rather than through `binding.pipelineOwner`,
    // which is deprecated, or through the semantics finder API, which cannot
    // address a node by widget `Key`.
    node.owner!.performAction(node.id, SemanticsAction.tap);
    await t.pump();

    expect(
      scope.raised.value,
      isNull,
      reason: 'THE HALF THAT CANNOT BE FAKED BY ANNOTATION: advertising a tap '
          'action and honouring it are different claims, and a node that '
          'announces "Dismiss, button" while its action is unwired is worse '
          'than a silent one — it promises the user a route out of a surface '
          'they cannot see, then does nothing when they take it',
    );

    semantics.dispose();
  });

  testWidgets(
      'D-14-09: the band\'s dead width is INERT on BOTH sides — a tap 8dp from '
      'either edge leaves the surface raised', (t) async {
    driveView(t, size: kRefSize, top: kRefTop, bottom: kRefBottom);
    final nav = GlobalKey<NavigatorState>();
    await pumpShell(t, nav: nav);

    await raiseAndLand(t, kSummonTrackpadIconKey);
    final scope = SummonScope.of(contextOf(t, kHarnessRootText));
    final band = t.getRect(find.byKey(kSummonHandleKey));

    for (final x in <double>[band.left + 8, band.right - 8]) {
      await t.tapAt(Offset(x, band.center.dy));
      await t.pump();

      expect(
        scope.raised.value,
        isNotNull,
        reason: 'the dead width carries NO recognizer and no opaque hit-test '
            'wrapper of its own (D-14-09). The cheap way to pass the two cases '
            'above is one GestureDetector around the whole band, and that is a '
            'full-width tap-to-dismiss strip sitting 0dp above a 231dp pad — '
            'SUM-06\'s failure mode arriving through the front door instead of '
            'through the gesture arena. Asserted at BOTH edges because the '
            'pill lives in the right dead width, and a pill that brings a tap '
            'target with it fails on that side only (x = $x)',
      );
    }
  });

  testWidgets(
      'D-14-05/D-14-07: a REAL drag-lock puts exactly one compact "Drag '
      'locked" pill in the band, and releasing takes it away', (t) async {
    driveView(t, size: kRefSize, top: kRefTop, bottom: kRefBottom);
    final nav = GlobalKey<NavigatorState>();
    final service = await pumpShell(t, nav: nav);
    service.setAuthed(true);
    await t.pump();

    await raiseAndLand(t, kSummonTrackpadIconKey);

    expect(
      find.byKey(kSummonDragLockPillKey),
      findsNothing,
      reason: 'Discretion D4: ABSENT, not transparent. The full screen keeps a '
          'permanently-mounted pill at opacity 0; that shape forces a '
          'saveLayer per frame inside the surface carrying the trackpad\'s hot '
          'path, which is one of only two real jank sources research P9 names',
    );

    await engageDragLock(t);

    expect(
      find.byKey(kSummonDragLockPillKey),
      findsOneWidget,
      reason: 'THE WHOLE POINT OF THE PILL: SAFE-02 exists because "lock, then '
          'dismiss" is the normal way a long drag ends, and the owner is '
          'looking at the LAPTOP — an accidental lock is invisible on a phone '
          'they are not watching. Engaged through a real long-press, never by '
          'poking the notifier, so a pill wired to state nobody sets cannot '
          'pass this while showing nothing on the device',
    );
    expect(
      find.descendant(
        of: find.byKey(kSummonDragLockPillKey),
        matching: find.text(kSummonDragLockLabel),
      ),
      findsOneWidget,
      reason: 'D-14-07\'s compact wording, from a named const. The full '
          'screen\'s longer "Drag locked — tap to drop" needs ~150dp at 12/400 '
          'and would need a scale-down wrapper in the half-band at 360dp, '
          'shrinking the label exactly where legibility is tightest',
    );

    // Release the lock the way the user does — a tap on the pad.
    await t.tapAt(t.getRect(find.byKey(kSummonTrackpadPadKey)).center);
    await t.pump(kLongPressDrain);

    expect(
      find.byKey(kSummonDragLockPillKey),
      findsNothing,
      reason: 'and it leaves INSTANTLY, by the same conditional render — a '
          'state colour that fades is a state you cannot read mid-transition, '
          'and a pill that lingers after the release reports a lock the PC is '
          'not in',
    );
  });

  testWidgets(
      'D-14-07: the pill is INERT — a tap on its centre does not lower the '
      'surface', (t) async {
    driveView(t, size: kRefSize, top: kRefTop, bottom: kRefBottom);
    final nav = GlobalKey<NavigatorState>();
    final service = await pumpShell(t, nav: nav);
    service.setAuthed(true);
    await t.pump();

    await raiseAndLand(t, kSummonTrackpadIconKey);
    await engageDragLock(t);

    final scope = SummonScope.of(contextOf(t, kHarnessRootText));
    await t.tapAt(t.getRect(find.byKey(kSummonDragLockPillKey)).center);
    await t.pump();

    expect(
      scope.raised.value,
      isNotNull,
      reason: 'IgnorePointer is load-bearing, not tidy: the pill sits ~40dp '
          'from the dismiss handle in a band the thumb reaches for mid-drag, '
          'so a live target here is a mis-tap that LOWERS THE SURFACE while '
          'the PC\'s button is held. Tap-the-pad-to-release already works, so '
          'the pill buys nothing by being tappable and costs the one gesture '
          'SAFE-02 is about',
    );

    // The behavioural half above cannot fail on its own TODAY — the pill
    // carries no recognizer, so a tap on it does nothing whether or not the
    // wrapper is there — which makes it a guard against a future change and
    // nothing more. This half is the one that goes red the day someone makes
    // the pill "tap to release": it pins the wrapper that keeps the tap from
    // ever reaching a recognizer added inside it.
    expect(
      find.ancestor(
        of: find.byKey(kSummonDragLockPillKey),
        matching: find.byType(IgnorePointer),
      ),
      findsOneWidget,
      reason: 'and the wrapper is STRUCTURALLY present, not merely unneeded: '
          'D-14-07 puts the pill behind an IgnorePointer so that a recognizer '
          'added inside it later still cannot take a pointer 40dp from the '
          'dismiss handle',
    );
  });

  testWidgets(
      'CR-3: the pill fits the band\'s dead width at the 411dp reference '
      'viewport with NO scale-down wrapper anywhere in the band', (t) async {
    driveView(t, size: kRefSize, top: kRefTop, bottom: kRefBottom);
    final nav = GlobalKey<NavigatorState>();
    final service = await pumpShell(t, nav: nav);
    service.setAuthed(true);
    await t.pump();

    await raiseAndLand(t, kSummonTrackpadIconKey);
    await engageDragLock(t);

    final band = t.getRect(find.byKey(kSummonHandleKey));
    final pill = t.getRect(find.byKey(kSummonDragLockPillKey));
    final deadWidth = (band.width - kSummonHandleBandHeight) / 2;

    expect(
      pill.width,
      lessThan(deadWidth),
      reason: 'CR-3: the pill FITS, so no wrapper is needed to make it fit. '
          'Measured against the dead width the band actually renders rather '
          'than a quoted number, and measured at 411 because under the widget '
          'test font every glyph advances a full em — the pill measures ~172dp '
          'here against ~107dp on the device, which is why a narrower viewport '
          'would report an overflow that does not exist',
    );
    expect(
      find.descendant(
        of: find.byKey(kSummonHandleKey),
        matching: find.byType(FittedBox),
      ),
      findsNothing,
      reason: 'AND THE WRAPPER IS NOT PORTED. The retiring window wraps its '
          'pill in FittedBox(scaleDown) and D-14-05 says copy that pattern, '
          'but D-14-07 rejects the long label precisely BECAUSE it would need '
          'one. A FittedBox bolted on to satisfy a widget-test-font '
          'measurement shrinks a label the owner can read fine — Phase 18\'s '
          'C6 lesson, and the same artefact as two other confirmed '
          'non-existent overflows in this project',
    );
  });

  testWidgets(
      'D-14-06: the 48x48 dismiss target is IMMOVABLE — same size and same '
      'place in the band with the pill absent, with it present, and on the '
      'keyboard kind\'s pill-free band', (t) async {
    driveView(t, size: kRefSize, top: kRefTop, bottom: kRefBottom);
    final nav = GlobalKey<NavigatorState>();
    final service = await pumpShell(t, nav: nav);
    service.setAuthed(true);
    await t.pump();

    await raiseAndLand(t, kSummonTrackpadIconKey);
    final absentAbs = t.getRect(find.byKey(kSummonHandleTargetKey));
    final absent = _targetInBand(t);

    await engageDragLock(t);
    expect(find.byKey(kSummonDragLockPillKey), findsOneWidget,
        reason: 'the middle state must actually HAVE the pill, or the '
            'comparison below is between two identical trees');
    final presentAbs = t.getRect(find.byKey(kSummonHandleTargetKey));
    final present = _targetInBand(t);

    await swapAndLand(t, kSummonKeyboardIconKey);
    final inertBand = _targetInBand(t);

    // D-14-06's literal claim, across the two states the same surface can be
    // in: the pill's arrival moves the target NOWHERE on screen.
    for (final pair in <List<Rect>>[
      [absentAbs, presentAbs],
    ]) {
      expect(pair[1].left, closeTo(pair[0].left, 0.01));
      expect(pair[1].top, closeTo(pair[0].top, 0.01));
      expect(pair[1].width, closeTo(pair[0].width, 0.01));
      expect(pair[1].height, closeTo(pair[0].height, 0.01));
    }

    // The keyboard band is compared BAND-RELATIVE, and deliberately not by
    // absolute rect: its surface is the 432dp one, not the 336dp one, so its
    // band starts 96dp higher on screen. That difference is the shared
    // height derivation doing its job and has nothing to do with the pill —
    // asserting absolute equality there would be asserting that two surfaces
    // of different heights begin at the same y, which is false by design and
    // would make this case fail for a reason it is not about.
    for (final pair in <List<Rect>>[
      [absent, present],
      [present, inertBand],
    ]) {
      expect(
        pair[1].left,
        closeTo(pair[0].left, 0.01),
        reason: 'TWO EQUAL-FLEX Expanded siblings put the target at '
            '[(W-48)/2, (W+48)/2] — the same interval Center produced in '
            'Phase 13 — and an Expanded sizes from its CONSTRAINTS, never '
            'from its child. A layout that let the pill contribute width '
            'passes every other case in this file and shoves the dismiss '
            'target left exactly when drag-lock is engaged, which is exactly '
            'when the user reaches for it',
      );
      expect(pair[1].top, closeTo(pair[0].top, 0.01));
      expect(pair[1].width, closeTo(pair[0].width, 0.01));
      expect(pair[1].height, closeTo(pair[0].height, 0.01));
    }

    for (final rect in <Rect>[absent, present, inertBand]) {
      expect(rect.width, closeTo(kSummonHandleBandHeight, 0.01));
      expect(
        rect.height,
        closeTo(kSummonHandleBandHeight, 0.01),
        reason: 'and it is still a REAL 48x48 box in every state, not an '
            'icon-sized hit region — that is what an accessibility service '
            'and a thumb both need (SUM-05, D-14-09)',
      );
    }
  });

  testWidgets(
      'CR-2 AT THE PIXEL: raise -> drag-lock -> swap -> swap back leaves NO '
      '"Drag locked" pill on the returning surface', (t) async {
    driveView(t, size: kRefSize, top: kRefTop, bottom: kRefBottom);
    final nav = GlobalKey<NavigatorState>();
    final service = await pumpShell(t, nav: nav);
    service.setAuthed(true);
    await t.pump();

    await raiseAndLand(t, kSummonTrackpadIconKey);
    await engageDragLock(t);
    expect(find.byKey(kSummonDragLockPillKey), findsOneWidget,
        reason: 'the precondition: a pill that was never up cannot go stale');

    await swapAndLand(t, kSummonKeyboardIconKey); // trackpad leaves
    await swapAndLand(t, kSummonTrackpadIconKey); // and comes back

    expect(
      find.byKey(kSummonDragLockPillKey),
      findsNothing,
      reason: 'THE RENDERED HALF of what 14-02 could only assert at the '
          'notifier. The pill lives in CHROME that survives a swap, while the '
          'core owning the lock\'s truth unmounts at swap START (D-14-13), so '
          'the two halves are separable: without the shared flush routing '
          'through TrackpadDriver.reset(), the returning pad would render '
          '"Drag locked" over a PC whose button was correctly released. That '
          'indicator exists precisely BECAUSE the owner is looking at the '
          'laptop and cannot see the button — a lying one converts an '
          'invisible hazard into a confidently mis-signalled one',
    );
  });

  testWidgets(
      'SUM-06/SC2: 30 consecutive full-height downward one-finger cursor '
      'throws produce zero dismissals', (t) async {
    driveView(t, size: kRefSize, top: kRefTop, bottom: kRefBottom);
    final nav = GlobalKey<NavigatorState>();
    final service = await pumpShell(t, nav: nav);
    service.setAuthed(true);
    await t.pump();

    await raiseAndLand(t, kSummonTrackpadIconKey);

    final controller = SummonScope.of(contextOf(t, kHarnessRootText));
    expect(
      controller.raised.value?.surface,
      SummonSurfaceKind.trackpad,
      reason: 'the precondition, asserted BEFORE the loop: 30 gestures over an '
          'already-lowered surface would produce zero dismissals too, and this '
          'case would pass having proven nothing',
    );

    final pad = t.getRect(find.byKey(kSummonTrackpadPadKey));
    final start = Offset(pad.center.dx, pad.top + kPadEdgeInset);
    final travel = pad.height - 2 * kPadEdgeInset;

    for (var i = 0; i < kSumO6Iterations; i++) {
      // An explicit, monotonically increasing pointer id per iteration. Never
      // reused: a recycled id is how a synthesized stream silently becomes a
      // "defensive re-down" the classifier discards
      // (`gesture_classifier.dart:331`).
      final gesture = await t.startGesture(start, pointer: 100 + i);
      // Four steps rather than one, so the classifier sees a real THROW: a
      // single jump would still cross slop, but a stream of one move is not
      // the gesture SUM-06 is about, and it is exactly the shape an ancestor
      // recognizer's slop test would be least likely to win against.
      for (var step = 0; step < 4; step++) {
        await gesture.moveBy(Offset(0, travel / 4));
      }
      await gesture.up();
      // Drain the armed (then disarmed) long-press one-shot Timer. Omitting
      // this per iteration leaks 30 pending timers and fails the loop at
      // teardown for a reason that has nothing to do with SUM-06.
      await t.pump(kLongPressDrain);

      expect(
        controller.raised.value?.surface,
        SummonSurfaceKind.trackpad,
        reason: 'THROW ${i + 1} OF $kSumO6Iterations DISMISSED THE SURFACE. '
            'SUM-06 says a cursor gesture on the pad body never dismisses, and '
            'the assertion is INSIDE the loop because that is the requirement\'s '
            'own wording: checked once at the end, this case could not tell '
            '"never dismissed" from "dismissed on iteration 7 and re-raised by '
            'iteration 30". The defect it names is a recognizer that became an '
            'ANCESTOR of the pad\'s raw `Listener` — the pad never enters the '
            'gesture arena, so an ancestor wins uncontested after ~18dp of slop '
            'while the cursor has been moving since 10dp, and the surface drops '
            'out from under a throw that is already driving the PC',
      );

      if (i == 0) {
        expect(
          service.moves,
          isNotEmpty,
          reason: 'ANTI-VACUITY. A stream the classifier read as a tap, or did '
              'not receive at all, would never dismiss the surface either — so '
              '"zero dismissals" is satisfiable by a gesture that never '
              'happened. This proves the throw reached `sendMove`',
        );
      }
    }
  });

  testWidgets(
      'SUM-06/SC2: 30 consecutive full-height downward two-finger scrolls '
      'produce zero dismissals', (t) async {
    driveView(t, size: kRefSize, top: kRefTop, bottom: kRefBottom);
    final nav = GlobalKey<NavigatorState>();
    final service = await pumpShell(t, nav: nav);
    service.setAuthed(true);
    await t.pump();

    await raiseAndLand(t, kSummonTrackpadIconKey);

    final controller = SummonScope.of(contextOf(t, kHarnessRootText));
    expect(
      controller.raised.value?.surface,
      SummonSurfaceKind.trackpad,
      reason: 'the same precondition as the one-finger case, for the same '
          'reason: a loop over a lowered surface cannot fail',
    );

    final pad = t.getRect(find.byKey(kSummonTrackpadPadKey));
    final leftStart =
        Offset(pad.center.dx - kTwoFingerHalfGapPx, pad.top + kPadEdgeInset);
    final rightStart =
        Offset(pad.center.dx + kTwoFingerHalfGapPx, pad.top + kPadEdgeInset);
    final travel = pad.height - 2 * kPadEdgeInset;

    for (var i = 0; i < kSumO6Iterations; i++) {
      // BOTH fingers land before EITHER moves. Order is load-bearing: the
      // classifier decides on the second touchdown whether this episode is a
      // two-finger one (`gesture_classifier.dart:351-365`), so a down-move-
      // down-move interleave would be classified as a single-finger move that
      // a second finger joined — a different gesture wearing this test's name.
      final leftFinger = await t.startGesture(leftStart, pointer: 200 + i * 2);
      final rightFinger = await t.startGesture(rightStart, pointer: 201 + i * 2);

      // Matched steps, so the pair's SEPARATION barely changes while their
      // midpoint travels the full height — which is what makes the pinch/scroll
      // arbitration resolve to scroll and stay there.
      for (var step = 0; step < 4; step++) {
        await leftFinger.moveBy(Offset(0, travel / 4));
        await rightFinger.moveBy(Offset(0, travel / 4));
      }
      await leftFinger.up();
      await rightFinger.up();
      await t.pump(kScrollDrain);

      if (i == 0) {
        expect(
          service.scrolls,
          isNotEmpty,
          reason: 'ONE LINE, TWO JOBS. It upgrades the two-finger half of SC1 '
              'from by-construction to OBSERVED — a two-finger drag on the '
              'RAISED pad demonstrably reaches `sendScroll`, which nothing '
              'else in this phase asserts. And it is this loop\'s anti-vacuity '
              'guard: a stream the classifier read as two sequential taps, or '
              'as a pinch, or as nothing, would never dismiss the surface '
              'either, so "zero dismissals" would be satisfied by a gesture '
              'that never happened. Asserted ONCE rather than per iteration — '
              'the per-iteration claim is about dismissals, and re-checking a '
              'growing list adds noise rather than signal',
        );
      }

      expect(
        controller.raised.value?.surface,
        SummonSurfaceKind.trackpad,
        reason: 'SCROLL ${i + 1} OF $kSumO6Iterations DISMISSED THE SURFACE. '
            'The two-finger half of SUM-06, asserted per iteration for the '
            'same reason as the one-finger half. A vertical two-finger drag is '
            'also the single most plausible shape for an accidental '
            'swipe-to-dismiss to fire on, which is why no swipe-down, fling, '
            'edge drag or scrim exists anywhere on this surface body',
      );
    }
  });
}

/// The dismiss target's rect expressed **relative to the band that holds it**.
///
/// Band-relative because the three states this file compares do not all live
/// on the same surface: the keyboard kind's band rides a 432dp slab against
/// the trackpad's 336dp one, so its absolute `top` differs by design. What
/// D-14-06 actually claims — the pill occupies dead width and can neither
/// displace nor resize the target — is a claim about the target's place
/// INSIDE the band, and this is that number.
Rect _targetInBand(WidgetTester t) {
  final band = t.getRect(find.byKey(kSummonHandleKey));
  return t.getRect(find.byKey(kSummonHandleTargetKey)).shift(-band.topLeft);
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
