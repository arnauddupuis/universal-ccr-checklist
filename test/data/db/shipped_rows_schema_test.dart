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

// The rules of the schema for the rows that the seeding writes
// (docs/step-7/seeding.md, "Each key of each file"), on database files of
// this machine. Every value is an invented TEST FIXTURE.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as raw;
import 'package:universal_ccr_checklist/core/dates/calendar_date.dart';
import 'package:universal_ccr_checklist/core/numbers/exact_decimal.dart';
import 'package:universal_ccr_checklist/data/db/app_database.dart';
import 'package:universal_ccr_checklist/data/db/local_database.dart';
import 'package:universal_ccr_checklist/data/db/open_local_database.dart';

import 'support.dart';

Matcher _refusedBy(ConstraintKind kind) => throwsA(
  isA<ConstraintViolationException>().having((e) => e.kind, 'kind', kind),
);

/// Test fixture: a file that cannot grow beyond a few pages, so that the
/// creation of the schema fails half way, as on a phone whose storage is
/// full. An engineering bound of this test.
void _smallFile(raw.Database database) {
  configureConnection(database);
  database.execute('PRAGMA max_page_count = 8;');
}

void main() {
  test('a list whose kind is undecided is never run', () async {
    final db = await openIn(testFolder());
    final s = await seed(db);
    final undecided = await db.addDefinition(
      NewDefinition(
        modelId: s.modelId,
        definitionKey: 'invented-model.undecided',
        version: '1',
        kind: null,
        origin: Origin.shipped,
        bodyJson: inventedDefinitionJson,
      ),
    );
    expect((await db.definition(undecided))!.kind, isNull);
    await expectLater(
      db.startRun(
        NewRun(
          unitId: s.unitId,
          definitionId: undecided,
          date: CalendarDate(2026, 1, 2),
          origin: RunOrigin.app,
          cellTypesJson: inventedCellTypesJson,
          appTextsJson: inventedAppTextsJson,
        ),
      ),
      _refusedBy(ConstraintKind.rule),
    );
    await db.close();
  });

  test(
    'no value is written about a cell whose type has an undecided kind',
    () async {
      final db = await openIn(testFolder());
      final s = await seed(db);
      final type = await db.addCellType(
        typeKey: 'invented-undecided-type',
        technology: null,
        levels: const [],
      );
      expect(
        (await db.cellTypes()).singleWhere((t) => t.id == type).technology,
        isNull,
      );
      final cell = await db.addCell(
        NewCell(unitId: s.unitId, cellTypeId: type, position: 2),
      );
      final run = await startInventedRun(db, s);
      await expectLater(
        db.saveValue(
          run,
          'invented.R1',
          'mv-air',
          subject: CellSubject(cell),
          number: ExactDecimal.parse('9.5'),
        ),
        _refusedBy(ConstraintKind.check),
      );
      expect(await db.valuesOf(run), isEmpty);
      await db.close();
    },
  );

  test('a level holds the columns of its form, and only those', () async {
    final dir = testFolder();
    final db = await openIn(dir);
    final s = await seed(db);
    await db.close();
    final file = raw.sqlite3.open(databaseFile(dir).path);
    addTearDown(file.close);
    String insert(String key, String columns, String values) =>
        'INSERT INTO cell_type_levels (level_key, applies_to, cell_type_id, '
        'quantity, edited, form$columns) VALUES '
        "('$key', 'type', ${s.cellTypeId}, 'q', 0$values)";
    final accepted = [
      insert(
        'bound',
        ', level, side, number_raises_level, value_unscaled, value_scale, unit',
        ", 'bound', 'info', 'low', 0, 75, 1, 'mV'",
      ),
      insert(
        'tolerance',
        ', level, value_unscaled, value_scale, distance_unscaled, '
            'distance_scale, distance_raises_level, unit',
        ", 'tolerance', 'info', 75, 1, 2, 0, 1, 'mV'",
      ),
      insert('part', ', part_key', ", 'part', 'invented-part'"),
      insert('undecided', '', ", 'undecided'"),
    ];
    for (final statement in accepted) {
      file.execute(statement);
    }
    final refused = [
      // A bound without its side, with a distance, with a part.
      insert(
        'b1',
        ', level, number_raises_level, value_unscaled, value_scale, unit',
        ", 'bound', 'info', 0, 75, 1, 'mV'",
      ),
      insert(
        'b2',
        ', level, side, number_raises_level, value_unscaled, value_scale, '
            'unit, distance_unscaled, distance_scale',
        ", 'bound', 'info', 'low', 0, 75, 1, 'mV', 2, 0",
      ),
      insert(
        'b3',
        ', level, side, number_raises_level, value_unscaled, value_scale, '
            'unit, part_key',
        ", 'bound', 'info', 'low', 0, 75, 1, 'mV', 'p'",
      ),
      // A tolerance with a side.
      insert(
        't1',
        ', level, side, value_unscaled, value_scale, distance_unscaled, '
            'distance_scale, distance_raises_level, unit',
        ", 'tolerance', 'info', 'low', 75, 1, 2, 0, 1, 'mV'",
      ),
      // A part with a number; an undecided limit with a number or a level.
      insert(
        'p1',
        ', part_key, value_unscaled, value_scale',
        ", 'part', 'p', 75, 1",
      ),
      insert('u1', ', value_unscaled, value_scale', ", 'undecided', 75, 1"),
      insert('u2', ', level', ", 'undecided', 'info'"),
      // An edited level that is not a bound or a tolerance.
      'INSERT INTO cell_type_levels (level_key, applies_to, quantity, edited, '
          "form, part_key) VALUES ('e1', 'all', 'q', 1, 'part', 'p')",
      // A level of one type with no type, of every type with one.
      'INSERT INTO cell_type_levels (level_key, applies_to, quantity, edited, '
          "form) VALUES ('s1', 'type', 'q', 0, 'undecided')",
      'INSERT INTO cell_type_levels (level_key, applies_to, cell_type_id, '
          "quantity, edited, form) VALUES ('s2', 'all', ${s.cellTypeId}, "
          "'q', 0, 'undecided')",
    ];
    for (final statement in refused) {
      expect(
        () => file.execute(statement),
        throwsA(
          isA<raw.SqliteException>().having(
            (e) => e.message,
            'message',
            contains('CHECK constraint failed'),
          ),
        ),
        reason: statement,
      );
    }
  });

  test(
    'only a shipped row can be retired; only a shipped model has no name',
    () async {
      final db = await openIn(testFolder());
      await expectLater(
        db.addModel(
          NewModel(
            modelKey: 'invented-user-model',
            name: null,
            origin: Origin.created,
            cellCounts: {3},
          ),
        ),
        _refusedBy(ConstraintKind.check),
      );
      final shipped = await db.addModel(
        NewModel(
          modelKey: 'invented-shipped-model',
          name: null,
          origin: Origin.shipped,
          cellCounts: {3},
        ),
      );
      expect((await db.model(shipped))!.name, isNull);
      await db.close();
      final dir = testFolder();
      final first = await openIn(dir);
      final s = await seed(first);
      final created = await first.addDefinition(
        NewDefinition(
          modelId: s.modelId,
          definitionKey: 'invented-model.created',
          version: '1',
          kind: DefinitionKind.checklist,
          origin: Origin.created,
          bodyJson: inventedDefinitionJson,
        ),
      );
      await first.close();
      final file = raw.sqlite3.open(databaseFile(dir).path);
      addTearDown(file.close);
      for (final statement in [
        'UPDATE checklist_definitions SET retired = 1 WHERE id = $created',
        "UPDATE models SET origin = 'created', retired = 1 "
            'WHERE id = ${s.modelId}',
        'UPDATE cell_types SET retired = 2',
      ]) {
        expect(
          () => file.execute(statement),
          throwsA(isA<raw.SqliteException>()),
          reason: statement,
        );
      }
      file.execute(
        'UPDATE checklist_definitions SET retired = 1 '
        'WHERE id = ${s.definitionId}',
      );
    },
  );

  test('a new file is created in one transaction with its version: a '
      'creation that stops half way leaves no table, and the next start '
      'creates it', () async {
    final dir = testFolder();
    final file = databaseFile(dir);
    final dying = AppDriftDatabase(NativeDatabase(file, setup: _smallFile));
    await expectLater(dying.customSelect('SELECT 1').get(), throwsA(anything));
    await dying.close();
    final tool = raw.sqlite3.open(file.path);
    expect(tool.userVersion, 0);
    expect(
      tool.select('SELECT count(*) AS n FROM sqlite_master').single['n'],
      0,
    );
    tool.close();
    final db = await openIn(dir);
    await seed(db);
    expect(await db.models(), hasLength(1));
    await db.close();
    expect(File(file.path).existsSync(), isTrue);
  });
}
