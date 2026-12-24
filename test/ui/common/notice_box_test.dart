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

// How a box of the warnings is drawn (lib/ui/common/notice_box.dart): the
// band on its start side in the accent of its level, so that a level is
// told by its hue and its icon and its word together (rules R2.5, R2.6 of
// docs/step-5/research/uiux.md; decision D51 (j)), in the four themes; the
// neutral box in the grey of the theme. Engineering of the presentation;
// no requirement of REQUIREMENTS.md is proven here. The texts are TEST
// FIXTURES.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart'
    show WarningLevel;
import 'package:universal_ccr_checklist/theme/app_theme.dart';
import 'package:universal_ccr_checklist/theme/warning_level_colours.dart';
import 'package:universal_ccr_checklist/ui/common/notice_box.dart';

final Map<String, ThemeData> _themes = {
  'light': AppThemes.light,
  'dark': AppThemes.dark,
  'light high contrast': AppThemes.lightHighContrast,
  'dark high contrast': AppThemes.darkHighContrast,
};

Future<void> _show(WidgetTester tester, ThemeData theme, Widget box) =>
    tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Scaffold(body: box),
      ),
    );

Border _border(WidgetTester tester) {
  final container = tester.widget<Container>(
    find
        .descendant(
          of: find.byType(NoticeBox),
          matching: find.byType(Container),
        )
        .first,
  );
  return (container.decoration! as BoxDecoration).border! as Border;
}

void main() {
  for (final MapEntry(key: name, value: theme) in _themes.entries) {
    for (final level in WarningLevel.values) {
      testWidgets('$name theme, ${level.name}: the band, the icon and their '
          'colour are those of the level', (tester) async {
        late WarningLevelStyle style;
        await _show(
          tester,
          theme,
          Builder(
            builder: (context) {
              style = levelStyle(context, level);
              return NoticeBox(text: 'fixture', style: style);
            },
          ),
        );
        expect(
          style,
          same(switch (level) {
            WarningLevel.info => theme.extension<WarningLevelColours>()!.info,
            WarningLevel.warning =>
              theme.extension<WarningLevelColours>()!.warning,
            WarningLevel.critical =>
              theme.extension<WarningLevelColours>()!.critical,
          }),
        );
        final band = _border(tester).left;
        expect(band.color, style.accent);
        expect(band.width, 4);
        final icon = tester.widget<Icon>(find.byType(Icon));
        expect(icon.icon, style.icon);
        expect(icon.color, style.accent);
      });
    }

    testWidgets('$name theme, neutral: no colour of a level, the band in the '
        'outline of the theme, the neutral icon', (tester) async {
      await _show(tester, theme, const NoticeBox(text: 'fixture'));
      final colours = theme.extension<WarningLevelColours>()!;
      final band = _border(tester).left;
      expect(band.color, theme.colorScheme.outline);
      for (final style in [colours.info, colours.warning, colours.critical]) {
        expect(band.color, isNot(style.accent));
      }
      expect(tester.widget<Icon>(find.byType(Icon)).icon, neutralIcon);
    });
  }
}
