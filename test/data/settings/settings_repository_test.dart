import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/core/log/app_log.dart';
import 'package:universal_ccr_checklist/data/settings/settings_repository.dart';
import 'package:universal_ccr_checklist/data/settings/settings_store.dart';

import '../../support/app_fixtures.dart';

void main() {
  late RecordingLog log;
  setUp(() => log = RecordingLog());

  SettingsRepository over(SettingsStore store) =>
      SettingsRepository(store: store, log: log);

  group('the "do not show anymore" choice of the disclaimer', () {
    test('is false when never kept, so that the disclaimer is shown', () async {
      expect(
        await over(InMemorySettingsStore()).disclaimerDoNotShowAgain(),
        isFalse,
      );
      expect(log.entries, isEmpty);
    });

    test('reads back what was kept', () async {
      final store = InMemorySettingsStore();
      final settings = over(store);
      expect(await settings.setDisclaimerDoNotShowAgain(true), isTrue);
      expect(await settings.disclaimerDoNotShowAgain(), isTrue);
      expect(await settings.setDisclaimerDoNotShowAgain(false), isTrue);
      expect(await settings.disclaimerDoNotShowAgain(), isFalse);
    });

    test('a store that fails reads as false, and is logged', () async {
      final store = InMemorySettingsStore({
        SettingKey.disclaimerDoNotShowAgain: true,
      })..failing = true;
      expect(await over(store).disclaimerDoNotShowAgain(), isFalse);
      expect(log.entries.single.level, LogLevel.warning);
      expect(log.entries.single.error, isA<StateError>());
    });

    test('a value of another type reads as false', () async {
      final store = InMemorySettingsStore({
        SettingKey.disclaimerDoNotShowAgain: 'fixture',
      });
      expect(await over(store).disclaimerDoNotShowAgain(), isFalse);
      expect(log.entries.single.error, isA<TypeError>());
    });

    test('a write that fails returns false, and is logged', () async {
      final store = InMemorySettingsStore()..failing = true;
      expect(await over(store).setDisclaimerDoNotShowAgain(true), isFalse);
      expect(log.entries.single.level, LogLevel.warning);
      expect(log.entries.single.message, contains('Could not keep'));
    });
  });
}
