import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/theme/warning_level_colours.dart';

import 'contrast.dart';
import 'four_themes.dart';

/// Every text and icon colour pair that the colour scheme of [theme] defines,
/// with the ratio each one must reach.
List<ColourPair> schemePairs(ThemeData theme) {
  final s = theme.colorScheme;
  const text = minimumTextContrast;
  const run = runScreenTextContrast;
  final pairs = <ColourPair>[
    ColourPair('onPrimary on primary', s.onPrimary, s.primary, text),
    ColourPair(
      'onPrimaryContainer on primaryContainer',
      s.onPrimaryContainer,
      s.primaryContainer,
      text,
    ),
    ColourPair('onSecondary on secondary', s.onSecondary, s.secondary, text),
    ColourPair(
      'onSecondaryContainer on secondaryContainer',
      s.onSecondaryContainer,
      s.secondaryContainer,
      text,
    ),
    ColourPair('onTertiary on tertiary', s.onTertiary, s.tertiary, text),
    ColourPair(
      'onTertiaryContainer on tertiaryContainer',
      s.onTertiaryContainer,
      s.tertiaryContainer,
      text,
    ),
    ColourPair('onError on error', s.onError, s.error, text),
    ColourPair(
      'onErrorContainer on errorContainer',
      s.onErrorContainer,
      s.errorContainer,
      text,
    ),
    for (final (name, fixed, fixedDim, on, onVariant) in [
      (
        'primary',
        s.primaryFixed,
        s.primaryFixedDim,
        s.onPrimaryFixed,
        s.onPrimaryFixedVariant,
      ),
      (
        'secondary',
        s.secondaryFixed,
        s.secondaryFixedDim,
        s.onSecondaryFixed,
        s.onSecondaryFixedVariant,
      ),
      (
        'tertiary',
        s.tertiaryFixed,
        s.tertiaryFixedDim,
        s.onTertiaryFixed,
        s.onTertiaryFixedVariant,
      ),
    ]) ...[
      ColourPair('on${name}Fixed on ${name}Fixed', on, fixed, text),
      ColourPair('on${name}Fixed on ${name}FixedDim', on, fixedDim, text),
      ColourPair(
        'on${name}FixedVariant on ${name}Fixed',
        onVariant,
        fixed,
        text,
      ),
      ColourPair(
        'on${name}FixedVariant on ${name}FixedDim',
        onVariant,
        fixedDim,
        text,
      ),
    ],
    ColourPair(
      'onInverseSurface on inverseSurface',
      s.onInverseSurface,
      s.inverseSurface,
      text,
    ),
    ColourPair(
      'inversePrimary on inverseSurface',
      s.inversePrimary,
      s.inverseSurface,
      text,
    ),
  ];
  // The surfaces. The run screen draws its text on `surface` and on the
  // `surfaceContainer` colours only (doc of AppThemes): those pairs are held
  // to 7:1 (rule R2.2); `surfaceDim` and `surfaceBright` to 4.5:1.
  final surfaces = {
    'surface': (s.surface, run),
    'surfaceContainerLowest': (s.surfaceContainerLowest, run),
    'surfaceContainerLow': (s.surfaceContainerLow, run),
    'surfaceContainer': (s.surfaceContainer, run),
    'surfaceContainerHigh': (s.surfaceContainerHigh, run),
    'surfaceContainerHighest': (s.surfaceContainerHighest, run),
    'surfaceDim': (s.surfaceDim, text),
    'surfaceBright': (s.surfaceBright, text),
  };
  for (final MapEntry(key: name, value: (surface, onSurfaceMinimum))
      in surfaces.entries) {
    pairs.addAll([
      ColourPair('onSurface on $name', s.onSurface, surface, onSurfaceMinimum),
      ColourPair(
        'onSurfaceVariant on $name',
        s.onSurfaceVariant,
        surface,
        onSurfaceMinimum,
      ),
      // Text buttons, links and the error text of a field are drawn in these
      // colours on a surface.
      ColourPair('primary on $name', s.primary, surface, text),
      ColourPair('secondary on $name', s.secondary, surface, text),
      ColourPair('tertiary on $name', s.tertiary, surface, text),
      ColourPair('error on $name', s.error, surface, text),
      // The outline of a field or a tick box (rule R2.3).
      ColourPair(
        'outline on $name',
        s.outline,
        surface,
        minimumNonTextContrast,
      ),
    ]);
  }
  return pairs;
}

/// The pairs of the warning levels of [theme].
List<ColourPair> warningPairs(ThemeData theme) {
  final levels = theme.extension<WarningLevelColours>()!;
  final surface = theme.colorScheme.surface;
  return [
    for (final (name, level) in [
      ('info', levels.info),
      ('warning', levels.warning),
      ('critical', levels.critical),
    ]) ...[
      // Warnings are shown in place under a step of the run screen (rule
      // R2.6: the message in the normal text colour, at the level of R2.2).
      ColourPair(
        '$name onContainer on container',
        level.onContainer,
        level.container,
        runScreenTextContrast,
      ),
      // The icon drawn in the hue of the level, on the warning area and on the
      // screen around it. Held to the 4.5:1 of text, above the 3:1 that rule
      // R2.3 asks for icons, bands and outlines.
      ColourPair(
        '$name accent on container',
        level.accent,
        level.container,
        minimumTextContrast,
      ),
      ColourPair(
        '$name accent on surface',
        level.accent,
        surface,
        minimumTextContrast,
      ),
    ],
  ];
}

void main() {
  group('contrast formula', () {
    test('agrees with the luminance of the Flutter SDK', () {
      for (final colour in const [
        Color(0xFF000000),
        Color(0xFFFFFFFF),
        Color(0xFF0D47A1),
        Color(0xFFA64500),
        Color(0xFFB71C1C),
        Color(0xFF777777),
      ]) {
        expect(
          relativeLuminance(colour),
          closeTo(colour.computeLuminance(), 1e-3),
        );
      }
    });

    test('gives 21:1 for black on white and 1:1 for a colour on itself', () {
      expect(
        contrastRatio(const Color(0xFF000000), const Color(0xFFFFFFFF)),
        closeTo(21, 1e-9),
      );
      expect(
        contrastRatio(const Color(0xFF0D47A1), const Color(0xFF0D47A1)),
        closeTo(1, 1e-9),
      );
    });
  });

  for (final MapEntry(key: name, value: theme) in themes.entries) {
    group('the $name theme', () {
      test('has the expected brightness', () {
        expect(
          theme.brightness,
          name.startsWith('dark') ? Brightness.dark : Brightness.light,
        );
      });

      // Default P14: "contrast of at least 4.5:1 everywhere and 7:1 on the
      // run screen".
      test('every colour pair of the scheme reaches its contrast', () {
        final failures = [
          for (final pair in schemePairs(theme))
            if (pair.ratio < pair.minimum)
              '${pair.name}: ${pair.ratio.toStringAsFixed(3)} < ${pair.minimum}',
        ];
        expect(failures, isEmpty);
      });

      test('every colour pair of the warning levels reaches its contrast', () {
        final failures = [
          for (final pair in warningPairs(theme))
            if (pair.ratio < pair.minimum)
              '${pair.name}: ${pair.ratio.toStringAsFixed(3)} < ${pair.minimum}',
        ];
        expect(failures, isEmpty);
      });

      test('every colour of the warning levels is opaque', () {
        for (final level in theme.extension<WarningLevelColours>()!.all) {
          for (final colour in [
            level.container,
            level.onContainer,
            level.accent,
          ]) {
            expect(colour.a, 1.0);
          }
        }
      });
    });
  }
}
