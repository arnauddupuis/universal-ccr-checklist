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

// Schema version 2 (decision D40 (a); docs/step-7/database.md, "Version 2"):
// the migration from the kept file of version 1, and the rules that version 2
// adds, held by the database itself on any connection.
//
// REQUIREMENTS.md, "Checklists":
// CHK-14 "Once a checklist is marked completed it is immutable: it can be
// neither modified nor deleted (in the first version at least)."
// CHK-37 "An aborted checklist is kept in the history and is immutable like a
// completed one."
// The migration keeps every row of version 1 as it was, and the hash that the
// code of version 1 stored for each closed run, never computed again.
//
// Every value is an invented TEST FIXTURE (db/support.dart).
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as raw;
import 'package:universal_ccr_checklist/core/dates/calendar_date.dart';
import 'package:universal_ccr_checklist/data/db/app_database.dart';
import 'package:universal_ccr_checklist/data/db/local_database.dart';
import 'package:universal_ccr_checklist/data/db/open_local_database.dart'
    show configureConnection;

import 'db/support.dart';
import 'migration_test.dart'
    show
        expectEveryClosedRunDecodes,
        expectEveryHashMatches,
        keptFileOfVersion,
        snapshot;

/// The tables that version 2 adds; every other table is one of version 1.
const List<String> _tablesOfVersion2 = [
  'cell_notifications',
  'diver_settings',
  'unit_archives',
];

/// The triggers of version 1 whose text version 2 changes.
const List<String> _triggersChangedByVersion2 = [
  'cells_position_on_update',
  'runs_keep_their_unit_and_definition',
  'units_cell_count_holds_its_cells',
  'units_cell_count_holds_its_cells_on_insert',
];

/// The database of this version, which reads `PRAGMA user_version` at the
/// start and at the end of each of its transactions, before the transaction
/// commits: the migration runs in one (`upgradeSchema`).
class _WatchingTheVersion extends AppDriftDatabase {
  _WatchingTheVersion(super.executor);

  /// The version that the file held at the start and at the end of each
  /// transaction, as `start->end`.
  final List<String> versionsInATransaction = [];

  Future<int> _version() async =>
      (await customSelect('PRAGMA user_version').getSingle()).data.values.single
          as int;

  @override
  Future<T> transaction<T>(
    Future<T> Function() action, {
    bool requireNew = false,
  }) => super.transaction(() async {
    final start = await _version();
    final result = await action();
    versionsInATransaction.add('$start->${await _version()}');
    return result;
  }, requireNew: requireNew);
}

/// The SQL of the trigger [name] in the file [file].
String _triggerSql(File file, String name) {
  final db = raw.sqlite3.open(file.path);
  try {
    return db.select(
          "SELECT sql FROM sqlite_master WHERE type = 'trigger' "
          'AND name = ?',
          [name],
        ).single['sql']
        as String;
  } finally {
    db.close();
  }
}

/// The schema entries (triggers, views, indexes, with their SQL) of a file
/// that the layer of this version creates.
Future<List<String>> _schemaOfANewFile() async {
  final dir = testFolder();
  final db = await openIn(dir);
  await db.close();
  return snapshot(databaseFile(dir))['schema']!;
}

void main() {
  test('CHK-14 CHK-37 the kept file of version 1 migrates to version 2: every '
      'row of every table of version 1 as it was, the new tables empty, the '
      'triggers, the view and the indexes of a new file of version 2 (the '
      'triggers that version 2 changes included), every stored hash still '
      'matching, the file accepted at its next opening, and a closed run '
      'refused again', () async {
    final dir = keptFileOfVersion(1);
    final file = databaseFile(dir);
    final before = snapshot(file);
    final oldTriggers = {
      for (final t in _triggersChangedByVersion2) t: _triggerSql(file, t),
    };

    var db = await openIn(dir);
    await expectEveryHashMatches(db, 4);
    await expectEveryClosedRunDecodes(db, 4);
    await db.close();

    final after = snapshot(file);
    for (final table in before.keys.where((k) => k != 'schema')) {
      expect(after[table], before[table], reason: table);
    }
    for (final table in _tablesOfVersion2) {
      expect(before.containsKey(table), isFalse, reason: table);
      expect(after[table], isEmpty, reason: table);
    }
    expect(after['schema'], await _schemaOfANewFile());
    for (final MapEntry(key: name, value: old) in oldTriggers.entries) {
      final now = _triggerSql(file, name);
      expect(now, isNot(old), reason: '$name: the text of version 2');
    }

    final rawFile = raw.sqlite3.open(file.path);
    expect(rawFile.userVersion, currentSchemaVersion);
    expect(rawFile.select('PRAGMA foreign_key_check'), isEmpty);
    expect(
      () => rawFile.execute(
        "UPDATE runs SET notes = 'x' WHERE status = 'completed'",
      ),
      throwsA(
        isA<raw.SqliteException>().having(
          (e) => e.message,
          'message',
          contains('closed run is immutable'),
        ),
      ),
    );
    rawFile.close();

    // The next opening checks the file against the fingerprint kept for
    // version 2: a migrated file is accepted, and nothing changes.
    db = await openIn(dir);
    await expectEveryHashMatches(db, 4);
    await db.close();
    expect(snapshot(file), after);
  });

  test('a file of version 1 that holds two installed cells at one position '
      'migrates with nothing deleted and nothing changed; the layer gives '
      'both cells, refuses a third, and a change of the cell of that position '
      'removes both and installs one', () async {
    final dir = keptFileOfVersion(1);
    final file = databaseFile(dir);
    // A second installed cell at position 1, which version 1 let a tool (or
    // its own layer) write.
    final v1 = raw.sqlite3.open(file.path);
    final first = v1
        .select(
          'SELECT id, unit_id, cell_type_id FROM cells '
          'WHERE position = 1 AND removal_date IS NULL ORDER BY id',
        )
        .single;
    final unitId = first['unit_id'] as int;
    final typeId = first['cell_type_id'] as int;
    v1.execute(
      'INSERT INTO cells (unit_id, cell_type_id, position, '
      "installation_date) VALUES (?, ?, 1, '2026-01-01')",
      [unitId, typeId],
    );
    final second = v1.lastInsertRowId;
    v1.close();
    final cellsBefore = snapshot(file)['cells'];

    final db = await openIn(dir);
    addTearDown(db.close);
    expect(snapshot(file)['cells'], cellsBefore);
    final atOne = [
      for (final c in await db.cellsOf(unitId))
        if (c.position == 1 && c.removalDate == null) c.id,
    ];
    expect(atOne, [first['id'], second]);
    expect(
      [
        for (final c in await db.cellsInstalledAt(
          unitId,
          CalendarDate(2026, 1, 2),
        ))
          if (c.position == 1) c.id,
      ],
      [first['id'], second],
    );
    // The run in progress of the kept file is cancelled: no cell is added,
    // changed or removed under a run (decision D41 (a)).
    final open = [
      for (final r in await db.runsOf(unitId))
        if (r.status == RunStatus.inProgress) r.id,
    ].single;
    await db.cancelRun(open);
    // A third installed cell at that position is refused.
    await expectLater(
      db.addCell(NewCell(unitId: unitId, cellTypeId: typeId, position: 1)),
      throwsA(
        isA<RefusalException>().having(
          (e) => e.refusal,
          'refusal',
          Refusal.secondInstalledCell,
        ),
      ),
    );
    // Each of the two can still be corrected (its dates).
    await db.correctCell(
      second,
      cellTypeId: typeId,
      position: 1,
      manufactureDate: null,
      installationDate: CalendarDate(2025, 12, 31),
    );
    // The change of the cell of that position removes both and installs
    // one.
    final newCell = await db.changeCell(
      unitId,
      1,
      cellTypeId: typeId,
      date: CalendarDate(2026, 2, 1),
    );
    // The day before the change and the day after it; the day itself is
    // question R8, held by its own test only (decision D42 (c)).
    Future<List<int>> atOneOn(CalendarDate date) async => [
      for (final c in await db.cellsInstalledAt(unitId, date))
        if (c.position == 1) c.id,
    ];
    expect(await atOneOn(CalendarDate(2026, 1, 31)), [first['id'], second]);
    expect(await atOneOn(CalendarDate(2026, 2, 2)), [newCell]);
    for (final id in [first['id'] as int, second]) {
      expect((await db.cell(id))!.removalDate, CalendarDate(2026, 2, 1));
    }
  });

  test('a file of version 1 that already held a row pointing to nothing '
      '(a tool with the foreign keys off wrote it, and version 1 opened it) '
      'migrates with nothing changed, opens again, and keeps that row as it '
      'was (review of the migration of version 2, M1)', () async {
    final dir = keptFileOfVersion(1);
    final file = databaseFile(dir);
    // A unit with a cell, written and the unit deleted by a connection with
    // the foreign keys off, as the sqlite3 command line has them: the cell
    // points to nothing.
    final v1 = raw.sqlite3.open(file.path);
    v1.execute(
      'INSERT INTO units (model_id, name, cell_count) '
      "SELECT model_id, 'Invented unit deleted by a tool', cell_count "
      'FROM units ORDER BY id LIMIT 1',
    );
    final gone = v1.lastInsertRowId;
    v1
      ..execute(
        'INSERT INTO cells (unit_id, cell_type_id, position) '
        'SELECT ?, id, 1 FROM cell_types ORDER BY id LIMIT 1',
        [gone],
      )
      ..execute('DELETE FROM units WHERE id = ?', [gone]);
    final orphans = [
      for (final r in v1.select('PRAGMA foreign_key_check')) '${r.values}',
    ];
    expect(orphans, hasLength(1));
    v1.close();
    final before = snapshot(file);

    for (var opening = 0; opening < 2; opening++) {
      final db = await openIn(dir);
      await expectEveryHashMatches(db, 4);
      await db.close();
    }
    final after = snapshot(file);
    for (final table in before.keys.where((k) => k != 'schema')) {
      expect(after[table], before[table], reason: table);
    }
    expect(after['schema'], await _schemaOfANewFile());
    final migrated = raw.sqlite3.open(file.path);
    addTearDown(migrated.close);
    expect(migrated.userVersion, currentSchemaVersion);
    expect([
      for (final r in migrated.select('PRAGMA foreign_key_check'))
        '${r.values}',
    ], orphans);
  });

  test('the migration writes the new version inside the transaction that '
      'changes the schema, before it commits: a file never holds the tables '
      'of version 2 under the version 1 (review of the migration of version '
      '2, S1)', () async {
    final dir = keptFileOfVersion(1);
    final db = _WatchingTheVersion(
      NativeDatabase(databaseFile(dir), setup: configureConnection),
    );
    // Opening the file runs the migration from version 1, in one
    // transaction: the only one of this opening.
    await db.customSelect('SELECT 1').get();
    await db.close();
    expect(db.versionsInATransaction, ['1->$currentSchemaVersion']);
  });

  group('the rules of version 2 hold on a connection without foreign keys or '
      'recursive triggers', () {
    late Directory dir;
    late Seeded s;
    late raw.Database file;

    setUp(() async {
      dir = testFolder();
      final db = await openIn(dir);
      s = await seed(db);
      await db.close();
      file = raw.sqlite3.open(databaseFile(dir).path)
        ..execute('PRAGMA foreign_keys = OFF')
        ..execute('PRAGMA recursive_triggers = OFF');
      addTearDown(file.close);
    });

    void refused(String statement, String start, [List<Object?>? args]) {
      expect(
        () => file.execute(statement, args ?? const []),
        throwsA(
          isA<raw.SqliteException>().having(
            (e) => e.message,
            'message',
            startsWith(start),
          ),
        ),
        reason: statement,
      );
    }

    test('one installed cell per position: an insert, a move to the '
        'position, and a removal date cleared are refused; a removed cell '
        'at that position is not', () {
      refused(
        'INSERT INTO cells (unit_id, cell_type_id, position) '
            'VALUES (?, ?, 1)',
        'second installed cell',
        [s.unitId, s.cellTypeId],
      );
      file
        ..execute(
          'INSERT INTO cells (unit_id, cell_type_id, position, '
          "installation_date, removal_date) VALUES (?, ?, 1, '2025-01-01', "
          "'2025-12-31')",
          [s.unitId, s.cellTypeId],
        )
        ..execute(
          'INSERT INTO cells (unit_id, cell_type_id, position) '
          'VALUES (?, ?, 2)',
          [s.unitId, s.cellTypeId],
        );
      final removed = file
          .select('SELECT id FROM cells WHERE removal_date IS NOT NULL')
          .single['id'];
      refused(
        'UPDATE cells SET position = 1 WHERE position = 2',
        'second installed cell',
      );
      refused(
        'UPDATE cells SET removal_date = NULL WHERE id = ?',
        'second installed cell',
        [removed],
      );
    });

    test('the number of cells of a unit is held against its installed cells '
        'only: a removed fourth cell lets the unit go back to three, an '
        'installed one does not, and its removal date is not cleared on a '
        'unit of three', () {
      file
        ..execute('UPDATE units SET cell_count = 4 WHERE id = ?', [s.unitId])
        ..execute(
          'INSERT INTO cells (unit_id, cell_type_id, position) '
          'VALUES (?, ?, 4)',
          [s.unitId, s.cellTypeId],
        );
      refused(
        'UPDATE units SET cell_count = 3 WHERE id = ?',
        'unit has a cell beyond this number of cells',
        [s.unitId],
      );
      file
        ..execute(
          "UPDATE cells SET removal_date = '2026-01-05' WHERE "
          'position = 4',
        )
        ..execute('UPDATE units SET cell_count = 3 WHERE id = ?', [s.unitId]);
      refused(
        'UPDATE cells SET removal_date = NULL WHERE position = 4',
        'cell position beyond the cells of its unit',
      );
    });

    test('a deleted unit leaves no default unit and no archive mark; a '
        'deleted cell leaves no remembered notification; no run starts on '
        'an archived unit', () {
      file
        ..execute(
          'INSERT INTO diver_settings (id, default_unit_id) VALUES (1, ?)',
          [s.unitId],
        )
        ..execute(
          'INSERT INTO cell_notifications (cell_id, level_key, nearing_start, '
          "state) VALUES (?, 'invented-level', '2026-11-01', 'scheduled')",
          [s.cellId],
        )
        ..execute(
          'INSERT INTO unit_archives (unit_id, archived_on) '
          "VALUES (?, '2026-01-03')",
          [s.unitId],
        );
      refused(
        'INSERT INTO runs (unit_id, definition_id, status, run_date, origin, '
            'definition_json, definition_key, cell_types_json, app_texts_json, '
            'altered, definition_origin, unit_cell_count, '
            'unit_hardware_options_json, started_at, last_changed_at) '
            "SELECT u.id, d.id, 'in_progress', '2026-01-04', 'app', d.body_json, "
            "d.definition_key, '[]', '{}', d.altered, d.origin, u.cell_count, "
            "'[\"invented-option\"]', 0, 0 FROM units u, checklist_definitions d",
        'archived unit',
      );
      file
        ..execute('DELETE FROM cells WHERE id = ?', [s.cellId])
        ..execute('DELETE FROM units WHERE id = ?', [s.unitId]);
      expect(file.select('SELECT * FROM cell_notifications'), isEmpty);
      expect(file.select('SELECT * FROM unit_archives'), isEmpty);
      expect(
        file
            .select('SELECT default_unit_id FROM diver_settings')
            .single['default_unit_id'],
        isNull,
      );
    });

    test('a run in progress keeps the copy of the cell types file it started '
        'with (decision D40 (h)): an update of it is refused', () async {
      file.close();
      final db = await openIn(dir);
      final run = await startInventedRun(db, s);
      await db.close();
      file = raw.sqlite3.open(databaseFile(dir).path);
      refused(
        "UPDATE runs SET cell_types_json = '[1]' WHERE id = ?",
        'run keeps its unit, its definition',
        [run],
      );
    });

    test('the settings hold one row, a name that is not empty, and Metric or '
        'Imperial only; a remembered notification is numbered from 1 to '
        '1999999999, the numbers from 2000000000 on being kept for the '
        'notifications that are not rows (decision D41 (f))', () {
      refused(
        'INSERT INTO diver_settings (id) VALUES (2)',
        'CHECK constraint failed',
      );
      refused(
        "INSERT INTO diver_settings (id, diver_name) VALUES (1, '')",
        'CHECK constraint failed',
      );
      refused(
        "INSERT INTO diver_settings (id, measurement_system) VALUES (1, 'x')",
        'CHECK constraint failed',
      );
      for (final id in [0, 2000000000, 2147483647, 2147483648]) {
        refused(
          'INSERT INTO cell_notifications (id, cell_id, level_key, '
              "nearing_start, state) VALUES (?, ?, 'k', '2026-11-01', "
              "'shown')",
          'CHECK constraint failed',
          [id, s.cellId],
        );
      }
      file.execute(
        'INSERT INTO cell_notifications (id, cell_id, level_key, '
        "nearing_start, state) VALUES (1999999999, ?, 'k', '2026-11-01', "
        "'shown')",
        [s.cellId],
      );
      // The next number that AUTOINCREMENT gives is kept: refused.
      refused(
        'INSERT INTO cell_notifications (cell_id, level_key, nearing_start, '
            "state) VALUES (?, 'k', '2026-11-02', 'shown')",
        'CHECK constraint failed',
        [s.cellId],
      );
      refused(
        'INSERT INTO cell_notifications (cell_id, level_key, nearing_start, '
            "state) VALUES (?, 'k', '2026-02-30', 'shown')",
        'CHECK constraint failed',
        [s.cellId],
      );
    });
  });
}
