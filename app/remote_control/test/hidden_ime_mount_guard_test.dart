// Phase 15 (15-UI-SPEC E5/F5, D-15-03) — source guards for the raised
// keyboard's three silent failure modes. Each one is invisible in a widget
// test that does not go looking for it, and each one has been written by a
// well-meaning refactor before:
//
//  1. A hidden IME field under `Offstage` or `Visibility(visible: false)`.
//     Both detach the `EditableText` from the platform text input: focus is
//     still granted, the IME still rises, and every keystroke goes nowhere.
//     The summon field is ALWAYS mounted and always "visible" — it is hidden
//     by being 1x1, transparent and excluded from semantics, never by being
//     taken out of layout.
//  2. F5 — the raised surface must strip the bottom inset before the deck
//     sees it. `KeyboardTabBar` carries its own `SafeArea`; on a gesture-nav
//     phone with the IME down it would grow by the inset and the `Expanded`
//     pad would silently shrink by the same amount. Invariant I1 (surface
//     above the bar) stays green through that failure, which is why it is
//     guarded at the source too.
//  3. E7 — the raised keyboard's dismiss handler must call
//     `controller.dismissed()` (the SAFE-01 modifier release). Removing it
//     leaves a locked Shift held on the PC with nothing on the phone to show
//     it.
//
// Lines whose trimmed content starts with `//` are skipped, as in the sibling
// guards (`gesture_ancestor_guard_test.dart`), because the docs in these files
// name the very constructs that are banned.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

final RegExp _constructsHiddenField =
    RegExp(r'(^|[^A-Za-z0-9_$])HiddenTextInput\s*\(');

final RegExp _detachingWrapper = RegExp(
  r'(^|[^A-Za-z0-9_$])(Offstage\s*\(|Visibility\s*\()',
);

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
  group('1. no hidden IME field is detached by Offstage or Visibility', () {
    List<String> mountFiles() => _libDartFiles()
        .where((p) => _scannableLines(p)
            .any((l) => _constructsHiddenField.hasMatch(l.$2)))
        .toList();

    test('the scan is not vacuous — every HiddenTextInput mount is collected',
        () {
      final files = mountFiles();
      for (final required in const <String>[
        'lib/keyboard/summon_keyboard.dart',
        'lib/keyboard/keyboard_screen.dart',
        'lib/keyboard/keyboard_panel.dart',
      ]) {
        expect(
          files,
          contains(required),
          reason: '$required constructs a HiddenTextInput and is no longer '
              'scanned. Fix the scan (file moved or widget renamed) — do NOT '
              'delete this assertion. Collected:\n${files.join('\n')}',
        );
      }
    });

    test('no file that mounts a HiddenTextInput uses Offstage or Visibility',
        () {
      final offenders = <String>[];
      for (final path in mountFiles()) {
        for (final (n, line) in _scannableLines(path)) {
          final m = _detachingWrapper.firstMatch(line);
          if (m != null) offenders.add('$path:$n -> ${line.trim()}');
        }
      }
      expect(
        offenders,
        isEmpty,
        reason: 'Offstage and Visibility(visible: false) detach EditableText '
            'from the platform input: the IME still rises and every keystroke '
            'is silently dropped (SC2 dead first key). Hide the field by size, '
            'opacity and ExcludeSemantics instead.\n${offenders.join('\n')}',
      );
    });
  });

  group('2. F5 — the raised surface strips the bottom inset', () {
    test('summon_surface.dart wraps its content in removePadding('
        'removeBottom: true)', () {
      final src = _scannableLines('lib/shell/summon_surface.dart')
          .map((l) => l.$2)
          .join('\n');
      expect(
        RegExp(r'MediaQuery\.removePadding\(').hasMatch(src) &&
            RegExp(r'removeBottom:\s*true').hasMatch(src),
        isTrue,
        reason: 'F5: without it KeyboardTabBar\'s own SafeArea grows by the '
            'gesture-nav inset and the Expanded pad shrinks by the same '
            'amount. Invariant I1 does NOT catch this.',
      );
    });

    test('no file in the raised deck reads MediaQuery padding or adds a '
        'SafeArea of its own', () {
      final banned = RegExp(
        r'(^|[^A-Za-z0-9_$])(SafeArea\s*\(|MediaQuery\.(of|paddingOf|'
        r'viewPaddingOf|viewInsetsOf)\s*\()',
      );
      final offenders = <String>[];
      for (final path in const <String>[
        'lib/shell/summon_surface.dart',
        'lib/keyboard/summon_keyboard.dart',
        'lib/keyboard/keyboard_deck.dart',
      ]) {
        for (final (n, line) in _scannableLines(path)) {
          if (banned.hasMatch(line)) offenders.add('$path:$n -> ${line.trim()}');
        }
      }
      expect(
        offenders,
        isEmpty,
        reason: 'F5: the raised deck must size from its parent\'s '
            'constraints alone. A MediaQuery read or SafeArea here re-adds '
            'the inset that summon_surface.dart deliberately removed.\n'
            '${offenders.join('\n')}',
      );
    });
  });

  test('3. E7 — the raised keyboard\'s dismiss path calls '
      'controller.dismissed()', () {
    final calls = _scannableLines('lib/keyboard/summon_keyboard.dart')
        .where((l) => l.$2.contains('controller.dismissed()'))
        .toList();
    expect(
      calls,
      isNotEmpty,
      reason: 'SAFE-01: the dismiss seam must release held modifiers through '
          'KeyboardInputController.dismissed(). Without it a locked Shift '
          'stays held on the PC with nothing on the phone to show it.',
    );
  });
}
