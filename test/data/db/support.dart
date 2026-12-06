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

/// An invented frozen copy of the cell-type levels: an empty JSON array, as
/// for a checklist that has no cell level.
const String inventedCellTypesJson = '[]';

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
    levels: [
      CellTypeLevel(
        levelKey: 'invented-level',
        factor: 'invented-factor',
        side: LimitSide.low,
        level: WarningLevel.warning,
        value: ExactDecimal.parse('7.25'),
        unit: 'mV',
        numberRaisesLevel: false,
      ),
    ],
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
    definitionJson: inventedDefinitionJson,
    cellTypesJson: inventedCellTypesJson,
  ),
);

/// A run of [s] with an answer, two values and a warning, then completed
/// ([aborted] false) or aborted. Returns its identifier.
Future<int> closedRun(
  LocalDatabase db,
  Seeded s, {
  required bool aborted,
}) async {
  final runId = await startInventedRun(db, s);
  await db.saveStepState(runId, 'invented.R1', StepState.passed);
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
  );
  final answers = await db.answersOf(runId);
  await db.recordWarning(
    NewWarning(
      runId: runId,
      level: WarningLevel.info,
      cause: 'invented-cause',
      answerId: answers.first.id,
      answerValueId: valueId,
    ),
  );
  if (aborted) {
    await db.abortRun(runId, reason: 'Invented reason', contentHash: 'h-a');
  } else {
    await db.completeRun(runId, contentHash: 'h-c');
  }
  return runId;
}
