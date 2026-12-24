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

// The shared bar of the screens (lib/ui/common/screen_bar.dart): its title
// wraps and the bar grows with the size of the text, so that no title is cut
// at the largest text size on a small phone (decision D53 (g)); the home
// screen shows the name under the icon. Engineering of the frame, but for
// the one test of PLAT-25. Every other value is a TEST FIXTURE.
import 'dart:async';

import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/app.dart' show applicationName;
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/navigation/app_navigation.dart';
import 'package:universal_ccr_checklist/theme/app_theme.dart';
import 'package:universal_ccr_checklist/ui/common/screen_bar.dart';
import 'package:universal_ccr_checklist/ui/disclaimer/disclaimer_screen.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';
import 'package:universal_ccr_checklist/ui/units/new_unit_screen.dart';

import '../../support/app_fixtures.dart';

/// A phone 360 dp wide, with the text at [scale].
void _phone(WidgetTester tester, double scale) {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

RenderParagraph _paragraph(WidgetTester tester, Finder text) =>
    tester.renderObject<RenderParagraph>(
      find.descendant(of: text, matching: find.byType(RichText)),
    );

/// The title [title] of the bar of the screen [screen]: whole, on [lines]
/// lines or more, inside its bar, above the body.
void _expectWholeTitle(
  WidgetTester tester,
  Type screen,
  String title, {
  int lines = 1,
}) {
  final bar = find.descendant(
    of: find.byType(screen),
    matching: find.byType(ScreenBar),
  );
  final text = find.descendant(of: bar, matching: find.text(title));
  expect(text, findsOneWidget, reason: title);
  final paragraph = _paragraph(tester, text);
  expect(paragraph.didExceedMaxLines, isFalse, reason: title);
  expect(
    paragraph.size.height,
    greaterThanOrEqualTo(
      paragraph.getMinIntrinsicHeight(paragraph.size.width) - 0.5,
    ),
    reason: title,
  );
  final lineHeight = paragraph.getMinIntrinsicHeight(double.infinity);
  expect(
    paragraph.size.height,
    greaterThanOrEqualTo(lines * lineHeight - 0.5),
    reason: '$title on $lines lines or more',
  );
  final barRect = tester.getRect(bar);
  final textRect = tester.getRect(text);
  expect(barRect.contains(textRect.topLeft), isTrue, reason: title);
  expect(
    textRect.bottom,
    lessThanOrEqualTo(barRect.bottom),
    reason: '$title inside its bar',
  );
  // The body is in the safe area of the screen; the bar keeps its own,
  // with no bottom.
  final body = tester.getRect(
    find.descendant(
      of: find.byType(screen),
      matching: find.byWidgetPredicate((w) => w is SafeArea && w.bottom),
    ),
  );
  expect(body.top, greaterThanOrEqualTo(barRect.bottom - 0.5));
}

void main() {
  test('PLAT-25: the title of the home screen is the name under the icon, '
      'in every language', () {
    for (final locale in AppLocalizations.supportedLocales) {
      // PLAT-25. REQUIREMENTS.md, "Name": "The name under the icon is "CCR
      // Checklist"."
      expect(lookupAppLocalizations(locale).homeTitle, 'CCR Checklist');
      // The full name stays the name of the application (PLAT-24).
      expect(lookupAppLocalizations(locale).applicationName, applicationName);
    }
  });

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('${locale.languageCode}: at 200% on a phone 360 dp wide, the '
        'titles of the home screen, of a screen with a button back and of the '
        'disclaimer wrap, whole, and their bar grows', (tester) async {
      _phone(tester, 2);
      final texts = lookupAppLocalizations(locale);

      await startApp(tester, InMemorySettingsStore(), locale: locale);
      // The full name, where the application presents itself.
      _expectWholeTitle(
        tester,
        DisclaimerScreen,
        texts.applicationName,
        lines: 2,
      );
      expect(find.byType(BackButton), findsNothing);
      await tapAccept(tester, label: texts.disclaimerAccept);

      _expectWholeTitle(tester, HomeScreen, texts.homeTitle, lines: 2);
      expect(
        tester.getSize(find.byType(ScreenBar)).height,
        greaterThan(kToolbarHeight),
      );

      unawaited(
        AppNavigation.openNewUnit(tester.element(find.byType(HomeScreen))),
      );
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(NewUnitScreen),
          matching: find.byType(BackButton),
        ),
        findsOneWidget,
      );
      _expectWholeTitle(tester, NewUnitScreen, texts.homeAddUnit);
      expect(tester.takeException(), isNull);
    });
  }

  for (final scale in [1.0, 2.0]) {
    testWidgets('at ${scale * 100}%, a short title on one line: the bar is '
        'as tall as a bar of material_ui at 100%, and taller at 200%: its '
        'height follows the size of the text', (tester) async {
      _phone(tester, scale);
      // Test fixture: a short title (the font of the tests draws each letter
      // as a square as wide as the size of the text).
      const title = 'Fixture';
      await tester.pumpWidget(
        MaterialApp(
          theme: AppThemes.light,
          home: const Scaffold(
            appBar: ScreenBar(title: title),
            body: SafeArea(child: SizedBox.expand()),
          ),
        ),
      );
      final height = tester.getSize(find.byType(ScreenBar)).height;
      if (scale == 1) {
        expect(height, kToolbarHeight);
      } else {
        expect(height, greaterThan(kToolbarHeight));
      }
      _expectWholeTitle(tester, Scaffold, title);
    });
  }

  testWidgets('the title of the bar is a header that names the route for a '
      'screen reader, as the bar of material_ui made it', (tester) async {
    final semantics = tester.ensureSemantics();
    // Test fixture: a title.
    const title = 'Fixture';
    await tester.pumpWidget(
      MaterialApp(
        theme: AppThemes.light,
        home: const Scaffold(
          appBar: ScreenBar(title: title, titleKey: Key('fixtureTitle')),
          body: SafeArea(child: SizedBox.expand()),
        ),
      ),
    );
    expect(
      tester.getSemantics(find.byKey(const Key('fixtureTitle'))),
      isSemantics(label: title, isHeader: true, namesRoute: true),
    );
    semantics.dispose();
  });

  testWidgets('a long title with a button back and an action wraps on as '
      'many lines as it needs, and nothing is cut', (tester) async {
    _phone(tester, 2);
    // Test fixture: a title that takes many lines at 200%.
    const title = 'Fixture title of a screen';
    await tester.pumpWidget(
      MaterialApp(
        theme: AppThemes.light,
        home: const SizedBox.shrink(),
        onGenerateRoute: (settings) => MaterialPageRoute<void>(
          builder: (context) => Scaffold(
            appBar: ScreenBar(
              title: title,
              actions: [
                IconButton(
                  tooltip: 'fixture',
                  onPressed: () {},
                  icon: const Icon(Icons.settings_outlined),
                ),
              ],
            ),
            body: const SafeArea(child: SizedBox.expand()),
          ),
        ),
      ),
    );
    unawaited(
      tester
          .state<NavigatorState>(find.byType(Navigator))
          .pushNamed<void>('/fixture'),
    );
    await tester.pumpAndSettle();
    expect(find.byType(BackButton), findsOneWidget);
    _expectWholeTitle(tester, Scaffold, title, lines: 4);
    expect(tester.takeException(), isNull);
  });
}
