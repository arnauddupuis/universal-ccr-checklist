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

/// Helpers of the database tests. Every value here is a TEST FIXTURE,
/// invented: no limit, level, duration or text of a real rebreather.
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/core/dates/calendar_date.dart';
import 'package:universal_ccr_checklist/core/dates/clock_time.dart';
import 'package:universal_ccr_checklist/core/numbers/exact_decimal.dart';
import 'package:universal_ccr_checklist/data/db/local_database.dart';
import 'package:universal_ccr_checklist/data/db/open_local_database.dart';

/// A fixed clock: 2026-01-02 03:04:05 UTC, invented.
DateTime fixedNow() => DateTime.utc(2026, 1, 2, 3, 4, 5);

/// A folder of this machine for one test, removed when the test ends.
Directory testFolder() {
  final dir = Directory.systemTemp.createTempSync('ccr_db_test_');
  addTearDown(() {
    if (dir.existsSync()) dir.deleteSync(recursive: true);
  });
  return dir;
}

/// The database file of [dir].
File databaseFile(Directory dir) => File('${dir.path}/$databaseFileName');

/// Opens the database of [dir] on a file of this machine, with no device.
Future<LocalDatabase> openIn(Directory dir) =>
    openLocalDatabase(databaseFile(dir), now: fixedNow);

/// Opens the database of [dir] with the clock [now].
Future<LocalDatabase> openLocalDatabaseAt(
  Directory dir,
  DateTime Function() now,
) => openLocalDatabase(databaseFile(dir), now: now);

/// Opens the database of [dir], with a temporary folder of its own for
/// SQLite.
Future<LocalDatabase> openLocalDatabaseWithTemp(Directory dir) {
  final temp = Directory('${dir.path}/tmp')..createSync();
  return openLocalDatabase(
    databaseFile(dir),
    temporaryDirectory: temp.path,
    now: fixedNow,
  );
}

/// An invented definition body, a JSON text: this layer never reads it.
const String inventedDefinitionJson = '{"invented": "fixture"}';

/// An invented frozen copy of the cell types file: an empty JSON array (this
/// layer never reads it).
const String inventedCellTypesJson = '[]';

/// An invented frozen copy of the application texts file, a JSON text in no
/// format that the application reads (this layer never reads it).
const String inventedAppTextsJson = '{"invented": "application texts"}';

/// An invented level of a cell type: a bound, invented. Its quantity is a
/// word of the file format (the database refuses an edit in a unit that the
/// quantity of the level does not allow); its number is invented.
CellTypeLevel inventedLevel({
  String levelKey = 'invented-level',
  String value = '7.25',
}) => CellTypeLevel(
  levelKey: levelKey,
  scope: LevelScope.type,
  quantity: 'millivoltsInAir',
  limit: BoundLevel(
    level: WarningLevel.warning,
    side: LimitSide.low,
    numberRaisesLevel: false,
    value: ExactDecimal.parse(value),
    unit: 'mV',
  ),
);

/// The shipped row of the level [levelId] for `LocalDatabase.editLevel`,
/// as a TEST FIXTURE: the level as the database holds it, its cell type
/// named by its key. Before any edit, and after a seeding, the stored row of
/// a level is its shipped value; the tests of this layer have no shipped
/// file. Throws a [StateError] when there is no such level.
Future<ShippedLevelRow> shippedAsStored(LocalDatabase db, int levelId) async {
  final level = (await db.levels()).singleWhere((l) => l.id == levelId);
  final types = {for (final t in await db.cellTypes()) t.id: t.typeKey};
  return ShippedLevelRow(
    levelKey: level.levelKey,
    scope: level.scope,
    cellTypeKey: level.scope == LevelScope.type
        ? types[level.cellTypeId]
        : null,
    quantity: level.quantity,
    limit: level.limit,
  );
}

/// The identifiers of the invented data of [seed].
class Seeded {
  Seeded({
    required this.modelId,
    required this.unitId,
    required this.cellTypeId,
    required this.cellId,
    required this.definitionId,
  });

  final int modelId;
  final int unitId;
  final int cellTypeId;
  final int cellId;
  final int definitionId;
}

/// Adds an invented model with 3 or 4 cells and one hardware option, a unit
/// of 3 cells with it, an invented cell type with one level, a cell at
/// position 1 and a checklist definition.
Future<Seeded> seed(LocalDatabase db) async {
  final modelId = await db.addModel(
    NewModel(
      modelKey: 'invented-model',
      name: 'Invented model',
      origin: Origin.shipped,
      cellCounts: {3, 4},
      hardwareOptions: {'invented-option'},
    ),
  );
  final unitId = await db.addUnit(
    NewUnit(
      modelId: modelId,
      name: 'My invented unit',
      cellCount: 3,
      hardwareOptions: const {'invented-option'},
    ),
  );
  final cellTypeId = await db.addCellType(
    typeKey: 'invented-type',
    technology: CellTechnology.galvanic,
    levels: [inventedLevel()],
  );
  final cellId = await db.addCell(
    NewCell(
      unitId: unitId,
      cellTypeId: cellTypeId,
      position: 1,
      installationDate: CalendarDate(2026, 1, 1),
    ),
  );
  final definitionId = await db.addDefinition(
    NewDefinition(
      modelId: modelId,
      definitionKey: 'invented-model.predive',
      version: '1',
      kind: DefinitionKind.checklist,
      origin: Origin.shipped,
      bodyJson: inventedDefinitionJson,
    ),
  );
  return Seeded(
    modelId: modelId,
    unitId: unitId,
    cellTypeId: cellTypeId,
    cellId: cellId,
    definitionId: definitionId,
  );
}

/// Starts an invented run of [s].
Future<int> startInventedRun(LocalDatabase db, Seeded s) => db.startRun(
  NewRun(
    unitId: s.unitId,
    definitionId: s.definitionId,
    date: CalendarDate(2026, 1, 2),
    time: ClockTime(3, 4),
    origin: RunOrigin.app,
    diverName: 'Invented diver',
    cellTypesJson: inventedCellTypesJson,
    appTextsJson: inventedAppTextsJson,
  ),
);

/// An invented frozen copy of the cell types file that is not empty, for
/// the closed runs of [closedRun]: invented keys and numbers, in no format
/// that the application reads (this layer never reads it).
const String inventedLevelsJson =
    '[{"invented-type":"invented-type","levels":'
    '[{"invented-level":"invented-level","value":"7.25"}]}]';

/// An invented frozen copy of the application texts file for the closed runs
/// of [closedRun], other than [inventedAppTextsJson].
const String inventedClosedAppTextsJson =
    '{"invented": "application texts of a closed run"}';

/// A run of [s] that holds a value in every field of the canonical form of
/// its hash (docs/step-7/database.md, "Fields of version 1"): its texts, a
/// timer and the time held, steps passed, failed, skipped and not answered,
/// a value about a cell, a value about a battery with a number and a text, a
/// warning about the answer and the value with a whole bound edited by the
/// user, a warning of another level on the other side, and a warning of a
/// third level whose limit is a centre and a tolerance; then completed
/// ([aborted] false) or aborted, with a reason. So that a migration that
/// loses any field of a closed run, or reads one of its words otherwise,
/// changes its hash. [solidStateCellId], when given, is a cell of a solid
/// state type, which the run holds a value about too.
///
/// Where a field has a value that a default would also give, the run holds
/// another one (review of the corrections, N3): it is typed from paper, its
/// copy of the levels is not empty, and it runs [definitionId] when given (a
/// created, altered definition in `makeFixture`). Its frozen copies of the
/// cell types and application texts files are [cellTypesJson] and
/// [appTextsJson] (`makeFixture` gives copies that decode). Its closing instant comes
/// after its start only on a database whose clock moves (`makeFixture`).
/// Returns its identifier.
Future<int> closedRun(
  LocalDatabase db,
  Seeded s, {
  required bool aborted,
  int? definitionId,
  String cellTypesJson = inventedLevelsJson,
  String appTextsJson = inventedClosedAppTextsJson,
  RunOrigin origin = RunOrigin.typed,
  int? solidStateCellId,
}) async {
  final runId = await db.startRun(
    NewRun(
      unitId: s.unitId,
      definitionId: definitionId ?? s.definitionId,
      date: CalendarDate(2026, 1, 2),
      time: ClockTime(3, 4),
      origin: origin,
      diverName: 'Invented diver',
      cellTypesJson: cellTypesJson,
      appTextsJson: appTextsJson,
    ),
  );
  await db.saveRunText(runId, RunTextField.notes, 'Invented notes');
  await db.saveRunText(runId, RunTextField.location, 'Invented location');
  await db.saveRunText(runId, RunTextField.buddy, 'Invented buddy');
  await db.saveStepState(runId, 'invented.R1', StepState.passed);
  await db.saveStepState(runId, 'invented.R3', StepState.failed);
  await db.saveStepState(runId, 'invented.R4', StepState.skipped);
  await db.saveStepTimer(
    runId,
    'invented.R1',
    startedAt: DateTime.utc(2026, 1, 2, 3, 0),
    held: const Duration(seconds: 61),
  );
  final valueId = await db.saveValue(
    runId,
    'invented.R1',
    'mv-air',
    subject: CellSubject(s.cellId),
    number: ExactDecimal.parse('9.50'),
  );
  await db.saveValue(
    runId,
    'invented.R2',
    'voltage',
    subject: const BatterySubject('invented battery'),
    number: ExactDecimal.parse('3.4'),
    text: 'Invented text',
  );
  if (solidStateCellId != null) {
    await db.saveValue(
      runId,
      'invented.R1',
      'mv-air',
      subject: CellSubject(solidStateCellId),
      number: ExactDecimal.parse('8.75'),
    );
  }
  final answers = await db.answersOf(runId);
  await db.recordWarning(
    NewWarning(
      runId: runId,
      level: WarningLevel.info,
      cause: 'invented-cause',
      answerId: answers.first.id,
      answerValueId: valueId,
      limit: AppliedLimit(
        limitKey: 'invented-limit',
        side: LimitSide.low,
        value: ExactDecimal.parse('7.25'),
        unit: 'mV',
        numberRaisesLevel: true,
        source: 'user',
        editedByUser: true,
      ),
    ),
  );
  await db.recordWarning(
    NewWarning(
      runId: runId,
      level: WarningLevel.critical,
      cause: 'invented-other-cause',
      answerId: answers.first.id,
      limit: AppliedLimit(
        limitKey: 'invented-other-limit',
        side: LimitSide.high,
        value: ExactDecimal.parse('12.5'),
        unit: 'V',
        numberRaisesLevel: false,
        source: 'printed',
        editedByUser: false,
      ),
    ),
  );
  await db.recordWarning(
    NewWarning(
      runId: runId,
      level: WarningLevel.warning,
      cause: 'invented-tolerance-cause',
      answerValueId: valueId,
      limit: AppliedLimit(
        limitKey: 'invented-tolerance',
        value: ExactDecimal.parse('10.00'),
        unit: 'mV',
        distance: ExactDecimal.parse('0.5'),
        distanceRaisesLevel: aborted,
        source: 'printed',
      ),
    ),
  );
  if (aborted) {
    await db.abortRun(runId, reason: 'Invented reason');
  } else {
    await db.completeRun(runId);
  }
  return runId;
}
