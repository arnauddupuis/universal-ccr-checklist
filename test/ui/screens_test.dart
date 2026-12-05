import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/settings/settings_store.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/theme/app_theme.dart';
import 'package:universal_ccr_checklist/ui/disclaimer/disclaimer_screen.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';

import '../support/app_fixtures.dart';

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

/// The two screens of the shell, and how to reach each one.
final Map<String, ({Type screen, bool accepted})> _screens = {
  'disclaimer': (screen: DisclaimerScreen, accepted: false),
  'home': (screen: HomeScreen, accepted: true),
};

/// A store in which the disclaimer was accepted with the box ticked, or not.
InMemorySettingsStore _store({required bool accepted}) => InMemorySettingsStore(
  accepted ? {SettingKey.disclaimerDoNotShowAgain: true} : const {},
);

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

void main() {
  for (final theme in _themes) {
    for (final MapEntry(key: name, value: screen) in _screens.entries) {
      testWidgets('$name screen, ${theme.name} theme: the theme of the phone '
          'is used, and the accessibility guidelines are met', (tester) async {
        _askFor(tester, theme);
        final semantics = tester.ensureSemantics();
        await startApp(tester, _store(accepted: screen.accepted));
        expect(find.byType(screen.screen), findsOneWidget);

        final context = tester.element(find.byType(screen.screen));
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
    testWidgets('${locale.languageCode}: at 200% text size on a small phone, '
        'the disclaimer does not overflow, scrolls, and "Accept" is reached '
        'and opens the home screen, which does not overflow either', (
      tester,
    ) async {
      _smallPhoneAtLargestText(tester);
      final texts = lookupAppLocalizations(locale);
      await startApp(tester, _store(accepted: false), locale: locale);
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
