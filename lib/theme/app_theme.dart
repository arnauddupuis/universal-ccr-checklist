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
/// On the run screen, text is drawn only in `onSurface` or `onSurfaceVariant`
/// over `surface` or a `surfaceContainer` colour (not `surfaceDim` nor
/// `surfaceBright`), or in
/// [WarningLevelStyle.onContainer] over its container: these are the pairs that
/// the tests hold to 7:1 (rule R2.2, default P14).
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
/// style to [FieldSizes.minimumTextSize] (rule R8.20), and carries the
/// [FieldSizes] and [WarningLevelColours] extensions.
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
