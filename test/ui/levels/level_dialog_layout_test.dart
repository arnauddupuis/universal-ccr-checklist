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

// The dialog of a number of the editor of the levels, and the question
// before leaving it, in the four themes with the four guidelines of
// flutter_test and a contrast of 4.5:1 for each of its texts, and at the
// largest text of Android on a small phone in the five languages, with no
// overflow and no text cut (rules R2.9, R8.9, R8.13 of
// docs/step-5/research/uiux.md; default P14 of the plan). It does what
// test/ui/screens_test.dart does for a screen, on the dialog alone: the
// barrier under a dialog dims the screen beneath it on purpose, and the
// texts of that screen are not read through it. Every value is a TEST
// FIXTURE.
import 'dart:async';

import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/navigation/routes/settings_routes.dart';
import 'package:universal_ccr_checklist/theme/app_theme.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';
import 'package:universal_ccr_checklist/ui/levels/level_dialog.dart';

import '../../support/app_fixtures.dart';
import 'level_fixtures.dart';

typedef _Theme = (String, Brightness, bool, ThemeData);

final List<_Theme> _themes = [
  ('light', Brightness.light, false, AppThemes.light),
  ('dark', Brightness.dark, false, AppThemes.dark),
  ('light high contrast', Brightness.light, true, AppThemes.lightHighContrast),
  ('dark high contrast', Brightness.dark, true, AppThemes.darkHighContrast),
];

/// The two states: the dialog with a message, and the question above it.
final Map<String, Future<void> Function(WidgetTester)> _states = {
  'the dialog with a message': (tester) async {
    await _openDialog(tester, 2);
    await tester.enterText(find.byKey(const Key('levelNumber')), '9.123');
    await tester.tap(find.byKey(const Key('levelSave')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('levelDialogMessage')), findsOneWidget);
  },
  'the question before leaving': (tester) async {
    await _openDialog(tester, 1);
    await tester.enterText(find.byKey(const Key('levelNumber')), '5');
    await tester.pump();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('levelLeave')), findsOneWidget);
  },
};

Future<void> _openDialog(WidgetTester tester, int id) async {
  unawaited(SettingsRoutes.openLevels(tester.element(find.byType(HomeScreen))));
  await tester.pumpAndSettle();
  final button = find.descendant(
    of: find.byKey(ValueKey('level:$id')),
    matching: find.byKey(const Key('levelChange')),
  );
  await tester.ensureVisible(button);
  await tester.pumpAndSettle();
  await tester.tap(button);
  await tester.pumpAndSettle();
  expect(find.byType(LevelDialog), findsOneWidget);
}

/// The two opposed buttons of each state.
final Map<String, (Key, Key)> _buttons = {
  'the dialog with a message': (
    const Key('levelCancel'),
    const Key('levelSave'),
  ),
  'the question before leaving': (
    const Key('levelStay'),
    const Key('levelLeave'),
  ),
};

/// The dialog on top.
Finder _top() => find.byType(AlertDialog).last;

void _expectNoTextCut(WidgetTester tester) {
  for (final element
      in find
          .descendant(of: _top(), matching: find.byType(RichText))
          .evaluate()) {
    final paragraph = element.renderObject! as RenderParagraph;
    final text = paragraph.text.toPlainText();
    expect(paragraph.didExceedMaxLines, isFalse, reason: '"$text" is cut');
    expect(
      paragraph.size.height,
      greaterThanOrEqualTo(
        paragraph.getMinIntrinsicHeight(paragraph.size.width) - 0.5,
      ),
      reason: '"$text" is cut in height',
    );
  }
}

/// [first] and [second] are 24 dp or more apart, in the direction in
/// which they stand one after the other.
void _expectApart(WidgetTester tester, Key first, Key second) {
  final a = tester.getRect(find.byKey(first));
  final b = tester.getRect(find.byKey(second));
  final stacked = a.bottom <= b.top || b.bottom <= a.top;
  final gap = stacked
      ? (b.top >= a.bottom ? b.top - a.bottom : a.top - b.bottom)
      : (b.left >= a.right ? b.left - a.right : a.left - b.right);
  expect(
    gap,
    greaterThanOrEqualTo(24),
    reason: '${stacked ? 'stacked' : 'side by side'}: $a and $b',
  );
}

void main() {
  for (final (name, brightness, highContrast, theme) in _themes) {
    for (final MapEntry(key: state, value: open) in _states.entries) {
      testWidgets('$state, $name theme: the guidelines are met, and every '
          'text of the dialog has a contrast of 4.5:1', (tester) async {
        tester.platformDispatcher.platformBrightnessTestValue = brightness;
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            FakeAccessibilityFeatures(highContrast: highContrast);
        addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
        final semantics = tester.ensureSemantics();
        await startApp(
          tester,
          storeWithDisclaimerSkipped(),
          data: fixtureLevelsData(),
        );
        await open(tester);
        expect(Theme.of(tester.element(_top())).colorScheme, theme.colorScheme);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(
          tester,
          meetsGuideline(
            CustomMinimumContrastGuideline(
              finder: find.descendant(of: _top(), matching: find.byType(Text)),
              minimumRatio: 4.5,
            ),
          ),
        );
        semantics.dispose();
      });
    }
  }

  for (final MapEntry(key: state, value: open) in _states.entries) {
    testWidgets('$state, at the text size of the phone: the two opposed '
        'buttons stand 24 dp or more apart (rule R1.5; decision D56 (d))', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await startApp(
        tester,
        storeWithDisclaimerSkipped(),
        data: fixtureLevelsData(),
      );
      await open(tester);
      final (first, second) = _buttons[state]!;
      _expectApart(tester, first, second);
    });
  }

  for (final locale in AppLocalizations.supportedLocales) {
    for (final MapEntry(key: state, value: open) in _states.entries) {
      testWidgets('$state, ${locale.languageCode}: at 200% text size on a '
          'small phone, nothing overflows and no text of the dialog is cut, '
          'from its top to its end; the two opposed buttons stand 24 dp or '
          'more apart (rule R1.5; decision D56 (d))', (tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await startApp(
          tester,
          storeWithDisclaimerSkipped(),
          data: fixtureLevelsData(),
          locale: locale,
        );
        await open(tester);
        expect(tester.takeException(), isNull);
        _expectNoTextCut(tester);
        final scrollable = find
            .descendant(of: _top(), matching: find.byType(Scrollable))
            .first;
        for (var step = 0; step < 40; step++) {
          final position = tester.state<ScrollableState>(scrollable).position;
          if (position.pixels >= position.maxScrollExtent) break;
          position.jumpTo(
            (position.pixels + 200).clamp(0, position.maxScrollExtent),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          _expectNoTextCut(tester);
        }
        // The two opposed buttons stay 24 dp apart: side by side, or
        // stacked by the large text (rule R1.5; decision D56 (d)).
        final (first, second) = _buttons[state]!;
        _expectApart(tester, first, second);
        // The buttons of the dialog are whole on the screen.
        for (final button
            in find
                .descendant(
                  of: _top(),
                  matching: find.byType(ButtonStyleButton),
                )
                .evaluate()) {
          final rect = tester.getRect(find.byWidget(button.widget));
          expect(rect.top, greaterThanOrEqualTo(0));
          expect(rect.bottom, lessThanOrEqualTo(640));
        }
      });
    }
  }
}
