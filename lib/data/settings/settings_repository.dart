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

import '../../core/log/app_log.dart';
import 'redo_offer_setting.dart';
import 'settings_store.dart';
import 'shell_choices.dart';
import 'timer_end_choice.dart';

/// How long a read of the settings at start may take before the application
/// stops waiting for it: the default of the `settingsReadTimeLimit`
/// parameter of `startApplication`, `UniversalCcrChecklistApp` and
/// [SettingsRepository].
///
/// An engineering default, not a value of the domain and not validated by
/// anyone: a read of shared_preferences normally answers in far less. It
/// bounds the time the diver can face an empty page at start; when it is
/// reached the disclaimer is shown, which is the safe side.
const Duration defaultSettingsReadTimeLimit = Duration(seconds: 5);

/// The settings of the shell, as typed values, over a [SettingsStore].
///
/// The repository of the architecture of the plan ("Technical choices", row
/// "Architecture"): view models ask it, never the store. It decides what a
/// failure of the store means for each setting, and logs the failure (the
/// type of the error only, see `AppLog`).
///
/// To add a setting: add its key to [SettingKey], then a pair of methods
/// here that say what an absent value and a failure mean.
///
/// No method throws, and no method logs the value of a setting: each is a
/// choice of the diver (app_log.dart). A write has no time limit, so that
/// two writes of one key are never kept out of order.
class SettingsRepository {
  /// Creates the repository over the store `store`, logging failures to the
  /// log `log`. A read that does not answer within [readTimeLimit] counts
  /// as a failed read.
  SettingsRepository({
    required this._store,
    required this._log,
    this.readTimeLimit = defaultSettingsReadTimeLimit,
  });

  final SettingsStore _store;
  final AppLog _log;

  /// How long a read may take before it counts as failed.
  final Duration readTimeLimit;

  /// Whether the warning that a kept delay is not applied, because the
  /// largest delay cannot be read, was written: once per repository (one
  /// per process in the application), not at every read of a run.
  bool _largestNotReadWarned = false;

  /// The version of the disclaimer text for which the diver ticked "Do not
  /// show anymore", or null.
  ///
  /// REQUIREMENTS.md, line 11: the disclaimer "is shown when the application
  /// starts, with a "Do not show anymore" checkbox". An absent value, a
  /// value of another type, a store that fails, and a store that does not
  /// answer within [readTimeLimit] all read as null, so that the disclaimer
  /// is shown: showing it once too often is safe, not showing it is not.
  /// Every case but the absent value is logged as a warning. A store that
  /// answers after the limit changes nothing: its answer is dropped.
  Future<int?> disclaimerDoNotShowForVersion() async {
    try {
      return await _store
          .readInt(SettingKey.disclaimerDoNotShowForVersion)
          .timeout(readTimeLimit);
    } on TimeoutException {
      _log.log(
        LogLevel.warning,
        'The disclaimer setting was not read within the time limit; the '
        'disclaimer is shown',
        fields: [LogField.duration('limit', readTimeLimit)],
      );
      return null;
    } catch (error, stackTrace) {
      _log.log(
        LogLevel.warning,
        'Could not read the disclaimer setting; the disclaimer is shown',
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  /// Keeps the version of the disclaimer text for which the diver ticked "Do
  /// not show anymore", or forgets it when [version] is null (the diver
  /// accepted with the box unticked), and returns whether it was kept. A
  /// failure is logged, not thrown, and what was kept before stays.
  Future<bool> setDisclaimerDoNotShowForVersion(int? version) async {
    try {
      if (version == null) {
        await _store.remove(SettingKey.disclaimerDoNotShowForVersion);
      } else {
        await _store.writeInt(
          SettingKey.disclaimerDoNotShowForVersion,
          version,
        );
      }
      return true;
    } catch (error, stackTrace) {
      _log.log(
        LogLevel.warning,
        // The value is not logged: it is a choice of the diver (app_log.dart).
        'Could not keep the disclaimer setting',
        error: error,
        stackTrace: stackTrace,
      );
      return false;
    }
  }

  /// The theme the diver chose; [ThemeChoice.phone] when none is kept.
  ///
  /// A word that this version does not know (written by a later version,
  /// for instance), a value of another type, a store that fails and a store
  /// that does not answer within [readTimeLimit] also read as
  /// [ThemeChoice.phone], with a warning in the log (decision D43 (d)); a
  /// late answer is dropped.
  Future<ThemeChoice> themeChoice() async {
    const key = SettingKey.themeMode;
    final word = await _readOrNull(key, () => _store.readString(key));
    if (word == null) {
      return ThemeChoice.phone;
    }
    final choice = ThemeChoice.fromStorageName(word);
    if (choice == null) {
      _unknown(key);
      return ThemeChoice.phone;
    }
    return choice;
  }

  /// Keeps the theme the diver chose, and returns whether it was kept.
  /// [ThemeChoice.phone] is kept by removing the value (decision D43 (e)). A
  /// failure is logged, not thrown, and what was kept before stays.
  Future<bool> setThemeChoice(ThemeChoice choice) =>
      _keepWord(SettingKey.themeMode, choice.storageName);

  /// The language the diver chose; [LanguageChoice.phone] when none is
  /// kept.
  ///
  /// A word that this version does not know, a value of another type, a
  /// store that fails and a store that does not answer within
  /// [readTimeLimit] also read as [LanguageChoice.phone], with a warning in
  /// the log (decision D43 (d)); a late answer is dropped.
  Future<LanguageChoice> languageChoice() async {
    const key = SettingKey.language;
    final word = await _readOrNull(key, () => _store.readString(key));
    if (word == null) {
      return LanguageChoice.phone;
    }
    final choice = LanguageChoice.fromStorageName(word);
    if (choice == null) {
      _unknown(key);
      return LanguageChoice.phone;
    }
    return choice;
  }

  /// Keeps the language the diver chose, and returns whether it was kept.
  /// [LanguageChoice.phone] is kept by removing the value (decision D43
  /// (e)). A failure is logged, not thrown, and what was kept before stays.
  Future<bool> setLanguageChoice(LanguageChoice choice) =>
      _keepWord(SettingKey.language, choice.storageName);

  /// Whether the diver dismissed the notice on translations.
  ///
  /// An absent value reads as false. A value of another type, a store that
  /// fails and a store that does not answer within [readTimeLimit] also
  /// read as false, with a warning in the log, so that the notice is shown
  /// once more: showing it again says more than hiding it.
  Future<bool> translationNoticeDismissed() async {
    const key = SettingKey.translationNoticeDismissed;
    return await _readOrNull(key, () => _store.readBool(key)) ?? false;
  }

  /// Keeps that the diver dismissed the notice on translations, and returns
  /// whether it was kept. There is no way back: a dismissed notice does not
  /// come back (decision D40 (m)). A failure is logged, not thrown.
  Future<bool> dismissTranslationNotice() {
    const key = SettingKey.translationNoticeDismissed;
    return _keep(key, () => _store.writeBool(key, true));
  }

  /// The row of the run in progress that the diver changed last, as kept
  /// by [setRunLastChangedRow] (`"<runId>:<rowKey>"`), or null when none is
  /// kept. A value of another type, a store that fails and a store that does
  /// not answer within [readTimeLimit] also read as null, with a warning in
  /// the log: the run screen then opens at the first step not answered.
  Future<String?> runLastChangedRow() {
    const key = SettingKey.runLastChangedRow;
    return _readOrNull(key, () => _store.readString(key));
  }

  /// Keeps [value] as the row of the run in progress that the diver changed
  /// last, or forgets it when [value] is null (the run was closed or is
  /// gone), and returns whether it was kept. A failure is logged, not
  /// thrown, and what was kept before stays.
  Future<bool> setRunLastChangedRow(String? value) =>
      _keepWord(SettingKey.runLastChangedRow, value);

  /// What the phone does at the end of a timer;
  /// [TimerEndChoice.soundAndVibration] when none is kept (REQUIREMENTS.md,
  /// line 92: "the application shows it, vibrates and plays a sound").
  ///
  /// A word that this version does not know, a value of another type, a
  /// store that fails and a store that does not answer within
  /// [readTimeLimit] also read as [TimerEndChoice.soundAndVibration], with a
  /// warning in the log: the behaviour of line 92 is the safe side.
  Future<TimerEndChoice> timerEndChoice() async =>
      await keptTimerEndChoice() ?? TimerEndChoice.soundAndVibration;

  /// What the phone does at the end of a timer as it is KEPT:
  /// [TimerEndChoice.soundAndVibration] when none is kept, and null when it
  /// is not known: a word that this version does not know, a value of
  /// another type, a store that fails and a store that does not answer
  /// within [readTimeLimit], each logged as [timerEndChoice] logs it. The
  /// settings screen tells by it a choice that could not be kept from a
  /// read that failed (the review of round 1b of the answers of 2026-12-23,
  /// S1).
  Future<TimerEndChoice?> keptTimerEndChoice() async {
    const key = SettingKey.timerEnd;
    final (:read, :value) = await _readKept(key, () => _store.readString(key));
    if (!read) return null;
    if (value == null) return TimerEndChoice.soundAndVibration;
    final choice = TimerEndChoice.fromStorageName(value);
    if (choice == null) _unknownWord(key);
    return choice;
  }

  /// Keeps what the phone does at the end of a timer, and returns whether
  /// it was kept. [TimerEndChoice.soundAndVibration] is kept by removing the
  /// value. A failure is logged, not thrown, and what was kept before stays.
  Future<bool> setTimerEndChoice(TimerEndChoice choice) =>
      _keepWord(SettingKey.timerEnd, choice.storageName);

  /// The delay of the offer to redo the positive check as the diver set it;
  /// [RedoOfferNotSet] when none is kept.
  ///
  /// [largestHours] is the largest delay a diver may set, read by the caller
  /// from the cell types file as it applies now (general rule GR14:
  /// `readRedoOfferLargestHours` of lib/rules/redo_offer.dart), or null when
  /// it cannot be read. A kept number of hours is then NOT APPLIED: it reads
  /// as [RedoOfferNotSet], with a warning in the log (once per repository:
  /// the runs read the setting at every read of a run in progress), and the
  /// kept word is left as it is, so that the diver's delay is back once the
  /// rule can be read again (nothing is guessed in its place).
  ///
  /// A word that this version does not know (a delay above [largestHours]
  /// included), a value of another type, a store that fails and a store
  /// that does not answer within [readTimeLimit] also read as
  /// [RedoOfferNotSet], with a warning in the log: the run's own cell types
  /// file then gives the delay, as before the setting existed.
  Future<RedoOfferSetting> redoOfferSetting({
    required int? largestHours,
  }) async {
    const key = SettingKey.redoOfferDelay;
    final word = await _readOrNull(key, () => _store.readString(key));
    if (word == null) return const RedoOfferNotSet();
    final setting = RedoOfferSetting.fromStorageWord(
      word,
      largestHours: largestHours,
    );
    if (setting == null) {
      if (largestHours == null && RedoOfferSetting.isHoursWord(word)) {
        if (_largestNotReadWarned) return const RedoOfferNotSet();
        _largestNotReadWarned = true;
        _log.log(
          LogLevel.warning,
          // The word is not logged: it is a choice of the diver (app_log.dart).
          'The largest delay of the content cannot be read; the kept delay '
          'is not applied and its default is used',
          fields: [LogField.kind('setting', key)],
        );
      } else {
        _unknownWord(key);
      }
      return const RedoOfferNotSet();
    }
    return setting;
  }

  /// Keeps the delay of the offer to redo the positive check, and returns
  /// whether it was kept. [RedoOfferNotSet] is kept by removing the value. A
  /// failure is logged, not thrown, and what was kept before stays.
  Future<bool> setRedoOfferSetting(RedoOfferSetting setting) =>
      _keepWord(SettingKey.redoOfferDelay, setting.storageWord);

  /// Reads [key] with [read] within [readTimeLimit]: null when nothing is
  /// kept, and also, with a warning that names the key, when the read fails
  /// or comes too late.
  Future<T?> _readOrNull<T extends Object>(
    SettingKey key,
    Future<T?> Function() read,
  ) async => (await _readKept(key, read)).value;

  /// Reads [key] with [read] within [readTimeLimit]: [read] true and the
  /// value (null when nothing is kept), or [read] false, with a warning that
  /// names the key, when the read fails or comes too late.
  Future<({bool read, T? value})> _readKept<T extends Object>(
    SettingKey key,
    Future<T?> Function() read,
  ) async {
    try {
      return (read: true, value: await read().timeout(readTimeLimit));
    } on TimeoutException {
      _log.log(
        LogLevel.warning,
        'A setting was not read within the time limit; its default is used',
        fields: [
          LogField.kind('setting', key),
          LogField.duration('limit', readTimeLimit),
        ],
      );
      return (read: false, value: null);
    } catch (error, stackTrace) {
      _log.log(
        LogLevel.warning,
        'Could not read a setting; its default is used',
        fields: [LogField.kind('setting', key)],
        error: error,
        stackTrace: stackTrace,
      );
      return (read: false, value: null);
    }
  }

  void _unknown(SettingKey key) => _log.log(
    LogLevel.warning,
    // The word is not logged: it is a choice of the diver (app_log.dart).
    'A kept setting is not one this version knows; the phone is followed',
    fields: [LogField.kind('setting', key)],
  );

  void _unknownWord(SettingKey key) => _log.log(
    LogLevel.warning,
    // The word is not logged: it is a choice of the diver (app_log.dart).
    'A kept setting is not one this version knows; its default is used',
    fields: [LogField.kind('setting', key)],
  );

  /// Keeps [word] under [key], or removes [key] when [word] is null.
  Future<bool> _keepWord(SettingKey key, String? word) => _keep(
    key,
    () => switch (word) {
      final String word => _store.writeString(key, word),
      null => _store.remove(key),
    },
  );

  /// Runs [write], and says whether it ended without a failure; a failure
  /// is logged as a warning that names [key].
  Future<bool> _keep(SettingKey key, Future<void> Function() write) async {
    try {
      await write();
      return true;
    } catch (error, stackTrace) {
      _log.log(
        LogLevel.warning,
        // The value is not logged: it is a choice of the diver (app_log.dart).
        'Could not keep a setting',
        fields: [LogField.kind('setting', key)],
        error: error,
        stackTrace: stackTrace,
      );
      return false;
    }
  }
}
