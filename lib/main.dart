import 'data/settings/shared_preferences_settings_store.dart';
import 'startup/log_directory.dart';
import 'startup/start_up.dart';

/// Starts the application, with its log in the application support
/// directory and its settings in shared_preferences (see
/// `startApplication`).
void main() {
  startApplication(
    logDirectory: const ApplicationSupportLogDirectory(),
    settings: SharedPreferencesSettingsStore(),
  );
}
