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

// What a run points to (its unit, its definition, the cell of each value,
// the model of its unit) stays, on any connection (docs/step-7/database.md,
// "What a run points to"; schema review M2, review of the corrections L3
// and L4).
//
// REQUIREMENTS.md, "Checklists": "Once a checklist is marked completed it is
// immutable: it can be neither modified nor deleted (in the first version at
// least)." and CHK-37 "An aborted checklist is kept in the history and is
// immutable like a completed one." MOD-02b "Its O2 cells and its checklist
// history belong to it." REQUIREMENTS.md, "O2 cells": "A cell does not
// change position and does not move to another unit, not in the first
// version". What a diver must correct in milestone M4 stays open:
// REQUIREMENTS.md, "Checklists": "the user need to be able to input an
// approximate date for the last change date". REQUIREMENTS.md,
// "Checklists": "A checklist dated in the past: its millivolts belong to the
// cells that were installed at that date. If no cell is recorded for that
// date, the value is recorded and the cells are created on demand".
//
// Every value is an invented TEST FIXTURE (support.dart).
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as raw;
import 'package:universal_ccr_checklist/core/dates/calendar_date.dart';
import 'package:universal_ccr_checklist/data/db/local_database.dart';

import '../immutability_test.dart' show RunsFixture, makeFixture, rawOpen;
import 'run_hash_storage_test.dart' show everything;
import 'support.dart';

const _pointed = 'row that a run points to';
const _otherKey = 'run under the key of another run or of its rows';
const _keeps = 'run keeps its unit';
const _beyond = 'value about a cell beyond the cells of its run';

/// The columns of a run, in the order of [runOf].
const _runColumns =
    'id, unit_id, definition_id, definition_key, status, run_date, origin, '
    'definition_json, cell_types_json, app_texts_json, altered, '
    'definition_origin, unit_cell_count, unit_hardware_options_json, '
    'started_at, last_changed_at';

/// A SELECT of the values of [_runColumns] for a run in progress of the
/// definition [definition] on the unit [unit], whose copies are right, under
/// the key [id] (null: the one SQLite chooses).
String runOf(int unit, int definition, {Object? id}) =>
    'SELECT ${id ?? 'NULL'}, u.id, d.id, d.definition_key, \'in_progress\', '
    "'2026-01-02', 'app', d.body_json, '[]', '[]', d.altered, d.origin, "
    'u.cell_count, '
    "(SELECT json_group_array(option_key) FROM (SELECT option_key FROM "
    'unit_hardware_options WHERE unit_id = u.id ORDER BY option_key)), 0, 0 '
    'FROM units u, checklist_definitions d '
    'WHERE u.id = $unit AND d.id = $definition';

/// Deletes the run [runId] and its rows, children first, as a cancel does.
void cancel(raw.Database db, int runId) => db
  ..execute('DELETE FROM recorded_warnings WHERE run_id = $runId')
  ..execute('DELETE FROM answer_values WHERE run_id = $runId')
  ..execute('DELETE FROM answers WHERE run_id = $runId')
  ..execute('DELETE FROM runs WHERE id = $runId');

/// The four modes of a connection: foreign keys and recursive triggers, each
/// on and off.
const _modes = [(false, false), (false, true), (true, false), (true, true)];

String _modeName(bool foreignKeys, bool recursive) =>
    'foreign keys ${foreignKeys ? 'on' : 'off'}, recursive triggers '
    '${recursive ? 'on' : 'off'}';

/// Sets the mode of [db].
void _setMode(raw.Database db, bool foreignKeys, bool recursive) => db
  ..execute('PRAGMA foreign_keys = ${foreignKeys ? 1 : 0}')
  ..execute('PRAGMA recursive_triggers = ${recursive ? 1 : 0}');

/// Expects [statement] to be refused by a trigger whose message starts with
/// [message].
void expectRefusedBy(
  raw.Database db,
  String statement,
  String message, [
  List<Object?> args = const [],
]) {
  expect(
    () => db.execute(statement, args),
    throwsA(
      isA<raw.SqliteException>()
          .having((e) => e.extendedResultCode, 'code', 1811)
          .having((e) => e.message, 'message', startsWith(message)),
    ),
    reason: '$statement $args',
  );
}

/// The fixture with what a second model, unit, cell and definition need:
/// rows no run points to.
class Others {
  Others(
    this.modelId,
    this.unitId,
    this.cellId,
    this.definitionId,
    this.oneCellUnitId,
  );
  final int modelId;
  final int unitId;
  final int cellId;
  final int definitionId;

  /// A unit of one cell, with no cell.
  final int oneCellUnitId;
}

Others addOthers(raw.Database db, RunsFixture f) {
  db.execute(
    "INSERT INTO models (model_key, name, origin) VALUES ('invented-other', "
    "'Other', 'created')",
  );
  final model = db.lastInsertRowId;
  db
    ..execute(
      'INSERT INTO model_cell_counts (model_id, cell_count) VALUES (?, 3)',
      [model],
    )
    ..execute(
      'INSERT INTO model_cell_counts (model_id, cell_count) VALUES (?, 1)',
      [f.s.modelId],
    )
    ..execute(
      "INSERT INTO units (model_id, name, cell_count) VALUES (?, 'u2', 3)",
      [f.s.modelId],
    );
  final unit = db.lastInsertRowId;
  db.execute(
    'INSERT INTO cells (unit_id, cell_type_id, position) VALUES (?, ?, 3)',
    [unit, f.s.cellTypeId],
  );
  final cell = db.lastInsertRowId;
  db.execute(
    'INSERT INTO checklist_definitions (model_id, definition_key, version, '
    "kind, origin, altered, body_json) VALUES (?, 'invented-other', '1', "
    "'checklist', 'created', 0, '{}')",
    [f.s.modelId],
  );
  final definition = db.lastInsertRowId;
  db.execute(
    "INSERT INTO units (model_id, name, cell_count) VALUES (?, 'u3', 1)",
    [f.s.modelId],
  );
  return Others(model, unit, cell, definition, db.lastInsertRowId);
}

void main() {
  for (final foreignKeys in [false, true]) {
    for (final recursive in [false, true]) {
      final mode =
          'foreign keys ${foreignKeys ? 'on' : 'off'}, recursive triggers '
          '${recursive ? 'on' : 'off'}';
      test('CHK-37 MOD-02b ($mode) the unit, the definition, the cells and '
          'the model of a run cannot be deleted, given another key or '
          'written again, and the rules of the first wave cannot be undone '
          'from the other side', () async {
        final f = await makeFixture();
        final db = rawOpen(f.dir);
        final o = addOthers(db, f);
        db
          ..execute('PRAGMA foreign_keys = ${foreignKeys ? 1 : 0}')
          ..execute('PRAGMA recursive_triggers = ${recursive ? 1 : 0}');
        final before = everything(db);
        final s = f.s;
        for (final (table, id) in [
          ('units', s.unitId),
          // The definition of the run in progress, and the one of the
          // closed runs.
          ('checklist_definitions', s.definitionId),
          ('checklist_definitions', f.closedRunsDefinitionId),
          ('cells', s.cellId),
          ('models', s.modelId),
        ]) {
          final message = '$_pointed: $table';
          expectRefusedBy(db, 'DELETE FROM $table WHERE id = $id', message);
          expectRefusedBy(db, 'DELETE FROM $table', message);
          for (final key in ['id', 'rowid']) {
            expectRefusedBy(
              db,
              'UPDATE $table SET $key = 999 WHERE id = $id',
              message,
            );
          }
          for (final verb in ['REPLACE', 'INSERT OR REPLACE']) {
            expectRefusedBy(
              db,
              '$verb INTO $table SELECT * FROM $table WHERE id = $id',
              message,
            );
          }
        }
        // A row no run points to written over one that a run points to.
        for (final (table, mine, other) in [
          ('units', s.unitId, o.unitId),
          ('checklist_definitions', s.definitionId, o.definitionId),
          ('cells', s.cellId, o.cellId),
          ('models', s.modelId, o.modelId),
        ]) {
          expectRefusedBy(
            db,
            'UPDATE OR REPLACE $table SET id = $mine WHERE id = $other',
            '$_pointed: $table',
          );
        }
        // Through the other unique keys.
        expectRefusedBy(
          db,
          'UPDATE OR REPLACE models SET model_key = '
              "'invented-model' WHERE id = ${o.modelId}",
          '$_pointed: models',
        );
        expectRefusedBy(
          db,
          "REPLACE INTO models (model_key, name, origin) VALUES "
              "('invented-model', 'x', 'created')",
          '$_pointed: models',
        );
        expectRefusedBy(
          db,
          "UPDATE OR REPLACE checklist_definitions SET origin = 'shipped', "
              "definition_key = 'invented-model.predive' "
              'WHERE id = ${o.definitionId}',
          '$_pointed: checklist_definitions',
        );
        expectRefusedBy(
          db,
          'REPLACE INTO checklist_definitions (model_id, definition_key, '
              "version, kind, origin, altered, body_json) VALUES (${s.modelId}, "
              "'invented-model.predive', '1', 'checklist', 'shipped', 0, '{}')",
          '$_pointed: checklist_definitions',
        );
        // L3: a cell moved to another unit, a definition turned into a
        // reminder or given to another model, a unit given another model.
        for (final (statement, table) in [
          (
            'UPDATE cells SET unit_id = ${o.unitId} WHERE id = ${s.cellId}',
            'cells',
          ),
          for (final d in [s.definitionId, f.closedRunsDefinitionId]) ...[
            (
              "UPDATE checklist_definitions SET kind = 'reminder' "
                  'WHERE id = $d',
              'checklist_definitions',
            ),
            (
              'UPDATE checklist_definitions SET model_id = ${o.modelId} '
                  'WHERE id = $d',
              'checklist_definitions',
            ),
          ],
          (
            'UPDATE units SET model_id = ${o.modelId} WHERE id = ${s.unitId}',
            'units',
          ),
        ]) {
          expectRefusedBy(db, statement, '$_pointed: $table');
        }
        // L4: REPLACE INTO units cannot leave a cell beyond the number of
        // cells, on a unit that no run points to too.
        expectRefusedBy(
          db,
          'REPLACE INTO units (id, model_id, name, cell_count) '
              "VALUES (${o.unitId}, ${s.modelId}, 'u2', 1)",
          'unit has a cell beyond this number of cells',
        );
        // ...nor UPDATE OR REPLACE, which gives a unit of one cell the key
        // of a unit with a cell at position 3.
        expectRefusedBy(
          db,
          'UPDATE OR REPLACE units SET id = ${o.unitId} '
              'WHERE id = ${o.oneCellUnitId}',
          'unit has a cell beyond this number of cells',
        );
        // An upsert on a row that a run points to is refused too: it is an
        // insert first. The layer writes such a row by an update.
        expectRefusedBy(
          db,
          'INSERT INTO models (model_key, name, origin) VALUES '
              "('invented-model', 'x', 'shipped') ON CONFLICT (model_key) DO "
              'UPDATE SET name = excluded.name',
          '$_pointed: models',
        );
        expect(everything(db), before);
      });
    }
  }

  for (final (foreignKeys, recursive) in _modes) {
    final mode = _modeName(foreignKeys, recursive);

    test('MOD-02b ($mode) a run in progress keeps its key and its unit: '
        'REPLACE INTO runs cannot move it to another unit, its key cannot '
        'change, and a new run never takes over the rows of another', () async {
      final f = await makeFixture();
      final db = rawOpen(f.dir);
      final o = addOthers(db, f);
      _setMode(db, foreignKeys, recursive);
      final s = f.s;
      final before = everything(db);
      // Review of the frozen copies, M1, first probe: the run in progress
      // written again under its own key, on another unit, with copies that
      // are right for that unit.
      for (final verb in ['REPLACE', 'INSERT OR REPLACE']) {
        expectRefusedBy(
          db,
          '$verb INTO runs ($_runColumns) '
          '${runOf(o.unitId, s.definitionId, id: f.open)}',
          _otherKey,
        );
      }
      for (final key in ['id', 'rowid']) {
        expectRefusedBy(
          db,
          'UPDATE runs SET $key = 99 WHERE id = ${f.open}',
          _keeps,
        );
      }
      // Its copy of the checklist does not change while it is in progress
      // (plan, default P26: "a run in progress finishes on the version it
      // started with").
      expectRefusedBy(
        db,
        "UPDATE runs SET definition_json = '{}' WHERE id = ${f.open}",
        _keeps,
      );
      expect(everything(db), before);
      // Second probe: the run deleted behind the triggers, its rows left
      // under its key. Only a connection with the foreign keys off can.
      if (foreignKeys) {
        expect(
          () => db.execute('DELETE FROM runs WHERE id = ${f.open}'),
          throwsA(
            isA<raw.SqliteException>().having(
              (e) => e.extendedResultCode,
              'code',
              787,
            ),
          ),
        );
        expect(everything(db), before);
        return;
      }
      db.execute('DELETE FROM runs WHERE id = ${f.open}');
      final leftBehind = everything(db);
      // SQLite would give the new run the key of the one deleted.
      expectRefusedBy(
        db,
        'INSERT INTO runs ($_runColumns) ${runOf(o.unitId, s.definitionId)}',
        _otherKey,
      );
      // And so through the layer, which then refuses to start a run.
      final layer = await openIn(f.dir);
      await expectLater(
        layer.startRun(
          NewRun(
            unitId: o.unitId,
            definitionId: s.definitionId,
            date: CalendarDate(2026, 1, 2),
            origin: RunOrigin.app,
            cellTypesJson: inventedCellTypesJson,
            appTextsJson: inventedAppTextsJson,
          ),
        ),
        throwsA(
          isA<ConstraintViolationException>()
              .having((e) => e.kind, 'kind', ConstraintKind.rule)
              .having((e) => e.message, 'message', startsWith(_otherKey)),
        ),
      );
      await layer.close();
      expect(everything(db), leftBehind);
    });

    test('MOD-02b ($mode) a run in progress that holds no answer yet cannot be '
        'moved to another unit by REPLACE INTO runs either', () async {
      final f = await makeFixture();
      final db = rawOpen(f.dir);
      final o = addOthers(db, f);
      _setMode(db, foreignKeys, recursive);
      final s = f.s;
      cancel(db, f.open);
      db.execute(
        'INSERT INTO runs ($_runColumns) ${runOf(s.unitId, s.definitionId)}',
      );
      final run = db.lastInsertRowId;
      final before = everything(db);
      for (final verb in ['REPLACE', 'INSERT OR REPLACE']) {
        expectRefusedBy(
          db,
          '$verb INTO runs ($_runColumns) '
          '${runOf(o.unitId, s.definitionId, id: run)}',
          _otherKey,
        );
      }
      expect(everything(db), before);
    });

    test('($mode) a value of a run in progress is about a cell within the '
        'number of cells that the run froze when it started', () async {
      final f = await makeFixture();
      final db = rawOpen(f.dir);
      _setMode(db, foreignKeys, recursive);
      final s = f.s;
      // The unit gets a fourth cell after the run started with three.
      db
        ..execute('UPDATE units SET cell_count = 4 WHERE id = ${s.unitId}')
        ..execute(
          'INSERT INTO cells (unit_id, cell_type_id, position) '
          'VALUES (${s.unitId}, ${s.cellTypeId}, 4)',
        );
      final fourth = db.lastInsertRowId;
      final answer = db
          .select('SELECT id FROM answers WHERE run_id = ${f.open}')
          .first['id'];
      final before = everything(db);
      expectRefusedBy(
        db,
        'INSERT INTO answer_values (run_id, answer_id, value_key, cell_id, '
        'cell_position, cell_type_key, cell_technology) VALUES '
        "(${f.open}, $answer, 'invented-4', $fourth, 4, 'invented-type', "
        "'galvanic')",
        _beyond,
      );
      expectRefusedBy(
        db,
        'UPDATE answer_values SET cell_id = $fourth, cell_position = 4 '
        'WHERE run_id = ${f.open} AND cell_id IS NOT NULL',
        _beyond,
      );
      expect(everything(db), before);
      // A run started on the unit of four cells has four.
      cancel(db, f.open);
      db.execute(
        'INSERT INTO runs ($_runColumns) ${runOf(s.unitId, s.definitionId)}',
      );
      final run = db.lastInsertRowId;
      db
        ..execute(
          'INSERT INTO answers (run_id, step_key, state) '
          "VALUES ($run, 'invented.R1', 'passed')",
        )
        ..execute(
          'INSERT INTO answer_values (run_id, answer_id, value_key, cell_id, '
          'cell_position, cell_type_key, cell_technology) VALUES '
          "($run, last_insert_rowid(), 'invented-4', $fourth, 4, "
          "'invented-type', 'galvanic')",
        );
    });

    test('($mode) what must stay open under the runs stays open: the columns '
        'that the start of the application may write again, and what a diver '
        'corrects in milestone M4; the closed runs still match their hash and '
        'the run in progress can be completed', () async {
      final f = await makeFixture();
      final db = rawOpen(f.dir);
      final o = addOthers(db, f);
      _setMode(db, foreignKeys, recursive);
      final s = f.s;
      db
        ..execute(
          "INSERT INTO cell_types (type_key, technology) VALUES ('invented-t2', "
          "'solidState')",
        )
        // What the seeding writes on a model: its name, and whether the
        // installed application still ships it.
        ..execute(
          "UPDATE models SET name = NULL, retired = 1 WHERE id = ${s.modelId}",
        )
        ..execute(
          "UPDATE models SET name = 'Renamed', model_key = 'invented-renamed', "
          "origin = 'imported', retired = 0 WHERE id = ${s.modelId}",
        )
        ..execute(
          "UPDATE checklist_definitions SET body_json = '{\"invented\": 2}', "
          "version = '2', origin = 'created', altered = 1, "
          'copied_from_id = ${o.definitionId} WHERE id = ${s.definitionId}',
        )
        // The definition of the closed runs, created and altered.
        ..execute(
          "UPDATE checklist_definitions SET body_json = '{\"invented\": 3}', "
          "version = '3', origin = 'imported', altered = 0, "
          'copied_from_id = ${o.definitionId} '
          'WHERE id = ${f.closedRunsDefinitionId}',
        )
        // Shipped, then retired by the seeding.
        ..execute(
          "UPDATE checklist_definitions SET origin = 'shipped', retired = 1 "
          'WHERE id = ${f.closedRunsDefinitionId}',
        )
        ..execute(
          "UPDATE cell_types SET type_key = 'invented-renamed-type', "
          "technology = 'solidState', retired = 1 WHERE id = ${s.cellTypeId}",
        )
        ..execute(
          "UPDATE cell_type_levels SET level_key = 'invented-renamed-level', "
          "quantity = 'invented-other-quantity', side = 'high', level = "
          "'critical', value_unscaled = 1, value_scale = 0, unit = 'V', "
          'number_raises_level = 1, edited = 1, retired = 1 '
          'WHERE cell_type_id = ${s.cellTypeId}',
        )
        ..execute(
          'INSERT INTO model_cell_counts (model_id, cell_count) '
          'VALUES (${s.modelId}, 5)',
        )
        ..execute(
          'DELETE FROM model_cell_counts WHERE model_id = ${s.modelId} '
          'AND cell_count = 5',
        )
        ..execute(
          'INSERT INTO model_hardware_options (model_id, option_key) '
          "VALUES (${s.modelId}, 'invented-unused')",
        )
        ..execute(
          'DELETE FROM model_hardware_options WHERE model_id = ${s.modelId} '
          "AND option_key = 'invented-unused'",
        )
        ..execute(
          "UPDATE units SET name = 'Renamed', cell_count = 4 "
          'WHERE id = ${s.unitId}',
        )
        ..execute(
          'DELETE FROM unit_hardware_options WHERE unit_id = ${s.unitId}',
        )
        ..execute(
          "UPDATE cells SET manufacture_date = '2025-08', installation_date = "
          "'2025-12-31', removal_date = '2026-06-01', position = 2, "
          "cell_type_id = (SELECT id FROM cell_types WHERE type_key = "
          "'invented-t2') WHERE id = ${s.cellId}",
        );
      final layer = await openIn(f.dir);
      final report = await layer.verifyClosedRunHashes();
      expect(report.checkedRuns, f.closed.length);
      expect(report.mismatches, isEmpty);
      await layer.completeRun(f.open);
      expect(await layer.verifyRunHash(f.open), isNull);
      await layer.close();
    });

    test('($mode) a cancelled run leaves the cell, the unit and the '
        'definition that it alone pointed to free to be deleted', () async {
      final f = await makeFixture();
      final db = rawOpen(f.dir);
      final o = addOthers(db, f);
      _setMode(db, foreignKeys, recursive);
      cancel(db, f.open);
      db.execute(
        'INSERT INTO runs ($_runColumns) ${runOf(o.unitId, o.definitionId)}',
      );
      final run = db.lastInsertRowId;
      db
        ..execute(
          'INSERT INTO answers (run_id, step_key, state) '
          "VALUES ($run, 'invented.R1', 'passed')",
        )
        ..execute(
          'INSERT INTO answer_values (run_id, answer_id, value_key, cell_id, '
          'cell_position, cell_type_key, cell_technology) VALUES '
          "($run, last_insert_rowid(), 'mv-air', ${o.cellId}, 3, "
          "'invented-type', 'galvanic')",
        );
      expectRefusedBy(
        db,
        'DELETE FROM cells WHERE id = ${o.cellId}',
        '$_pointed: cells',
      );
      cancel(db, run);
      db
        ..execute('DELETE FROM cells WHERE id = ${o.cellId}')
        ..execute('DELETE FROM units WHERE id = ${o.unitId}')
        ..execute(
          'DELETE FROM checklist_definitions WHERE id = ${o.definitionId}',
        );
      for (final (table, id) in [
        ('cells', o.cellId),
        ('units', o.unitId),
        ('checklist_definitions', o.definitionId),
      ]) {
        expect(
          db
              .select('SELECT count(*) AS n FROM $table WHERE id = $id')
              .single['n'],
          0,
          reason: table,
        );
      }
    });

    test('($mode) a cell created on demand for a past date, and a value of '
        'the run in progress about it', () async {
      final f = await makeFixture();
      final db = rawOpen(f.dir);
      _setMode(db, foreignKeys, recursive);
      final s = f.s;
      db.execute(
        'INSERT INTO cells (unit_id, cell_type_id, position, '
        'manufacture_date, installation_date, removal_date) VALUES '
        "(${s.unitId}, ${s.cellTypeId}, 2, '2024-03', '2024-05-01', "
        "'2025-01-15')",
      );
      final cell = db.lastInsertRowId;
      final answer = db
          .select('SELECT id FROM answers WHERE run_id = ${f.open}')
          .first['id'];
      db.execute(
        'INSERT INTO answer_values (run_id, answer_id, value_key, cell_id, '
        'cell_position, cell_type_key, cell_technology, number_unscaled, '
        "number_scale) VALUES (${f.open}, $answer, 'mv-air', $cell, 2, "
        "'invented-type', 'galvanic', 91, 1)",
      );
      final layer = await openIn(f.dir);
      expect(
        (await layer.valuesOf(f.open)).map((v) => v.subject),
        contains(CellSubject(cell)),
      );
      await layer.completeRun(f.open);
      expect(await layer.verifyRunHash(f.open), isNull);
      await layer.close();
    });
  }

  test('CHK-37 what a diver corrects in milestone M4 stays open under a '
      'closed run: the name of a unit, the dates, the type and the position '
      'of a cell; so do the name of a model and the body of a definition; '
      'the closed runs still match their hash', () async {
    final f = await makeFixture();
    final db = rawOpen(f.dir);
    final s = f.s;
    db
      ..execute(
        "INSERT INTO cell_types (type_key, technology) VALUES ('invented-t2', "
        "'solidState')",
      )
      ..execute("UPDATE units SET name = 'Renamed' WHERE id = ${s.unitId}")
      // What the start of the application writes again over its shipped
      // rows (plan, "Upgrades"): the name of a model, the body of a
      // definition.
      ..execute("UPDATE models SET name = 'Renamed' WHERE id = ${s.modelId}")
      ..execute(
        'UPDATE checklist_definitions SET body_json = \'{"invented": 2}\' '
        'WHERE id IN (${s.definitionId}, ${f.closedRunsDefinitionId})',
      )
      ..execute(
        "UPDATE cells SET manufacture_date = '2025-08', installation_date = "
        "'2025-12-31', removal_date = '2026-06-01', position = 2, "
        'cell_type_id = last_insert_rowid() WHERE id = ${s.cellId}',
      );
    final layer = await openIn(f.dir);
    final report = await layer.verifyClosedRunHashes();
    expect(report.checkedRuns, f.closed.length);
    expect(report.mismatches, isEmpty);
    await layer.close();
  });

  test('through the layer, a model or a definition added again under the key '
      'of one that a run points to is refused by the rule, before the unique '
      'key', () async {
    final f = await makeFixture();
    final db = await openIn(f.dir);
    await expectLater(
      db.addModel(
        NewModel(
          modelKey: 'invented-model',
          name: 'Again',
          origin: Origin.shipped,
          cellCounts: {3},
        ),
      ),
      throwsA(
        isA<ConstraintViolationException>()
            .having((e) => e.kind, 'kind', ConstraintKind.rule)
            .having((e) => e.message, 'message', startsWith(_pointed)),
      ),
    );
    await expectLater(
      db.addDefinition(
        NewDefinition(
          modelId: f.s.modelId,
          definitionKey: 'invented-model.predive',
          version: '1',
          kind: DefinitionKind.checklist,
          origin: Origin.shipped,
          bodyJson: inventedDefinitionJson,
        ),
      ),
      throwsA(
        isA<ConstraintViolationException>()
            .having((e) => e.kind, 'kind', ConstraintKind.rule)
            .having((e) => e.message, 'message', startsWith(_pointed)),
      ),
    );
    await db.close();
  });

  test('a unit, a definition, a cell and a model that no run points to can '
      'still be deleted', () async {
    final f = await makeFixture();
    final db = rawOpen(f.dir)..execute('PRAGMA foreign_keys = ON');
    const tables = ['cells', 'units', 'checklist_definitions', 'models'];
    int count(String t) =>
        db.select('SELECT count(*) AS n FROM "$t"').single['n'] as int;
    // The rows of the fixture, which runs point to: the shipped definition,
    // the created one copied from it, the imported one and an older shipped
    // one; the galvanic cell and the solid state cell; one unit and one
    // model.
    final before = {for (final t in tables) t: count(t)};
    expect(before, {
      'cells': 2,
      'units': 1,
      'checklist_definitions': 4,
      'models': 1,
    });
    final o = addOthers(db, f);
    db
      ..execute('DELETE FROM cells WHERE id = ${o.cellId}')
      ..execute('DELETE FROM units WHERE id = ${o.unitId}')
      ..execute('DELETE FROM units WHERE id = ${o.oneCellUnitId}')
      ..execute(
        'DELETE FROM checklist_definitions WHERE id = ${o.definitionId}',
      )
      ..execute('DELETE FROM models WHERE id = ${o.modelId}');
    for (final t in tables) {
      expect(count(t), before[t], reason: t);
    }
  });
}
