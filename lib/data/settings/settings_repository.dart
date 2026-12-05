import 'dart:async';

import '../../core/log/app_log.dart';
import 'settings_store.dart';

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

  /// The version of the disclaimer text for which the diver ticked "Do not
  /// show anymore", or null.
  ///
  /// REQUIREMENTS.md, line 11: the disclaimer "is shown when the application
  /// starts, with a "do not show anymore" checkbox". An absent value, a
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
}
