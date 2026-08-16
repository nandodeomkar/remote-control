// Task 2 (14-04) — the gesture-ancestor guard (SUM-06, T-14-02, 14-UI-SPEC
// § Geometry → handle rule 3). Proves that no gesture recognizer is constructed
// in ANY `lib/` file on the raised trackpad's mount chain, outside a two-entry
// allowlist whose every key carries a written reason.
//
// ── WHY THIS GUARD EXISTS, WHICH IS NOT THE SAME AS WHAT IT CHECKS ─────────
//
// The trackpad pad is a raw `Listener`. A `Listener` never enters the gesture
// arena — it takes pointer events directly and starts moving the PC cursor at
// `kTapSlopPx` (10dp). A recognizer placed ABOVE it does enter the arena, wins
// it uncontested at its own slop (~18dp for a vertical drag), and from that
// moment owns the stream. So the failure is not "the gesture is ambiguous": it
// is that the surface dismisses out from under a throw that has ALREADY been
// driving the cursor for 8dp.
//
// And every one of those dismissals nudges the PC cursor INVISIBLY. The whole
// premise of this product is that the owner is looking at the LAPTOP, not at
// the phone — so the phone shows nothing wrong, the PC's pointer jumps, and
// there is no error, no assert and no log to notice it by. A defect with no
// signal cannot be caught by review; it has to be caught by the build.
//
// This guard is worth MORE than the 30x widget loops it complements
// (`test/shell/summon_trackpad_test.dart`, cases 19 and 20), and the two are
// not redundant: those loops prove the tree that exists TODAY cannot be
// dismissed by a pad gesture, and this proves the tree TOMORROW cannot acquire
// the construction that would break them. The phase's hardware checkpoint
// substitutes for neither — a UAT signature for "it did not dismiss"
// disappears the moment it is signed off, while a refactor that wraps the pad
// in a recognizer lands months later, silently. Deleting either half because
// the other is green is the mistake this paragraph exists to prevent.
//
// ── THE SCAN, IN TWO STAGES ───────────────────────────────────────────────
//
// STAGE 1 collects the raised pad's MOUNT CHAIN: every `.dart` file under
// `lib/` that constructs `TrackpadCore(`, `SummonTrackpad(` **or**
// `SummonSurface(`. STAGE 2 scans exactly those files for a recognizer
// construction.
//
// Scoping stage 1 to `TrackpadCore(` alone would leave the hole exactly where
// the threat is, so the reason is written here rather than left to be
// rediscovered. The raised pad's ancestor chain is
//
//     SummonShell -> SummonSurface -> SummonTrackpad -> TrackpadCore
//
// and only the LAST link lives in the same file as the core. A core-only scan
// therefore never opens `lib/shell/summon_surface.dart` — which is precisely
// the file plan 14-01 edited to insert `Expanded(child: SummonTrackpad(...))`,
// and precisely where a future `GestureDetector` wrapped around that `Expanded`
// becomes a true ancestor of the pad's `Listener`, wins the arena after ~18dp
// of slop, and leaves a core-only guard green. The same argument runs one link
// further up to `lib/shell/summon_shell.dart`, which mounts the surface.
//
// The chain is walked as far as the SHELL and stops there, deliberately. Above
// the shell is the app's routing and the `MaterialApp` host; a recognizer
// introduced there would be a real ancestor, but it is out of this phase's
// scope and out of this guard's — recorded so its absence reads as a decision
// rather than an oversight.
//
// Two consequences of that name list to EXPECT rather than "fix":
//
//  * Each pattern also matches its own constructor DECLARATION, so
//    `trackpad_core.dart` and `summon_surface.dart` self-collect. Correct in
//    both cases: both are on the chain and both are recognizer-free.
//  * `lib/shell/summon_handle.dart` is deliberately NOT collected. It mounts
//    nothing on the chain, so the `GestureDetector` plan 14-03 shipped there —
//    the handle's tap-to-dismiss — is never scanned. That asymmetry IS the
//    sibling rule, enforced as file separation: the handle's recognizer is a
//    direct child of the band's `Row`, a spatial SIBLING of the pad's
//    `Listener`, never an ancestor of it. A guard that also scanned the handle
//    would ban the one recognizer this phase is supposed to have.
//
// ── MATCHING RULES ────────────────────────────────────────────────────────
//
// Both stages use a `RegExp` with a leading character class rather than a bare
// `contains`, so a hypothetical `MySummonSurface` or `FancyInkWell` cannot
// false-positive, and a trailing `[(<]` so both the bare constructor and the
// explicitly-typed `Draggable<int>(` form match. Lines whose trimmed content
// starts with `//` are skipped before EITHER stage, exactly as the three
// sibling guards do (`push_sites_guard_test.dart`, `icons_guard_test.dart`,
// `theme_tokens_guard_test.dart`) — several files on this chain name these
// widgets in prose while constructing none, and 14-03 already learned the hard
// half of this lesson: a guard written over raw source text is tripped by the
// documentation that explains it.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Files on the mount chain that are allowed to construct a recognizer, keyed
/// by **path prefix** (never by line number, which drifts on the next edit to
/// that file) and valued by the reason.
///
/// Widening this map is a decision about the PAD'S SAFETY — never a way to make
/// a new screen compile. Two entries and no more; both are mounts of
/// `TrackpadCore` that predate the summon shell, and in both the recognizer is
/// a layout SIBLING of the core rather than an ancestor of it.
///
/// All three of the raised trackpad's own chain files are deliberately ABSENT,
/// and their absence is what this guard buys:
///
///   * `lib/trackpad/summon_trackpad.dart` — mounts the core on the raised slab
///   * `lib/shell/summon_surface.dart`     — mounts the raised pad
///   * `lib/shell/summon_shell.dart`       — mounts the surface
///
/// All three are clean today. The only recognizer names anywhere in
/// `lib/shell/` are prose in `summon_shell.dart`'s library doc (dropped by the
/// `//` skip) and a real `InkWell` in `summon_icon_button.dart`, which mounts
/// nothing on the chain and is therefore never scanned.
const Map<String, String> kGestureAncestorGuardAllowlist = <String, String>{
  // The full-screen Trackpad. Its two `InkWell`s — the keyboard-panel toggle
  // and the pointer-speed button — are `Stack` SIBLINGS layered OVER a
  // `Positioned.fill(child: TrackpadCore(...))` (trackpad_screen.dart:165-175,
  // 240, 267). A Stack sibling is not an ancestor: it hit-tests only its own
  // 48x48 box and the core's `Listener` keeps every pointer outside it.
  'lib/trackpad/trackpad_screen.dart':
      'two InkWells are Stack siblings layered OVER the Positioned.fill core, '
          'never ancestors of it',

  // The retiring floating window. Its header pan recognizer is a `Row` sibling
  // in the chrome above the core (floating_trackpad_window.dart:248), the same
  // sibling arrangement 14-03 re-used for the summon handle. The whole file is
  // DELETED in Phase 16, at which point this entry goes with it.
  'lib/trackpad/floating_trackpad_window.dart':
      'the header pan GestureDetector is a Row sibling in the chrome above the '
          'core; the whole file is deleted in Phase 16',
};

/// Collects a file onto the raised pad's mount chain. Three constructors, not
/// one — see the header for why a `TrackpadCore`-only scan is the exact shape
/// of the hole this guard exists to close.
final RegExp _mountsChainWidget = RegExp(
  r'(^|[^A-Za-z0-9_$])(TrackpadCore|SummonTrackpad|SummonSurface)\s*[(<]',
);

/// Bans a gesture-recognizer construction. The trailing `[(<]` matches both the
/// bare constructor and the explicitly-typed `Draggable<T>(` form.
final RegExp _recognizerConstruction = RegExp(
  r'(^|[^A-Za-z0-9_$])(GestureDetector|RawGestureDetector|InkWell|InkResponse|'
  r'Dismissible|Draggable|LongPressDraggable|InteractiveViewer)\s*[(<]',
);

/// Every `lib/**.dart` path, forward-slash normalised so the allowlist prefixes
/// match on Windows as well as on CI.
List<String> _libDartFiles() {
  final libDir = Directory('lib');
  expect(libDir.existsSync(), isTrue, reason: 'lib/ must exist');
  return libDir
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'))
      .map((f) => f.path.replaceAll('\\', '/'))
      .toList()
    ..sort();
}

/// The source lines of [path] that are not `//` comments, as
/// `(1-based line number, raw line)` pairs.
///
/// Prose about the banned construct is not the banned construct — the same
/// exemption the three sibling guards carry, and the reason 14-03's files
/// describe these widget names rather than spelling them.
List<(int, String)> _scannableLines(String path) {
  final lines = File(path).readAsLinesSync();
  final out = <(int, String)>[];
  for (var i = 0; i < lines.length; i++) {
    if (lines[i].trim().startsWith('//')) continue;
    out.add((i + 1, lines[i]));
  }
  return out;
}

void main() {
  test('the mount-chain scan is not vacuous — it collects all three ancestors',
      () {
    final chain = _libDartFiles()
        .where((p) => _scannableLines(p)
            .any((l) => _mountsChainWidget.hasMatch(l.$2)))
        .toList();

    expect(
      chain,
      isNotEmpty,
      reason: 'a source guard that silently matches NOTHING is worse than no '
          'guard: it reports green forever while enforcing nothing. If this '
          'fails, the scan is looking at the wrong tree — check the working '
          'directory, not the patterns',
    );

    // Membership by PATH, one assertion per link. This is what keeps a rename
    // or a move from quietly dropping an ancestor out of the guard's scope —
    // the failure mode where the guard keeps passing because it is looking at
    // the wrong files.
    for (final required in const <String>[
      'lib/trackpad/summon_trackpad.dart',
      'lib/shell/summon_surface.dart',
      'lib/shell/summon_shell.dart',
    ]) {
      expect(
        chain,
        contains(required),
        reason: '$required is a link in the raised pad\'s ancestor chain '
            '(SummonShell -> SummonSurface -> SummonTrackpad -> TrackpadCore) '
            'and is no longer being scanned. Either the file moved, or the '
            'widget it mounts was renamed. Fix the scan — do NOT delete this '
            'assertion: an ancestor outside the guard\'s scope is exactly the '
            'silent hole SUM-06 exists to prevent. Collected:\n'
            '${chain.join('\n')}',
      );
    }
  });

  test('no gesture recognizer is constructed on the raised pad\'s mount chain '
      '(SUM-06, T-14-02)', () {
    final offenders = <String>[];

    for (final path in _libDartFiles()) {
      final lines = _scannableLines(path);
      if (!lines.any((l) => _mountsChainWidget.hasMatch(l.$2))) continue;
      if (kGestureAncestorGuardAllowlist.keys.any(path.startsWith)) continue;

      for (final (number, line) in lines) {
        final match = _recognizerConstruction.firstMatch(line);
        if (match == null) continue;
        offenders.add(
          '$path:$number -> ${match.group(2)} (${line.trim()})\n'
          "      allowlist key that would exempt it: '$path'",
        );
      }
    }

    expect(
      offenders,
      isEmpty,
      reason:
          'A gesture recognizer was constructed in a file on the raised '
          'trackpad\'s MOUNT CHAIN (SummonShell -> SummonSurface -> '
          'SummonTrackpad -> TrackpadCore). This is a defect, not a style '
          'point. The pad is a raw `Listener`: it never enters the gesture '
          'arena and starts moving the PC cursor at 10dp, so a recognizer '
          'ABOVE it wins the arena uncontested at ~18dp and dismisses the '
          'surface out from under a throw that is already driving the cursor '
          '(SUM-06, T-14-02). Every such dismissal nudges the PC pointer '
          'INVISIBLY, because the owner is looking at the laptop.\n\n'
          'If the recognizer is a layout SIBLING rather than an ancestor — the '
          'arrangement `summon_handle.dart` and both legacy trackpad mounts '
          'use — move it into a file that mounts nothing on this chain, which '
          'is how the sibling rule is enforced here. Only if that is '
          'impossible, add the printed key to kGestureAncestorGuardAllowlist '
          'WITH a written reason. Never loosen the patterns.\n\nFound:\n'
          '${offenders.join('\n')}',
    );
  });

  test('every allowlist entry carries a written reason', () {
    // A bare exemption is how this guard rots: the next reader cannot tell a
    // deliberate carve-out from a silenced failure.
    for (final entry in kGestureAncestorGuardAllowlist.entries) {
      expect(
        entry.value.trim(),
        isNotEmpty,
        reason: 'Allowlist entry ${entry.key} has no reason written beside it',
      );
    }

    // The three chain files this guard exists FOR must never appear here. An
    // allowlist entry for one of them silences the exact failure the guard was
    // written to catch, and it would look like any other exemption in a diff.
    for (final forbidden in const <String>[
      'lib/trackpad/summon_trackpad.dart',
      'lib/shell/summon_surface.dart',
      'lib/shell/summon_shell.dart',
    ]) {
      expect(
        kGestureAncestorGuardAllowlist.containsKey(forbidden),
        isFalse,
        reason: 'Allowlisting $forbidden hollows this guard out completely — '
            'it is one of the three files whose freedom from an ancestor '
            'recognizer is the entire deliverable',
      );
    }
  });
}
