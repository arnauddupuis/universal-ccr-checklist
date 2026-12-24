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
