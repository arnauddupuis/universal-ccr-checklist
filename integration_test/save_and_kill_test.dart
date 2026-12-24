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

// The device test of the gate of milestone M5 for the saving of a run
// (REQUIREMENTS.md, "Execute a checklist": "every time a field is changed,
// we need to save the current state of the checklist"; map of M5, C.2,
// "Tests"; CHK-07 of docs/step-5/requirements-coverage.md): what is
// typed on the screen of a run is on the phone after the application is
// killed, with nothing else done.
//
// The phases are chosen by --dart-define=SAVE_AND_KILL_PHASE=<phase>. On a
// device, in the folders of the installed application:
//
//   flutter test integration_test/save_and_kill_test.dart -d <serial> \
//     --dart-define=SAVE_AND_KILL_PHASE=write --no-uninstall
//   adb -s <serial> shell am force-stop \
//     io.github.arnauddupuis.universalccrchecklist
//   flutter test integration_test/save_and_kill_test.dart -d <serial> \
//     --dart-define=SAVE_AND_KILL_PHASE=read
//
// - write: a unit of the shipped Sidewinder with its three galvanic cells,
//   a run of its checklist started through the runs repository, opened on
//   its screen; the first step ticked in one touch, the location and the
//   percent of oxygen typed (INVENTED values); then the test ends while the
//   application runs, and the phone kills it.
// - read: the application started again; the run in progress opened on its
//   screen shows the tick, the location and the percent as typed.
// Each phase prints ONE line that starts with "SAVE AND KILL:".
//
// - No phase (tools/check.sh, on the Linux target): the same two phases
//   run one after the other on temporary folders, the application stopped
//   in between (its data closed, the way a kill leaves the file: every
//   save is a transaction of its own, decision D34) and started again on
//   the same folders. A real kill is only on a device.
import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/core/errors/error_handlers.dart';
import 'package:universal_ccr_checklist/data/db/local_database.dart' as db;
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/data/settings/settings_store.dart';
import 'package:universal_ccr_checklist/data/settings/shared_preferences_settings_store.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/navigation/routes/run_routes.dart';
import 'package:universal_ccr_checklist/startup/database_location.dart';
import 'package:universal_ccr_checklist/startup/log_directory.dart';
import 'package:universal_ccr_checklist/startup/start_up.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';
import 'package:universal_ccr_checklist/ui/run/run_fields.dart';
import 'package:universal_ccr_checklist/ui/run/run_screen.dart';

/// The phase of a device run; empty for the run of tools/check.sh.
const String _phase = String.fromEnvironment('SAVE_AND_KILL_PHASE');

/// The phases of a device run.
const List<String> _devicePhases = ['write', 'read'];

/// TEST FIXTURE, INVENTED: the name of the unit of the test.
const String _unitName = 'Save and kill fixture unit';

/// TEST FIXTURE, INVENTED: the location typed.
const String _location = 'Fixture dive site';

/// TEST FIXTURE, INVENTED: the percent of oxygen typed, as typed.
const String _percent = '99.5';

/// The keys of the shipped Sidewinder list that the test fills: its first
/// step, and the value of its step "Analyse O2 cylinder" (docs/step-7/views/
/// sidewinder.view.md, rows R8 and R13).
const String _firstStep = 'sidewinder.R8';
const String _oxygenValue = 'sidewinder.V8';

/// TEST FIXTURE: folders given by the test (the run of tools/check.sh).
final class _Folders implements DatabaseLocation {
  _Folders(this.root);

  final Directory root;

  @override
  Future<DatabaseFolders> find() async => DatabaseFolders(
    data: Directory('${root.path}/data'),
    temporary: Directory('${root.path}/cache'),
  );
}

/// TEST FIXTURE: a log directory given by the test.
final class _Logs implements LogDirectory {
  _Logs(this.directory);

  final Directory directory;

  @override
  Future<Directory> find() async => directory;
}

/// Starts the application, accepts the disclaimer if it is shown, and
/// waits for the home screen.
Future<StartedApplication> _start(
  WidgetTester tester, {
  required DatabaseLocation location,
  required LogDirectory logs,
  required SettingsStore settings,
}) async {
  await tester.pumpWidget(const SizedBox.shrink());
  final started = startApplication(
    logDirectory: logs,
    settings: settings,
    databaseLocation: location,
    locale: const Locale('en'),
  );
  await started.ready;
  final texts = lookupAppLocalizations(const Locale('en'));
  // The home screen may be under the screen of the run in progress, which
  // the home screen opens at the start of the process (task E of the trip
  // build): the application is shown when either is drawn, and the home
  // screen is then there, drawn or under the run.
  bool shown() =>
      find.byType(HomeScreen).evaluate().isNotEmpty ||
      find.byType(RunScreen).evaluate().isNotEmpty;
  for (var i = 0; i < 100 && !shown(); i++) {
    final accept = find.widgetWithText(FilledButton, texts.disclaimerAccept);
    if (accept.evaluate().isNotEmpty) {
      await tester.ensureVisible(accept);
      await tester.tap(accept);
    }
    await tester.pump(const Duration(milliseconds: 100));
  }
  await tester.pumpAndSettle();
  expect(find.byType(HomeScreen, skipOffstage: false), findsOneWidget);
  return started;
}

/// Opens the screen of the run [runId] from the home screen.
Future<void> _openRun(WidgetTester tester, int runId) async {
  unawaited(
    RunRoutes.openRun(
      tester.element(find.byType(HomeScreen, skipOffstage: false)),
      runId,
    ),
  );
  await tester.pumpAndSettle();
  expect(find.byType(RunScreen), findsOneWidget);
}

/// The runs repository of [started], the one the run screen reaches.
Future<RunsRepository> _runs(StartedApplication started) => started.data.runs();

/// The text field of the number field of the value [valueKey].
Finder _numberField(String valueKey) => find.descendant(
  of: find.byWidgetPredicate(
    (w) => w is RunNumberField && w.slot.target?.valueKey == valueKey,
  ),
  matching: find.byType(TextField),
);

Finder _box(String stepKey) => find.byKey(ValueKey('runBox.$stepKey'));

/// The phase "write": a unit, a run, three changes made on the screen.
Future<void> _write(WidgetTester tester, StartedApplication started) async {
  final runs = await _runs(started);
  final units = await started.data.units();
  final model = (await (await started.data.catalogue()).shippedModels())
      .firstWhere((m) => m.modelKey == 'sidewinder');
  final unit = await units.addUnit(
    modelId: model.modelId!,
    name: _unitName,
    cellCount: model.cellsByDefault!,
  );
  final galvanic = (await units.cellTypesOffered()).firstWhere(
    (t) => t.kind.valueOrNull == CellKind.galvanic,
  );
  final today = CalendarDate.fromDateTime(DateTime.now());
  for (var position = 1; position <= model.cellsByDefault!; position++) {
    await units.addCell(
      db.NewCell(
        unitId: unit,
        cellTypeId: galvanic.id,
        position: position,
        installationDate: today,
      ),
    );
  }
  final list = (await runs.startableLists(unit)).first;
  final start = await runs.start(
    unitId: unit,
    definitionId: list.definitionId,
    date: today,
    time: ClockTime.fromDateTime(DateTime.now()),
  );
  if (start is! RunStarted) fail('SAVE AND KILL: not started: $start');
  await _openRun(tester, start.runId);
  await tester.ensureVisible(_box(_firstStep));
  await tester.tap(_box(_firstStep));
  await tester.pumpAndSettle();
  await tester.enterText(
    find.widgetWithText(TextField, 'Dive Location:').first,
    _location,
  );
  await tester.ensureVisible(_numberField(_oxygenValue));
  await tester.enterText(_numberField(_oxygenValue), _percent);
  await tester.pumpAndSettle();
  // ignore: avoid_print
  print('SAVE AND KILL: phase write, run ${start.runId}, three changes');
}

/// The phase "read": the run in progress shows what was typed.
Future<void> _read(WidgetTester tester, StartedApplication started) async {
  final runs = await _runs(started);
  final running = await runs.inProgress();
  if (running == null) fail('SAVE AND KILL: no run in progress');
  // The home screen opened the run in progress at the start of the process
  // (task E of the trip build); openRun brings that same screen back.
  expect(find.byType(RunScreen), findsOneWidget);
  await _openRun(tester, running.runId);
  final read = await runs.run(running.runId);
  final view = (read as RunOpened).view;
  final step = view.rows.firstWhere((r) => r.key == _firstStep);
  expect(step.step?.state, AnswerState.passed);
  expect(view.location, _location);
  expect(
    view.valueOf(_oxygenValue)?.slots.single.entry,
    RunEntryNumber(ExactDecimal.parse(_percent)),
  );
  await tester.ensureVisible(_numberField(_oxygenValue));
  expect(
    tester.widget<TextField>(_numberField(_oxygenValue)).controller!.text,
    anyOf(_percent, _percent.replaceAll('.', ',')),
  );
  // ignore: avoid_print
  print('SAVE AND KILL: phase read, run ${running.runId}, three changes kept');
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() => ErrorHandlers.installed?.restore());

  if (_phase.isEmpty) {
    testWidgets('CHK-07, "every time a field is changed, we need to save the '
        'current state of the checklist" (the part that the Linux target '
        'holds: the two phases on temporary folders, what is typed on the '
        'screen of a run read back after the application is stopped and '
        'started again; the kill itself is the device run)', (tester) async {
      final root = await Directory.systemTemp.createTemp('save-and-kill-');
      addTearDown(() => root.delete(recursive: true));
      final settings = InMemorySettingsStore();
      for (final phase in _devicePhases) {
        final started = await _start(
          tester,
          location: _Folders(root),
          logs: _Logs(Directory('${root.path}/logs')),
          settings: settings,
        );
        try {
          switch (phase) {
            case 'write':
              await _write(tester, started);
            case 'read':
              await _read(tester, started);
          }
        } finally {
          await tester.pumpWidget(const SizedBox.shrink());
          await started.timerAlerts.stop();
          await started.touches.stop();
          await started.reminders.stop();
          await started.data.close();
          // The handlers of this start go, so that the next phase can start
          // the application again and a failure reaches the test framework
          // (StartedApplication.handlers).
          started.handlers.restore();
        }
      }
    });
    return;
  }

  testWidgets('phase $_phase of the device run, in the folders of the '
      'installed application', (tester) async {
    expect(_devicePhases, contains(_phase));
    final started = await _start(
      tester,
      location: const ApplicationSupportDatabaseLocation(),
      logs: const ApplicationSupportLogDirectory(),
      settings: SharedPreferencesSettingsStore(),
    );
    switch (_phase) {
      case 'write':
        await _write(tester, started);
      case 'read':
        await _read(tester, started);
    }
  });
}
