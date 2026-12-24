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

// What the tests of the parts of milestone M6 share (the timer of a timed
// step and the table of a worksheet, lib/ui/run/parts/): views of a run
// built from the REAL generated files of assets/checklists/ (the Sidewinder
// model, the cell types, the application texts), decoded as shipped, as the
// runs repository builds them (its contract: lib/data/repositories/
// run_view.dart and docs/step-7/reviews/m5/wave-1-round-2-report-z.md, "R,
// the runs repository"):
// - the timer of a row with the model's own function on the frozen row and
//   cell types (`rowTimerOf`), never by hand;
// - the table of a worksheet with the rules' own function (`worksheetTable`)
//   and its judgement with `judgeRun`, each entry mapped as the contract of
//   R says;
// - the number of a row: its place among the rows of kind step and reminder
//   of the list, from 1.
//
// TEST FIXTURES, INVENTED: the run (its number, unit, date and time), the
// cells (their identifiers, positions 1 to the default number of cells of
// the model file, no dates), the instants of the clock, and every reading
// typed in a worksheet. No shipped value is typed here.
import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/app.dart'
    show applicationLocalizationsDelegates;
import 'package:universal_ccr_checklist/data/format/format_model.dart'
    hide WorksheetPart;
import 'package:universal_ccr_checklist/data/format/shared_decoders.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/rules/judge_run.dart';
import 'package:universal_ccr_checklist/rules/run_input.dart';
import 'package:universal_ccr_checklist/rules/timer_model.dart' show rowTimerOf;
import 'package:universal_ccr_checklist/rules/worksheet_table.dart';
import 'package:universal_ccr_checklist/theme/app_theme.dart';
import 'package:universal_ccr_checklist/ui/common/timer_alerts.dart';
import 'package:universal_ccr_checklist/ui/common/write_outcome.dart';
import 'package:universal_ccr_checklist/ui/run/run_row_parts.dart';

import '../../../../support/app_fixtures.dart' show RecordingLog;
import '../../../../support/fake_runs_repository.dart';
import '../../../../timers/support/timer_fixtures.dart';

export '../../../../timers/support/timer_fixtures.dart'
    show
        durationReadFrom,
        quoteOf,
        rowOf,
        shippedCellTypes,
        shippedSidewinder,
        t0;

/// The generated application texts file, decoded as shipped.
AppTextsFile shippedAppTexts() => decodeAppTextsFileText(
  File('assets/checklists/app-texts.json').readAsStringSync(),
).file!;

/// TEST FIXTURE, INVENTED: the number of the run of every view here.
const int fixtureRunId = 41;

/// TEST FIXTURE, INVENTED: the date of the run.
final CalendarDate fixtureRunDate = CalendarDate(2026, 12, 13);

/// TEST FIXTURE, INVENTED: the cell installed at [position], 1 to the
/// number of cells of the unit.
int fixtureCellId(int position) => 900 + position;

/// What the views of the shipped Sidewinder are built from.
final class Shipped {
  Shipped._(this.model, this.cellTypes, this.appTexts);

  /// The shipped files, decoded.
  factory Shipped.read() =>
      Shipped._(shippedSidewinder(), shippedCellTypes(), shippedAppTexts());

  /// The Sidewinder model file.
  final ModelFile model;

  /// The cell types file.
  final CellTypesFile cellTypes;

  /// The application texts file.
  final AppTextsFile appTexts;

  /// The list that holds [rowId].
  ChecklistList listOf(String rowId) => listHolding(model, rowId);

  /// The number of cells of a unit of the model: its default (the file).
  int get cellCount => model.model.cellsByDefault.valueOrNull!;

  /// Every row of the list of [rowId], headers first.
  List<ChecklistRow> rowsOfList(String rowId) => rowsOf(listOf(rowId));

  /// The number of the row [rowId]: its place among the rows of kind step
  /// and reminder of its list, from 1 (RunRowView.number).
  int numberOf(String rowId) {
    var n = 0;
    for (final row in rowsOfList(rowId)) {
      final kind = row.kind.valueOrNull;
      if (kind == RowKind.step || kind == RowKind.reminder) n++;
      if (row.id == rowId) return n;
    }
    throw StateError('no row $rowId');
  }

  /// The timer of [rowId], built by the model on the shipped row.
  RowTimer timerOf(String rowId) => rowTimerOf(rowOf(model, rowId), cellTypes);

  /// The timed view of [rowId] with [record], and the judgement the rules
  /// give on the time held of [record] (`judgeRun`), placed on the timer.
  RunTimedView timedView(String rowId, TimerRecord record) {
    final judgement = judgeRun(
      RunJudgementInput(
        list: listOf(rowId),
        model: model,
        cellTypes: cellTypes,
        date: fixtureRunDate,
        answers: [
          RunAnswer(
            answerId: 1,
            stepKey: rowId,
            state: AnswerState.notAnswered,
            held: record.held,
          ),
        ],
      ),
    );
    return RunTimedView(
      timer: timerOf(rowId),
      record: record,
      judgements: [
        for (final w in judgement.warnings)
          if (w.cause == WarningCause.timedTestStopped &&
              w.place.stepKey == rowId)
            RunWarningAt(w),
      ],
    );
  }

  /// The view of the row [rowId] of the shipped list.
  RunRowView rowView(
    String rowId, {
    RunTimedView? timed,
    List<RunWorksheetView> worksheets = const [],
  }) {
    final row = rowOf(model, rowId);
    return RunRowView(
      key: row.id,
      kind: row.kind,
      text: row.text,
      number: numberOf(rowId),
      step: RunStepView(
        tick: row.tick ?? const Known(Tick.mandatory),
        state: AnswerState.notAnswered,
      ),
      timed: timed,
      worksheets: worksheets,
    );
  }

  /// A run whose one section holds [rows].
  RunView runView(
    List<RunRowView> rows, {
    RunState state = RunState.inProgress,
  }) => RunView(
    head: RunHead(
      runId: fixtureRunId,
      unitId: 3,
      unitName: 'Fixture unit',
      state: state,
      date: fixtureRunDate,
      time: ClockTime(9, 30),
      listTitle: listOf(rows.first.key).title,
      listLanguage: model.defaultLanguage,
      lastChangedAt: DateTime.utc(2026, 12, 13, 9, 30),
    ),
    diverName: null,
    location: null,
    buddy: null,
    notes: null,
    unitCellCount: cellCount,
    appTextsLanguage: appTexts.defaultLanguage,
    headers: const [],
    sections: [
      RunSectionView(id: 'fixture.S1', title: const Known(null), rows: rows),
    ],
  );

  /// The worksheet [worksheetId] as the view of the row [rowId] gives it,
  /// with the readings [readings] typed: for each position, by column id,
  /// the number typed (null: a text half typed, kept with no number) at
  /// the row that fills that column. Positions with no cell: [noCellAt].
  RunWorksheetView sheetView(
    String rowId,
    String worksheetId, {
    Map<int, Map<String, ExactDecimal?>> readings = const {},
    Set<int> noCellAt = const {},
  }) {
    final list = listOf(rowId);
    final positions = [for (var p = 1; p <= cellCount; p++) p];
    final cells = {
      for (final p in positions)
        if (!noCellAt.contains(p))
          fixtureCellId(p): RunCell(cellId: fixtureCellId(p), position: p),
    };
    final worksheet = model.worksheets.singleWhere((w) => w.id == worksheetId);
    // Where each column is filled: the rows of the list whose fills name it.
    final fillerOf = <String, String>{};
    for (final row in rowsOf(list)) {
      for (final fill in row.fills) {
        if (fill.worksheet != worksheetId) continue;
        for (final column in fill.columns) {
          fillerOf.putIfAbsent(column, () => row.id);
        }
      }
    }
    final values = <RunValue>[];
    var id = 0;
    for (final MapEntry(key: p, value: byColumn) in readings.entries) {
      for (final MapEntry(key: column, value: number) in byColumn.entries) {
        values.add(
          RunValue(
            valueId: ++id,
            answerId: id,
            stepKey: fillerOf[column]!,
            valueKey: column,
            subject: AboutCell(fixtureCellId(p)),
            number: number,
            cellTypeKey: cellTypes.cellTypes.first.id,
          ),
        );
      }
    }
    final input = RunJudgementInput(
      list: list,
      model: model,
      cellTypes: cellTypes,
      date: fixtureRunDate,
      values: values,
      cells: cells,
    );
    final table = worksheetTable(
      input,
      worksheetId,
      positions: positions,
      cells: cells.values,
    );
    final judgement = judgeRun(input);
    List<RunJudgementView> on(String column, int cellId) => [
      for (final w in judgement.warnings)
        if (w.place.valueKey == column && w.place.cellId == cellId)
          RunWarningAt(w),
      for (final n in judgement.notJudged)
        if (n.place.valueKey == column && n.place.cellId == cellId)
          RunNotJudged(n),
    ];
    final columns = [
      for (final c in table.columns)
        RunWorksheetColumn(
          columnId: c.id,
          label: c.column.label,
          spec: RunNumberSpec(
            unit: switch (c.unit?.valueOrNull) {
              final FormatUnit unit => RunUnitOfFile(unit),
              null => const RunNoUnit(),
            },
            required:
                c.body?.holds?.valueOrNull?.required ?? const Known(false),
          ),
          filledByDiver: c.filled?.valueOrNull == FilledBy.diver,
          filledHere: c.filledAt.contains(rowId),
        ),
    ];
    final lines = [
      for (final row in table.rows)
        RunWorksheetLine(
          position: switch (row.cellId) {
            final int cellId => RunCellAtPosition(row.position, cellId: cellId),
            null => RunNoCellAtPosition(row.position),
          },
          cells: [
            for (final (i, c) in table.columns.indexed)
              _cellOf(
                row,
                c,
                columns[i],
                fillerOf[c.id],
                on,
                readings[row.position]?[c.id],
                readings[row.position]?.containsKey(c.id) ?? false,
              ),
          ],
        ),
    ];
    return RunWorksheetView(
      worksheetId: worksheetId,
      title: worksheet.title,
      columns: columns,
      lines: lines,
      shows: [
        for (final id in table.shows)
          RunAppText(
            id: id,
            text: appTexts.texts.singleWhere((t) => t.id == id).text,
          ),
      ],
    );
  }

  /// One cell of a line, mapped as the contract of the runs repository says.
  RunWorksheetCell _cellOf(
    WorksheetTableRow row,
    WorksheetTableColumn column,
    RunWorksheetColumn shown,
    String? filler,
    List<RunJudgementView> Function(String column, int cellId) on,
    ExactDecimal? typed,
    bool wasTyped,
  ) {
    final cellId = row.cellId;
    RunWorksheetTyped typedCell(RunEntry entry) => RunWorksheetTyped(
      RunValueSlot(
        position: cellId == null
            ? RunNoCellAtPosition(row.position)
            : RunCellAtPosition(row.position, cellId: cellId),
        target: cellId == null || filler == null
            ? null
            : RunValueTarget(
                stepKey: filler,
                valueKey: column.id,
                subject: AboutCell(cellId),
              ),
        entry: entry,
        judgements: cellId == null ? const [] : on(column.id, cellId),
      ),
      atThisRow: shown.filledHere,
    );
    final entry = row.entries[column.id];
    if (shown.filledByDiver) {
      return typedCell(switch (entry) {
        EntryTyped(:final number) => RunEntryNumber(number),
        _ when wasTyped && typed == null => const RunEntryTyping('9,'),
        _ => const RunEntryEmpty(),
      });
    }
    return switch (entry) {
      EntryComputed(:final shown) => RunWorksheetComputed(ShownNumber(shown)),
      EntryNotShown(:final why) => RunWorksheetComputed(
        ComputationNotDone(why),
      ),
      EntryPrinted(:final content) => RunWorksheetPrinted(content),
      _ => RunWorksheetComputed(const ComputationMissing()),
    };
  }
}

/// TEST FIXTURE: the saves of a part, made on [repository] as the run
/// screen makes them (`runWrite`).
final class RepositoryWrites implements RunRowWrites {
  /// Saves on [repository], for the run [runId].
  RepositoryWrites(this.repository, {this.runId = fixtureRunId});

  /// The fake repository.
  final FakeRunsRepository repository;

  /// The run.
  final int runId;

  /// The log of the writes that fail.
  final RecordingLog log = RecordingLog();

  /// Every save asked, in order: the step and the record.
  final List<(String, TimerRecord)> asked = [];

  @override
  Future<WriteOutcome<SaveOutcome>> saveTimer(
    String stepKey, {
    required DateTime startedAt,
    required Duration? held,
  }) {
    asked.add((stepKey, TimerRecord(startedAt: startedAt, held: held)));
    return _save(stepKey, startedAt, held);
  }

  Future<WriteOutcome<SaveOutcome>> _save(
    String stepKey,
    DateTime startedAt,
    Duration? held,
  ) => runWrite(
    () =>
        repository.saveTimer(runId, stepKey, startedAt: startedAt, held: held),
    log: log,
    failure: 'A timer could not be saved',
  );
}

/// TEST FIXTURE: a controlled clock.
final class FixtureClock {
  /// At [at].
  FixtureClock(this.at);

  /// The instant it gives.
  DateTime at;

  /// How many times the clock was read: how often a part woke.
  int reads = 0;

  /// The clock.
  DateTime now() {
    reads++;
    return at;
  }

  /// Moves it by [by].
  void advance(Duration by) => at = at.add(by);
}

/// TEST FIXTURE: the alerts of the phone, played by the test: what each call
/// asked is written in [calls]; [reachNow] is what the phone permits;
/// [scheduledAnswer] what a schedule gives.
final class FakeTimerAlerts implements TimerAlerts {
  /// Alerts that permit [reach].
  FakeTimerAlerts({
    TimerAlertReach reach = TimerAlertReach.alertsWhenLocked,
    this.scheduledAnswer = TimerAlertScheduled.exact,
  }) : _reach = ValueNotifier(reach);

  final ValueNotifier<TimerAlertReach> _reach;

  /// What [scheduleEnd] gives.
  TimerAlertScheduled scheduledAnswer;

  /// Every call, in order.
  final List<String> calls = [];

  /// Every alert scheduled.
  final List<TimerAlert> scheduled = [];

  /// Every alert shown now.
  final List<TimerAlert> shown = [];

  /// Sets what the phone permits.
  set reachNow(TimerAlertReach reach) => _reach.value = reach;

  @override
  ValueListenable<TimerAlertReach> get reach => _reach;

  @override
  Future<void> refresh() async => calls.add('refresh');

  @override
  Future<TimerAlertScheduled> scheduleEnd(TimerAlert alert) async {
    calls.add('scheduleEnd(${alert.slot}, ${alert.endsAt.toUtc()})');
    scheduled.add(alert);
    return scheduledAnswer;
  }

  @override
  Future<bool> showNow(TimerAlert alert) async {
    calls.add('showNow(${alert.slot})');
    shown.add(alert);
    return true;
  }

  @override
  Future<void> cancel(int slot) async => calls.add('cancel($slot)');

  @override
  Future<void> cancelAll() async => calls.add('cancelAll');

  @override
  Future<void> askNotifications() async => calls.add('askNotifications');

  @override
  Future<void> openExactAlarmSettings() async =>
      calls.add('openExactAlarmSettings');
}

/// TEST FIXTURE: the one number field of the application as a part asks for
/// it: each request is kept in [requests]; it draws the label and what the
/// slot stores, and takes input only when the request is not read-only. Its
/// own drawing is the run screen's (task S); here it only shows what the
/// part asked.
final class FixtureNumberField {
  /// Every request, in the order of the builds.
  final List<RunNumberFieldRequest> requests = [];

  /// The builder a part takes.
  Widget build(BuildContext context, RunNumberFieldRequest request) {
    requests.add(request);
    final stored = switch (request.slot.entry) {
      RunEntryNumber(:final number) => number.toString(),
      RunEntryTyping(:final text) => text,
      _ => '',
    };
    return Semantics(
      label: request.label,
      value: stored,
      readOnly: request.readOnly,
      textField: true,
      child: ConstrainedBox(
        key: Key(
          'field:${request.slot.target?.valueKey}:'
          '${request.slot.position?.position}:'
          '${request.readOnly ? 'readOnly' : 'input'}',
        ),
        constraints: const BoxConstraints(minHeight: 64, minWidth: 48),
        child: stored.isEmpty ? null : Text(stored),
      ),
    );
  }

  /// The last request for the column [columnId] at [position].
  RunNumberFieldRequest lastFor(String columnId, int position) =>
      requests.lastWhere(
        (r) =>
            r.slot.target?.valueKey == columnId &&
            r.slot.position?.position == position,
      );
}

/// A run screen in miniature for a part: it reads the run [runId] of
/// [repository] again on each change the repository announces, as the run
/// screen does, and draws [build] with the row [rowKey] of the view read.
class PartHost extends StatefulWidget {
  /// The host of the row [rowKey].
  const PartHost({
    super.key,
    required this.repository,
    required this.rowKey,
    required this.build,
    this.runId = fixtureRunId,
  });

  /// Where the run is read.
  final FakeRunsRepository repository;

  /// The run.
  final int runId;

  /// The row drawn.
  final String rowKey;

  /// The part, for the view read and the row.
  final Widget Function(BuildContext, RunView, RunRowView) build;

  @override
  State<PartHost> createState() => _PartHostState();
}

class _PartHostState extends State<PartHost> {
  RunView? _view;
  StreamSubscription<DataChange>? _changes;

  @override
  void initState() {
    super.initState();
    _changes = widget.repository.changes().listen((_) => unawaited(_read()));
    unawaited(_read());
  }

  Future<void> _read() async {
    final read = await widget.repository.run(widget.runId);
    if (!mounted) return;
    setState(() {
      _view = switch (read) {
        RunOpened(:final view) => view,
        _ => null,
      };
    });
  }

  @override
  void dispose() {
    unawaited(_changes?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final view = _view;
    if (view == null) return const SizedBox.shrink();
    final row = view.rows.singleWhere((r) => r.key == widget.rowKey);
    return widget.build(context, view, row);
  }
}

/// [child] in the application's theme, in [locale], scrolled.
Widget inApp(Widget child, {Locale locale = const Locale('en')}) => MaterialApp(
  theme: AppThemes.light,
  locale: locale,
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: applicationLocalizationsDelegates,
  home: Scaffold(body: ListView(children: [child])),
);

/// The texts in English.
final AppLocalizations en = lookupAppLocalizations(const Locale('en'));
