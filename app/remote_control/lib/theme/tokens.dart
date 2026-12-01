/// The single source of truth for the app's dark-minimal palette and theme
/// (UI-02).
///
/// D-12 (07-10) consolidated the palette, once copy-pasted as `const Color
/// _bg/…` blocks in every screen, and the [ThemeData], once declared inline in
/// `main.dart`, into this one file. That consolidation stands: every screen
/// imports these public consts, and the app shell calls [buildAppTheme].
///
/// Quick 261201-mue (2026-12-01) reversed D-12's palette clause ("lifted
/// verbatim, do not redesign") on the owner's daily-use verdict:
///  - the greys were blue-tinted (HCT hue 234-266, chroma 4-13);
///  - the accent-seeded scheme generated periwinkle, lavender and blue-tinted
///    surfaces for every stock widget;
///  - the old muted grey failed WCAG AA for text (3.96:1 on the background).
/// The greys are now true neutrals (R = G = B) at the same tones, the muted grey
/// was lifted to pass AA, and the [ColorScheme] is written by hand with a
/// transparent surfaceTint. The `#4C8DFF` accent was kept by owner choice; there
/// is no accent picker.
///
/// DO NOT RESTORE: do not reintroduce tinted greys or a seeded scheme.
/// `test/theme_tokens_guard_test.dart` fails if either returns, and the
/// PROJECT.md Key Decisions table is the canonical record of the reversal.
library;

import 'package:flutter/material.dart';

/// Page background — `#0F0F0F` (neutral).
const Color kBg = Color(0xFF0F0F0F);

/// Raised surface (cards, bars) — `#181818` (neutral).
const Color kSurface = Color(0xFF181818);

/// Hairline dividers / borders — `#2D2D2D` (neutral).
const Color kHairline = Color(0xFF2D2D2D);

/// Primary text — `#E8E8E8` (neutral).
const Color kText = Color(0xFFE8E8E8);

/// Muted / secondary text — `#919191` (neutral). Lifted to tone 60 so it
/// passes WCAG AA on every surface (~6.1:1 on [kBg], 4.55:1 on the highest
/// surface container).
const Color kMuted = Color(0xFF919191);

/// Fixed blue accent — `#4C8DFF`. Kept by owner choice; no accent picker.
const Color kAccent = Color(0xFF4C8DFF);

/// Error / destructive state — `#FF6B6B`.
const Color kError = Color(0xFFFF6B6B);

/// Container grey — primaryContainer, secondaryContainer, tertiaryContainer.
const Color _kContainerGrey = Color(0xFF474747);

/// Secondary / tertiary grey — the secondary and tertiary roles.
const Color _kSecondaryGrey = Color(0xFFC6C6C6);

/// Error container — errorContainer.
const Color _kErrorContainer = Color(0xFF512928);

/// Mid surface step — surfaceContainer.
const Color _kSurfaceContainer = Color(0xFF1B1B1B);

/// High surface step — surfaceContainerHigh.
const Color _kSurfaceContainerHigh = Color(0xFF1F1F1F);

/// Highest surface step — surfaceContainerHighest and surfaceBright.
const Color _kSurfaceContainerHighest = Color(0xFF2A2A2A);

/// Inverse primary — inversePrimary (the accent on an inverse surface).
const Color _kInversePrimary = Color(0xFF005AC3);

/// The dark-minimal [ThemeData] for the whole app.
///
/// The [ColorScheme] is hand-written (quick 261201-mue): every role is set
/// explicitly, because unset container roles and surfaceTint fall back to
/// primary and would bring the blue cast back. The only chromatic roles are
/// primary ([kAccent]), the error pair and inversePrimary; surfaceTint is
/// transparent so raised Material 3 surfaces are not tinted. The `*Fixed`
/// roles are left unset: their getters fall back to the hand-written
/// primary / secondary / tertiary pairs, so nothing is generated.
ThemeData buildAppTheme() {
  return ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: kBg,
    colorScheme: const ColorScheme(
      brightness: Brightness.dark,
      primary: kAccent,
      onPrimary: kBg,
      primaryContainer: _kContainerGrey,
      onPrimaryContainer: kText,
      secondary: _kSecondaryGrey,
      onSecondary: kBg,
      secondaryContainer: _kContainerGrey,
      onSecondaryContainer: kText,
      tertiary: _kSecondaryGrey,
      onTertiary: kBg,
      tertiaryContainer: _kContainerGrey,
      onTertiaryContainer: kText,
      error: kError,
      onError: kBg,
      errorContainer: _kErrorContainer,
      onErrorContainer: kText,
      surface: kBg,
      onSurface: kText,
      onSurfaceVariant: kMuted,
      surfaceDim: kBg,
      surfaceBright: _kSurfaceContainerHighest,
      surfaceContainerLowest: kBg,
      surfaceContainerLow: kSurface,
      surfaceContainer: _kSurfaceContainer,
      surfaceContainerHigh: _kSurfaceContainerHigh,
      surfaceContainerHighest: _kSurfaceContainerHighest,
      outline: kMuted,
      outlineVariant: kHairline,
      shadow: Colors.black,
      scrim: Colors.black,
      inverseSurface: kText,
      onInverseSurface: kBg,
      inversePrimary: _kInversePrimary,
      surfaceTint: Colors.transparent,
    ),
    // 09-09 gap closure: pin the prototype's Material Symbols Rounded axis tuple
    // app-wide. The prototype's Google Fonts request is
    // `Material+Symbols+Rounded:opsz,wght,FILL,GRAD@24,400,0,0`, i.e. optical
    // size 24, weight 400, fill 0 (outlined), grade 0. Without this pin the
    // material_symbols_icons font defaults to opsz 48, rendering visibly thinner
    // strokes than the prototype at the app's 12–32px icon sizes. Flutter's Icon
    // widget reads these four values from IconTheme and emits matching
    // FontVariations; per-call-site size:/color: overrides are unaffected.
    iconTheme: const IconThemeData(
      fill: 0,
      weight: 400,
      grade: 0,
      opticalSize: 24,
    ),
  );
}
