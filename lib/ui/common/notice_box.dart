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

import '../../data/format/format_model.dart' show WarningLevel;
import '../../l10n/app_localizations.dart';
import '../../theme/warning_level_colours.dart';

/// The word of [level], which starts the text of every warning of that
/// level (rules R2.5 and R3.20 of docs/step-5/research/uiux.md: a level is
/// never told by colour alone). REQUIREMENTS.md, "Warning levels": "there
/// are three levels, info (in blue for example), warning (in orange) and
/// critical warning (in red)".
String levelWord(AppLocalizations texts, WarningLevel level) => switch (level) {
  WarningLevel.info => texts.warningLevelInfo,
  WarningLevel.warning => texts.warningLevelWarning,
  WarningLevel.critical => texts.warningLevelCritical,
};

/// The style of a level of the format, from the theme.
WarningLevelStyle levelStyle(BuildContext context, WarningLevel level) {
  final colours = Theme.of(context).extension<WarningLevelColours>()!;
  return switch (level) {
    WarningLevel.info => colours.info,
    WarningLevel.warning => colours.warning,
    WarningLevel.critical => colours.critical,
  };
}

/// The icon of a neutral box: a shape that differs from the icons of the
/// three levels, so that "cannot be judged" is never read as a level (rule
/// R2.5 of docs/step-5/research/uiux.md).
const IconData neutralIcon = Icons.help_outline;

/// One box of text that the diver reads as a whole: a warning of a level,
/// a notice in the colours of a level, or a neutral line.
///
/// With a [style] (`levelStyle`, or `WarningLevelColours.info` ...), it is
/// drawn as `WarningLevelColours` asks: the container of the level, a band
/// of 4 dp in its accent on the start side, its icon, and the text in
/// `bodyLarge` in its text colour (rules R2.4 to R2.6, R8.20). The caller
/// puts the word of the level in [text] when the box is a warning (rule
/// R3.20; a level is never told by colour alone).
///
/// With no [style], it is neutral: the grey of the theme, an outline, and
/// the icon [neutralIcon], with no colour of a level (rule R5.28: each
/// colour has one meaning; decision D43 (o)).
///
/// The box is one node for the screen reader, whose label is [text] (rule
/// R3.21). An [action] (a button) goes under the text.
class NoticeBox extends StatelessWidget {
  /// A box saying [text], in [style] or neutral.
  const NoticeBox({
    super.key,
    required this.text,
    this.style,
    this.action,
    this.margin = const EdgeInsets.fromLTRB(16, 0, 16, 8),
  });

  /// What it says.
  final String text;

  /// The colours and the icon of a level, or null for a neutral box.
  final WarningLevelStyle? style;

  /// A button under the text, or null.
  final Widget? action;

  /// Around the box.
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final level = style;
    final textColour = level?.onContainer ?? scheme.onSurface;
    final band = BorderSide(color: level?.accent ?? scheme.outline, width: 4);
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: level?.container ?? scheme.surfaceContainerHigh,
        border: level == null
            ? Border(
                left: band,
                top: BorderSide(color: scheme.outline),
                right: BorderSide(color: scheme.outline),
                bottom: BorderSide(color: scheme.outline),
              )
            : Border(left: band),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MergeSemantics(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ExcludeSemantics(
                  child: Icon(
                    level?.icon ?? neutralIcon,
                    color: level?.accent ?? scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    text,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: textColour,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (action != null)
            Align(alignment: AlignmentDirectional.centerEnd, child: action),
        ],
      ),
    );
  }
}
