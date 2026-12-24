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

// "At least" its level in the view of a run and in its record (decision
// D37 (c); docs/step-7/rules.md, 2.4.4): a warning beside an entry not
// judged with `wouldRaise`, about the same thing judged, reads "at least"
// its level, with the question, and the entry is not drawn a second time;
// a recorded row of such a limit reads the same in the record. No shipped
// file has a limit decided in part today, so this runs on the INVENTED
// files "F" and "trial" of docs/step-7/rules.md, section 3, with row R5.7
// of its tables: V3's limit with its level undecided (trial.Q25), V3 = 6.0.
// TEST FIXTURES, INVENTED: every file, number, date and name here.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as raw;
import 'package:universal_ccr_checklist/data/db/local_database.dart' as db;
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/repositories/database_runs_repository.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/data/seeding/seeding.dart';
import 'package:universal_ccr_checklist/data/seeding/shipped_content.dart';

import '../../rules/support/trial.dart' as trial;
import '../db/support.dart' show databaseFile, openIn, testFolder;
import 'support.dart';

/// A run of the list "trial.L1" of the INVENTED files [files], started on a
/// unit of four cells, installed on an INVENTED day before the run, of the
/// type `cell-types.CT21` but at the positions of [types].
class _TrialRun {
  _TrialRun._(this.dir, this.store, this.runs, this.id, this.unit, this.cells);

  final Directory dir;
  final db.LocalDatabase store;
  final DatabaseRunsRepository runs;
  final int id;
  final int unit;
  final List<int> cells;

  static final CalendarDate day = CalendarDate(2024, 6, 15);

  static Future<_TrialRun> open(
    trial.Trial files, {
    Map<int, String> types = const {},
  }) async {
    final dir = testFolder();
    final store = await openIn(dir);
    addTearDown(store.close);
    final content = decodeShippedFiles(trialFiles(files));
    await seedShippedContent(store, content);
    final model = (await store.models()).singleWhere(
      (m) => m.modelKey == 'trial',
    );
    final unit = await store.addUnit(
      db.NewUnit(modelId: model.id, name: 'Invented unit', cellCount: 4),
    );
    final typeIds = {for (final t in await store.cellTypes()) t.typeKey: t.id};
    final cells = [
      for (var p = 1; p <= 4; p++)
        await store.addCell(
          db.NewCell(
            unitId: unit,
            cellTypeId: typeIds[types[p] ?? 'cell-types.CT21']!,
            position: p,
            installationDate: CalendarDate(2024, 6, 1),
          ),
        ),
    ];
    final list = (await store.definitionsOf(model.id))
        .singleWhere((d) => d.definitionKey == 'trial.L1')
        .id;
    final runs = DatabaseRunsRepository(database: store, content: content);
    final started = await runs.start(
      unitId: unit,
      definitionId: list,
      date: day,
      time: ClockTime(8, 0),
    );
    return _TrialRun._(
      dir,
      store,
      runs,
      (started as RunStarted).runId,
      unit,
      cells,
    );
  }

  Future<RunView> view() async => (await runs.run(id) as RunOpened).view;

  /// The slot of V1 (per cell) at row R1, at [position].
  Future<RunValueSlot> v1At(int position) async => (await view()).rows
      .singleWhere((r) => r.key == 'trial.R1')
      .values
      .single
      .slots
      .singleWhere((s) => s.position?.position == position);
}

void main() {
  test('a warning whose level the sheet left open reads "at least" its '
      'level with the question, in the view of the run and in its record, '
      'and the entry not judged is not drawn twice (rules.md, R5.7)', () async {
    final files = trial.Trial()
      ..v3Limits = [
        BoundLimit(
          level: const Undecided('trial.Q25'),
          side: const Known(LimitSide.low),
          numberRaises: const Known(false),
          number: Known(trial.n('6.35')),
          unit: const Known(FormatUnit.volts),
          printed: '(>6.35V)',
          sources: trial.src(SourceKind.printed),
        ),
      ];
    final store = await openIn(testFolder());
    addTearDown(store.close);
    final content = decodeShippedFiles(trialFiles(files));
    await seedShippedContent(store, content);
    final model = (await store.models()).singleWhere(
      (m) => m.modelKey == 'trial',
    );
    final unit = await store.addUnit(
      db.NewUnit(modelId: model.id, name: 'Invented unit', cellCount: 4),
    );
    final type = (await store.cellTypes())
        .singleWhere((t) => t.typeKey == 'cell-types.CT21')
        .id;
    final day = CalendarDate(2024, 6, 15);
    for (var p = 1; p <= 4; p++) {
      await store.addCell(
        db.NewCell(
          unitId: unit,
          cellTypeId: type,
          position: p,
          installationDate: CalendarDate(2024, 6, 1),
        ),
      );
    }
    final list = (await store.definitionsOf(model.id))
        .singleWhere((d) => d.definitionKey == 'trial.L1')
        .id;
    final runs = DatabaseRunsRepository(database: store, content: content);
    final started = await runs.start(
      unitId: unit,
      definitionId: list,
      date: day,
      time: ClockTime(8, 0),
    );
    final id = (started as RunStarted).runId;
    RunValueSlot slot(RunView view) => view.rows
        .singleWhere((r) => r.key == 'trial.R3')
        .values
        .single
        .slots
        .single;
    var view = (await runs.run(id) as RunOpened).view;
    await runs.saveNumber(
      id,
      slot(view).target!,
      number: trial.n('6.0'),
      typedText: null,
      typedIn: const RunUnitOfFile(FormatUnit.volts),
    );
    view = (await runs.run(id) as RunOpened).view;
    final shown = slot(view).judgements;
    expect(shown, hasLength(1));
    final atLeast = shown.single as RunWarningAtLeast;
    expect(atLeast.warning.level, WarningLevel.info);
    expect(atLeast.warning.limit.key, 'trial.V3#limits[0]');
    expect(atLeast.mayBeHigher, [const WaitsFor('trial.Q25')]);
    expect(view.hasCriticalWarning, isFalse);
    for (final row in view.rows) {
      for (final j in row.judgements) {
        expect(
          j,
          isNot(
            isA<RunNotJudged>().having(
              (n) => n.entry.why,
              'why',
              const WaitsFor('trial.Q25'),
            ),
          ),
        );
      }
    }

    expect(await runs.abort(id), const RunAborted(reasonKept: true));
    final record = (await runs.record(id) as RecordOpened).record;
    expect(slot(record.view).judgements, [atLeast]);
  });

  test('"at least" pairs an entry with the warning of the SAME key first: '
      'with GR13 undecided and V1 = 0 about a solid state sensor, only the '
      'warning of GR13 reads "at least", never the warning of the limit of '
      'V1 at the same place (rules.md, R4.31; review of task R, judgement, '
      'fault F1)', () async {
    final files = trial.Trial()
      ..ruleValue('GR13', const Undecided('cell-types.Q77'));
    final t = await _TrialRun.open(files, types: {2: 'cell-types.CT22'});
    await t.runs.saveNumber(
      t.id,
      (await t.v1At(2)).target!,
      number: trial.n('0'),
      typedText: null,
      typedIn: const RunUnitOfFile(FormatUnit.millivolts),
    );
    final judgements = (await t.v1At(2)).judgements;
    final atLeast = judgements.whereType<RunWarningAtLeast>().single;
    expect(atLeast.warning.cause, WarningCause.solidStateReadsZero);
    expect(atLeast.warning.limit.key, 'cell-types.GR13');
    expect(atLeast.mayBeHigher, [const WaitsFor('cell-types.Q77')]);
    expect(
      [
        for (final j in judgements.whereType<RunWarningAt>())
          if (j.warning.cause == WarningCause.valueLimit) j.warning.limit.key,
      ],
      ['trial.V1#limits[0]'],
      reason: 'the warning of the limit of V1 reads at its level',
    );
  });

  test('an entry not judged that would NOT raise is drawn as "not judged" '
      'and makes no warning "at least": V1 = 0 about a cell whose type the '
      'frozen cell types do not hold gives the warning of the limit of V1 at '
      'its level, beside the entry not judged (the shape of rules.md, R4.30 '
      'and R4.27, wouldRaise false; review of task R, judgement, fault '
      'F22)', () async {
    // R4.27 itself cannot be reached on a database: the layer takes no
    // value about a cell whose type has a kind not decided. A type that the
    // installed files no longer ship (retired, kept for its cells) and that
    // the run's frozen copy therefore does not hold gives the same shape.
    final before = trial.Trial()..kinds['cell-types.CT23'] = CellKind.galvanic;
    final dir = testFolder();
    final store = await openIn(dir);
    addTearDown(store.close);
    await seedShippedContent(store, decodeShippedFiles(trialFiles(before)));
    final model = (await store.models()).singleWhere(
      (m) => m.modelKey == 'trial',
    );
    final unit = await store.addUnit(
      db.NewUnit(modelId: model.id, name: 'Invented unit', cellCount: 4),
    );
    final typeIds = {for (final t in await store.cellTypes()) t.typeKey: t.id};
    final cells = [
      for (var p = 1; p <= 4; p++)
        await store.addCell(
          db.NewCell(
            unitId: unit,
            cellTypeId:
                typeIds[p == 2 ? 'cell-types.CT23' : 'cell-types.CT21']!,
            position: p,
            installationDate: CalendarDate(2024, 6, 1),
          ),
        ),
    ];
    final content = decodeShippedFiles(trialFiles(trial.Trial()));
    await seedShippedContent(store, content);
    final list = (await store.definitionsOf(model.id))
        .singleWhere((d) => d.definitionKey == 'trial.L1')
        .id;
    final runs = DatabaseRunsRepository(database: store, content: content);
    final id = (await runs.start(
      unitId: unit,
      definitionId: list,
      date: _TrialRun.day,
      time: ClockTime(8, 0),
    ) as RunStarted).runId;
    Future<RunValueSlot> v1At(int position) async =>
        (await runs.run(id) as RunOpened).view.rows
            .singleWhere((r) => r.key == 'trial.R1')
            .values
            .single
            .slots
            .singleWhere((s) => s.position?.position == position);
    expect((await v1At(2)).position, RunCellAtPosition(2, cellId: cells[1]));
    await runs.saveNumber(
      id,
      (await v1At(2)).target!,
      number: trial.n('0'),
      typedText: null,
      typedIn: const RunUnitOfFile(FormatUnit.millivolts),
    );
    final judgements = (await v1At(2)).judgements;
    final notJudged = judgements.whereType<RunNotJudged>().toList();
    expect(notJudged, isNotEmpty);
    expect(notJudged.every((n) => !n.entry.wouldRaise), isTrue);
    expect(judgements.whereType<RunWarningAtLeast>(), isEmpty);
    expect(
      [
        for (final j in judgements.whereType<RunWarningAt>())
          if (j.warning.cause == WarningCause.valueLimit) j.warning.limit.key,
      ],
      ['trial.V1#limits[0]'],
    );
  });

  test('a position with two cells at the date of the run (written behind '
      'the layer, which refuses it) gives a value per cell no target: which '
      'cell was read is never guessed (review of task R, judgement, fault '
      'F23)', () async {
    final t = await _TrialRun.open(trial.Trial());
    final type = (await t.store.cell(t.cells.first))!.cellTypeId;
    final tool = raw.sqlite3.open(databaseFile(t.dir).path);
    addTearDown(tool.close);
    // INVENTED day: removed after the day of the run, with no installation
    // date: installed at that date too.
    tool.execute(
      'INSERT INTO cells (unit_id, cell_type_id, position, removal_date) '
      'VALUES (?, ?, 1, ?)',
      [t.unit, type, '2024-07-15'],
    );
    final slot = await t.v1At(1);
    expect(slot.position, isA<RunCellsAtPosition>());
    expect(slot.target, isNull);
    expect((await t.v1At(2)).target, isNotNull);
  });
}
