import '../../core/log/app_log.dart';
import 'settings_store.dart';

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
  /// log `log`.
  SettingsRepository({required this._store, required this._log});

  final SettingsStore _store;
  final AppLog _log;

  /// Whether the diver chose not to see the disclaimer at the next starts.
  ///
  /// REQUIREMENTS.md, line 11: the disclaimer "is shown when the application
  /// starts, with a "do not show anymore" checkbox". An absent value, a
  /// value of another type, and a store that fails all read as false, so
  /// that the disclaimer is shown: showing it once too often is safe, not
  /// showing it is not.
  Future<bool> disclaimerDoNotShowAgain() async {
    try {
      return await _store.readBool(SettingKey.disclaimerDoNotShowAgain) ??
          false;
    } catch (error, stackTrace) {
      _log.log(
        LogLevel.warning,
        'Could not read the disclaimer setting; the disclaimer is shown',
        error: error,
        stackTrace: stackTrace,
      );
      return false;
    }
  }

  /// Keeps whether the disclaimer is shown at the next starts, and returns
  /// whether it was kept. A failure is logged, not thrown: the disclaimer is
  /// then shown again at the next start.
  Future<bool> setDisclaimerDoNotShowAgain(bool value) async {
    try {
      await _store.writeBool(SettingKey.disclaimerDoNotShowAgain, value);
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
