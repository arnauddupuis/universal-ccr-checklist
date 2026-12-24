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

// The kept file of the current version of the schema:
// test/data/db/kept/closed_runs_v<version>.sqlite, a database written by the
// layer of that version, holding a completed, an aborted and an open run in
// which every hashed field holds a value, with the hashes that this code
// stored (docs/step-7/database.md, "Adding a schema version", point 5), and
// from version 2 on the rows of `addRowsOfVersion2` beside the runs. The
// migration test of every later version starts from it, and never computes
// its hashes again.
//
// At each run of the tests, this file only checks that the kept file of the
// current version exists. It writes it on request only, once per version of
// the schema, from the root of the project:
//
//   flutter test --dart-define=WRITE_KEPT_FILE=true test/data/db/kept/kept_file_test.dart
//
// and never over a kept file. Every value is an invented TEST FIXTURE
// (support.dart).
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/core/dates/calendar_date.dart';
import 'package:universal_ccr_checklist/data/db/app_database.dart';
import 'package:universal_ccr_checklist/data/db/local_database.dart';
import 'package:universal_ccr_checklist/data/db/manufacture_date.dart';

import '../../immutability_test.dart' show RunsFixture, makeFixture;
import '../support.dart';

/// Whether this run was asked to write the kept file.
const bool _write = bool.fromEnvironment('WRITE_KEPT_FILE');

/// Adds to the database of [f] what version 2 holds beside the runs
/// (docs/step-7/database.md, "Version 2"), written by the layer: the
/// settings of the diver's data (a name, Imperial, the unit of the runs
/// chosen as the default one); a second unit of 4 cells whose fourth cell
/// was removed and which went back to 3, whose first cell was changed, and
/// which is archived; a notification of the cell of the runs scheduled and
/// another one shown. The kept file of version 2 holds them, so that the
/// migration of every later version keeps them (migration_test.dart,
/// `expectRowsOfVersion2`).
Future<void> addRowsOfVersion2(RunsFixture f) async {
  final db = await openIn(f.dir);
  try {
    await db.setDiverName('Invented diver');
    await db.setMeasurementSystem(MeasurementSystem.imperial);
    await db.chooseDefaultUnit(f.s.unitId);
    final unit = await db.addUnit(
      NewUnit(
        modelId: f.s.modelId,
        name: 'Archived invented unit',
        cellCount: 4,
      ),
    );
    final first = await db.addCell(
      NewCell(
        unitId: unit,
        cellTypeId: f.s.cellTypeId,
        position: 1,
        manufactureDate: ManufactureDate.tryParse('2025-08'),
        installationDate: CalendarDate(2025, 10, 1),
      ),
    );
    final fourth = await db.addCell(
      NewCell(
        unitId: unit,
        cellTypeId: f.s.cellTypeId,
        position: 4,
        installationDate: CalendarDate(2025, 10, 1),
      ),
    );
    await db.setCellRemovalDate(fourth, CalendarDate(2025, 11, 1));
    await db.correctUnit(unit, UnitCorrection(cellCount: 3));
    await db.changeCell(
      unit,
      1,
      cellTypeId: f.s.cellTypeId,
      date: CalendarDate(2025, 12, 1),
    );
    expect((await db.cell(first))!.removalDate, CalendarDate(2025, 12, 1));
    await db.archiveUnit(unit, CalendarDate(2026, 1, 1));
    await db.rememberCellNotification(
      CellNotification(
        cellId: f.s.cellId,
        levelKey: 'invented-level',
        nearingStart: CalendarDate(2026, 11, 1),
        state: NotificationState.scheduled,
      ),
    );
    await db.rememberCellNotification(
      CellNotification(
        cellId: f.s.cellId,
        levelKey: 'invented-other-level',
        nearingStart: CalendarDate(2026, 6, 1),
        state: NotificationState.shown,
      ),
    );
  } finally {
    await db.close();
  }
}

void main() {
  test('the kept file of the current version of the schema exists, written '
      'once on request, never over itself', () async {
    final drift = AppDriftDatabase(NativeDatabase.memory());
    final version = drift.schemaVersion;
    await drift.close();
    final kept = File('test/data/db/kept/closed_runs_v$version.sqlite');
    if (!_write) {
      expect(
        kept.existsSync(),
        isTrue,
        reason:
            'write it: flutter test --dart-define=WRITE_KEPT_FILE=true '
            'test/data/db/kept/kept_file_test.dart',
      );
      return;
    }
    if (kept.existsSync()) {
      fail(
        '${kept.path} exists: a kept file is never written again '
        '(docs/step-7/database.md, "Adding a schema version")',
      );
    }
    final f = await makeFixture();
    if (version >= 2) await addRowsOfVersion2(f);
    final file = databaseFile(f.dir);
    // The layer closed the file: everything is in it, no journal beside it.
    for (final suffix in ['-wal', '-shm', '-journal']) {
      expect(File('${file.path}$suffix').existsSync(), isFalse);
    }
    file.copySync(kept.path);
  });
}
