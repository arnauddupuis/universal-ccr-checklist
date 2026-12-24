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

// The layer for the trip build (task L; the map of milestone M7, W2 and the
// layer half of W6; the map of M5, C.1): the completion of a run records
// the steps that its caller names as skipped, in the transaction that
// closes it, before the run is read again, judged and hashed, all or
// nothing; the snapshot of a run in one read transaction; the area that a
// field save announces; the light read of the runs of a unit.
//
// TEST FIXTURES, INVENTED: every key, number, date and text here is made
// up (the invented model of test/data/db/support.dart); none is a limit,
// level or text of a real rebreather. The frozen copies are in no format:
// this layer never reads them.
import 'dart:io';

import 'package:drift/drift.dart'
    show ApplyInterceptor, QueryExecutor, QueryInterceptor, TransactionExecutor;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/data/db/app_database.dart'
    show AppDriftDatabase;
import 'package:universal_ccr_checklist/data/db/drift_local_database.dart'
    show DriftLocalDatabase;
import 'package:universal_ccr_checklist/core/dates/calendar_date.dart';
import 'package:universal_ccr_checklist/core/dates/clock_time.dart';
import 'package:universal_ccr_checklist/core/numbers/exact_decimal.dart';
import 'package:universal_ccr_checklist/data/db/local_database.dart';
import 'package:universal_ccr_checklist/data/db/run_reads.dart';

import '../immutability_test.dart' show rawOpen;
import 'support.dart';

const field36 =
    'L86: "An optional step left unanswered when the checklist is completed '
    'is recorded as skipped."';

/// A clock that moves one second at each reading, and throws at the reading
/// [failAt] once it is armed: a fault injected inside a transaction.
class _Clock {
  DateTime _at = DateTime.utc(2026, 1, 2, 3, 4, 5);
  int? failAt;
  int _readings = 0;

  /// The instant of the first reading.
  final DateTime start = DateTime.utc(2026, 1, 2, 3, 4, 6);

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

/// A database of the invented model, with its clock.
class _Bench {
  _Bench(this.dir, this.clock, this.db, this.s);
  final Directory dir;
  final _Clock clock;
  LocalDatabase db;
  final Seeded s;

  /// The run [run], its answers and its warnings, as the file holds them.
  Future<List<Object?>> state(int run) async => [
    await db.run(run),
    await db.answersOf(run),
    await db.warningsOf(run),
  ];

  /// "key state" of each answer of [run].
  Future<List<String>> answers(int run) async => [
    for (final a in await db.answersOf(run)) '${a.stepKey} ${a.state.name}',
  ];
}

Future<_Bench> _bench() async {
  final dir = testFolder();
  final clock = _Clock();
  final db = await openLocalDatabaseAt(dir, clock.now);
  final b = _Bench(dir, clock, db, await seed(db));
  addTearDown(() => b.db.close());
  return b;
}

/// Every statement that the connection runs, with the executor it runs on:
/// a transaction or not.
class _Statements extends QueryInterceptor {
  final List<(String, QueryExecutor)> selects = [];
  final List<String> others = [];
  int transactions = 0;

  @override
  TransactionExecutor beginTransaction(QueryExecutor parent) {
    transactions++;
    return super.beginTransaction(parent);
  }

  @override
  Future<List<Map<String, Object?>>> runSelect(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) {
    selects.add((statement, executor));
    return super.runSelect(executor, statement, args);
  }

  @override
  Future<int> runInsert(QueryExecutor e, String statement, List<Object?> a) {
    others.add(statement);
    return super.runInsert(e, statement, a);
  }

  @override
  Future<int> runUpdate(QueryExecutor e, String statement, List<Object?> a) {
    others.add(statement);
    return super.runUpdate(e, statement, a);
  }

  @override
  Future<int> runDelete(QueryExecutor e, String statement, List<Object?> a) {
    others.add(statement);
    return super.runDelete(e, statement, a);
  }

  void clear() {
    selects.clear();
    others.clear();
    transactions = 0;
  }
}

/// The layer on a database in memory whose statements [statements] sees.
LocalDatabase _watched(_Statements statements) {
  final layer = DriftLocalDatabase(
    AppDriftDatabase(NativeDatabase.memory().interceptWith(statements)),
    now: fixedNow,
  );
  addTearDown(layer.close);
  return layer;
}

/// A warning of [run], invented.
NewWarning _warning(int run, {int? answerId}) => NewWarning(
  runId: run,
  level: WarningLevel.warning,
  cause: 'invented-cause',
  answerId: answerId,
);

/// "key state" of each answer of [run], as the closing read it.
List<String> _states(RunAtClosing run) => [
  for (final a in run.answers) '${a.stepKey} ${a.state.name}',
];

void main() {
  group('completeRun with the steps to record as skipped', () {
    test('FIELD-36 $field36 (part: the record) The steps that the caller '
        'names are recorded as skipped in the transaction that completes '
        'the run: a step with no answer gets one, an answer not answered '
        'is written over; the warnings are judged on the run with its '
        'skips; the hash is computed after them, and matches after the '
        'file is reopened', () async {
      final b = await _bench();
      final run = await startInventedRun(b.db, b.s);
      await b.db.saveStepState(run, 'invented.R1', StepState.passed);
      await b.db.saveStepState(run, 'invented.R2', StepState.notAnswered);
      RunAtClosing? seenBySkips;
      RunAtClosing? seenByWarnings;
      await b.db.completeRun(
        run,
        skipped: (r) {
          seenBySkips = r;
          return ['invented.R2', 'invented.R3'];
        },
        warnings: (r) {
          seenByWarnings = r;
          final r3 = r.answers.singleWhere((a) => a.stepKey == 'invented.R3');
          return [_warning(run, answerId: r3.id)];
        },
      );
      expect(_states(seenBySkips!), [
        'invented.R1 passed',
        'invented.R2 notAnswered',
      ]);
      expect(_states(seenByWarnings!), [
        'invented.R1 passed',
        'invented.R2 skipped',
        'invented.R3 skipped',
      ]);
      expect(seenByWarnings!.run.status, RunStatus.inProgress);
      expect(await b.answers(run), [
        'invented.R1 passed',
        'invented.R2 skipped',
        'invented.R3 skipped',
      ]);
      final closed = (await b.db.run(run))!;
      expect(closed.status, RunStatus.completed);
      expect((await b.db.warningsOf(run)).single.answerId, isNotNull);
      expect(await b.db.verifyRunHash(run), isNull);
      await b.db.close();
      b.db = await openLocalDatabaseAt(b.dir, b.clock.now);
      expect(await b.answers(run), [
        'invented.R1 passed',
        'invented.R2 skipped',
        'invented.R3 skipped',
      ]);
      expect(await b.db.verifyRunHash(run), isNull);
    });

    test('a step that is answered cannot be recorded as skipped (passed, '
        'failed, skipped already), nor one named twice: an ArgumentError '
        'named "skipped", before anything is written; the warnings are not '
        'asked', () async {
      final b = await _bench();
      final run = await startInventedRun(b.db, b.s);
      await b.db.saveStepState(run, 'invented.R1', StepState.passed);
      await b.db.saveStepState(run, 'invented.R2', StepState.failed);
      await b.db.saveStepState(run, 'invented.R3', StepState.skipped);
      final before = await b.state(run);
      for (final keys in [
        ['invented.R4', 'invented.R1'],
        ['invented.R4', 'invented.R2'],
        ['invented.R4', 'invented.R3'],
        ['invented.R4', 'invented.R4'],
      ]) {
        var asked = false;
        await expectLater(
          b.db.completeRun(
            run,
            skipped: (_) => keys,
            warnings: (_) {
              asked = true;
              return const [];
            },
          ),
          throwsA(
            isA<ArgumentError>().having((e) => e.name, 'name', 'skipped'),
          ),
          reason: '$keys',
        );
        expect(asked, isFalse, reason: '$keys');
        expect(await b.state(run), before, reason: '$keys');
      }
    });

    test('a key that cannot be stored (half of a character) is refused '
        'before anything is written', () async {
      final b = await _bench();
      final run = await startInventedRun(b.db, b.s);
      final before = await b.state(run);
      await expectLater(
        b.db.completeRun(run, skipped: (_) => ['invented.R1', 'x\uD800']),
        throwsArgumentError,
      );
      expect(await b.state(run), before);
    });

    test(
      'what the function of the skips throws refuses the completion as '
      'it was thrown, with nothing written; the warnings are not asked',
      () async {
        final b = await _bench();
        final run = await startInventedRun(b.db, b.s);
        await b.db.saveStepState(run, 'invented.R1', StepState.notAnswered);
        final before = await b.state(run);
        final refusal = Exception('an invented refusal');
        var asked = false;
        await expectLater(
          b.db.completeRun(
            run,
            skipped: (_) => throw refusal,
            warnings: (_) {
              asked = true;
              return const [];
            },
          ),
          throwsA(same(refusal)),
        );
        expect(asked, isFalse);
        expect(await b.state(run), before);
      },
    );

    test('all or nothing: a failure after the skips were written (the '
        'warnings throw, a warning that the schema refuses, a warning of '
        'another run, the clock at the closing) leaves the run in progress '
        'exactly as it was, with no step skipped and no warning', () async {
      final b = await _bench();
      final run = await startInventedRun(b.db, b.s);
      await b.db.saveStepState(run, 'invented.R1', StepState.notAnswered);
      final before = await b.state(run);
      List<String> skips(RunAtClosing _) => ['invented.R1', 'invented.R2'];
      final faults = <String, Future<void> Function()>{
        'the warnings throw': () => b.db.completeRun(
          run,
          skipped: skips,
          warnings: (_) => throw StateError('an invented fault'),
        ),
        'a warning that the schema refuses': () => b.db.completeRun(
          run,
          skipped: skips,
          warnings: (_) => [_warning(run, answerId: 999999)],
        ),
        'a warning of another run': () => b.db.completeRun(
          run,
          skipped: skips,
          warnings: (_) => [_warning(run + 1)],
        ),
        'the clock at the closing': () {
          // The closing reads the clock twice: when it marks the run,
          // before the skips, and when it closes it, after them.
          b.clock.failAfter(2);
          return b.db.completeRun(
            run,
            skipped: skips,
            warnings: (_) => [_warning(run)],
          );
        },
      };
      for (final MapEntry(key: what, value: fault) in faults.entries) {
        await expectLater(fault(), throwsA(anything), reason: what);
        b.clock.failAt = null;
        expect(await b.state(run), before, reason: what);
      }
      // The same completion, without a fault, records the skips once.
      await b.db.completeRun(run, skipped: skips, warnings: (_) => const []);
      expect(await b.answers(run), [
        'invented.R1 skipped',
        'invented.R2 skipped',
      ]);
      expect(await b.db.verifyRunHash(run), isNull);
    });

    test(
      'a closed run is refused before the function of the skips is '
      'called; without that function, no step is recorded as skipped',
      () async {
        final b = await _bench();
        final run = await startInventedRun(b.db, b.s);
        await b.db.saveStepState(run, 'invented.R1', StepState.notAnswered);
        await b.db.completeRun(run, warnings: (_) => const []);
        expect(await b.answers(run), ['invented.R1 notAnswered']);
        var asked = false;
        await expectLater(
          b.db.completeRun(
            run,
            skipped: (_) {
              asked = true;
              return const [];
            },
          ),
          throwsA(isA<ClosedRunException>()),
        );
        expect(asked, isFalse);
        await expectLater(
          b.db.completeRun(run + 1, skipped: (_) => const []),
          throwsStateError,
        );
      },
    );

    test('an abort records no step as skipped: a step left unanswered stays '
        'unanswered (decision D61 (g))', () async {
      final b = await _bench();
      final run = await startInventedRun(b.db, b.s);
      await b.db.saveStepState(run, 'invented.R1', StepState.notAnswered);
      await b.db.abortRun(run, reason: null, warnings: (_) => const []);
      expect(await b.answers(run), ['invented.R1 notAnswered']);
      expect((await b.db.run(run))!.status, RunStatus.aborted);
      expect(await b.db.verifyRunHash(run), isNull);
    });
  });

  group('runSnapshot', () {
    test('everything the rules need of a run, as the separate reads give '
        'it: the run with its copies, its answers, its values, the cells of '
        'its unit and those installed at its date; null for no run; it '
        'writes and announces nothing', () async {
      final b = await _bench();
      final run = await startInventedRun(b.db, b.s);
      await b.db.saveStepState(run, 'invented.R1', StepState.passed);
      await b.db.saveValue(
        run,
        'invented.R1',
        'mv-air',
        subject: CellSubject(b.s.cellId),
        number: ExactDecimal.parse('9.10'),
      );
      await b.db.saveValue(
        run,
        'invented.R2',
        'text',
        text: 'Invented text half typed 9,',
      );
      final heard = <DataChange>[];
      final listening = b.db.changes().listen(heard.add);
      addTearDown(listening.cancel);
      final row = (await b.db.run(run))!;
      final snapshot = (await b.db.runSnapshot(run))!;
      await pumpEventQueue();
      expect(heard, isEmpty);
      expect(await b.db.run(run), row, reason: 'nothing written');
      expect(snapshot.run, row);
      expect(
        snapshot.atClosing,
        RunAtClosing(
          run: row,
          answers: await b.db.answersOf(run),
          values: await b.db.valuesOf(run),
          cells: await b.db.cellsOf(b.s.unitId),
        ),
      );
      expect(
        snapshot.cellsAtRunDate,
        await b.db.cellsInstalledAt(b.s.unitId, row.date),
      );
      expect(snapshot.atClosing.values, hasLength(2));
      expect(await b.db.runSnapshot(run + 1), isNull);
      expect(snapshot, (await b.db.runSnapshot(run))!, reason: 'equality');
    });

    test('the cells at the date of the run are those installed then, not '
        'those of today', () async {
      final b = await _bench();
      // The cell at position 1 was installed on 2026-01-01; it is changed
      // on 2026-01-05, after the date of the invented run (2026-01-02).
      final newCell = await b.db.changeCell(
        b.s.unitId,
        1,
        cellTypeId: b.s.cellTypeId,
        date: CalendarDate(2026, 1, 5),
      );
      final run = await startInventedRun(b.db, b.s);
      final snapshot = (await b.db.runSnapshot(run))!;
      expect([for (final c in snapshot.cellsAtRunDate) c.id], [b.s.cellId]);
      expect([
        for (final c in snapshot.atClosing.cells) c.id,
      ], containsAll([b.s.cellId, newCell]));
    });

    test('one read transaction: every statement of the snapshot runs in one '
        'transaction, and none writes', () async {
      final statements = _Statements();
      final db = _watched(statements);
      final s = await seed(db);
      final run = await startInventedRun(db, s);
      await db.saveValue(
        run,
        'invented.R1',
        'mv-air',
        subject: CellSubject(s.cellId),
        number: ExactDecimal.parse('9.10'),
      );
      statements.clear();
      expect(await db.runSnapshot(run), isNotNull);
      expect(statements.transactions, 1);
      expect(statements.others, isEmpty);
      // The run, its answers, its values, the cells of its unit, the cells
      // at its date.
      expect(statements.selects.length, greaterThanOrEqualTo(5));
      final executors = {for (final (_, e) in statements.selects) e};
      expect(executors, hasLength(1));
      expect(executors.single, isA<TransactionExecutor>());
    });

    test('one read transaction: snapshots taken while saves run each see one '
        'state of the file (as many answers as values, and the instant of '
        'the last save that wrote them)', () async {
      final b = await _bench();
      final run = await startInventedRun(b.db, b.s);
      final started = (await b.db.run(run))!.lastChangedAt;
      // Each save writes a new step and its value, and moves the clock by
      // one second.
      final saves = <Future<void>>[];
      final snapshots = <Future<RunSnapshot?>>[];
      for (var i = 1; i <= 40; i++) {
        saves.add(
          b.db.saveValue(
            run,
            'invented.S$i',
            'mv-air',
            number: ExactDecimal.parse('$i'),
          ),
        );
        snapshots.add(b.db.runSnapshot(run));
      }
      await Future.wait(saves);
      for (final s in await Future.wait(snapshots)) {
        final answers = s!.atClosing.answers.length;
        expect(s.atClosing.values, hasLength(answers));
        expect(
          s.run.lastChangedAt.difference(started),
          Duration(seconds: answers),
        );
      }
    });
  });

  group('the area that a write of a run announces', () {
    test(
      'a field saved announces what one run holds (runContent), never '
      'the runs: a keystroke wakes no reader of the lists of runs; the '
      'date announces both; the start, the completion, the abort and the '
      'cancel announce the runs (the plan of the trip build, risk 5)',
      () async {
        final b = await _bench();
        final heard = <DataChange>[];
        final listening = b.db.changes().listen(heard.add);
        addTearDown(listening.cancel);
        Future<Set<DataArea>> areas(Future<Object?> Function() write) async {
          await pumpEventQueue();
          heard.clear();
          await write();
          await pumpEventQueue();
          expect(heard, hasLength(1));
          expect(heard.single.unitId, b.s.unitId);
          return heard.single.areas;
        }

        late final int run;
        expect(
          await areas(() async => run = await startInventedRun(b.db, b.s)),
          {DataArea.runs},
        );
        const content = {DataArea.runContent};
        expect(
          await areas(
            () => b.db.saveValue(
              run,
              'invented.R1',
              'mv-air',
              subject: CellSubject(b.s.cellId),
              number: ExactDecimal.parse('9.1'),
            ),
          ),
          content,
        );
        expect(
          await areas(
            () => b.db.saveStepState(run, 'invented.R1', StepState.passed),
          ),
          content,
        );
        expect(
          await areas(
            () => b.db.saveStepTimer(
              run,
              'invented.R1',
              startedAt: fixedNow(),
              held: const Duration(seconds: 3),
            ),
          ),
          content,
        );
        for (final field in RunTextField.values) {
          expect(
            await areas(() => b.db.saveRunText(run, field, 'Invented')),
            content,
            reason: '$field',
          );
        }
        expect(
          await areas(
            () => b.db.saveRunDateTime(
              run,
              CalendarDate(2026, 1, 3),
              ClockTime(4, 5),
            ),
          ),
          {DataArea.runs, DataArea.runContent},
        );
        expect(
          await areas(
            () => b.db.completeRun(run, skipped: (_) => const ['invented.R2']),
          ),
          {DataArea.runs},
        );
        final aborted = await startInventedRun(b.db, b.s);
        expect(await areas(() => b.db.abortRun(aborted, reason: null)), {
          DataArea.runs,
        });
        final cancelled = await startInventedRun(b.db, b.s);
        expect(await areas(() => b.db.cancelRun(cancelled)), {DataArea.runs});
      },
    );

    test('a hundred keystrokes in a field wake a reader of the runs (the '
        'screen of a unit listens to them) zero times, and a reader of what '
        'the run holds a hundred times', () async {
      final b = await _bench();
      final run = await startInventedRun(b.db, b.s);
      await pumpEventQueue();
      var runs = 0;
      var content = 0;
      final listening = b.db.changes().listen((c) {
        if (c.areas.contains(DataArea.runs)) runs++;
        if (c.areas.contains(DataArea.runContent)) content++;
      });
      addTearDown(listening.cancel);
      for (var i = 0; i < 100; i++) {
        await b.db.saveRunText(run, RunTextField.notes, 'Invented ${'x' * i}');
      }
      await pumpEventQueue();
      expect(runs, 0);
      expect(content, 100);
    });
  });

  group('runSummariesOf, the light read of the history', () {
    test(
      'the runs of one unit, newest first, whatever their status, each '
      'with its date, its time, its list, its outcome and the number of '
      'warnings it recorded at each level; a cancelled run is not there',
      () async {
        final b = await _bench();
        final other = await b.db.addUnit(
          NewUnit(modelId: b.s.modelId, name: 'Invented other', cellCount: 3),
        );
        Future<int> startOn(int unit, CalendarDate date, ClockTime? time) =>
            b.db.startRun(
              NewRun(
                unitId: unit,
                definitionId: b.s.definitionId,
                date: date,
                time: time,
                origin: RunOrigin.app,
                cellTypesJson: inventedCellTypesJson,
                appTextsJson: inventedAppTextsJson,
              ),
            );
        final first = await startOn(b.s.unitId, CalendarDate(2026, 1, 2), null);
        await b.db.completeRun(
          first,
          warnings: (_) => [
            for (final level in [
              WarningLevel.critical,
              WarningLevel.info,
              WarningLevel.critical,
            ])
              NewWarning(runId: first, level: level, cause: 'invented'),
          ],
        );
        final second = await startOn(
          b.s.unitId,
          CalendarDate(2026, 1, 2),
          ClockTime(8, 30),
        );
        await b.db.abortRun(
          second,
          reason: 'Invented',
          warnings: (_) => [
            for (final level in [WarningLevel.warning, WarningLevel.critical])
              NewWarning(runId: second, level: level, cause: 'invented'),
          ],
        );
        final elsewhere = await startOn(other, CalendarDate(2026, 2, 1), null);
        await b.db.completeRun(elsewhere);
        final cancelled = await startOn(
          b.s.unitId,
          CalendarDate(2026, 3, 1),
          null,
        );
        await b.db.cancelRun(cancelled);
        final third = await startOn(b.s.unitId, CalendarDate(2026, 1, 3), null);

        final summaries = await b.db.runSummariesOf(b.s.unitId);
        RunSummary expected(
          int id,
          RunStatus status,
          CalendarDate date,
          ClockTime? time,
          (int, int, int) counts,
        ) => RunSummary(
          id: id,
          unitId: b.s.unitId,
          definitionId: b.s.definitionId,
          definitionKey: 'invented-model.predive',
          status: status,
          date: date,
          time: time,
          origin: RunOrigin.app,
          infoCount: counts.$1,
          warningCount: counts.$2,
          criticalCount: counts.$3,
        );
        expect(summaries, [
          expected(
            third,
            RunStatus.inProgress,
            CalendarDate(2026, 1, 3),
            null,
            (0, 0, 0),
          ),
          expected(
            second,
            RunStatus.aborted,
            CalendarDate(2026, 1, 2),
            ClockTime(8, 30),
            (0, 1, 1),
          ),
          expected(first, RunStatus.completed, CalendarDate(2026, 1, 2), null, (
            1,
            0,
            2,
          )),
        ]);
        expect(summaries.last.countOf(WarningLevel.critical), 2);
        expect(summaries.last.countOf(WarningLevel.info), 1);
        expect(summaries.last.countOf(WarningLevel.warning), 0);
        expect(
          [for (final s in await b.db.runSummariesOf(other)) s.id],
          [elsewhere],
        );
        expect(await b.db.runSummariesOf(other + 1), isEmpty);
      },
    );

    test(
      'no frozen copy is read: no statement of the light read names a '
      'column of a frozen copy, and it runs in one read transaction',
      () async {
        final statements = _Statements();
        final db = _watched(statements);
        final s = await seed(db);
        final run = await startInventedRun(db, s);
        statements.clear();
        expect(
          [for (final r in await db.runSummariesOf(s.unitId)) r.id],
          [run],
        );
        expect(statements.transactions, 1);
        expect(statements.others, isEmpty);
        expect(statements.selects, isNotEmpty);
        for (final (sql, executor) in statements.selects) {
          expect(executor, isA<TransactionExecutor>());
          for (final column in [
            'definition_json',
            'cell_types_json',
            'app_texts_json',
            'unit_hardware_options_json',
            '*',
          ]) {
            expect(sql, isNot(contains(column)), reason: sql);
          }
        }
      },
    );

    test('no frozen copy is read: with bytes that are not UTF-8 in the '
        'three frozen copies of a run, written behind the triggers, the '
        'read that loads them fails and the light read gives the run as '
        'before', () async {
      final b = await _bench();
      final run = await startInventedRun(b.db, b.s);
      final before = await b.db.runSummariesOf(b.s.unitId);
      final tool = rawOpen(b.dir)
        ..execute('PRAGMA foreign_keys = OFF')
        ..execute('PRAGMA ignore_check_constraints = ON');
      for (final r in tool.select(
        "SELECT name FROM sqlite_master WHERE type = 'trigger'",
      )) {
        tool.execute('DROP TRIGGER "${r['name']}"');
      }
      const notUtf8 = "CAST(x'ff' AS TEXT)";
      tool.execute(
        'UPDATE runs SET definition_json = $notUtf8, '
        'cell_types_json = $notUtf8, app_texts_json = $notUtf8 WHERE id = ?',
        [run],
      );
      expect(
        tool.select('SELECT hex(definition_json) AS h FROM runs').single['h'],
        'FF',
      );
      await expectLater(b.db.runsOf(b.s.unitId), throwsA(anything));
      expect(await b.db.runSummariesOf(b.s.unitId), before);
      expect(before.single.id, run);
    });
  });
}
