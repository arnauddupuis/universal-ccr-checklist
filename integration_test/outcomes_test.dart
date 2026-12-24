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

// The device test of the outcomes of the trip build (docs/step-7/reviews/m5/
// trip-build-plan.md, section 3, "Wave 4", task X, and section 7, device
// test 3; map of M7, W10: "one completed, one aborted, one cancelled"). It
// runs the APPLICATION as it starts (startApplication, the real start-up,
// the real runs repository, the shipped Sidewinder list) and drives each
// outcome THROUGH THE SCREENS: the start from the screen of the unit or the
// home screen, the run screen, the big button and the final confirmation,
// the menu of the bar and its dialogs, the history of the unit and the
// read-only record of a past checklist. Only the unit of the test and its
// cells are made through the units repository, as save_and_kill_test.dart
// makes them (that is M4, not what this test proves).
//
// Three tests, one per outcome, each on a new start of the application on
// the same folders (what a closing wrote is read back after a restart):
// - completed: every mandatory step passed and every value that stops the
//   completion typed (found from the view the runs repository gives, never
//   from a list typed here), the two touches, the two closing lines, then
//   the history of the unit and the record, value by value as typed;
// - aborted: a few steps and one value answered, the abort from the bar
//   with a reason and its second confirmation, no closing line, the history
//   and the record;
// - cancelled: one step answered, the cancel with its confirmation, nothing
//   of it in the history; then a new run starts, and it is cancelled too, so
//   that the test leaves no run in progress.
// Each test prints ONE line that starts with "OUTCOMES:" (the run, its
// outcome, what the history shows); the last test prints one more line, the
// run left in progress ("none").
//
// No limit, level, duration or text of a sheet is typed here: the texts that
// a diver reads outside the rows (TX4 to TX7, TX14) are read from the shipped
// application texts (assets/checklists/app-texts.json), the steps and values
// to answer from the view, and what the confirmation says of warnings is
// printed, never asserted from a number of this file. The readings, texts,
// reason, location and unit name are TEST FIXTURES, INVENTED, each named so.
//
// The phases are chosen by --dart-define=OUTCOMES_PHASE=<phase>:
//
// - No phase (tools/check.sh, on the Linux target; or a device, with
//   `flutter test integration_test/outcomes_test.dart -d <serial>`): the
//   three tests on temporary folders, with settings in memory (Metric or
//   Imperial not chosen yet: the first start asks for it, decision D65 (f));
//   nothing is left on the device. On the Linux target only, a fourth test
//   reads REQUIREMENTS.md from the repository and checks that the sentences
//   the names quote are in it, word for word (a device has no copy of the
//   repository).
// - installed (a device only, so that the device tester can look at the
//   history of the unit on the phone after the run): the three tests in the
//   folders of the installed application, with its real settings:
//
//     flutter test integration_test/outcomes_test.dart -d <serial> \
//       --dart-define=OUTCOMES_PHASE=installed --no-uninstall
//
//   then, on the phone, open the unit "Outcomes fixture unit" and "Past
//   checklists": one completed and one aborted run per device run. The
//   phase fails at once when a checklist is already in progress on the
//   phone (one checklist at a time: cancel it first). The settings are the
//   phone's: when Metric or Imperial is chosen there, the choice is not
//   asked again.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart' show rootBundle;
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
import 'package:universal_ccr_checklist/startup/database_location.dart';
import 'package:universal_ccr_checklist/startup/log_directory.dart';
import 'package:universal_ccr_checklist/startup/start_up.dart';
import 'package:universal_ccr_checklist/ui/common/notice_box.dart';
import 'package:universal_ccr_checklist/ui/history/history_screen.dart';
import 'package:universal_ccr_checklist/ui/history/record_screen.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';
import 'package:universal_ccr_checklist/ui/run/run_fields.dart';
import 'package:universal_ccr_checklist/ui/run/run_rows.dart';
import 'package:universal_ccr_checklist/ui/run/run_screen.dart';
import 'package:universal_ccr_checklist/ui/run/run_texts.dart';
import 'package:universal_ccr_checklist/ui/run_closing/abort_dialog.dart';
import 'package:universal_ccr_checklist/ui/run_closing/cancel_dialog.dart';
import 'package:universal_ccr_checklist/ui/run_closing/completed_screen.dart';
import 'package:universal_ccr_checklist/ui/run_closing/confirmation_screen.dart';
import 'package:universal_ccr_checklist/ui/units/unit_screen.dart';

/// The phase of a device run; empty for the run on temporary folders.
const String _phase = String.fromEnvironment('OUTCOMES_PHASE');

/// The phases of a device run.
const List<String> _devicePhases = ['installed'];

// ------------------------------------------- the sentences of REQUIREMENTS.md

/// CHK-10, REQUIREMENTS.md line 171.
const String _chk10 =
    'When the diver is done, before marking the checklist as complete, we '
    'need to have a big button that forces the question "Are you certain '
    'that you correctly checked everything (need I remind you that your life '
    'depends on it)?". A first touch on it opens the final confirmation; a '
    'second touch marks the checklist as completed.';

/// CHK-11, REQUIREMENTS.md line 172.
const String _chk11 =
    'When the checklist is validated, we show these 2 lines, for every CCR: '
    '"Always perform a bubble check." and "Always know your PO2!".';

/// CHK-16, REQUIREMENTS.md line 178.
const String _chk16 =
    'List past checklists: each element of the list is clickable and shows a '
    'read-only representation of the checklist.';

/// CHK-12, REQUIREMENTS.md line 173.
const String _chk12 =
    'A checklist can also end with an "Aborted / Do not dive" outcome.';

/// CHK-33, REQUIREMENTS.md line 173.
const String _chk33 = 'The diver can abort at any moment.';

/// CHK-34, REQUIREMENTS.md line 173.
const String _chk34 =
    'A second confirmation is a must have, to avoid aborting by mistake';

/// CHK-35, REQUIREMENTS.md line 173.
const String _chk35 = 'a reason can be given (optional).';

/// CHK-36, REQUIREMENTS.md line 173.
const String _chk36 = 'An aborted checklist is kept in the history';

/// CHK-39, REQUIREMENTS.md line 173.
const String _chk39 = 'The two lines above are not shown after an abort.';

/// CHK-22, REQUIREMENTS.md line 168.
const String _chk22 =
    'It can simply be cancelled, for example when it was started by mistake';

/// CHK-23, REQUIREMENTS.md line 168.
const String _chk23 =
    'a cancelled checklist is not recorded, and so it is not in the '
    'statistics.';

/// CHK-24, REQUIREMENTS.md line 168.
const String _chk24 = 'Cancelling asks for a confirmation';

/// CHK-25, REQUIREMENTS.md line 168.
const String _chk25 =
    'is possible at any moment before the checklist is completed.';

/// Every sentence quoted by the names of the tests.
const List<String> _quoted = [
  _chk10,
  _chk11,
  _chk16,
  _chk12,
  _chk33,
  _chk34,
  _chk35,
  _chk36,
  _chk39,
  _chk22,
  _chk23,
  _chk24,
  _chk25,
];

// ------------------------------------------------------------ the fixtures

/// TEST FIXTURE, INVENTED: the name of the unit of the test.
const String _unitName = 'Outcomes fixture unit';

/// TEST FIXTURE, INVENTED: the location typed on the completed run.
const String _location = 'Invented outcomes dive site';

/// TEST FIXTURE, INVENTED: the reason typed for the abort.
const String _abortReason = 'Invented reason: the fixture loop leaks';

/// TEST FIXTURE, INVENTED: the number typed in each number value that stops
/// a completion, by the identifier of the value on the Sidewinder sheet
/// (docs/step-7/views/sidewinder.view.md: V8 of row R13, V17 of R24, V18 of
/// R40, V19 of R41). Readings no diver took.
const Map<String, String> _inventedNumbers = {
  'sidewinder.V8': '98.7',
  'sidewinder.V17': '6.5',
  'sidewinder.V18': '207',
  'sidewinder.V19': '193',
};

/// TEST FIXTURE, INVENTED: the text typed in each text value that stops a
/// completion, by the identifier of the value on the Sidewinder sheet (V9 of
/// row R14).
const Map<String, String> _inventedTexts = {
  'sidewinder.V9': 'Invented diluent 19/41',
};

/// TEST FIXTURE, INVENTED: the millivolts typed in each column of the
/// linearity worksheet that the diver fills, by the identifier of the column
/// on the Sidewinder sheet (Worksheet W1: C1 "MV", C3 "Actual") and the
/// position of the cell. Readings no cell gave.
const Map<String, Map<int, String>> _inventedWorksheet = {
  'sidewinder.C1': {1: '10.3', 2: '10.6', 3: '10.9'},
  'sidewinder.C3': {1: '47.2', 2: '48.4', 3: '49.6'},
};

/// A backstop of each wait for the application: a wait that passes it fails
/// with what it waited for. Engineering bound of the test, not a value of the
/// domain.
const Duration _patience = Duration(seconds: 60);

/// The texts of the application, in English (the application is started in
/// English, as save_and_kill_test.dart starts it).
final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

/// TEST FIXTURE: folders given by the test (the run with no phase).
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

/// Where the application of one test keeps its data.
final class _Place {
  _Place({required this.location, required this.logs, required this.settings});

  final DatabaseLocation location;
  final LogDirectory logs;
  final SettingsStore settings;
}

/// The English of each text of the shipped application texts file, by its
/// identifier (app-texts.TX4, ...), read from the bundle of the application.
Future<Map<String, String>> _shippedTexts() async {
  final file = jsonDecode(
    await rootBundle.loadString('assets/checklists/app-texts.json'),
  ) as Map<String, Object?>;
  return {
    for (final entry in file['texts']! as List<Object?>)
      (entry! as Map<String, Object?>)['id']! as String:
          ((entry as Map<String, Object?>)['text']!
                  as Map<String, Object?>)['en']!
              as String,
  };
}

/// One text of the shipped application texts, by its identifier (TX4...).
Future<String> _tx(String id) async {
  final text = (await _shippedTexts())['app-texts.$id'];
  if (text == null) fail('OUTCOMES: no text $id in app-texts.json');
  return text;
}

// --------------------------------------------------------------- the waits

/// Pumps frames in real time until [until] holds; fails, saying [what], when
/// it does not within [_patience]. The manner of settleOnData of
/// test/startup/start_up_data_test.dart (decision D67 (a)): real time passes
/// between the frames while the database answers.
Future<void> _waitFor(
  WidgetTester tester,
  bool Function() until,
  String what,
) async {
  final end = DateTime.now().add(_patience);
  while (!until()) {
    if (DateTime.now().isAfter(end)) {
      fail('OUTCOMES: waited ${_patience.inSeconds} s in vain for $what');
    }
    await tester.pump(const Duration(milliseconds: 50));
  }
}

/// Pumps frames in real time until no frame is scheduled (the end of an
/// animation), with no spinner of a read turning; never a bare pumpAndSettle,
/// whose fake wait would spin for ever over a read that runs.
Future<void> _quiet(WidgetTester tester) async {
  var still = 0;
  final end = DateTime.now().add(_patience);
  while (still < 3) {
    if (DateTime.now().isAfter(end)) {
      fail('OUTCOMES: the screen never came to rest');
    }
    await tester.pump(const Duration(milliseconds: 50));
    final reading = find
        .byType(CircularProgressIndicator)
        .evaluate()
        .isNotEmpty;
    still = tester.binding.hasScheduledFrame || reading ? 0 : still + 1;
  }
}

/// What the repository says, asked until [until] holds of it.
Future<T> _readUntil<T>(
  WidgetTester tester,
  Future<T> Function() read,
  bool Function(T) until,
  String what,
) async {
  final end = DateTime.now().add(_patience);
  while (true) {
    final got = await read();
    if (until(got)) return got;
    if (DateTime.now().isAfter(end)) {
      fail(
        'OUTCOMES: waited ${_patience.inSeconds} s in vain for $what; '
        'last read: $got',
      );
    }
    await tester.pump(const Duration(milliseconds: 50));
  }
}

bool _shown(Type type) => find.byType(type).evaluate().isNotEmpty;

/// Whether the run screen is on top and has read its run (the condition of
/// runScreenRead of test/startup/start_up_data_test.dart, decision D67 (a)).
bool _runScreenRead() =>
    _shown(RunScreen) &&
    find.byKey(const Key('runList')).evaluate().isNotEmpty &&
    find.byType(CircularProgressIndicator).evaluate().isEmpty;

/// Waits until [finder] is built. A lazy list (the home screen, the screen
/// of a unit, the history) builds only what is near its view: on a small
/// screen, after a grace of real time for the read, the list on top is
/// dragged, down then up, until [finder] is built.
Future<void> _reveal(WidgetTester tester, Finder finder) async {
  final grace = DateTime.now().add(const Duration(seconds: 3));
  final end = DateTime.now().add(_patience);
  var down = true;
  while (finder.evaluate().isEmpty) {
    if (DateTime.now().isAfter(end)) {
      fail('OUTCOMES: waited ${_patience.inSeconds} s in vain for $finder');
    }
    final lists = find.byType(Scrollable).hitTestable();
    if (DateTime.now().isAfter(grace) && lists.evaluate().isNotEmpty) {
      final list = lists.first;
      final before = tester.state<ScrollableState>(list).position.pixels;
      await tester.drag(list, Offset(0, down ? -200 : 200));
      await tester.pump();
      if (tester.state<ScrollableState>(list).position.pixels == before) {
        down = !down;
      }
    }
    await tester.pump(const Duration(milliseconds: 50));
  }
}

/// Brings [finder] into view and touches it.
Future<void> _touch(WidgetTester tester, Finder finder) async {
  await _reveal(tester, finder);
  await tester.ensureVisible(finder);
  await _quiet(tester);
  await tester.tap(finder);
  await tester.pump();
}

// ------------------------------------------------------------- the start

/// Starts the application at [place] (the manner of _start of
/// save_and_kill_test.dart); [_home] then waits for its home screen.
Future<StartedApplication> _start(WidgetTester tester, _Place place) async {
  await tester.pumpWidget(const SizedBox.shrink());
  final started = startApplication(
    logDirectory: place.logs,
    settings: place.settings,
    databaseLocation: place.location,
    locale: const Locale('en'),
  );
  await started.ready;
  return started;
}

/// Accepts the disclaimer if it is shown, checks that no checklist is in
/// progress, and waits for the home screen to have read its data, with the
/// waits of real time of this file.
Future<void> _home(WidgetTester tester, StartedApplication started) async {
  bool shown() => _shown(HomeScreen) || _shown(RunScreen);
  final end = DateTime.now().add(_patience);
  while (!shown()) {
    if (DateTime.now().isAfter(end)) {
      fail('OUTCOMES: the application not shown');
    }
    final accept = find.widgetWithText(FilledButton, _en.disclaimerAccept);
    if (accept.evaluate().isNotEmpty) {
      await tester.ensureVisible(accept);
      await tester.tap(accept);
    }
    await tester.pump(const Duration(milliseconds: 100));
  }
  final running = await (await started.data.runs()).inProgress();
  if (running != null) {
    fail(
      'OUTCOMES: a checklist is already in progress (run ${running.runId} '
      'on ${running.unitName}): one checklist at a time; cancel it first',
    );
  }
  await _waitFor(
    tester,
    () => find.text(_en.homeUnitsHeader).evaluate().isNotEmpty,
    'the home screen read',
  );
  await _quiet(tester);
}

/// Stops the application [started] (the manner of save_and_kill_test.dart),
/// after real time for the writes still running (decision D67 (a)).
Future<void> _stop(WidgetTester tester, StartedApplication started) async {
  for (var i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 20));
  }
  await tester.pumpWidget(const SizedBox.shrink());
  for (var i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 20));
  }
  await started.timerAlerts.stop();
  await started.touches.stop();
  await started.reminders.stop();
  await started.data.close();
  started.handlers.restore();
}

/// The unit of the test: found by its name, or made of the shipped
/// Sidewinder with one galvanic cell per position installed today, so that
/// a start on today is not refused (decision D61 (a)). Made through the
/// units repository, as save_and_kill_test.dart makes it.
Future<int> _unit(StartedApplication started) async {
  final units = await started.data.units();
  for (final unit in await units.currentUnits()) {
    if (unit.name == _unitName) return unit.id;
  }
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
  return unit;
}

/// The one list that the unit starts (the shipped Sidewinder has one).
Future<int> _definition(RunsRepository runs, int unitId) async {
  final lists = await runs.startableLists(unitId);
  if (lists.length != 1) {
    fail('OUTCOMES: the unit starts ${lists.length} lists, not one');
  }
  return lists.single.definitionId;
}

/// Opens the screen of the unit from the home screen, by its card.
Future<void> _openUnit(WidgetTester tester, int unitId) async {
  await _touch(tester, find.byKey(ValueKey('unit:$unitId')));
  await _waitFor(
    tester,
    () =>
        _shown(UnitScreen) &&
        find.byKey(const Key('unitName')).evaluate().isNotEmpty,
    'the screen of the unit',
  );
  await _quiet(tester);
}

/// Touches [start] (a "start" button of the list), chooses Metric when the
/// choice is asked (decision D65 (f)), waits for the run screen to have read
/// its run, and gives the run started and whether the choice was asked.
Future<(int, bool)> _startRun(
  WidgetTester tester,
  RunsRepository runs,
  Finder start,
) async {
  await _touch(tester, start);
  var asked = false;
  final end = DateTime.now().add(_patience);
  while (!_runScreenRead()) {
    if (DateTime.now().isAfter(end)) {
      fail('OUTCOMES: the start opened no run screen');
    }
    final metric = find.byKey(const ValueKey('startSystem:metric'));
    if (!asked && metric.evaluate().isNotEmpty) {
      expect(find.byKey(const Key('startSystemDialog')), findsOneWidget);
      asked = true;
      await _quiet(tester);
      await tester.tap(metric);
    }
    await tester.pump(const Duration(milliseconds: 50));
  }
  await _quiet(tester);
  final running = await runs.inProgress();
  if (running == null) fail('OUTCOMES: the run screen shows no run started');
  return (running.runId, asked);
}

/// Starts the list from the screen of the unit [unitId] (opened from the
/// home screen when it is not shown).
Future<(int, bool)> _startFromUnit(
  WidgetTester tester,
  RunsRepository runs,
  int unitId,
  int definitionId,
) async {
  if (!_shown(UnitScreen)) await _openUnit(tester, unitId);
  return _startRun(
    tester,
    runs,
    find.descendant(
      of: find.byKey(const Key('unitStarts')),
      matching: find.byKey(ValueKey('startList:$definitionId')),
    ),
  );
}

/// The run [runId] as the repository reads it.
Future<RunView> _view(RunsRepository runs, int runId) async =>
    switch (await runs.run(runId)) {
      RunOpened(:final view) => view,
      final other => fail('OUTCOMES: run $runId not opened: $other'),
    };

// ---------------------------------------------------------- the answers

/// Passes the step [stepKey] in one touch on its box, and waits until the
/// repository has it passed.
Future<void> _pass(
  WidgetTester tester,
  RunsRepository runs,
  int runId,
  String stepKey,
) async {
  await _touch(tester, find.byKey(ValueKey('runBox.$stepKey')));
  await _readUntil(
    tester,
    () => _view(runs, runId),
    (view) =>
        view.rows.firstWhere((r) => r.key == stepKey).step?.state ==
        AnswerState.passed,
    'step $stepKey passed',
  );
}

/// One value typed on the run screen, as the record must show it.
final class _Typed {
  _Typed({
    required this.stepKey,
    required this.label,
    required this.typed,
    required this.unit,
  });

  /// The row that holds it (where the record draws it).
  final String stepKey;

  /// The label of its field.
  final String label;

  /// What was typed.
  final String typed;

  /// Its unit, for a number; null for a text.
  final RunUnit? unit;

  bool get isNumber => unit != null;

  @override
  String toString() => '$stepKey "$label" = "$typed"';
}

/// The invented reading of the target [target], or a failure that names it:
/// the view asks for a value this file has no invented reading for.
String _inventedFor(RunValueTarget target, int? position, bool text) {
  final String? value = text
      ? _inventedTexts[target.valueKey]
      : position != null && _inventedWorksheet.containsKey(target.valueKey)
      ? _inventedWorksheet[target.valueKey]![position]
      : _inventedNumbers[target.valueKey];
  if (value == null) {
    fail(
      'OUTCOMES: the view asks for $target (position $position) and this '
      'test has no invented reading for it',
    );
  }
  return value;
}

/// Types [text] in the number field of [target], and waits until the
/// repository holds it. The field of a value of one cell names the cell
/// [position] that the view gives its slot (the review of wave 4, task X,
/// "Should be corrected" 1: the record is found by the label read here, so
/// labels wrong in the same way on the run screen and in the record passed;
/// round K16 (f)).
Future<_Typed> _typeNumber(
  WidgetTester tester,
  RunsRepository runs,
  int runId,
  RunValueTarget target,
  RunNumberSpec spec,
  String text, {
  required int? position,
  bool inWorksheet = false,
}) async {
  final field = find.byWidgetPredicate(
    (w) => w is RunNumberField && w.slot.target == target && !w.readOnly,
  );
  await _waitFor(
    tester,
    () => field.evaluate().length == 1,
    'one field of $target',
  );
  final label = tester.widget<RunNumberField>(field).label;
  if (position != null) {
    _expectNamesCell(label, position, target, inWorksheet: inWorksheet);
  }
  final input = find.descendant(of: field, matching: find.byType(TextField));
  await tester.ensureVisible(input);
  await _quiet(tester);
  await tester.enterText(input, text);
  await tester.pump();
  final number = ExactDecimal.parse(text);
  await _readUntil(
    tester,
    () => _view(runs, runId),
    (view) => _slotOf(view, target)?.entry == RunEntryNumber(number),
    '$target saved as $text',
  );
  return _Typed(
    stepKey: target.stepKey,
    label: label,
    typed: text,
    unit: spec.unit,
  );
}

/// Checks that [label], the label of the field of [target], is the label of
/// a value of the cell at [position]: of a value of a row (runCellValue),
/// or of a cell of a worksheet [inWorksheet] (worksheetFieldLabel of
/// worksheetCellName). The words are read from the translation file: the
/// words around the position and the label of the value or of the column
/// are not typed here.
void _expectNamesCell(
  String label,
  int position,
  RunValueTarget target, {
  required bool inWorksheet,
}) {
  const mark = '\u0000';
  final words =
      (inWorksheet
              ? _en.worksheetFieldLabel(_en.worksheetCellName(position), mark)
              : _en.runCellValue('$position', mark))
          .split(mark);
  expect(words, hasLength(2), reason: 'the label of the value comes once');
  expect(
    label.startsWith(words.first) &&
        label.endsWith(words.last) &&
        label.length > words.first.length + words.last.length,
    isTrue,
    reason:
        'the field of $target names the cell at position $position: '
        '"$label"',
  );
}

/// Types [text] in the text field of the value [target], and waits until the
/// repository holds it.
Future<_Typed> _typeText(
  WidgetTester tester,
  RunsRepository runs,
  int runId,
  RunValueTarget target,
  String text,
) async {
  final value = find.byWidgetPredicate(
    (w) =>
        w is RunValue &&
        w.row.key == target.stepKey &&
        w.value.valueKey == target.valueKey,
  );
  final field = find.descendant(of: value, matching: find.byType(RunTextField));
  await _waitFor(
    tester,
    () => field.evaluate().length == 1,
    'one text field of $target',
  );
  final label = tester.widget<RunTextField>(field).label;
  final input = find.descendant(of: field, matching: find.byType(TextField));
  await tester.ensureVisible(input);
  await _quiet(tester);
  await tester.enterText(input, text);
  await tester.pump();
  await _readUntil(
    tester,
    () => _view(runs, runId),
    (view) => _slotOf(view, target)?.entry == RunEntryText(text),
    '$target saved as "$text"',
  );
  return _Typed(stepKey: target.stepKey, label: label, typed: text, unit: null);
}

/// The slot of [target] in [view]: a value of a row, or a cell of a
/// worksheet at the row that fills it.
RunValueSlot? _slotOf(RunView view, RunValueTarget target) {
  for (final row in view.rows) {
    for (final value in row.values) {
      for (final slot in value.slots) {
        if (slot.target == target) return slot;
      }
    }
    for (final sheet in row.worksheets) {
      for (final line in sheet.lines) {
        for (final cell in line.cells) {
          if (cell case RunWorksheetTyped(:final slot, atThisRow: true)
              when slot.target == target) {
            return slot;
          }
        }
      }
    }
  }
  return null;
}

/// Types an invented reading in every value of [view] that stops its
/// completion, as the view says ([RunValueSlot.blocksCompletion]).
Future<List<_Typed>> _typeMissing(
  WidgetTester tester,
  RunsRepository runs,
  int runId,
  RunView view,
) async {
  final typed = <_Typed>[];
  for (final row in view.rows) {
    for (final value in row.values) {
      for (final slot in value.slots) {
        final target = slot.target;
        if (!slot.blocksCompletion || target == null) continue;
        if (value.type == const Known(ValueType.text)) {
          typed.add(
            await _typeText(
              tester,
              runs,
              runId,
              target,
              _inventedFor(target, null, true),
            ),
          );
        } else {
          typed.add(
            await _typeNumber(
              tester,
              runs,
              runId,
              target,
              value.spec,
              _inventedFor(target, slot.position?.position, false),
              position: slot.position?.position,
            ),
          );
        }
      }
    }
    for (final sheet in row.worksheets) {
      for (final line in sheet.lines) {
        for (final (i, cell) in line.cells.indexed) {
          if (cell case RunWorksheetTyped(:final slot, atThisRow: true)
              when slot.blocksCompletion && slot.target != null) {
            typed.add(
              await _typeNumber(
                tester,
                runs,
                runId,
                slot.target!,
                sheet.columns[i].spec,
                _inventedFor(slot.target!, line.position.position, false),
                position: line.position.position,
                inWorksheet: true,
              ),
            );
          }
        }
      }
    }
  }
  return typed;
}

/// What the record draws for [typed]: the label and the value as a read-only
/// field draws it (RunNumberField and RunTextField, read-only).
List<String> _recordTexts(WidgetTester tester, Finder field, _Typed typed) {
  if (!typed.isNumber) return [_en.runLabelledValue(typed.label, typed.typed)];
  final shown = shownNumber(
    tester.element(field.first),
    ExactDecimal.parse(typed.typed),
  );
  final unit = unitText(_en, typed.unit!);
  return [
    _en.runLabelledValue(
      typed.label,
      unit == null ? shown : _en.runNumberWithUnit(shown, unit),
    ),
  ];
}

/// What a read-only field says of its value: the text it draws; for a
/// reading drawn alone at its cell of the worksheet (decision D72 (b)), what
/// a screen reader hears, which names the cell and the column, and which
/// must end with the value drawn.
String? _heard(Text text) {
  final heard = text.semanticsLabel;
  final drawn = text.data;
  if (heard == null) return drawn;
  return drawn != null && drawn.isNotEmpty && heard.endsWith(drawn)
      ? heard
      : null;
}

/// Checks, on the record screen shown, that each value of [typed] is drawn,
/// in the row that holds it, as typed; gives the lines read.
Future<List<String>> _expectRecordShows(
  WidgetTester tester,
  List<_Typed> typed,
) async {
  final read = <String>[];
  for (final t in typed) {
    final row = find.byKey(ValueKey('recordRow.${t.stepKey}'));
    final field = find.descendant(
      of: row,
      matching: find.byWidgetPredicate(
        (w) => t.isNumber
            ? w is RunNumberField && w.readOnly && w.label == t.label
            : w is RunTextField && w.readOnly && w.label == t.label,
      ),
    );
    expect(field, findsWidgets, reason: 'the record draws $t');
    final expected = _recordTexts(tester, field, t);
    for (final element in field.evaluate()) {
      final texts = [
        for (final text
            in find
                .descendant(
                  of: find.byElementPredicate((e) => e == element),
                  matching: find.byType(Text),
                )
                .evaluate())
          _heard(text.widget as Text),
      ];
      expect(
        texts.any(expected.contains),
        isTrue,
        reason: 'the record draws $t as $expected; it draws $texts',
      );
      read.add(texts.firstWhere(expected.contains)!);
    }
  }
  return read;
}

// ---------------------------------------------------------- the closings

/// Opens the menu of the bar of the run screen and waits until [item] takes
/// a touch: the menu reads the run before it opens, then it animates
/// (docs/step-7/reviews/m5/wave-3-report-c.md, "FOR WAVE 4").
Future<void> _openMenu(WidgetTester tester, Key item) async {
  await _touch(tester, find.byKey(const Key('closingMenu')));
  await _waitFor(
    tester,
    () => find.byKey(item).evaluate().isNotEmpty,
    'the item $item of the menu',
  );
  await _quiet(tester);
}

/// Opens the history of the unit from its screen, and waits for its list.
Future<void> _openHistory(WidgetTester tester) async {
  await _touch(tester, find.byKey(const Key('pastChecklists')));
  await _waitFor(
    tester,
    () =>
        _shown(HistoryScreen) &&
        find.byKey(const Key('historyList')).evaluate().isNotEmpty,
    'the history of the unit',
  );
  await _quiet(tester);
}

/// The runs listed by the history screen shown, by their identifier, with
/// the outcome each row draws.
Map<int, String> _historyRows(WidgetTester tester) => {
  for (final element in find.byType(HistoryRow).evaluate())
    (element.widget as HistoryRow).entry.head.runId: tester
        .widget<Text>(
          find.descendant(
            of: find.byElementPredicate((e) => e == element),
            matching: find.byKey(const Key('historyOutcome')),
          ),
        )
        .data!,
};

/// Opens the record of [runId] from the history shown, by its row.
Future<void> _openRecord(WidgetTester tester, int runId) async {
  await _touch(tester, find.byKey(ValueKey('historyRow.$runId')));
  await _waitFor(
    tester,
    () =>
        _shown(RecordScreen) &&
        find.byKey(const Key('recordOutcome')).evaluate().isNotEmpty,
    'the record of run $runId',
  );
  await _quiet(tester);
}

/// Goes back one screen, as the back of the phone does.
Future<void> _back(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await _quiet(tester);
}

/// Whether the record shown has a control that takes input.
bool _recordTakesInput() =>
    find
        .descendant(
          of: find.byType(RecordScreen),
          matching: find.byType(TextField),
        )
        .evaluate()
        .isNotEmpty ||
    find
        .descendant(
          of: find.byType(RecordScreen),
          matching: find.byKey(const Key('closingComplete')),
        )
        .evaluate()
        .isNotEmpty;

// -------------------------------------------------------------- the tests

/// The completed run.
Future<void> _completed(WidgetTester tester, StartedApplication started) async {
  final tx4 = await _tx('TX4');
  final tx5 = await _tx('TX5');
  final tx6 = await _tx('TX6');
  final runs = await started.data.runs();
  final unitId = await _unit(started);
  final definitionId = await _definition(runs, unitId);
  await _reveal(tester, find.byKey(ValueKey('unit:$unitId')));
  final (runId, asked) = await _startFromUnit(
    tester,
    runs,
    unitId,
    definitionId,
  );
  if (_phase.isEmpty) {
    expect(asked, isTrue, reason: 'Metric or Imperial asked before a start');
  }

  // INVENTED: the location, typed in its header field, whose label is the
  // text of its row as the view gives it (never typed here).
  final opened = await _view(runs, runId);
  final locationLabel = rowText(
    tester.element(find.byType(RunScreen)),
    opened,
    opened.rows.firstWhere((r) => r.field == HeaderField.location),
  );
  final locationField = find.descendant(
    of: find.byWidgetPredicate(
      (w) => w is RunTextField && !w.readOnly && w.label == locationLabel,
    ),
    matching: find.byType(TextField),
  );
  await tester.ensureVisible(locationField);
  await _quiet(tester);
  await tester.enterText(locationField, _location);
  await tester.pump();
  await _readUntil(
    tester,
    () => _view(runs, runId),
    (view) => view.location == _location,
    'the location saved',
  );

  // Every mandatory step, as the view gives them, passed on its box.
  var view = await _view(runs, runId);
  final mandatory = [
    for (final row in view.rows)
      if (row.step?.tick == const Known(Tick.mandatory)) row.key,
  ];
  expect(mandatory, isNotEmpty);
  for (final key in mandatory) {
    await _pass(tester, runs, runId, key);
  }
  // Every value that then stops the completion, typed in its field.
  view = await _view(runs, runId);
  final typed = await _typeMissing(tester, runs, runId, view);
  view = await _view(runs, runId);
  expect(
    view.blockers,
    isEmpty,
    reason:
        'what stops the completion once every mandatory step and value '
        'is answered: ${view.blockers}',
  );
  await tester.testTextInput.receiveAction(TextInputAction.done);
  await _quiet(tester);

  // The first touch, on the big button that carries TX4: the final
  // confirmation, and nothing recorded.
  final big = find.byKey(const Key('closingComplete'));
  expect(find.descendant(of: big, matching: find.text(tx4)), findsOneWidget);
  await _touch(tester, big);
  await _waitFor(
    tester,
    () =>
        _shown(RunConfirmationScreen) &&
        find.byKey(const Key('closingCompleteConfirm')).evaluate().isNotEmpty,
    'the final confirmation',
  );
  await _quiet(tester);
  expect((await _view(runs, runId)).head.state, RunState.inProgress);
  expect(find.byKey(const Key('closingBlockersSentence')), findsNothing);
  final warnings = [
    for (final element
        in find
            .byWidgetPredicate(
              (w) =>
                  w.key is ValueKey<String> &&
                  (w.key! as ValueKey<String>).value.startsWith(
                    'closingWarning.',
                  ),
              skipOffstage: false,
            )
            .evaluate())
      (element.widget as NoticeBox).text,
  ];
  // What the confirmation says of the warnings of the invented readings:
  // printed with the line of the outcome, never asserted from a number of
  // this file.
  final critical = find.byKey(const Key('closingCritical')).evaluate().isEmpty
      ? ''
      : ', with a critical warning';
  final said = '${warnings.length} warning(s)$critical: $warnings';

  // The second touch, on the button of the confirmation that carries TX4.
  final confirm = find.byKey(const Key('closingCompleteConfirm'));
  expect(
    find.descendant(of: confirm, matching: find.text(tx4)),
    findsOneWidget,
  );
  await _touch(tester, confirm);
  await _waitFor(
    tester,
    () => _shown(RunCompletedScreen) && find.text(tx5).evaluate().isNotEmpty,
    'the completed screen',
  );
  await _quiet(tester);
  expect(find.text(tx5), findsOneWidget);
  expect(find.text(tx6), findsOneWidget);
  expect((await _view(runs, runId)).head.state, RunState.completed);

  // The unit, its history, the record.
  await _touch(tester, find.byKey(const Key('closingDone')));
  await _waitFor(
    tester,
    () =>
        _shown(UnitScreen) &&
        find.byKey(const Key('unitName')).evaluate().isNotEmpty,
    'the screen of the unit',
  );
  await _quiet(tester);
  await _openHistory(tester);
  final rows = _historyRows(tester);
  expect(rows[runId], _en.historyOutcomeCompleted);
  await _openRecord(tester, runId);
  expect(
    tester.widget<Text>(find.byKey(const Key('recordOutcome'))).data,
    _en.historyOutcomeCompleted,
  );
  expect(find.byKey(const Key('recordAbortReason')), findsNothing);
  // The location is read where the record shows it: in the header row of
  // the location when the list has one (the head of a record no longer
  // repeats what its header rows show), in the head of the record otherwise.
  final recorded = await _view(runs, runId);
  final locationRows = [
    for (final row in recorded.rows)
      if (row.field == HeaderField.location) row,
  ];
  if (locationRows.isEmpty) {
    expect(
      tester.widget<Text>(find.byKey(const Key('recordLocation'))).data,
      contains(_location),
    );
  } else {
    expect(find.byKey(const Key('recordLocation')), findsNothing);
    expect(
      find.descendant(
        of: find.byKey(ValueKey('recordRow.${locationRows.single.key}')),
        matching: find.textContaining(_location),
      ),
      findsOneWidget,
    );
  }
  expect(_recordTakesInput(), isFalse, reason: 'a read-only record');
  final shown = await _expectRecordShows(tester, typed);
  expect(find.text(tx5), findsNothing);
  // ignore: avoid_print
  print(
    'OUTCOMES: run $runId completed in two touches (the final confirmation '
    'listed $said); the history of the unit '
    'lists it as "${rows[runId]}"; its record shows the ${typed.length} '
    'values typed: $shown',
  );
  await _back(tester);
  await _back(tester);
}

/// The aborted run.
Future<void> _aborted(WidgetTester tester, StartedApplication started) async {
  final tx5 = await _tx('TX5');
  final tx6 = await _tx('TX6');
  final tx7 = await _tx('TX7');
  final tx14 = await _tx('TX14');
  final runs = await started.data.runs();
  final unitId = await _unit(started);
  final definitionId = await _definition(runs, unitId);
  await _reveal(tester, find.byKey(ValueKey('unit:$unitId')));
  final (runId, _) = await _startFromUnit(tester, runs, unitId, definitionId);

  // A few steps answered: the first two mandatory steps of the view, and the
  // first number value of the view that this file has an invented reading
  // for (a value that a step not yet ticked does not ask yet: what is typed
  // is saved all the same).
  var view = await _view(runs, runId);
  final mandatory = [
    for (final row in view.rows)
      if (row.step?.tick == const Known(Tick.mandatory)) row.key,
  ].take(2).toList();
  for (final key in mandatory) {
    await _pass(tester, runs, runId, key);
  }
  view = await _view(runs, runId);
  final (value, target, position) = [
    for (final row in view.rows)
      for (final value in row.values)
        for (final slot in value.slots)
          if (slot.target != null &&
              value.type != const Known(ValueType.text) &&
              _inventedNumbers.containsKey(slot.target!.valueKey))
            (value, slot.target!, slot.position?.position),
  ].first;
  final typed = await _typeNumber(
    tester,
    runs,
    runId,
    target,
    value.spec,
    _inventedFor(target, null, false),
    position: position,
  );
  await tester.testTextInput.receiveAction(TextInputAction.done);
  await _quiet(tester);

  // The abort from the bar (TX14), its reason and its second confirmation.
  await _openMenu(tester, const Key('closingMenuAbort'));
  expect(
    find.descendant(
      of: find.byKey(const Key('closingMenuAbort')),
      matching: find.text(tx14),
    ),
    findsOneWidget,
  );
  await _touch(tester, find.byKey(const Key('closingMenuAbort')));
  await _waitFor(tester, () => _shown(AbortDialog), 'the abort dialog');
  await _quiet(tester);
  expect(
    (await _view(runs, runId)).head.state,
    RunState.inProgress,
    reason: 'nothing aborted before the second confirmation',
  );
  await tester.enterText(
    find.byKey(const Key('closingAbortReason')),
    _abortReason,
  );
  await tester.pump();
  await _touch(tester, find.byKey(const Key('closingAbortConfirm')));
  await _waitFor(
    tester,
    () =>
        !_shown(AbortDialog) &&
        _shown(UnitScreen) &&
        find.byKey(const Key('unitName')).evaluate().isNotEmpty,
    'the screen of the unit after the abort',
  );
  await _quiet(tester);
  expect(find.text(tx5), findsNothing);
  expect(find.text(tx6), findsNothing);
  final head = (await _view(runs, runId)).head;
  expect(head.state, RunState.aborted);
  expect(head.abortReason, _abortReason);

  await _openHistory(tester);
  final rows = _historyRows(tester);
  expect(rows[runId], tx7);
  await _openRecord(tester, runId);
  expect(tester.widget<Text>(find.byKey(const Key('recordOutcome'))).data, tx7);
  final reason = tester
      .widget<Text>(find.byKey(const Key('recordAbortReason')))
      .data;
  expect(reason, _en.historyAbortReason(_abortReason));
  expect(_recordTakesInput(), isFalse, reason: 'a read-only record');
  final shown = await _expectRecordShows(tester, [typed]);
  expect(find.text(tx5), findsNothing);
  expect(find.text(tx6), findsNothing);
  // ignore: avoid_print
  print(
    'OUTCOMES: run $runId aborted from the bar with a reason; the history of '
    'the unit lists it as "${rows[runId]}"; its record says "$reason" and '
    'shows the value typed: $shown; no closing line',
  );
  await _back(tester);
  await _back(tester);
}

/// The cancelled run, then a new run started and cancelled too.
Future<void> _cancelled(WidgetTester tester, StartedApplication started) async {
  final runs = await started.data.runs();
  final unitId = await _unit(started);
  final definitionId = await _definition(runs, unitId);
  final before = {
    for (final entry in (await runs.summaries(unitId))!)
      entry.head.runId: entry.head.state,
  };
  await _reveal(tester, find.byKey(ValueKey('unit:$unitId')));
  final (runId, _) = await _startFromUnit(tester, runs, unitId, definitionId);
  final view = await _view(runs, runId);
  final first = view.rows
      .firstWhere((r) => r.step?.tick == const Known(Tick.mandatory))
      .key;
  await _pass(tester, runs, runId, first);

  Future<void> cancel(int id) async {
    await _openMenu(tester, const Key('closingMenuCancel'));
    await _touch(tester, find.byKey(const Key('closingMenuCancel')));
    await _waitFor(tester, () => _shown(CancelDialog), 'the cancel dialog');
    await _quiet(tester);
    expect(
      await runs.run(id),
      isA<RunOpened>(),
      reason: 'nothing cancelled before the confirmation',
    );
    await _touch(tester, find.byKey(const Key('closingCancelConfirm')));
    await _waitFor(
      tester,
      () => !_shown(RunScreen) && !_shown(CancelDialog) && _shown(HomeScreen),
      'the home screen after the cancel',
    );
    await _quiet(tester);
    expect(await runs.run(id), const RunGone());
  }

  await cancel(runId);

  // A new run CAN start: from the home screen when it shows the start of the
  // unit of the test (the default unit), else from the screen of the unit.
  final homeStart = find.descendant(
    of: find.byWidgetPredicate((w) => w is RunStartRows && w.unitId == unitId),
    matching: find.byKey(ValueKey('startList:$definitionId')),
  );
  await _reveal(tester, find.byKey(ValueKey('unit:$unitId')));
  // On temporary folders the unit of the test is the only unit, so the
  // default one, and the home screen shows its start.
  if (_phase.isEmpty) await _reveal(tester, homeStart);
  final fromHome = homeStart.evaluate().isNotEmpty;
  final (again, _) = fromHome
      ? await _startRun(tester, runs, homeStart)
      : await _startFromUnit(tester, runs, unitId, definitionId);
  expect((await _view(runs, again)).head.state, RunState.inProgress);
  await cancel(again);

  // Nothing of either in the history of the unit.
  await _openUnit(tester, unitId);
  await _openHistory(tester);
  final rows = _historyRows(tester);
  expect(rows.keys.toSet(), before.keys.toSet());
  final after = {
    for (final entry in (await runs.summaries(unitId))!)
      entry.head.runId: entry.head.state,
  };
  expect(after, before);
  final running = await runs.inProgress();
  expect(running, isNull);
  // ignore: avoid_print
  print(
    'OUTCOMES: run $runId cancelled after one step; run $again started after '
    'it from the ${fromHome ? 'home screen' : 'screen of the unit'} and '
    'cancelled; the history of the unit lists neither '
    '(${rows.length} run(s), as before: ${rows.keys.toList()})',
  );
  // ignore: avoid_print
  print('OUTCOMES: run left in progress: ${running?.runId ?? 'none'}');
  await _back(tester);
  await _back(tester);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() => ErrorHandlers.installed?.restore());

  late _Place place;
  Directory? root;
  if (_phase.isEmpty) {
    setUpAll(() async {
      root = await Directory.systemTemp.createTemp('outcomes-');
      place = _Place(
        location: _Folders(root!),
        logs: _Logs(Directory('${root!.path}/logs')),
        settings: InMemorySettingsStore(),
      );
    });
    tearDownAll(() => root?.delete(recursive: true));

    // On the Linux target only, which runs in the repository: a device has
    // no copy of it.
    if (Platform.isLinux) {
      test('the sentences quoted by the names of the tests are in '
          'REQUIREMENTS.md, word for word', () {
        final requirements = File('REQUIREMENTS.md')
            .readAsStringSync()
            .replaceAll('\n', ' ');
        for (final sentence in _quoted) {
          expect(requirements, contains(sentence));
        }
      });
    }
  } else {
    setUpAll(() => expect(_devicePhases, contains(_phase)));
    place = _Place(
      location: const ApplicationSupportDatabaseLocation(),
      logs: const ApplicationSupportLogDirectory(),
      settings: SharedPreferencesSettingsStore(),
    );
  }

  Future<void> run(
    WidgetTester tester,
    Future<void> Function(WidgetTester, StartedApplication) outcome,
  ) async {
    final started = await _start(tester, place);
    try {
      await _home(tester, started);
      await outcome(tester, started);
    } finally {
      await _stop(tester, started);
    }
  }

  testWidgets(
    'CHK-10, REQUIREMENTS.md line 171: "$_chk10" (the part of the '
    'application as it starts: the big button carries the question, TX4, '
    'and the checklist is marked completed through it; TWO touches, the big '
    'button then TX4 on the final confirmation, as Arnaud\'s "Yes." to '
    'Q24: present behaviour, not decided (W8), line 171 still says one '
    'click). CHK-11, line 172: "$_chk11" (TX5 and TX6 after the '
    'completion). CHK-16, line 178: "$_chk16" (the completed run in the '
    'history of its unit, its row opens a record with no field, which '
    'shows each value as typed)',
    (tester) => run(tester, _completed),
  );

  testWidgets(
    'CHK-12, line 173: "$_chk12"; CHK-33: "$_chk33" (the part: in '
    'the middle of a run, from the bar, TX14); CHK-34: "$_chk34" (nothing '
    'aborted before it); CHK-35: "$_chk35" (with a reason, kept and shown '
    'on the record); CHK-39: "$_chk39" (neither TX5 nor TX6); CHK-36: '
    '"$_chk36" (listed as TX7, its record says so). CHK-16, line 178: '
    '"$_chk16" (the aborted run)',
    (tester) => run(tester, _aborted),
  );

  testWidgets(
    'CHK-22, line 168: "$_chk22"; CHK-24: "$_chk24" (nothing '
    'cancelled before it); CHK-25: "$_chk25" (the part: after a step is '
    'answered); CHK-23: "$_chk23" (the part that the screens show: the '
    'history of the unit lists nothing of it). Then a new run starts, and '
    'is cancelled too: no run is left in progress',
    (tester) => run(tester, _cancelled),
  );
}
