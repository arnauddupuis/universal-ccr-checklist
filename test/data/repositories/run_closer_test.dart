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

// A run is closed with its warnings in one transaction (decision B of
// milestone M3; docs/step-7/database.md, "Closing a run with its
// warnings"): RunCloser, the one way the application closes a run, judges
// it with the rules on its own frozen copies and at its own date, and the
// database writes the warnings before it computes the hash. A completion
// is refused, with nothing written, when the completion rules refuse the
// run (lib/rules/completion.dart), and the optional steps left unanswered
// are recorded as skipped in the same transaction; an abort is never
// stopped by them (task L of the trip build).
//
// The tests on the shipped Sidewinder list read the generated files of
// assets/checklists (tools/check.sh generates them from the content
// sheets) and type no domain value: which steps are optional, which values
// are required and which row is the pre-breathe are read from the files.
//
// TEST FIXTURES, INVENTED: the files are the invented cell types file "F"
// and model file "trial" of docs/step-7/rules.md, section 3
// (test/rules/support/trial.dart), and every number, date and text typed
// here is made up. None is a limit, level or text of a real rebreather.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/core/dates/calendar_date.dart';
import 'package:universal_ccr_checklist/core/numbers/exact_decimal.dart';
import 'package:universal_ccr_checklist/data/db/local_database.dart';
import 'package:universal_ccr_checklist/data/db/manufacture_date.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart'
    show RowValue, StepRole, Tick;
import 'package:universal_ccr_checklist/data/format/format_values.dart';
import 'package:universal_ccr_checklist/data/repositories/run_closer.dart';
import 'package:universal_ccr_checklist/data/repositories/run_starter.dart';
import 'package:universal_ccr_checklist/data/seeding/frozen_copies.dart';
import 'package:universal_ccr_checklist/data/seeding/seeding.dart';
import 'package:universal_ccr_checklist/data/seeding/shipped_content.dart';
import 'package:universal_ccr_checklist/rules/completion.dart';
import 'package:universal_ccr_checklist/rules/judge_run.dart';
import 'package:universal_ccr_checklist/rules/run_input.dart';

import '../../rules/support/trial.dart' as trial;
import '../db/completion_support.dart';
import '../db/support.dart' show openLocalDatabaseAt, testFolder;
import 'support.dart';

/// A clock that moves one second at each reading, and throws at the reading
/// [failAt] once it is armed: a fault injected inside a transaction.
class _Clock {
  DateTime _at = DateTime.utc(2026, 3, 4, 5, 6, 7);
  int? failAt;
  int _readings = 0;

  DateTime now() {
    _readings++;
    if (failAt != null && _readings >= failAt!) {
      throw StateError('an injected fault');
    }
    return _at = _at.add(const Duration(seconds: 1));
  }

  /// Arms the fault at the [n]th reading from now.
  void failAfter(int n) {
    _readings = 0;
    failAt = n;
  }
}

/// A database seeded with the invented files, a unit of "trial" with two
/// cells: cell 1 of the galvanic type CT21 at position 1, cell 2 of the
/// solid state type CT22 at position 2.
class _Unit {
  _Unit(this.dir, this.clock, this.db, this.content, this.unit, this.list);
  final Directory dir;
  final _Clock clock;
  LocalDatabase db;
  final ShippedContent content;
  final int unit;
  final int list;
  late int cell1;
  late int cell2;

  RunCloser get closer => RunCloser(database: db);

  Future<int> start(CalendarDate date) => RunStarter(
    database: db,
    content: content,
  ).start(unitId: unit, definitionId: list, date: date, origin: RunOrigin.app);

  Future<int> value(
    int run,
    String row,
    String key,
    String number, {
    int? cell,
  }) => db.saveValue(
    run,
    'trial.$row',
    'trial.$key',
    subject: cell == null ? const NoSubject() : CellSubject(cell),
    number: ExactDecimal.parse(number),
  );

  /// Values on both sides of the limits of "trial": one of each form of
  /// limit applied (a bound, a tolerance, a comparison, a tolerance between
  /// two answers, and a failed step, which has no number), a computed
  /// linearity, a critical level of a cell type, and values inside their
  /// limits, which give nothing.
  Future<void> fill(int run) async {
    // V1, millivolts in air, per cell: cell 1 below the printed low end
    // and below the critical level of CT21; cell 2 above the printed high
    // end.
    await value(run, 'R1', 'V1', '30.0', cell: cell1);
    await value(run, 'R1', 'V1', '53.1', cell: cell2);
    // V2, millivolts in oxygen: inside every limit.
    await value(run, 'R2', 'V2', '60', cell: cell1);
    // V3, a battery: above its low bound, so nothing.
    await db.saveValue(
      run,
      'trial.R3',
      'trial.V3',
      subject: const BatterySubject('trial.B1'),
      number: ExactDecimal.parse('6.4'),
    );
    // V4: outside its tolerance (critical).
    await value(run, 'R4', 'V4', '8.7');
    // V6 below V5: the rule of R6.
    await value(run, 'R5', 'V5', '9');
    await value(run, 'R6', 'V6', '8.5');
    // The linearity of cell 1, below the limit of its part.
    await value(run, 'R8', 'C1', '20.66', cell: cell1);
    await value(run, 'R9', 'C3', '34.34', cell: cell1);
    // C6 more than its distance from C5, about cell 1.
    await value(run, 'R9', 'C5', '10', cell: cell1);
    await value(run, 'R9', 'C6', '12', cell: cell1);
    // A failed optional step and a failed mandatory one; a passed one.
    await db.saveStepState(run, 'trial.R7', StepState.failed);
    await db.saveStepState(run, 'trial.R10', StepState.failed);
    await db.saveStepState(run, 'trial.R11', StepState.passed);
  }

  /// Answers on [run] what the completion rules still ask (RunCloser
  /// refuses a run that they refuse, task L of the trip build): its
  /// mandatory steps left unanswered passed, and its required values and
  /// columns missing typed, each inside every limit of the invented files,
  /// so that nothing is added to what the run records.
  Future<void> answerTheRest(int run) => answerWhatCompletionAsks(
    db,
    run,
    numberOf: (step, key, position) =>
        trialNumbersInsideTheLimits[key] ?? fail(key),
  );

  /// The run [run] as the closing reads it.
  Future<RunAtClosing> atClosing(int run) async {
    final row = (await db.run(run))!;
    return RunAtClosing(
      run: row,
      answers: await db.answersOf(run),
      values: await db.valuesOf(run),
      cells: await db.cellsOf(row.unitId),
    );
  }

  /// "level/cause/key @row.value cN" of each recorded warning of [run].
  Future<List<String>> summaries(int run) async {
    final answers = {for (final a in await db.answersOf(run)) a.id: a};
    final values = {for (final v in await db.valuesOf(run)) v.id: v};
    String short(String k) => k.startsWith('trial.') ? k.substring(6) : k;
    return [
      for (final w in await db.warningsOf(run))
        [
          '${w.level.storageName}/${w.cause}/${w.limit.limitKey}',
          ' @${short(answers[w.answerId]!.stepKey)}',
          if (w.answerValueId != null)
            '.${short(values[w.answerValueId]!.valueKey)}',
          if (values[w.answerValueId]?.subject case CellSubject(:final cellId))
            ' c${cellId == cell1 ? 1 : 2}',
        ].join(),
    ];
  }
}

Future<_Unit> _unit({
  CalendarDate? installed,
  bool installCell2 = true,
  trial.Trial? files,
}) async {
  final dir = testFolder();
  final clock = _Clock();
  final db = await openLocalDatabaseAt(dir, clock.now);
  final content = decodeShippedFiles(trialFiles(files));
  await seedShippedContent(db, content);
  final model = (await db.models()).singleWhere((m) => m.modelKey == 'trial');
  final unit = await db.addUnit(
    NewUnit(modelId: model.id, name: 'Invented unit', cellCount: 2),
  );
  final list = (await db.definitionsOf(model.id))
      .singleWhere((d) => d.definitionKey == 'trial.L1')
      .id;
  final types = {for (final t in await db.cellTypes()) t.typeKey: t.id};
  final u = _Unit(dir, clock, db, content, unit, list);
  final at = installed ?? CalendarDate(2024, 6, 1);
  u.cell1 = await db.addCell(
    NewCell(
      unitId: unit,
      cellTypeId: types['cell-types.CT21']!,
      position: 1,
      installationDate: at,
      manufactureDate: ManufactureDate.day(CalendarDate(2024, 5, 10)),
    ),
  );
  u.cell2 = await db.addCell(
    NewCell(
      unitId: unit,
      cellTypeId: types['cell-types.CT22']!,
      position: 2,
      installationDate: installCell2 ? at : null,
      manufactureDate: ManufactureDate.day(CalendarDate(2024, 5, 10)),
    ),
  );
  addTearDown(() => u.db.close());
  return u;
}

/// A database seeded with the shipped files of assets/checklists, and a
/// unit of the Sidewinder model with its number of cells by default, each
/// position holding a cell of a galvanic type of the shipped cell types
/// file, installed before the run (invented dates).
class _Sidewinder {
  _Sidewinder(this.db, this.content, this.unit, this.list);
  final LocalDatabase db;
  final ShippedContent content;
  final int unit;
  final int list;

  RunCloser get closer => RunCloser(database: db);

  Future<int> start() => RunStarter(database: db, content: content).start(
    unitId: unit,
    definitionId: list,
    date: CalendarDate(2026, 12, 13),
    origin: RunOrigin.app,
  );
}

Future<_Sidewinder> _sidewinder() async {
  final files =
      Directory('assets/checklists')
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.json'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));
  expect(files, isNotEmpty, reason: 'tools/check.sh generates them');
  final content = decodeShippedFiles([
    for (final f in files)
      ShippedFile(f.uri.pathSegments.last, f.readAsBytesSync()),
  ]);
  final db = await openLocalDatabaseAt(testFolder(), DateTime.now);
  addTearDown(db.close);
  await seedShippedContent(db, content);
  final file = content.models
      .singleWhere((m) => m.loaded.file.model.id == 'sidewinder')
      .loaded
      .file;
  final cells = file.model.cellsByDefault.valueOrNull!;
  final model = (await db.models()).singleWhere(
    (m) => m.modelKey == 'sidewinder',
  );
  final unit = await db.addUnit(
    NewUnit(modelId: model.id, name: 'Invented unit', cellCount: cells),
  );
  final type = (await db.cellTypes()).firstWhere(
    (t) => t.technology == CellTechnology.galvanic,
  );
  for (var position = 1; position <= cells; position++) {
    await db.addCell(
      NewCell(
        unitId: unit,
        cellTypeId: type.id,
        position: position,
        installationDate: CalendarDate(2026, 10, 1),
      ),
    );
  }
  final list = (await db.definitionsOf(model.id))
      .singleWhere((d) => d.kind == DefinitionKind.checklist && !d.retired)
      .id;
  return _Sidewinder(db, content, unit, list);
}

/// What the rules give for this run, as the fixture of rules.md, section 3,
/// reads it: one warning of each form, each where it belongs.
const _expected = [
  'critical/valueLimit/cell-types.LV25 @R1.V1 c1',
  'warning/valueLimit/trial.V1#limits[1] @R1.V1 c2',
  'critical/valueLimit/trial.V4#limits[0] @R4.V4',
  'warning/answersRule/trial.R6#rules[0] @R6.V6',
  'info/failedStep/cell-types.GR8 @R7',
  'critical/valueLimit/cell-types.LV25 @R8.C1 c1',
  'warning/valueLimit/cell-types.LV26 @R9.C3 c1',
  'critical/computedLimit/cell-types.WP24#limits[0] @R9.C3 c1',
  'warning/answersRule/trial.W2#rules[0] @R9.C6 c1',
  'warning/failedStep/cell-types.GR9 @R10',
];

/// [rows] as the warnings to record, without their identifiers.
List<NewWarning> _asNew(List<WarningRow> rows) => [
  for (final w in rows)
    NewWarning(
      runId: w.runId,
      level: w.level,
      cause: w.cause,
      answerId: w.answerId,
      answerValueId: w.answerValueId,
      limit: w.limit,
    ),
];

const field06 =
    'L89: "A critical warning is recorded but does not prevent the checklist '
    'from finishing."';
const field04 =
    'L87: "**Out of range or failed item:** warn and record. The application '
    'does not block"';
const abortAnyMoment = 'L173: "The diver can abort at any moment."';
const field30 =
    'L84: "a checklist cannot be completed while a mandatory value is '
    'missing."';
const field31 =
    'L85: "a checklist can be completed with a step left unanswered if and '
    'only if that step is marked optional."';
const field36 =
    'L86: "An optional step left unanswered when the checklist is completed '
    'is recorded as skipped."';
const field59 =
    'L84: "A mandatory value of an optional step is needed only when the '
    'step is ticked."';
const field12 =
    'L93: "The step can stay unticked when the checklist is completed"';
const field46 =
    'L93: "A pre-breathe left unticked appears in the record as skipped: we '
    'have no way of knowing if it has been done or not."';
const abortedCount =
    'L173: "An aborted checklist is kept in the history and is immutable like '
    'a completed one. Its values count in the statistics"';

/// The one warning of a run that could not be judged when it was aborted,
/// as this test reads decision D36 (2).
NewWarning _notJudged(int run) => NewWarning(
  runId: run,
  level: WarningLevel.warning,
  cause: 'notJudgedAtClosing',
);

/// A run started without RunStarter, with copies in no format: only the
/// tests of the layer can do this.
Future<int> _undecodable(_Unit u) => u.db.startRun(
  NewRun(
    unitId: u.unit,
    definitionId: u.list,
    date: CalendarDate(2024, 6, 15),
    origin: RunOrigin.app,
    cellTypesJson: '{}',
    appTextsJson: '{}',
  ),
);

void main() {
  test('FIELD-06 $field06 A run with critical warnings is completed through '
      'RunCloser: it is completed, its critical warnings are recorded, and '
      'its hash matches', () async {
    trial.expectQuoted(field06);
    final u = await _unit();
    final run = await u.start(CalendarDate(2024, 6, 15));
    await u.fill(run);
    await u.answerTheRest(run);
    await u.closer.complete(run);
    final closed = (await u.db.run(run))!;
    expect(closed.status, RunStatus.completed);
    final warnings = await u.db.warningsOf(run);
    expect(
      warnings.where((w) => w.level == WarningLevel.critical),
      hasLength(4),
    );
    expect(await u.db.verifyRunHash(run), isNull);
  });

  test('FIELD-04 $field04 The out of range values and the failed steps are '
      'recorded, each with the limit applied and where it came from, and '
      'are exactly the output of the rules; one of each form of limit; '
      'read back from the reopened file, the hash matches', () async {
    trial.expectQuoted(field04);
    final u = await _unit();
    final run = await u.start(CalendarDate(2024, 6, 15));
    await u.fill(run);
    await u.answerTheRest(run);
    final expected = warningsAtClosing(await u.atClosing(run));
    await u.closer.complete(run);
    expect(_asNew(await u.db.warningsOf(run)), expected);
    expect(await u.summaries(run), _expected);

    // Every form of limit is in the table, with its columns.
    final byKey = {
      for (final w in await u.db.warningsOf(run)) w.limit.limitKey: w.limit,
    };
    expect(
      byKey['cell-types.LV25'],
      AppliedLimit(
        limitKey: 'cell-types.LV25',
        side: LimitSide.low,
        value: ExactDecimal.parse('33.1'),
        unit: 'mV',
        numberRaisesLevel: false,
        source: 'requirements',
      ),
    );
    expect(
      byKey['trial.V4#limits[0]'],
      AppliedLimit(
        limitKey: 'trial.V4#limits[0]',
        value: ExactDecimal.parse('8.15'),
        unit: 'bar',
        distance: ExactDecimal.parse('0.45'),
        distanceRaisesLevel: false,
        source: 'manual',
      ),
    );
    expect(
      byKey['trial.R6#rules[0]'],
      AppliedLimit(
        limitKey: 'trial.R6#rules[0]',
        side: LimitSide.low,
        value: ExactDecimal.parse('9'),
        unit: 'bar',
        numberRaisesLevel: false,
        source: 'requirements',
      ),
    );
    expect(
      byKey['trial.W2#rules[0]'],
      AppliedLimit(
        limitKey: 'trial.W2#rules[0]',
        value: ExactDecimal.parse('10'),
        unit: 'mV',
        distance: ExactDecimal.parse('1.5'),
        distanceRaisesLevel: false,
        source: 'printed',
      ),
    );
    expect(
      byKey['cell-types.GR9'],
      const AppliedLimit(limitKey: 'cell-types.GR9', source: 'requirements'),
    );

    final before = await u.db.warningsOf(run);
    await u.db.close();
    u.db = await openLocalDatabaseAt(u.dir, u.clock.now);
    expect(await u.db.warningsOf(run), before);
    expect(await u.db.verifyRunHash(run), isNull);
    final report = await u.db.verifyClosedRunHashes();
    expect(report.checkedRuns, 1);
    expect(report.mismatches, isEmpty);
  });

  test('$abortedCount An aborted run records its warnings too, with its '
      'reason, and matches its hash', () async {
    trial.expectQuoted(abortedCount);
    final u = await _unit();
    final run = await u.start(CalendarDate(2024, 6, 15));
    await u.fill(run);
    final expected = warningsAtClosing(await u.atClosing(run));
    await u.closer.abort(run, reason: 'Invented reason');
    final closed = (await u.db.run(run))!;
    expect(closed.status, RunStatus.aborted);
    expect(closed.abortReason, 'Invented reason');
    expect(_asNew(await u.db.warningsOf(run)), expected);
    expect(await u.summaries(run), _expected);
    expect(await u.db.verifyRunHash(run), isNull);
  });

  test('a run with no out of range value and nothing failed closes with no '
      'warning; what is not judged is never recorded and does not stop the '
      'closing', () async {
    // Cell 2 has no installation date, and the invented file has no rule
    // for the level of the warning that says so (decision D39 (4)): that
    // warning is not judged.
    final u = await _unit(
      installCell2: false,
      files: trial.Trial()..generalRules.remove('cell-types.GR12'),
    );
    final run = await u.start(CalendarDate(2024, 6, 15));
    await u.value(run, 'R1', 'V1', '45', cell: u.cell1);
    await u.value(run, 'R1', 'V1', '45', cell: u.cell2);
    await u.answerTheRest(run);
    final judged = await u.atClosing(run);
    final frozen = decodeFrozenRun(judged.run);
    expect(warningsAtClosing(judged), isEmpty);
    expect(
      trial.summarise(judgeRun(judgementInputOf(judged, frozen))),
      isNotEmpty,
      reason: 'something is not judged',
    );
    await u.closer.complete(run);
    expect((await u.db.run(run))!.status, RunStatus.completed);
    expect(await u.db.warningsOf(run), isEmpty);
    expect(await u.db.verifyRunHash(run), isNull);
  });

  test('an abort whose judgement succeeds writes no row "notJudgedAtClosing" '
      '(decision D36 (2): only when the run cannot be judged): a clean run '
      'aborted records no row at all, and a run aborted with warnings records '
      'its warnings and no such row; both hashes verify', () async {
    // A clean run: nothing out of range, nothing failed.
    final u = await _unit();
    final clean = await u.start(CalendarDate(2024, 6, 15));
    await u.value(clean, 'R1', 'V1', '45', cell: u.cell1);
    await u.value(clean, 'R1', 'V1', '45', cell: u.cell2);
    expect(warningsAtClosing(await u.atClosing(clean)), isEmpty);
    expect(warningsAtAbort(await u.atClosing(clean)), isEmpty);
    await u.closer.abort(clean, reason: 'Invented reason');
    expect((await u.db.run(clean))!.status, RunStatus.aborted);
    expect(await u.db.warningsOf(clean), isEmpty);
    expect(await u.db.verifyRunHash(clean), isNull);

    // A run with warnings.
    final warned = await u.start(CalendarDate(2024, 6, 15));
    await u.fill(warned);
    final expected = warningsAtClosing(await u.atClosing(warned));
    expect(expected, isNotEmpty);
    expect(warningsAtAbort(await u.atClosing(warned)), expected);
    await u.closer.abort(warned);
    final rows = await u.db.warningsOf(warned);
    expect(_asNew(rows), expected);
    expect(rows.where((w) => w.cause == 'notJudgedAtClosing'), isEmpty);
    expect(await u.db.verifyRunHash(warned), isNull);
  });

  test(
    'a fault inside the closing transaction, after the warnings were '
    'written, leaves no warning: the run stays in progress as it was',
    () async {
      final u = await _unit();
      final run = await u.start(CalendarDate(2024, 6, 15));
      await u.fill(run);
      await u.answerTheRest(run);
      final before = (await u.db.run(run))!;
      // The closing reads the clock twice: when it marks the run, before the
      // warnings are written, and when it closes it, after them. The second
      // reading fails.
      u.clock.failAfter(2);
      await expectLater(u.closer.complete(run), throwsA(anything));
      u.clock.failAt = null;
      expect(await u.db.run(run), before);
      expect(await u.db.warningsOf(run), isEmpty);
      // The same closing, without the fault, records everything once.
      await u.closer.complete(run);
      expect(await u.summaries(run), _expected);
    },
  );

  test('a warning that the database refuses, last of the list, leaves none '
      'of the others', () async {
    final u = await _unit();
    final run = await u.start(CalendarDate(2024, 6, 15));
    await u.fill(run);
    final before = (await u.db.run(run))!;
    final good = warningsAtClosing(await u.atClosing(run));
    expect(good, isNotEmpty);
    await expectLater(
      u.db.completeRun(
        run,
        warnings: (_) => [
          ...good,
          NewWarning(
            runId: run,
            level: WarningLevel.info,
            cause: 'valueLimit',
            answerId: 999999,
          ),
        ],
      ),
      throwsA(isA<ConstraintViolationException>()),
    );
    expect(await u.db.run(run), before);
    expect(await u.db.warningsOf(run), isEmpty);
  });

  test(
    'a warning of another run is refused before anything is written',
    () async {
      final u = await _unit();
      final run = await u.start(CalendarDate(2024, 6, 15));
      final before = (await u.db.run(run))!;
      await expectLater(
        u.db.completeRun(
          run,
          warnings: (_) => [
            NewWarning(
              runId: run + 1,
              level: WarningLevel.info,
              cause: 'valueLimit',
            ),
          ],
        ),
        throwsArgumentError,
      );
      expect(await u.db.run(run), before);
    },
  );

  test('a run whose copies do not decode is not completed: the completion '
      'throws, and the run stays in progress with nothing written', () async {
    final u = await _unit();
    final run = await _undecodable(u);
    final before = (await u.db.run(run))!;
    await expectLater(
      u.closer.complete(run),
      throwsA(isA<FrozenRunException>()),
    );
    expect(await u.db.run(run), before);
    expect(await u.db.warningsOf(run), isEmpty);
  });

  test(
    '$abortAnyMoment A run whose copies do not decode is still aborted, '
    'with the one warning that says it was not judged (decision D36 (2))',
    () async {
      trial.expectQuoted(abortAnyMoment);
      final u = await _unit();
      final run = await _undecodable(u);
      await u.closer.abort(run, reason: 'Invented reason');
      expect((await u.db.run(run))!.status, RunStatus.aborted);
      expect(_asNew(await u.db.warningsOf(run)), [_notJudged(run)]);
      expect(await u.db.verifyRunHash(run), isNull);
    },
  );

  test('$abortAnyMoment When the rules throw, an abort is still recorded, '
      'with one warning "notJudgedAtClosing" at the level warning and no '
      'limit, and its hash verifies; a completion is refused and leaves the '
      'run in progress with nothing written (decision D36 (2))', () async {
    trial.expectQuoted(abortAnyMoment);
    final u = await _unit();
    final run = await u.start(CalendarDate(2024, 6, 15));
    await u.fill(run);
    await u.answerTheRest(run);
    final failing = RunCloser(
      database: u.db,
      judge: (_) => throw StateError('an invented fault of the rules'),
    );
    final before = (await u.db.run(run))!;
    await expectLater(failing.complete(run), throwsStateError);
    expect(await u.db.run(run), before);
    expect(await u.db.warningsOf(run), isEmpty);

    await failing.abort(run);
    expect((await u.db.run(run))!.status, RunStatus.aborted);
    final rows = await u.db.warningsOf(run);
    expect(_asNew(rows), [_notJudged(run)]);
    expect(rows.single.cause, 'notJudgedAtClosing');
    expect(rows.single.level, WarningLevel.warning);
    expect(rows.single.limit, const AppliedLimit());
    expect(await u.db.verifyRunHash(run), isNull);
    await u.db.close();
    u.db = await openLocalDatabaseAt(u.dir, u.clock.now);
    expect(_asNew(await u.db.warningsOf(run)), [_notJudged(run)]);
    expect(await u.db.verifyRunHash(run), isNull);
  });

  test('an abort that the database itself fails on still fails: nothing is '
      'written', () async {
    final u = await _unit();
    final run = await u.start(CalendarDate(2024, 6, 15));
    await u.fill(run);
    final before = (await u.db.run(run))!;
    // The closing reads the clock twice; the second reading fails.
    u.clock.failAfter(2);
    await expectLater(u.closer.abort(run), throwsStateError);
    u.clock.failAt = null;
    expect(await u.db.run(run), before);
    expect(await u.db.warningsOf(run), isEmpty);
  });

  test('closing twice records nothing twice: a closed run is refused, '
      'completed or aborted, and keeps its warnings and its hash', () async {
    final u = await _unit();
    final run = await u.start(CalendarDate(2024, 6, 15));
    await u.fill(run);
    await u.answerTheRest(run);
    await u.closer.complete(run);
    final once = await u.db.warningsOf(run);
    final row = (await u.db.run(run))!;
    await expectLater(
      u.closer.complete(run),
      throwsA(isA<ClosedRunException>()),
    );
    await expectLater(
      u.closer.abort(run, reason: 'Invented'),
      throwsA(isA<ClosedRunException>()),
    );
    expect(await u.db.warningsOf(run), once);
    expect(await u.db.run(run), row);
    expect(await u.db.verifyRunHash(run), isNull);
  });

  test('an abort is not stopped by its reason: a reason that cannot be '
      'stored is reported, nothing is written, and the abort without a '
      'reason then records the warnings', () async {
    final u = await _unit();
    final run = await u.start(CalendarDate(2024, 6, 15));
    await u.fill(run);
    final before = (await u.db.run(run))!;
    await expectLater(
      u.closer.abort(run, reason: 'Invented \uD83D'),
      throwsA(
        isA<AbortReasonRefusedException>().having((e) => e.runId, 'runId', run),
      ),
    );
    expect(await u.db.run(run), before);
    expect(await u.db.warningsOf(run), isEmpty);
    await u.closer.abort(run);
    expect((await u.db.run(run))!.status, RunStatus.aborted);
    expect(await u.summaries(run), _expected);
  });

  test('the closing judges the run at its own date, never the clock: a run '
      'dated in the past gets the age warnings of that date', () async {
    // Installed long before the run date: the invented age level LV21 of
    // CT21 (7 months, critical) is reached at the date of the run.
    final u = await _unit(installed: CalendarDate(2020, 1, 1));
    final run = await u.start(CalendarDate(2020, 9, 1));
    await u.value(run, 'R1', 'V1', '45', cell: u.cell1);
    await u.answerTheRest(run);
    await u.closer.complete(run);
    expect(await u.summaries(run), [
      'critical/cellAge/cell-types.LV21 @R1.V1 c1',
    ]);
    // The same cell judged at an earlier date gets nothing.
    final v = await _unit(installed: CalendarDate(2020, 1, 1));
    final early = await v.start(CalendarDate(2020, 2, 1));
    await v.value(early, 'R1', 'V1', '45', cell: v.cell1);
    await v.answerTheRest(early);
    await v.closer.complete(early);
    expect(await v.summaries(early), isEmpty);
  });

  test('warnings already recorded on the run (by the tests of the layer) '
      'stay; the closing adds its own', () async {
    final u = await _unit();
    final run = await u.start(CalendarDate(2024, 6, 15));
    await u.db.saveStepState(run, 'trial.R7', StepState.failed);
    final answer = (await u.db.answersOf(run)).single;
    await u.answerTheRest(run);
    await u.db.recordWarning(
      NewWarning(
        runId: run,
        level: WarningLevel.info,
        cause: 'invented',
        answerId: answer.id,
      ),
    );
    await u.closer.complete(run);
    expect(
      [for (final w in await u.db.warningsOf(run)) w.cause],
      ['invented', 'failedStep'],
    );
    expect(await u.db.verifyRunHash(run), isNull);
  });

  test('runCellOf maps a cell of the database to the cell of the rules: its '
      'identifier, its position, its installation date, and its manufacture '
      'date with or without its day', () async {
    final u = await _unit();
    final types = {for (final t in await u.db.cellTypes()) t.typeKey: t.id};
    final unit = await u.db.addUnit(
      NewUnit(
        modelId: (await u.db.models()).single.id,
        name: 'Invented unit 2',
        cellCount: 2,
      ),
    );
    final withDay = await u.db.addCell(
      NewCell(
        unitId: unit,
        cellTypeId: types['cell-types.CT21']!,
        position: 1,
        installationDate: CalendarDate(2024, 6, 1),
        manufactureDate: ManufactureDate.day(CalendarDate(2024, 5, 10)),
      ),
    );
    final noDay = await u.db.addCell(
      NewCell(
        unitId: unit,
        cellTypeId: types['cell-types.CT22']!,
        position: 2,
        manufactureDate: ManufactureDate.month(2023, 11),
      ),
    );
    final cells = {for (final c in await u.db.cellsOf(unit)) c.id: c};
    expect(
      runCellOf(cells[withDay]!),
      RunCell(
        cellId: withDay,
        position: 1,
        installationDate: CalendarDate(2024, 6, 1),
        manufacture: const MonthDate(2024, 5, 10),
      ),
    );
    expect(
      runCellOf(cells[noDay]!),
      RunCell(
        cellId: noDay,
        position: 2,
        manufacture: const MonthDate(2023, 11),
      ),
    );
  });

  test('no code of the application closes a run or records a warning but '
      'RunCloser: every closing records the warnings of the rules', () {
    final names = RegExp(r'\b(completeRun|abortRun|recordWarning)\b');
    // Only the two files that declare the methods, and the generated code,
    // are left out: a wrapper anywhere else, in lib/data/db too, is a
    // caller.
    const declaring = {
      'lib/data/db/local_database.dart',
      'lib/data/db/drift_local_database.dart',
    };
    for (final f in declaring) {
      expect(names.hasMatch(File(f).readAsStringSync()), isTrue, reason: f);
    }
    final callers = [
      for (final f in Directory('lib').listSync(recursive: true))
        if (f is File &&
            f.path.endsWith('.dart') &&
            !f.path.endsWith('.g.dart') &&
            !declaring.contains(f.path) &&
            names.hasMatch(f.readAsStringSync()))
          f.path,
    ];
    expect(callers, ['lib/data/repositories/run_closer.dart']);
    expect(
      [
        for (final f in Directory('lib/data/db').listSync(recursive: true))
          if (f is File &&
              f.path.endsWith('.dart') &&
              !f.path.endsWith('.g.dart') &&
              !declaring.contains(f.path) &&
              names.hasMatch(f.readAsStringSync()))
            f.path,
      ],
      isEmpty,
      reason: 'a file of lib/data/db that names the closing methods',
    );
    final closer = File('lib/data/repositories/run_closer.dart')
        .readAsStringSync();
    // RunCloser names recordWarning only in its documentation.
    expect(RegExp(r'\.recordWarning\b').hasMatch(closer), isFalse);
  });

  group('the completion rules in the closing (task L of the trip build)', () {
    test('FIELD-30 $field30 FIELD-31 $field31 A run that the completion '
        'rules refuse is not completed: CompletionRefusedException carries '
        'every reason, as the rules give them on the run as the file holds '
        'it; nothing is written (the run, its last change, its answers, '
        'its values), and the warnings are never judged', () async {
      trial.expectQuoted(field30);
      trial.expectQuoted(field31);
      final u = await _unit();
      final run = await u.start(CalendarDate(2024, 6, 15));
      await u.fill(run);
      // R2 passed: its values are asked, and V2 of cell 2 is missing.
      await u.db.saveStepState(run, 'trial.R2', StepState.passed);
      final (check, _) = await completionOf(u.db, run);
      final kinds = {for (final b in check.blockers) b.kind};
      expect(kinds, {
        CompletionBlockerKind.mandatoryStepUnanswered,
        CompletionBlockerKind.requiredValueMissing,
      });
      final before = [
        await u.db.run(run),
        await u.db.answersOf(run),
        await u.db.valuesOf(run),
      ];
      var judged = false;
      final closer = RunCloser(
        database: u.db,
        judge: (input) {
          judged = true;
          return judgeRun(input);
        },
      );
      await expectLater(
        closer.complete(run),
        throwsA(
          isA<CompletionRefusedException>()
              .having((e) => e.runId, 'runId', run)
              .having((e) => e.blockers, 'blockers', check.blockers),
        ),
      );
      expect(judged, isFalse);
      expect([
        await u.db.run(run),
        await u.db.answersOf(run),
        await u.db.valuesOf(run),
      ], before);
      expect(await u.db.warningsOf(run), isEmpty);
    });

    test('FIELD-30 $field30 One required value missing, every step '
        'answered: refused with that value alone; typed, the run is '
        'completed', () async {
      trial.expectQuoted(field30);
      final u = await _unit();
      final run = await u.start(CalendarDate(2024, 6, 15));
      await u.answerTheRest(run);
      // V4 of R4 emptied: a number half typed is its text with no number
      // (decision D61 (b)).
      await u.db.saveValue(run, 'trial.R4', 'trial.V4', text: '8,');
      await expectLater(
        u.closer.complete(run),
        throwsA(
          isA<CompletionRefusedException>().having(
            (e) => e.blockers,
            'blockers',
            [
              const CompletionBlocker(
                kind: CompletionBlockerKind.requiredValueMissing,
                stepKey: 'trial.R4',
                valueKey: 'trial.V4',
              ),
            ],
          ),
        ),
      );
      expect((await u.db.run(run))!.status, RunStatus.inProgress);
      await u.value(run, 'R4', 'V4', '8.15');
      await u.closer.complete(run);
      expect((await u.db.run(run))!.status, RunStatus.completed);
    });

    test('FIELD-31 $field31 FIELD-36 $field36 (part: the record) The '
        'optional step left unanswered is recorded as skipped when the run '
        'is completed, in the transaction that completes it; complete '
        'returns it; the hash, computed after it, matches after the file is '
        'reopened', () async {
      trial.expectQuoted(field31);
      trial.expectQuoted(field36);
      final u = await _unit();
      final run = await u.start(CalendarDate(2024, 6, 15));
      await u.answerTheRest(run);
      // R7 is the optional step of the invented list: left unanswered.
      final optional = trial.Trial().rowById('R7');
      expect(optional.tick, const Known(Tick.optional));
      expect(
        (await u.db.answersOf(run)).where((a) => a.stepKey == optional.id),
        isEmpty,
      );
      expect(await u.closer.complete(run), [optional.id]);
      final recorded = (await u.db.answersOf(run))
          .singleWhere((a) => a.stepKey == optional.id);
      expect(recorded.state, StepState.skipped);
      expect((await u.db.run(run))!.status, RunStatus.completed);
      expect(await u.db.verifyRunHash(run), isNull);
      await u.db.close();
      u.db = await openLocalDatabaseAt(u.dir, u.clock.now);
      expect(
        (await u.db.answersOf(run))
            .singleWhere((a) => a.stepKey == optional.id)
            .state,
        StepState.skipped,
      );
      expect(await u.db.verifyRunHash(run), isNull);
    });

    test('$abortAnyMoment An abort is not stopped by the completion rules: a '
        'run with mandatory steps left unanswered and required values '
        'missing is aborted, with its warnings, and its steps left '
        'unanswered stay unanswered (decision D61 (g))', () async {
      trial.expectQuoted(abortAnyMoment);
      final u = await _unit();
      final run = await u.start(CalendarDate(2024, 6, 15));
      await u.fill(run);
      await u.db.saveStepState(run, 'trial.R2', StepState.notAnswered);
      final (check, _) = await completionOf(u.db, run);
      expect(check.canComplete, isFalse);
      final answersBefore = await u.db.answersOf(run);
      final expected = warningsAtClosing(await u.atClosing(run));
      await u.closer.abort(run);
      expect((await u.db.run(run))!.status, RunStatus.aborted);
      expect(await u.db.answersOf(run), answersBefore);
      expect(
        (await u.db.answersOf(run))
            .singleWhere((a) => a.stepKey == 'trial.R2')
            .state,
        StepState.notAnswered,
      );
      expect(_asNew(await u.db.warningsOf(run)), expected);
      expect(await u.db.verifyRunHash(run), isNull);
    });

    test('all or nothing: a fault of the closing after the skips were '
        'written (the clock, when the run is closed) leaves the optional step '
        'unanswered as it was, with nothing of the closing written', () async {
      final u = await _unit();
      final run = await u.start(CalendarDate(2024, 6, 15));
      await u.answerTheRest(run);
      final before = [
        await u.db.run(run),
        await u.db.answersOf(run),
        await u.db.valuesOf(run),
      ];
      expect(
        (await u.db.answersOf(run)).where((a) => a.stepKey == 'trial.R7'),
        isEmpty,
      );
      // The closing reads the clock twice: when it marks the run, before
      // the skips, and when it closes it, after the skips and the warnings.
      u.clock.failAfter(2);
      await expectLater(u.closer.complete(run), throwsA(anything));
      u.clock.failAt = null;
      expect([
        await u.db.run(run),
        await u.db.answersOf(run),
        await u.db.valuesOf(run),
      ], before);
      expect(await u.db.warningsOf(run), isEmpty);
      expect(await u.closer.complete(run), ['trial.R7']);
    });

    test(
      'completionInputOf gives the rules the input of the judgement, the '
      'number of cells that the run froze and the text of each value',
      () async {
        final u = await _unit();
        final run = await u.start(CalendarDate(2024, 6, 15));
        await u.db.saveValue(run, 'trial.R4', 'trial.V4', text: '8,');
        await u.value(run, 'R5', 'V5', '9');
        final atClosing = await u.atClosing(run);
        final frozen = decodeFrozenRun(atClosing.run);
        final input = completionInputOf(atClosing, frozen);
        expect(input.run, judgementInputOf(atClosing, frozen));
        expect(input.cellCount, atClosing.run.unitCellCount);
        final values = {for (final v in atClosing.values) v.valueKey: v.id};
        expect(input.texts, {values['trial.V4']: '8,'});
      },
    );

    test('a unit whose cell was changed before the run: the removed cell '
        'stays in the unit\'s history, the run asks only the positions of '
        'the cells that it froze, and it completes', () async {
      final u = await _unit();
      final ct21 = (await u.db.cellTypes())
          .singleWhere((t) => t.typeKey == 'cell-types.CT21')
          .id;
      // The cell at position 1 changed on an invented date before the run.
      await u.db.changeCell(
        u.unit,
        1,
        cellTypeId: ct21,
        date: CalendarDate(2024, 6, 10),
      );
      final run = await u.start(CalendarDate(2024, 6, 15));
      final frozen = (await u.db.run(run))!.unitCellCount;
      // The removed cell is still a cell of the unit: more cells than
      // positions.
      expect((await u.db.cellsOf(u.unit)).length, greaterThan(frozen));
      // Every step that the completion asks is passed, with no value typed:
      // the completion then asks every value per cell, at each position.
      final (steps, _) = await completionOf(u.db, run);
      for (final b in steps.blockers) {
        if (b.kind == CompletionBlockerKind.mandatoryStepUnanswered) {
          await u.db.saveStepState(run, b.stepKey, StepState.passed);
        }
      }
      final (before, _) = await completionOf(u.db, run);
      final positions = {for (final b in before.blockers) ?b.position};
      // Each position of the frozen cells, and none beyond.
      expect(positions, {for (var p = 1; p <= frozen; p++) p});
      await u.answerTheRest(run);
      final (after, _) = await completionOf(u.db, run);
      expect(after.blockers, isEmpty);
      expect(await u.closer.complete(run), ['trial.R7']);
      expect((await u.db.run(run))!.status, RunStatus.completed);
      expect(await u.db.verifyRunHash(run), isNull);
    });
  });

  group('the shipped Sidewinder list, closed', () {
    test('FIELD-12 $field12 FIELD-46 $field46 (part: the record) FIELD-36 '
        '$field36 (part: the record) FIELD-59 $field59 A Sidewinder run '
        'whose mandatory steps are passed and required values typed, and '
        'whose optional steps are left unanswered (the pre-breathe, and the '
        'optional steps whose value is required, without it), is completed '
        'through RunCloser; every optional step is recorded as skipped, '
        'the pre-breathe among them; the hash matches; the time of the '
        'whole completion is printed', () async {
      trial.expectQuoted(field12);
      trial.expectQuoted(field46);
      trial.expectQuoted(field36);
      trial.expectQuoted(field59);
      final s = await _sidewinder();
      final run = await s.start();
      final list = decodeFrozenRun((await s.db.run(run))!).list;
      final rows = rowsOfList(list);
      // Before anything is answered, the completion is refused.
      await expectLater(
        s.closer.complete(run),
        throwsA(isA<CompletionRefusedException>()),
      );
      await answerWhatCompletionAsks(
        s.db,
        run,
        numberOf: (step, key, position) => '45',
      );
      final (check, _) = await completionOf(s.db, run);
      final optional = [
        for (final r in rows)
          if (r.tick == const Known(Tick.optional) &&
              rowApplies(r, rowsByIdOf(list), {}) != false)
            r.id,
      ];
      expect(optional, isNotEmpty);
      expect(check.skippedAtCompletion, optional);
      // The pre-breathe, read from the file by its role.
      final preBreathe = [
        for (final r in rows)
          if (r.roles.contains(const Known(StepRole.preBreathe))) r.id,
      ];
      expect(preBreathe, hasLength(1));
      expect(optional, contains(preBreathe.single));
      // The optional steps whose value is required: no value, and skipped.
      final withRequired = [
        for (final r in rows)
          if (r.tick == const Known(Tick.optional) &&
              (r.values?.valueOrNull ?? const <RowValue>[]).any(
                (v) => v.required == const Known(true),
              ))
            r.id,
      ];
      expect(withRequired, isNotEmpty);
      final valuesBefore = await s.db.valuesOf(run);
      expect(
        valuesBefore.where((v) => withRequired.contains(v.stepKey)),
        isEmpty,
      );

      final watch = Stopwatch()..start();
      final skipped = await s.closer.complete(run);
      watch.stop();
      // ignore: avoid_print
      print(
        'closing the shipped Sidewinder list (${rows.length} rows, '
        '${valuesBefore.length} values, ${optional.length} steps recorded '
        'as skipped) on a file database: ${watch.elapsedMilliseconds} ms',
      );
      expect(skipped, optional);
      final states = {
        for (final a in await s.db.answersOf(run)) a.stepKey: a.state,
      };
      for (final key in optional) {
        expect(states[key], StepState.skipped, reason: key);
      }
      expect(states[preBreathe.single], StepState.skipped);
      expect((await s.db.run(run))!.status, RunStatus.completed);
      expect(await s.db.verifyRunHash(run), isNull);
    });

    test('FIELD-30 $field30 On the shipped Sidewinder list, a required '
        'value of a passed optional step left empty refuses the completion '
        'with that value; the step left unanswered, it completes', () async {
      trial.expectQuoted(field30);
      final s = await _sidewinder();
      final run = await s.start();
      final list = decodeFrozenRun((await s.db.run(run))!).list;
      await answerWhatCompletionAsks(
        s.db,
        run,
        numberOf: (step, key, position) => '45',
      );
      final row = rowsOfList(list).firstWhere(
        (r) =>
            r.tick == const Known(Tick.optional) &&
            (r.values?.valueOrNull ?? const <RowValue>[]).any(
              (v) => v.required == const Known(true),
            ),
      );
      final value = row.values!.valueOrNull!.firstWhere(
        (v) => v.required == const Known(true),
      );
      await s.db.saveStepState(run, row.id, StepState.passed);
      await expectLater(
        s.closer.complete(run),
        throwsA(
          isA<CompletionRefusedException>().having(
            (e) => [for (final b in e.blockers) '${b.stepKey} ${b.valueKey}'],
            'blockers',
            ['${row.id} ${value.id}'],
          ),
        ),
      );
      await s.db.saveStepState(run, row.id, StepState.notAnswered);
      final skipped = await s.closer.complete(run);
      expect(skipped, contains(row.id));
      expect(await s.db.verifyRunHash(run), isNull);
    });
  });
}
