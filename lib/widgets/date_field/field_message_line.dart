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

import '../../ui/common/notice_box.dart' show neutralIcon;

/// The look of every message under a field, in one place (decision D56
/// (c)): the message of a form that says what is missing (`FieldMessage`
/// of lib/ui/units/units_parts.dart) and the error under a date field
/// (`DateFieldMessage`, in the shared date field and in the manufacture date
/// field) are drawn by it, so that they look the same.
///
/// A neutral line: the icon of the neutral notices ([neutralIcon]) in the
/// colour of the text, [iconSize] wide, [iconGap] from the text, and the
/// text in the body style of the forms (`bodyLarge`) in that colour, never
/// in the red of the critical level (decision D44 (ad); rule R5.28 of
/// docs/step-5/research/uiux.md: each colour has one meaning), on as many
/// lines as it needs (rule R2.9: no clipped text). It stands at the left
/// edge of its field: the space around it ([padding]) is given by the
/// screen for a form, by the field for a date.
///
/// It says nothing to a screen reader by itself beyond its text: the icon is
/// not read. Whoever puts it decides how its text is read (with the field,
/// as a live region).
class FieldMessageLine extends StatelessWidget {
  /// Says [text].
  const FieldMessageLine({super.key, required this.text});

  /// What the message says.
  final String text;

  /// The size of its icon: the size of the icons of the theme (Material 3).
  static const double iconSize = 24;

  /// The space between its icon and its text.
  static const double iconGap = 8;

  /// The space around a message under a field of a form: the margin of the
  /// fields of the screen on both sides, and the space under it. The date
  /// fields stand in that same margin, so that their error starts where the
  /// message of a form starts.
  static const EdgeInsets padding = EdgeInsets.fromLTRB(16, 0, 16, 8);

  /// The style of its text: the body of the forms, in the colour of the
  /// text of the theme.
  static TextStyle? textStyle(BuildContext context) {
    final theme = Theme.of(context);
    return theme.textTheme.bodyLarge?.copyWith(
      color: theme.colorScheme.onSurface,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colour = Theme.of(context).colorScheme.onSurface;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: Icon(neutralIcon, color: colour, size: iconSize),
        ),
        const SizedBox(width: iconGap),
        Expanded(child: Text(text, style: textStyle(context))),
      ],
    );
  }
}
