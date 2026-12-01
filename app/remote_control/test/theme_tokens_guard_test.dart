// The palette guards for `lib/theme/tokens.dart`.
//
// 1. The D-12 consolidation guard (07-10). Every screen has migrated onto the
//    single `theme/tokens.dart` palette source: no `.dart` file under `lib/`
//    (other than tokens.dart itself) may re-declare one of the LOCKED palette
//    hex literals. A future screen that copy-pastes a
//    `const Color _bg = Color(0xFF0F0F0F)` block instead of importing the
//    tokens fails immediately.
//
// 2. The quick 261201-mue reversal guards. D-12's palette clause was reversed
//    on purpose: the blue-tinted greys and the accent-seeded ColorScheme were
//    retired for true-neutral greys and a hand-written scheme. These guards
//    exist so a future change cannot quietly restore either:
//    - no retired palette literal may return anywhere under `lib/` (tokens.dart
//      included);
//    - no seeded scheme may be built anywhere under `lib/`;
//    - the palette invariants hold: every grey token and every neutral scheme
//      role is R = G = B, surfaceTint is transparent, the token-bound roles
//      read the tokens, and kMuted keeps WCAG AA (>= 4.5:1) on every surface.
//
// Doc-comment mentions of hex values (e.g. `/// ... #181818 ...`) are exempt
// from the literal scans: they document the design, they don't redeclare it.
// Lines whose trimmed content starts with `//` are skipped before scanning.
// A trailing comment after code on the same line is NOT skipped.

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remote_control/theme/tokens.dart';

/// The seven LOCKED palette literals (`lib/theme/tokens.dart`). Any `.dart`
/// file under `lib/` other than tokens.dart itself must never contain one of
/// these as a Dart hex-color literal.
const List<String> kLockedPaletteLiterals = [
  '0xFF0F0F0F', // kBg
  '0xFF181818', // kSurface
  '0xFF2D2D2D', // kHairline
  '0xFFE8E8E8', // kText
  '0xFF919191', // kMuted
  '0xFF4C8DFF', // kAccent
  '0xFFFF6B6B', // kError
];

/// The palette literals retired by quick 261201-mue. None may return in code
/// anywhere under `lib/`, tokens.dart included.
const List<String> kRetiredPaletteLiterals = [
  '0xFF0E0F12', // old kBg
  '0xFF16181D', // old kSurface
  '0xFF2A2D34', // old kHairline
  '0xFFE6E8EB', // old kText
  '0xFF6B7280', // old kMuted (Tailwind gray-500)
  '0xFF4A505C', // old keyboard and trackpad hint
  '0xCC0E0F12', // old connection chip fill
];

/// The one comment-skipping scan of `lib/**/*.dart`, shared by every literal
/// guard. Returns `path:line contains needle` for each non-comment line that
/// contains one of [needles]. Files for which [exempt] returns true are
/// skipped.
List<String> _scanLib(
  List<String> needles, {
  bool Function(String normalizedPath)? exempt,
}) {
  final libDir = Directory('lib');
  expect(libDir.existsSync(), isTrue, reason: 'lib/ must exist');

  final offenders = <String>[];

  for (final entity in libDir.listSync(recursive: true)) {
    if (entity is! File || !entity.path.endsWith('.dart')) continue;

    final normalized = entity.path.replaceAll('\\', '/');
    if (exempt != null && exempt(normalized)) continue;

    final lines = entity.readAsLinesSync();
    for (var i = 0; i < lines.length; i++) {
      final trimmed = lines[i].trim();
      // Doc/line comments document the palette in prose (e.g. `#181818`)
      // without redeclaring a Dart literal — skip them so they never
      // self-trip the guard.
      if (trimmed.startsWith('//')) continue;

      for (final needle in needles) {
        if (lines[i].contains(needle)) {
          offenders.add('$normalized:${i + 1} contains $needle');
        }
      }
    }
  }

  return offenders;
}

/// True when [c] is a true neutral: its red, green and blue bytes are equal.
bool _isNeutral(Color c) {
  final argb = c.toARGB32();
  final r = (argb >> 16) & 0xFF;
  final g = (argb >> 8) & 0xFF;
  final b = argb & 0xFF;
  return r == g && g == b;
}

String _hex(Color c) =>
    '#${c.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase()}';

/// The WCAG 2.x contrast ratio between [a] and [b].
double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final lighter = la > lb ? la : lb;
  final darker = la > lb ? lb : la;
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  test('no screen re-declares a locked palette literal (D-12 guard)', () {
    // The single source of truth is exempt from its own guard.
    final offenders = _scanLib(
      kLockedPaletteLiterals,
      exempt: (path) => path.endsWith('lib/theme/tokens.dart'),
    );

    expect(
      offenders,
      isEmpty,
      reason:
          'Locked palette literals must live ONLY in lib/theme/tokens.dart '
          '(D-12) — found:\n${offenders.join('\n')}',
    );
  });

  test(
    'no retired palette literal returns anywhere in lib/ '
    '(quick 261201-mue guard)',
    () {
      final offenders = _scanLib(kRetiredPaletteLiterals);

      expect(
        offenders,
        isEmpty,
        reason:
            'The blue-tinted palette was retired on purpose (quick '
            '261201-mue, PROJECT.md Key Decisions) — do not restore it. '
            'Found:\n${offenders.join('\n')}',
      );
    },
  );

  test('no seeded ColorScheme anywhere in lib/ (quick 261201-mue guard)', () {
    final offenders = _scanLib(const ['fromSeed']);

    expect(
      offenders,
      isEmpty,
      reason:
          'The ColorScheme is hand-written so no colour is generated (quick '
          '261201-mue) — do not reintroduce a seeded scheme. Found:\n'
          '${offenders.join('\n')}',
    );
  });

  group('palette invariants (quick 261201-mue)', () {
    final scheme = buildAppTheme().colorScheme;

    test('every grey token is a true neutral (R = G = B)', () {
      const greys = <String, Color>{
        'kBg': kBg,
        'kSurface': kSurface,
        'kHairline': kHairline,
        'kText': kText,
        'kMuted': kMuted,
      };
      for (final MapEntry(key: name, value: c) in greys.entries) {
        expect(
          _isNeutral(c),
          isTrue,
          reason: '$name ${_hex(c)} carries chroma — greys must be R = G = B',
        );
      }
    });

    test('every neutral ColorScheme role is R = G = B', () {
      final roles = <String, Color>{
        'surface': scheme.surface,
        'surfaceDim': scheme.surfaceDim,
        'surfaceBright': scheme.surfaceBright,
        'surfaceContainerLowest': scheme.surfaceContainerLowest,
        'surfaceContainerLow': scheme.surfaceContainerLow,
        'surfaceContainer': scheme.surfaceContainer,
        'surfaceContainerHigh': scheme.surfaceContainerHigh,
        'surfaceContainerHighest': scheme.surfaceContainerHighest,
        'onSurface': scheme.onSurface,
        'onSurfaceVariant': scheme.onSurfaceVariant,
        'outline': scheme.outline,
        'outlineVariant': scheme.outlineVariant,
        'inverseSurface': scheme.inverseSurface,
        'onInverseSurface': scheme.onInverseSurface,
        'secondary': scheme.secondary,
        'onSecondary': scheme.onSecondary,
        'secondaryContainer': scheme.secondaryContainer,
        'onSecondaryContainer': scheme.onSecondaryContainer,
        'tertiary': scheme.tertiary,
        'onTertiary': scheme.onTertiary,
        'tertiaryContainer': scheme.tertiaryContainer,
        'onTertiaryContainer': scheme.onTertiaryContainer,
        'primaryContainer': scheme.primaryContainer,
        'onPrimaryContainer': scheme.onPrimaryContainer,
        'onPrimary': scheme.onPrimary,
        'onError': scheme.onError,
        'onErrorContainer': scheme.onErrorContainer,
        'shadow': scheme.shadow,
        'scrim': scheme.scrim,
      };
      for (final MapEntry(key: role, value: c) in roles.entries) {
        expect(
          _isNeutral(c),
          isTrue,
          reason: 'scheme.$role ${_hex(c)} carries chroma — it must be neutral',
        );
      }
    });

    test('surfaceTint is transparent (no tinted raised surfaces)', () {
      expect(
        scheme.surfaceTint.a,
        0,
        reason:
            'scheme.surfaceTint ${_hex(scheme.surfaceTint)} must be '
            'transparent, or raised M3 surfaces pick up the accent',
      );
    });

    test('token-bound roles read the tokens', () {
      final bound = <String, (Color, Color, String)>{
        'primary': (scheme.primary, kAccent, 'kAccent'),
        'error': (scheme.error, kError, 'kError'),
        'surface': (scheme.surface, kBg, 'kBg'),
        'surfaceContainerLow': (
          scheme.surfaceContainerLow,
          kSurface,
          'kSurface',
        ),
        'onSurface': (scheme.onSurface, kText, 'kText'),
        'onSurfaceVariant': (scheme.onSurfaceVariant, kMuted, 'kMuted'),
        'outlineVariant': (scheme.outlineVariant, kHairline, 'kHairline'),
      };
      for (final MapEntry(key: role, value: (actual, token, name))
          in bound.entries) {
        expect(
          actual,
          token,
          reason:
              'scheme.$role ${_hex(actual)} must equal $name ${_hex(token)}',
        );
      }
    });

    test('text pairs reach WCAG AA (>= 4.5:1)', () {
      final pairs = <String, (Color, Color)>{
        'kMuted on kBg': (kMuted, kBg),
        'kMuted on kSurface': (kMuted, kSurface),
        'kMuted on surfaceContainer': (kMuted, scheme.surfaceContainer),
        'kMuted on surfaceContainerHigh': (
          kMuted,
          scheme.surfaceContainerHigh,
        ),
        'kMuted on surfaceContainerHighest': (
          kMuted,
          scheme.surfaceContainerHighest,
        ),
        'kText on kBg': (kText, kBg),
        'onPrimary on primary': (scheme.onPrimary, scheme.primary),
        'onError on error': (scheme.onError, scheme.error),
      };
      for (final MapEntry(key: pair, value: (fg, bg)) in pairs.entries) {
        final ratio = _contrast(fg, bg);
        expect(
          ratio,
          greaterThanOrEqualTo(4.5),
          reason:
              '$pair (${_hex(fg)} on ${_hex(bg)}) measures '
              '${ratio.toStringAsFixed(2)}:1 — below WCAG AA 4.5:1',
        );
      }
    });
  });
}
