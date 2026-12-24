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

// What a run freezes: the copies it keeps of the rows it points to, so that
// a past record does not change when they do (docs/step-7/database.md,
// "What a closed run freezes").
//
// The plan, "Technical choices", Immutability: "A later edit of a checklist
// or of a cell-type level must not change what a past record shows."
// REQUIREMENTS.md:
// FIELD-08 "Optional or configuration-dependent items: some items only
// apply when the unit is equipped with specific hardware [...] We need to be
// able to represent them." A past run keeps the hardware of its unit.
// FIELD-02 "For example `O2Cell` can be a type, and that type requires a
// cell ID. This is what lets the application know what a value means (which
// cell, which battery) for the statistics." A value keeps the position and
// the type its cell had.
// The number of cells of a unit is chosen when the unit is created
// (REQUIREMENTS.md, "O2 cells": "The user chooses 3 or 4 cells when creating
// the unit, and with 4 the checklist shows a fourth millivolt blank"): a
// past run keeps the number of its unit.
//
// Every value is an invented TEST FIXTURE (support.dart).
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as raw;
import 'package:universal_ccr_checklist/core/dates/calendar_date.dart';
import 'package:universal_ccr_checklist/core/numbers/exact_decimal.dart';
import 'package:universal_ccr_checklist/data/db/local_database.dart';

import 'support.dart';
import 'what_a_run_points_to_test.dart' show expectRefusedBy;

const _copies = 'run without the copies of its definition and of its unit';
const _cellCopy = 'value without the position and the type of its cell';

void main() {
  test('FIELD-08 a run keeps the number of cells and the hardware options '
      'its unit had when it started, and the origin of its checklist; the '
      'closed run still matches its hash once the unit changed', () async {
    final dir = testFolder();
    var db = await openIn(dir);
    final s = await seed(db);
    final first = await startInventedRun(db, s);
    await db.completeRun(first);
    await db.close();

    // The unit changes: a fourth cell (its model allows 3 or 4), no option.
    final tool = raw.sqlite3.open(databaseFile(dir).path);
    tool
      ..execute('UPDATE units SET cell_count = 4 WHERE id = ?', [s.unitId])
      ..execute('DELETE FROM unit_hardware_options WHERE unit_id = ?', [
        s.unitId,
      ])
      ..close();

    db = await openIn(dir);
    final kept = (await db.run(first))!;
    expect(kept.unitCellCount, 3);
    expect(kept.unitHardwareOptions, {'invented-option'});
    expect(kept.definitionOrigin, Origin.shipped);
    expect(await db.verifyRunHash(first), isNull);

    final second = await startInventedRun(db, s);
    final now = (await db.run(second))!;
    expect(now.unitCellCount, 4);
    expect(now.unitHardwareOptions, isEmpty);
    await db.close();
  });

  test('the hardware options are copied sorted, each once', () async {
    final db = await openIn(testFolder());
    final modelId = await db.addModel(
      NewModel(
        modelKey: 'invented-m',
        name: 'Invented',
        origin: Origin.created,
        cellCounts: {3},
        hardwareOptions: {'invented-c', 'invented-a', 'invented-b'},
      ),
    );
    final unitId = await db.addUnit(
      NewUnit(
        modelId: modelId,
        name: 'u',
        cellCount: 3,
        hardwareOptions: {'invented-c', 'invented-a', 'invented-b'},
      ),
    );
    final definitionId = await db.addDefinition(
      NewDefinition(
        modelId: modelId,
        definitionKey: 'invented-m.d',
        version: '1',
        kind: DefinitionKind.checklist,
        origin: Origin.created,
        bodyJson: inventedDefinitionJson,
      ),
    );
    final runId = await db.startRun(
      NewRun(
        unitId: unitId,
        definitionId: definitionId,
        date: CalendarDate(2026, 1, 2),
        origin: RunOrigin.app,
        cellTypesJson: inventedCellTypesJson,
        appTextsJson: inventedAppTextsJson,
      ),
    );
    final run = (await db.run(runId))!;
    expect(run.unitHardwareOptions, {'invented-a', 'invented-b', 'invented-c'});
    expect(run.definitionOrigin, Origin.created);
    await db.close();
  });

  test('a recorded warning says through its run that its checklist was '
      'created or imported', () async {
    final dir = testFolder();
    final db = await openIn(dir);
    final s = await seed(db);
    for (final origin in [Origin.created, Origin.imported]) {
      final definitionId = await db.addDefinition(
        NewDefinition(
          modelId: s.modelId,
          definitionKey: 'invented-model.${origin.name}',
          version: '1',
          kind: DefinitionKind.checklist,
          origin: origin,
          bodyJson: inventedDefinitionJson,
        ),
      );
      final runId = await db.startRun(
        NewRun(
          unitId: s.unitId,
          definitionId: definitionId,
          date: CalendarDate(2026, 1, 2),
          origin: RunOrigin.app,
          cellTypesJson: inventedCellTypesJson,
          appTextsJson: inventedAppTextsJson,
        ),
      );
      await db.recordWarning(
        NewWarning(
          runId: runId,
          level: WarningLevel.warning,
          cause: 'invented-cause',
          limit: const AppliedLimit(limitKey: 'invented-limit'),
        ),
      );
      await db.abortRun(runId, reason: null);
      final warning = (await db.warningsOf(runId)).single;
      expect((await db.run(warning.runId))!.definitionOrigin, origin);
    }
    await db.close();
    // The query of database.md, with any SQLite tool.
    final tool = raw.sqlite3.open(databaseFile(dir).path);
    addTearDown(tool.close);
    expect(
      tool
          .select(
            'SELECT w.*, r.definition_origin, r.altered '
            'FROM recorded_warnings w JOIN runs r ON r.id = w.run_id '
            'ORDER BY w.id',
          )
          .map((r) => r['definition_origin'])
          .toList(),
      ['created', 'imported'],
    );
  });

  test('FIELD-02 a value keeps the position and the type its cell had when '
      'it was written; a correction of the cell changes neither a closed '
      'record nor its hash, and a value written again takes the cell as it '
      'is', () async {
    final dir = testFolder();
    var db = await openIn(dir);
    final s = await seed(db);
    final otherType = await db.addCellType(
      typeKey: 'invented-type-2',
      technology: CellTechnology.solidState,
      levels: const [],
    );
    final closed = await startInventedRun(db, s);
    await db.saveValue(
      closed,
      'invented.R1',
      'mv-air',
      subject: CellSubject(s.cellId),
      number: ExactDecimal.parse('9.50'),
    );
    await db.completeRun(closed);
    final open = await startInventedRun(db, s);
    await db.saveValue(
      open,
      'invented.R1',
      'mv-air',
      subject: CellSubject(s.cellId),
      number: ExactDecimal.parse('9.10'),
    );
    await db.close();

    const before = CellAtWriting(
      position: 1,
      typeKey: 'invented-type',
      technology: CellTechnology.galvanic,
    );
    // The cell is corrected (milestone M4): another position, another type.
    final tool = raw.sqlite3.open(databaseFile(dir).path);
    tool
      ..execute(
        'UPDATE cells SET position = 2, cell_type_id = ? WHERE id = ?',
        [otherType, s.cellId],
      )
      ..close();

    db = await openIn(dir);
    expect((await db.valuesOf(closed)).single.cellAtWriting, before);
    expect((await db.valuesOf(open)).single.cellAtWriting, before);
    expect(await db.verifyRunHash(closed), isNull);
    // Written again in the run in progress: the cell as it is now.
    await db.saveValue(
      open,
      'invented.R1',
      'mv-air',
      subject: CellSubject(s.cellId),
      number: ExactDecimal.parse('9.20'),
    );
    expect(
      (await db.valuesOf(open)).single.cellAtWriting,
      const CellAtWriting(
        position: 2,
        typeKey: 'invented-type-2',
        technology: CellTechnology.solidState,
      ),
    );
    // A value about a battery or about nothing keeps no cell.
    await db.saveValue(
      open,
      'invented.R2',
      'voltage',
      subject: const BatterySubject('invented battery'),
      number: ExactDecimal.parse('3.4'),
    );
    await db.saveValue(open, 'invented.R3', 'note', text: 'invented');
    final others = (await db.valuesOf(open))
        .where((v) => v.stepKey != 'invented.R1');
    expect(others.map((v) => v.cellAtWriting), [null, null]);
    // A cell that does not exist is still the foreign key's.
    await expectLater(
      db.saveValue(
        open,
        'invented.R1',
        'mv-o2',
        subject: const CellSubject(999),
        number: ExactDecimal.parse('1'),
      ),
      throwsA(
        isA<ConstraintViolationException>().having(
          (e) => e.kind,
          'kind',
          ConstraintKind.foreignKey,
        ),
      ),
    );
    await db.close();
  });

  group('the copies on any connection', () {
    late raw.Database db;
    late Seeded s;
    late int open;
    late int answer;

    setUp(() async {
      final dir = testFolder();
      final layer = await openIn(dir);
      s = await seed(layer);
      open = await startInventedRun(layer, s);
      await layer.saveStepState(open, 'invented.R1', StepState.passed);
      answer = (await layer.answersOf(open)).single.id;
      await layer.close();
      db = raw.sqlite3.open(databaseFile(dir).path)
        ..execute('PRAGMA foreign_keys = OFF');
      addTearDown(db.close);
    });

    test('a run is refused with a copy that is not that of its definition '
        'and of its unit', () {
      // The run in progress is cancelled, rows first: a new run never takes
      // over the rows of another.
      db
        ..execute('DELETE FROM answers WHERE run_id = $open')
        ..execute('DELETE FROM runs WHERE id = $open');
      // Every copy right, but the one given.
      String insert({
        String body = "'$inventedDefinitionJson'",
        String key = "'invented-model.predive'",
        String origin = "'shipped'",
        String count = '3',
        String options = '\'["invented-option"]\'',
      }) =>
          'INSERT INTO runs (unit_id, definition_id, definition_key, status, '
          'run_date, origin, definition_json, cell_types_json, '
          'app_texts_json, altered, definition_origin, unit_cell_count, '
          'unit_hardware_options_json, started_at, last_changed_at) VALUES '
          "(${s.unitId}, ${s.definitionId}, $key, 'in_progress', "
          "'2026-01-02', 'app', $body, '[]', '[]', 0, $origin, $count, "
          '$options, 0, 0)';
      for (final wrong in [
        // The body of the definition, exactly: not another body, not the
        // same JSON written otherwise.
        insert(body: "'{}'"),
        insert(body: '\'{"invented":"fixture"}\''),
        // The key of its list in that body.
        insert(key: "'invented-model.other'"),
        insert(origin: "'imported'"),
        insert(count: '4'),
        insert(options: "'[]'"),
        insert(options: '\'["invented-option", "invented-other"]\''),
        insert(options: '\'["invented-other"]\''),
        insert(options: '\'["invented-option", "invented-option"]\''),
        insert(options: "'[1]'"),
      ]) {
        expectRefusedBy(db, wrong, _copies);
      }
      db.execute(insert());
      final run = db.lastInsertRowId;
      for (final change in [
        "definition_json = '{}'",
        "definition_key = 'invented-model.other'",
        "app_texts_json = '{}'",
        "definition_origin = 'created'",
        'unit_cell_count = 4',
        "unit_hardware_options_json = '[]'",
      ]) {
        expectRefusedBy(
          db,
          'UPDATE runs SET $change WHERE id = $run',
          'run keeps its unit',
        );
      }
    });

    test('a value about a cell is refused without the position and the type '
        'of that cell as they are', () {
      String insert(String position, String key, String kind) =>
          'INSERT INTO answer_values (run_id, answer_id, value_key, cell_id, '
          'cell_position, cell_type_key, cell_technology) VALUES ($open, '
          "$answer, 'v', ${s.cellId}, $position, $key, $kind)";
      for (final wrong in [
        insert('NULL', 'NULL', 'NULL'),
        insert('2', "'invented-type'", "'galvanic'"),
        insert('1', "'invented-other'", "'galvanic'"),
        insert('1', "'invented-type'", "'solidState'"),
      ]) {
        expectRefusedBy(db, wrong, _cellCopy);
      }
      db.execute(insert('1', "'invented-type'", "'galvanic'"));
      final value = db.lastInsertRowId;
      for (final change in [
        'cell_position = 2',
        "cell_type_key = 'invented-other'",
        "cell_technology = 'solidState'",
      ]) {
        expectRefusedBy(
          db,
          'UPDATE answer_values SET $change WHERE id = $value',
          _cellCopy,
        );
      }
      // A value about no cell keeps no copy of one.
      expect(
        () => db.execute(
          'INSERT INTO answer_values (run_id, answer_id, value_key, '
          "cell_position, cell_type_key, cell_technology) VALUES ($open, "
          "$answer, 'w', 1, 'invented-type', 'galvanic')",
        ),
        throwsA(
          isA<raw.SqliteException>().having(
            (e) => e.extendedResultCode,
            'code',
            275,
          ),
        ),
      );
    });

    test('a hash is present exactly on a completed or an aborted run, with '
        'its form, and is 64 lowercase hexadecimal digits', () {
      final hash = 'a' * 64;
      for (final (change, code) in [
        ("content_hash = '$hash', content_hash_form = 1", 275),
        ("status = 'completed', content_hash = '$hash'", 275),
        ("status = 'completed', content_hash_form = 1", 275),
        (
          "status = 'completed', content_hash = 'h', content_hash_form = 1",
          275,
        ),
        (
          "status = 'completed', content_hash = '${'A' * 64}', "
              'content_hash_form = 1',
          275,
        ),
        (
          "status = 'completed', content_hash = '$hash', content_hash_form = 0",
          275,
        ),
      ]) {
        expect(
          () => db.execute('UPDATE runs SET $change WHERE id = $open'),
          throwsA(
            isA<raw.SqliteException>().having(
              (e) => e.extendedResultCode,
              'code',
              code,
            ),
          ),
          reason: change,
        );
      }
      db.execute(
        "UPDATE runs SET status = 'completed', content_hash = '$hash', "
        'content_hash_form = 1 WHERE id = $open',
      );
    });
  });
}
