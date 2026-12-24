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

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:universal_ccr_checklist/app.dart';
import 'package:universal_ccr_checklist/core/log/app_log.dart';
import 'package:universal_ccr_checklist/data/settings/settings_store.dart';
import 'package:universal_ccr_checklist/data/settings/shell_choices.dart';
import 'package:universal_ccr_checklist/data/settings/shell_settings.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/theme/app_theme.dart';
import 'package:universal_ccr_checklist/ui/disclaimer/disclaimer_screen.dart';
import 'package:universal_ccr_checklist/ui/disclaimer/disclaimer_view_model.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';

import 'support/app_fixtures.dart';

// The wiring of the settings of the shell into the application: the theme
// and the language chosen drive MaterialApp, a change applies at once and is
// kept for the next start, and nothing is shown before they are read
// (decisions D40 (m) and D43 (b) to (i)). These tests prepare the proof of
// "the possibility to select dark/light/system mode" and of the language of
// the settings (REQUIREMENTS.md, "Checklists", the settings): the settings
// screen, which a diver uses to choose, proves them (decision D43 (af)).

/// Finds the home screen on stage, where the diver could see it.
final Finder _home = find.byType(HomeScreen);

/// Finds the disclaimer.
final Finder _disclaimer = find.byType(DisclaimerScreen);

/// Test fixture: a store whose reads of a text wait until [answer] is
/// called; every other read answers at once.
class _SlowTextStore extends InMemorySettingsStore {
  _SlowTextStore([super.initial]);

  final Completer<void> _gate = Completer<void>();

  void answer() => _gate.complete();

  @override
  Future<String?> readString(SettingKey key) async {
    await _gate.future;
    return super.readString(key);
  }
}

/// Test fixture: a store whose reads of a text never answer.
class _SilentTextStore extends InMemorySettingsStore {
  _SilentTextStore([super.initial]);

  @override
  Future<String?> readString(SettingKey key) => Completer<String?>().future;
}

/// A store where the disclaimer is skipped, holding [values] too.
InMemorySettingsStore _skipped([Map<SettingKey, Object> values = const {}]) =>
    InMemorySettingsStore({...storeWithDisclaimerSkipped().values, ...values});

/// The settings of the shell of the running application.
ShellSettings _shell(WidgetTester tester) =>
    tester.element(find.byType(MaterialApp)).read<ShellSettings>();

/// The colours of the screen shown: the home screen, else the disclaimer.
ColorScheme _colours(WidgetTester tester) =>
    Theme.of(tester.element(_home.evaluate().isEmpty ? _disclaimer : _home))
        .colorScheme;

/// The texts of [code], read from the generated translation files.
AppLocalizations _texts(String code) => lookupAppLocalizations(Locale(code));

/// The language the application shows, checked on the disclaimer.
void _expectDisclaimerIn(String code) {
  expect(_disclaimer, findsOneWidget);
  expect(find.text(_texts(code).disclaimerText), findsOneWidget);
}

/// The language the application shows, checked on the home screen.
void _expectHomeIn(String code) {
  expect(_home, findsOneWidget);
  expect(find.text(_texts(code).homeDraftNotice), findsOneWidget);
}

/// Sets the language of the phone for this test.
void _phoneIn(WidgetTester tester, List<String> codes) {
  tester.platformDispatcher.localesTestValue = [
    for (final code in codes) Locale(code),
  ];
}

void main() {
  setUp(() {
    // Every test starts with the phone in English, and puts it back.
    addTearDown(() {
      TestWidgetsFlutterBinding.instance.platformDispatcher
        ..clearLocalesTestValue()
        ..clearPlatformBrightnessTestValue()
        ..clearAccessibilityFeaturesTestValue();
    });
  });

  group('the theme chosen drives the theme of the application (prepares '
      'the proof of "the possibility to select dark/light/system mode", '
      'decision D43 (af))', () {
    for (final choice in ThemeChoice.values) {
      for (final brightness in Brightness.values) {
        for (final highContrast in [false, true]) {
          testWidgets('${choice.name}, phone ${brightness.name}, high '
              'contrast $highContrast: the theme of the home screen is the '
              'one picked for them, high contrast following the phone', (
            tester,
          ) async {
            tester.platformDispatcher.platformBrightnessTestValue = brightness;
            tester.platformDispatcher.accessibilityFeaturesTestValue =
                FakeAccessibilityFeatures(highContrast: highContrast);
            await startApp(
              tester,
              _skipped({
                if (choice.storageName case final String word)
                  SettingKey.themeMode: word,
              }),
            );
            expect(_home, findsOneWidget);
            expect(
              _colours(tester),
              pickTheme(
                mode: choice.themeMode,
                platformBrightness: brightness,
                highContrast: highContrast,
              ).colorScheme,
            );
          });
        }
      }
    }

    testWidgets('a theme chosen while the application runs applies at once, '
        'and is kept for the next start', (tester) async {
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
      final store = _skipped();
      await startApp(tester, store);
      expect(_colours(tester), AppThemes.light.colorScheme);

      expect(await _shell(tester).chooseTheme(ThemeChoice.dark), isTrue);
      await tester.pumpAndSettle();
      expect(_home, findsOneWidget);
      expect(_colours(tester), AppThemes.dark.colorScheme);

      await startApp(tester, store);
      expect(_shell(tester).theme, ThemeChoice.dark);
      expect(_colours(tester), AppThemes.dark.colorScheme);

      expect(await _shell(tester).chooseTheme(ThemeChoice.phone), isTrue);
      await tester.pumpAndSettle();
      expect(_colours(tester), AppThemes.light.colorScheme);
      await startApp(tester, store);
      expect(_colours(tester), AppThemes.light.colorScheme);
      expect(store.values, storeWithDisclaimerSkipped().values);
    });

    testWidgets('with the theme of the phone, a change of the phone applies '
        'at once; with a theme chosen, it does not', (tester) async {
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
      await startApp(tester, _skipped());
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      await tester.pumpAndSettle();
      expect(_colours(tester), AppThemes.dark.colorScheme);

      await startApp(tester, _skipped({SettingKey.themeMode: 'light'}));
      expect(_colours(tester), AppThemes.light.colorScheme);
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
      await tester.pumpAndSettle();
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      await tester.pumpAndSettle();
      expect(_colours(tester), AppThemes.light.colorScheme);
    });
  });

  group('the language chosen drives the language of the application '
      '(prepares the proof of the language of the settings, decision D43 '
      '(af))', () {
    for (final choice in LanguageChoice.values.skip(1)) {
      testWidgets('${choice.name} kept, with the phone in another language: '
          'the disclaimer and the home screen are in ${choice.name}', (
        tester,
      ) async {
        final code = choice.storageName!;
        _phoneIn(tester, [code == 'de' ? 'fr' : 'de']);
        await startApp(
          tester,
          InMemorySettingsStore({SettingKey.language: code}),
        );
        _expectDisclaimerIn(code);
        await tapAccept(tester, label: _texts(code).disclaimerAccept);
        _expectHomeIn(code);
      });
    }

    testWidgets('a language chosen while the application runs applies at '
        'once, "the language of the phone" gives the phone\'s again, and the '
        'choice is kept for the next start', (tester) async {
      _phoneIn(tester, ['de']);
      final store = _skipped({SettingKey.language: 'fr'});
      await startApp(tester, store);
      _expectHomeIn('fr');

      expect(
        await _shell(tester).chooseLanguage(LanguageChoice.spanish),
        isTrue,
      );
      await tester.pumpAndSettle();
      _expectHomeIn('es');

      await startApp(tester, store);
      _expectHomeIn('es');

      expect(await _shell(tester).chooseLanguage(LanguageChoice.phone), isTrue);
      await tester.pumpAndSettle();
      _expectHomeIn('de');
      expect(store.values, storeWithDisclaimerSkipped().values);

      await startApp(tester, store);
      _expectHomeIn('de');
    });

    testWidgets('a language chosen on the disclaimer applies to it at once', (
      tester,
    ) async {
      await startApp(tester, InMemorySettingsStore());
      _expectDisclaimerIn('en');
      await _shell(tester).chooseLanguage(LanguageChoice.polish);
      await tester.pumpAndSettle();
      _expectDisclaimerIn('pl');
    });

    // Decision D40 (m): "a change applies at once, also when the phone
    // changes its language while the application runs". REQUIREMENTS.md,
    // "Languages": "The application follows the language of the phone."
    testWidgets('with "the language of the phone", a change of the phone\'s '
        'language while the application runs applies at once; with a '
        'language chosen, it does not (decision D40 (m))', (tester) async {
      _phoneIn(tester, ['fr']);
      await startApp(tester, _skipped());
      _expectHomeIn('fr');
      _phoneIn(tester, ['de']);
      await tester.pumpAndSettle();
      _expectHomeIn('de');

      await startApp(tester, _skipped({SettingKey.language: 'fr'}));
      _expectHomeIn('fr');
      _phoneIn(tester, ['es']);
      await tester.pumpAndSettle();
      _expectHomeIn('fr');
    });

    // REQUIREMENTS.md, "Languages": "English by default"; Arnaud's answer to
    // U12: "Yes, English is the default."
    testWidgets('with "the language of the phone" and the phone in a '
        'language the application does not have, it is in English', (
      tester,
    ) async {
      // Test fixture: a language the application does not have.
      _phoneIn(tester, ['ja']);
      await startApp(tester, InMemorySettingsStore());
      _expectDisclaimerIn('en');
    });

    testWidgets('a kept language that this version does not know follows the '
        'phone, with a warning in the log (engineering choice, decision D43 '
        '(d))', (tester) async {
      _phoneIn(tester, ['fr']);
      final log = RecordingLog();
      // Test fixture: the code of a language the application does not have.
      final store = InMemorySettingsStore({SettingKey.language: 'it'});
      await startApp(tester, store, log: log);
      _expectDisclaimerIn('fr');
      expect(log.entries.single.level, LogLevel.warning);
      expect(store.values, {SettingKey.language: 'it'});
    });

    testWidgets('a language forced by a test wins over the language chosen '
        '(decision D43 (c))', (tester) async {
      await startApp(
        tester,
        InMemorySettingsStore({SettingKey.language: 'fr'}),
        locale: const Locale('pl'),
      );
      _expectDisclaimerIn('pl');
    });
  });

  testWidgets('a dismissed notice on translations stays dismissed after a '
      'change of language, by the settings or by the phone, and after a new '
      'start (decision D40 (m))', (tester) async {
    _phoneIn(tester, ['fr']);
    final store = _skipped();
    await startApp(tester, store);
    expect(_shell(tester).translationNoticeDismissed, isFalse);
    expect(await _shell(tester).dismissTranslationNotice(), isTrue);
    await _shell(tester).chooseLanguage(LanguageChoice.spanish);
    await tester.pumpAndSettle();
    expect(_shell(tester).translationNoticeDismissed, isTrue);
    await _shell(tester).chooseLanguage(LanguageChoice.phone);
    _phoneIn(tester, ['pl']);
    await tester.pumpAndSettle();
    expect(_shell(tester).translationNoticeDismissed, isTrue);

    await startApp(tester, store);
    expect(_shell(tester).translationNoticeDismissed, isTrue);
    expect(store.values, {
      ...storeWithDisclaimerSkipped().values,
      SettingKey.translationNoticeDismissed: true,
    });
  });

  group('the first frame waits for the theme and the language (decision D43 '
      '(b))', () {
    testWidgets('while they are read nothing of the application is shown, '
        'then the disclaimer shows in the language and the theme kept', (
      tester,
    ) async {
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
      final store = _SlowTextStore({
        SettingKey.themeMode: 'dark',
        SettingKey.language: 'de',
      });
      await tester.pumpWidget(
        UniversalCcrChecklistApp(
          settings: store,
          data: FixedApplicationData(),
          log: RecordingLog(),
        ),
      );
      await tester.pump();
      expect(_disclaimer, findsNothing);
      expect(_home, findsNothing);
      expect(find.byType(Text), findsNothing);

      store.answer();
      await tester.pumpAndSettle();
      _expectDisclaimerIn('de');
      expect(_colours(tester), AppThemes.dark.colorScheme);
    });

    testWidgets('with the disclaimer skipped, the home screen does not show '
        'before they are read', (tester) async {
      final store = _SlowTextStore({
        ...storeWithDisclaimerSkipped().values,
        SettingKey.language: 'es',
      });
      await tester.pumpWidget(
        UniversalCcrChecklistApp(
          settings: store,
          data: FixedApplicationData(),
          log: RecordingLog(),
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(_home, findsNothing);
      expect(find.byType(Text), findsNothing);

      store.answer();
      await tester.pumpAndSettle();
      _expectHomeIn('es');
    });

    // Here the end of the load changes neither the theme nor the language of
    // MaterialApp, so only the cover itself can see that the load ended.
    for (final skipped in [false, true]) {
      testWidgets('with the theme and the language kept as those of the phone '
          '(the defaults) and read after the disclaimer, the '
          '${skipped ? 'home screen' : 'disclaimer'} shows once they are '
          'read', (tester) async {
        final store = _SlowTextStore(
          skipped ? storeWithDisclaimerSkipped().values : const {},
        );
        await tester.pumpWidget(
          UniversalCcrChecklistApp(
            settings: store,
            data: FixedApplicationData(),
            log: RecordingLog(),
          ),
        );
        await tester.pump();
        await tester.pump();
        // The disclaimer has its answer; the theme and the language not yet.
        expect(
          tester
              .element(find.byType(MaterialApp))
              .read<DisclaimerViewModel>()
              .status,
          skipped ? DisclaimerStatus.accepted : DisclaimerStatus.mustAccept,
        );
        expect(_shell(tester).loaded, isFalse);
        expect(find.byType(Text), findsNothing);

        store.answer();
        await tester.pumpAndSettle();
        expect(_shell(tester).loaded, isTrue);
        expect(_shell(tester).theme, ThemeChoice.phone);
        expect(_shell(tester).language, LanguageChoice.phone);
        if (skipped) {
          _expectHomeIn('en');
        } else {
          _expectDisclaimerIn('en');
        }
      });
    }

    testWidgets('a read that does not answer within the time limit shows the '
        'disclaimer at the limit, in the language and the theme of the '
        'phone', (tester) async {
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      _phoneIn(tester, ['fr']);
      // Test fixture: a time limit.
      const limit = Duration(seconds: 1);
      final log = RecordingLog();
      await tester.pumpWidget(
        UniversalCcrChecklistApp(
          settings: _SilentTextStore({
            SettingKey.themeMode: 'light',
            SettingKey.language: 'de',
          }),
          data: FixedApplicationData(),
          log: log,
          settingsReadTimeLimit: limit,
        ),
      );
      await tester.pump(limit - const Duration(milliseconds: 1));
      expect(find.byType(Text), findsNothing);
      await tester.pump(const Duration(milliseconds: 1));
      await tester.pumpAndSettle();
      _expectDisclaimerIn('fr');
      expect(_colours(tester), AppThemes.dark.colorScheme);
      expect(log.entries, hasLength(2));
      for (final entry in log.entries) {
        expect(entry.level, LogLevel.warning);
        expect(entry.message, contains('time limit'));
      }
    });
  });

  testWidgets('nothing is written at start', (tester) async {
    for (final values in <Map<SettingKey, Object>>[
      {},
      storeWithDisclaimerSkipped().values,
      {
        SettingKey.themeMode: 'dark',
        SettingKey.language: 'pl',
        SettingKey.translationNoticeDismissed: true,
      },
      // Test fixtures: words this version does not know.
      {SettingKey.themeMode: 'fixture', SettingKey.language: 'fixture'},
    ]) {
      final store = InMemorySettingsStore(values);
      await startApp(tester, store);
      expect(store.values, values);
    }
  });
}
