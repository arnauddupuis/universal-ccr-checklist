import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:universal_ccr_checklist/data/settings/settings_store.dart';
import 'package:universal_ccr_checklist/data/settings/settings_repository.dart';
import 'package:universal_ccr_checklist/data/settings/shared_preferences_settings_store.dart';

import '../../support/app_fixtures.dart';

/// Test fixture: a shared_preferences object that keeps its values in a map,
/// with the type checks of the real one (a value of another type throws a
/// [TypeError]).
class _MapPreferences implements SharedPreferencesAsync {
  final Map<String, Object> values = {};

  @override
  Future<bool?> getBool(String key) async => values[key] as bool?;

  @override
  Future<void> setBool(String key, bool value) async => values[key] = value;

  @override
  Future<int?> getInt(String key) async => values[key] as int?;

  @override
  Future<void> setInt(String key, int value) async => values[key] = value;

  @override
  Future<String?> getString(String key) async => values[key] as String?;

  @override
  Future<void> setString(String key, String value) async => values[key] = value;

  @override
  Future<void> remove(String key) async => values.remove(key);

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('fixture: ${invocation.memberName}');
}

/// The behaviour every [SettingsStore] must have.
void _contract(String name, SettingsStore Function() create) {
  group(name, () {
    test('reads null for a value never kept', () async {
      final store = create();
      for (final key in SettingKey.values) {
        expect(await store.readBool(key), isNull);
        expect(await store.readInt(key), isNull);
        expect(await store.readString(key), isNull);
      }
    });

    test('reads back what it kept, and forgets it on remove', () async {
      final store = create();
      await store.writeBool(SettingKey.legacyDisclaimerDoNotShowAgain, true);
      expect(
        await store.readBool(SettingKey.legacyDisclaimerDoNotShowAgain),
        true,
      );
      await store.writeBool(SettingKey.legacyDisclaimerDoNotShowAgain, false);
      expect(
        await store.readBool(SettingKey.legacyDisclaimerDoNotShowAgain),
        false,
      );

      // Test fixture: any whole number.
      await store.writeInt(SettingKey.disclaimerDoNotShowForVersion, 2);
      expect(await store.readInt(SettingKey.disclaimerDoNotShowForVersion), 2);

      // Test fixture: any text.
      await store.writeString(SettingKey.language, 'fixture');
      expect(await store.readString(SettingKey.language), 'fixture');

      for (final key in SettingKey.values) {
        await store.remove(key);
        expect(await store.readBool(key), isNull);
        expect(await store.readInt(key), isNull);
        expect(await store.readString(key), isNull);
      }
    });

    test('a value of another type fails the read', () async {
      final store = create();
      await store.writeString(SettingKey.themeMode, 'fixture');
      expect(store.readBool(SettingKey.themeMode), throwsA(isA<TypeError>()));
      expect(store.readInt(SettingKey.themeMode), throwsA(isA<TypeError>()));
    });
  });
}

void main() {
  test('every key has its own storage name, which never changes', () {
    // These names are what is on the phones: changing one loses a choice
    // of the diver. A change here must be a migration.
    expect(
      {for (final key in SettingKey.values) key: key.storageName},
      {
        SettingKey.legacyDisclaimerDoNotShowAgain: 'disclaimer.doNotShowAgain',
        SettingKey.disclaimerDoNotShowForVersion:
            'disclaimer.doNotShowForVersion',
        SettingKey.themeMode: 'appearance.themeMode',
        SettingKey.language: 'appearance.language',
      },
    );
  });

  _contract('InMemorySettingsStore', InMemorySettingsStore.new);
  _contract(
    'SharedPreferencesSettingsStore',
    () => SharedPreferencesSettingsStore(preferences: _MapPreferences.new),
  );

  group('InMemorySettingsStore', () {
    test('starts with the values given, and can be made to fail', () async {
      final store = InMemorySettingsStore({
        SettingKey.legacyDisclaimerDoNotShowAgain: true,
      });
      expect(store.values, {SettingKey.legacyDisclaimerDoNotShowAgain: true});
      store.failing = true;
      expect(
        store.readBool(SettingKey.legacyDisclaimerDoNotShowAgain),
        throwsStateError,
      );
      expect(
        store.writeBool(SettingKey.legacyDisclaimerDoNotShowAgain, false),
        throwsStateError,
      );
      expect(
        store.readInt(SettingKey.disclaimerDoNotShowForVersion),
        throwsStateError,
      );
      expect(
        store.writeInt(SettingKey.disclaimerDoNotShowForVersion, 1),
        throwsStateError,
      );
      expect(store.readString(SettingKey.language), throwsStateError);
      expect(store.writeString(SettingKey.language, 'x'), throwsStateError);
      expect(store.remove(SettingKey.language), throwsStateError);
    });
  });

  group('SharedPreferencesSettingsStore', () {
    test('writes each key under the prefix and its storage name', () async {
      final preferences = _MapPreferences();
      final store = SharedPreferencesSettingsStore(
        preferences: () => preferences,
      );
      expect(store.keyPrefix, SharedPreferencesSettingsStore.defaultKeyPrefix);
      // Test fixture: a version.
      await store.writeInt(SettingKey.disclaimerDoNotShowForVersion, 1);
      expect(preferences.values, {
        'settings.disclaimer.doNotShowForVersion': 1,
      });
    });

    test('a "Do not show anymore" kept as a boolean by the older code, under '
        'its own name, is not read as a choice', () async {
      final preferences = _MapPreferences()
        ..values['settings.disclaimer.doNotShowAgain'] = true;
      final log = RecordingLog();
      final settings = SettingsRepository(
        store: SharedPreferencesSettingsStore(preferences: () => preferences),
        log: log,
      );
      expect(await settings.disclaimerDoNotShowForVersion(), isNull);
      expect(log.entries, isEmpty);
    });

    test('a test prefix keeps the keys of the application untouched', () {
      final store = SharedPreferencesSettingsStore(
        keyPrefix: 'fixture.',
        preferences: _MapPreferences.new,
      );
      expect(
        store.nameOf(SettingKey.disclaimerDoNotShowForVersion),
        'fixture.disclaimer.doNotShowForVersion',
      );
    });

    test('builds shared_preferences once, on first use', () async {
      var built = 0;
      final preferences = _MapPreferences();
      final store = SharedPreferencesSettingsStore(
        preferences: () {
          built++;
          return preferences;
        },
      );
      expect(built, 0);
      await store.readInt(SettingKey.disclaimerDoNotShowForVersion);
      await store.writeInt(SettingKey.disclaimerDoNotShowForVersion, 1);
      expect(built, 1);
    });

    test('without the plugin, each call fails as a future, never at '
        'construction', () async {
      // Under `flutter test` shared_preferences has no platform.
      final store = SharedPreferencesSettingsStore();
      await expectLater(
        store.readBool(SettingKey.legacyDisclaimerDoNotShowAgain),
        throwsStateError,
      );
      await expectLater(
        store.writeBool(SettingKey.legacyDisclaimerDoNotShowAgain, true),
        throwsStateError,
      );
      await expectLater(
        store.readInt(SettingKey.disclaimerDoNotShowForVersion),
        throwsStateError,
      );
      await expectLater(
        store.writeInt(SettingKey.disclaimerDoNotShowForVersion, 1),
        throwsStateError,
      );
    });
  });
}
