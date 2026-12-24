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

// A shipped row that the installed application no longer ships is retired
// (docs/step-7/seeding.md, "The rules of the seeding"): no run starts on a
// retired list and no unit is added to a retired model, held by the database
// on any connection and reported by the layer as ConstraintKind.retired; a
// run in progress on a list retired meanwhile is still completed, aborted or
// cancelled (review of part b of the second wave, database S3 and seeding
// S2).
//
// Every value is an invented TEST FIXTURE (support.dart).
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as raw;
import 'package:universal_ccr_checklist/core/dates/calendar_date.dart';
import 'package:universal_ccr_checklist/data/db/local_database.dart';

import '../immutability_test.dart' show rawOpen;
import 'support.dart';

const _retired = 'retired row';

Matcher _refusedAsRetired() => throwsA(
  isA<ConstraintViolationException>()
      .having((e) => e.kind, 'kind', ConstraintKind.retired)
      .having((e) => e.message, 'message', startsWith(_retired)),
);

void main() {
  test('through the layer, a run on a retired list and a unit of a retired '
      'model are refused as retired, and nothing is written', () async {
    final dir = testFolder();
    final db = await openIn(dir);
    final s = await seed(db);
    rawOpen(dir)
      ..execute(
        'UPDATE checklist_definitions SET retired = 1 '
        'WHERE id = ${s.definitionId}',
      )
      ..execute('UPDATE models SET retired = 1 WHERE id = ${s.modelId}');
    await expectLater(startInventedRun(db, s), _refusedAsRetired());
    await expectLater(
      db.addUnit(
        NewUnit(modelId: s.modelId, name: 'Invented second unit', cellCount: 3),
      ),
      _refusedAsRetired(),
    );
    expect(await db.runInProgress(), isNull);
    expect(await db.units(), hasLength(1));
    // Shipped again, the list runs again (the seeding sets retired to 0).
    rawOpen(dir)
      ..execute(
        'UPDATE checklist_definitions SET retired = 0 '
        'WHERE id = ${s.definitionId}',
      )
      ..execute('UPDATE models SET retired = 0 WHERE id = ${s.modelId}');
    expect(await startInventedRun(db, s), isPositive);
    await db.close();
  });

  for (final foreignKeys in [false, true]) {
    for (final recursive in [false, true]) {
      final mode =
          'foreign keys ${foreignKeys ? 'on' : 'off'}, recursive triggers '
          '${recursive ? 'on' : 'off'}';
      test('($mode) the database itself refuses a run on a retired list, a '
          'unit added to a retired model or moved to one', () async {
        final dir = testFolder();
        final db = await openIn(dir);
        final s = await seed(db);
        await db.close();
        final tool = rawOpen(dir)
          ..execute('PRAGMA foreign_keys = ${foreignKeys ? 1 : 0}')
          ..execute('PRAGMA recursive_triggers = ${recursive ? 1 : 0}')
          ..execute(
            "INSERT INTO models (model_key, name, origin, retired) VALUES "
            "('invented-gone', NULL, 'shipped', 1)",
          );
        final gone = tool.lastInsertRowId;
        tool
          ..execute(
            'INSERT INTO model_cell_counts (model_id, cell_count) '
            'VALUES ($gone, 3)',
          )
          ..execute(
            'UPDATE checklist_definitions SET retired = 1 '
            'WHERE id = ${s.definitionId}',
          );
        for (final statement in [
          'INSERT INTO runs (unit_id, definition_id, definition_key, status, '
              'run_date, origin, definition_json, cell_types_json, '
              'app_texts_json, altered, definition_origin, unit_cell_count, '
              'unit_hardware_options_json, started_at, last_changed_at) '
              "SELECT u.id, d.id, d.definition_key, 'in_progress', "
              "'2026-01-02', 'app', d.body_json, '[]', '{}', d.altered, "
              "d.origin, u.cell_count, '[\"invented-option\"]', 0, 0 "
              'FROM units u, checklist_definitions d '
              'WHERE u.id = ${s.unitId} AND d.id = ${s.definitionId}',
          "INSERT INTO units (model_id, name, cell_count) VALUES ($gone, "
              "'Invented', 3)",
          'UPDATE units SET model_id = $gone WHERE id = ${s.unitId}',
        ]) {
          expect(
            () => tool.execute(statement),
            throwsA(
              isA<raw.SqliteException>()
                  .having((e) => e.extendedResultCode, 'code', 1811)
                  .having((e) => e.message, 'message', startsWith(_retired)),
            ),
            reason: statement,
          );
        }
        expect(tool.select('SELECT count(*) AS n FROM runs').single['n'], 0);
      });
    }
  }

  test('a run in progress on a list that is retired meanwhile is still '
      'completed, aborted or cancelled, and its model is retired with it '
      '"An aborted checklist is kept in the history and is immutable like a '
      'completed one."', () async {
    final dir = testFolder();
    final db = await openIn(dir);
    final s = await seed(db);
    void retire(int value) => rawOpen(dir)
      ..execute(
        'UPDATE checklist_definitions SET retired = $value '
        'WHERE id = ${s.definitionId}',
      )
      ..execute('UPDATE models SET retired = $value WHERE id = ${s.modelId}');
    for (final close in <Future<void> Function(int)>[
      db.completeRun,
      (id) => db.abortRun(id, reason: 'Invented reason'),
      db.cancelRun,
    ]) {
      retire(0);
      final run = await startInventedRun(db, s);
      retire(1);
      await db.saveValue(run, 'invented.R1', 'invented-value', text: 'x');
      await close(run);
      expect(await db.runInProgress(), isNull);
    }
    final report = await db.verifyClosedRunHashes();
    expect(report.checkedRuns, 2);
    expect(report.mismatches, isEmpty);
    expect((await db.runsOf(s.unitId)).map((r) => r.status), [
      RunStatus.completed,
      RunStatus.aborted,
    ]);
    // A date of the run can still be set while it is in progress.
    retire(0);
    final run = await startInventedRun(db, s);
    retire(1);
    await db.saveRunDateTime(run, CalendarDate(2026, 1, 3), null);
    await db.completeRun(run);
    await db.close();
  });
}
