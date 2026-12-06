import 'data/settings/shared_preferences_settings_store.dart';
import 'startup/database_location.dart';
import 'startup/log_directory.dart';
import 'startup/start_up.dart';

/// Starts the application, with its log and its database in the
/// application support directory and its settings in shared_preferences
/// (see `startApplication`). The only place that gives the folders of the
/// phone: every test gives temporary folders.
void main() {
  startApplication(
    logDirectory: const ApplicationSupportLogDirectory(),
    settings: SharedPreferencesSettingsStore(),
    databaseLocation: const ApplicationSupportDatabaseLocation(),
  );
}
