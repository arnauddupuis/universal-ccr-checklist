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
// approximate date for the last change date".
//
// Every value is an invented TEST FIXTURE (support.dart).
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as raw;
import 'package:universal_ccr_checklist/data/db/local_database.dart';

import '../immutability_test.dart' show RunsFixture, makeFixture, rawOpen;
import 'run_hash_storage_test.dart' show everything;
import 'support.dart';

const _pointed = 'row that a run points to';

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
          ('checklist_definitions', s.definitionId),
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
          (
            "UPDATE checklist_definitions SET kind = 'reminder' "
                'WHERE id = ${s.definitionId}',
            'checklist_definitions',
          ),
          (
            'UPDATE checklist_definitions SET model_id = ${o.modelId} '
                'WHERE id = ${s.definitionId}',
            'checklist_definitions',
          ),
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
        'WHERE id = ${s.definitionId}',
      )
      ..execute(
        "UPDATE cells SET manufacture_date = '2025-08', installation_date = "
        "'2025-12-31', removal_date = '2026-06-01', position = 2, "
        'cell_type_id = last_insert_rowid() WHERE id = ${s.cellId}',
      );
    final layer = await openIn(f.dir);
    final report = await layer.verifyClosedRunHashes();
    expect(report.checkedRuns, 2);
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
    final o = addOthers(db, f);
    db
      ..execute('DELETE FROM cells WHERE id = ${o.cellId}')
      ..execute('DELETE FROM units WHERE id = ${o.unitId}')
      ..execute('DELETE FROM units WHERE id = ${o.oneCellUnitId}')
      ..execute(
        'DELETE FROM checklist_definitions WHERE id = ${o.definitionId}',
      )
      ..execute('DELETE FROM models WHERE id = ${o.modelId}');
    for (final t in ['cells', 'units', 'checklist_definitions', 'models']) {
      expect(
        db.select('SELECT count(*) AS n FROM "$t"').single['n'],
        1,
        reason: t,
      );
    }
  });
}
