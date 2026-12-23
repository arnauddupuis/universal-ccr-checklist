// R16 of docs/step-7/questions-for-arnaud.md (line 31): "A checklist
// aborted before any reading is typed records no warning for the age of a
// cell, though the screen showed that warning at the first row of the
// readings. Should the record of such an abort carry it?" His words of
// 2026-12-23 (line 33): "Yes it should carry it". Decision D117 (b), T3:
// "the record of a checklist aborted before any reading carries the age
// warning that the screen showed, and only that case (FU7 asks the rest)".
//
// On the REAL generated files (assets/checklists, made by tools/check.sh from
// the content sheets), through the runs repository on a real database
// file: what the run screen shows at row R10 (the age of each cell, judged
// at the date of the run with the run's frozen cell types) is compared with
// what the abort records and what the record shows. Not built, and held
// here: an abort after a reading (follow-up FU7 of
// docs/step-7/questions-for-arnaud.md, not answered), the warnings of a
// missing installation or manufacture date (the same follow-up), and a
// completion (it cannot be completed without the readings of its cells).
//
// No domain value is typed: every level and every date limit comes from the
// shipped cell types file, through the rules. TEST FIXTURES, INVENTED (named
// so where they are written): the clock of the database, the installation
// dates of the cells, the readings, the reasons.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/data/db/local_database.dart' as db;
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

import '../db/support.dart' show openLocalDatabaseAt, testFolder;
import 'runs_repository_support.dart';

// CHK-33
const chk33 = 'The diver can abort at any moment.';
// CHK-37
const chk37 =
    'An aborted checklist is kept in the history and is immutable like a '
    'completed one.';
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
Future<_Fx> _open(CalendarDate? Function(int p, _Fx fx) installed) async {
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

void main() {
  test('R16 (his "Yes it should carry it"), CHK-33 "$chk33", CHK-37 '
      '"$chk37": a Sidewinder checklist ABORTED BEFORE ANY READING IS TYPED '
      'records, for each cell, the warning of its age that the run screen '
      'showed at row R10, at the same level, with the same cause and limit, '
      'pointing to R10 about that cell, once; the warnings of a missing date '
      'that the screen showed beside it are not recorded (FU7); the record '
      'shows them at R10 and matches its fingerprint, also after the file is '
      'reopened', () async {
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
    // One value with no number for each cell, at R10, and no other.
    expect(await fx.cellValues(id), [
      for (var p = 1; p <= fx.cells.length; p++) '$r10 $v5 $p null null',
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
    'is missing, which is not the warning of the age (follow-up FU7 asks '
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

  test('FU7 (not answered, nothing built): a checklist aborted AFTER a '
      'reading of one cell records what it recorded before this round: the '
      'cells with no reading get no warning of their age and no value at '
      'R10', () async {
    final fx = await _open(_threeAges);
    final id = await fx.start();
    // TEST FIXTURE, INVENTED: one reading in air, of the young cell 3.
    var view = await fx.view(id);
    final slot = typedSlot(sheetOf(view, r11, w1), c1, 3);
    expect(
      await fx.runs.saveNumber(
        id,
        slot.target!,
        number: ExactDecimal.parse('10.5'),
        typedText: null,
        typedIn: sheetOf(
          view,
          r11,
          w1,
        ).columns.singleWhere((c) => c.columnId == c1).spec.unit,
      ),
      const Saved(),
    );
    view = await fx.view(id);
    expect(_ageOnly(_shownAtR10(view, id)), isNotEmpty);
    await fx.runs.abort(id);
    expect(await fx.recordedAtR10(id), isEmpty);
    final values = await fx.store.valuesOf(id);
    expect(values.where((v) => v.stepKey == r10), isEmpty);
    final aboutCells1And2 = {
      for (final v in values)
        if (v.subject case db.CellSubject(:final cellId)
            when cellId != fx.cells[2])
          v.id,
    };
    expect(aboutCells1And2, isEmpty);
    expect(
      [
        for (final w in await fx.store.warningsOf(id))
          if (w.answerValueId != null) w.answerValueId,
      ].where(aboutCells1And2.contains),
      isEmpty,
    );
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
      for (var p = 1; p <= fx.cells.length; p++) '$r10 $v5 $p null null',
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
    expect(await fx.cellValues(id), [
      for (var p = 1; p <= fx.cells.length; p++) '$r10 $v5 $p null null',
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

  test('cellAgesAtAbort gives nothing when a value is about a cell, when the '
      'run cannot be read from its own row, or when a position holds no '
      'cell or a cell whose type has no kind; one value per position at R10 '
      'otherwise', () async {
    final fx = await _open(_threeAges);
    final id = await fx.start();
    final snapshot = (await fx.store.runSnapshot(id))!;
    final types = await fx.store.cellTypes();
    expect(
      cellAgesAtAbort(snapshot.atClosing, snapshot.cellsAtRunDate, types),
      [for (final c in fx.cells) (stepKey: r10, valueKey: v5, cellId: c)],
    );
    // A position with no cell at the date of the run: left out.
    expect(
      cellAgesAtAbort(
        snapshot.atClosing,
        snapshot.cellsAtRunDate.skip(1).toList(),
        types,
      ),
      [
        for (final c in fx.cells.skip(1))
          (stepKey: r10, valueKey: v5, cellId: c),
      ],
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
    // A value about a cell: nothing.
    await fx.store.saveValue(
      id,
      r11,
      c1,
      subject: db.CellSubject(fx.cells.last),
      number: ExactDecimal.parse('10.5'),
    );
    final after = (await fx.store.runSnapshot(id))!;
    expect(
      cellAgesAtAbort(after.atClosing, after.cellsAtRunDate, types),
      isEmpty,
    );
  });
}
