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

// The cell types are protected as the units, the cells, the models and the
// definitions are (docs/step-7/database.md, "What a run points to"; review of
// part b of the second wave, database, R3): a type that a cell or a value
// points to is not deleted, given another identifier or type_key, or written
// again, on any connection; and deleting a type never deletes its levels in
// cascade, since a level may hold an edit of the user (the plan, "Upgrades":
// "The user's edits of levels are kept, as edits").
//
// REQUIREMENTS.md, "Checklists": CHK-37 "An aborted checklist is kept in the
// history and is immutable like a completed one." The values of a closed run
// hold the key of the type of their cell: the type stays.
//
// Every value is an invented TEST FIXTURE (support.dart).
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as raw;

import '../immutability_test.dart' show makeFixture, rawOpen;
import 'run_hash_storage_test.dart' show everything;
import 'support.dart';

const _pointed = 'row that a run points to: cell_types';

/// The four modes of a connection: foreign keys and recursive triggers, each
/// on and off.
const _modes = [(false, false), (false, true), (true, false), (true, true)];

void _expectPointed(raw.Database db, String statement) => expect(
  () => db.execute(statement),
  throwsA(
    isA<raw.SqliteException>()
        .having((e) => e.extendedResultCode, 'code', 1811)
        .having((e) => e.message, 'message', startsWith(_pointed)),
  ),
  reason: statement,
);

int _count(raw.Database db, String table, [String where = '1']) =>
    db.select('SELECT count(*) AS n FROM "$table" WHERE $where').single['n']
        as int;

void main() {
  for (final (foreignKeys, recursive) in _modes) {
    final mode =
        'foreign keys ${foreignKeys ? 'on' : 'off'}, recursive triggers '
        '${recursive ? 'on' : 'off'}';
    test('CHK-37 ($mode) a cell type that a cell or a value of a run points '
        'to is not deleted, given another key or written again, also through '
        'a cell that was moved to another type since', () async {
      final f = await makeFixture();
      final db = rawOpen(f.dir)
        ..execute('PRAGMA foreign_keys = ${foreignKeys ? 1 : 0}')
        ..execute('PRAGMA recursive_triggers = ${recursive ? 1 : 0}');
      final type = f.s.cellTypeId;
      db.execute(
        "INSERT INTO cell_types (type_key, technology) VALUES ('invented-free', "
        "'galvanic')",
      );
      final free = db.lastInsertRowId;
      final before = everything(db);
      for (final statement in [
        'DELETE FROM cell_types WHERE id = $type',
        'UPDATE cell_types SET id = 900 WHERE id = $type',
        'UPDATE cell_types SET rowid = 900 WHERE id = $type',
        'UPDATE cell_types SET id = $type WHERE id = $free',
        "REPLACE INTO cell_types (id, type_key, technology) VALUES ($type, "
            "'invented-type', 'galvanic')",
        "INSERT OR REPLACE INTO cell_types (type_key, technology) VALUES "
            "('invented-type', 'galvanic')",
        "INSERT INTO cell_types (type_key, technology) VALUES ('invented-type', "
            "'galvanic') ON CONFLICT (type_key) DO UPDATE SET retired = 1",
        "UPDATE OR REPLACE cell_types SET type_key = 'invented-type' "
            'WHERE id = $free',
      ]) {
        _expectPointed(db, statement);
      }
      expect(everything(db), before);
      // The cell moves to another type (a correction of milestone M4): the
      // values of the closed runs still hold the key of the first type.
      db.execute(
        'UPDATE cells SET cell_type_id = $free WHERE id = ${f.s.cellId}',
      );
      expect(_count(db, 'cells', 'cell_type_id = $type'), 0);
      _expectPointed(db, 'DELETE FROM cell_types WHERE id = $type');
      _expectPointed(db, 'UPDATE cell_types SET id = 901 WHERE id = $type');
      // What stays open: its kind, its retired mark and its key (database.md,
      // "What the seeding of the shipped rows may and may not do").
      db.execute(
        "UPDATE cell_types SET technology = 'galvanic', retired = 1 "
        'WHERE id = $type',
      );
      // Renamed while no cell points to it, no value holds its new key: the
      // type can then go. The values keep their own copy of its key and its
      // kind, so the closed runs read as before (the hash below).
      db.execute(
        "UPDATE cell_types SET type_key = 'invented-renamed' WHERE id = $type",
      );
      if (foreignKeys) {
        // Its level still points to it: the foreign key holds it.
        expect(
          () => db.execute('DELETE FROM cell_types WHERE id = $type'),
          throwsA(isA<raw.SqliteException>()),
        );
      } else {
        db.execute('DELETE FROM cell_types WHERE id = $type');
        expect(_count(db, 'cell_types', 'id = $type'), 0);
        expect(_count(db, 'cell_type_levels', 'cell_type_id = $type'), 1);
      }
      expect(
        _count(db, 'answer_values', "cell_type_key = 'invented-type'"),
        greaterThan(0),
      );
      // A type that nothing points to may be renamed and deleted.
      db.execute(
        "INSERT INTO cell_types (type_key, technology) VALUES "
        "('invented-unused', 'galvanic')",
      );
      final unused = db.lastInsertRowId;
      db
        ..execute(
          "UPDATE cell_types SET type_key = 'invented-unused-2' "
          'WHERE id = $unused',
        )
        ..execute('DELETE FROM cell_types WHERE id = $unused');
      expect(_count(db, 'cell_types', 'id = $unused'), 0);
      final layer = await openIn(f.dir);
      final report = await layer.verifyClosedRunHashes();
      expect(report.checkedRuns, f.closed.length);
      expect(report.mismatches, isEmpty);
      await layer.close();
    });

    test('($mode) deleting a cell type never deletes its levels, edited or '
        'not; writing it again keeps them', () async {
      final f = await makeFixture();
      final db = rawOpen(f.dir)
        ..execute('PRAGMA foreign_keys = ${foreignKeys ? 1 : 0}')
        ..execute('PRAGMA recursive_triggers = ${recursive ? 1 : 0}');
      // A type that no cell and no value points to, with a level the user
      // edited.
      db.execute(
        "INSERT INTO cell_types (type_key, technology) VALUES ('invented-alone', "
        "'galvanic')",
      );
      final alone = db.lastInsertRowId;
      db.execute(
        'INSERT INTO cell_type_levels (level_key, applies_to, cell_type_id, '
        'quantity, form, level, side, number_raises_level, value_unscaled, '
        "value_scale, unit, edited) VALUES ('invented-alone.LV1', 'type', "
        "$alone, 'millivoltsInAir', 'bound', 'warning', 'low', 0, 725, 2, "
        "'mV', 1)",
      );
      String levels() => db
          .select(
            'SELECT * FROM cell_type_levels WHERE cell_type_id = $alone '
            'ORDER BY id',
          )
          .map((r) => '$r')
          .join('\n');
      final kept = levels();
      expect(kept, isNotEmpty);
      // Written again under its own key: the levels stay.
      db.execute(
        "REPLACE INTO cell_types (id, type_key, technology) VALUES ($alone, "
        "'invented-alone', 'galvanic')",
      );
      expect(levels(), kept);
      if (foreignKeys) {
        // Its levels point to it: the foreign key refuses the delete.
        expect(
          () => db.execute('DELETE FROM cell_types WHERE id = $alone'),
          throwsA(isA<raw.SqliteException>()),
        );
        expect(_count(db, 'cell_types', 'id = $alone'), 1);
      } else {
        // A tool that left the foreign keys off deletes the type, never its
        // levels.
        db.execute('DELETE FROM cell_types WHERE id = $alone');
        expect(_count(db, 'cell_types', 'id = $alone'), 0);
      }
      expect(levels(), kept);
    });
  }
}
