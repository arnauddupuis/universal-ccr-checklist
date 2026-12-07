// Every screen of the application, in each state of its case
// (test/ui/screen_cases/): the theme of the phone in the four themes with
// the four guidelines of flutter_test and a contrast of 4.5:1 for every
// text; and the largest text of Android on a small phone in the five
// languages, with no overflow from the top of the screen to its end. Each
// area adds its cases to its own file; this file runs them all.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/theme/app_theme.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';

import '../support/app_fixtures.dart';
import 'screen_cases/screen_case.dart';
import 'screen_cases/settings_cases.dart';
import 'screen_cases/shell_cases.dart';
import 'screen_cases/units_cases.dart';

/// One of the four themes, as the phone asks for it.
class _ThemeCase {
  const _ThemeCase(this.name, this.brightness, this.highContrast, this.theme);
  final String name;
  final Brightness brightness;
  final bool highContrast;
  final ThemeData theme;
}

final List<_ThemeCase> _themes = [
  _ThemeCase('light', Brightness.light, false, AppThemes.light),
  _ThemeCase('dark', Brightness.dark, false, AppThemes.dark),
  _ThemeCase(
    'light high contrast',
    Brightness.light,
    true,
    AppThemes.lightHighContrast,
  ),
  _ThemeCase(
    'dark high contrast',
    Brightness.dark,
    true,
    AppThemes.darkHighContrast,
  ),
];

/// Every case of every area.
final List<ScreenCase> _cases = [
  ...shellCases,
  ...settingsCases,
  ...unitsCases,
];

/// Asks the phone for [theme].
void _askFor(WidgetTester tester, _ThemeCase theme) {
  tester.platformDispatcher.platformBrightnessTestValue = theme.brightness;
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      FakeAccessibilityFeatures(highContrast: theme.highContrast);
  addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
}

/// A small phone at the largest text size of Android (rule R8.13 of
/// docs/step-5/research/uiux.md: "widget tests on a small phone size (for
/// example 360x640 dp) with textScaleFactorTestValue = 2.0 report no
/// overflow"; default P14: "text follows the phone's size up to 200%").
void _smallPhoneAtLargestText(WidgetTester tester) {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = 2;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

/// Starts the application in [screenCase] and brings its screen up.
Future<void> _open(
  WidgetTester tester,
  ScreenCase screenCase, {
  Locale? locale,
}) async {
  await startApp(
    tester,
    screenCase.store(),
    data: screenCase.data(),
    locale: locale,
    settle: screenCase.settle,
  );
  final open = screenCase.open;
  if (open != null) await open(tester);
  expect(find.byType(screenCase.screen), findsOneWidget);
}

/// Scrolls every scrollable of the screen to its end, one step at a time,
/// so that every part of it is built and laid out.
Future<void> _scrollToTheEnd(
  WidgetTester tester, {
  required bool settle,
}) async {
  final scrollables = find.byType(Scrollable);
  for (var i = 0; i < scrollables.evaluate().length; i++) {
    final scrollable = scrollables.at(i);
    for (var step = 0; step < 60; step++) {
      final position = tester.state<ScrollableState>(scrollable).position;
      if (position.pixels >= position.maxScrollExtent) break;
      await tester.drag(scrollable, const Offset(0, -300));
      if (settle) {
        await tester.pumpAndSettle();
      } else {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(tester.takeException(), isNull);
    }
  }
}

void main() {
  test('every area gives cases, and every case has its own name', () {
    expect(shellCases, isNotEmpty);
    final names = [for (final c in _cases) c.name];
    expect(names.toSet(), hasLength(names.length));
  });

  for (final theme in _themes) {
    for (final screenCase in _cases) {
      testWidgets('${screenCase.name}, ${theme.name} theme: the theme of the '
          'phone is used, and the accessibility guidelines are met', (
        tester,
      ) async {
        _askFor(tester, theme);
        final semantics = tester.ensureSemantics();
        await _open(tester, screenCase);

        final context = tester.element(find.byType(screenCase.screen));
        expect(Theme.of(context).colorScheme, theme.theme.colorScheme);

        // Rule R8.9 of docs/step-5/research/uiux.md: the four guidelines of
        // flutter_test on every screen.
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        // Default P14 of the plan: "contrast of at least 4.5:1 everywhere",
        // also for large text, which textContrastGuideline lets pass at 3:1
        // (rule R8.10).
        await expectLater(
          tester,
          meetsGuideline(
            CustomMinimumContrastGuideline(
              finder: find.byType(Text),
              minimumRatio: 4.5,
            ),
          ),
        );
        semantics.dispose();
      });
    }
  }

  for (final locale in AppLocalizations.supportedLocales) {
    for (final screenCase in _cases) {
      testWidgets('${screenCase.name}, ${locale.languageCode}: at 200% text '
          'size on a small phone, nothing overflows from the top of the '
          'screen to its end', (tester) async {
        _smallPhoneAtLargestText(tester);
        await _open(tester, screenCase, locale: locale);
        expect(tester.takeException(), isNull);
        await _scrollToTheEnd(tester, settle: screenCase.settle);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('${locale.languageCode}: at 200% text size on a small phone, '
        'the disclaimer scrolls, and "Accept" is reached whole and opens the '
        'home screen', (tester) async {
      _smallPhoneAtLargestText(tester);
      final texts = lookupAppLocalizations(locale);
      await startApp(tester, InMemorySettingsStore(), locale: locale);
      expect(tester.takeException(), isNull);
      expect(find.text(texts.disclaimerText), findsOneWidget);

      final button = find.widgetWithText(FilledButton, texts.disclaimerAccept);
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      // The whole button is on the screen once scrolled to.
      final rect = tester.getRect(button);
      expect(rect.top, greaterThanOrEqualTo(0));
      expect(rect.bottom, lessThanOrEqualTo(640));

      await tapAccept(tester, label: texts.disclaimerAccept);
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
