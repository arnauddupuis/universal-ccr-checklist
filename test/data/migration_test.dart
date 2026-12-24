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

// Migrations of the database (docs/step-7/database.md, "Adding a schema
// version"). The plan, "Upgrades": "Every change of the schema is a migration
// with a test that upgrades a database holding completed and aborted runs,
// recreates the triggers and checks every hash." The hash of a closed run is
// checked through the layer (verifyClosedRunHashes), which asserts how many
// runs it checked.
//
// REQUIREMENTS.md, "Checklists":
// CHK-14 "Once a checklist is marked completed it is immutable: it can be
// neither modified nor deleted (in the first version at least)."
// CHK-37 "An aborted checklist is kept in the history and is immutable like a
// completed one."
// A migration must keep every row of a completed or aborted run as it was.
//
// The schema of each version is kept in drift_schemas/; tools/check.sh
// generates test/data/db/generated/ from it. A file of each version, written
// by the code of that version with a completed and an aborted run whose
// hashes that code stored, is kept in test/data/db/kept/ (written once by
// test/data/db/kept/kept_file_test.dart on request, never by a run of the
// tests).
// Every value is an invented TEST FIXTURE (db/support.dart).
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as raw;
import 'package:universal_ccr_checklist/data/db/app_database.dart';
import 'package:universal_ccr_checklist/data/db/drift_local_database.dart';
import 'package:universal_ccr_checklist/data/db/local_database.dart';
import 'package:universal_ccr_checklist/data/db/open_local_database.dart';
import 'package:universal_ccr_checklist/data/db/schema_upgrade.dart';
import 'package:universal_ccr_checklist/data/format/format_encoder.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart'
    show SourceKind;
import 'package:universal_ccr_checklist/data/seeding/frozen_copies.dart';

import 'db/generated/schema.dart';
import 'db/kept/kept_file_test.dart' show addRowsOfVersion2;
import 'db/run_hash_storage_test.dart' show readByTheDocument;
import 'db/support.dart';
import 'immutability_test.dart'
    show expectRefused, makeFixture, rawOpen, runTables;

/// The database of this version, seen as a next version whose migration
/// rebuilds the table `runs` the way docs/step-7/database.md says: what a
/// version 2 that changes a run table would do.
class _RebuildingRuns extends AppDriftDatabase {
  _RebuildingRuns(super.executor);

  @override
  int get schemaVersion => super.schemaVersion + 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) => upgradeSchema(this, () async {
      await rebuildTable(m, runs);
      await recreateTriggersAndViews(m);
    }),
  );
}

/// Every row of every table of the file [file], and the text of every
/// trigger, view and index, in a stable order.
Map<String, List<String>> snapshot(File file) {
  final db = raw.sqlite3.open(file.path);
  try {
    final tables = [
      for (final r in db.select(
        "SELECT name FROM sqlite_master WHERE type = 'table' "
        "AND name NOT LIKE 'sqlite_%' ORDER BY name",
      ))
        r['name'] as String,
    ];
    return {
      for (final t in tables)
        t: [
          for (final r in db.select('SELECT * FROM "$t" ORDER BY rowid'))
            '${r.values}',
        ],
      'schema': [
        for (final r in db.select(
          'SELECT type, name, sql FROM sqlite_master '
          "WHERE type IN ('trigger', 'view', 'index') AND sql IS NOT NULL "
          'ORDER BY type, name',
        ))
          '${r['type']} ${r['name']}: ${r['sql']}',
      ],
    };
  } finally {
    db.close();
  }
}

/// Expects every completed and aborted run of [db] to match its hash, and
/// [closedRuns] of them to be checked.
Future<void> expectEveryHashMatches(LocalDatabase db, int closedRuns) async {
  final report = await db.verifyClosedRunHashes();
  expect(report.checkedRuns, closedRuns);
  expect(report.mismatches, isEmpty);
}

/// The kept file of version [version]: a completed, an aborted and an open
/// run, each with answers, values and warnings, written by the code of that
/// version, which also stored the hashes (docs/step-7/database.md, "Adding a
/// schema version"). Copied into a folder of the test, so that the kept file
/// itself is never opened. Fails when no file is kept for [version].
Directory keptFileOfVersion(int version) {
  final kept = File('test/data/db/kept/closed_runs_v$version.sqlite');
  if (!kept.existsSync()) {
    fail(
      'no kept file of version $version: write it with the code of that '
      'version (docs/step-7/database.md, "Adding a schema version")',
    );
  }
  final dir = testFolder();
  kept.copySync(databaseFile(dir).path);
  return dir;
}

/// The words that version 1 stores in the closed runs, by column: every one
/// of them must stand in the closed runs of the kept file, so that a later
/// version that reads one of them otherwise (a word renamed and not mapped
/// back in `_hashedRun`) fails the check of the hashes of the kept file
/// (docs/step-7/database.md, "The words of version 1"; review of part b,
/// database, M1).
const Map<String, Set<String>> wordsOfVersion1 = {
  'runs.status': {'completed', 'aborted'},
  'runs.origin': {'app', 'typed', 'scanned'},
  'runs.definition_origin': {'shipped', 'created', 'imported'},
  'answers.state': {'not_answered', 'passed', 'failed', 'skipped'},
  'answer_values.cell_technology': {'galvanic', 'solidState'},
  'recorded_warnings.level': {'info', 'warning', 'critical'},
  'recorded_warnings.limit_side': {'low', 'high'},
};

/// The columns of version 1 that store 0 or 1: both stand in the closed runs
/// of the kept file, so that a reader that reads one as the other fails the
/// check of the hashes.
const List<String> bitsOfVersion1 = [
  'runs.altered',
  'recorded_warnings.limit_number_raises_level',
  'recorded_warnings.limit_distance_raises_level',
  'recorded_warnings.limit_edited_by_user',
];

/// Expects every hashed field (the columns of the table "Fields of version
/// 1" of database.md) to hold a value in at least one row of each completed
/// and aborted run of [file], but the reason of an abort in a completed run,
/// which a CHECK keeps empty: a migration that loses any field of a closed
/// run then changes its hash. Not every row: a value is about a cell or a
/// battery, never both. Expects [statuses], the statuses of the closed runs
/// in the order of their identifiers.
///
/// Also expects the closed runs of a created definition to hold, where a
/// default could stand, a value that no default gives (review of the
/// corrections, N3): a migration that writes the default of such a field
/// then changes the hash too. And every word of [wordsOfVersion1] to stand
/// in the closed runs, beside a warning whose limit is a tolerance (review of
/// part b, database, M1 and S5).
void expectEveryHashedFieldHolds(
  File file, {
  List<String> statuses = const [
    'completed',
    'aborted',
    'completed',
    'aborted',
  ],
}) {
  final db = raw.sqlite3.open(file.path);
  try {
    final closed = db.select(
      "SELECT id, status FROM runs WHERE status IN ('completed', 'aborted') "
      'ORDER BY id',
    );
    expect(closed.map((r) => r['status']), statuses);
    final ids = closed.map((r) => r['id'] as int).join(', ');
    for (final run in closed) {
      final r = db.select(
        'SELECT altered, definition_origin, origin, cell_types_json, '
        'started_at, last_changed_at, '
        '(SELECT count(DISTINCT level) FROM recorded_warnings '
        '  WHERE run_id = runs.id) AS levels, '
        '(SELECT count(DISTINCT limit_side) FROM recorded_warnings '
        '  WHERE run_id = runs.id) AS sides '
        'FROM runs WHERE id = ?',
        [run['id']],
      ).single;
      final what = 'the ${run['status']} run ${run['id']}';
      expect(r['cell_types_json'], isNot('[]'), reason: what);
      expect(
        r['last_changed_at'],
        greaterThan(r['started_at'] as int),
        reason: '$what: closed after its start',
      );
      expect(r['levels'], greaterThan(1), reason: '$what: levels');
      expect(r['sides'], 2, reason: '$what: sides');
      if (r['definition_origin'] == 'created') {
        expect(r['altered'], 1, reason: '$what: altered');
        expect(r['origin'], isNot('app'), reason: what);
      }
    }
    expect(
      db
          .select(
            "SELECT count(*) AS n FROM runs WHERE definition_origin = 'created' "
            "AND altered = 1 AND origin <> 'app' AND id IN ($ids)",
          )
          .single['n'],
      2,
      reason: 'a completed and an aborted run hold no default (N3)',
    );
    for (final MapEntry(key: column, value: words) in wordsOfVersion1.entries) {
      final [table, name] = column.split('.');
      final key = table == 'runs' ? 'id' : 'run_id';
      final stored = {
        for (final row in db.select(
          'SELECT DISTINCT "$name" AS w FROM "$table" '
          'WHERE $key IN ($ids) AND "$name" IS NOT NULL',
        ))
          row['w'] as String,
      };
      expect(stored, words, reason: column);
    }
    for (final column in bitsOfVersion1) {
      final [table, name] = column.split('.');
      final key = table == 'runs' ? 'id' : 'run_id';
      expect(
        {
          for (final row in db.select(
            'SELECT DISTINCT "$name" AS b FROM "$table" '
            'WHERE $key IN ($ids) AND "$name" IS NOT NULL',
          ))
            row['b'] as int,
        },
        {0, 1},
        reason: column,
      );
    }
    expect(
      db
          .select(
            'SELECT count(*) AS n FROM recorded_warnings '
            'WHERE limit_distance_unscaled IS NOT NULL AND run_id IN ($ids)',
          )
          .single['n'],
      greaterThan(0),
      reason: 'a warning whose limit is a tolerance',
    );
    final columns = readByTheDocument();
    expect(columns, isNotEmpty);
    for (final run in closed) {
      for (final column in columns) {
        if (column == 'runs.abort_reason' && run['status'] == 'completed') {
          continue;
        }
        final [table, name] = column.split('.');
        final key = table == 'runs' ? 'id' : 'run_id';
        final filled = db.select(
          'SELECT count(*) AS n FROM "$table" WHERE $key = ? '
          'AND "$name" IS NOT NULL',
          [run['id']],
        );
        expect(
          filled.single['n'],
          greaterThan(0),
          reason: '$column is NULL in the ${run['status']} run ${run['id']}',
        );
      }
    }
  } finally {
    db.close();
  }
}

/// The names of the entries of [type] in the schema of the file [file].
List<String> schemaNames(File file, String type) {
  final db = raw.sqlite3.open(file.path);
  try {
    return [
      for (final r in db.select(
        'SELECT name FROM sqlite_master WHERE type = ? ORDER BY name',
        [type],
      ))
        r['name'] as String,
    ];
  } finally {
    db.close();
  }
}

/// The rows of `PRAGMA foreign_key_check` in the file [file].
int brokenForeignKeys(File file) {
  final db = raw.sqlite3.open(file.path);
  try {
    return db.select('PRAGMA foreign_key_check').length;
  } finally {
    db.close();
  }
}

/// Expects the rows of version 2 that the kept file of version 2 holds
/// beside its runs (`addRowsOfVersion2` of kept/kept_file_test.dart) to
/// stand in [file]: the settings of the diver's data, the archived unit that
/// went back to 3 cells with a removed fourth cell and a changed first one,
/// and a notification scheduled and one shown.
void expectRowsOfVersion2(File file) {
  final db = raw.sqlite3.open(file.path);
  try {
    final settings = db.select('SELECT * FROM diver_settings').single;
    expect(settings['diver_name'], 'Invented diver');
    expect(settings['measurement_system'], 'imperial');
    expect(settings['default_unit_id'], isA<int>());
    final archived = db
        .select(
          'SELECT u.id, u.cell_count, a.archived_on FROM units u '
          'JOIN unit_archives a ON a.unit_id = u.id',
        )
        .single;
    expect(archived['cell_count'], 3);
    expect(archived['archived_on'], '2026-01-01');
    expect(archived['id'], isNot(settings['default_unit_id']));
    expect(
      [
        for (final r in db.select(
          'SELECT position, installation_date, removal_date FROM cells '
          'WHERE unit_id = ? ORDER BY position, id',
          [archived['id']],
        ))
          '${r['position']} ${r['installation_date']} ${r['removal_date']}',
      ],
      [
        '1 2025-10-01 2025-12-01',
        '1 2025-12-01 null',
        '4 2025-10-01 2025-11-01',
      ],
    );
    expect(
      [
        for (final r in db.select(
          'SELECT level_key, nearing_start, state FROM cell_notifications '
          'ORDER BY id',
        ))
          '${r['level_key']} ${r['nearing_start']} ${r['state']}',
      ],
      [
        'invented-level 2026-11-01 scheduled',
        'invented-other-level 2026-06-01 shown',
      ],
    );
  } finally {
    db.close();
  }
}

/// Each of the [count] closed runs of [db] is read from its own row, through
/// the one entry point of a model file, with the files it froze
/// (docs/step-7/seeding.md, "What a run freezes"), and each of its three
/// frozen copies is encoded again to the same bytes (decision D31: a later
/// decoder reads what a build wrote, and reads it the same; decision D50
/// (d)).
Future<void> expectEveryClosedRunDecodes(LocalDatabase db, int count) async {
  final closed = [
    for (final unit in await db.units())
      for (final run in await db.runsOf(unit.id))
        if (run.status != RunStatus.inProgress) run,
  ];
  expect(closed, hasLength(count));
  for (final run in closed) {
    final frozen = decodeFrozenRun(run);
    expect(frozen.list.id, run.definitionKey);
    expect(
      frozen.cellTypes.levels.any(
        (l) => l.limit.sources.any((s) => s.kind == SourceKind.user),
      ),
      isTrue,
      reason: 'a level the user edited, marked as edited',
    );
    for (final (what, again, kept) in [
      (
        'checklist',
        formatJsonText(encodeModelFile(frozen.model.file)),
        run.definitionJson,
      ),
      (
        'cell types',
        formatJsonText(encodeCellTypesFile(frozen.cellTypes)),
        run.cellTypesJson,
      ),
      (
        'application texts',
        formatJsonText(encodeAppTextsFile(frozen.appTexts)),
        run.appTextsJson,
      ),
    ]) {
      expect(
        utf8.encode(again),
        utf8.encode(kept),
        reason: 'the frozen $what of run ${run.id}, encoded again',
      );
    }
  }
}

void main() {
  final verifier = SchemaVerifier(GeneratedHelper());

  test('a schema is kept for every version up to the current one', () {
    final db = AppDriftDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final current = db.schemaVersion;
    expect(GeneratedHelper.versions, [for (var v = 1; v <= current; v++) v]);
  });

  for (final version in GeneratedHelper.versions) {
    test('a database of version $version upgrades to the current schema, '
        'triggers included', () async {
      final schema = await verifier.schemaAt(version);
      final db = AppDriftDatabase(schema.newConnection());
      await verifier.migrateAndValidate(db, db.schemaVersion);
      await db.close();
    });

    test('CHK-37 the kept file of version $version, holding completed and '
        'aborted runs whose hashes the code of version $version stored, '
        'upgrades to the current schema: every hashed field still holds a '
        'value, every word of version 1 stands in them, and the hash of every '
        'closed run, never computed again, still matches', () async {
      final dir = keptFileOfVersion(version);
      final file = databaseFile(dir);
      final before = raw.sqlite3.open(file.path);
      expect(before.userVersion, version);
      before.close();
      // Opening the file runs the migration from its version. The hash is
      // the check of the content: the columns may differ between versions.
      final db = await openIn(dir);
      await expectEveryHashMatches(db, 4);
      await expectEveryClosedRunDecodes(db, 4);
      await db.close();
      expectEveryHashedFieldHolds(file);
      if (version >= 2) expectRowsOfVersion2(file);
      final drift = AppDriftDatabase(
        NativeDatabase(file, setup: configureConnection),
      );
      await drift.validateDatabaseSchema();
      final rawFile = raw.sqlite3.open(file.path);
      expect(rawFile.userVersion, drift.schemaVersion);
      rawFile.close();
      await drift.close();
    });
  }

  test('the rows of version 2 that the kept file of version 2 holds beside '
      'its runs are written by the layer of this version as the kept file '
      'holds them', () async {
    final f = await makeFixture();
    await addRowsOfVersion2(f);
    expectRowsOfVersion2(databaseFile(f.dir));
    final db = await openIn(f.dir);
    await expectEveryHashMatches(db, 4);
    await db.close();
  });

  test('CHK-14 CHK-37 a database of the current version holding a completed '
      'and an aborted run is reopened with its runs, its schema and its '
      'triggers', () async {
    final dir = testFolder();
    var db = await openIn(dir);
    final s = await seed(db);
    final completed = await closedRun(db, s, aborted: false);
    final aborted = await closedRun(db, s, aborted: true);
    final before = snapshot(databaseFile(dir));
    await db.close();

    final file = raw.sqlite3.open(databaseFile(dir).path);
    expect(file.userVersion, currentSchemaVersion);
    file.close();

    // The schema of the file is the one drift expects.
    final drift = AppDriftDatabase(
      NativeDatabase(databaseFile(dir), setup: configureConnection),
    );
    await drift.validateDatabaseSchema();
    await drift.close();

    db = await openIn(dir);
    expect((await db.run(completed))!.status, RunStatus.completed);
    expect((await db.run(aborted))!.status, RunStatus.aborted);
    await expectEveryHashMatches(db, 2);
    for (final id in [completed, aborted]) {
      await expectLater(db.cancelRun(id), throwsA(isA<ClosedRunException>()));
    }
    await db.close();
    expect(snapshot(databaseFile(dir)), before);
  });

  test('CHK-14 CHK-37 a migration that rebuilds the table runs, through '
      "drift's own upgrade, keeps every row of every run table, every "
      'trigger, the view and the indexes, and sets the foreign keys on '
      'again', () async {
    final f = await makeFixture();
    final file = databaseFile(f.dir);
    expectEveryHashedFieldHolds(file);
    final before = snapshot(file);
    expect(before['runs'], hasLength(5));
    expect(before['answer_values'], isNotEmpty);
    expect(before['recorded_warnings'], isNotEmpty);
    expect(
      before['schema']!.where((s) => s.startsWith('view battery_values')),
      hasLength(1),
    );

    // The first page of the table in the file: a table built again (created
    // beside the old one, which is then dropped) starts on another page.
    int rootPage() {
      final db = raw.sqlite3.open(file.path);
      try {
        return db
                .select(
                  "SELECT rootpage FROM sqlite_master WHERE name = 'runs'",
                )
                .single['rootpage']
            as int;
      } finally {
        db.close();
      }
    }

    final runsBefore = rootPage();
    final upgraded = _RebuildingRuns(
      NativeDatabase(file, setup: configureConnection),
    );
    // Opening the file runs the migration from the current version.
    final foreignKeys = await upgraded
        .customSelect('PRAGMA foreign_keys')
        .getSingle();
    expect(foreignKeys.data.values.single, 1);
    // The table was really built again: drift's copy is gone, its schema is
    // the one drift expects.
    final leftovers = await upgraded
        .customSelect(
          "SELECT name FROM sqlite_master WHERE name LIKE 'tmp_for_copy_%'",
        )
        .get();
    expect(leftovers, isEmpty);
    await upgraded.validateDatabaseSchema();
    // Every closed run still matches its hash, read through the layer on
    // the rebuilt table.
    final layer = DriftLocalDatabase(upgraded);
    await expectEveryHashMatches(layer, 4);
    await layer.close();
    expectEveryHashedFieldHolds(file);

    // drift wrote the table again, under its own name.
    expect(rootPage(), isNot(runsBefore));
    final rawFile = raw.sqlite3.open(file.path);
    expect(rawFile.userVersion, currentSchemaVersion + 1);
    expect(rawFile.select('PRAGMA foreign_key_check'), isEmpty);
    rawFile.close();
    expect(snapshot(file), before);

    // The triggers refuse a change again (the file is now of the next
    // version, which the code of this version does not open).
    final db = rawOpen(f.dir);
    for (final id in [f.completed, f.aborted]) {
      for (final t in runTables(db)) {
        final key = t == 'runs' ? 'id' : 'run_id';
        expectRefused(db, 'DELETE FROM "$t" WHERE $key = ?', [id]);
      }
      expectRefused(db, "UPDATE runs SET notes = 'changed' WHERE id = ?", [id]);
    }
    expect(snapshot(file), before);
  });

  test('CHK-14 CHK-37 a migration that leaves a row pointing to nothing is '
      'rolled back: no row of any table changed, nothing points to nothing, '
      'and the foreign keys are on again', () async {
    final f = await makeFixture();
    final file = databaseFile(f.dir);
    final before = snapshot(file);
    expect(before['model_cell_counts'], isNotEmpty);
    expect(brokenForeignKeys(file), 0);
    final db = AppDriftDatabase(
      NativeDatabase(file, setup: configureConnection),
    );
    await expectLater(
      upgradeSchema(db, () async {
        await rebuildTable(db.createMigrator(), db.runs);
        await recreateTriggersAndViews(db.createMigrator());
        // The numbers of cells that the unit of the closed runs points to.
        // (Not the unit, the definition, the cell or its type: their
        // triggers refuse it before the foreign key check could see it.)
        await db.customStatement('DELETE FROM model_cell_counts');
      }),
      throwsA(
        isA<StateError>().having(
          (e) => e.message,
          'message',
          contains('point to nothing'),
        ),
      ),
    );
    final foreignKeys = await db
        .customSelect('PRAGMA foreign_keys')
        .getSingle();
    expect(foreignKeys.data.values.single, 1);
    await db.close();
    expect(brokenForeignKeys(file), 0);
    expect(snapshot(file), before);
  });

  test('a row that pointed to nothing before the migration is not the '
      "migration's doing: the migration goes on and keeps it; one that the "
      'migration itself leaves pointing to nothing still rolls it back, also '
      'in the table of the older one', () async {
    final f = await makeFixture();
    final file = databaseFile(f.dir);
    final tool = raw.sqlite3.open(file.path);
    // A unit with a cell, that a step below deletes; made first, so that the
    // unit deleted by the tool keeps the highest identifier and no new row
    // takes it again.
    tool.execute(
      'INSERT INTO units (model_id, name, cell_count) '
      "SELECT model_id, 'Invented unit deleted by a step', cell_count "
      'FROM units ORDER BY id LIMIT 1',
    );
    final deletedByAStep = tool.lastInsertRowId;
    // A cell of a unit deleted by a tool with the foreign keys off.
    tool
      ..execute(
        'INSERT INTO cells (unit_id, cell_type_id, position) '
        'SELECT ?, id, 1 FROM cell_types ORDER BY id LIMIT 1',
        [deletedByAStep],
      )
      ..execute(
        'INSERT INTO units (model_id, name, cell_count) '
        "SELECT model_id, 'Invented unit deleted by a tool', cell_count "
        'FROM units ORDER BY id LIMIT 1',
      )
      ..execute(
        'INSERT INTO cells (unit_id, cell_type_id, position) '
        'SELECT ?, id, 1 FROM cell_types ORDER BY id LIMIT 1',
        [tool.lastInsertRowId],
      )
      ..execute('DELETE FROM units WHERE id = (SELECT max(id) FROM units)')
      ..close();
    expect(brokenForeignKeys(file), 1);
    final before = snapshot(file);
    final db = AppDriftDatabase(
      NativeDatabase(file, setup: configureConnection),
    );
    await expectLater(
      upgradeSchema(db, () async {
        await db.customStatement('DELETE FROM model_cell_counts');
      }),
      throwsA(
        isA<StateError>().having(
          (e) => e.message,
          'message',
          contains('point to nothing'),
        ),
      ),
    );
    expect(snapshot(file), before);
    // A row that the migration breaks in the same table as the row that
    // already pointed to nothing, pointing to the same table: still
    // stopped (review of the corrections, migration and schema, S1: the
    // rows already broken are known by their row, not by their table).
    await expectLater(
      upgradeSchema(db, () async {
        await db.customStatement('DELETE FROM units WHERE id = ?', [
          deletedByAStep,
        ]);
      }),
      throwsA(
        isA<StateError>().having(
          (e) => e.message,
          'message',
          allOf(contains('point to nothing'), contains('cells')),
        ),
      ),
    );
    expect(snapshot(file), before);
    await upgradeSchema(db, () async {
      await rebuildTable(db.createMigrator(), db.runs);
      await recreateTriggersAndViews(db.createMigrator());
    });
    await db.close();
    expect(brokenForeignKeys(file), 1);
    expect(snapshot(file), before);
  });

  test('CHK-14 CHK-37 a migration whose step fails in the middle, after a '
      'table was rebuilt, is rolled back: the view, every trigger and every '
      'row of every table are still there, and the foreign keys are on '
      'again', () async {
    final f = await makeFixture();
    final file = databaseFile(f.dir);
    final before = snapshot(file);
    final triggers = schemaNames(file, 'trigger');
    expect(triggers, isNotEmpty);
    expect(schemaNames(file, 'view'), ['battery_values']);
    final db = AppDriftDatabase(
      NativeDatabase(file, setup: configureConnection),
    );
    await expectLater(
      upgradeSchema(db, () async {
        await rebuildTable(db.createMigrator(), db.runs);
        throw StateError('an invented step that fails');
      }),
      throwsA(
        isA<StateError>().having(
          (e) => e.message,
          'message',
          'an invented step that fails',
        ),
      ),
    );
    final foreignKeys = await db
        .customSelect('PRAGMA foreign_keys')
        .getSingle();
    expect(foreignKeys.data.values.single, 1);
    await db.close();
    expect(schemaNames(file, 'view'), ['battery_values']);
    expect(schemaNames(file, 'trigger'), triggers);
    expect(schemaNames(file, 'table'), isNot(contains('tmp_for_copy_runs')));
    expect(brokenForeignKeys(file), 0);
    expect(snapshot(file), before);
  });

  test('a migration cannot run inside a transaction, where the foreign keys '
      'cannot be turned off', () async {
    final f = await makeFixture();
    final file = databaseFile(f.dir);
    final db = AppDriftDatabase(
      NativeDatabase(file, setup: configureConnection),
    );
    await expectLater(
      db.transaction(() => upgradeSchema(db, () async {})),
      throwsA(
        isA<StateError>().having(
          (e) => e.message,
          'message',
          contains('could not be turned off'),
        ),
      ),
    );
    final foreignKeys = await db
        .customSelect('PRAGMA foreign_keys')
        .getSingle();
    expect(foreignKeys.data.values.single, 1);
    await db.close();
  });
}
