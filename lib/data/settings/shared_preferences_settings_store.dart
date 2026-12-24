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

import 'package:shared_preferences/shared_preferences.dart';

import 'settings_store.dart';

/// The [SettingsStore] of the application, on shared_preferences.
///
/// This is the only code that touches shared_preferences. It uses
/// `SharedPreferencesAsync`, which has no cache of its own and asks the
/// platform on each call; each write returns the future of the platform's
/// write. The platform side may keep its own copy in memory for the
/// life of the process (shared_preferences_linux 2.4.1 does).
class SharedPreferencesSettingsStore implements SettingsStore {
  /// Creates the store.
  ///
  /// [keyPrefix] is put before the storage name of every key; the default is
  /// the one of the application. A test on a real platform gives its own
  /// prefix, so that it never reads or changes what the application keeps.
  /// [preferences] builds the shared_preferences object; it is called on the
  /// first use, so that a platform without the plugin makes that use fail
  /// (and the caller handle it) instead of the constructor.
  SharedPreferencesSettingsStore({
    this.keyPrefix = defaultKeyPrefix,
    SharedPreferencesAsync Function()? preferences,
  }) : _build = preferences ?? SharedPreferencesAsync.new;

  /// The prefix of the keys of the application.
  static const String defaultKeyPrefix = 'settings.';

  /// The prefix put before the storage name of every key.
  final String keyPrefix;

  final SharedPreferencesAsync Function() _build;
  SharedPreferencesAsync? _preferences;

  SharedPreferencesAsync get _store => _preferences ??= _build();

  /// The name [key] is written under in shared_preferences.
  String nameOf(SettingKey key) => '$keyPrefix${key.storageName}';

  // Each method is asynchronous so that a failure, also of building the
  // shared_preferences object, reaches the caller as a failed future.

  @override
  Future<bool?> readBool(SettingKey key) async =>
      await _store.getBool(nameOf(key));

  @override
  Future<void> writeBool(SettingKey key, bool value) async =>
      await _store.setBool(nameOf(key), value);

  @override
  Future<int?> readInt(SettingKey key) async =>
      await _store.getInt(nameOf(key));

  @override
  Future<void> writeInt(SettingKey key, int value) async =>
      await _store.setInt(nameOf(key), value);

  @override
  Future<String?> readString(SettingKey key) async =>
      await _store.getString(nameOf(key));

  @override
  Future<void> writeString(SettingKey key, String value) async =>
      await _store.setString(nameOf(key), value);

  @override
  Future<void> remove(SettingKey key) async => await _store.remove(nameOf(key));
}
