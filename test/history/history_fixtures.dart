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

// Test fixtures of the history (task H of the trip build): the list of the
// past checklists of a unit and the record of one of them.
//
// [recordOf] turns a view of a run into the view of a RECORD, as the runs
// repository gives it (lib/data/repositories/run_view.dart, `RunRecord`):
// no target anywhere (nothing can be written), no fresh judgement of the
// age of a cell (`RunEntryCellAge.judged` is null), the outcome and the
// reason of an abort in the head. [fixtureRecord] is such a record of the
// INVENTED view of the run screen with every row kind of the Sidewinder
// list (test/ui/run/run_fixtures.dart, `sidewinderShapedView`), with a
// warning at each level, an "at least", a "not judged", an unplaced
// `notJudgedAtClosing`, a value per cell whose cell is not the one the
// unit holds at that position today, a cell age with no judgement and a
// timer that never ran. Every key, text, number, question and judgement
// is INVENTED (the keys and the texts say "fixture"): no limit, level,
// duration or sentence of a sheet is typed here.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/navigation/routes/history_routes.dart';
import 'package:universal_ccr_checklist/rules/timer_model.dart' show rowTimerOf;
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';
import 'package:universal_ccr_checklist/ui/run/run_row_parts.dart';

import '../support/app_fixtures.dart';
import '../support/fake_runs_repository.dart';
import '../support/units_fixtures.dart' show fixtureUnitDetail, fixtureUnitWith;
import '../timers/support/timer_fixtures.dart'
    show rowOf, shippedCellTypes, shippedSidewinder;
import '../ui/run/run_fixtures.dart';

export '../ui/run/run_fixtures.dart'
    show
        fixtureHead,
        fixtureRunId,
        fixtureText,
        fixtureWarning,
        sidewinderShapedView;

/// TEST FIXTURE: the unit of the history of the tests.
const int fixtureUnitId = 3;

/// TEST FIXTURE, INVENTED: the reason typed for an abort.
const String fixtureAbortReason = 'Fixture reason: a cell reads too low';

/// TEST FIXTURE, INVENTED: the number of a cell that is NOT the cell the
/// unit holds at position 2 today: the cell stored with a value of the
/// record (a cell changed since), which the record keeps.
const int fixtureStoredCellId = 902;

/// TEST FIXTURE, INVENTED: when the timer of the held step was started.
final DateTime fixtureStartedAt = DateTime.utc(2026, 12, 6, 8, 40);

/// TEST FIXTURE, INVENTED: the time that test was held.
const Duration fixtureHeld = Duration(minutes: 2, seconds: 5);

/// The timer of the row [rowId] of the shipped Sidewinder list, as the
/// timer model builds it (the duration is the sheet's, never typed here).
RowTimer shippedTimer(String rowId) =>
    rowTimerOf(rowOf(shippedSidewinder(), rowId), shippedCellTypes());

/// The head of [head] closed as [state], with [abortReason].
RunHead closedHead(RunHead head, RunState state, {String? abortReason}) =>
    RunHead(
      runId: head.runId,
      unitId: head.unitId,
      unitName: head.unitName,
      state: state,
      date: head.date,
      time: head.time,
      listTitle: head.listTitle,
      listLanguage: head.listLanguage,
      lastChangedAt: head.lastChangedAt,
      abortReason: abortReason,
    );

/// [slot] as a record gives it: no target, no fresh judgement of a cell age.
RunValueSlot recordSlot(RunValueSlot slot, {RunPosition? position}) =>
    RunValueSlot(
      position: position ?? slot.position,
      entry: switch (slot.entry) {
        RunEntryCellAge(:final installationDate, :final age, :final dates) =>
          RunEntryCellAge(
            installationDate: installationDate,
            age: age,
            dates: dates,
          ),
        final other => other,
      },
      judgements: slot.judgements,
    );

/// [row] as a record gives it.
RunRowView recordRow(RunRowView row, {RunPosition? Function(int i)? moved}) =>
    RunRowView(
      key: row.key,
      kind: row.kind,
      text: row.text,
      number: row.number,
      parentKey: row.parentKey,
      field: row.field,
      step: row.step,
      values: [
        for (final value in row.values)
          RunValueView(
            valueKey: value.valueKey,
            type: value.type,
            spec: value.spec,
            label: value.label,
            options: value.options,
            slots: [
              for (final (i, slot) in value.slots.indexed)
                recordSlot(slot, position: moved?.call(i)),
            ],
          ),
      ],
      valuesNotDecided: row.valuesNotDecided,
      timed: row.timed,
      worksheets: [
        for (final sheet in row.worksheets)
          RunWorksheetView(
            worksheetId: sheet.worksheetId,
            title: sheet.title,
            columns: sheet.columns,
            lines: [
              for (final line in sheet.lines)
                RunWorksheetLine(
                  position: line.position,
                  cells: [
                    for (final cell in line.cells)
                      switch (cell) {
                        RunWorksheetTyped(:final slot, :final atThisRow) =>
                          RunWorksheetTyped(
                            recordSlot(slot),
                            atThisRow: atThisRow,
                          ),
                        final other => other,
                      },
                  ],
                ),
            ],
            shows: sheet.shows,
          ),
      ],
      printedDurations: row.printedDurations,
      shows: row.shows,
      judgements: row.judgements,
      appliesNotDecided: row.appliesNotDecided,
    );

/// [view] as the record of a run closed as [state] gives it: no target, no
/// fresh judgement of a cell age, nothing that stops a completion; the
/// rows whose key is in [rowsMoved] place their values per cell by the
/// positions [moved] gives (what was stored with each value).
RunView recordOf(
  RunView view, {
  RunState state = RunState.completed,
  String? abortReason,
  List<RunJudgementView>? unplaced,
  Map<String, RunPosition? Function(int i)> rowsMoved = const {},
}) {
  RunRowView row(RunRowView r) => recordRow(r, moved: rowsMoved[r.key]);
  return RunView(
    head: closedHead(view.head, state, abortReason: abortReason),
    diverName: view.diverName,
    location: view.location,
    buddy: view.buddy,
    notes: view.notes,
    unitCellCount: view.unitCellCount,
    appTextsLanguage: view.appTextsLanguage,
    headers: [for (final h in view.headers) row(h)],
    sections: [
      for (final s in view.sections)
        RunSectionView(
          id: s.id,
          title: s.title,
          rows: [for (final r in s.rows) row(r)],
        ),
    ],
    unplaced: unplaced ?? view.unplaced,
  );
}

/// TEST FIXTURE: the warning a closing records when the rules could not
/// judge an aborted run (`notJudgedAtClosing`), at an INVENTED level.
JudgedWarning fixtureNotJudgedAtClosing({
  WarningLevel level = WarningLevel.warning,
}) => fixtureWarning(
  level,
  stepKey: 'fixture.run',
  cause: WarningCause.notJudgedAtClosing,
);

/// TEST FIXTURE: the judgements of the record, by key, as the run fixture
/// takes them: a warning at each level and a "not judged" on the failed
/// step R8; an "at least" on the timed step R35's row; a warning on the
/// battery value V14.
Map<String, List<RunJudgementView>> fixtureRecordJudged() => {
  'fixture.R8': [
    RunWarningAt(fixtureWarning(WarningLevel.critical)),
    RunWarningAt(fixtureWarning(WarningLevel.info)),
    const RunNotJudged(
      NotJudged(
        place: RunPlace(stepKey: 'fixture.R8'),
        what: null,
        why: Because(NotJudgedReason.cellTypeUnknown),
      ),
    ),
  ],
  'fixture.V14': [
    RunWarningAtLeast(
      fixtureWarning(WarningLevel.warning, stepKey: 'fixture.R20'),
      mayBeHigher: const [WaitsFor('fixture.Q17')],
    ),
  ],
  'fixture.C1.1': [
    RunWarningAt(
      fixtureWarning(
        WarningLevel.warning,
        stepKey: 'fixture.R11',
        cause: WarningCause.valueLimit,
      ),
    ),
  ],
};

/// TEST FIXTURE, INVENTED: the readings typed at R11 (the first half of the
/// worksheet), by position.
Map<String, RunEntry> fixtureRecordEntries() => {
  'fixture.C1.1': RunEntryNumber(ExactDecimal.parse('10.1')),
  'fixture.C1.2': RunEntryNumber(ExactDecimal.parse('10.2')),
  'fixture.C1.3': RunEntryNumber(ExactDecimal.parse('10.3')),
  'fixture.C3.1': RunEntryNumber(ExactDecimal.parse('46.1')),
  'fixture.C3.2': RunEntryNumber(ExactDecimal.parse('46.2')),
  'fixture.C3.3': RunEntryNumber(ExactDecimal.parse('46.3')),
  'fixture.V14': RunEntryNumber(ExactDecimal.parse('3.9')),
  'fixture.V9': const RunEntryText('Fixture text typed'),
  'fixture.V8': RunEntryNumber(ExactDecimal.parse('32')),
};

/// TEST FIXTURE: the record of the INVENTED run with every row kind, closed
/// as [state]: steps passed, failed, skipped and not answered; a warning at
/// each level, an "at least", a "not judged"; the unplaced warning that the
/// run could not be judged at its abort (an aborted record only, as the
/// closing records it); the ages of R10 with no judgement, the value of R10
/// at position 2 placed on the cell stored with it
/// ([fixtureStoredCellId]); the timer of R35 that never ran (the shipped
/// timer of row R35), and a step timed by the shipped timer of row R37,
/// held [fixtureHeld].
RunRecord fixtureRecord({
  RunState state = RunState.completed,
  RunHashCheck hash = RunHashCheck.matches,
  bool showsDraftNotice = true,
  String? abortReason,
  Map<String, AnswerState>? states,
}) {
  final view = sidewinderShapedView(
    state: RunState.completed,
    states:
        states ??
        const {
          'fixture.R8': AnswerState.failed,
          'fixture.R9': AnswerState.passed,
          'fixture.R10': AnswerState.passed,
          'fixture.R11': AnswerState.passed,
          'fixture.R13': AnswerState.passed,
          'fixture.R15': AnswerState.skipped,
          'fixture.R35': AnswerState.passed,
          'fixture.R42': AnswerState.passed,
        },
    entries: fixtureRecordEntries(),
    judged: fixtureRecordJudged(),
    r35Timer: RunTimedView(
      timer: shippedTimer('sidewinder.R35'),
      record: TimerRecord.none,
    ),
    extra: [
      fixtureStep(
        'fixture.R37',
        16,
        'Fixture timed step held',
        state: AnswerState.passed,
        timed: RunTimedView(
          timer: shippedTimer('sidewinder.R37'),
          record: TimerRecord(startedAt: fixtureStartedAt, held: fixtureHeld),
        ),
      ),
    ],
    notes: 'Fixture notes typed',
  );
  return RunRecord(
    view: recordOf(
      view,
      state: state,
      abortReason: abortReason,
      unplaced: [
        if (state == RunState.aborted)
          RunWarningAt(fixtureNotJudgedAtClosing()),
      ],
      rowsMoved: {
        'fixture.R10': (i) => i == 1
            ? const RunCellAtPosition(2, cellId: fixtureStoredCellId)
            : null,
      },
    ),
    hash: hash,
    showsDraftNotice: showsDraftNotice,
  );
}

/// TEST FIXTURE: a line of the history of the unit [fixtureUnitId].
RunHistoryEntry fixtureEntry({
  required int runId,
  required RunState state,
  required CalendarDate date,
  ClockTime? time,
  Map<WarningLevel, int> recorded = const {},
  String title = 'Fixture list',
}) => RunHistoryEntry(
  head: RunHead(
    runId: runId,
    unitId: fixtureUnitId,
    unitName: 'Fixture unit',
    state: state,
    date: date,
    time: time,
    listTitle: fixtureText(title),
    listLanguage: 'en',
    lastChangedAt: DateTime.utc(date.year, date.month, date.day, 9),
    abortReason: state == RunState.aborted ? fixtureAbortReason : null,
  ),
  recordedWarnings: recorded,
);

/// TEST FIXTURE: the history of the unit: newest first, as the repository
/// gives it: the run in progress, a completed run with a critical warning,
/// an aborted run with warnings below critical, a completed run with none.
List<RunHistoryEntry> fixtureEntries() => [
  fixtureEntry(
    runId: 44,
    state: RunState.inProgress,
    date: CalendarDate(2026, 12, 7),
    time: ClockTime(7, 5),
    title: 'Fixture list in progress',
  ),
  fixtureEntry(
    runId: 43,
    state: RunState.completed,
    date: CalendarDate(2026, 12, 6),
    time: ClockTime(8, 15),
    recorded: const {WarningLevel.critical: 1, WarningLevel.warning: 2},
    title: 'Fixture list completed critical',
  ),
  fixtureEntry(
    runId: 42,
    state: RunState.aborted,
    date: CalendarDate(2026, 12, 5),
    time: ClockTime(6, 30),
    recorded: const {WarningLevel.warning: 2, WarningLevel.info: 1},
    title: 'Fixture list aborted',
  ),
  fixtureEntry(
    runId: 41,
    state: RunState.completed,
    date: CalendarDate(2026, 12, 4),
    title: 'Fixture list completed clean',
  ),
];

/// TEST FIXTURE: the data of the application with [runs] and the unit
/// [fixtureUnitId], a draft when [draft].
FixedApplicationData historyData(FakeRunsRepository runs, {bool draft = true}) {
  final units = FakeUnitsRepository()
    ..units[fixtureUnitId] = fixtureUnitDetail(
      fixtureUnitWith(id: fixtureUnitId, showsDraftNotice: draft),
    );
  return FixedApplicationData(runs: runs, units: units);
}

/// Opens the past checklists of the unit [unitId] ([fixtureUnitId] by
/// default) from the home screen.
Future<void> openHistory(
  WidgetTester tester, {
  bool settle = true,
  int unitId = fixtureUnitId,
}) async {
  // Not awaited: the route ends when it is popped.
  // ignore: unawaited_futures
  HistoryRoutes.openHistory(tester.element(find.byType(HomeScreen)), unitId);
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
    await tester.pump();
  }
}

/// Opens the record of the run [runId] from the home screen.
Future<void> openRecord(
  WidgetTester tester,
  int runId, {
  bool settle = true,
}) async {
  // ignore: unawaited_futures
  HistoryRoutes.openRecord(tester.element(find.byType(HomeScreen)), runId);
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
    await tester.pump();
  }
}

/// TEST FIXTURE: the parts given to a record, which keep every context
/// they are given and draw nothing of their own (null: the row widgets of
/// the run screen draw their fallback).
final class RecordingParts implements RunRowParts {
  /// Every context given, in the order of the builds.
  final List<RunPartContext> contexts = [];

  @override
  Widget? timer(RunPartContext part, RunTimedView timed) {
    contexts.add(part);
    return null;
  }

  @override
  Widget? worksheet(RunPartContext part, RunWorksheetView sheet) {
    contexts.add(part);
    return null;
  }
}
