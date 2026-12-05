import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/core/errors/error_handlers.dart';
import 'package:universal_ccr_checklist/core/log/file_log.dart';
import 'package:universal_ccr_checklist/data/settings/settings_store.dart';
import 'package:universal_ccr_checklist/data/settings/shared_preferences_settings_store.dart';
import 'package:universal_ccr_checklist/startup/log_directory.dart';
import 'package:universal_ccr_checklist/startup/start_up.dart';
import 'package:universal_ccr_checklist/ui/disclaimer/disclaimer_screen.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';

/// Test fixture: the prefix of the keys of this test, so that it never reads
/// or changes the settings of the application on this machine.
const String _testPrefix = 'integration_test.settings.';

/// The longest a case may take, so that a failing case ends the run instead
/// of holding it. Engineering bound of the test, not a value of the domain.
const Timeout _timeout = Timeout(Duration(minutes: 2));

/// Test fixture: a temporary log directory.
class _TemporaryLogDirectory implements LogDirectory {
  _TemporaryLogDirectory(this.directory);

  final Directory directory;

  @override
  Future<Directory> find() async => directory;
}

/// Forgets every key of this test, in the real shared_preferences.
Future<void> _forgetTestKeys() async {
  final store = SharedPreferencesSettingsStore(keyPrefix: _testPrefix);
  for (final key in SettingKey.values) {
    await store.remove(key);
  }
}

/// Starts the application as `main` does, with the real shared_preferences
/// under the test prefix and a temporary log directory, and waits until it
/// shows a screen. Returns the started application; its handlers are put
/// back by [_stop].
Future<StartedApplication> _start(WidgetTester tester, Directory logs) async {
  await tester.pumpWidget(const SizedBox.shrink());
  final started = startApplication(
    logDirectory: _TemporaryLogDirectory(logs),
    settings: SharedPreferencesSettingsStore(keyPrefix: _testPrefix),
  );
  await started.ready;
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

/// Checks that the log holds no error, then puts the handlers back, so that
/// the application can be started again.
void _stop(StartedApplication started) {
  final log = started.log.target! as FileLog;
  expect(log.failedWrites, 0);
  expect(log.readAll(), isNot(contains(' ERROR ')));
  started.handlers.restore();
}

/// Waits until the real store holds [expected] for the choice of the
/// disclaimer, so that the next start reads what this one wrote.
Future<void> _waitForKept(bool expected) async {
  final store = SharedPreferencesSettingsStore(keyPrefix: _testPrefix);
  for (var attempt = 0; attempt < 100; attempt++) {
    if (await store.readBool(SettingKey.disclaimerDoNotShowAgain) == expected) {
      return;
    }
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }
  fail('the choice of the disclaimer was not kept');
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
  // with a "do not show anymore" checkbox, and an "Accept" button blocks the
  // application until it is accepted."

  testWidgets('"Accept" with the box ticked: at the next start the home '
      'screen is shown without the disclaimer', (tester) async {
    var started = await _start(tester, logs);
    expect(find.byType(DisclaimerScreen), findsOneWidget);
    expect(find.byType(HomeScreen, skipOffstage: false), findsNothing);
    // Found by type, not by text: the application follows the language of
    // the machine that runs the test.
    await _tap(tester, find.byType(CheckboxListTile));
    await _tap(tester, find.byType(FilledButton));
    expect(find.byType(HomeScreen), findsOneWidget);
    await _waitForKept(true);
    _stop(started);

    started = await _start(tester, logs);
    expect(find.byType(DisclaimerScreen), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
    _stop(started);
  }, timeout: _timeout);

  testWidgets('"Accept" with the box unticked: at the next start the '
      'disclaimer is shown again', (tester) async {
    var started = await _start(tester, logs);
    expect(find.byType(DisclaimerScreen), findsOneWidget);
    await _tap(tester, find.byType(FilledButton));
    expect(find.byType(HomeScreen), findsOneWidget);
    await _waitForKept(false);
    _stop(started);

    started = await _start(tester, logs);
    expect(find.byType(DisclaimerScreen), findsOneWidget);
    expect(find.byType(HomeScreen, skipOffstage: false), findsNothing);
    _stop(started);
  }, timeout: _timeout);
}
