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

// Immutability of completed and aborted runs, in the database itself.
//
// REQUIREMENTS.md, "Checklists":
// CHK-14 "Once a checklist is marked completed it is immutable: it can be
// neither modified nor deleted (in the first version at least)."
// CHK-37 "An aborted checklist is kept in the history and is immutable like a
// completed one."
// The one exception, REQUIREMENTS.md, "Backup and sharing": "An import
// replaces everything, completed checklists included: it is the one accepted
// exception to "neither modified nor deleted"." The plan settles how
// ("Upgrades"): the whole file is replaced, "so the triggers need no bypass".
// So these tests also prove that the layer has no bypass.
//
// The list of run tables is read from the schema itself, never written here.
// Every value is an invented TEST FIXTURE (db/support.dart).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as raw;
import 'package:universal_ccr_checklist/core/dates/calendar_date.dart';
import 'package:universal_ccr_checklist/core/numbers/exact_decimal.dart';
import 'package:universal_ccr_checklist/data/db/local_database.dart';

import 'package:universal_ccr_checklist/data/seeding/frozen_copies.dart';
import 'package:universal_ccr_checklist/data/seeding/shipped_content.dart';

import 'db/support.dart';
import 'seeding/support.dart'
    show fileText, inventedFiles, sealedModelJson, userModelJson;

const _closed = ['completed', 'aborted'];
const _marker = 'closed run is immutable';

/// The columns that hold a key of a run table: a table that has one of them
/// is a run table, whether the column is declared as a foreign key or not.
const _runKeyColumns = {'run_id', 'answer_id', 'answer_value_id'};

/// Every table of [db].
List<String> tablesOf(raw.Database db) => [
  for (final row in db.select(
    "SELECT name FROM sqlite_master WHERE type = 'table' "
    "AND name NOT LIKE 'sqlite_%'",
  ))
    row['name'] as String,
];

/// The tables whose rows belong to a run: `runs`, every table that has a
/// foreign key to one of them, and every table that has a column holding the
/// key of a run, an answer or a value, found in the schema of [db].
Set<String> runTables(raw.Database db) {
  final tables = tablesOf(db);
  final found = {
    'runs',
    for (final t in tables)
      if (columnsOf(db, t).any(_runKeyColumns.contains)) t,
  };
  var grew = true;
  while (grew) {
    grew = false;
    for (final t in tables) {
      if (found.contains(t)) continue;
      final parents = db
          .select('PRAGMA foreign_key_list("$t")')
          .map((r) => r['table'] as String);
      if (parents.any(found.contains)) {
        found.add(t);
        grew = true;
      }
    }
  }
  return found;
}

/// The columns of [table].
List<String> columnsOf(raw.Database db, String table) => [
  for (final r in db.select('PRAGMA table_info("$table")')) r['name'] as String,
];

/// Each column `table.column` that holds the key of a run, an answer or a
/// value but is not a foreign key, so that nothing ties its row to its run.
List<String> undeclaredRunKeys(raw.Database db) => [
  for (final t in tablesOf(db)..sort())
    for (final c in columnsOf(db, t).where(_runKeyColumns.contains))
      if (!db
          .select('PRAGMA foreign_key_list("$t")')
          .any((fk) => fk['from'] == c))
        '$t.$c',
];

/// [sql] with its spaces collapsed, and written the way drift writes it
/// back, so that two texts of the same trigger compare equal.
String normalizedSql(String sql) => sql
    .replaceAll(RegExp(r'\s+'), ' ')
    .replaceAll(RegExp(r'RAISE\s*\(', caseSensitive: false), 'RAISE(')
    .replaceAll(RegExp(r';\s*END$', caseSensitive: false), '; END')
    .replaceAllMapped(
      RegExp(r'\b(FROM|JOIN) (\w+) AS (\w+)\b'),
      (m) => '${m[1]} ${m[2]} ${m[3]}',
    )
    .trim();

/// [expression] split on [operator] (` OR ` or ` AND `) where it is not
/// inside parentheses or quotes.
List<String> splitTopLevel(String expression, String operator) {
  final parts = <String>[];
  var depth = 0;
  var quoted = false;
  var start = 0;
  for (var i = 0; i < expression.length; i++) {
    final c = expression[i];
    if (c == "'") quoted = !quoted;
    if (quoted) continue;
    if (c == '(') depth++;
    if (c == ')') depth--;
    if (depth == 0 && expression.startsWith(operator, i)) {
      parts.add(expression.substring(start, i).trim());
      start = i + operator.length;
    }
  }
  parts.add(expression.substring(start).trim());
  return parts;
}

/// The condition that the trigger of [event] on [table] must hold first: the
/// row belongs to a completed or an aborted run.
String closedCondition(String table, String event) {
  const closed = "IN ('completed', 'aborted')";
  final row = event == 'INSERT' ? 'NEW' : 'OLD';
  if (table != 'runs') {
    return '(SELECT status FROM runs WHERE id = $row.run_id) $closed';
  }
  return event == 'INSERT'
      ? 'EXISTS (SELECT 1 FROM runs x WHERE x.id = NEW.id AND x.status $closed)'
      : 'OLD.status $closed';
}

/// Whether [sql] is a trigger that refuses every [event] on [table] for a
/// row of a completed or an aborted run: `BEFORE event ON table`, for every
/// row and every column; a WHEN whose first condition is [closedCondition],
/// joined to the others by top-level OR only (so that nothing can make it
/// false while the run is closed); and a body that only raises the marker.
bool refusesClosed(String sql, String table, String event) {
  final match = RegExp(
    '^CREATE TRIGGER (\\w+) BEFORE $event ON "?$table"? '
    r'(?:FOR EACH ROW )?WHEN (.*) BEGIN (.*) END$',
  ).firstMatch(normalizedSql(sql));
  if (match == null) return false;
  final when = match[2]!;
  final body = match[3]!;
  return splitTopLevel(when, ' AND ').length == 1 &&
      splitTopLevel(when, ' OR ').first == closedCondition(table, event) &&
      body == "SELECT RAISE(ABORT, '$_marker: $table');";
}

/// Each run table and event that has no trigger refusing it on a completed
/// or an aborted run, as `table BEFORE EVENT`.
List<String> missingTriggers(raw.Database db) {
  final missing = <String>[];
  for (final t in runTables(db).toList()..sort()) {
    final triggers = db
        .select(
          "SELECT sql FROM sqlite_master WHERE type = 'trigger' "
          'AND tbl_name = ?',
          [t],
        )
        .map((r) => r['sql'] as String)
        .where((sql) => sql.contains(_marker))
        .toList();
    for (final event in ['INSERT', 'UPDATE', 'DELETE']) {
      final found = triggers.where((sql) => refusesClosed(sql, t, event));
      if (found.length != 1) missing.add('$t BEFORE $event');
    }
  }
  return missing;
}

/// Runs [statement] and ignores a refusal: what matters is that no row of a
/// closed run changes.
void attempt(raw.Database db, String statement, List<Object?> args) {
  try {
    db.execute(statement, args);
  } on raw.SqliteException {
    // Refused: fine.
  }
}

/// Every row of every run table that belongs to a closed run, as text.
String closedContent(raw.Database db, Set<String> tables) {
  final out = StringBuffer();
  for (final t in tables.toList()..sort()) {
    final key = t == 'runs' ? 'id' : 'run_id';
    final rows = db.select(
      'SELECT * FROM "$t" WHERE $key IN '
      "(SELECT id FROM runs WHERE status IN ('completed', 'aborted')) "
      'ORDER BY rowid',
    );
    for (final r in rows) {
      out.writeln('$t ${r.values}');
    }
  }
  return out.toString();
}

/// Expects [statement] to be refused by a trigger of immutability.
void expectRefused(raw.Database db, String statement, [List<Object?>? args]) {
  expect(
    () => db.execute(statement, args ?? const []),
    throwsA(
      isA<raw.SqliteException>().having(
        (e) => e.message,
        'message',
        contains(_marker),
      ),
    ),
    reason: statement,
  );
}

class RunsFixture {
  RunsFixture(
    this.dir,
    this.s,
    this.completed,
    this.aborted,
    this.open,
    this.closedRunsDefinitionId, {
    required this.scanned,
    required this.app,
  });
  final Directory dir;
  final Seeded s;
  final int completed;
  final int aborted;

  /// A completed run scanned from paper, of an imported definition, with a
  /// value about a cell of a solid state type.
  final int scanned;

  /// An aborted run made in the application, of a shipped definition.
  final int app;

  /// Every closed run.
  List<int> get closed => [completed, aborted, scanned, app];

  /// The run in progress, of the shipped definition `s.definitionId`.
  final int open;

  /// The created, altered definition that the completed and the aborted
  /// runs run (copied from `s.definitionId`).
  final int closedRunsDefinitionId;
}

/// A database file with four closed runs and a run in progress, each with
/// answers, values and warnings. Closed afterwards. The kept file of the
/// schema is this file (db/kept/kept_file_test.dart).
///
/// The completed and the aborted runs hold no default value where a default
/// could stand (review of the corrections, N3): they run a created
/// definition that the user altered from the shipped one, they are typed
/// from paper with a copy of the levels that is not empty (`closedRun`), and
/// the clock of the database moves one invented second at each reading, so
/// that each run closes after it started.
///
/// Together the closed runs hold every word that version 1 stores (review of
/// part b, database, M1): the states of an answer, the levels of a warning
/// and its two sides, a warning whose limit is a tolerance, the three
/// origins of a run (typed, scanned, app) and of a definition (created,
/// imported, shipped), the kinds of a cell (a value about a galvanic cell
/// and one about a solid state cell). Every closed run reads from its own
/// row.
Future<RunsFixture> makeFixture() async {
  final dir = testFolder();
  var seconds = 0;
  final db = await openLocalDatabaseAt(
    dir,
    () => fixedNow().add(Duration(seconds: seconds++)),
  );
  final s = await seed(db);
  final solidType = await db.addCellType(
    typeKey: 'invented-solid-type',
    technology: CellTechnology.solidState,
    levels: const [],
  );
  final solidCell = await db.addCell(
    NewCell(unitId: s.unitId, cellTypeId: solidType, position: 2),
  );
  // The closed runs can be read from their own rows (docs/step-7/seeding.md,
  // "What a run freezes"): a created model file of a user as the body of
  // their definition, and the invented cell types and texts files as they
  // apply after the user edited a level.
  final created = await db.addDefinition(
    NewDefinition(
      modelId: s.modelId,
      definitionKey: 'mini.L1',
      version: '1',
      kind: DefinitionKind.checklist,
      origin: Origin.created,
      altered: true,
      copiedFromId: s.definitionId,
      bodyJson: fileText(userModelJson()),
    ),
  );
  final copies = frozenCopiesOf(
    decodeShippedFiles(inventedFiles(models: const {})),
    [
      CellTypeLevel(
        levelKey: 'cell-types.LV1',
        scope: LevelScope.type,
        cellTypeId: 1,
        quantity: 'millivoltsInAir',
        // Only its number differs from the invented LV1 (info, low, the
        // number does not raise the level): an edit applies only so
        // (decision D41 (d)).
        limit: BoundLevel(
          level: WarningLevel.info,
          side: LimitSide.low,
          numberRaisesLevel: false,
          value: ExactDecimal.parse('8.25'),
          unit: 'mV',
        ),
        edited: true,
      ),
    ],
    // The edit is made for the cell type of LV1 in the invented file.
    [
      CellTypeRow(
        id: 1,
        typeKey: 'cell-types.CT1',
        technology: CellTechnology.galvanic,
        retired: false,
        levels: const [],
      ),
    ],
  );
  // The same model file of the user, imported; and a shipped model file, as
  // an older version of a shipped list (version 0: the invented shipped
  // files ship the version 1 of it, so that seeding them over this file
  // retires it and writes nothing over it).
  final imported = await db.addDefinition(
    NewDefinition(
      modelId: s.modelId,
      definitionKey: 'mini.L1',
      version: '1',
      kind: DefinitionKind.checklist,
      origin: Origin.imported,
      bodyJson: fileText(userModelJson()),
    ),
  );
  final shipped = await db.addDefinition(
    NewDefinition(
      modelId: s.modelId,
      definitionKey: 'mini.L1',
      version: '0',
      kind: DefinitionKind.checklist,
      origin: Origin.shipped,
      bodyJson: fileText(sealedModelJson()),
    ),
  );
  Future<int> closed({
    required bool aborted,
    required int definitionId,
    RunOrigin origin = RunOrigin.typed,
    int? solidStateCellId,
  }) => closedRun(
    db,
    s,
    aborted: aborted,
    definitionId: definitionId,
    cellTypesJson: copies.cellTypesJson,
    appTextsJson: copies.appTextsJson,
    origin: origin,
    solidStateCellId: solidStateCellId,
  );
  final completed = await closed(aborted: false, definitionId: created);
  final aborted = await closed(aborted: true, definitionId: created);
  final scanned = await closed(
    aborted: false,
    definitionId: imported,
    origin: RunOrigin.scanned,
    solidStateCellId: solidCell,
  );
  final app = await closed(
    aborted: true,
    definitionId: shipped,
    origin: RunOrigin.app,
  );
  final open = await startInventedRun(db, s);
  await db.saveStepState(open, 'invented.R1', StepState.passed);
  final v = await db.saveValue(
    open,
    'invented.R1',
    'mv-air',
    subject: CellSubject(s.cellId),
    number: ExactDecimal.parse('9.10'),
  );
  await db.recordWarning(
    NewWarning(
      runId: open,
      level: WarningLevel.info,
      cause: 'invented-cause',
      answerValueId: v,
    ),
  );
  await db.close();
  return RunsFixture(
    dir,
    s,
    completed,
    aborted,
    open,
    created,
    scanned: scanned,
    app: app,
  );
}

raw.Database rawOpen(Directory dir) {
  final db = raw.sqlite3.open(databaseFile(dir).path);
  addTearDown(db.close);
  return db;
}

void main() {
  test('the run tables are found from the schema, each with its run_id, and '
      'every key of a run, an answer or a value is a foreign key', () async {
    final f = await makeFixture();
    final db = rawOpen(f.dir);
    final tables = runTables(db);
    // Not the list: a sanity check that the search follows the foreign keys.
    expect(tables, containsAll(['runs', 'answers', 'answer_values']));
    expect(tables.length, greaterThan(3));
    for (final t in tables.where((t) => t != 'runs')) {
      expect(columnsOf(db, t), contains('run_id'), reason: t);
    }
    expect(undeclaredRunKeys(db), isEmpty);
  });

  test('a table with a run_id that is not a foreign key is a run table, and '
      'fails the checks', () async {
    final f = await makeFixture();
    final db = rawOpen(f.dir)
      ..execute(
        'CREATE TABLE invented_photos (id INTEGER PRIMARY KEY, '
        'run_id INTEGER NOT NULL, data TEXT) STRICT',
      )
      ..execute(
        'CREATE TABLE invented_notes (id INTEGER PRIMARY KEY, '
        'answer_id INTEGER, data TEXT) STRICT',
      );
    expect(runTables(db), containsAll(['invented_photos', 'invented_notes']));
    expect(undeclaredRunKeys(db), [
      'invented_notes.answer_id',
      'invented_photos.run_id',
    ]);
    expect(missingTriggers(db), contains('invented_photos BEFORE INSERT'));
  });

  test(
    'CHK-14 CHK-37 every run table has a trigger that refuses each of insert, '
    'update and delete on a completed or an aborted run',
    () async {
      final f = await makeFixture();
      expect(missingTriggers(rawOpen(f.dir)), isEmpty);
    },
  );

  test('the check of the triggers reads the WHEN clause: a trigger that a '
      'condition joined by AND, or a narrower event, can keep from firing is '
      'not one', () async {
    final f = await makeFixture();
    final db = rawOpen(f.dir)
      ..execute('DROP TRIGGER runs_closed_no_update')
      ..execute(
        'CREATE TRIGGER runs_closed_no_update BEFORE UPDATE ON runs '
        "WHEN 0 AND OLD.status IN ('completed', 'aborted') BEGIN "
        "SELECT RAISE(ABORT, 'closed run is immutable: runs'); END",
      )
      ..execute('DROP TRIGGER answers_closed_no_update')
      ..execute(
        'CREATE TRIGGER answers_closed_no_update BEFORE UPDATE ON answers '
        "WHEN NEW.state = 'x' AND (SELECT status FROM runs WHERE id = "
        "OLD.run_id) IN ('completed', 'aborted') BEGIN "
        "SELECT RAISE(ABORT, 'closed run is immutable: answers'); END",
      )
      ..execute('DROP TRIGGER answer_values_closed_no_delete')
      ..execute(
        'CREATE TRIGGER answer_values_closed_no_delete BEFORE DELETE ON '
        "answer_values WHEN (SELECT status FROM runs WHERE id = OLD.run_id) "
        "IN ('completed') BEGIN "
        "SELECT RAISE(ABORT, 'closed run is immutable: answer_values'); END",
      )
      ..execute('DROP TRIGGER recorded_warnings_closed_no_update')
      ..execute(
        'CREATE TRIGGER recorded_warnings_closed_no_update BEFORE UPDATE OF '
        'level ON recorded_warnings WHEN (SELECT status FROM runs WHERE id = '
        "OLD.run_id) IN ('completed', 'aborted') BEGIN "
        "SELECT RAISE(ABORT, 'closed run is immutable: recorded_warnings'); "
        'END',
      );
    expect(missingTriggers(db), [
      'answer_values BEFORE DELETE',
      'answers BEFORE UPDATE',
      'recorded_warnings BEFORE UPDATE',
      'runs BEFORE UPDATE',
    ]);
    // The same text as the schema's, written by hand, passes.
    db
      ..execute('DROP TRIGGER runs_closed_no_update')
      ..execute(
        'CREATE TRIGGER runs_closed_no_update BEFORE UPDATE ON runs\n'
        "  WHEN OLD.status IN ('completed', 'aborted') OR 0\n"
        "BEGIN\n  SELECT RAISE(ABORT, 'closed run is immutable: runs');\nEND",
      );
    expect(missingTriggers(db), isNot(contains('runs BEFORE UPDATE')));
  });

  test(
    'the check of the triggers fails for a run table without its triggers',
    () async {
      final f = await makeFixture();
      final db = rawOpen(f.dir)
        ..execute(
          'CREATE TABLE invented_child (id INTEGER PRIMARY KEY, '
          'run_id INTEGER NOT NULL REFERENCES runs (id)) STRICT',
        )
        ..execute('DROP TRIGGER answers_closed_no_delete');
      expect(runTables(db), contains('invented_child'));
      expect(missingTriggers(db), [
        'answers BEFORE DELETE',
        'invented_child BEFORE INSERT',
        'invented_child BEFORE UPDATE',
        'invented_child BEFORE DELETE',
      ]);
    },
  );

  for (final recursive in [false, true]) {
    test('CHK-14 CHK-37 a statement from any connection (recursive triggers '
        '${recursive ? 'on' : 'off'}) cannot change, delete or replace a row of '
        'a completed or an aborted run', () async {
      final f = await makeFixture();
      final db = rawOpen(f.dir);
      db.execute('PRAGMA recursive_triggers = ${recursive ? 1 : 0}');
      final tables = runTables(db);
      final before = closedContent(db, tables);
      expect(before, isNotEmpty);
      for (final t in tables) {
        final key = t == 'runs' ? 'id' : 'run_id';
        final columns = columnsOf(db, t);
        final settable = columns.firstWhere((c) => c != 'id');
        for (final status in _closed) {
          final runId = status == 'completed' ? f.completed : f.aborted;
          final ids = [
            for (final r in db.select('SELECT id FROM "$t" WHERE $key = ?', [
              runId,
            ]))
              r['id'] as int,
          ];
          expect(ids, isNotEmpty, reason: '$t of a $status run');
          for (final id in ids) {
            expectRefused(
              db,
              'UPDATE "$t" SET "$settable" = "$settable" WHERE id = ?',
              [id],
            );
            expectRefused(db, 'DELETE FROM "$t" WHERE id = ?', [id]);
            expectRefused(
              db,
              'INSERT OR REPLACE INTO "$t" SELECT * FROM "$t" WHERE id = ?',
              [id],
            );
            expectRefused(
              db,
              'REPLACE INTO "$t" SELECT * FROM "$t" WHERE id = ?',
              [id],
            );
            // A row of the run in progress given the key of a closed row.
            final openId = db.select(
              'SELECT id FROM "$t" WHERE $key = ? LIMIT 1',
              [f.open],
            ).single['id'];
            expectRefused(
              db,
              'UPDATE OR REPLACE "$t" SET id = ? WHERE id = ?',
              [id, openId],
            );
            if (t != 'runs') {
              // A new row in a closed run, and a row moved into one.
              final others = columns.where((c) => c != 'id').join(', ');
              expectRefused(
                db,
                'INSERT INTO "$t" ($others) SELECT $others FROM "$t" '
                'WHERE id = ?',
                [id],
              );
              expectRefused(
                db,
                'UPDATE OR REPLACE "$t" SET run_id = ? WHERE id = ?',
                [runId, openId],
              );
              // A copy of the closed row in the run in progress, inserted or
              // written over a row of it: it collides on every unique key
              // that does not hold run_id.
              final copied = columns
                  .where((c) => c != 'id')
                  .map((c) => c == 'run_id' ? '?' : '"$c"')
                  .join(', ');
              attempt(
                db,
                'INSERT OR REPLACE INTO "$t" ($others) '
                'SELECT $copied FROM "$t" WHERE id = ?',
                [f.open, id],
              );
              attempt(
                db,
                'UPDATE OR REPLACE "$t" SET ($others) = '
                '(SELECT $copied FROM "$t" WHERE id = ?) WHERE id = ?',
                [f.open, id, openId],
              );
            }
          }
        }
        // The whole table at once.
        expectRefused(db, 'DELETE FROM "$t"');
      }
      expectRefused(db, "UPDATE runs SET status = 'in_progress'");
      expect(closedContent(db, tables), before);
    });
  }

  test('CHK-14 CHK-37 a value of the run in progress cannot replace a value of '
      'a closed run through the unique subject of a value, with foreign keys '
      'and recursive triggers off', () async {
    final f = await makeFixture();
    final db = rawOpen(f.dir)
      ..execute('PRAGMA foreign_keys = OFF')
      ..execute('PRAGMA recursive_triggers = OFF');
    final before = closedContent(db, runTables(db));
    for (final runId in [f.completed, f.aborted]) {
      final closed = db.select(
        'SELECT answer_id, value_key, cell_id FROM answer_values '
        'WHERE run_id = ? AND cell_id IS NOT NULL',
        [runId],
      ).single;
      expectRefused(
        db,
        'INSERT OR REPLACE INTO answer_values (run_id, answer_id, value_key, '
        'cell_id, number_unscaled, number_scale) VALUES (?, ?, ?, ?, 1, 0)',
        [f.open, closed['answer_id'], closed['value_key'], closed['cell_id']],
      );
      final openValue = db.select(
        'SELECT id FROM answer_values WHERE run_id = ?',
        [f.open],
      ).first['id'];
      expectRefused(
        db,
        'UPDATE OR REPLACE answer_values SET answer_id = ?, value_key = ?, '
        'cell_id = ? WHERE id = ?',
        [
          closed['answer_id'],
          closed['value_key'],
          closed['cell_id'],
          openValue,
        ],
      );
    }
    expect(closedContent(db, runTables(db)), before);
  });

  test('CHK-14 CHK-37 a run is never inserted completed or aborted: it '
      'starts in progress, and only an update closes it', () async {
    final f = await makeFixture();
    final db = rawOpen(f.dir);
    for (final status in _closed) {
      expectRefused(
        db,
        'INSERT INTO runs (unit_id, definition_id, definition_key, status, '
        'run_date, origin, definition_json, cell_types_json, app_texts_json, '
        'altered, content_hash, started_at, last_changed_at) SELECT unit_id, '
        'definition_id, definition_key, ?, run_date, origin, '
        'definition_json, cell_types_json, app_texts_json, altered, '
        'content_hash, started_at, last_changed_at FROM runs WHERE id = ?',
        [status, f.completed],
      );
    }
    expect(
      db.select('SELECT count(*) AS n FROM runs').single['n'],
      f.closed.length + 1,
    );
  });

  test('CHK-14 CHK-37 a run is not closed without the frozen copy of its '
      'cell-type levels, which every run holds from its start', () async {
    final f = await makeFixture();
    final db = rawOpen(f.dir);
    for (final status in _closed) {
      // Since schema version 2 the trigger that keeps the copies of a run in
      // progress refuses it first (decision D40 (h)); the column stays NOT
      // NULL behind it.
      expect(
        () => db.execute(
          "UPDATE runs SET status = ?, content_hash = 'h', "
          'cell_types_json = NULL WHERE id = ?',
          [status, f.open],
        ),
        throwsA(
          isA<raw.SqliteException>().having(
            (e) => e.message,
            'message',
            startsWith('run keeps its unit, its definition'),
          ),
        ),
      );
    }
    expect(
      db
          .select(
            'SELECT "notnull" AS n FROM pragma_table_info(\'runs\') '
            "WHERE name = 'cell_types_json'",
          )
          .single['n'],
      1,
    );
    expect(
      db
          .select(
            'SELECT count(*) AS n FROM runs WHERE cell_types_json IS NULL',
          )
          .single['n'],
      0,
    );
  });

  test('CHK-14 CHK-37 a warning of the run in progress cannot point to an '
      'answer or a value of a closed run, with foreign keys off', () async {
    final f = await makeFixture();
    final db = rawOpen(f.dir)..execute('PRAGMA foreign_keys = OFF');
    final before = closedContent(db, runTables(db));
    for (final runId in [f.completed, f.aborted]) {
      final answer = db.select(
        'SELECT id FROM answers WHERE run_id = ? LIMIT 1',
        [runId],
      ).single['id'];
      final value = db.select(
        'SELECT id FROM answer_values WHERE run_id = ? LIMIT 1',
        [runId],
      ).single['id'];
      for (final column in ['answer_id', 'answer_value_id']) {
        final target = column == 'answer_id' ? answer : value;
        expectRefused(
          db,
          'INSERT INTO recorded_warnings (run_id, $column, level, cause, '
          "limit_edited_by_user) VALUES (?, ?, 'info', 'c', 0)",
          [f.open, target],
        );
        expectRefused(
          db,
          'UPDATE recorded_warnings SET $column = ? WHERE run_id = ?',
          [target, f.open],
        );
      }
    }
    expect(closedContent(db, runTables(db)), before);
    expect(db.select('PRAGMA foreign_key_check'), isEmpty);
  });

  test('no foreign key deletes in cascade towards a run table: with foreign '
      'keys on, dropping a table that rows of a run point to fails loudly and '
      'keeps every row', () async {
    final f = await makeFixture();
    final db = rawOpen(f.dir)..execute('PRAGMA foreign_keys = ON');
    final tables = runTables(db);
    String everything() => [
      for (final t in tables.toList()..sort())
        ...db.select('SELECT * FROM "$t" ORDER BY rowid').map((r) => '$t $r'),
    ].join('\n');
    final before = everything();
    for (final t in tables) {
      for (final fk in db.select('PRAGMA foreign_key_list("$t")')) {
        if (tables.contains(fk['table'])) {
          expect(fk['on_delete'], 'NO ACTION', reason: '$t -> ${fk['table']}');
        }
      }
    }
    for (final t in ['runs', 'answers', 'answer_values']) {
      expect(
        () => db.execute('DROP TABLE "$t"'),
        throwsA(
          isA<raw.SqliteException>().having(
            (e) => e.extendedResultCode,
            'SQLITE_CONSTRAINT_FOREIGNKEY',
            787,
          ),
        ),
        reason: t,
      );
    }
    expect(everything(), before);
  });

  test('CHK-14 CHK-37 on a connection with foreign keys on, as the '
      "application's own: the unit, the cells and the definition of a closed "
      'run cannot be deleted from under it', () async {
    final f = await makeFixture();
    final db = rawOpen(f.dir)..execute('PRAGMA foreign_keys = ON');
    for (final sql in [
      'DELETE FROM units WHERE id = ${f.s.unitId}',
      'DELETE FROM cells WHERE id = ${f.s.cellId}',
      'DELETE FROM checklist_definitions WHERE id = ${f.s.definitionId}',
      'DELETE FROM checklist_definitions '
          'WHERE id = ${f.closedRunsDefinitionId}',
      'DELETE FROM models WHERE id = ${f.s.modelId}',
    ]) {
      expect(() => db.execute(sql), throwsA(isA<raw.SqliteException>()));
    }
    expect(
      db.select('SELECT count(*) AS n FROM runs').single['n'],
      f.closed.length + 1,
    );
  });

  test(
    'CHK-14 CHK-37 every write of the layer on a completed or an aborted run '
    'is refused, also after the database is closed and reopened',
    () async {
      final f = await makeFixture();
      final db = await openIn(f.dir);
      final before = closedContent(rawOpen(f.dir), {
        'runs',
        'answers',
        'answer_values',
        'recorded_warnings',
      });
      for (final runId in [f.completed, f.aborted]) {
        final writes = <Future<Object?> Function()>[
          () => db.saveStepState(runId, 'invented.R1', StepState.failed),
          () => db.saveStepState(runId, 'invented.new', StepState.passed),
          () => db.saveStepTimer(
            runId,
            'invented.R1',
            startedAt: fixedNow(),
            held: Duration.zero,
          ),
          () => db.saveValue(
            runId,
            'invented.R1',
            'mv-air',
            subject: CellSubject(f.s.cellId),
            number: ExactDecimal.parse('1'),
          ),
          () => db.recordWarning(
            NewWarning(runId: runId, level: WarningLevel.critical, cause: 'c'),
          ),
          () => db.saveRunText(runId, RunTextField.notes, 'changed'),
          () => db.saveRunDateTime(runId, CalendarDate(2020, 1, 1), null),
          () => db.completeRun(runId),
          () => db.abortRun(runId, reason: 'other'),
          () => db.cancelRun(runId),
        ];
        for (final write in writes) {
          await expectLater(write(), throwsA(isA<ClosedRunException>()));
        }
      }
      await db.close();
      expect(
        closedContent(rawOpen(f.dir), {
          'runs',
          'answers',
          'answer_values',
          'recorded_warnings',
        }),
        before,
      );
    },
  );

  test(
    'CHK-14 CHK-37 a run in progress can still be changed, completed, '
    'aborted, or cancelled (a cancelled checklist is not recorded)',
    () async {
      final f = await makeFixture();
      final db = await openIn(f.dir);
      await db.saveStepState(f.open, 'invented.R1', StepState.skipped);
      await db.saveRunText(f.open, RunTextField.notes, 'n');
      await db.cancelRun(f.open);
      expect(await db.run(f.open), isNull);
      expect((await db.run(f.completed))!.status, RunStatus.completed);
      expect((await db.run(f.aborted))!.status, RunStatus.aborted);
      await db.close();
    },
  );

  test('CHK-14 the layer has no bypass: no statement or method turns the '
      'triggers or the settings of the connection off', () {
    final sources = {
      for (final f
          in Directory('lib/data/db')
              .listSync(recursive: true)
              .whereType<File>()
              .where((f) => !f.path.endsWith('.g.dart')))
        f.path: f.readAsStringSync(),
    };
    expect(sources, isNotEmpty);
    expect(bypassFindings(sources), isEmpty);
    // The interface: its methods are these, and none of them takes SQL or
    // a switch. A new method is a change of this list, read in review.
    final api = sources['lib/data/db/local_database.dart']!;
    final body = api
        .substring(api.indexOf('abstract interface class LocalDatabase'))
        .split('\n')
        .where((line) => !line.trimLeft().startsWith('///'))
        .join('\n');
    // A stream of the layer (its change signal) is a method too.
    final methods = RegExp(
      r'^\s+(?:Future|Stream)<[^\n]*?>\s+(\w+)\(',
      multiLine: true,
    ).allMatches(body).map((m) => m.group(1)).toList();
    expect(methods, [
      'addModel',
      'model',
      'models',
      'addUnit',
      'unit',
      'units',
      'correctUnit',
      'deleteUnit',
      'archiveUnit',
      'unarchiveUnit',
      'defaultUnit',
      'chooseDefaultUnit',
      'diverSettings',
      'setDiverName',
      'setMeasurementSystem',
      'addCellType',
      'cellTypes',
      'levelsOf',
      'levels',
      'currentLevels',
      'editLevel',
      'resetLevel',
      'addCell',
      'setCellRemovalDate',
      'cellsOf',
      'cell',
      'correctCell',
      'clearCellRemovalDate',
      'changeCell',
      // Correction round of the second wave of M4 (decision D45 (i)): a
      // cell entered by mistake is deleted, with no change of the schema.
      'deleteCell',
      'cellsInstalledAt',
      'closedRunsWithValuesOfCellBefore',
      'addDefinition',
      'definition',
      'definitionsOf',
      'startRun',
      'run',
      'runsOf',
      'runInProgress',
      // The trip build, task L (decision D61): the read of a run in one
      // transaction for its live judgement, and the light read of the
      // history; neither writes.
      'runSnapshot',
      'runSummariesOf',
      'saveRunText',
      'saveRunDateTime',
      'saveStepState',
      'saveStepTimer',
      'saveValue',
      'recordWarning',
      'completeRun',
      'abortRun',
      'cancelRun',
      'answersOf',
      'valuesOf',
      'warningsOf',
      'batteryValues',
      'rememberCellNotification',
      'cellNotificationsOf',
      'cellNotifications',
      'forgetScheduledCellNotifications',
      'changes',
      'verifyRunHash',
      'verifyClosedRunHashes',
      'writeShippedContent',
      'databaseEngine',
      'connectionSettings',
      'close',
    ]);
    expect(
      body,
      isNot(
        matches(RegExp(r'sql|trigger|bypass|pragma', caseSensitive: false)),
      ),
    );
  });

  test('the check of the sources finds a statement in any quotes, a custom '
      'statement, and a protection turned off outside the migration file', () {
    final setup = File('lib/data/db/open_local_database.dart')
        .readAsStringSync();
    final upgrade = File('lib/data/db/schema_upgrade.dart').readAsStringSync();
    final withDoubleQuotes = setup.replaceFirst(
      "..execute('PRAGMA recursive_triggers = ON;');",
      "..execute('PRAGMA recursive_triggers = ON;')\n"
          '    ..execute("PRAGMA foreign_keys = OFF;");',
    );
    expect(withDoubleQuotes, isNot(setup));
    expect(
      bypassFindings({
        'lib/data/db/open_local_database.dart': withDoubleQuotes,
      }),
      isNotEmpty,
    );
    for (final added in [
      "await db.customStatement('PRAGMA foreign_keys = OFF');",
      "await db.customUpdate('DELETE FROM runs');",
      'await m.drop(trigger);',
      "final x = '''DROP TRIGGER t''';",
    ]) {
      expect(
        bypassFindings({'lib/data/db/invented.dart': 'void f() {\n$added\n}'}),
        isNotEmpty,
        reason: added,
      );
    }
    // The migration file itself, with one more statement.
    final more = upgrade.replaceFirst(
      'Future<bool> _foreignKeysOn',
      'Future<void> more(GeneratedDatabase db) =>\n'
          "    db.customStatement('PRAGMA recursive_triggers = OFF;');\n\n"
          'Future<bool> _foreignKeysOn',
    );
    expect(more, isNot(upgrade));
    expect(
      bypassFindings({'lib/data/db/schema_upgrade.dart': more}),
      isNotEmpty,
    );
  });

  test('outside lib/data/db, only the interface, the opener and the value '
      'types of the database are imported', () {
    const allowed = {
      'local_database.dart',
      'open_local_database.dart',
      'manufacture_date.dart',
    };
    final files = {
      for (final f in Directory(
        'lib',
      ).listSync(recursive: true).whereType<File>())
        if (f.path.endsWith('.dart')) f.path: f.readAsStringSync(),
    };
    expect(databaseImportsOutside(files, allowed), isEmpty);
    // A relative import, a package import and an export are all seen.
    for (final (path, directive) in [
      ('lib/data/settings/x.dart', "import '../db/app_database.dart';"),
      ('lib/data/repositories/x.dart', "import '../db/schema_upgrade.dart';"),
      ('lib/app.dart', "import 'data/db/drift_local_database.dart';"),
      (
        'lib/ui/x.dart',
        "import 'package:universal_ccr_checklist/data/db/app_database.dart';",
      ),
      ('lib/ui/y.dart', "export '../data/db/app_database.dart' show X;"),
    ]) {
      expect(
        databaseImportsOutside({path: directive}, allowed),
        hasLength(1),
        reason: directive,
      );
    }
    expect(
      databaseImportsOutside({
        'lib/data/repositories/x.dart': "import '../db/local_database.dart';",
        'lib/data/db/x.dart': "import 'app_database.dart';",
      }, allowed),
      isEmpty,
    );
    // The migration file is imported by the drift database only, when a
    // version 2 needs it, and exported by no file, that one included: each
    // import and export of lib/ is resolved, inside lib/data/db too.
    expect(schemaUpgradeImporters(files), isEmpty);
    for (final directive in [
      "import 'schema_upgrade.dart';",
      'import "schema_upgrade.dart";',
      "import './schema_upgrade.dart';",
      "import 'package:universal_ccr_checklist/data/db/schema_upgrade.dart';",
      "export 'schema_upgrade.dart' show upgradeSchema;",
    ]) {
      expect(
        schemaUpgradeImporters({
          'lib/data/db/drift_local_database.dart': directive,
        }),
        hasLength(1),
        reason: directive,
      );
      expect(
        schemaUpgradeImporters({'lib/data/db/app_database.dart': directive}),
        directive.startsWith('export') ? hasLength(1) : isEmpty,
        reason: directive,
      );
    }
    for (final directive in [
      "export 'schema_upgrade.dart';",
      "export './schema_upgrade.dart' hide rebuildTable;",
      'export "package:universal_ccr_checklist/data/db/schema_upgrade.dart";',
      "  export 'schema_upgrade.dart';",
    ]) {
      expect(
        schemaUpgradeImporters({'lib/data/db/app_database.dart': directive}),
        hasLength(1),
        reason: directive,
      );
    }
    expect(
      schemaUpgradeImporters({
        'lib/ui/x.dart': "import '../data/db/schema_upgrade.dart';",
      }),
      hasLength(1),
    );
  });
}

/// Each directive of lib/ in [files] (path to source) that names
/// lib/data/db/schema_upgrade.dart, except an import by
/// lib/data/db/app_database.dart: every export of it, by any file, and every
/// import by any other file.
List<String> schemaUpgradeImporters(Map<String, String> files) => [
  for (final MapEntry(key: path, value: source) in files.entries)
    for (final (uri, resolved, isExport) in libraryDirectives(path, source))
      if (resolved == 'lib/data/db/schema_upgrade.dart' &&
          (isExport || path != 'lib/data/db/app_database.dart'))
        '$path: $uri',
];

/// Each import or export of a file of this package in [source], the file at
/// [path]: its URI, and its path from the root of the project. A relative
/// URI is resolved against the folder of its file, a package URI against
/// lib/.
List<(String, String)> libraryImports(String path, String source) => [
  for (final (uri, resolved, _) in libraryDirectives(path, source))
    (uri, resolved),
];

/// As [libraryImports], with whether each directive is an export.
List<(String, String, bool)> libraryDirectives(String path, String source) {
  final directive = RegExp(
    r'''^\s*(import|export)\s+['"]([^'"]+)['"]''',
    multiLine: true,
  );
  const package = 'package:universal_ccr_checklist/';
  return [
    for (final m in directive.allMatches(source))
      if (!m[2]!.startsWith('dart:') &&
          (!m[2]!.startsWith('package:') || m[2]!.startsWith(package)))
        (
          m[2]!,
          (m[2]!.startsWith(package)
                  ? Uri.parse('lib/${m[2]!.substring(package.length)}')
                  : Uri.parse(path).resolve(m[2]!))
              .path,
          m[1] == 'export',
        ),
  ];
}

/// Each import or export, in [files] (path to source) outside lib/data/db,
/// of a file of lib/data/db whose name is not in [allowed]. A relative URI is
/// resolved against the folder of its file, a package URI against lib/.
List<String> databaseImportsOutside(
  Map<String, String> files,
  Set<String> allowed,
) {
  final offenders = <String>[];
  for (final MapEntry(key: path, value: source) in files.entries) {
    if (path.startsWith('lib/data/db/')) continue;
    for (final (uri, resolved) in libraryImports(path, source)) {
      if (!resolved.startsWith('lib/data/db/')) continue;
      final name = resolved.substring(resolved.lastIndexOf('/') + 1);
      if (!allowed.contains(name)) offenders.add('$path: $uri');
    }
  }
  return offenders;
}

/// The statements that the sources of lib/data/db run outside drift's query
/// builder, and the protections they could turn off. Empty when every one is
/// in the pinned lists below: the setup of each connection and its
/// read-back, the reading of the settings, and the migration file
/// (lib/data/db/schema_upgrade.dart), the one place that may turn the
/// foreign keys off and drop and recreate triggers and views.
List<String> bypassFindings(Map<String, String> sources) {
  const pinnedCalls = {
    'lib/data/db/open_local_database.dart': [
      "customSelect('SELECT 1')",
      "execute('PRAGMA journal_mode = WAL;')",
      "execute('PRAGMA synchronous = FULL;')",
      "execute('PRAGMA foreign_keys = ON;')",
      "execute('PRAGMA recursive_triggers = ON;')",
      r"select('PRAGMA $pragma;')",
      // The check of the file, which reads and writes nothing: its version,
      // the identifier of the application, its schema and its fingerprint.
      "select('PRAGMA user_version;')",
      "select('PRAGMA application_id;')",
      "select('SELECT count(*) FROM sqlite_master;')",
      'select("SELECT type, name, tbl_name, sql FROM sqlite_master '
          "WHERE substr(name, 1, 7) <> 'sqlite_' ORDER BY type, name;\",)",
    ],
    'lib/data/db/drift_local_database.dart': [r"customSelect('PRAGMA $name')"],
    // The version and the identifier of the application, written in the
    // transaction that creates a new file.
    'lib/data/db/app_database.dart': [
      r"customStatement('PRAGMA user_version = $currentSchemaVersion;')",
      r"customStatement('PRAGMA application_id = $applicationId;')",
    ],
    'lib/data/db/schema_upgrade.dart': [
      "customStatement('PRAGMA foreign_keys = OFF;')",
      "customSelect('PRAGMA foreign_key_check;')",
      "customStatement('PRAGMA foreign_keys = ON;')",
      "customSelect('PRAGMA foreign_keys;')",
    ],
  };
  const pinnedProtections = {
    'lib/data/db/schema_upgrade.dart': [
      'foreign_keys = OFF',
      '.drop(',
      'alterTable',
      '.drop(',
    ],
  };
  final protection = RegExp(
    r'drop\s+(trigger|table|view|index)|'
    r'recursive_triggers\s*=\s*(off|0|false|no)|'
    r'foreign_keys\s*=\s*(off|0|false|no)|defer_foreign_keys|'
    r'ignore_check_constraints|writable_schema|legacy_alter_table|'
    r'\.drop\(|alterTable|deleteTable|recreateAllViews|dropColumn',
    caseSensitive: false,
  );
  final call = RegExp(
    r'\b(execute|customStatement|customSelect|customUpdate|customInsert|'
    r'customWriteReturning|select|prepare|executeWith)\s*\(',
  );
  final findings = <String>[];
  for (final MapEntry(key: path, value: source) in sources.entries) {
    // Comments are not code.
    final code = source
        .split('\n')
        .where((line) => !line.trimLeft().startsWith('//'))
        .join('\n');
    final calls = <String>[];
    for (final m in call.allMatches(code)) {
      final argument = _argumentAt(code, m.end);
      // drift's query builder: select(table), never a text.
      if (m[1] == 'select' && !RegExp(r'''^r?['"]''').hasMatch(argument)) {
        continue;
      }
      calls.add('${m[1]}(${argument.replaceAll(RegExp(r'\s+'), ' ')})');
    }
    final expectedCalls = pinnedCalls[path] ?? const <String>[];
    if (!_sameItems(calls, expectedCalls)) {
      findings.add('$path runs $calls, not $expectedCalls');
    }
    final protections = [for (final m in protection.allMatches(code)) m[0]!];
    final expectedProtections = pinnedProtections[path] ?? const <String>[];
    if (!_sameItems(protections, expectedProtections)) {
      findings.add('$path turns off $protections, not $expectedProtections');
    }
  }
  return findings;
}

/// The text of the arguments of the call whose `(` ends at [start], up to
/// its closing parenthesis, strings included whatever their quotes.
String _argumentAt(String code, int start) {
  var depth = 1;
  String? quote;
  for (var i = start; i < code.length; i++) {
    if (quote != null) {
      if (code.startsWith(quote, i)) {
        i += quote.length - 1;
        quote = null;
      }
      continue;
    }
    for (final q in ["'''", '"""', "'", '"']) {
      if (code.startsWith(q, i)) {
        quote = q;
        i += q.length - 1;
        break;
      }
    }
    if (quote != null) continue;
    if (code[i] == '(') depth++;
    if (code[i] == ')' && --depth == 0) return code.substring(start, i).trim();
  }
  return code.substring(start).trim();
}

bool _sameItems(List<String> a, List<String> b) =>
    a.length == b.length &&
    (List.of(a)..sort()).join('\u0000') == (List.of(b)..sort()).join('\u0000');
