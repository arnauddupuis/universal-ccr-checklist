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

// The disclaimer on the Linux target, through the real shared_preferences
// plugin.
//
// What these tests prove, on Linux only:
// - the choice of the disclaimer is written by the real plugin to its file
//   on disk (the test decodes that file), and the version of the text is
//   what is written;
// - a second application tree, started in the same process, reads it back
//   and shows the disclaimer or the home screen as it should;
// - start-up writes no ERROR line to the file log.
//
// What they do not prove:
// - that the choice survives the end of the process: shared_preferences_linux
//   2.4.1 serves every read from a copy in memory, so the second start
//   reads that copy, not the file. Surviving a process kill is left to a
//   test on an Android device;
// - anything about Android, whose plugin is another code.
//
// The keys of this test carry a prefix unique to the run (the process id and
// the time), so that it never reads or changes the settings of the
// application, nor the keys of another run. The plugin keeps every key of
// the machine in one file, and each process rewrites that whole file from
// its own copy in memory: two runs at the same time on one machine can
// still erase each other's keys from the file, so the check of the file can
// fail then. A prefix cannot prevent this; only a data directory of its own
// per run can.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:universal_ccr_checklist/core/errors/error_handlers.dart';
import 'package:universal_ccr_checklist/core/log/file_log.dart';
import 'package:universal_ccr_checklist/data/settings/settings_store.dart';
import 'package:universal_ccr_checklist/data/settings/shared_preferences_settings_store.dart';
import 'package:universal_ccr_checklist/startup/database_location.dart';
import 'package:universal_ccr_checklist/startup/log_directory.dart';
import 'package:universal_ccr_checklist/startup/start_up.dart';
import 'package:universal_ccr_checklist/ui/disclaimer/disclaimer_screen.dart';
import 'package:universal_ccr_checklist/ui/disclaimer/disclaimer_view_model.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';

/// Test fixture: the prefix of the keys of this run.
final String _testPrefix =
    'integration_test.$pid.${DateTime.now().microsecondsSinceEpoch}.settings.';

/// A backstop only: a failing expectation ends a case at once with its own
/// message (the handlers are put back before any expectation can fail).
/// This bound stops a case that would hang for another reason, since the
/// binding of integration tests has no time limit of its own. Engineering
/// bound of the test, not a value of the domain.
const Timeout _backstop = Timeout(Duration(minutes: 2));

/// Test fixture: a temporary log directory.
class _TemporaryLogDirectory implements LogDirectory {
  _TemporaryLogDirectory(this.directory);

  final Directory directory;

  @override
  Future<Directory> find() async => directory;
}

/// Test fixture: temporary folders of the database, inside [root], so that
/// this test never opens the database of the application on this machine.
class _TemporaryDatabaseLocation implements DatabaseLocation {
  _TemporaryDatabaseLocation(this.root);

  final Directory root;

  @override
  Future<DatabaseFolders> find() async => DatabaseFolders(
    data: Directory('${root.path}/data'),
    temporary: Directory('${root.path}/cache'),
  );
}

SharedPreferencesSettingsStore _testStore() =>
    SharedPreferencesSettingsStore(keyPrefix: _testPrefix);

/// Forgets every key of this run, in the real shared_preferences.
Future<void> _forgetTestKeys() async {
  final store = _testStore();
  for (final key in SettingKey.values) {
    await store.remove(key);
  }
}

/// The value kept on disk under [key] by shared_preferences_linux, or null.
/// The plugin keeps its values in `shared_preferences.json` in the
/// application support directory (shared_preferences_linux 2.4.1,
/// `_getLocalDataFile`).
Future<Object?> _onDisk(SettingKey key) async {
  final support = await getApplicationSupportDirectory();
  final file = File('${support.path}/shared_preferences.json');
  if (!file.existsSync()) {
    return null;
  }
  final values = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
  return values[_testStore().nameOf(key)];
}

/// Waits until the file of the plugin holds [expected] under [key] (null:
/// no value), and fails if it does not.
Future<void> _waitOnDisk(SettingKey key, Object? expected) async {
  for (var attempt = 0; attempt < 100; attempt++) {
    if (await _onDisk(key) == expected) {
      return;
    }
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }
  fail('the file of shared_preferences does not hold $expected under $key');
}

/// Starts the application as `main` does, with the real shared_preferences
/// under the test prefix, a temporary log directory and temporary folders
/// of the database, and waits until it shows a screen, its file log is
/// attached and its data is open.
Future<StartedApplication> _start(WidgetTester tester, Directory logs) async {
  await tester.pumpWidget(const SizedBox.shrink());
  final started = startApplication(
    logDirectory: _TemporaryLogDirectory(logs),
    settings: _testStore(),
    databaseLocation: _TemporaryDatabaseLocation(logs),
  );
  await started.ready;
  await started.logAttached;
  await started.data.open();
  // The setting is read from the platform: wait until a screen is shown.
  for (var frame = 0; frame < 100; frame++) {
    await tester.pumpAndSettle();
    if (find.byType(DisclaimerScreen).evaluate().isNotEmpty ||
        find.byType(HomeScreen).evaluate().isNotEmpty) {
      break;
    }
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }
  return started;
}

/// Closes the database, puts the handlers back, so that the application can
/// be started again, then checks that the log holds no error.
Future<void> _stop(StartedApplication started) async {
  // The passes of the cell reminders end before the data is closed.
  await started.reminders.stop();
  await started.data.close();
  final log = started.log.target! as FileLog;
  final failedWrites = log.failedWrites;
  final text = log.readAll();
  started.handlers.restore();
  expect(failedWrites, 0);
  expect(text, isNot(contains(' ERROR ')));
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  late Directory logs;
  setUp(() async {
    logs = Directory.systemTemp.createTempSync('integration_test_logs');
    await _forgetTestKeys();
  });
  tearDown(() async {
    ErrorHandlers.installed?.restore();
    await _forgetTestKeys();
    logs.deleteSync(recursive: true);
  });

  // REQUIREMENTS.md, line 11: "It is shown when the application starts,
  // with a "Do not show anymore" checkbox, and an "Accept" button blocks the
  // application until it is accepted."

  testWidgets('"Accept" with the box ticked: the version of the text is on '
      'disk, and at the next start the home screen is shown without the '
      'disclaimer', (tester) async {
    try {
      var started = await _start(tester, logs);
      expect(find.byType(DisclaimerScreen), findsOneWidget);
      expect(find.byType(HomeScreen), findsNothing);
      // Found by type, not by text: the application follows the language of
      // the machine that runs the test.
      await _tap(tester, find.byType(CheckboxListTile));
      await _tap(tester, find.byType(FilledButton));
      expect(find.byType(HomeScreen), findsOneWidget);
      await _waitOnDisk(
        SettingKey.disclaimerDoNotShowForVersion,
        disclaimerTextVersion,
      );
      await _stop(started);

      started = await _start(tester, logs);
      expect(find.byType(DisclaimerScreen), findsNothing);
      expect(find.byType(HomeScreen), findsOneWidget);
      await _stop(started);
    } finally {
      ErrorHandlers.installed?.restore();
    }
  }, timeout: _backstop);

  testWidgets('a choice kept for another text, or as a boolean by the older '
      'code, shows the disclaimer; "Accept" with the box unticked removes it '
      'from disk, and the disclaimer is shown again at the next start', (
    tester,
  ) async {
    try {
      // Test fixtures: a choice for another version of the text, and the
      // boolean of the older code under its own name.
      final store = _testStore();
      await store.writeInt(
        SettingKey.disclaimerDoNotShowForVersion,
        disclaimerTextVersion + 1,
      );
      await store.writeBool(SettingKey.legacyDisclaimerDoNotShowAgain, true);
      await _waitOnDisk(
        SettingKey.disclaimerDoNotShowForVersion,
        disclaimerTextVersion + 1,
      );
      await _waitOnDisk(SettingKey.legacyDisclaimerDoNotShowAgain, true);

      var started = await _start(tester, logs);
      expect(find.byType(DisclaimerScreen), findsOneWidget);
      await _tap(tester, find.byType(FilledButton));
      expect(find.byType(HomeScreen), findsOneWidget);
      await _waitOnDisk(SettingKey.disclaimerDoNotShowForVersion, null);
      await _stop(started);

      started = await _start(tester, logs);
      expect(find.byType(DisclaimerScreen), findsOneWidget);
      expect(find.byType(HomeScreen), findsNothing);
      await _stop(started);
    } finally {
      ErrorHandlers.installed?.restore();
    }
  }, timeout: _backstop);
}
