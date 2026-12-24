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
///
/// The settings of later milestones that belong to the phone come here as
/// keys of their own when their milestone designs them (decisions D41 (e)
/// and D43 (f)): what the end of a timer does ([timerEnd]) and the delay of
/// the offer to redo the positive check ([redoOfferDelay]) since decision
/// D117 (b); forcing full brightness is not reserved, because a storage
/// name, once shipped, can never change.
enum SettingKey {
  /// No longer read. The first code of the disclaimer kept here, as a
  /// boolean, whether the diver ticked "Do not show anymore". That choice
  /// said nothing of which text was accepted, so it is never read again: a
  /// phone that holds it shows the disclaimer, and the choice is asked once
  /// more. The key stays listed so that its storage name is never given to
  /// another value.
  legacyDisclaimerDoNotShowAgain('disclaimer.doNotShowAgain'),

  /// The version of the disclaimer text for which the diver ticked "Do not
  /// show anymore" (REQUIREMENTS.md, line 11), a whole number. Absent when
  /// the diver never ticked it, or accepted the last time with the box
  /// unticked. See `DisclaimerViewModel` for how it is compared.
  disclaimerDoNotShowForVersion('disclaimer.doNotShowForVersion'),

  /// The theme chosen by the diver, a text: the storage name of a
  /// `ThemeChoice` (`lib/data/settings/shell_choices.dart`). Absent when the
  /// theme follows the phone, which is the default (decision D40 (m)).
  themeMode('appearance.themeMode'),

  /// The language chosen by the diver, a text: the storage name of a
  /// `LanguageChoice` (`lib/data/settings/shell_choices.dart`). Absent when
  /// the language follows the phone, which is the default (decision D40
  /// (m)).
  language('appearance.language'),

  /// Whether the diver dismissed the notice on translations, a boolean:
  /// true once dismissed, absent before. One value for every language, so
  /// that the notice does not come back after a change of language
  /// (decision D40 (m)). Which languages show it is held beside its text
  /// (decision D43 (g)).
  translationNoticeDismissed('notice.translationDismissed'),

  /// The row of the run in progress that the diver changed last, a text
  /// `"<runId>:<rowKey>"`: the run screen reopens there (REQUIREMENTS.md:
  /// "it reopens where it was left"; map of M5, C.2, item 9). Absent when
  /// no run was changed.
  runLastChangedRow('run.lastChangedRow'),

  /// What the phone does at the end of a timer, a text: the storage name of
  /// a `TimerEndChoice` (`lib/data/settings/timer_end_choice.dart`). Absent
  /// for the sound and the vibration, the default (REQUIREMENTS.md, line 92;
  /// Arnaud's answer to R17; decision D117 (b)).
  timerEnd('timer.end'),

  /// The delay of the offer to redo the positive check, a text: the storage
  /// word of a `RedoOfferSetting` (`lib/data/settings/
  /// redo_offer_setting.dart`), "off" or a whole number of hours. Absent
  /// when the diver set nothing: the run's own cell types file gives the
  /// delay (Arnaud's answer to R18; decision D117 (b)).
  redoOfferDelay('run.redoOfferDelay');

  const SettingKey(this.storageName);

  /// The name the value is written under. Never change it: a value written
  /// under the old name would be lost.
  final String storageName;
}

/// Where the shell keeps its settings.
///
/// The application uses `SharedPreferencesSettingsStore`; tests use
/// [InMemorySettingsStore]. No other code may touch shared_preferences. Each
/// method may throw if the storage fails, or if the value kept under the key
/// is of another type; callers decide what a failure means (see
/// `SettingsRepository`).
abstract interface class SettingsStore {
  /// The boolean kept under [key], or null if none is.
  Future<bool?> readBool(SettingKey key);

  /// Keeps [value] under [key], replacing what was there.
  Future<void> writeBool(SettingKey key, bool value);

  /// The whole number kept under [key], or null if none is.
  Future<int?> readInt(SettingKey key);

  /// Keeps [value] under [key], replacing what was there.
  Future<void> writeInt(SettingKey key, int value);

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
/// throw, to test what happens when the storage fails. A value of another
/// type than the one asked for fails the read with a `TypeError`, as
/// shared_preferences does.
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
  Future<int?> readInt(SettingKey key) async {
    _check();
    return _values[key] as int?;
  }

  @override
  Future<void> writeInt(SettingKey key, int value) async {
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
