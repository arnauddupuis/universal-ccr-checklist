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

// Rules of the schema itself, read from a database file of this machine.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as raw;

import 'support.dart';

void main() {
  late raw.Database db;

  setUp(() async {
    final dir = testFolder();
    await (await openIn(dir)).close();
    db = raw.sqlite3.open(databaseFile(dir).path);
    addTearDown(db.close);
  });

  List<String> tables() => [
    for (final r in db.select(
      "SELECT name FROM sqlite_master WHERE type = 'table' "
      "AND name NOT LIKE 'sqlite_%'",
    ))
      r['name'] as String,
  ];

  test('every table is STRICT: a column holds only its own type', () {
    expect(tables(), isNotEmpty);
    final strict = {
      for (final r in db.select('PRAGMA table_list'))
        if (r['type'] == 'table') r['name'] as String: r['strict'] == 1,
    };
    for (final t in tables()) {
      expect(strict[t], isTrue, reason: t);
    }
  });

  test('the lookups of the triggers on what a run points to, and on the key '
      'of a new run, read an index, never every row of the history', () {
    for (final (table, column) in [
      ('runs', 'unit_id'),
      ('runs', 'definition_id'),
      ('answer_values', 'cell_id'),
      ('answers', 'run_id'),
      ('answer_values', 'run_id'),
      ('recorded_warnings', 'run_id'),
    ]) {
      final plan = db
          .select('EXPLAIN QUERY PLAN SELECT 1 FROM $table WHERE $column = 1')
          .map((r) => r['detail'] as String)
          .join('; ');
      expect(plan, contains('USING'), reason: '$table.$column: $plan');
      expect(plan, isNot(startsWith('SCAN')), reason: '$table.$column: $plan');
    }
  });

  test('no column is a floating point number (plan, row "Numbers": typed '
      'values are exact decimals, stored as scaled integers)', () {
    for (final t in tables()) {
      for (final c in db.select('PRAGMA table_info("$t")')) {
        expect(
          ['INTEGER', 'TEXT'],
          contains((c['type'] as String).toUpperCase()),
          reason: '$t.${c['name']}',
        );
      }
    }
  });

  test('every number of the domain is a scaled integer with its scale', () {
    for (final t in tables()) {
      final columns = [
        for (final c in db.select('PRAGMA table_info("$t")'))
          c['name'] as String,
      ];
      for (final c in columns.where((c) => c.endsWith('_unscaled'))) {
        final scale = '${c.substring(0, c.length - '_unscaled'.length)}_scale';
        expect(columns, contains(scale), reason: '$t.$c');
      }
    }
  });

  test('only lib/data/db imports the database packages', () {
    final imports = RegExp(r'''import\s+['"]package:(drift|sqlite3)[/_]''');
    final offenders = [
      for (final f in Directory('lib').listSync(recursive: true))
        if (f is File &&
            f.path.endsWith('.dart') &&
            !f.path.startsWith('lib/data/db/') &&
            imports.hasMatch(f.readAsStringSync()))
          f.path,
    ];
    expect(offenders, isEmpty);
  });

  test('the interface imports no database package', () {
    final api = File('lib/data/db/local_database.dart').readAsStringSync();
    expect(api, isNot(contains('package:drift')));
    expect(api, isNot(contains('package:sqlite3')));
  });

  group('rules of the schema on any connection', rules);
}

/// Expects [statement] to be refused with the SQLite extended result [code]
/// (275 a CHECK, 1811 a trigger) and, when given, a message starting with
/// [message].
void expectRefusedWith(
  raw.Database db,
  String statement,
  List<Object?> args,
  int code, [
  String? message,
]) {
  expect(
    () => db.execute(statement, args),
    throwsA(
      isA<raw.SqliteException>()
          .having((e) => e.extendedResultCode, 'code', code)
          .having((e) => e.message, 'message', startsWith(message ?? '')),
    ),
    reason: '$statement $args',
  );
}

const _check = 275;
const _trigger = 1811;

void rules() {
  late raw.Database db;
  late Seeded s;
  late int open;

  setUp(() async {
    final dir = testFolder();
    final layer = await openIn(dir);
    s = await seed(layer);
    await closedRun(layer, s, aborted: false);
    open = await startInventedRun(layer, s);
    await layer.close();
    // Foreign keys off, as any SQLite tool: these rules hold without them.
    db = raw.sqlite3.open(databaseFile(dir).path)
      ..execute('PRAGMA foreign_keys = OFF');
    addTearDown(db.close);
  });

  int count(String table) =>
      db.select('SELECT count(*) AS n FROM "$table"').single['n'] as int;

  test('a date or a time that does not exist is refused', () {
    for (final date in ['2026-13', '2026-00', '0000-01', '2026-1x']) {
      expectRefusedWith(
        db,
        'UPDATE cells SET manufacture_date = ? WHERE id = ?',
        [date, s.cellId],
        _check,
      );
    }
    for (final date in [
      '2026-99-99',
      '2026-00-00',
      '2026-02-31',
      '2026-02-29',
      '0000-01-01',
      '2026-13-01',
    ]) {
      for (final column in [
        'manufacture_date',
        'installation_date',
        'removal_date',
      ]) {
        expectRefusedWith(db, 'UPDATE cells SET $column = ? WHERE id = ?', [
          date,
          s.cellId,
        ], _check);
      }
      expectRefusedWith(db, 'UPDATE runs SET run_date = ? WHERE id = ?', [
        date,
        open,
      ], _check);
    }
    for (final time in ['99:99', '24:00', '23:60', '12:5x']) {
      expectRefusedWith(db, 'UPDATE runs SET run_time = ? WHERE id = ?', [
        time,
        open,
      ], _check);
    }
    // Real ones pass.
    db
      ..execute(
        "UPDATE cells SET manufacture_date = '2024-02', "
        "installation_date = '2024-02-29', removal_date = '2024-03-01' "
        'WHERE id = ?',
        [s.cellId],
      )
      ..execute(
        "UPDATE cells SET manufacture_date = '0001-01-01' WHERE id = ?",
        [s.cellId],
      )
      ..execute(
        "UPDATE runs SET run_date = '2024-02-29', run_time = '23:59' "
        'WHERE id = ?',
        [open],
      )
      ..execute("UPDATE runs SET run_time = '00:00' WHERE id = ?", [open]);
  });

  test('the number of cells of a unit cannot go below a position that one of '
      'its cells holds', () {
    db.execute(
      'INSERT INTO cells (unit_id, cell_type_id, position) VALUES (?, ?, 3)',
      [s.unitId, s.cellTypeId],
    );
    db.execute(
      'INSERT INTO model_cell_counts (model_id, cell_count) VALUES (?, 1)',
      [s.modelId],
    );
    for (final n in [1, 2]) {
      expectRefusedWith(
        db,
        'UPDATE units SET cell_count = ? WHERE id = ?',
        [n, s.unitId],
        _trigger,
        'unit has a cell beyond',
      );
    }
    db.execute('UPDATE units SET cell_count = 4 WHERE id = ?', [s.unitId]);
  });

  test('MOD-02b "Its O2 cells and its checklist history belong to it.": a '
      'value is about a cell of the unit of its run only', () {
    db
      ..execute(
        "INSERT INTO units (model_id, name, cell_count) VALUES (?, 'u2', 3)",
        [s.modelId],
      )
      ..execute(
        'INSERT INTO cells (unit_id, cell_type_id, position) '
        'VALUES (last_insert_rowid(), ?, 1)',
        [s.cellTypeId],
      );
    final otherCell = db.lastInsertRowId;
    final answer = db.select(
      "INSERT INTO answers (run_id, step_key, state) VALUES (?, 'k', "
      "'passed') RETURNING id",
      [open],
    ).single['id'];
    // The copies of the cell are right, so that only the rule of the unit
    // can refuse.
    const insertValue =
        'INSERT INTO answer_values (run_id, answer_id, value_key, cell_id, '
        'cell_position, cell_type_key, cell_technology) '
        "VALUES (?, ?, 'v', ?, 1, 'invented-type', 'galvanic')";
    expectRefusedWith(
      db,
      insertValue,
      [open, answer, otherCell],
      _trigger,
      'value of a cell of another unit',
    );
    db.execute(insertValue, [open, answer, s.cellId]);
    expectRefusedWith(
      db,
      'UPDATE answer_values SET cell_id = ? WHERE run_id = ?',
      [otherCell, open],
      _trigger,
      'value of a cell of another unit',
    );
    expect(
      db.select('SELECT cell_id FROM answer_values WHERE run_id = ?', [
        open,
      ]).single['cell_id'],
      s.cellId,
    );
  });

  test('a run starts on a checklist of the model of its unit, never on a '
      'reminder, with the altered mark of its definition, and keeps them', () {
    db
      ..execute("DELETE FROM runs WHERE status = 'in_progress'")
      ..execute(
        "INSERT INTO models (model_key, name, origin) VALUES ('m2', 'm2', "
        "'created')",
      );
    final otherModel = db.lastInsertRowId;
    int definition(int model, String kind, int altered) {
      db.execute(
        'INSERT INTO checklist_definitions (model_id, definition_key, '
        "version, kind, origin, altered, body_json) VALUES (?, ?, '1', ?, "
        "'created', ?, '{}')",
        [model, 'd$model$kind$altered', kind, altered],
      );
      return db.lastInsertRowId;
    }

    // The other copies are those of the unit and of the definitions above.
    const insert =
        'INSERT INTO runs (unit_id, definition_id, definition_key, status, '
        'run_date, origin, definition_json, cell_types_json, app_texts_json, '
        'altered, definition_origin, unit_cell_count, '
        'unit_hardware_options_json, started_at, last_changed_at) VALUES '
        '(?, ?, (SELECT definition_key FROM checklist_definitions WHERE id = '
        "?2), 'in_progress', '2026-01-02', 'app', "
        '(SELECT body_json FROM checklist_definitions WHERE id = ?2), '
        "'[]', '[]', ?, (SELECT origin FROM checklist_definitions WHERE id = "
        '?2), 3, \'["invented-option"]\', 0, 0)';
    final reminder = definition(s.modelId, 'reminder', 0);
    final ofOtherModel = definition(otherModel, 'checklist', 0);
    final altered = definition(s.modelId, 'checklist', 1);
    for (final d in [reminder, ofOtherModel]) {
      expectRefusedWith(
        db,
        insert,
        [s.unitId, d, 0],
        _trigger,
        'run of a definition that is not a checklist',
      );
    }
    expectRefusedWith(
      db,
      insert,
      [s.unitId, altered, 0],
      _trigger,
      'run without the altered mark',
    );
    expectRefusedWith(
      db,
      insert,
      [s.unitId, s.definitionId, 1],
      _trigger,
      'run without the altered mark',
    );
    db.execute(insert, [s.unitId, altered, 1]);
    final run = db.lastInsertRowId;
    for (final change in [
      'definition_id = ${s.definitionId}',
      'altered = 0',
      'unit_id = unit_id + 1',
    ]) {
      expectRefusedWith(
        db,
        'UPDATE runs SET $change WHERE id = ?',
        [run],
        _trigger,
        'run keeps its unit',
      );
    }
    expect(count('runs'), 2);
  });

  test('the series of a battery reads completed and aborted runs only: "a '
      'cancelled checklist is not recorded, and so it is not in the '
      'statistics"', () {
    final answer = db.select(
      "INSERT INTO answers (run_id, step_key, state) VALUES (?, 'k', "
      "'passed') RETURNING id",
      [open],
    ).single['id'];
    db.execute(
      'INSERT INTO answer_values (run_id, answer_id, value_key, '
      "battery_name, number_unscaled, number_scale) VALUES (?, ?, 'v', "
      "'invented battery', 1, 0)",
      [open, answer],
    );
    final statuses = {
      for (final r in db.select('SELECT DISTINCT status FROM battery_values'))
        r['status'],
    };
    expect(statuses, {'completed'});
  });

  test('the kind of a cell is the word of the file format', () {
    db.execute(
      "INSERT INTO cell_types (type_key, technology) VALUES ('t', "
      "'solidState')",
    );
    expectRefusedWith(
      db,
      "INSERT INTO cell_types (type_key, technology) VALUES ('u', "
      "'solid_state')",
      const [],
      _check,
    );
  });
}
