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

// R16 of docs/step-7/questions-for-arnaud.md ("An abort before any reading,
// and the age of a cell"): "A checklist aborted before any reading is typed
// records no warning for the age of a cell, though the screen showed that
// warning at the first row of the readings. Should the record of such an
// abort carry it?" His words of 2026-12-23: "Yes it should carry it". Decision D117 (b), T3:
// "the record of a checklist aborted before any reading carries the age
// warning that the screen showed, and only that case (FU7 asks the rest)".
//
// On the REAL generated files (assets/checklists, made by tools/check.sh from
// the content sheets), through the runs repository on a real database
// file: what the run screen shows at row R10 (the age of each cell, judged
// at the date of the run with the run's frozen cell types) is compared with
// what the abort records and what the record shows.
//
// FU7 of docs/step-7/questions-for-arnaud.md (line 79): "For a checklist
// aborted after some readings are typed: does its record also carry the age
// warning of the cells that have no reading yet? Yes or no." His words of
// 2026-12-25 (line 81): "yes" (decision D130 (e), round E). So an abort
// AFTER some readings records the same age warning for each cell that NO
// value of the run is about; a cell with a reading (one typed then cleared
// included) is judged through its own values, as before, once. Not built,
// and held here: the warnings of a missing installation or manufacture date
// (follow-up FU17, not answered), and a completion (it cannot be completed
// without the readings of its cells).
//
// No domain value is typed: every level and every date limit comes from the
// shipped cell types file, through the rules. TEST FIXTURES, INVENTED (named
// so where they are written): the clock of the database, the installation
// and manufacture dates of the cells, the readings, the reasons.
//
// ONLY a cell whose age the screen showed a warning of (cause cellAge, or
// cellAgeNearing: the information of the month before a limit, a decision
// of the main session, docs/step-7/rules.md, 2.8) gets a value at R10: a
// cell with no warning of its age, or with only the warning of a missing
// date, gets none, and can still be deleted and have its type and position
// corrected (review of the round, "must" 1; decisions D40 (f), D44 (ac),
// D45 (i)). A cell that does carry a recorded age warning from such an
// abort can no longer be (docs/step-7/database.md, "Closing a run with its
// warnings").
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as raw;
import 'package:universal_ccr_checklist/data/db/local_database.dart' as db;
import 'package:universal_ccr_checklist/data/db/manufacture_date.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart'
    show CellKind, Tick, ValueType;
import 'package:universal_ccr_checklist/data/repositories/database_runs_repository.dart';
import 'package:universal_ccr_checklist/data/repositories/run_closer.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/data/seeding/seeding.dart';
import 'package:universal_ccr_checklist/data/seeding/shipped_content.dart';
import 'package:universal_ccr_checklist/rules/cell_age.dart' show judgeCellAge;
import 'package:universal_ccr_checklist/rules/run_input.dart'
    as rules
    show RunCell;

import '../db/support.dart' show databaseFile, openLocalDatabaseAt, testFolder;
import 'runs_repository_support.dart';

// CHK-33
const chk33 = 'The diver can abort at any moment.';
// CHK-37
const chk37 =
    'An aborted checklist is kept in the history and is immutable like a '
    'completed one.';
// CHK-52
const chk52 =
    'A checklist aborted before any reading is typed still records the '
    'warning for the age of a cell that the screen showed.';
// FIELD-30
const field30 =
    'a checklist cannot be completed while a mandatory value is missing.';

/// A clock that moves one second at each reading, and throws at the reading
/// [failAt] once it is armed: a fault injected inside the closing
/// transaction. TEST FIXTURE, INVENTED: its instants.
class _Clock {
  DateTime _at = DateTime.utc(2026, 12, 6, 6);
  int? failAt;
  int _readings = 0;

  DateTime now() {
    _readings++;
    if (failAt != null && _readings >= failAt!) {
      throw StateError('an INVENTED fault');
    }
    return _at = _at.add(const Duration(seconds: 1));
  }

  /// Arms the fault at the [n]th reading from now.
  void failAfter(int n) {
    _readings = 0;
    failAt = n;
  }
}

/// The day [days] days before [day].
CalendarDate _daysBefore(CalendarDate day, int days) =>
    CalendarDate.fromDateTime(
      DateTime.utc(day.year, day.month, day.day).subtract(Duration(days: days)),
    );

/// A database file seeded with the shipped files, a Sidewinder unit whose
/// cell at each position is of the first galvanic type of the shipped cell
/// types file, and the runs repository over it.
class _Fx {
  _Fx(this.dir, this.clock, this.store, this.content);
  final Directory dir;
  final _Clock clock;
  db.LocalDatabase store;
  final ShippedContent content;
  late DatabaseRunsRepository runs = _build();

  DatabaseRunsRepository _build() =>
      DatabaseRunsRepository(database: store, content: content);

  /// Closes the file and opens it again, with a new repository.
  Future<void> reopen() async {
    await store.close();
    store = await openLocalDatabaseAt(dir, clock.now);
    runs = _build();
  }

  late int unitId;
  late int definitionId;
  late String galvanic;
  late List<int> cells;

  /// The run of the Sidewinder list on the unit, on [runDay].
  Future<int> start() async {
    final outcome = await runs.start(
      unitId: unitId,
      definitionId: definitionId,
      date: runDay,
      time: runTime,
    );
    expect(outcome, isA<RunStarted>());
    return (outcome as RunStarted).runId;
  }

  /// The view of the run [id] in progress, as the screen shows it.
  Future<RunView> view(int id) async {
    final read = await runs.run(id);
    expect(read, isA<RunOpened>(), reason: '$read');
    return (read as RunOpened).view;
  }

  /// The record of the closed run [id].
  Future<RunRecord> record(int id) async {
    final read = await runs.record(id);
    expect(read, isA<RecordOpened>(), reason: '$read');
    return (read as RecordOpened).record;
  }

  /// The values of the run [id] about a cell, as "step value position".
  Future<List<String>> cellValues(int id) async => [
    for (final v in await store.valuesOf(id))
      if (v.subject is db.CellSubject)
        '${v.stepKey} ${v.valueKey} ${v.cellAtWriting?.position} '
            '${v.number} ${v.text}',
  ];

  /// "position level cause limitKey" of each warning recorded for the run
  /// [id] that points to a value of R10, in the order of the rows.
  Future<List<String>> recordedAtR10(int id) async {
    final values = {for (final v in await store.valuesOf(id)) v.id: v};
    return [
      for (final w in await store.warningsOf(id))
        if (values[w.answerValueId] case final v?
            when v.stepKey == r10 && v.valueKey == v5)
          _line(v.cellAtWriting!.position, w),
    ];
  }
}

/// [warning] as one line: where, its level, its cause and its whole limit.
String _line(int position, db.NewWarning warning) {
  final l = warning.limit;
  return '$position ${warning.level.storageName} ${warning.cause} '
      '${l.limitKey} ${l.side?.storageName} ${l.value} ${l.unit} '
      '${l.numberRaisesLevel} ${l.distance} ${l.distanceRaisesLevel} '
      '${l.source} ${l.editedByUser}';
}

/// The installation day that makes the rules give a warning of [cause]
/// about a cell of the type [typeKey] at [runDay], searched day by day
/// backwards from [runDay] with the shipped cell types file, so that no
/// number of the file is typed here; null when none does within [days].
CalendarDate? _installedFor(
  WarningCause cause,
  String typeKey,
  ShippedContent content, {
  int days = 20000,
}) {
  for (var back = 0; back <= days; back++) {
    final day = _daysBefore(runDay, back);
    final judged = judgeCellAge(
      rules.RunCell(cellId: 1, position: 1, installationDate: day),
      typeKey,
      content.cellTypes,
      runDay,
    );
    if (judged.warnings.any((w) => w.cause == cause)) return day;
  }
  return null;
}

/// Opens a database whose unit holds, at each position p, a cell installed
/// on [installed] (p), or with no installation date when it gives null.
///
/// [manufactured] gives the manufacture date of the cell at p (none when it
/// is not given, or gives null).
Future<_Fx> _open(
  CalendarDate? Function(int p, _Fx fx) installed, {
  ManufactureDate? Function(int p)? manufactured,
}) async {
  final clock = _Clock();
  final dir = testFolder();
  final store = await openLocalDatabaseAt(dir, clock.now);
  final content = decodeShippedFiles(shippedFiles());
  await seedShippedContent(store, content);
  final fx = _Fx(dir, clock, store, content);
  addTearDown(() => fx.store.close());
  final model = (await store.models()).singleWhere(
    (m) => m.modelKey == sidewinder,
  );
  fx.definitionId = (await store.definitionsOf(model.id))
      .singleWhere((d) => d.definitionKey == '$sidewinder.L1')
      .id;
  final typeIds = {for (final t in await store.cellTypes()) t.typeKey: t.id};
  fx.galvanic = content.cellTypes.cellTypes
      .firstWhere((t) => t.kind.valueOrNull == CellKind.galvanic)
      .id;
  final count = model.cellCounts.single;
  fx.unitId = await store.addUnit(
    db.NewUnit(modelId: model.id, name: 'Invented unit', cellCount: count),
  );
  fx.cells = [
    for (var p = 1; p <= count; p++)
      await store.addCell(
        db.NewCell(
          unitId: fx.unitId,
          cellTypeId: typeIds[fx.galvanic]!,
          position: p,
          installationDate: installed(p, fx),
          manufactureDate: manufactured?.call(p),
        ),
      ),
  ];
  return fx;
}

/// The cells of the R16 test: cell 1 installed long ago (INVENTED: past
/// every age level of its type), cell 2 installed on the day that puts it
/// in the time before a level, cell 3 installed on [installedDay]
/// (INVENTED: young), none with a manufacture date (so the screen also
/// shows the warning of a missing manufacture date, which is not recorded).
CalendarDate? _threeAges(int p, _Fx fx) => switch (p) {
  1 => CalendarDate(2000, 1, 15),
  2 => _installedFor(WarningCause.cellAgeNearing, fx.galvanic, fx.content),
  _ => installedDay,
};

/// What the screen of the run [view] shows at R10 for each position: the
/// warnings of the age of the cell (judged at the date of the run with the
/// run's frozen cell types), as the closing would record them.
Map<int, List<String>> _shownAtR10(RunView view, int runId) => {
  for (final slot in valueOf(view, r10, v5).slots)
    if (slot.entry case RunEntryCellAge(judged: final CellAgeJudged judged))
      slot.position!.position: [
        for (final s in judged.warnings)
          _line(slot.position!.position, newWarningOf(runId, s.warning)),
      ],
};

/// The causes of what the screen shows at R10, all of them.
Set<String> _causesShownAtR10(RunView view) => {
  for (final slot in valueOf(view, r10, v5).slots)
    if (slot.entry case RunEntryCellAge(judged: final CellAgeJudged judged))
      for (final s in judged.warnings) s.warning.cause.wire,
};

/// Only the lines of the age of a cell (its causes [ageCauses]).
List<String> _ageOnly(Map<int, List<String>> shown) => [
  for (final lines in shown.values)
    for (final line in lines)
      if (ageCauses.any((c) => line.contains(' $c '))) line,
];

/// [run] with the copy of its cell types file replaced by [json].
db.RunRow _withCellTypesJson(db.RunRow run, String json) => db.RunRow(
  id: run.id,
  unitId: run.unitId,
  definitionId: run.definitionId,
  definitionKey: run.definitionKey,
  status: run.status,
  abortReason: run.abortReason,
  date: run.date,
  time: run.time,
  diverName: run.diverName,
  origin: run.origin,
  notes: run.notes,
  location: run.location,
  buddy: run.buddy,
  definitionJson: run.definitionJson,
  cellTypesJson: json,
  appTextsJson: run.appTextsJson,
  altered: run.altered,
  definitionOrigin: run.definitionOrigin,
  unitCellCount: run.unitCellCount,
  unitHardwareOptions: run.unitHardwareOptions,
  contentHash: run.contentHash,
  contentHashForm: run.contentHashForm,
  startedAt: run.startedAt,
  lastChangedAt: run.lastChangedAt,
);

/// [run] with its frozen definition replaced by [definitionJson] and the
/// hardware options of its unit by [options].
db.RunRow _withDefinition(
  db.RunRow run,
  String definitionJson,
  Set<String> options,
) => db.RunRow(
  id: run.id,
  unitId: run.unitId,
  definitionId: run.definitionId,
  definitionKey: run.definitionKey,
  status: run.status,
  abortReason: run.abortReason,
  date: run.date,
  time: run.time,
  diverName: run.diverName,
  origin: run.origin,
  notes: run.notes,
  location: run.location,
  buddy: run.buddy,
  definitionJson: definitionJson,
  cellTypesJson: run.cellTypesJson,
  appTextsJson: run.appTextsJson,
  altered: run.altered,
  definitionOrigin: run.definitionOrigin,
  unitCellCount: run.unitCellCount,
  unitHardwareOptions: options,
  contentHash: run.contentHash,
  contentHashForm: run.contentHashForm,
  startedAt: run.startedAt,
  lastChangedAt: run.lastChangedAt,
);

/// A young manufacture date for every cell: the INVENTED installation day
/// of the fixtures ([installedDay]); the test checks on the screen that it
/// gives no warning.
ManufactureDate? _youngManufacture(int p) => ManufactureDate.day(installedDay);

/// What the record of the run [id] holds, as lines that do not depend on
/// the identifiers of its rows: each answer (step and state), each value
/// about a cell, and each warning (what it points to, its level, cause and
/// whole limit).
Future<List<String>> _closedContent(_Fx fx, int id) async {
  final answers = {for (final a in await fx.store.answersOf(id)) a.id: a};
  final values = {for (final v in await fx.store.valuesOf(id)) v.id: v};
  return [
    for (final a in answers.values) 'answer ${a.stepKey} ${a.state}',
    for (final v in await fx.cellValues(id)) 'value $v',
    for (final w in await fx.store.warningsOf(id))
      'warning ${answers[w.answerId]?.stepKey} '
          '${values[w.answerValueId]?.valueKey} '
          '${values[w.answerValueId]?.cellAtWriting?.position} '
          '${_line(0, w)}',
  ];
}

/// The run [id] aborted as the application aborted it before question R16
/// was answered (RunCloser.abort at commit 98d5492: the warnings of
/// warningsAtAbort, no value stored for the age).
Future<void> _abortAsBeforeR16(_Fx fx, int id) => fx.store.abortRun(
  id,
  reason: null,
  warnings: (run) => warningsAtAbort(run),
);

/// Types [number] as the reading in air (row R11, column C1) of the cell at
/// [position] of the run [id], as the screen does (TEST FIXTURE, INVENTED:
/// the number is given by the caller).
Future<void> _typeReading(_Fx fx, int id, int position, String number) async {
  final sheet = sheetOf(await fx.view(id), r11, w1);
  expect(
    await fx.runs.saveNumber(
      id,
      typedSlot(sheet, c1, position).target!,
      number: ExactDecimal.parse(number),
      typedText: null,
      typedIn: sheet.columns.singleWhere((c) => c.columnId == c1).spec.unit,
    ),
    const Saved(),
  );
}

/// The identifier of the shipped cell type, with a kind, that is not the
/// type of the cells of the fixture: what a correction of the type gives.
Future<int> _otherKindedType(_Fx fx) async => (await fx.store.cellTypes())
    .firstWhere((t) => t.technology != null && t.typeKey != fx.galvanic)
    .id;

/// Deletes the cell [deleted], then corrects the type of the cell
/// [corrected] and moves it to the position the deleted cell held, as the
/// diver may after an abort (decisions D40 (f), D44 (ac), D45 (i)): both
/// must be allowed.
Future<void> _deleteAndCorrect(
  _Fx fx, {
  required int deleted,
  required int corrected,
}) async {
  final freed = (await fx.store.cell(deleted))!.position;
  await fx.store.deleteCell(deleted);
  expect(await fx.store.cell(deleted), isNull);
  final before = (await fx.store.cell(corrected))!;
  final other = await _otherKindedType(fx);
  await fx.store.correctCell(
    corrected,
    cellTypeId: other,
    position: freed,
    manufactureDate: before.manufactureDate,
    installationDate: before.installationDate,
  );
  final after = (await fx.store.cell(corrected))!;
  expect(after.cellTypeId, other);
  expect(after.position, freed);
}

void main() {
  test('CHK-52, REQUIREMENTS.md line 173: "$chk52" R16 (his "Yes it should '
      'carry it"), CHK-33 "$chk33", CHK-37 '
      '"$chk37": a Sidewinder checklist ABORTED BEFORE ANY READING IS TYPED '
      'records, for each cell, the warning of its age that the run screen '
      'showed at row R10, at the same level, with the same cause and limit, '
      'pointing to R10 about that cell, once; the warnings of a missing date '
      'that the screen showed beside it are not recorded (FU17); the record '
      'shows them at R10 and matches its fingerprint, also after the file is '
      'reopened', () async {
    expectQuoted(chk52);
    expectQuoted(chk33);
    expectQuoted(chk37);
    final fx = await _open(_threeAges);
    final id = await fx.start();
    final view = await fx.view(id);
    expect(await fx.cellValues(id), isEmpty, reason: 'no reading typed');

    final shown = _shownAtR10(view, id);
    expect(shown.keys, [1, 2, 3]);
    final expected = _ageOnly(shown);
    // What the fixture is for: the screen shows a warning of the age of
    // cell 1 (at an age level), a warning of the age of cell 2 (in the time
    // before a level), none for cell 3, and beside them the warning of a
    // missing manufacture date, which is not the age.
    expect(
      [for (final l in expected) l.substring(0, 1)],
      ['1', '2'],
      reason: '$shown',
    );
    expect(
      expected.where((l) => l.contains(' ${WarningCause.cellAge.wire} ')),
      hasLength(1),
    );
    expect(
      expected.where(
        (l) => l.contains(' ${WarningCause.cellAgeNearing.wire} '),
      ),
      hasLength(1),
    );
    expect(
      _causesShownAtR10(view),
      contains(WarningCause.cellManufactureDateMissing.wire),
    );

    expect(
      await fx.runs.abort(id, reason: 'Invented reason'),
      const RunAborted(reasonKept: true),
    );
    expect(await fx.recordedAtR10(id), expected);
    // Nothing else is recorded about a cell: one warning per cell and age.
    expect(
      [
        for (final w in await fx.store.warningsOf(id))
          if (w.answerValueId != null) w.cause,
      ],
      [for (final l in expected) l.split(' ')[2]],
    );
    // One value with no number for each cell whose age the screen warned
    // of (cells 1 and 2), at R10, and no other: none for the young cell 3,
    // which showed only the warning of a missing manufacture date.
    expect(await fx.cellValues(id), [
      for (final p in [1, 2]) '$r10 $v5 $p null null',
    ]);
    expect(await fx.store.verifyRunHash(id), isNull);

    // The record shows each at R10, at the position of its cell.
    final record = await fx.record(id);
    expect(record.hash, RunHashCheck.matches);
    expect(record.view.head.state, RunState.aborted);
    final atR10 = [
      for (final slot in valueOf(record.view, r10, v5).slots)
        for (final j in slot.judgements)
          if (j
              case RunWarningAt(:final warning) ||
                  RunWarningAtLeast(:final warning))
            _line(slot.position!.position, newWarningOf(id, warning)),
    ];
    expect(atR10, expected);
    for (var p = 1; p <= fx.cells.length; p++) {
      expect(
        valueOf(record.view, r10, v5).slots[p - 1].position,
        RunCellAtPosition(p, cellId: fx.cells[p - 1]),
      );
    }

    // Read back from the reopened file.
    await fx.reopen();
    expect(await fx.recordedAtR10(id), expected);
    expect(await fx.store.verifyRunHash(id), isNull);
    expect((await fx.record(id)).hash, RunHashCheck.matches);
  });

  test('R16, the level shown is the level recorded: a cell installed on the '
      'day that puts it in the time before a level, and one on the day it '
      'reaches the level, each record the warning the screen showed for '
      'it, at its level', () async {
    final fx = await _open(
      (p, fx) => switch (p) {
        1 => _installedFor(WarningCause.cellAge, fx.galvanic, fx.content),
        2 => _installedFor(
          WarningCause.cellAgeNearing,
          fx.galvanic,
          fx.content,
        ),
        _ => installedDay,
      },
    );
    final id = await fx.start();
    final expected = _ageOnly(_shownAtR10(await fx.view(id), id));
    expect([for (final l in expected) l.substring(0, 1)], ['1', '2']);
    expect(await fx.runs.abort(id), const RunAborted(reasonKept: true));
    expect(await fx.recordedAtR10(id), expected);
  });

  test(
    'R16, a cell with no installation date: the screen shows that the date '
    'is missing, which is not the warning of the age (follow-up FU17 asks '
    'it): nothing is recorded for it; the other cells record their age',
    () async {
      final fx = await _open(
        (p, fx) => switch (p) {
          1 => null,
          2 => CalendarDate(2000, 1, 15),
          _ => installedDay,
        },
      );
      final id = await fx.start();
      final view = await fx.view(id);
      expect(
        _causesShownAtR10(view),
        contains(WarningCause.cellInstallationDateMissing.wire),
      );
      final expected = _ageOnly(_shownAtR10(view, id));
      expect([for (final l in expected) l.substring(0, 1)], ['2']);
      await fx.runs.abort(id);
      expect(await fx.recordedAtR10(id), expected);
      expect([
        for (final w in await fx.store.warningsOf(id)) w.cause,
      ], isNot(contains(WarningCause.cellInstallationDateMissing.wire)));
    },
  );

  test('FU7 (docs/step-7/questions-for-arnaud.md, line 79: "For a checklist '
      'aborted after some readings are typed: does its record also carry the '
      'age warning of the cells that have no reading yet? Yes or no."; his '
      'words, line 81: "yes"): a checklist aborted AFTER a reading of one '
      'cell records, for each cell with NO reading, the warning of its age '
      'that the run screen showed at R10, at the same level, with the same '
      'cause and limit, about one value with no number at R10; the cell with '
      'the reading gets no value at R10 and is judged through its reading '
      'exactly as the abort judged it before this round, once; the warnings '
      'of a missing date of the cells with no reading are not added (FU17); '
      'nothing else changes; the record shows them at R10 and matches its '
      'fingerprint, also after the file is reopened', () async {
    final fx = await _open(_threeAges);
    final id = await fx.start();
    // TEST FIXTURE, INVENTED: one reading in air, of the young cell 3.
    await _typeReading(fx, id, 3, '10.5');
    final view = await fx.view(id);
    final shown = _shownAtR10(view, id);
    final expected = _ageOnly(shown);
    // What the fixture is for: the screen still shows the age of cells 1
    // and 2 at R10, and beside them the warning of a missing manufacture
    // date, which is not the age.
    expect(
      [for (final l in expected) l.substring(0, 1)],
      ['1', '2'],
      reason: '$shown',
    );
    expect(
      _causesShownAtR10(view),
      contains(WarningCause.cellManufactureDateMissing.wire),
    );

    expect(await fx.runs.abort(id), const RunAborted(reasonKept: true));
    expect(await fx.recordedAtR10(id), expected);
    expect([
      for (final l in await fx.recordedAtR10(id)) l.split(' ')[2],
    ], everyElement(isIn(ageCauses)));
    // One value with no number at R10 for each of cells 1 and 2, none for
    // cell 3, which has its reading.
    expect(await fx.cellValues(id), [
      '$r11 $c1 3 10.5 null',
      for (final p in [1, 2]) '$r10 $v5 $p null null',
    ]);

    // The same run aborted as before this round (no value at R10 after a
    // reading): what is recorded about the reading of cell 3 is the same,
    // and so is everything but R10.
    final before = await _open(_threeAges);
    final old = await before.start();
    await _typeReading(before, old, 3, '10.5');
    await _abortAsBeforeR16(before, old);
    List<String> aboutTheReading(List<String> content) => [
      for (final line in content)
        if (line.startsWith('warning $r11 ')) line,
    ];
    List<String> butR10(List<String> content) => [
      for (final line in content)
        if (!line.contains(' $r10 ')) line,
    ];
    final now = await _closedContent(fx, id);
    final then = await _closedContent(before, old);
    expect(aboutTheReading(now), isNotEmpty, reason: '$now');
    expect(aboutTheReading(now), aboutTheReading(then));
    expect(butR10(now), butR10(then));

    expect(await fx.store.verifyRunHash(id), isNull);
    final record = await fx.record(id);
    expect(record.hash, RunHashCheck.matches);
    expect(record.view.head.state, RunState.aborted);
    final atR10 = [
      for (final slot in valueOf(record.view, r10, v5).slots)
        for (final j in slot.judgements)
          if (j
              case RunWarningAt(:final warning) ||
                  RunWarningAtLeast(:final warning))
            _line(slot.position!.position, newWarningOf(id, warning)),
    ];
    expect(atR10, expected);

    await fx.reopen();
    expect(await fx.recordedAtR10(id), expected);
    expect(await fx.store.verifyRunHash(id), isNull);
    expect((await fx.record(id)).hash, RunHashCheck.matches);
  });

  test('FU7, a cell with a reading is judged once, through its reading: the '
      'reading is of the OLD cell 1, whose age the screen warns of; the abort '
      'stores no value at R10 about it, records about it exactly what the '
      'abort recorded before this round, and records at R10 the age of cell '
      '2 only, which has no reading', () async {
    final fx = await _open(_threeAges);
    final id = await fx.start();
    // TEST FIXTURE, INVENTED: one reading in air, of the old cell 1.
    await _typeReading(fx, id, 1, '10.5');
    final expected = _ageOnly(_shownAtR10(await fx.view(id), id));
    expect([for (final l in expected) l.substring(0, 1)], ['1', '2']);
    await fx.runs.abort(id);
    expect(await fx.cellValues(id), [
      '$r11 $c1 1 10.5 null',
      '$r10 $v5 2 null null',
    ]);
    expect(await fx.recordedAtR10(id), [expected.last]);
    // About cell 1: what the abort recorded before this round, once.
    final before = await _open(_threeAges);
    final old = await before.start();
    await _typeReading(before, old, 1, '10.5');
    await _abortAsBeforeR16(before, old);
    List<String> butR10(List<String> content) => [
      for (final line in content)
        if (!line.contains(' $r10 ')) line,
    ];
    final now = butR10(await _closedContent(fx, id));
    expect(now, butR10(await _closedContent(before, old)));
    expect(
      now.where((l) => l.contains(' ${WarningCause.cellAge.wire} ')),
      hasLength(1),
      reason: '$now',
    );
    expect(await fx.store.verifyRunHash(id), isNull);
  });

  test('FU7, the guard of R16 holds after a reading too: a position that '
      'holds two cells at the date of the run (written behind the layer, '
      'which refuses it; the screen judges no age there) gets no value; the '
      'cell with a reading gets none; the other cell records the age the '
      'screen showed (TEST FIXTURE, INVENTED: the removal day of the second '
      'cell)', () async {
    final fx = await _open(
      (p, _) => p == 3 ? installedDay : CalendarDate(2000, 1, 15),
    );
    final id = await fx.start();
    final type = (await fx.store.cell(fx.cells.first))!.cellTypeId;
    final tool = raw.sqlite3.open(databaseFile(fx.dir).path);
    addTearDown(tool.close);
    tool.execute(
      'INSERT INTO cells (unit_id, cell_type_id, position, removal_date) '
      'VALUES (?, ?, 1, ?)',
      [fx.unitId, type, '2027-01-15'],
    );
    // TEST FIXTURE, INVENTED: one reading in air, of the young cell 3.
    await _typeReading(fx, id, 3, '10.5');
    final view = await fx.view(id);
    expect(
      valueOf(view, r10, v5).slots.first.position,
      isA<RunCellsAtPosition>(),
    );
    final expected = _ageOnly(_shownAtR10(view, id));
    expect([for (final l in expected) l.substring(0, 1)], ['2']);
    await fx.runs.abort(id);
    expect(await fx.cellValues(id), [
      '$r11 $c1 3 10.5 null',
      '$r10 $v5 2 null null',
    ]);
    expect(await fx.recordedAtR10(id), expected);
  });

  test(
    'FIELD-30 "$field30": a completed checklist stores no value of its '
    'own for the age: it cannot be completed without the readings of its '
    'cells, and its age warnings point to them, as before this round',
    () async {
      expectQuoted(field30);
      final fx = await _open(_threeAges);
      await fx.store.setMeasurementSystem(db.MeasurementSystem.metric);
      final id = await fx.start();
      expect(await fx.runs.complete(id), isA<CompletionRefused>());
      var view = await fx.view(id);
      for (final row in view.rows) {
        if (row.step?.tick == const Known(Tick.mandatory)) {
          await fx.runs.saveStepState(id, row.key, AnswerState.passed);
        }
      }
      view = await fx.view(id);
      // TEST FIXTURES, INVENTED: every number and text the completion asks.
      for (final row in view.rows) {
        for (final value in row.values) {
          for (final s in value.slots) {
            if (s.blocksCompletion && s.target != null) {
              await (value.type == const Known(ValueType.text)
                  ? fx.runs.saveText(id, s.target!, 'Invented text')
                  : fx.runs.saveNumber(
                      id,
                      s.target!,
                      number: ExactDecimal.parse('3'),
                      typedText: null,
                      typedIn: value.spec.unit,
                    ));
            }
          }
        }
        for (final sheet in row.worksheets) {
          for (final line in sheet.lines) {
            for (final (i, cell) in line.cells.indexed) {
              if (cell case RunWorksheetTyped(:final slot, atThisRow: true)
                  when slot.blocksCompletion && slot.target != null) {
                await fx.runs.saveNumber(
                  id,
                  slot.target!,
                  number: ExactDecimal.parse('10.5'),
                  typedText: null,
                  typedIn: sheet.columns[i].spec.unit,
                );
              }
            }
          }
        }
      }
      expect(await fx.runs.complete(id), const RunCompleted());
      final values = await fx.store.valuesOf(id);
      expect(values.where((v) => v.stepKey == r10), isEmpty);
      expect(
        [
          for (final w in await fx.store.warningsOf(id))
            if (w.cause == WarningCause.cellAge.wire ||
                w.cause == WarningCause.cellAgeNearing.wire)
              w.cause,
        ],
        isNotEmpty,
        reason: 'the readings carry the age, as before',
      );
    },
  );

  test('R16, an abort retried: an abort that fails after its values for the '
      'age were written writes nothing, and the next abort, by the same '
      'closer, records each warning of the age once', () async {
    final fx = await _open(_threeAges);
    final id = await fx.start();
    final expected = _ageOnly(_shownAtR10(await fx.view(id), id));
    expect(expected, isNotEmpty);
    final before = (await fx.store.run(id))!;
    final closer = RunCloser(database: fx.store);
    // The closing reads the clock twice: when it marks the run, before the
    // values of the age, and when it closes it, after them and the
    // warnings.
    fx.clock.failAfter(2);
    await expectLater(closer.abort(id), throwsStateError);
    fx.clock.failAt = null;
    expect(await fx.store.run(id), before);
    expect(await fx.cellValues(id), isEmpty);
    expect(await fx.store.warningsOf(id), isEmpty);
    await closer.abort(id);
    expect(await fx.recordedAtR10(id), expected);
    expect(await fx.cellValues(id), [
      for (final p in [1, 2]) '$r10 $v5 $p null null',
    ]);
    expect(await fx.store.verifyRunHash(id), isNull);
    // And a second abort of the closed run is refused, adding nothing.
    await expectLater(closer.abort(id), throwsA(isA<db.ClosedRunException>()));
    expect(await fx.recordedAtR10(id), expected);
  });

  test('R16, an abort that the rules cannot judge still closes, with its one '
      'warning "notJudgedAtClosing" (decision D36 (2)), and the values of the '
      'age it stored', () async {
    final fx = await _open(_threeAges);
    final id = await fx.start();
    final closer = RunCloser(
      database: fx.store,
      judge: (_) => throw StateError('INVENTED failure of the rules'),
    );
    await closer.abort(id);
    expect((await fx.store.run(id))!.status, db.RunStatus.aborted);
    expect(
      [for (final w in await fx.store.warningsOf(id)) w.cause],
      ['notJudgedAtClosing'],
    );
    // The values are chosen by the age alone (judgeCellAge, as the screen),
    // not by the function that failed: cells 1 and 2.
    expect(await fx.cellValues(id), [
      for (final p in [1, 2]) '$r10 $v5 $p null null',
    ]);
    expect(await fx.store.verifyRunHash(id), isNull);
  });

  test('the layer: the values that the abort is given are stored with no '
      'number and no text; a value named twice, or one the run holds, is '
      'refused before anything is written; nothing is kept when the '
      'warnings throw', () async {
    final fx = await _open(_threeAges);
    final id = await fx.start();
    final before = (await fx.store.run(id))!;
    final one = (stepKey: r10, valueKey: v5, cellId: fx.cells.first);
    await expectLater(
      fx.store.abortRun(id, reason: null, emptyValues: (_, _, _) => [one, one]),
      throwsA(
        isA<ArgumentError>().having((e) => e.name, 'name', 'emptyValues'),
      ),
    );
    expect(await fx.store.run(id), before);
    expect(await fx.cellValues(id), isEmpty);
    await expectLater(
      fx.store.abortRun(
        id,
        reason: null,
        emptyValues: (_, _, _) => [one],
        warnings: (_) => throw StateError('INVENTED'),
      ),
      throwsStateError,
    );
    expect(await fx.store.run(id), before);
    expect(await fx.cellValues(id), isEmpty);
    expect(await fx.store.answersOf(id), isEmpty);

    // A value the run holds: the reading of cell 1 at R11 is typed, then
    // the same subject is given.
    await fx.store.saveValue(
      id,
      r11,
      c1,
      subject: db.CellSubject(fx.cells.first),
      number: ExactDecimal.parse('10.5'),
    );
    final held = (stepKey: r11, valueKey: c1, cellId: fx.cells.first);
    await expectLater(
      fx.store.abortRun(id, reason: null, emptyValues: (_, _, _) => [held]),
      throwsA(
        isA<ArgumentError>().having((e) => e.name, 'name', 'emptyValues'),
      ),
    );
    expect((await fx.store.run(id))!.status, db.RunStatus.inProgress);

    // Given: stored, its answer created not answered.
    await fx.store.abortRun(id, reason: null, emptyValues: (_, _, _) => [one]);
    final values = await fx.store.valuesOf(id);
    final stored = values.singleWhere((v) => v.stepKey == r10);
    expect(stored.valueKey, v5);
    expect(stored.subject, db.CellSubject(fx.cells.first));
    expect(stored.number, isNull);
    expect(stored.text, isNull);
    expect(stored.cellAtWriting?.position, 1);
    expect(
      (await fx.store.answersOf(id)).singleWhere((a) => a.stepKey == r10).state,
      db.StepState.notAnswered,
    );
    expect(await fx.store.verifyRunHash(id), isNull);
  });

  test('cellAgesAtAbort gives nothing about a cell that a value of the run '
      'is about (FU7: such a cell has a reading), nothing when the run cannot '
      'be read from its own row, or when a position holds no cell or a cell '
      'whose type has no kind; otherwise one value at R10 per position whose '
      'cell the screen warned of', () async {
    final fx = await _open(_threeAges);
    final id = await fx.start();
    final snapshot = (await fx.store.runSnapshot(id))!;
    final types = await fx.store.cellTypes();
    // Cells 1 and 2 (an age warning), not the young cell 3.
    expect(
      cellAgesAtAbort(snapshot.atClosing, snapshot.cellsAtRunDate, types),
      [
        for (final c in fx.cells.take(2))
          (stepKey: r10, valueKey: v5, cellId: c),
      ],
    );
    // A position with no cell at the date of the run: left out.
    expect(
      cellAgesAtAbort(
        snapshot.atClosing,
        snapshot.cellsAtRunDate.skip(1).toList(),
        types,
      ),
      [(stepKey: r10, valueKey: v5, cellId: fx.cells[1])],
    );
    // A type with no kind: left out.
    final withoutKind = [
      for (final t in types)
        db.CellTypeRow(
          id: t.id,
          typeKey: t.typeKey,
          technology: null,
          retired: t.retired,
          levels: t.levels,
        ),
    ];
    expect(
      cellAgesAtAbort(snapshot.atClosing, snapshot.cellsAtRunDate, withoutKind),
      isEmpty,
    );
    // A run that cannot be read from its own row: nothing, and no throw.
    final broken = db.RunAtClosing(
      run: _withCellTypesJson(snapshot.run, '{}'),
      answers: snapshot.atClosing.answers,
      values: snapshot.atClosing.values,
      cells: snapshot.atClosing.cells,
    );
    expect(cellAgesAtAbort(broken, snapshot.cellsAtRunDate, types), isEmpty);
    // A value about cell 1 (FU7): cell 2 only. INVENTED: the reading.
    await fx.store.saveValue(
      id,
      r11,
      c1,
      subject: db.CellSubject(fx.cells.first),
      number: ExactDecimal.parse('10.5'),
    );
    final after = (await fx.store.runSnapshot(id))!;
    expect(cellAgesAtAbort(after.atClosing, after.cellsAtRunDate, types), [
      (stepKey: r10, valueKey: v5, cellId: fx.cells[1]),
    ]);
    // And a value about cell 2, with no number: nothing.
    await fx.store.saveValue(
      id,
      r11,
      c1,
      subject: db.CellSubject(fx.cells[1]),
      number: null,
    );
    final both = (await fx.store.runSnapshot(id))!;
    expect(
      cellAgesAtAbort(both.atClosing, both.cellsAtRunDate, types),
      isEmpty,
    );
  });
  test('R16, the review\'s "must": a unit whose cells are all young, with '
      'both dates entered: the screen shows no warning at R10; after an '
      'abort before any reading, no value is stored at R10 and no warning '
      'is recorded, exactly what the abort recorded before this round; its '
      'cells can still be deleted and have their type and position '
      'corrected (decisions D40 (f), D44 (ac), D45 (i))', () async {
    final now = await _open(
      (_, _) => installedDay,
      manufactured: _youngManufacture,
    );
    final id = await now.start();
    final view = await now.view(id);
    // What the fixture is for: nothing at all is shown at R10.
    expect(_causesShownAtR10(view), isEmpty);
    expect(await now.runs.abort(id), const RunAborted(reasonKept: true));
    expect(await now.cellValues(id), isEmpty);
    expect(await now.recordedAtR10(id), isEmpty);
    expect([
      for (final w in await now.store.warningsOf(id)) w.answerValueId,
    ], everyElement(isNull));
    expect(
      (await now.store.answersOf(id)).where((a) => a.stepKey == r10),
      isEmpty,
    );

    final before = await _open(
      (_, _) => installedDay,
      manufactured: _youngManufacture,
    );
    final old = await before.start();
    await _abortAsBeforeR16(before, old);
    expect(await _closedContent(now, id), await _closedContent(before, old));

    await _deleteAndCorrect(
      now,
      deleted: now.cells[0],
      corrected: now.cells[1],
    );
    // And the third cell: its type alone.
    final third = (await now.store.cell(now.cells[2]))!;
    await now.store.correctCell(
      third.id,
      cellTypeId: await _otherKindedType(now),
      position: third.position,
      manufactureDate: third.manufactureDate,
      installationDate: third.installationDate,
    );
    expect(await now.store.verifyRunHash(id), isNull);
  });

  test('R16, the review\'s "must": a unit whose cells show ONLY the warning '
      'of a missing date (one with no installation date, the young ones with '
      'no manufacture date): no value at R10 and no warning about a cell '
      'after an abort before any reading; what the abort recorded for it '
      'before this round is still recorded, no more; its cells can still be '
      'deleted and corrected', () async {
    CalendarDate? dates(int p, _Fx fx) => p == 1 ? null : installedDay;
    final now = await _open(dates);
    final id = await now.start();
    final view = await now.view(id);
    // What the fixture is for: only the warnings of a missing date.
    expect(_causesShownAtR10(view), {
      WarningCause.cellInstallationDateMissing.wire,
      WarningCause.cellManufactureDateMissing.wire,
    });
    await now.runs.abort(id);
    expect(await now.cellValues(id), isEmpty);
    expect(await now.recordedAtR10(id), isEmpty);
    expect([
      for (final w in await now.store.warningsOf(id)) w.answerValueId,
    ], everyElement(isNull));

    final before = await _open(dates);
    final old = await before.start();
    await _abortAsBeforeR16(before, old);
    expect(await _closedContent(now, id), await _closedContent(before, old));

    await _deleteAndCorrect(
      now,
      deleted: now.cells[0],
      corrected: now.cells[1],
    );
    expect(await now.store.verifyRunHash(id), isNull);
  });

  test(
    'R16, one old cell and two young (one with both dates, one with only '
    'the warning of a missing manufacture date): an abort before any '
    'reading stores one value at R10 and records one warning, about the '
    'old cell only, the one the screen showed; the two young cells can '
    'still be deleted and corrected; the old cell, which a closed run now '
    'points to, cannot (database.md, "Closing a run with its warnings")',
    () async {
      final fx = await _open(
        (p, _) => p == 1 ? CalendarDate(2000, 1, 15) : installedDay,
        manufactured: (p) => p == 2 ? _youngManufacture(p) : null,
      );
      final id = await fx.start();
      final view = await fx.view(id);
      final shown = _shownAtR10(view, id);
      final expected = _ageOnly(shown);
      // What the fixture is for: one warning of the age, at position 1; cell
      // 2 shows nothing; cell 3 only the warning of a missing manufacture
      // date.
      expect(expected, hasLength(1));
      expect(expected.single, startsWith('1 '));
      expect(shown[2], isEmpty);
      expect(
        [for (final l in shown[3]!) l.split(' ')[2]],
        [WarningCause.cellManufactureDateMissing.wire],
      );

      await fx.runs.abort(id);
      expect(await fx.cellValues(id), ['$r10 $v5 1 null null']);
      expect(await fx.recordedAtR10(id), expected);
      expect(
        [
          for (final w in await fx.store.warningsOf(id))
            if (w.answerValueId != null) w.cause,
        ],
        [expected.single.split(' ')[2]],
      );
      expect(await fx.store.verifyRunHash(id), isNull);

      await _deleteAndCorrect(fx, deleted: fx.cells[1], corrected: fx.cells[2]);
      // The remaining side effect, inherent to the way without a schema
      // version (the other is a schema version 3, decision D68 (c)).
      await expectLater(
        fx.store.deleteCell(fx.cells[0]),
        throwsA(
          isA<db.RefusalException>().having(
            (e) => e.refusal,
            'refusal',
            db.Refusal.valuesPointToCell,
          ),
        ),
      );
      final oldCell = (await fx.store.cell(fx.cells[0]))!;
      await expectLater(
        fx.store.correctCell(
          oldCell.id,
          cellTypeId: await _otherKindedType(fx),
          position: oldCell.position,
          manufactureDate: oldCell.manufactureDate,
          installationDate: oldCell.installationDate,
        ),
        throwsA(
          isA<db.RefusalException>().having(
            (e) => e.refusal,
            'refusal',
            db.Refusal.valuesPointToCell,
          ),
        ),
      );
      expect(await fx.store.cell(fx.cells[0]), oldCell);
    },
  );

  test('R16, a guard: the row of the ages, or its value, does not apply to '
      'the hardware of the unit: no value is given (the screen does not show '
      'that row); the same list with the hardware present gives them '
      '(TEST FIXTURE, INVENTED: the option and its name)', () async {
    final fx = await _open(_threeAges);
    final id = await fx.start();
    final snapshot = (await fx.store.runSnapshot(id))!;
    final types = await fx.store.cellTypes();
    const option = 'sidewinder.O1';
    String withHardware({required bool onRow}) {
      final json =
          jsonDecode(snapshot.run.definitionJson) as Map<String, Object?>;
      final model = json['model']! as Map<String, Object?>;
      model['options'] = [
        {
          'id': option,
          'name': {'en': 'Invented option'},
        },
      ];
      for (final list in json['lists']! as List<Object?>) {
        for (final section in (list! as Map)['sections'] as List<Object?>) {
          for (final row in (section! as Map)['rows'] as List<Object?>) {
            final r = row! as Map<String, Object?>;
            if (r['id'] != r10) continue;
            if (onRow) {
              r['hardware'] = {'option': option};
            } else {
              for (final v in r['values']! as List<Object?>) {
                (v! as Map<String, Object?>)['hardware'] = {'option': option};
              }
            }
          }
        }
      }
      return jsonEncode(json);
    }

    List<AgeValueAtAbort> given(String json, Set<String> options) =>
        cellAgesAtAbort(
          db.RunAtClosing(
            run: _withDefinition(snapshot.run, json, options),
            answers: snapshot.atClosing.answers,
            values: snapshot.atClosing.values,
            cells: snapshot.atClosing.cells,
          ),
          snapshot.cellsAtRunDate,
          types,
        );
    final warned = [
      for (final c in fx.cells.take(2)) (stepKey: r10, valueKey: v5, cellId: c),
    ];
    for (final onRow in [true, false]) {
      final json = withHardware(onRow: onRow);
      // The edited list decodes and gives the values with the option...
      expect(given(json, {option}), warned, reason: 'onRow: $onRow');
      // ...and none without it.
      expect(given(json, const {}), isEmpty, reason: 'onRow: $onRow');
    }
  });

  test(
    'R16, a guard: a position that holds two cells at the date of the run '
    '(written behind the layer, which refuses it; the screen judges no age '
    'there) gets no value; the other positions are as the screen showed '
    'them (TEST FIXTURE, INVENTED: the removal day of the second cell)',
    () async {
      final fx = await _open(
        (p, _) => p == 3 ? installedDay : CalendarDate(2000, 1, 15),
      );
      final id = await fx.start();
      final type = (await fx.store.cell(fx.cells.first))!.cellTypeId;
      final tool = raw.sqlite3.open(databaseFile(fx.dir).path);
      addTearDown(tool.close);
      // No installation date, removed after the day of the run: installed at
      // that date too.
      tool.execute(
        'INSERT INTO cells (unit_id, cell_type_id, position, removal_date) '
        'VALUES (?, ?, 1, ?)',
        [fx.unitId, type, '2027-01-15'],
      );
      expect([
        for (final c in await fx.store.cellsInstalledAt(fx.unitId, runDay))
          if (c.position == 1) c.id,
      ], hasLength(2));
      final view = await fx.view(id);
      expect(
        valueOf(view, r10, v5).slots.first.position,
        isA<RunCellsAtPosition>(),
      );
      final expected = _ageOnly(_shownAtR10(view, id));
      expect([for (final l in expected) l.substring(0, 1)], ['2']);
      await fx.runs.abort(id);
      expect(await fx.cellValues(id), ['$r10 $v5 2 null null']);
      expect(await fx.recordedAtR10(id), expected);
    },
  );

  test('FU2 (his "a", docs/step-7/questions-for-arnaud.md line 61: for a '
      'paper checklist typed today and dated in the past, the age of a cell '
      'is judged on the date written on the checklist), at an ABORT (kept by '
      'decision D118 (c): no test pinned it): a run whose date is changed to '
      'the day its cells were installed records no warning of their age, '
      'though the same cells are past their limit on the day the run was '
      'started and on the day the test runs', () async {
    // TEST FIXTURE, INVENTED: every cell installed long ago.
    final longAgo = CalendarDate(2000, 1, 15);
    final fx = await _open((p, fx) => longAgo);
    final id = await fx.start();
    // What the fixture is for: at the day the run was started, and on the
    // day this test runs, the screen and the rules give the age of every
    // cell at its limit.
    final atStart = _ageOnly(_shownAtR10(await fx.view(id), id));
    expect([for (final l in atStart) l.substring(0, 1)], ['1', '2', '3']);
    expect(
      atStart.every((l) => l.contains(' ${WarningCause.cellAge.wire} ')),
      isTrue,
      reason: '$atStart',
    );
    final today = CalendarDate.fromDateTime(DateTime.now());
    expect(
      judgeCellAge(
        rules.RunCell(cellId: 1, position: 1, installationDate: longAgo),
        fx.galvanic,
        fx.content.cellTypes,
        today,
      ).warnings.map((w) => w.cause),
      contains(WarningCause.cellAge),
    );

    // The date of the run: the day the cells were installed.
    expect(await fx.runs.saveDateTime(id, longAgo, runTime), const Saved());
    final view = await fx.view(id);
    expect(view.head.date, longAgo);
    expect(_ageOnly(_shownAtR10(view, id)), isEmpty);

    expect(await fx.runs.abort(id), const RunAborted(reasonKept: true));
    expect(await fx.cellValues(id), isEmpty);
    expect(await fx.recordedAtR10(id), isEmpty);
    expect([
      for (final w in await fx.store.warningsOf(id)) w.cause,
    ], isNot(contains(WarningCause.cellAge.wire)));
    expect((await fx.record(id)).hash, RunHashCheck.matches);
  });

  test('R16 and FU7: "before any reading" means NO VALUE OF THE RUN ABOUT A '
      'CELL, whether it holds a number or not. A reading typed and then '
      'cleared leaves its row, empty, about its cell: that cell has a '
      'reading, and the abort is an abort after a reading (follow-up FU7 of '
      'docs/step-7/questions-for-arnaud.md, his words "yes"): the cell of '
      'the cleared row gets no value at R10 and, about its row, what the '
      'rules give for it (here the warning of its missing manufacture '
      'date), as before; the other cells, with no reading, record the age '
      'the screen showed at R10', () async {
    final fx = await _open(_threeAges);
    final id = await fx.start();
    // TEST FIXTURE, INVENTED: a reading in air of the young cell 3, typed
    // and then cleared.
    var view = await fx.view(id);
    final sheet = sheetOf(view, r11, w1);
    final unit = sheet.columns.singleWhere((c) => c.columnId == c1).spec.unit;
    final target = typedSlot(sheet, c1, 3).target!;
    expect(
      await fx.runs.saveNumber(
        id,
        target,
        number: ExactDecimal.parse('10.5'),
        typedText: null,
        typedIn: unit,
      ),
      const Saved(),
    );
    expect(
      await fx.runs.saveNumber(
        id,
        target,
        number: null,
        typedText: null,
        typedIn: unit,
      ),
      const Saved(),
    );
    expect(await fx.cellValues(id), ['$r11 $c1 3 null null']);
    view = await fx.view(id);
    // The screen still shows the age of cells 1 and 2 at R10.
    expect(
      [for (final l in _ageOnly(_shownAtR10(view, id))) l.substring(0, 1)],
      ['1', '2'],
    );
    final expected = _ageOnly(_shownAtR10(view, id));
    await fx.runs.abort(id);
    expect(await fx.cellValues(id), [
      '$r11 $c1 3 null null',
      for (final p in [1, 2]) '$r10 $v5 $p null null',
    ]);
    expect(await fx.recordedAtR10(id), expected);
    final values = await fx.store.valuesOf(id);
    final cleared = values.singleWhere((v) => v.stepKey == r11);
    final atR10 = {
      for (final v in values)
        if (v.stepKey == r10) v.id,
    };
    expect(
      [
        for (final w in await fx.store.warningsOf(id))
          if (w.answerValueId != null && !atR10.contains(w.answerValueId))
            '${w.answerValueId} ${w.cause}',
      ],
      ['${cleared.id} ${WarningCause.cellManufactureDateMissing.wire}'],
    );
    expect(await fx.store.verifyRunHash(id), isNull);
  });

  test('R16 and FU7 (his words "yes", questions-for-arnaud.md line 81), a '
      'reading of the OLD cell 1, whose age the screen warns of at R10, '
      'typed and then cleared (the review of round E, S1, probe T7): its '
      'empty row is still about cell 1, so cell 1 counts as read and gets no '
      'value at R10 (its age stays where the rules put it, at R11, once); '
      'cell 2, with no reading, records at R10 the age the screen showed; '
      'everything but R10 is what the same run aborted as before R16 '
      'records', () async {
    // TEST FIXTURE, INVENTED: a reading in air of the old cell 1, typed and
    // then cleared.
    Future<void> typeAndClear(_Fx fx, int id) async {
      final sheet = sheetOf(await fx.view(id), r11, w1);
      final unit = sheet.columns.singleWhere((c) => c.columnId == c1).spec.unit;
      final target = typedSlot(sheet, c1, 1).target!;
      for (final number in [ExactDecimal.parse('10.5'), null]) {
        expect(
          await fx.runs.saveNumber(
            id,
            target,
            number: number,
            typedText: null,
            typedIn: unit,
          ),
          const Saved(),
        );
      }
    }

    final fx = await _open(_threeAges);
    final id = await fx.start();
    await typeAndClear(fx, id);
    expect(await fx.cellValues(id), ['$r11 $c1 1 null null']);
    final view = await fx.view(id);
    final expected = _ageOnly(_shownAtR10(view, id));
    // What the fixture is for: the screen still shows the age of cells 1
    // and 2 at R10.
    expect([for (final l in expected) l.substring(0, 1)], ['1', '2']);
    final ofCell2 = [
      for (final l in expected)
        if (l.startsWith('2 ')) l,
    ];

    expect(await fx.runs.abort(id), const RunAborted(reasonKept: true));
    expect(await fx.cellValues(id), [
      '$r11 $c1 1 null null',
      '$r10 $v5 2 null null',
    ]);
    expect(await fx.recordedAtR10(id), ofCell2);

    final before = await _open(_threeAges);
    final old = await before.start();
    await typeAndClear(before, old);
    await _abortAsBeforeR16(before, old);
    List<String> butR10(List<String> content) => [
      for (final line in content)
        if (!line.contains(' $r10 ')) line,
    ];
    final now = await _closedContent(fx, id);
    final then = await _closedContent(before, old);
    expect(butR10(now), butR10(then));
    // About the cleared row of cell 1: its age once, and the info of its
    // missing manufacture date, as before R16.
    final aboutCell1 = [
      for (final line in now)
        if (line.startsWith('warning $r11 $c1 1 ')) line.split(' ')[6],
    ];
    expect(
      aboutCell1..sort(),
      [WarningCause.cellAge.wire, WarningCause.cellManufactureDateMissing.wire]
        ..sort(),
    );
    expect(await fx.store.verifyRunHash(id), isNull);
  });
}
