// Copyright 2026 Arnaud Dupuis
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//     http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/theme/app_theme.dart';
import 'package:universal_ccr_checklist/theme/field_sizes.dart';
import 'package:universal_ccr_checklist/theme/palette.dart';
import 'package:universal_ccr_checklist/theme/warning_level_colours.dart';

import 'four_themes.dart';

void main() {
  group('pickTheme', () {
    // REQUIREMENTS.md, "Checklists": "the possibility to select
    // dark/light/system mode". Default P14: "the theme follows the phone by
    // default".
    final cases = <(ThemeMode, Brightness, bool, ThemeData)>[
      (ThemeMode.system, Brightness.light, false, AppThemes.light),
      (ThemeMode.system, Brightness.dark, false, AppThemes.dark),
      (ThemeMode.system, Brightness.light, true, AppThemes.lightHighContrast),
      (ThemeMode.system, Brightness.dark, true, AppThemes.darkHighContrast),
      (ThemeMode.light, Brightness.light, false, AppThemes.light),
      (ThemeMode.light, Brightness.dark, false, AppThemes.light),
      (ThemeMode.light, Brightness.dark, true, AppThemes.lightHighContrast),
      (ThemeMode.dark, Brightness.light, false, AppThemes.dark),
      (ThemeMode.dark, Brightness.dark, false, AppThemes.dark),
      (ThemeMode.dark, Brightness.light, true, AppThemes.darkHighContrast),
    ];
    for (final (mode, platform, highContrast, expected) in cases) {
      test('$mode, phone $platform, high contrast $highContrast', () {
        expect(
          pickTheme(
            mode: mode,
            platformBrightness: platform,
            highContrast: highContrast,
          ),
          same(expected),
        );
      });
    }
  });

  group('the four themes', () {
    test('are four different themes', () {
      expect(themes.values.toSet(), hasLength(4));
    });

    test('high contrast themes use a higher contrast level than normal', () {
      expect(
        Palette.highContrastLevel,
        greaterThan(Palette.normalContrastLevel),
      );
    });

    for (final MapEntry(key: name, value: theme) in themes.entries) {
      group(name, () {
        test('is Material 3, with padded targets and standard density', () {
          // Rules R8.4 and R8.12 of docs/step-5/research/uiux.md.
          expect(theme.useMaterial3, isTrue);
          expect(theme.materialTapTargetSize, MaterialTapTargetSize.padded);
          expect(theme.visualDensity, VisualDensity.standard);
        });

        test('carries the field sizes and the warning levels', () {
          expect(theme.extension<FieldSizes>(), same(FieldSizes.standard));
          expect(theme.extension<WarningLevelColours>(), isNotNull);
        });

        test('has no text style under the minimum size, and none thin', () {
          // Rules R2.7, R2.8 and R8.20: no text under 12 sp, no Thin or Light
          // weight. The sizes are added to the theme by `Theme.of`, from the
          // geometry of the script; the five languages of the application use
          // the Latin one (finding F8.35: "englishLike", "such as English,
          // French").
          final t = ThemeData.localize(
            theme,
            theme.typography.geometryThemeFor(ScriptCategory.englishLike),
          ).textTheme;
          final styles = [
            t.displayLarge,
            t.displayMedium,
            t.displaySmall,
            t.headlineLarge,
            t.headlineMedium,
            t.headlineSmall,
            t.titleLarge,
            t.titleMedium,
            t.titleSmall,
            t.bodyLarge,
            t.bodyMedium,
            t.bodySmall,
            t.labelLarge,
            t.labelMedium,
            t.labelSmall,
          ];
          for (final style in styles) {
            expect(style, isNotNull);
            expect(
              style!.fontSize,
              greaterThanOrEqualTo(FieldSizes.standard.minimumTextSize),
            );
            expect(
              (style.fontWeight ?? FontWeight.normal).value,
              greaterThanOrEqualTo(FontWeight.normal.value),
            );
          }
        });

        test('the three warning levels differ by their icon', () {
          // REQUIREMENTS.md, "Warning levels": "there are three levels, info
          // (in blue for example), warning (in orange) and critical warning
          // (in red)". Rule R2.5: each level has its own icon shape, so it is
          // never told by colour alone.
          final levels = theme.extension<WarningLevelColours>()!;
          expect(levels.all.map((l) => l.icon).toSet(), hasLength(3));
        });
      });
    }

    test('a level keeps the same icon in every theme', () {
      final icons = {
        for (final theme in themes.values)
          [
            for (final level in theme.extension<WarningLevelColours>()!.all)
              level.icon.codePoint,
          ].join(','),
      };
      expect(icons, hasLength(1));
    });

    // Default P14: "one fixed palette on every phone". A test host has no
    // wallpaper colours, so a build cannot show that the phone is ignored:
    // the proof is the tests below: the scheme made only of the
    // constants of Palette, and no source of dynamic colour in the project.
    test('the scheme is made only of the constants of Palette', () {
      for (final MapEntry(key: name, value: theme) in themes.entries) {
        final highContrast = name.contains('high contrast');
        expect(
          theme.colorScheme,
          ColorScheme.fromSeed(
            seedColor: Palette.seed,
            brightness: theme.brightness,
            dynamicSchemeVariant: Palette.schemeVariant,
            contrastLevel: highContrast
                ? Palette.highContrastLevel
                : Palette.normalContrastLevel,
          ),
          reason: name,
        );
      }
    });

    test('no package of the project reads the colours of the phone', () {
      final lock = File('pubspec.lock').readAsStringSync();
      final yaml = File('pubspec.yaml').readAsStringSync();
      for (final text in [lock, yaml]) {
        expect(text, isNot(contains('dynamic_color')));
      }
    });

    test(
      'no file of lib/ takes a colour scheme from an image or the phone',
      () {
        final sources = Directory('lib')
            .listSync(recursive: true)
            .whereType<File>()
            .where((f) => f.path.endsWith('.dart'));
        for (final file in sources) {
          final text = file.readAsStringSync();
          for (final call in [
            'fromImageProvider',
            'DynamicColorBuilder',
            'CorePalette',
          ]) {
            expect(text, isNot(contains(call)), reason: file.path);
          }
        }
      },
    );

    test('building a theme twice gives the same colour scheme', () {
      for (final brightness in Brightness.values) {
        for (final highContrast in [false, true]) {
          final a = buildTheme(
            brightness: brightness,
            highContrast: highContrast,
          );
          final b = buildTheme(
            brightness: brightness,
            highContrast: highContrast,
          );
          expect(a.colorScheme, b.colorScheme);
        }
      }
    });
  });

  group('FieldSizes', () {
    test('copyWith changes only what it is given', () {
      const s = FieldSizes.standard;
      expect(s.copyWith(), isA<FieldSizes>());
      final c = s.copyWith(runScreenTouchTarget: 1);
      expect(c.runScreenTouchTarget, 1);
      expect(c.minimumTouchTarget, s.minimumTouchTarget);
      expect(c.finalButtonMinimumHeight, s.finalButtonMinimumHeight);
      expect(c.touchTargetSpacing, s.touchTargetSpacing);
      expect(c.opposedActionSpacing, s.opposedActionSpacing);
      expect(c.minimumTextSize, s.minimumTextSize);
      expect(c.runScreenTextSize, s.runScreenTextSize);
    });

    test('lerp switches at the middle and ignores a missing other', () {
      const s = FieldSizes.standard;
      final o = s.copyWith(minimumTextSize: 1);
      expect(s.lerp(o, 0.4), same(s));
      expect(s.lerp(o, 0.6), same(o));
      expect(s.lerp(null, 0.6), same(s));
    });
  });

  group('WarningLevelColours', () {
    final light = AppThemes.light.extension<WarningLevelColours>()!;
    final dark = AppThemes.dark.extension<WarningLevelColours>()!;

    test('copyWith changes only what it is given', () {
      final c = light.copyWith(info: dark.info);
      expect(c.info, same(dark.info));
      expect(c.warning, same(light.warning));
      expect(c.critical, same(light.critical));
      final d = light.copyWith(warning: dark.warning, critical: dark.critical);
      expect(d.warning, same(dark.warning));
      expect(d.critical, same(dark.critical));
    });

    test('lerp mixes the colours and switches the icon at the middle', () {
      final half = light.lerp(dark, 0.5);
      expect(
        half.info.container,
        Color.lerp(light.info.container, dark.info.container, 0.5),
      );
      expect(
        half.critical.onContainer,
        Color.lerp(light.critical.onContainer, dark.critical.onContainer, 0.5),
      );
      expect(
        half.warning.accent,
        Color.lerp(light.warning.accent, dark.warning.accent, 0.5),
      );
      expect(half.info.icon, dark.info.icon);
      expect(light.lerp(dark, 0).info.icon, light.info.icon);
      expect(light.lerp(null, 0.5), same(light));
    });
  });
}
