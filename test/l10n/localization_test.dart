import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/app.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';

/// What one language must show. Test fixtures only, never shipped.
class _Expected {
  const _Expected(this.backButtonTooltip, this.wiringCheck);

  /// The tooltip of material_ui's back button, copied from
  /// material_ui 1.12.0, lib/src/l10n/material_<code>.arb, key
  /// "backButtonTooltip".
  final String backButtonTooltip;

  /// The placeholder sentence of lib/l10n/app_<code>.arb, key "wiringCheck".
  final String wiringCheck;
}

/// REQUIREMENTS.md, "Languages": "English by default, with translations for
/// French, Spanish, German and Polish."
const Map<String, _Expected> _languages = <String, _Expected>{
  'en': _Expected('Back', 'The translations are wired.'),
  'fr': _Expected('Retour', 'Les traductions sont branchées.'),
  'es': _Expected('Atrás', 'Las traducciones están conectadas.'),
  'de': _Expected('Zurück', 'Die Übersetzungen sind eingebunden.'),
  'pl': _Expected('Wstecz', 'Tłumaczenia są podłączone.'),
};

/// A language that material_ui has and the application does not (material_ui
/// 1.12.0 ships lib/src/l10n/material_ja.arb). Test fixture.
const Locale _unsupported = Locale('ja');

/// Opens a page with an app bar on the application's own navigator, so that
/// material_ui draws its back button.
Future<void> _openPageWithBackButton(WidgetTester tester) async {
  final BuildContext context = tester.element(find.byType(Scaffold));
  Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (context) => Scaffold(appBar: AppBar())),
  );
  await tester.pumpAndSettle();
}

/// Checks that the running application speaks [expected].
Future<void> _expectLanguage(WidgetTester tester, _Expected expected) async {
  // REQUIREMENTS.md, "Name": "the application is called "Universal CCR
  // Checklist"", in every language.
  expect(find.text(applicationName), findsOneWidget);
  final BuildContext context = tester.element(find.byType(Scaffold));
  expect(AppLocalizations.of(context).applicationName, applicationName);
  expect(AppLocalizations.of(context).wiringCheck, expected.wiringCheck);
  await _openPageWithBackButton(tester);
  expect(find.byTooltip(expected.backButtonTooltip), findsOneWidget);
}

void main() {
  test('the application has exactly the five languages, English first', () {
    // English first: Flutter falls back to the first supported locale.
    expect(
      AppLocalizations.supportedLocales.map((locale) => locale.languageCode),
      orderedEquals(<String>['en', 'de', 'es', 'fr', 'pl']),
    );
    expect(
      AppLocalizations.supportedLocales
          .map((locale) => locale.languageCode)
          .toSet(),
      _languages.keys.toSet(),
    );
  });

  for (final MapEntry<String, _Expected> language in _languages.entries) {
    testWidgets('the application starts in ${language.key} when asked', (
      tester,
    ) async {
      await tester.pumpWidget(
        UniversalCcrChecklistApp(locale: Locale(language.key)),
      );
      await tester.pumpAndSettle();
      await _expectLanguage(tester, language.value);
    });

    testWidgets('the application follows a device set to ${language.key}', (
      tester,
    ) async {
      tester.platformDispatcher.localesTestValue = <Locale>[
        Locale(language.key),
      ];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      await tester.pumpWidget(const UniversalCcrChecklistApp());
      await tester.pumpAndSettle();
      await _expectLanguage(tester, language.value);
    });
  }

  testWidgets('a device in an unsupported language gets English', (
    tester,
  ) async {
    tester.platformDispatcher.localesTestValue = <Locale>[_unsupported];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await tester.pumpWidget(const UniversalCcrChecklistApp());
    await tester.pumpAndSettle();
    await _expectLanguage(tester, _languages['en']!);
  });

  testWidgets('an unsupported chosen language falls back to English', (
    tester,
  ) async {
    await tester.pumpWidget(
      const UniversalCcrChecklistApp(locale: _unsupported),
    );
    await tester.pumpAndSettle();
    await _expectLanguage(tester, _languages['en']!);
  });

  testWidgets('the application uses the delegates of material_ui, not the '
      'generated list (docs/step-5/research/build-test.md, section 2.1)', (
    tester,
  ) async {
    await tester.pumpWidget(const UniversalCcrChecklistApp());
    final MaterialApp app = tester.widget<MaterialApp>(
      find.byType(MaterialApp),
    );
    final List<LocalizationsDelegate<dynamic>> used = app
        .localizationsDelegates!
        .toList();
    expect(used, contains(AppLocalizations.delegate));
    for (final LocalizationsDelegate<dynamic> delegate
        in GlobalMaterialLocalizations.delegates) {
      expect(used, contains(delegate));
    }
    // The generated list carries the Material delegate of flutter_localizations,
    // not the one of material_ui: this is what makes the check meaningful.
    expect(
      AppLocalizations.localizationsDelegates,
      isNot(contains(GlobalMaterialLocalizations.delegate)),
    );
    expect(used, orderedEquals(applicationLocalizationsDelegates));
  });
}
