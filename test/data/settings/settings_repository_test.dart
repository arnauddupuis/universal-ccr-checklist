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
import 'package:universal_ccr_checklist/core/log/app_log.dart';
import 'package:universal_ccr_checklist/data/settings/settings_repository.dart';
import 'package:universal_ccr_checklist/data/settings/settings_store.dart';
import 'package:universal_ccr_checklist/data/settings/shell_choices.dart';

import '../../support/app_fixtures.dart';

/// Test fixture: a store whose reads never answer.
class _SilentStore extends InMemorySettingsStore {
  _SilentStore([super.initial]);

  @override
  Future<int?> readInt(SettingKey key) => Completer<int?>().future;

  @override
  Future<String?> readString(SettingKey key) => Completer<String?>().future;

  @override
  Future<bool?> readBool(SettingKey key) => Completer<bool?>().future;
}

/// Test fixture: a store that reads but cannot write.
class _ReadOnlyStore extends InMemorySettingsStore {
  _ReadOnlyStore([super.initial]);

  Never _refuse() => throw StateError('fixture: cannot write');

  @override
  Future<void> writeString(SettingKey key, String value) async => _refuse();

  @override
  Future<void> writeBool(SettingKey key, bool value) async => _refuse();

  @override
  Future<void> remove(SettingKey key) async => _refuse();
}

/// Test fixture: a word that no choice has, which must never reach the log.
const String _unknownWord = 'fixture-word-of-a-later-version';

/// Whether [word] appears in an entry of [log]: its message or a field.
bool _logHolds(RecordingLog log, String word) => log.entries.any(
  (entry) =>
      entry.message.contains(word) ||
      entry.fields.any((field) => field.text.contains(word)),
);

void main() {
  late RecordingLog log;
  setUp(() => log = RecordingLog());

  SettingsRepository over(SettingsStore store, {Duration? readTimeLimit}) =>
      SettingsRepository(
        store: store,
        log: log,
        readTimeLimit: readTimeLimit ?? defaultSettingsReadTimeLimit,
      );

  test('the time limit of a read is the engineering default unless given', () {
    final repository = SettingsRepository(
      store: InMemorySettingsStore(),
      log: log,
    );
    expect(repository.readTimeLimit, defaultSettingsReadTimeLimit);
  });

  group('the version of the disclaimer text kept by "do not show '
      'anymore"', () {
    test('is null when never kept, so that the disclaimer is shown', () async {
      expect(
        await over(InMemorySettingsStore()).disclaimerDoNotShowForVersion(),
        isNull,
      );
      expect(log.entries, isEmpty);
    });

    test(
      'reads back what was kept, and is forgotten when null is kept',
      () async {
        final store = InMemorySettingsStore();
        final settings = over(store);
        // Test fixture: a version.
        expect(await settings.setDisclaimerDoNotShowForVersion(3), isTrue);
        expect(await settings.disclaimerDoNotShowForVersion(), 3);
        expect(await settings.setDisclaimerDoNotShowForVersion(null), isTrue);
        expect(await settings.disclaimerDoNotShowForVersion(), isNull);
        expect(store.values, isEmpty);
      },
    );

    test('is not taken from the boolean kept by the older code', () async {
      final store = InMemorySettingsStore({
        SettingKey.legacyDisclaimerDoNotShowAgain: true,
      });
      expect(await over(store).disclaimerDoNotShowForVersion(), isNull);
      expect(log.entries, isEmpty);
    });

    test('a store that fails reads as null, and is logged', () async {
      final store = storeWithDisclaimerSkipped()..failing = true;
      expect(await over(store).disclaimerDoNotShowForVersion(), isNull);
      expect(log.entries.single.level, LogLevel.warning);
      expect(log.entries.single.error, isA<StateError>());
    });

    test('a value of another type reads as null, and is logged', () async {
      final store = InMemorySettingsStore({
        SettingKey.disclaimerDoNotShowForVersion: 'fixture',
      });
      expect(await over(store).disclaimerDoNotShowForVersion(), isNull);
      expect(log.entries.single.error, isA<TypeError>());
    });

    test('a store that does not answer within the time limit reads as '
        'null, and is logged', () async {
      // Test fixture: a short time limit.
      const limit = Duration(milliseconds: 10);
      expect(
        await over(
          _SilentStore(),
          readTimeLimit: limit,
        ).disclaimerDoNotShowForVersion(),
        isNull,
      );
      expect(log.entries.single.level, LogLevel.warning);
      expect(log.entries.single.message, contains('time limit'));
    });

    test('a write that fails returns false, and is logged', () async {
      final store = InMemorySettingsStore()..failing = true;
      expect(await over(store).setDisclaimerDoNotShowForVersion(1), isFalse);
      expect(await over(store).setDisclaimerDoNotShowForVersion(null), isFalse);
      expect(log.entries, hasLength(2));
      expect(log.entries.first.level, LogLevel.warning);
      expect(log.entries.first.message, contains('Could not keep'));
    });
  });
  group('the theme and the language chosen (decision D40 (m), D43 (d) and '
      '(e))', () {
    test('absent, they read as the phone, and the notice on translations '
        'as not dismissed, with nothing logged', () async {
      final settings = over(InMemorySettingsStore());
      expect(await settings.themeChoice(), ThemeChoice.phone);
      expect(await settings.languageChoice(), LanguageChoice.phone);
      expect(await settings.translationNoticeDismissed(), isFalse);
      expect(log.entries, isEmpty);
    });

    test(
      'each choice kept is read back, the phone as an absent value',
      () async {
        final store = InMemorySettingsStore();
        final settings = over(store);
        for (final choice in ThemeChoice.values.reversed) {
          expect(await settings.setThemeChoice(choice), isTrue);
          expect(await settings.themeChoice(), choice);
          expect(store.values, {
            if (choice.storageName case final String word)
              SettingKey.themeMode: word,
          });
        }
        for (final choice in LanguageChoice.values.reversed) {
          expect(await settings.setLanguageChoice(choice), isTrue);
          expect(await settings.languageChoice(), choice);
          expect(store.values, {
            if (choice.storageName case final String word)
              SettingKey.language: word,
          });
        }
        expect(await settings.dismissTranslationNotice(), isTrue);
        expect(await settings.translationNoticeDismissed(), isTrue);
        expect(store.values, {SettingKey.translationNoticeDismissed: true});
        expect(log.entries, isEmpty);
      },
    );

    test('the theme and the language are kept under their own keys, apart '
        'from each other and from the disclaimer', () async {
      final store = storeWithDisclaimerSkipped();
      final settings = over(store);
      await settings.setThemeChoice(ThemeChoice.dark);
      await settings.setLanguageChoice(LanguageChoice.polish);
      await settings.dismissTranslationNotice();
      expect(store.values, {
        ...storeWithDisclaimerSkipped().values,
        SettingKey.themeMode: 'dark',
        SettingKey.language: 'pl',
        SettingKey.translationNoticeDismissed: true,
      });
      expect(await settings.themeChoice(), ThemeChoice.dark);
      expect(await settings.languageChoice(), LanguageChoice.polish);
    });

    test('a word this version does not know reads as the phone, with one '
        'warning that does not hold the word', () async {
      final store = InMemorySettingsStore({
        SettingKey.themeMode: _unknownWord,
        SettingKey.language: _unknownWord,
      });
      final settings = over(store);
      expect(await settings.themeChoice(), ThemeChoice.phone);
      expect(log.entries.single.level, LogLevel.warning);
      expect(log.entries.single.fields.single.toString(), 'setting=themeMode');
      expect(await settings.languageChoice(), LanguageChoice.phone);
      expect(log.entries, hasLength(2));
      expect(log.entries.last.level, LogLevel.warning);
      expect(log.entries.last.fields.single.toString(), 'setting=language');
      expect(_logHolds(log, _unknownWord), isFalse);
      // Nothing is written back: the word stays for the version that knows it.
      expect(store.values, {
        SettingKey.themeMode: _unknownWord,
        SettingKey.language: _unknownWord,
      });
    });

    test('a value of another type reads as the default, with one warning '
        'each', () async {
      final settings = over(
        InMemorySettingsStore({
          // Test fixtures: values of the wrong type.
          SettingKey.themeMode: 1,
          SettingKey.language: true,
          SettingKey.translationNoticeDismissed: 'fixture',
        }),
      );
      expect(await settings.themeChoice(), ThemeChoice.phone);
      expect(await settings.languageChoice(), LanguageChoice.phone);
      expect(await settings.translationNoticeDismissed(), isFalse);
      expect(log.entries, hasLength(3));
      for (final entry in log.entries) {
        expect(entry.level, LogLevel.warning);
        expect(entry.error, isA<TypeError>());
      }
    });

    test('a store that fails reads as the default, with one warning each, '
        'never as a choice kept before', () async {
      final store = InMemorySettingsStore({
        SettingKey.themeMode: 'dark',
        SettingKey.language: 'fr',
        SettingKey.translationNoticeDismissed: true,
      })..failing = true;
      final settings = over(store);
      expect(await settings.themeChoice(), ThemeChoice.phone);
      expect(await settings.languageChoice(), LanguageChoice.phone);
      expect(await settings.translationNoticeDismissed(), isFalse);
      expect(log.entries, hasLength(3));
      expect(log.entries.map((entry) => entry.fields.single.toString()), [
        'setting=themeMode',
        'setting=language',
        'setting=translationNoticeDismissed',
      ]);
      for (final entry in log.entries) {
        expect(entry.level, LogLevel.warning);
        expect(entry.error, isA<StateError>());
        expect(entry.message, contains('Could not read'));
      }
      expect(_logHolds(log, 'dark'), isFalse);
      expect(_logHolds(log, 'fr'), isFalse);
    });

    test('a store that does not answer within the time limit reads as the '
        'default, with one warning each', () async {
      // Test fixture: a short time limit, and choices the store holds but
      // never gives.
      const limit = Duration(milliseconds: 10);
      final settings = over(
        _SilentStore({
          SettingKey.themeMode: 'dark',
          SettingKey.language: 'fr',
          SettingKey.translationNoticeDismissed: true,
        }),
        readTimeLimit: limit,
      );
      expect(await settings.themeChoice(), ThemeChoice.phone);
      expect(await settings.languageChoice(), LanguageChoice.phone);
      expect(await settings.translationNoticeDismissed(), isFalse);
      expect(log.entries, hasLength(3));
      for (final entry in log.entries) {
        expect(entry.level, LogLevel.warning);
        expect(entry.message, contains('time limit'));
        expect(entry.fields.last.toString(), 'limit=10ms');
      }
    });

    test('a write that fails returns false, is logged without the value, and '
        'leaves what was kept before', () async {
      final kept = {SettingKey.themeMode: 'light', SettingKey.language: 'de'};
      final store = _ReadOnlyStore(kept);
      final settings = over(store);
      expect(await settings.setThemeChoice(ThemeChoice.dark), isFalse);
      expect(await settings.setThemeChoice(ThemeChoice.phone), isFalse);
      expect(await settings.setLanguageChoice(LanguageChoice.spanish), isFalse);
      expect(await settings.setLanguageChoice(LanguageChoice.phone), isFalse);
      expect(await settings.dismissTranslationNotice(), isFalse);
      expect(store.values, kept);
      expect(log.entries, hasLength(5));
      for (final entry in log.entries) {
        expect(entry.level, LogLevel.warning);
        expect(entry.message, contains('Could not keep'));
        expect(entry.error, isA<StateError>());
      }
      for (final word in ['dark', 'es', 'true']) {
        expect(_logHolds(log, word), isFalse, reason: word);
      }
    });
  });

  group('the row of the run in progress changed last (decision D65 (k))', () {
    // Test fixture: a run identifier and a row key, invented.
    const place = '41:fixture.R42';

    test('is null when never kept, read back once kept, and forgotten by a '
        'null', () async {
      final store = InMemorySettingsStore();
      final settings = over(store);
      expect(await settings.runLastChangedRow(), isNull);
      expect(await settings.setRunLastChangedRow(place), isTrue);
      expect(store.values, {SettingKey.runLastChangedRow: place});
      expect(await settings.runLastChangedRow(), place);
      expect(await settings.setRunLastChangedRow(null), isTrue);
      expect(store.values, isEmpty);
      expect(await settings.runLastChangedRow(), isNull);
      expect(log.entries, isEmpty);
    });

    test('a store that fails, a value of another type and a store that does '
        'not answer read as null, each with a warning that never holds the '
        'value', () async {
      final failing = InMemorySettingsStore({
        SettingKey.runLastChangedRow: place,
      })..failing = true;
      expect(await over(failing).runLastChangedRow(), isNull);
      final wrongType = InMemorySettingsStore({
        SettingKey.runLastChangedRow: true,
      });
      expect(await over(wrongType).runLastChangedRow(), isNull);
      final silent = _SilentStore({SettingKey.runLastChangedRow: place});
      expect(
        await over(
          silent,
          readTimeLimit: const Duration(milliseconds: 10),
        ).runLastChangedRow(),
        isNull,
      );
      expect(log.entries, hasLength(3));
      for (final entry in log.entries) {
        expect(entry.level, LogLevel.warning);
        expect(entry.fields.first.toString(), 'setting=runLastChangedRow');
      }
      expect(_logHolds(log, 'fixture.R42'), isFalse);
    });

    test('a write that fails returns false, is logged without the value, and '
        'leaves what was kept before', () async {
      final store = _ReadOnlyStore({SettingKey.runLastChangedRow: place});
      final settings = over(store);
      expect(await settings.setRunLastChangedRow('41:fixture.R8'), isFalse);
      expect(await settings.setRunLastChangedRow(null), isFalse);
      expect(store.values, {SettingKey.runLastChangedRow: place});
      expect(log.entries, hasLength(2));
      for (final entry in log.entries) {
        expect(entry.level, LogLevel.warning);
        expect(entry.message, contains('Could not keep'));
      }
      expect(_logHolds(log, 'fixture.R'), isFalse);
    });
  });
}
