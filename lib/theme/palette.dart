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

import 'warning_level_colours.dart';

/// The one fixed palette of the application (default P14 of
/// `docs/step-5/plan.md`: "one fixed palette on every phone"). No colour is
/// taken from the wallpaper of the phone, so the blue, orange and red of the
/// warning levels are the same on every phone (rule R8.7 of
/// `docs/step-5/research/uiux.md`).
///
/// The scheme of the interface is grey ([schemeVariant] is monochrome): hue
/// is kept for the warning levels, so that each colour has one meaning
/// (rule R5.28), and a dark-on-light or light-on-dark interface holds up best
/// in a bright surround (finding F2.16, "darker accents, high-luminance-contrast
/// layouts").
///
/// The grey scheme is a proposal: it waits for Arnaud's answer to question
/// U5 of `docs/step-7/questions-for-arnaud.md`.
abstract final class Palette {
  /// The seed of the colour scheme. With [schemeVariant] monochrome only its
  /// presence matters: the scheme it gives is grey whatever its hue.
  static const Color seed = Color(0xFF000000);

  /// The variant of Material's colour scheme.
  static const DynamicSchemeVariant schemeVariant =
      DynamicSchemeVariant.monochrome;

  /// Contrast level of the normal themes: Material's standard level.
  ///
  /// Rule R8.8 leaves the high contrast of the normal themes to a test
  /// outdoors; the tests of `test/theme` check that this level already meets
  /// the 4.5:1 and 7:1 of default P14.
  static const double normalContrastLevel = 0;

  /// Contrast level of the two high contrast themes: Material's highest.
  ///
  /// Rule R8.8: "the high-contrast themes of R8.5 use `contrastLevel: 1.0`".
  static const double highContrastLevel = 1;

  /// The warning levels of the theme of [brightness], normal or high
  /// contrast.
  static WarningLevelColours warningsFor({
    required Brightness brightness,
    required bool highContrast,
  }) {
    return switch ((brightness, highContrast)) {
      (Brightness.light, false) => lightWarnings,
      (Brightness.light, true) => lightHighContrastWarnings,
      (Brightness.dark, false) => darkWarnings,
      (Brightness.dark, true) => darkHighContrastWarnings,
    };
  }

  /// Warning levels in the light theme.
  static const WarningLevelColours lightWarnings = WarningLevelColours(
    info: WarningLevelStyle(
      container: Color(0xFFE3F2FD),
      onContainer: Color(0xFF0B1A2B),
      accent: Color(0xFF0D47A1),
      icon: Icons.info,
    ),
    warning: WarningLevelStyle(
      container: Color(0xFFFFF3E0),
      onContainer: Color(0xFF2B1600),
      accent: Color(0xFFA64500),
      icon: Icons.warning,
    ),
    critical: WarningLevelStyle(
      container: Color(0xFFFFEBEE),
      onContainer: Color(0xFF2E0707),
      accent: Color(0xFFB71C1C),
      icon: Icons.report,
    ),
  );

  /// Warning levels in the light high contrast theme.
  static const WarningLevelColours lightHighContrastWarnings =
      WarningLevelColours(
        info: WarningLevelStyle(
          container: Color(0xFFF2F8FE),
          onContainer: Color(0xFF000000),
          accent: Color(0xFF003377),
          icon: Icons.info,
        ),
        warning: WarningLevelStyle(
          container: Color(0xFFFFF8EE),
          onContainer: Color(0xFF000000),
          accent: Color(0xFF7A3200),
          icon: Icons.warning,
        ),
        critical: WarningLevelStyle(
          container: Color(0xFFFFF4F5),
          onContainer: Color(0xFF000000),
          accent: Color(0xFF8B0000),
          icon: Icons.report,
        ),
      );

  /// Warning levels in the dark theme.
  static const WarningLevelColours darkWarnings = WarningLevelColours(
    info: WarningLevelStyle(
      container: Color(0xFF0A2540),
      onContainer: Color(0xFFF2F2F2),
      accent: Color(0xFF90CAF9),
      icon: Icons.info,
    ),
    warning: WarningLevelStyle(
      container: Color(0xFF3A2200),
      onContainer: Color(0xFFF2F2F2),
      accent: Color(0xFFFFB74D),
      icon: Icons.warning,
    ),
    critical: WarningLevelStyle(
      container: Color(0xFF3D0B0B),
      onContainer: Color(0xFFF2F2F2),
      accent: Color(0xFFFF8A80),
      icon: Icons.report,
    ),
  );

  /// Warning levels in the dark high contrast theme.
  static const WarningLevelColours darkHighContrastWarnings =
      WarningLevelColours(
        info: WarningLevelStyle(
          container: Color(0xFF00172E),
          onContainer: Color(0xFFFFFFFF),
          accent: Color(0xFFBBDEFB),
          icon: Icons.info,
        ),
        warning: WarningLevelStyle(
          container: Color(0xFF261600),
          onContainer: Color(0xFFFFFFFF),
          accent: Color(0xFFFFCC80),
          icon: Icons.warning,
        ),
        critical: WarningLevelStyle(
          container: Color(0xFF2A0505),
          onContainer: Color(0xFFFFFFFF),
          accent: Color(0xFFFFB4AB),
          icon: Icons.report,
        ),
      );
}
