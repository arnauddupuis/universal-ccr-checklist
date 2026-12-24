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

// The kind of the cell of each position in the line of the age of a run
// (decision D101 (a), round K13b): `RunEntryCellAge.kind` is read where the
// judgement of the age is read, from the run's FROZEN cell types and the
// cell that the run gives the position at its date, never from the cell
// types or the cells of today; in a record it is null, like the judgement.
// The run screen hands it to the widget of the cell ages, so that a
// checklist in progress says the same words as the home screen
// (REQUIREMENTS.md line 179: "The warning is shown on the home screen,
// during the checklist and as a notification.").
//
// TEST FIXTURES, INVENTED: the files "F" and "trial" of
// docs/step-7/rules.md, section 3 (test/rules/support/trial.dart), with one
// more cell type whose kind the sheet leaves open (its question invented)
// and one more row whose value is the age of each cell; the unit, its cells
// and their dates; the days of the runs. The second test runs on the
// SHIPPED files (runs_repository_support.dart), its days invented.
import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/data/db/local_database.dart' as db;
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/repositories/database_runs_repository.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/data/seeding/frozen_copies.dart';
import 'package:universal_ccr_checklist/data/seeding/seeding.dart';
import 'package:universal_ccr_checklist/data/seeding/shipped_content.dart';

import '../../rules/support/trial.dart' as trial;
import '../db/support.dart' show openIn, testFolder;
import 'runs_repository_support.dart'
    show RunsFixture, expectQuoted, r10, runDay, v5, valueOf;
import 'support.dart';

/// CHK-19, REQUIREMENTS.md line 179.
const chk19 =
    'The warning is shown on the home screen, during the checklist and as a '
    'notification.';

/// TEST FIXTURE, INVENTED: a third cell type of the file "F", whose kind
/// its sheet leaves open, and its question.
const _openType = 'cell-types.CT23';
const _openQuestion = 'cell-types.Q91';

/// TEST FIXTURE, INVENTED: the row and the value of the age of each cell.
const _ageRow = 'trial.R30';
const _ageValue = 'trial.V30';

/// TEST FIXTURE, INVENTED: a second question, of a cell type that the
/// content of "today" leaves open where the frozen file had decided it.
const _otherQuestion = 'cell-types.Q92';

/// The files "F" and "trial" with the row of the age of each cell, and the
/// cell types whose kind is left open in [open] (TEST FIXTURES, INVENTED).
trial.Trial _withAgeRow(Map<String, String> open) => trial.Trial()
  ..kinds[_openType] = CellKind.galvanic
  ..openKinds.addAll(open)
  ..extraRows = [
    trial.Trial.row(
      'R30',
      values: [
        trial.Trial.value(
          'V30',
          ValueType.cellAgeFromInstallation,
          const Known(FormatUnit.months),
          perCell: true,
          required: false,
        ),
      ],
    ),
  ];

/// The slot of the age at [position] in [view].
RunValueSlot _ageAt(RunView view, int position) => view.rows
    .singleWhere((r) => r.key == _ageRow)
    .values
    .singleWhere((v) => v.valueKey == _ageValue)
    .slots
    .singleWhere((s) => s.position?.position == position);

/// The day [day] moved by [days].
CalendarDate _shift(CalendarDate day, int days) => CalendarDate.fromDateTime(
  DateTime.utc(day.year, day.month, day.day).add(Duration(days: days)),
);

void main() {
  test('CHK-19 "$chk19" (the checklist part, decision D101 (a)): in a run in '
      'progress the line of the age of each cell carries the kind of its '
      'cell type as the FROZEN cell types of the run give it: a galvanic '
      'cell, a solid state sensor, a cell whose kind the file leaves open; in '
      'a record the kind is null, like the judgement; a position with no cell '
      '(a record whose cell was corrected after the run: a run in progress '
      'always holds one cell per position, decision D61 (a)) carries no line '
      'of age', () async {
    expectQuoted(chk19);
    final files = trial.Trial()
      ..kinds[_openType] = CellKind.galvanic
      ..openKinds[_openType] = _openQuestion
      ..extraRows = [
        trial.Trial.row(
          'R30',
          values: [
            trial.Trial.value(
              'V30',
              ValueType.cellAgeFromInstallation,
              const Known(FormatUnit.months),
              perCell: true,
              required: false,
            ),
          ],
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
    final typeIds = {for (final t in await store.cellTypes()) t.typeKey: t.id};
    // Positions 1 to 4 (the four cells of the model "trial"): a galvanic
    // cell, a solid state sensor, a cell of the type left open, a galvanic
    // cell.
    final types = {
      1: 'cell-types.CT21',
      2: 'cell-types.CT22',
      3: _openType,
      4: 'cell-types.CT21',
    };
    final cells = <int, int>{};
    for (final MapEntry(key: p, value: type) in types.entries) {
      cells[p] = await store.addCell(
        db.NewCell(
          unitId: unit,
          cellTypeId: typeIds[type]!,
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
      date: CalendarDate(2024, 6, 15),
      time: ClockTime(8, 0),
    );
    final id = (started as RunStarted).runId;
    final frozen = decodeFrozenRun((await store.run(id))!).cellTypes;
    Decided<CellKind> frozenKind(String type) =>
        frozen.cellTypes.singleWhere((t) => t.id == type).kind;
    // The frozen file gives the three kinds this test is about.
    expect(frozenKind('cell-types.CT21'), const Known(CellKind.galvanic));
    expect(frozenKind('cell-types.CT22'), const Known(CellKind.solidState));
    expect(frozenKind(_openType), const Undecided<CellKind>(_openQuestion));

    final view = (await runs.run(id) as RunOpened).view;
    for (final MapEntry(key: p, value: type) in types.entries) {
      final entry = _ageAt(view, p).entry as RunEntryCellAge;
      expect(entry.kind, frozenKind(type), reason: 'position $p, $type');
      expect(entry.judged, isNotNull, reason: 'position $p');
    }
    // In a record: no fresh judgement, and no kind.
    expect(await runs.abort(id), const RunAborted(reasonKept: true));
    final record = (await runs.record(id) as RecordOpened).record;
    for (final p in types.keys) {
      final entry = _ageAt(record.view, p).entry as RunEntryCellAge;
      expect(entry.judged, isNull, reason: 'record, position $p');
      expect(entry.kind, isNull, reason: 'record, position $p');
    }

    // INVENTED: the installation date of the cell of position 3 corrected,
    // after the closing, to a day after the run: the record then holds no
    // cell at that position (no value of the run is about it), and no line
    // of age.
    await store.correctCell(
      cells[3]!,
      cellTypeId: typeIds[_openType]!,
      position: 3,
      manufactureDate: null,
      installationDate: CalendarDate(2024, 7, 1),
    );
    final corrected = (await runs.record(id) as RecordOpened).record;
    expect(_ageAt(corrected.view, 3).position, const RunNoCellAtPosition(3));
    expect(_ageAt(corrected.view, 3).entry, const RunEntryEmpty());
  });

  test('CHK-19 "$chk19" (decision D101 (a)): a run dated before the cell of '
      'position 1 was changed to a cell of another kind keeps the cell of '
      'its date, and the kind of THAT cell, never the kind of the cell '
      'installed there today', () async {
    expectQuoted(chk19);
    final fx = await RunsFixture.open();
    final solidState = fx.content.cellTypes.cellTypes
        .firstWhere((t) => t.kind.valueOrNull == CellKind.solidState)
        .id;
    // INVENTED: the cell of position 1 changed to a solid state sensor a
    // week before the run day; the run is dated the day before the change.
    // (A change while a run is in progress on the unit is refused, decision
    // D40 (f): the run dated before the change is how a run's position
    // holds a cell that is no longer the cell of today.)
    final changed = _shift(runDay, -7);
    final fresh = await fx.store.changeCell(
      fx.unitId,
      1,
      cellTypeId: fx.typeIds[solidState]!,
      date: changed,
    );
    final id = await fx.start(day: _shift(changed, -1));
    final frozen = decodeFrozenRun((await fx.store.run(id))!).cellTypes;
    // Today position 1 holds the solid state sensor; at the date of the
    // run, the galvanic cell entered by the fixture.
    final today = (await fx.store.cell(fresh))!;
    expect(today.position, 1);
    expect(today.removalDate, isNull);
    final view = await fx.view(id);
    final slot = valueOf(view, r10, v5).slots.first;
    expect(slot.position, RunCellAtPosition(1, cellId: fx.cells.first));
    final entry = slot.entry as RunEntryCellAge;
    expect(
      entry.kind,
      frozen.cellTypes.singleWhere((t) => t.id == fx.galvanic).kind,
    );
    expect(entry.kind, const Known(CellKind.galvanic));
    expect(
      frozen.cellTypes.singleWhere((t) => t.id == solidState).kind,
      isNot(entry.kind),
      reason: 'the cell of today is of another kind',
    );
    await fx.runs.cancel(id);
  });

  test(
    'CHK-19 "$chk19" (decision D101 (a); the review of K13b, "Should be '
    'corrected" 1): the content of TODAY gives two cell types another kind '
    'than the cell types FROZEN in the run (one left open in the frozen '
    'file and decided today, one decided in the frozen file and left open '
    'today): the line of the age of each cell carries the FROZEN kind',
    () async {
      expectQuoted(chk19);
      final store = await openIn(testFolder());
      addTearDown(store.close);
      // The content of the start of the run: CT23 left open, CT21 galvanic.
      final before = decodeShippedFiles(
        trialFiles(_withAgeRow({_openType: _openQuestion})),
      );
      await seedShippedContent(store, before);
      final model = (await store.models()).singleWhere(
        (m) => m.modelKey == 'trial',
      );
      final unit = await store.addUnit(
        db.NewUnit(modelId: model.id, name: 'Invented unit', cellCount: 4),
      );
      final typeIds = {
        for (final t in await store.cellTypes()) t.typeKey: t.id,
      };
      final types = {
        1: 'cell-types.CT21',
        2: 'cell-types.CT22',
        3: _openType,
        4: 'cell-types.CT21',
      };
      for (final MapEntry(key: p, value: type) in types.entries) {
        await store.addCell(
          db.NewCell(
            unitId: unit,
            cellTypeId: typeIds[type]!,
            position: p,
            installationDate: CalendarDate(2024, 6, 1),
          ),
        );
      }
      final list = (await store.definitionsOf(model.id))
          .singleWhere((d) => d.definitionKey == 'trial.L1')
          .id;
      final started =
          await DatabaseRunsRepository(database: store, content: before).start(
            unitId: unit,
            definitionId: list,
            date: CalendarDate(2024, 6, 15),
            time: ClockTime(8, 0),
          );
      final id = (started as RunStarted).runId;

      // A later installation of the application: its content, seeded through
      // the real seeding, decides CT23 (galvanic) and leaves CT21 open. The
      // repository of that start is built on it.
      final today = decodeShippedFiles(
        trialFiles(_withAgeRow({'cell-types.CT21': _otherQuestion})),
      );
      await seedShippedContent(store, today);
      Decided<CellKind> kindIn(CellTypesFile file, String type) =>
          file.cellTypes.singleWhere((t) => t.id == type).kind;
      final frozen = decodeFrozenRun((await store.run(id))!).cellTypes;
      // The state this test is about: the frozen file and today's differ.
      expect(
        kindIn(frozen, _openType),
        const Undecided<CellKind>(_openQuestion),
      );
      expect(
        kindIn(today.cellTypes, _openType),
        const Known(CellKind.galvanic),
      );
      expect(kindIn(frozen, 'cell-types.CT21'), const Known(CellKind.galvanic));
      expect(
        kindIn(today.cellTypes, 'cell-types.CT21'),
        const Undecided<CellKind>(_otherQuestion),
      );

      final runs = DatabaseRunsRepository(database: store, content: today);
      final view = (await runs.run(id) as RunOpened).view;
      final expected = <int, Decided<CellKind>>{
        1: const Known(CellKind.galvanic),
        2: const Known(CellKind.solidState),
        3: const Undecided<CellKind>(_openQuestion),
        4: const Known(CellKind.galvanic),
      };
      for (final MapEntry(key: p, value: kind) in expected.entries) {
        final entry = _ageAt(view, p).entry as RunEntryCellAge;
        expect(entry.kind, kind, reason: 'position $p, ${types[p]}');
        expect(entry.kind, kindIn(frozen, types[p]!), reason: 'position $p');
      }
      await runs.cancel(id);
    },
  );
}
