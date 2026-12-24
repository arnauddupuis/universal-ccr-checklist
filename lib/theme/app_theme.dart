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

import 'package:material_ui/material_ui.dart';

import 'field_sizes.dart';
import 'palette.dart';
import 'warning_level_colours.dart';

/// The four themes of the application: light and dark, each in a normal and a
/// high contrast version (plan, "Technical choices", row "UI toolkit"; rule
/// R8.5 of `docs/step-5/research/uiux.md`).
///
/// Give them to `MaterialApp` as `theme`, `darkTheme`, `highContrastTheme` and
/// `highContrastDarkTheme`, or pick one with [pickTheme].
///
/// Obligations of the run screen (milestone M5). Default P14 asks "7:1 on the
/// run screen", and rule R2.2 of `docs/step-5/research/uiux.md` names its
/// text: "the text of the steps, the entered values, the printed limits, the
/// warning texts and the timer digits". The tests of `test/theme` hold only
/// colour pairs of the themes; they cannot see a screen. So:
///
/// - Text of the run screen may be drawn only:
///   - in `onSurface` or `onSurfaceVariant`, over `surface` or one of the
///     five `surfaceContainer` colours (`surfaceContainerLowest` to
///     `surfaceContainerHighest`);
///   - in [WarningLevelStyle.onContainer], over the container of its own
///     level.
///
///   These are the pairs that the tests hold to 7:1.
/// - Text of the run screen is never drawn:
///   - over `surfaceDim` or `surfaceBright` (held to 4.5:1 only);
///   - in `secondary` (held to 4.5:1 only);
///   - in `error`: a text field draws its error text and its label in error
///     state in `colorScheme.error` by default (material_ui 1.12.0,
///     `input_decorator.dart` lines 6073 and 6097), and the tests hold `error`
///     to 4.5:1 only. Until Arnaud answers on the palette, the run screen
///     does not draw text in the error colour: its fields override the
///     error style, or show the message another way;
///   - in [WarningLevelStyle.accent], which is not a text colour.
/// - The border of a control on the run screen is never drawn in
///   `outlineVariant`, which is decorative: rule R2.3 asks 3:1 for "the
///   border of a number field" and the tests do not hold `outlineVariant` to
///   it. Use `outline`.
/// - Milestone M5 adds a screen-level contrast check at 7:1 in the four
///   themes: rule R8.10, `CustomMinimumContrastGuideline` with
///   `minimumRatio: 7`, together with the guidelines of rule R8.9.
abstract final class AppThemes {
  /// The light theme.
  static final ThemeData light = buildTheme(
    brightness: Brightness.light,
    highContrast: false,
  );

  /// The dark theme.
  static final ThemeData dark = buildTheme(
    brightness: Brightness.dark,
    highContrast: false,
  );

  /// The light theme used when the phone asks for high contrast.
  static final ThemeData lightHighContrast = buildTheme(
    brightness: Brightness.light,
    highContrast: true,
  );

  /// The dark theme used when the phone asks for high contrast.
  static final ThemeData darkHighContrast = buildTheme(
    brightness: Brightness.dark,
    highContrast: true,
  );
}

/// Builds one of the four themes from the fixed [Palette].
///
/// The result is Material 3 (rule R8.4), keeps padded tap targets and the
/// standard density on every platform (rule R8.12), raises the smallest text
/// style to [FieldSizes.minimumTextSize], and carries the [FieldSizes] and
/// [WarningLevelColours] extensions.
///
/// Rule R8.20 says "No text style under 12 logical pixels at the default text
/// size: `labelSmall` (11) is not used". This differs from the letter of the
/// rule: `labelSmall` is raised to 12 rather than left unused, because a
/// Material 3 widget of material_ui can still use it by default (the label
/// of `Badge`: its Material 3 defaults take `textTheme.labelSmall`). The
/// test of R8.20 ("finds no `fontSize` under 12") is met.
ThemeData buildTheme({
  required Brightness brightness,
  required bool highContrast,
}) {
  final colorScheme = ColorScheme.fromSeed(
    seedColor: Palette.seed,
    brightness: brightness,
    dynamicSchemeVariant: Palette.schemeVariant,
    contrastLevel: highContrast
        ? Palette.highContrastLevel
        : Palette.normalContrastLevel,
  );
  final warnings = Palette.warningsFor(
    brightness: brightness,
    highContrast: highContrast,
  );
  const sizes = FieldSizes.standard;
  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    visualDensity: VisualDensity.standard,
    textTheme: TextTheme(
      labelSmall: TextStyle(fontSize: sizes.minimumTextSize),
    ),
    extensions: [sizes, warnings],
  );
}

/// Picks the theme to show.
///
/// [mode] is the setting of the diver: system, light or dark (REQUIREMENTS.md,
/// "Checklists": "the possibility to select dark/light/system mode"; default
/// P14: the theme follows the phone by default). [platformBrightness] and
/// [highContrast] are what the phone asks for, as given by
/// `MediaQuery.platformBrightnessOf` and `MediaQuery.highContrastOf`.
ThemeData pickTheme({
  required ThemeMode mode,
  required Brightness platformBrightness,
  required bool highContrast,
}) {
  final dark = switch (mode) {
    ThemeMode.system => platformBrightness == Brightness.dark,
    ThemeMode.light => false,
    ThemeMode.dark => true,
  };
  if (dark) {
    return highContrast ? AppThemes.darkHighContrast : AppThemes.dark;
  }
  return highContrast ? AppThemes.lightHighContrast : AppThemes.light;
}
