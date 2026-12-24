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

// A reader of the layer that meets a text it cannot decode never leaves the
// layer unable to write (review of part b of the second wave, database, S1):
// the connection keeps no prepared statement between two uses
// (open_local_database.dart, `cachePreparedStatements: false`), so a
// statement that failed while SQLite stepped is finished at once and holds
// no read of the file; once another connection has written, the next write
// of the layer still goes through, where it failed with "database is locked".
//
// Every value is an invented TEST FIXTURE (support.dart).
import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/data/db/local_database.dart';

import '../immutability_test.dart' show RunsFixture, makeFixture, rawOpen;
import 'support.dart';

/// Bytes that are not UTF-8, as a text.
const String _notUtf8 = "CAST(x'ff' AS TEXT)";

void main() {
  final cases =
      <(String, String, Future<Object?> Function(LocalDatabase, RunsFixture))>[
        (
          'run, a closed run',
          'UPDATE runs SET notes = $_notUtf8 WHERE id = #C',
          (l, f) => l.run(f.completed),
        ),
        (
          'run, the run in progress',
          'UPDATE runs SET notes = $_notUtf8 WHERE id = #O',
          (l, f) => l.run(f.open),
        ),
        (
          'runInProgress',
          'UPDATE runs SET notes = $_notUtf8 WHERE id = #O',
          (l, f) => l.runInProgress(),
        ),
        (
          'runsOf, the first run listed',
          'UPDATE runs SET notes = $_notUtf8 WHERE id = #C',
          (l, f) => l.runsOf(f.s.unitId),
        ),
        (
          'answersOf',
          "UPDATE answers SET step_key = CAST(x'ff' || CAST(step_key AS BLOB) "
              'AS TEXT) WHERE run_id = #C',
          (l, f) => l.answersOf(f.completed),
        ),
        (
          'valuesOf',
          'UPDATE answer_values SET text_value = $_notUtf8 WHERE run_id = #C',
          (l, f) => l.valuesOf(f.completed),
        ),
        (
          'warningsOf',
          'UPDATE recorded_warnings SET cause = $_notUtf8 WHERE run_id = #C',
          (l, f) => l.warningsOf(f.completed),
        ),
        (
          'batteryValues',
          'UPDATE answer_values SET value_key = $_notUtf8 '
              'WHERE run_id = #C AND battery_name IS NOT NULL',
          (l, f) => l.batteryValues(f.s.unitId, 'invented battery'),
        ),
      ];
  for (final (reader, damage, read) in cases) {
    test('a text that is not UTF-8 met by $reader: after another connection '
        'wrote, the layer writes, again and again', () async {
      final f = await makeFixture();
      // The layer opens the file first: a file whose triggers are gone is
      // refused when it is opened (checkTheFile, the kept schema).
      final layer = await openIn(f.dir);
      final tool = rawOpen(f.dir)..execute('PRAGMA foreign_keys = OFF');
      for (final t in tool.select(
        "SELECT name FROM sqlite_master WHERE type = 'trigger' "
        "AND name LIKE '%closed%'",
      )) {
        tool.execute('DROP TRIGGER "${t['name']}"');
      }
      tool.execute(
        damage.replaceAll('#C', '${f.completed}').replaceAll('#O', '${f.open}'),
      );
      await expectLater(
        read(layer, f),
        throwsA(isA<DatabaseFailureException>()),
        reason: reader,
      );
      for (var i = 0; i < 3; i++) {
        tool.execute('UPDATE models SET name = ? WHERE id = ?', [
          'Invented name $i',
          f.s.modelId,
        ]);
        await layer.saveRunText(
          f.open,
          RunTextField.location,
          'Invented place $i',
        );
      }
      expect(
        tool.select('SELECT location FROM runs WHERE id = ?', [
          f.open,
        ]).single['location'],
        'Invented place 2',
      );
      await layer.close();
    });
  }
}
