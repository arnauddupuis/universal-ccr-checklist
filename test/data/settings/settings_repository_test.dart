import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/core/log/app_log.dart';
import 'package:universal_ccr_checklist/data/settings/settings_repository.dart';
import 'package:universal_ccr_checklist/data/settings/settings_store.dart';

import '../../support/app_fixtures.dart';

/// Test fixture: a store whose reads never answer.
class _SilentStore extends InMemorySettingsStore {
  @override
  Future<int?> readInt(SettingKey key) => Completer<int?>().future;
}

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
}
