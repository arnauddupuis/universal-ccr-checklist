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

import 'db/support.dart';

const _closed = ['completed', 'aborted'];
const _marker = 'closed run is immutable';

/// The tables whose rows belong to a run: `runs`, and every table that has a
/// foreign key to one of them, found in the schema of [db].
Set<String> runTables(raw.Database db) {
  final tables = [
    for (final row in db.select(
      "SELECT name FROM sqlite_master WHERE type = 'table' "
      "AND name NOT LIKE 'sqlite_%'",
    ))
      row['name'] as String,
  ];
  final found = {'runs'};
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
        .map((r) => (r['sql'] as String).replaceAll(RegExp(r'\s+'), ' '))
        .where((sql) => sql.contains(_marker))
        .toList();
    for (final event in ['INSERT', 'UPDATE', 'DELETE']) {
      final found = triggers.where(
        (sql) =>
            sql.contains('BEFORE $event ON $t ') &&
            sql.contains("'completed', 'aborted'"),
      );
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
  RunsFixture(this.dir, this.s, this.completed, this.aborted, this.open);
  final Directory dir;
  final Seeded s;
  final int completed;
  final int aborted;
  final int open;
}

/// A database file with a completed run, an aborted run and a run in
/// progress, each with an answer, values and a warning. Closed afterwards.
Future<RunsFixture> makeFixture() async {
  final dir = testFolder();
  final db = await openIn(dir);
  final s = await seed(db);
  final completed = await closedRun(db, s, aborted: false);
  final aborted = await closedRun(db, s, aborted: true);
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
  return RunsFixture(dir, s, completed, aborted, open);
}

raw.Database rawOpen(Directory dir) {
  final db = raw.sqlite3.open(databaseFile(dir).path);
  addTearDown(db.close);
  return db;
}

void main() {
  test(
    'the run tables are found from the schema, each with its run_id',
    () async {
      final f = await makeFixture();
      final db = rawOpen(f.dir);
      final tables = runTables(db);
      // Not the list: a sanity check that the search follows the foreign keys.
      expect(tables, containsAll(['runs', 'answers', 'answer_values']));
      expect(tables.length, greaterThan(3));
      for (final t in tables.where((t) => t != 'runs')) {
        expect(columnsOf(db, t), contains('run_id'), reason: t);
      }
    },
  );

  test(
    'CHK-14 CHK-37 every run table has a trigger that refuses each of insert, '
    'update and delete on a completed or an aborted run',
    () async {
      final f = await makeFixture();
      expect(missingTriggers(rawOpen(f.dir)), isEmpty);
    },
  );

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

  test('CHK-14 CHK-37 the unit, the cells and the definition of a closed run '
      'cannot be deleted from under it', () async {
    final f = await makeFixture();
    final db = rawOpen(f.dir)..execute('PRAGMA foreign_keys = ON');
    for (final sql in [
      'DELETE FROM units WHERE id = ${f.s.unitId}',
      'DELETE FROM cells WHERE id = ${f.s.cellId}',
      'DELETE FROM checklist_definitions WHERE id = ${f.s.definitionId}',
      'DELETE FROM models WHERE id = ${f.s.modelId}',
    ]) {
      expect(() => db.execute(sql), throwsA(isA<raw.SqliteException>()));
    }
    expect(db.select('SELECT count(*) AS n FROM runs').single['n'], 3);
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
          () => db.completeRun(runId, contentHash: 'other'),
          () => db.abortRun(runId, reason: 'other', contentHash: 'other'),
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
    final sources = Directory('lib/data/db')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => !f.path.endsWith('.g.dart'))
        .toList();
    expect(sources, isNotEmpty);
    final forbidden = RegExp(
      r'drop\s+trigger|recursive_triggers\s*=\s*(off|0|false)|'
      r'foreign_keys\s*=\s*(off|0|false)|ignore_check_constraints|'
      r'writable_schema|customStatement|\.execute\(',
      caseSensitive: false,
    );
    for (final file in sources) {
      final text = file.readAsStringSync();
      final hits = forbidden
          .allMatches(text)
          .map((m) => m.group(0))
          // The setup of each connection turns protections on, only.
          .where((_) => !file.path.endsWith('open_local_database.dart'))
          .toList();
      expect(hits, isEmpty, reason: file.path);
    }
    final setup = File('lib/data/db/open_local_database.dart')
        .readAsStringSync();
    final executes = RegExp(r"execute\('([^']*)'\)")
        .allMatches(setup)
        .map((m) => m.group(1))
        .toList();
    expect(executes, [
      'PRAGMA journal_mode = WAL;',
      'PRAGMA synchronous = FULL;',
      'PRAGMA foreign_keys = ON;',
      'PRAGMA recursive_triggers = ON;',
    ]);
    // The interface: its methods are these, and none of them takes SQL or
    // a switch. A new method is a change of this list, read in review.
    final api = File('lib/data/db/local_database.dart').readAsStringSync();
    final body = api
        .substring(api.indexOf('abstract interface class LocalDatabase'))
        .split('\n')
        .where((line) => !line.trimLeft().startsWith('///'))
        .join('\n');
    final methods = RegExp(
      r'^\s+Future<[^\n]*?>\s+(\w+)\(',
      multiLine: true,
    ).allMatches(body).map((m) => m.group(1)).toList();
    expect(methods, [
      'addModel',
      'addUnit',
      'unit',
      'addCellType',
      'levelsOf',
      'editLevel',
      'addCell',
      'setCellRemovalDate',
      'cellsOf',
      'addDefinition',
      'definition',
      'startRun',
      'run',
      'runInProgress',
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
}
