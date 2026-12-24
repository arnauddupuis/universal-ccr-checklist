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

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/app.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/ui/disclaimer/disclaimer_view_model.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';

import '../support/app_fixtures.dart';

/// What one language must show. Test fixtures only, never shipped.
class _Expected {
  const _Expected(
    this.backButtonTooltip,
    this.disclaimerText,
    this.doNotShow,
    this.accept,
  );

  /// The tooltip of material_ui's back button, copied from
  /// material_ui 1.12.0, lib/src/l10n/material_<code>.arb, key
  /// "backButtonTooltip".
  final String backButtonTooltip;

  /// The text of the disclaimer. For English, the text of TX1 of
  /// docs/content/app-texts.md, which begins with the sentence of
  /// REQUIREMENTS.md, line 11; for the other languages, the draft
  /// translations of lib/l10n/app_<code>.arb, key "disclaimerText", copied
  /// here (not validated by Arnaud).
  final String disclaimerText;

  /// The label of the box. For English, the words of REQUIREMENTS.md, line
  /// 11 (a "Do not show anymore" checkbox); for the other languages, the
  /// draft translations of key "disclaimerDoNotShowAgain".
  final String doNotShow;

  /// The label of the button. For English, the word of REQUIREMENTS.md,
  /// line 11 (an "Accept" button); for the other languages, the draft
  /// translations of key "disclaimerAccept".
  final String accept;
}

/// The version of the disclaimer text that the texts of [_languages] are.
/// When a text of the disclaimer changes, change it there, raise
/// `disclaimerTextVersion`, and set this to the new version. Test fixture.
const int _versionOfTheseDisclaimerTexts = 2;

/// PLAT-13. REQUIREMENTS.md, "Languages": "English by default, with translations for
/// French, Spanish, German and Polish."
const Map<String, _Expected> _languages = <String, _Expected>{
  'en': _Expected(
    'Back',
    // The text of TX1 of docs/content/app-texts.md (a draft: Arnaud has not
    // validated it), whose first statement is the sentence of REQUIREMENTS.md,
    // line 11 (INT-06, INT-07).
    '$requiredDisclaimerSentence Your life is in danger if a checklist is '
        'not completed correctly. The application warns of an out-of-range '
        'or failed item and records it; a critical warning does not prevent '
        'finishing a checklist. Whether you dive your unit or not is your '
        'responsibility.',
    requiredDoNotShowLabel,
    requiredAcceptLabel,
  ),
  'fr': _Expected(
    'Retour',
    "L'application ne remplace pas les procédures du fabricant ni une "
        'formation adéquate au recycleur. Votre vie est en danger si une '
        "checklist n'est pas complétée correctement. L'application avertit "
        "d'un élément hors limites ou en échec et l'enregistre ; un "
        "avertissement critique n'empêche pas de terminer une checklist. "
        'Plonger ou non avec votre recycleur relève de votre responsabilité.',
    'Ne plus afficher',
    'Accepter',
  ),
  'es': _Expected(
    'Atrás',
    'La aplicación no sustituye los procedimientos del fabricante ni una '
        'formación adecuada en rebreather. Su vida está en peligro si una '
        'lista de comprobación no se completa correctamente. La aplicación '
        'advierte de un elemento fuera de rango o fallido y lo registra; una '
        'advertencia crítica no impide terminar una lista de comprobación. '
        'Bucear o no con su equipo es su responsabilidad.',
    'No volver a mostrar',
    'Aceptar',
  ),
  'de': _Expected(
    'Zurück',
    'Die Anwendung ersetzt weder die Verfahren des Herstellers noch eine '
        'angemessene Rebreather-Ausbildung. Ihr Leben ist in Gefahr, wenn '
        'eine Checkliste nicht korrekt durchgeführt wird. Die Anwendung warnt '
        'vor einem Punkt außerhalb des Bereichs oder einem fehlgeschlagenen '
        'Punkt und zeichnet ihn auf; eine kritische Warnung verhindert nicht, '
        'dass eine Checkliste abgeschlossen wird. Ob Sie mit Ihrem Gerät '
        'tauchen oder nicht, liegt in Ihrer Verantwortung.',
    'Nicht mehr anzeigen',
    'Akzeptieren',
  ),
  'pl': _Expected(
    'Wstecz',
    'Aplikacja nie zastępuje procedur producenta ani właściwego szkolenia '
        'z obsługi rebreathera. Twoje życie jest zagrożone, jeśli lista '
        'kontrolna nie zostanie wykonana poprawnie. Aplikacja ostrzega o '
        'elemencie poza zakresem lub niezaliczonym i zapisuje go; ostrzeżenie '
        'krytyczne nie uniemożliwia zakończenia listy kontrolnej. Za to, czy '
        'nurkujesz ze swoim rebreatherem, czy nie, odpowiadasz Ty.',
    'Nie pokazuj ponownie',
    'Akceptuj',
  ),
};

/// A language that material_ui has and the application does not (material_ui
/// 1.12.0 ships lib/src/l10n/material_ja.arb). Test fixture.
const Locale _unsupported = Locale('ja');

/// Opens a page with an app bar on the application's own navigator, above
/// the home screen, so that material_ui draws its back button.
Future<void> _openPageWithBackButton(WidgetTester tester) async {
  final BuildContext context = tester.element(find.byType(HomeScreen));
  Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (context) => Scaffold(appBar: AppBar())),
  );
  await tester.pumpAndSettle();
}

/// Checks that the running application, started on the disclaimer, speaks
/// [expected]: its own texts on the disclaimer, then the texts of
/// material_ui above the home screen.
Future<void> _expectLanguage(WidgetTester tester, _Expected expected) async {
  // PLAT-24. REQUIREMENTS.md, "Name": "the application is called "Universal CCR
  // Checklist"", in every language.
  expect(find.text(applicationName), findsOneWidget);
  final BuildContext context = tester.element(find.byType(Scaffold));
  expect(AppLocalizations.of(context).applicationName, applicationName);
  expect(find.text(expected.disclaimerText), findsOneWidget);
  expect(find.text(expected.doNotShow), findsOneWidget);
  await tapAccept(tester, label: expected.accept);
  expect(find.byType(HomeScreen), findsOneWidget);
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
      await startApp(
        tester,
        InMemorySettingsStore(),
        locale: Locale(language.key),
      );
      await _expectLanguage(tester, language.value);
    });

    // PLAT-36. REQUIREMENTS.md, "Languages": "The application follows the
    // language of the phone." (Arnaud's answer to U1, 2026-12-05.)
    testWidgets('the application follows a device set to ${language.key}', (
      tester,
    ) async {
      tester.platformDispatcher.localesTestValue = <Locale>[
        Locale(language.key),
      ];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      await startApp(tester, InMemorySettingsStore());
      await _expectLanguage(tester, language.value);
    });
  }

  // PLAT-13. REQUIREMENTS.md, "Languages": "English by default"; Arnaud's
  // answer to U12, 2026-12-05: "Yes, English is the default."
  testWidgets('a device in an unsupported language gets English', (
    tester,
  ) async {
    tester.platformDispatcher.localesTestValue = <Locale>[_unsupported];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await startApp(tester, InMemorySettingsStore());
    await _expectLanguage(tester, _languages['en']!);
  });

  testWidgets('an unsupported chosen language falls back to English', (
    tester,
  ) async {
    await startApp(tester, InMemorySettingsStore(), locale: _unsupported);
    await _expectLanguage(tester, _languages['en']!);
  });

  test('the disclaimer texts are those of the version the application '
      'keeps with "Do not show anymore"', () {
    expect(disclaimerTextVersion, _versionOfTheseDisclaimerTexts);
    for (final MapEntry(key: code, value: expected) in _languages.entries) {
      expect(
        lookupAppLocalizations(Locale(code)).disclaimerText,
        expected.disclaimerText,
        reason:
            'a disclaimer text changed: raise disclaimerTextVersion '
            '(lib/ui/disclaimer/disclaimer_view_model.dart)',
      );
    }
  });

  test('the texts a diver reads differ from the English ones in the four '
      'other languages', () {
    final english = lookupAppLocalizations(const Locale('en'));
    for (final code in ['fr', 'es', 'de', 'pl']) {
      final texts = lookupAppLocalizations(Locale(code));
      expect(texts.disclaimerText, isNot(english.disclaimerText));
      expect(
        texts.disclaimerDoNotShowAgain,
        isNot(english.disclaimerDoNotShowAgain),
      );
      expect(texts.disclaimerAccept, isNot(english.disclaimerAccept));
      expect(texts.brokenPartMessage, isNot(english.brokenPartMessage));
      // REQUIREMENTS.md, "Name": the name is the same in every language.
      expect(texts.applicationName, applicationName);
    }
  });

  testWidgets('the application uses the delegates of material_ui, not the '
      'generated list (docs/step-5/research/build-test.md, section 2.1)', (
    tester,
  ) async {
    await startApp(tester, InMemorySettingsStore());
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
