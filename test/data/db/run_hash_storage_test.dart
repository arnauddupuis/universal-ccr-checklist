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

// The hash of a closed run in the database: written when the run closes,
// checked by the verification, and changed by any change of what the run
// holds (docs/step-7/database.md, "The hash of a closed run").
//
// The plan, "Technical choices", Immutability: "each run stores a hash of
// its content". REQUIREMENTS.md, "Checklists": "Once a checklist is marked
// completed it is immutable: it can be neither modified nor deleted (in the
// first version at least)." and CHK-37 "An aborted checklist is kept in the
// history and is immutable like a completed one." The triggers refuse a
// change on any connection; the hash finds a change made behind them (a
// tool that dropped them, a migration, an import).
//
// Every value is an invented TEST FIXTURE (support.dart).
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as raw;
import 'package:universal_ccr_checklist/data/db/local_database.dart';
import 'package:universal_ccr_checklist/data/db/run_hash.dart';

import '../immutability_test.dart'
    show RunsFixture, columnsOf, makeFixture, rawOpen, runTables;
import 'support.dart';

/// The columns left out of the canonical form, from the table "Left out" of
/// database.md, as `table.column`.
Set<String> leftOutOfTheDocument() => _tableColumn(
  'Left out, each for its reason:',
  RegExp(r'^\| `([a-z_]+\.[a-z_]+)` \|'),
);

/// The columns that the table "Fields of version 1" of database.md reads,
/// as `table.column`.
Set<String> readByTheDocument() => _tableColumn(
  'Fields of version 1:',
  RegExp(r'\| `([a-z_]+\.[a-z_]+)` \|$'),
);

Set<String> _tableColumn(String title, RegExp cell) {
  final text = File('docs/step-7/database.md').readAsStringSync();
  final start = text.indexOf(title);
  expect(start, isNot(-1), reason: title);
  final end = text.indexOf('\n\n', text.indexOf('\n|', start));
  return {
    for (final line in text.substring(start, end).split('\n'))
      if (cell.firstMatch(line) case final m?) m[1]!,
  };
}

/// The run [runId] of [db] read from the raw rows, by a reader of this test
/// written apart from the one of the layer.
HashedRun readRaw(raw.Database db, int runId) {
  final r = db.select('SELECT * FROM runs WHERE id = ?', [runId]).single;
  List<raw.Row> rows(String table) =>
      db.select('SELECT * FROM "$table" WHERE run_id = ?', [runId]).toList();
  return HashedRun(
    unitId: r['unit_id'] as int,
    definitionId: r['definition_id'] as int,
    definitionKey: r['definition_key'] as String,
    status: r['status'] as String,
    abortReason: r['abort_reason'] as String?,
    date: r['run_date'] as String,
    time: r['run_time'] as String?,
    diverName: r['diver_name'] as String?,
    origin: r['origin'] as String,
    notes: r['notes'] as String?,
    location: r['location'] as String?,
    buddy: r['buddy'] as String?,
    definitionJson: r['definition_json'] as String,
    cellTypesJson: r['cell_types_json'] as String,
    appTextsJson: r['app_texts_json'] as String,
    altered: r['altered'] as int,
    definitionOrigin: r['definition_origin'] as String,
    unitCellCount: r['unit_cell_count'] as int,
    unitHardwareOptions: [
      for (final o in jsonDecode(
        r['unit_hardware_options_json'] as String,
      ) as List<Object?>)
        o! as String,
    ],
    startedAt: r['started_at'] as int,
    lastChangedAt: r['last_changed_at'] as int,
    answers: [
      for (final a in rows('answers'))
        HashedAnswer(
          id: a['id'] as int,
          stepKey: a['step_key'] as String,
          state: a['state'] as String,
          timerStartedAt: a['timer_started_at'] as int?,
          heldMs: a['held_ms'] as int?,
        ),
    ],
    values: [
      for (final v in rows('answer_values'))
        HashedValue(
          id: v['id'] as int,
          answerId: v['answer_id'] as int,
          valueKey: v['value_key'] as String,
          cellId: v['cell_id'] as int?,
          cellPosition: v['cell_position'] as int?,
          cellTypeKey: v['cell_type_key'] as String?,
          cellTechnology: v['cell_technology'] as String?,
          batteryName: v['battery_name'] as String?,
          numberUnscaled: v['number_unscaled'] as int?,
          numberScale: v['number_scale'] as int?,
          text: v['text_value'] as String?,
        ),
    ],
    warnings: [
      for (final w in rows('recorded_warnings'))
        HashedWarning(
          answerId: w['answer_id'] as int?,
          answerValueId: w['answer_value_id'] as int?,
          level: w['level'] as String,
          cause: w['cause'] as String,
          limitKey: w['limit_key'] as String?,
          limitSide: w['limit_side'] as String?,
          limitUnscaled: w['limit_unscaled'] as int?,
          limitScale: w['limit_scale'] as int?,
          limitUnit: w['limit_unit'] as String?,
          limitNumberRaisesLevel: w['limit_number_raises_level'] as int?,
          limitDistanceUnscaled: w['limit_distance_unscaled'] as int?,
          limitDistanceScale: w['limit_distance_scale'] as int?,
          limitDistanceRaisesLevel: w['limit_distance_raises_level'] as int?,
          limitSource: w['limit_source'] as String?,
          limitEditedByUser: w['limit_edited_by_user'] as int,
        ),
    ],
  );
}

/// Every row of every table of [db], as text.
String everything(raw.Database db) => [
  for (final t in [
    for (final r in db.select(
      "SELECT name FROM sqlite_master WHERE type = 'table' "
      "AND name NOT LIKE 'sqlite_%' ORDER BY name",
    ))
      r['name'] as String,
  ])
    ...db.select('SELECT * FROM "$t" ORDER BY rowid').map((r) => '$t $r'),
].join('\n');

/// A raw connection to the file of [f] with every trigger dropped, the
/// foreign keys and the checks off: a tool that goes behind every rule.
raw.Database behindTheTriggers(RunsFixture f) {
  final db = rawOpen(f.dir)
    ..execute('PRAGMA foreign_keys = OFF')
    ..execute('PRAGMA ignore_check_constraints = ON');
  for (final r in db.select(
    "SELECT name FROM sqlite_master WHERE type = 'trigger'",
  )) {
    db.execute('DROP TRIGGER "${r['name']}"');
  }
  return db;
}

/// Another value of the same type for [column] holding [old].
Object changedValue(String column, String type, Object? old) {
  if (column == 'unit_hardware_options_json') return '["invented-other"]';
  if (type == 'INTEGER') return old == null ? 7 : (old as int) + 1000;
  return old == null ? 'invented' : '${old}x';
}

void main() {
  test('CHK-37 closing a run writes the SHA-256 of its content, on version 1 '
      'of the canonical form, computed by the layer and not by the caller: '
      'a reader written apart finds the same hash', () async {
    final f = await makeFixture();
    final db = rawOpen(f.dir);
    for (final id in [f.completed, f.aborted]) {
      final row = db.select(
        'SELECT content_hash, content_hash_form FROM runs WHERE id = ?',
        [id],
      ).single;
      expect(row['content_hash_form'], currentRunHashForm);
      expect(row['content_hash'], runContentHash(readRaw(db, id)));
    }
    // The closed runs hold the same invented content but their status,
    // reason, instants, origins and identifiers: different hashes.
    final hashes = db
        .select('SELECT content_hash FROM runs WHERE content_hash IS NOT NULL')
        .map((r) => r['content_hash'])
        .toSet();
    expect(hashes, hasLength(f.closed.length));
    expect(
      db.select('SELECT content_hash FROM runs WHERE id = ?', [
        f.open,
      ]).single['content_hash'],
      isNull,
    );
  });

  test('CHK-37 the verification finds every closed run matching, also after '
      'the file was closed and reopened, and changes nothing', () async {
    final f = await makeFixture();
    final before = everything(rawOpen(f.dir));
    for (var i = 0; i < 2; i++) {
      final db = await openIn(f.dir);
      final report = await db.verifyClosedRunHashes();
      expect(report.checkedRuns, f.closed.length);
      expect(report.mismatches, isEmpty);
      expect(await db.verifyRunHash(f.completed), isNull);
      expect(await db.verifyRunHash(f.aborted), isNull);
      await expectLater(db.verifyRunHash(f.open), throwsStateError);
      await expectLater(db.verifyRunHash(999), throwsStateError);
      await db.close();
    }
    expect(everything(rawOpen(f.dir)), before);
  });

  test('CHK-37 the hash of a run closed right after a change of its content '
      'matches, for a completion and for an abort, with and without a '
      'reason', () async {
    final db = await openIn(testFolder());
    final s = await seed(db);
    for (final close in <Future<void> Function(int)>[
      db.completeRun,
      (r) => db.abortRun(r, reason: null),
      (r) => db.abortRun(r, reason: 'Invented reason'),
    ]) {
      final runId = await startInventedRun(db, s);
      await db.saveRunText(runId, RunTextField.notes, 'Invented notes');
      await close(runId);
      expect(await db.verifyRunHash(runId), isNull);
    }
    expect((await db.verifyClosedRunHashes()).checkedRuns, 3);
    await db.close();
  });

  test('CHK-37 a run altered behind the triggers is found: one trigger '
      'dropped from a second raw connection, one value changed', () async {
    final f = await makeFixture();
    final db = await openIn(f.dir);
    final tool = rawOpen(f.dir)
      ..execute('DROP TRIGGER answer_values_closed_no_update')
      ..execute(
        'UPDATE answer_values SET number_unscaled = number_unscaled + 1 '
        'WHERE run_id = ? AND cell_id IS NOT NULL',
        [f.completed],
      );
    final report = await db.verifyClosedRunHashes();
    expect(report.checkedRuns, f.closed.length);
    expect(report.mismatches.map((m) => m.runId), [f.completed]);
    final mismatch = report.mismatches.single;
    final stored = tool.select('SELECT content_hash FROM runs WHERE id = ?', [
      f.completed,
    ]).single['content_hash'];
    expect(mismatch.storedHash, stored);
    expect(mismatch.storedForm, 1);
    expect(mismatch.computedHash, runContentHash(readRaw(tool, f.completed)));
    expect(mismatch.computedHash, isNot(stored));
    expect(await db.verifyRunHash(f.completed), mismatch);
    expect(await db.verifyRunHash(f.aborted), isNull);
    await db.close();
  });

  test('every column of every run table is either read into the canonical '
      'form, or left out for a reason that database.md gives, or the run_id '
      'that says which run a row belongs to', () async {
    final f = await makeFixture();
    final db = rawOpen(f.dir);
    final all = {
      for (final t in runTables(db))
        for (final c in columnsOf(db, t)) '$t.$c',
    };
    final leftOut = leftOutOfTheDocument();
    final read = readByTheDocument();
    expect(leftOut, isNotEmpty);
    expect(read, hasLength(runHashFieldsV1.length));
    expect(read.intersection(leftOut), isEmpty);
    expect(all.difference(read).difference(leftOut), {
      for (final t in runTables(db))
        if (t != 'runs') '$t.run_id',
    });
    expect(read.union(leftOut).difference(all), isEmpty);
  });

  test('CHK-37 a change of any column of a completed or an aborted run, but '
      'those left out of the canonical form, is found by the verification, '
      'and the run matches again once the column is set back', () async {
    final f = await makeFixture();
    final layer = await openIn(f.dir);
    final db = behindTheTriggers(f);
    final leftOut = leftOutOfTheDocument();
    var changes = 0;
    for (final runId in [f.completed, f.aborted]) {
      for (final t in runTables(db).toList()..sort()) {
        final key = t == 'runs' ? 'id' : 'run_id';
        final rowId = db.select(
          'SELECT id FROM "$t" WHERE $key = ? ORDER BY id LIMIT 1',
          [runId],
        ).single['id'];
        for (final info in db.select('PRAGMA table_info("$t")')) {
          final column = info['name'] as String;
          if (leftOut.contains('$t.$column')) continue;
          final old = db.select(
            'SELECT "$column" AS v FROM "$t" WHERE id = ?',
            [rowId],
          ).single['v'];
          final changed = changedValue(column, info['type'] as String, old);
          db.execute('UPDATE "$t" SET "$column" = ? WHERE id = ?', [
            changed,
            rowId,
          ]);
          final report = await layer.verifyClosedRunHashes();
          expect(
            report.mismatches.map((m) => m.runId),
            contains(runId),
            reason: '$t.$column: $old -> $changed',
          );
          changes++;
          db.execute('UPDATE "$t" SET "$column" = ? WHERE id = ?', [
            old,
            rowId,
          ]);
          expect(
            (await layer.verifyClosedRunHashes()).mismatches,
            isEmpty,
            reason: '$t.$column set back',
          );
        }
      }
    }
    // Not the count of the schema: a check that the loop did its work.
    expect(changes, greaterThan(2 * runHashFieldsV1.length));
    await layer.close();
  });

  test('CHK-37 a run whose form is unknown, whose hash was removed, or whose '
      'copy of the hardware options cannot be read is a mismatch with no '
      'computed hash', () async {
    final f = await makeFixture();
    final layer = await openIn(f.dir);
    final db = behindTheTriggers(f);
    for (final change in [
      'content_hash_form = 2',
      'content_hash = NULL, content_hash_form = NULL',
      "unit_hardware_options_json = '{}'",
      "unit_hardware_options_json = '[1]'",
      "unit_hardware_options_json = 'not JSON'",
    ]) {
      final before = db.select('SELECT * FROM runs WHERE id = ?', [
        f.completed,
      ]).single;
      db.execute('UPDATE runs SET $change WHERE id = ?', [f.completed]);
      final mismatch = await layer.verifyRunHash(f.completed);
      expect(mismatch, isNotNull, reason: change);
      expect(mismatch!.computedHash, isNull, reason: change);
      expect(mismatch.runId, f.completed);
      db.execute(
        'UPDATE runs SET content_hash = ?, content_hash_form = ?, '
        'unit_hardware_options_json = ? WHERE id = ?',
        [
          before['content_hash'],
          before['content_hash_form'],
          before['unit_hardware_options_json'],
          f.completed,
        ],
      );
      expect(await layer.verifyRunHash(f.completed), isNull, reason: change);
    }
    await layer.close();
  });

  test('CHK-37 a run that cannot be read (bytes that are not UTF-8 in a text '
      'of the run, of one of its rows, or inside a frozen copy) is a mismatch '
      'with no computed hash: the verification does not throw, the other run '
      'is still checked, and the layer goes on', () async {
    final f = await makeFixture();
    final layer = await openIn(f.dir);
    final db = behindTheTriggers(f);
    expect(f.completed, lessThan(f.aborted));
    final stored = db.select('SELECT content_hash FROM runs WHERE id = ?', [
      f.completed,
    ]).single['content_hash'];
    const notUtf8 = "CAST(x'ff' AS TEXT)";
    for (final (table, column, where) in [
      ('runs', 'notes', 'id = ?'),
      ('runs', 'status', 'id = ?'),
      ('runs', 'cell_types_json', 'id = ?'),
      ('runs', 'definition_json', 'id = ?'),
      ('answer_values', 'text_value', 'run_id = ? AND text_value IS NOT NULL'),
      ('answers', 'step_key', "run_id = ? AND step_key = 'invented.R1'"),
    ]) {
      final what = '$table.$column';
      final old = db.select(
        'SELECT id, "$column" AS v FROM "$table" WHERE '
        '$where',
        [f.completed],
      );
      expect(old, isNotEmpty, reason: what);
      db.execute('UPDATE "$table" SET "$column" = $notUtf8 WHERE $where', [
        f.completed,
      ]);
      final expected = RunHashMismatch(
        runId: f.completed,
        storedHash: stored as String,
        storedForm: 1,
        computedHash: null,
      );
      final report = await layer.verifyClosedRunHashes();
      expect(report.checkedRuns, f.closed.length, reason: what);
      expect(report.mismatches, [expected], reason: what);
      expect(await layer.verifyRunHash(f.completed), expected, reason: what);
      expect(await layer.verifyRunHash(f.aborted), isNull, reason: what);
      expect((await layer.run(f.aborted))!.status, RunStatus.aborted);
      for (final r in old) {
        db.execute('UPDATE "$table" SET "$column" = ? WHERE id = ?', [
          r['v'],
          r['id'],
        ]);
      }
      expect(await layer.verifyRunHash(f.completed), isNull, reason: what);
    }
    await layer.close();
  });

  test('CHK-37 after the verification met a run that it cannot read, the '
      'last one it lists, the layer still writes once another connection has '
      'written: no statement is left half read', () async {
    final f = await makeFixture();
    final layer = await openIn(f.dir);
    final db = behindTheTriggers(f);
    // The aborted run made in the application is the last one that the
    // verification lists: no sound run is read after it, which would reset a
    // statement left half read.
    final listed = db
        .select(
          "SELECT id FROM runs WHERE status <> 'in_progress' "
          'OR content_hash IS NOT NULL ORDER BY id',
        )
        .map((r) => r['id'] as int)
        .toList();
    final last = f.app;
    expect(listed.last, last);
    var n = 0;
    for (final (table, column, where) in [
      ('runs', 'notes', 'id = ?'),
      ('runs', 'content_hash', 'id = ?'),
      ('recorded_warnings', 'cause', 'run_id = ?'),
    ]) {
      final what = '$table.$column';
      db.execute(
        "UPDATE \"$table\" SET \"$column\" = CAST(x'ff' AS TEXT) WHERE $where",
        [last],
      );
      for (final verify in <Future<Object?> Function()>[
        layer.verifyClosedRunHashes,
        () => layer.verifyRunHash(last),
      ]) {
        await verify();
        // Another connection writes, then the layer writes.
        db.execute('UPDATE units SET name = ? WHERE id = ?', [
          'Invented name ${n++}',
          f.s.unitId,
        ]);
        await layer.saveRunText(f.open, RunTextField.notes, 'Invented $n');
      }
      final report = await layer.verifyClosedRunHashes();
      expect(report.checkedRuns, f.closed.length, reason: what);
      expect(report.mismatches.map((m) => m.runId), [last], reason: what);
      expect(report.mismatches.single.computedHash, isNull, reason: what);
    }
    db.execute('UPDATE units SET name = ? WHERE id = ?', [
      'Invented last name',
      f.s.unitId,
    ]);
    await layer.completeRun(f.open);
    final report = await layer.verifyClosedRunHashes();
    expect(report.checkedRuns, f.closed.length + 1);
    expect(report.mismatches.map((m) => m.runId), [last]);
    expect(await layer.verifyRunHash(f.open), isNull);
    await layer.close();
  });

  test('CHK-37 a U+FEFF put in front of a text of a closed run behind the '
      'triggers is found: the verification reads every text as it is '
      'stored', () async {
    final f = await makeFixture();
    final layer = await openIn(f.dir);
    final db = behindTheTriggers(f);
    for (final (table, column) in [
      ('runs', 'notes'),
      ('answer_values', 'text_value'),
      ('recorded_warnings', 'cause'),
    ]) {
      final what = '$table.$column';
      final key = table == 'runs' ? 'id' : 'run_id';
      db.execute(
        "UPDATE \"$table\" SET \"$column\" = CAST(x'efbbbf' AS TEXT) || "
        '"$column" WHERE $key = ? AND "$column" IS NOT NULL',
        [f.completed],
      );
      final mismatch = await layer.verifyRunHash(f.completed);
      expect(mismatch, isNotNull, reason: what);
      expect(mismatch!.computedHash, isNotNull, reason: what);
      db.execute(
        'UPDATE "$table" SET "$column" = substr("$column", 2) '
        'WHERE $key = ? AND "$column" IS NOT NULL',
        [f.completed],
      );
      expect(await layer.verifyRunHash(f.completed), isNull, reason: what);
    }
    await layer.close();
  });

  test('a failure of SQLite itself while the runs are checked (a run table '
      'dropped behind the triggers) is thrown, not reported as a mismatch '
      'of every run', () async {
    final f = await makeFixture();
    final layer = await openIn(f.dir);
    behindTheTriggers(f).execute('DROP TABLE recorded_warnings');
    final failure = isA<DatabaseFailureException>().having(
      (e) => e.message,
      'message',
      contains('no such table'),
    );
    await expectLater(layer.verifyClosedRunHashes(), throwsA(failure));
    await expectLater(layer.verifyRunHash(f.completed), throwsA(failure));
    await layer.close();
  });

  test('the identifiers of what a run points to (its unit, its definition, '
      'the cell of a value) are in the canonical form: numbering one of them '
      'again, every pointer followed, is found; the identifiers of the rows '
      'of the run tables are not: numbering them again is not seen', () async {
    // What each statement numbers again, and whether the hash sees it.
    final cases = <(String, bool, List<String>)>[
      (
        'the unit',
        true,
        [
          'UPDATE units SET id = id + 100',
          'UPDATE unit_hardware_options SET unit_id = unit_id + 100',
          'UPDATE cells SET unit_id = unit_id + 100',
          'UPDATE runs SET unit_id = unit_id + 100',
        ],
      ),
      (
        'the definition',
        true,
        [
          'UPDATE checklist_definitions SET id = id + 100',
          'UPDATE checklist_definitions '
              'SET copied_from_id = copied_from_id + 100',
          'UPDATE runs SET definition_id = definition_id + 100',
        ],
      ),
      (
        'the cell',
        true,
        [
          'UPDATE cells SET id = id + 100',
          'UPDATE answer_values SET cell_id = cell_id + 100',
        ],
      ),
      (
        'the runs',
        false,
        [
          'UPDATE runs SET id = id + 100',
          'UPDATE answers SET run_id = run_id + 100',
          'UPDATE answer_values SET run_id = run_id + 100',
          'UPDATE recorded_warnings SET run_id = run_id + 100',
        ],
      ),
      (
        'the answers',
        false,
        [
          'UPDATE answers SET id = id + 100',
          'UPDATE answer_values SET answer_id = answer_id + 100',
          'UPDATE recorded_warnings SET answer_id = answer_id + 100',
        ],
      ),
      (
        'the values',
        false,
        [
          'UPDATE answer_values SET id = id + 100',
          'UPDATE recorded_warnings SET answer_value_id = answer_value_id + 100',
        ],
      ),
      ('the warnings', false, ['UPDATE recorded_warnings SET id = id + 100']),
    ];
    for (final (what, seen, statements) in cases) {
      final f = await makeFixture();
      // The layer opens the file first: a file whose triggers are gone is
      // refused when it is opened (checkTheFile, the kept schema).
      final layer = await openIn(f.dir);
      final db = behindTheTriggers(f);
      for (final statement in statements) {
        db.execute(statement);
      }
      expect(db.select('PRAGMA foreign_key_check'), isEmpty, reason: what);
      final report = await layer.verifyClosedRunHashes();
      expect(report.checkedRuns, f.closed.length, reason: what);
      expect(
        report.mismatches,
        hasLength(seen ? f.closed.length : 0),
        reason: what,
      );
      await layer.close();
    }
  });

  test('CHK-37 a closed run set back to in progress behind the triggers is '
      'still checked while it holds its hash; with its hash removed too, '
      'only the count of the runs checked shows it', () async {
    final f = await makeFixture();
    final layer = await openIn(f.dir);
    final db = behindTheTriggers(f)
      ..execute('DELETE FROM recorded_warnings WHERE run_id = ?', [f.open])
      ..execute('DELETE FROM answer_values WHERE run_id = ?', [f.open])
      ..execute('DELETE FROM answers WHERE run_id = ?', [f.open])
      ..execute('DELETE FROM runs WHERE id = ?', [f.open]);
    expect(await layer.verifyClosedRunHashes(), isA<RunHashReport>());
    db.execute("UPDATE runs SET status = 'in_progress' WHERE id = ?", [
      f.completed,
    ]);
    final report = await layer.verifyClosedRunHashes();
    expect(report.checkedRuns, f.closed.length);
    expect(report.mismatches.map((m) => m.runId), [f.completed]);
    expect(await layer.verifyRunHash(f.completed), isNotNull);
    db.execute(
      'UPDATE runs SET content_hash = NULL, content_hash_form = NULL '
      'WHERE id = ?',
      [f.completed],
    );
    final blind = await layer.verifyClosedRunHashes();
    expect(blind.checkedRuns, f.closed.length - 1);
    expect(blind.mismatches, isEmpty);
    await layer.close();
  });

  test('a mismatch and a report compare by value', () {
    const a = RunHashMismatch(
      runId: 1,
      storedHash: 'h',
      storedForm: 1,
      computedHash: null,
    );
    expect(
      a,
      const RunHashMismatch(
        runId: 1,
        storedHash: 'h',
        storedForm: 1,
        computedHash: null,
      ),
    );
    expect(
      RunHashReport(checkedRuns: 1, mismatches: [a]),
      RunHashReport(checkedRuns: 1, mismatches: [a]),
    );
    expect(
      RunHashReport(checkedRuns: 2, mismatches: [a]),
      isNot(RunHashReport(checkedRuns: 1, mismatches: [a])),
    );
    expect(
      () => RunHashReport(checkedRuns: 1, mismatches: [a]).mismatches.add(a),
      throwsUnsupportedError,
    );
  });
}
