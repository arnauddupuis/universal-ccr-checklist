/// The store of the few values the shell keeps between two starts, and its
/// in-memory implementation.
///
/// Only the shell's own choices live here, never a checklist, a run or a
/// value of the domain: the database of milestone M2 holds those (plan,
/// "Technical choices", row "Database").
library;

/// A value the application keeps between two starts.
///
/// Each key has a [storageName], the name it is written under. It is
/// written out by hand, not taken from the name of the enum value, so that
/// renaming a value in the code never loses what a diver already chose.
enum SettingKey {
  /// Whether the diver ticked "Do not show anymore" when accepting the
  /// disclaimer (REQUIREMENTS.md, line 11). A boolean.
  disclaimerDoNotShowAgain('disclaimer.doNotShowAgain'),

  /// Reserved for the settings of milestone M4: the theme mode chosen by the
  /// diver. Nothing writes or reads it yet, and nothing gives a meaning to
  /// its absence.
  themeMode('appearance.themeMode'),

  /// Reserved for the settings of milestone M4: the language chosen by the
  /// diver. Nothing writes or reads it yet, and nothing gives a meaning to
  /// its absence.
  language('appearance.language');

  const SettingKey(this.storageName);

  /// The name the value is written under. Never change it: a value written
  /// under the old name would be lost.
  final String storageName;
}

/// Where the shell keeps its settings.
///
/// The application uses `SharedPreferencesSettingsStore`; tests use
/// [InMemorySettingsStore]. No other code may touch shared_preferences. Each
/// method may throw if the storage fails; callers decide what a failure
/// means (see `SettingsRepository`).
abstract interface class SettingsStore {
  /// The boolean kept under [key], or null if none is.
  Future<bool?> readBool(SettingKey key);

  /// Keeps [value] under [key], replacing what was there.
  Future<void> writeBool(SettingKey key, bool value);

  /// The text kept under [key], or null if none is.
  Future<String?> readString(SettingKey key);

  /// Keeps [value] under [key], replacing what was there.
  Future<void> writeString(SettingKey key, String value);

  /// Forgets what is kept under [key].
  Future<void> remove(SettingKey key);
}

/// A [SettingsStore] that keeps its values in memory, for tests.
///
/// Building the application again on the same instance is how a test
/// simulates a new start of the application. [failing] makes every call
/// throw, to test what happens when the storage fails.
class InMemorySettingsStore implements SettingsStore {
  /// Creates a store holding [initial] values, if given.
  InMemorySettingsStore([Map<SettingKey, Object> initial = const {}])
    : _values = Map<SettingKey, Object>.of(initial);

  final Map<SettingKey, Object> _values;

  /// When true, every call throws a [StateError].
  bool failing = false;

  /// A copy of the values kept now.
  Map<SettingKey, Object> get values => Map.unmodifiable(_values);

  void _check() {
    if (failing) {
      throw StateError('InMemorySettingsStore: failing on purpose');
    }
  }

  @override
  Future<bool?> readBool(SettingKey key) async {
    _check();
    return _values[key] as bool?;
  }

  @override
  Future<void> writeBool(SettingKey key, bool value) async {
    _check();
    _values[key] = value;
  }

  @override
  Future<String?> readString(SettingKey key) async {
    _check();
    return _values[key] as String?;
  }

  @override
  Future<void> writeString(SettingKey key, String value) async {
    _check();
    _values[key] = value;
  }

  @override
  Future<void> remove(SettingKey key) async {
    _check();
    _values.remove(key);
  }
}
