import 'package:material_ui/material_ui.dart';

/// How one warning level is drawn: its colours and its icon.
///
/// REQUIREMENTS.md, "Warning levels": "there are three levels, info (in blue
/// for example), warning (in orange) and critical warning (in red)".
///
/// A level is never told by colour alone (rule R2.5 of
/// `docs/step-5/research/uiux.md`): each level has its own icon shape, and the
/// caller writes the name of the level next to it. This class holds no text:
/// the name of the level comes from the translations.
///
/// Following rule R2.6, the message of a warning is drawn in [onContainer],
/// a text colour as dark (or as light) as the normal text of the theme, and
/// the hue of the level is carried by [accent]: the icon and a band or an
/// outline.
@immutable
class WarningLevelStyle {
  /// Creates the style of one level.
  const WarningLevelStyle({
    required this.container,
    required this.onContainer,
    required this.accent,
    required this.icon,
  });

  /// Background of the area that shows a warning of this level.
  final Color container;

  /// Colour of the text drawn on [container]. It reaches the contrast of the
  /// run screen (rule R2.2), since warnings are shown in place under a step.
  final Color onContainer;

  /// The hue of the level (blue, orange or red): the icon, and a band or an
  /// outline of the warning area. It stands out from [container] and from the
  /// surface of the theme (rule R2.3).
  final Color accent;

  /// The icon of the level. The three levels have three different shapes
  /// (rules R2.5 and R5.28).
  final IconData icon;

  /// Mixes two styles, for the animation between two themes. The icon is not
  /// mixed: it switches at the middle.
  static WarningLevelStyle lerp(
    WarningLevelStyle a,
    WarningLevelStyle b,
    double t,
  ) {
    return WarningLevelStyle(
      container: Color.lerp(a.container, b.container, t)!,
      onContainer: Color.lerp(a.onContainer, b.onContainer, t)!,
      accent: Color.lerp(a.accent, b.accent, t)!,
      icon: t < 0.5 ? a.icon : b.icon,
    );
  }
}

/// The styles of the three warning levels, as an extension of the theme.
///
/// Read them with `Theme.of(context).extension<WarningLevelColours>()!`.
/// The rules that decide which level a value raises belong to milestone M3;
/// this class only says how each level looks, so it has one field per level
/// and no enum of its own.
@immutable
class WarningLevelColours extends ThemeExtension<WarningLevelColours> {
  /// Creates the styles of the three levels.
  const WarningLevelColours({
    required this.info,
    required this.warning,
    required this.critical,
  });

  /// The info level (blue).
  final WarningLevelStyle info;

  /// The warning level (orange).
  final WarningLevelStyle warning;

  /// The critical warning level (red).
  final WarningLevelStyle critical;

  /// The three styles, in the order info, warning, critical.
  List<WarningLevelStyle> get all => [info, warning, critical];

  @override
  WarningLevelColours copyWith({
    WarningLevelStyle? info,
    WarningLevelStyle? warning,
    WarningLevelStyle? critical,
  }) {
    return WarningLevelColours(
      info: info ?? this.info,
      warning: warning ?? this.warning,
      critical: critical ?? this.critical,
    );
  }

  @override
  WarningLevelColours lerp(
    covariant ThemeExtension<WarningLevelColours>? other,
    double t,
  ) {
    if (other is! WarningLevelColours) {
      return this;
    }
    return WarningLevelColours(
      info: WarningLevelStyle.lerp(info, other.info, t),
      warning: WarningLevelStyle.lerp(warning, other.warning, t),
      critical: WarningLevelStyle.lerp(critical, other.critical, t),
    );
  }
}
