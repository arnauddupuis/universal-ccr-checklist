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

// The local database on a file of this machine, with no device. Every value
// is an invented TEST FIXTURE (support.dart).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as raw;
import 'package:universal_ccr_checklist/core/dates/calendar_date.dart';
import 'package:universal_ccr_checklist/core/dates/clock_time.dart';
import 'package:universal_ccr_checklist/core/numbers/exact_decimal.dart';
import 'package:universal_ccr_checklist/data/db/drift_local_database.dart'
    show mapDatabaseError;
import 'package:universal_ccr_checklist/data/db/local_database.dart';
import 'package:universal_ccr_checklist/data/db/manufacture_date.dart';
import 'package:universal_ccr_checklist/data/db/open_local_database.dart';

import 'support.dart';

/// Throws a [ConstraintViolationException] of [kind].
Matcher throwsConstraint(ConstraintKind kind) => throwsA(
  isA<ConstraintViolationException>().having((e) => e.kind, 'kind', kind),
);

/// A second invented model, of 2 cells, with a unit, a cell, a checklist and
/// a reminder of its own.
Future<Seeded> seedOtherModel(LocalDatabase db, int cellTypeId) async {
  final modelId = await db.addModel(
    NewModel(
      modelKey: 'invented-other-model',
      name: 'Invented other model',
      origin: Origin.created,
      cellCounts: {2},
    ),
  );
  final unitId = await db.addUnit(
    NewUnit(modelId: modelId, name: 'My other unit', cellCount: 2),
  );
  final cellId = await db.addCell(
    NewCell(unitId: unitId, cellTypeId: cellTypeId, position: 1),
  );
  final definitionId = await db.addDefinition(
    NewDefinition(
      modelId: modelId,
      definitionKey: 'invented-other-model.predive',
      version: '1',
      kind: DefinitionKind.checklist,
      origin: Origin.created,
      bodyJson: inventedDefinitionJson,
    ),
  );
  await db.addDefinition(
    NewDefinition(
      modelId: modelId,
      definitionKey: 'invented-other-model.reminder',
      version: '1',
      kind: DefinitionKind.reminder,
      origin: Origin.created,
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

/// Starts a run of [s] on [date] at [time].
Future<int> startRunOn(
  LocalDatabase db,
  Seeded s,
  CalendarDate date,
  ClockTime? time,
) => db.startRun(
  NewRun(
    unitId: s.unitId,
    definitionId: s.definitionId,
    date: date,
    time: time,
    origin: RunOrigin.typed,
    cellTypesJson: inventedCellTypesJson,
    appTextsJson: inventedAppTextsJson,
  ),
);

void main() {
  group('the file', () {
    test(
      'DATA-05 "The data needs to be saved locally on the device as a sqlite '
      'or json database.": one SQLite file, durable write mode',
      () async {
        final dir = testFolder();
        final db = await openIn(dir);
        final settings = await db.connectionSettings();
        await db.close();
        final header = databaseFile(dir).openSync().readSync(16);
        expect(String.fromCharCodes(header), 'SQLite format 3\u0000');
        // docs/step-5/research/storage.md, section 2: "WAL mode with
        // `synchronous=FULL`"; FULL is 2 in SQLite.
        expect(
          settings,
          const ConnectionSettings(
            journalMode: 'wal',
            synchronous: 2,
            foreignKeys: true,
            recursiveTriggers: true,
          ),
        );
      },
    );

    test('the settings of the connection hold after a reopen', () async {
      final dir = testFolder();
      await (await openIn(dir)).close();
      final db = await openIn(dir);
      final settings = await db.connectionSettings();
      await db.close();
      expect(settings.journalMode, 'wal');
      expect(settings.synchronous, 2);
      expect(settings.foreignKeys, isTrue);
      expect(settings.recursiveTriggers, isTrue);
    });

    test('a connection that cannot get the durable write mode fails: SQLite '
        'answers a refused WAL with the mode it kept, not with an error', () {
      // A database in memory cannot be in WAL mode.
      final memory = raw.sqlite3.openInMemory();
      addTearDown(memory.close);
      expect(
        () => configureConnection(memory),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            contains('journal_mode'),
          ),
        ),
      );
    });

    test('a file that cannot be opened fails with a DatabaseFailureException '
        'that holds no type of the database package', () async {
      final dir = testFolder();
      // A folder where the file should be.
      Directory(databaseFile(dir).path).createSync();
      await expectLater(
        openIn(dir),
        throwsA(
          isA<DatabaseFailureException>()
              .having((e) => e.causeType, 'causeType', isNotEmpty)
              .having((e) => e.causeStackTrace, 'stack', isNotNull),
        ),
      );
    });

    test(
      'the temporary folder given to SQLite is set for the process; the '
      'SQLite that ships keeps its temporary data in memory by default',
      () async {
        final dir = testFolder();
        final temp = Directory('${dir.path}/tmp');
        final db = await openLocalDatabaseWithTemp(dir);
        expect(raw.sqlite3.tempDirectory, temp.path);
        expect((await db.connectionSettings()).journalMode, 'wal');
        await db.close();
        final memory = raw.sqlite3.openInMemory();
        addTearDown(memory.close);
        final options = [
          for (final r in memory.select('PRAGMA compile_options'))
            r.values.single,
        ];
        expect(options, contains('TEMP_STORE=2'));
      },
    );
  });

  group('models, units and cells', () {
    test(
      'MOD-01a "A CCR model is a type of rebreather (Sidewinder, JJ, etc.)." '
      'MOD-01b "Checklists are attached to a model."',
      () async {
        final db = await openIn(testFolder());
        final s = await seed(db);
        final o = await seedOtherModel(db, s.cellTypeId);
        final model = await db.model(s.modelId);
        expect(
          model,
          ModelRow(
            id: s.modelId,
            modelKey: 'invented-model',
            name: 'Invented model',
            origin: Origin.shipped,
            cellCounts: {3, 4},
            hardwareOptions: {'invented-option'},
            retired: false,
          ),
        );
        expect((await db.model(o.modelId))!.cellCounts, {2});
        expect((await db.model(o.modelId))!.hardwareOptions, isEmpty);
        expect(await db.model(999), isNull);
        expect((await db.models()).map((m) => m.id), [s.modelId, o.modelId]);
        // The definitions of one model are not those of the other.
        final mine = await db.definitionsOf(s.modelId);
        expect(mine.map((d) => d.id), [s.definitionId]);
        final d = mine.single;
        expect(d, await db.definition(s.definitionId));
        expect(d.modelId, s.modelId);
        expect(d.definitionKey, 'invented-model.predive');
        expect(d.version, '1');
        expect(d.kind, DefinitionKind.checklist);
        expect(d.origin, Origin.shipped);
        expect(d.altered, isFalse);
        expect(d.copiedFromId, isNull);
        expect(d.bodyJson, inventedDefinitionJson);
        final others = await db.definitionsOf(o.modelId);
        expect(others.map((d) => d.kind), [
          DefinitionKind.checklist,
          DefinitionKind.reminder,
        ]);
        expect(others.every((d) => d.modelId == o.modelId), isTrue);
        expect(await db.definitionsOf(999), isEmpty);
        // A checklist cannot exist without its model.
        await expectLater(
          db.addDefinition(
            const NewDefinition(
              modelId: 999,
              definitionKey: 'x',
              version: '1',
              kind: DefinitionKind.reminder,
              origin: Origin.created,
              bodyJson: '{}',
            ),
          ),
          throwsConstraint(ConstraintKind.foreignKey),
        );
        expect(await db.definition(999), isNull);
        await db.close();
      },
    );

    test('a model key is used once', () async {
      final db = await openIn(testFolder());
      await seed(db);
      await expectLater(
        db.addModel(
          NewModel(
            modelKey: 'invented-model',
            name: 'x',
            origin: Origin.created,
            cellCounts: {3},
          ),
        ),
        throwsConstraint(ConstraintKind.unique),
      );
      await db.close();
    });

    test('a definition altered from a shipped one says so', () async {
      final db = await openIn(testFolder());
      final s = await seed(db);
      final copy = await db.addDefinition(
        NewDefinition(
          modelId: s.modelId,
          definitionKey: 'invented-model.predive.copy',
          version: '1',
          kind: DefinitionKind.checklist,
          origin: Origin.created,
          altered: true,
          copiedFromId: s.definitionId,
          bodyJson: inventedDefinitionJson,
        ),
      );
      final d = await db.definition(copy);
      expect(d!.altered, isTrue);
      expect(d.copiedFromId, s.definitionId);
      expect(d.origin, Origin.created);
      await db.close();
    });

    test('a definition must be JSON text', () async {
      final db = await openIn(testFolder());
      final s = await seed(db);
      await expectLater(
        db.addDefinition(
          NewDefinition(
            modelId: s.modelId,
            definitionKey: 'k',
            version: '1',
            kind: DefinitionKind.checklist,
            origin: Origin.imported,
            bodyJson: 'not json',
          ),
        ),
        throwsConstraint(ConstraintKind.check),
      );
      await db.close();
    });

    test('MOD-02a "A CCR unit is a rebreather owned by the user." MOD-02b "Its '
        'O2 cells and its checklist history belong to it."', () async {
      final db = await openIn(testFolder());
      final s = await seed(db);
      final o = await seedOtherModel(db, s.cellTypeId);
      final unit = await db.unit(s.unitId);
      expect(
        unit,
        UnitRow(
          id: s.unitId,
          modelId: s.modelId,
          name: 'My invented unit',
          cellCount: 3,
          hardwareOptions: {'invented-option'},
        ),
      );
      expect(await db.unit(999), isNull);
      expect((await db.units()).map((u) => u.id), [s.unitId, o.unitId]);
      // Its cells, and not those of the other unit.
      expect((await db.cellsOf(s.unitId)).map((c) => c.id), [s.cellId]);
      expect((await db.cellsOf(o.unitId)).map((c) => c.id), [o.cellId]);
      // Its checklist history, and not that of the other unit.
      final mine = await closedRun(db, s, aborted: false);
      final theirs = await startInventedRun(db, o);
      await db.completeRun(theirs);
      final open = await startInventedRun(db, s);
      expect((await db.runsOf(s.unitId)).map((r) => r.id), [mine, open]);
      expect((await db.runsOf(o.unitId)).map((r) => r.id), [theirs]);
      expect(await db.runsOf(999), isEmpty);
      // A value of a run of one unit cannot be about a cell of the other.
      await expectLater(
        db.saveValue(
          open,
          'invented.R1',
          'mv',
          subject: CellSubject(o.cellId),
          number: ExactDecimal.parse('1'),
        ),
        throwsConstraint(ConstraintKind.rule),
      );
      expect(await db.answersOf(open), isEmpty);
      await db.close();
    });

    test('a run is of a checklist of the model of its unit, never of a '
        'reminder ("A reminder is text only: it is never run")', () async {
      final db = await openIn(testFolder());
      final s = await seed(db);
      final o = await seedOtherModel(db, s.cellTypeId);
      final reminder = (await db.definitionsOf(o.modelId))
          .firstWhere((d) => d.kind == DefinitionKind.reminder)
          .id;
      for (final (unit, definition) in [
        (o.unitId, reminder),
        (s.unitId, o.definitionId),
      ]) {
        await expectLater(
          db.startRun(
            NewRun(
              unitId: unit,
              definitionId: definition,
              date: CalendarDate(2026, 1, 2),
              origin: RunOrigin.app,
              cellTypesJson: inventedCellTypesJson,
              appTextsJson: inventedAppTextsJson,
            ),
          ),
          throwsConstraint(ConstraintKind.rule),
        );
      }
      await expectLater(
        db.startRun(
          NewRun(
            unitId: 999,
            definitionId: s.definitionId,
            date: CalendarDate(2026, 1, 2),
            origin: RunOrigin.app,
            cellTypesJson: inventedCellTypesJson,
            appTextsJson: inventedAppTextsJson,
          ),
        ),
        throwsStateError,
      );
      await expectLater(
        db.startRun(
          NewRun(
            unitId: s.unitId,
            definitionId: 999,
            date: CalendarDate(2026, 1, 2),
            origin: RunOrigin.app,
            cellTypesJson: inventedCellTypesJson,
            appTextsJson: inventedAppTextsJson,
          ),
        ),
        throwsStateError,
      );
      expect(await db.runInProgress(), isNull);
      await db.close();
    });

    test('a unit has a number of cells that its model allows', () async {
      final db = await openIn(testFolder());
      final s = await seed(db);
      await expectLater(
        db.addUnit(NewUnit(modelId: s.modelId, name: 'u', cellCount: 5)),
        throwsConstraint(ConstraintKind.foreignKey),
      );
      final four = await db.addUnit(
        NewUnit(modelId: s.modelId, name: 'u4', cellCount: 4),
      );
      expect((await db.unit(four))!.cellCount, 4);
      await db.close();
    });

    test('a unit has only hardware options of its model', () async {
      final db = await openIn(testFolder());
      final s = await seed(db);
      await expectLater(
        db.addUnit(
          NewUnit(
            modelId: s.modelId,
            name: 'u',
            cellCount: 3,
            hardwareOptions: const {'not-an-option'},
          ),
        ),
        throwsConstraint(ConstraintKind.foreignKey),
      );
      expect((await db.units()).length, 1);
      await db.close();
    });

    test('a cell sits at a position that its unit has', () async {
      final db = await openIn(testFolder());
      final s = await seed(db);
      await expectLater(
        db.addCell(
          NewCell(unitId: s.unitId, cellTypeId: s.cellTypeId, position: 4),
        ),
        throwsConstraint(ConstraintKind.rule),
      );
      await db.close();
    });

    test('a cell may have no manufacture date ("When a cell has no manufacture '
        'date") and no installation date (question R2 is open)', () async {
      final db = await openIn(testFolder());
      final s = await seed(db);
      final id = await db.addCell(
        NewCell(unitId: s.unitId, cellTypeId: s.cellTypeId, position: 2),
      );
      final cell = (await db.cellsOf(s.unitId)).firstWhere((c) => c.id == id);
      expect(cell.manufactureDate, isNull);
      expect(cell.installationDate, isNull);
      expect(cell.removalDate, isNull);
      await db.close();
    });

    test(
      'a manufacture date is a month, with or without a day ("On my cells the '
      'manufacture date is just a year and a month, with no day")',
      () async {
        final db = await openIn(testFolder());
        final s = await seed(db);
        await db.addCell(
          NewCell(
            unitId: s.unitId,
            cellTypeId: s.cellTypeId,
            position: 2,
            manufactureDate: ManufactureDate.month(2025, 8),
          ),
        );
        await db.addCell(
          NewCell(
            unitId: s.unitId,
            cellTypeId: s.cellTypeId,
            position: 3,
            manufactureDate: ManufactureDate.day(CalendarDate(2025, 8, 14)),
          ),
        );
        final cells = await db.cellsOf(s.unitId);
        expect(cells[1].manufactureDate, ManufactureDate.month(2025, 8));
        expect(cells[1].manufactureDate!.day, isNull);
        expect(
          cells[2].manufactureDate,
          ManufactureDate.day(CalendarDate(2025, 8, 14)),
        );
        await db.close();
      },
    );

    test('a removed cell keeps its identity and its removal date', () async {
      final db = await openIn(testFolder());
      final s = await seed(db);
      await db.setCellRemovalDate(s.cellId, CalendarDate(2026, 6, 1));
      final replacement = await db.addCell(
        NewCell(
          unitId: s.unitId,
          cellTypeId: s.cellTypeId,
          position: 1,
          installationDate: CalendarDate(2026, 6, 1),
        ),
      );
      final cells = await db.cellsOf(s.unitId);
      expect(cells.map((c) => c.id), [s.cellId, replacement]);
      expect(cells.first.removalDate, CalendarDate(2026, 6, 1));
      expect(cells.first.installationDate, CalendarDate(2026, 1, 1));
      await expectLater(
        db.setCellRemovalDate(999, CalendarDate(2026, 6, 1)),
        throwsStateError,
      );
      // Removed before it was installed: refused, as a refusal that a screen
      // can explain (review of the first wave of M4, S3).
      await expectLater(
        db.setCellRemovalDate(replacement, CalendarDate(2026, 5, 1)),
        throwsA(
          isA<RefusalException>().having(
            (e) => e.refusal,
            'refusal',
            Refusal.removalBeforeInstallation,
          ),
        ),
      );
      await db.close();
    });
  });

  group('cell types', () {
    test('a level remembers whether it is shipped or edited', () async {
      final db = await openIn(testFolder());
      final s = await seed(db);
      final shipped = (await db.levelsOf(s.cellTypeId)).single;
      expect(shipped.edited, isFalse);
      expect(shipped.levelKey, 'invented-level');
      expect(shipped.quantity, 'millivoltsInAir');
      expect(shipped.scope, LevelScope.type);
      expect(shipped.cellTypeId, s.cellTypeId);
      expect(shipped.limit, inventedLevel().limit);
      final bound = shipped.limit as BoundLevel;
      // The shipped level, taken before the edit: after it, the stored row
      // holds the edit and is no longer the shipped one (decision D41 (d)).
      final shippedRow = await shippedAsStored(db, shipped.id!);
      await db.editLevel(
        shipped.id!,
        BoundLevel(
          level: bound.level,
          side: bound.side,
          numberRaisesLevel: bound.numberRaisesLevel,
          value: ExactDecimal.parse('7.50'),
          unit: bound.unit,
        ),
        shipped: shippedRow,
      );
      final edited = (await db.levelsOf(s.cellTypeId)).single;
      expect(edited.edited, isTrue);
      expect((edited.limit as BoundLevel).value.toString(), '7.50');
      expect(edited == shipped, isFalse);
      expect(edited, (await db.levelsOf(s.cellTypeId)).single);
      expect(
        edited.hashCode,
        (await db.levelsOf(s.cellTypeId)).single.hashCode,
      );
      await expectLater(
        db.editLevel(999, bound, shipped: shippedRow),
        throwsStateError,
      );
      // Only a bound or a tolerance is edited: a part or an undecided limit
      // is not a number the user can give.
      await expectLater(
        db.editLevel(
          shipped.id!,
          const PartLevel('invented-part'),
          shipped: shippedRow,
        ),
        throwsArgumentError,
      );
      await expectLater(
        db.editLevel(shipped.id!, const UndecidedLevel(), shipped: shippedRow),
        throwsArgumentError,
      );
      await db.close();
    });

    test(
      'an edit is refused, before anything is written, in a unit that the '
      'quantity of the level does not allow, on a level whose limit is that '
      'of a part of a worksheet definition, and on a level of a quantity '
      'the file format does not know (review of part b, seeding, S1)',
      () async {
        final db = await openIn(testFolder());
        final s = await seed(db);
        final part = await db.addCellType(
          typeKey: 'invented-part-type',
          technology: CellTechnology.galvanic,
          levels: const [
            CellTypeLevel(
              levelKey: 'invented-part-level',
              scope: LevelScope.type,
              quantity: 'linearity',
              limit: PartLevel('invented.WP4'),
            ),
            CellTypeLevel(
              levelKey: 'invented-unknown-quantity',
              scope: LevelScope.type,
              quantity: 'invented-quantity',
              limit: UndecidedLevel(),
            ),
          ],
        );
        final shipped = (await db.levelsOf(s.cellTypeId)).single;
        final [partLevel, unknown] = await db.levelsOf(part);
        BoundLevel inUnit(String unit) => BoundLevel(
          level: WarningLevel.warning,
          side: LimitSide.low,
          numberRaisesLevel: false,
          value: ExactDecimal.parse('7.5'),
          unit: unit,
        );
        final before = await db.levels();
        // The quantity of the invented level is millivolts in air: in mV only.
        for (final unit in ['years', 'V', '%', 'invented-unit']) {
          await expectLater(
            db.editLevel(
              shipped.id!,
              inUnit(unit),
              shipped: await shippedAsStored(db, shipped.id!),
            ),
            throwsArgumentError,
            reason: unit,
          );
        }
        await expectLater(
          db.editLevel(
            partLevel.id!,
            inUnit('%'),
            shipped: await shippedAsStored(db, partLevel.id!),
          ),
          throwsArgumentError,
        );
        await expectLater(
          db.editLevel(
            unknown.id!,
            inUnit('mV'),
            // As shipped: a bound of a quantity the format does not know.
            shipped: ShippedLevelRow(
              levelKey: unknown.levelKey,
              scope: LevelScope.type,
              cellTypeKey: 'invented-part-type',
              quantity: unknown.quantity,
              limit: inUnit('mV'),
            ),
          ),
          throwsArgumentError,
        );
        expect(await db.levels(), before);
        await db.editLevel(
          shipped.id!,
          inUnit('mV'),
          shipped: await shippedAsStored(db, shipped.id!),
        );
        expect((await db.levelsOf(s.cellTypeId)).single.edited, isTrue);
        await db.close();
      },
    );

    test('the cell types, each with its levels, and the kind of a cell as the '
        'file format writes it', () async {
      final db = await openIn(testFolder());
      final s = await seed(db);
      final solid = await db.addCellType(
        typeKey: 'invented-solid',
        technology: CellTechnology.solidState,
        levels: const [],
      );
      final types = await db.cellTypes();
      expect(types.map((t) => t.id), [s.cellTypeId, solid]);
      expect(types.first.technology, CellTechnology.galvanic);
      expect(types.first.levels, await db.levelsOf(s.cellTypeId));
      expect(
        types.last,
        CellTypeRow(
          id: solid,
          typeKey: 'invented-solid',
          technology: CellTechnology.solidState,
          retired: false,
          levels: const [],
        ),
      );
      expect(CellTechnology.solidState.storageName, 'solidState');
      await expectLater(
        db.addCellType(
          typeKey: 'invented-solid',
          technology: CellTechnology.galvanic,
          levels: const [],
        ),
        throwsConstraint(ConstraintKind.unique),
      );
      await db.close();
    });
  });

  group('runs and answers', () {
    test('a run starts in progress with its header', () async {
      final db = await openIn(testFolder());
      final s = await seed(db);
      final runId = await startInventedRun(db, s);
      final run = (await db.run(runId))!;
      expect(run.status, RunStatus.inProgress);
      expect(run.date, CalendarDate(2026, 1, 2));
      expect(run.time, ClockTime(3, 4));
      expect(run.origin, RunOrigin.app);
      expect(run.diverName, 'Invented diver');
      expect(run.definitionJson, inventedDefinitionJson);
      expect(run.cellTypesJson, inventedCellTypesJson);
      expect(run.altered, isFalse);
      expect(run.contentHash, isNull);
      expect(run.abortReason, isNull);
      expect(run.startedAt, fixedNow());
      expect(run.lastChangedAt, fixedNow());
      expect(await db.runInProgress(), run);
      expect(await db.run(999), isNull);
      await db.close();
    });

    test('REQUIREMENTS.md, "Checklists": "Its metadata record that it has been '
        'altered by the user, and its records are marked as modified from the '
        'original": a run copies the altered mark of its definition', () async {
      final db = await openIn(testFolder());
      final s = await seed(db);
      final copy = await db.addDefinition(
        NewDefinition(
          modelId: s.modelId,
          definitionKey: 'invented-model.predive.copy',
          version: '1',
          kind: DefinitionKind.checklist,
          origin: Origin.created,
          altered: true,
          copiedFromId: s.definitionId,
          bodyJson: inventedDefinitionJson,
        ),
      );
      final runId = await db.startRun(
        NewRun(
          unitId: s.unitId,
          definitionId: copy,
          date: CalendarDate(2026, 1, 2),
          origin: RunOrigin.app,
          cellTypesJson: inventedCellTypesJson,
          appTextsJson: inventedAppTextsJson,
        ),
      );
      expect((await db.run(runId))!.altered, isTrue);
      await db.cancelRun(runId);
      final plain = await startInventedRun(db, s);
      expect((await db.run(plain))!.altered, isFalse);
      await db.close();
    });

    test('never more than one run in progress', () async {
      final db = await openIn(testFolder());
      final s = await seed(db);
      await startInventedRun(db, s);
      await expectLater(
        startInventedRun(db, s),
        throwsA(isA<RunAlreadyInProgressException>()),
      );
      await db.close();
    });

    test('no run in progress when every run is closed', () async {
      final db = await openIn(testFolder());
      final s = await seed(db);
      await closedRun(db, s, aborted: false);
      expect(await db.runInProgress(), isNull);
      await db.close();
    });

    // The number of this requirement is left out on purpose: it belongs to
    // milestone M7 (the screens), and tools/gate.py counts a requirement as
    // proven wherever a test names it. This test proves the storage side only.
    test('"The diver can abort at any moment." (REQUIREMENTS.md, '
        '"Checklists"): a run takes the frozen copy of its cell-type levels '
        'when it starts, so it can be aborted at once', () async {
      final dir = testFolder();
      final db = await openIn(dir);
      final s = await seed(db);
      final runId = await db.startRun(
        NewRun(
          unitId: s.unitId,
          definitionId: s.definitionId,
          date: CalendarDate(2026, 1, 2),
          origin: RunOrigin.app,
          cellTypesJson: inventedCellTypesJson,
          appTextsJson: inventedAppTextsJson,
        ),
      );
      await db.abortRun(runId, reason: null);
      final run = (await db.run(runId))!;
      expect(run.status, RunStatus.aborted);
      expect(run.cellTypesJson, inventedCellTypesJson);
      // The copy is never left out, not even while the run is in progress:
      // since schema version 2 the trigger that keeps the copies of a run in
      // progress refuses it first (decision D40 (h)), the column stays NOT
      // NULL behind it.
      final other = await startInventedRun(db, s);
      final file = raw.sqlite3.open(databaseFile(dir).path);
      addTearDown(file.close);
      expect(
        () => file.execute(
          'UPDATE runs SET cell_types_json = NULL WHERE id = ?',
          [other],
        ),
        throwsA(
          isA<raw.SqliteException>().having(
            (e) => e.message,
            'message',
            startsWith('run keeps its unit, its definition'),
          ),
        ),
      );
      expect((await db.run(other))!.cellTypesJson, inventedCellTypesJson);
      await db.completeRun(other);
      await db.close();
    });

    test('the header fields are saved one by one', () async {
      final db = await openIn(testFolder());
      final s = await seed(db);
      final runId = await startInventedRun(db, s);
      await db.saveRunText(runId, RunTextField.notes, 'Invented notes');
      await db.saveRunText(runId, RunTextField.location, 'Invented site');
      await db.saveRunText(runId, RunTextField.buddy, 'Invented buddy');
      await db.saveRunText(runId, RunTextField.diverName, null);
      await db.saveRunDateTime(runId, CalendarDate(2025, 12, 31), null);
      final run = (await db.run(runId))!;
      expect(run.notes, 'Invented notes');
      expect(run.location, 'Invented site');
      expect(run.buddy, 'Invented buddy');
      expect(run.diverName, isNull);
      expect(run.date, CalendarDate(2025, 12, 31));
      expect(run.time, isNull);
      await expectLater(
        db.saveRunText(999, RunTextField.notes, 'x'),
        throwsStateError,
      );
      await db.close();
    });

    test('the four states of a step, and the timer of a timed step', () async {
      final db = await openIn(testFolder());
      final s = await seed(db);
      final runId = await startInventedRun(db, s);
      for (final state in StepState.values) {
        await db.saveStepState(runId, 'invented.R1', state);
        expect((await db.answersOf(runId)).single.state, state);
      }
      final started = DateTime.utc(2026, 1, 2, 3, 5);
      await db.saveStepTimer(
        runId,
        'invented.R9',
        startedAt: started,
        held: const Duration(seconds: 42, milliseconds: 5),
      );
      final timed = (await db.answersOf(runId))
          .firstWhere((a) => a.stepKey == 'invented.R9');
      expect(timed.state, StepState.notAnswered);
      expect(timed.timerStartedAt, started);
      expect(timed.held, const Duration(seconds: 42, milliseconds: 5));
      await db.saveStepTimer(runId, 'invented.R9', startedAt: null, held: null);
      final cleared = (await db.answersOf(runId))
          .firstWhere((a) => a.stepKey == 'invented.R9');
      expect(cleared.timerStartedAt, isNull);
      expect(cleared.held, isNull);
      await expectLater(
        db.saveStepState(999, 'invented.R1', StepState.passed),
        throwsStateError,
      );
      await db.close();
    });

    test('a value keeps its exact decimal and its scale', () async {
      final db = await openIn(testFolder());
      final s = await seed(db);
      final runId = await startInventedRun(db, s);
      final id = await db.saveValue(
        runId,
        'invented.R1',
        'mv',
        number: ExactDecimal.parse('1.50'),
      );
      var value = (await db.valuesOf(runId)).single;
      expect(value.id, id);
      expect(value.number.toString(), '1.50');
      expect(value.number!.scale, 2);
      expect(value.subject, const NoSubject());
      expect(value.stepKey, 'invented.R1');
      expect(value.valueKey, 'mv');
      // The same value, typed again: the same row.
      final again = await db.saveValue(
        runId,
        'invented.R1',
        'mv',
        number: ExactDecimal.parse('-0.05'),
      );
      expect(again, id);
      value = (await db.valuesOf(runId)).single;
      expect(value.number.toString(), '-0.05');
      // A text value, and a value cleared.
      await db.saveValue(runId, 'invented.R1', 'mv', text: '9.');
      value = (await db.valuesOf(runId)).single;
      expect(value.number, isNull);
      expect(value.text, '9.');
      await db.close();
    });

    test('a number that does not fit is refused before any write', () async {
      final db = await openIn(testFolder());
      final s = await seed(db);
      final runId = await startInventedRun(db, s);
      await expectLater(
        db.saveValue(
          runId,
          'invented.R1',
          'mv',
          number: ExactDecimal.parse('99999999999999999999'),
        ),
        throwsArgumentError,
      );
      expect(await db.answersOf(runId), isEmpty);
      expect((await db.run(runId))!.lastChangedAt, fixedNow());
      await db.close();
    });

    test('a value points to the cell, not to its position', () async {
      final db = await openIn(testFolder());
      final s = await seed(db);
      // The cell is added before the run starts: no cell is installed under
      // a run (decision D41 (a)).
      final other = await db.addCell(
        NewCell(unitId: s.unitId, cellTypeId: s.cellTypeId, position: 2),
      );
      final runId = await startInventedRun(db, s);
      await db.saveValue(
        runId,
        'invented.R1',
        'mv',
        subject: CellSubject(s.cellId),
        number: ExactDecimal.parse('9.1'),
      );
      await db.saveValue(
        runId,
        'invented.R1',
        'mv',
        subject: CellSubject(other),
        number: ExactDecimal.parse('9.2'),
      );
      final values = await db.valuesOf(runId);
      expect(values.map((v) => v.subject), [
        CellSubject(s.cellId),
        CellSubject(other),
      ]);
      expect(values.first.subject.hashCode, CellSubject(s.cellId).hashCode);
      expect((await db.answersOf(runId)).length, 1);
      await expectLater(
        db.saveValue(
          runId,
          'invented.R1',
          'mv',
          subject: const CellSubject(999),
          number: ExactDecimal.parse('1'),
        ),
        throwsConstraint(ConstraintKind.foreignKey),
      );
      await db.close();
    });

    test(
      'CELL-21 "A battery has no identity: a series of voltages per battery of '
      'the unit is enough.": the series of one unit, oldest first, from its '
      'completed and aborted runs',
      () async {
        final db = await openIn(testFolder());
        final s = await seed(db);
        final o = await seedOtherModel(db, s.cellTypeId);
        Future<int> closedWith(
          Seeded on,
          CalendarDate date,
          ClockTime? time,
          String volts, {
          bool abort = false,
        }) async {
          final runId = await startRunOn(db, on, date, time);
          await db.saveValue(
            runId,
            'invented.R2',
            'voltage',
            subject: const BatterySubject('invented battery'),
            number: ExactDecimal.parse(volts),
          );
          if (abort) {
            await db.abortRun(runId, reason: null);
          } else {
            await db.completeRun(runId);
          }
          return runId;
        }

        // Entered out of order: the newest first.
        final march = await closedWith(
          s,
          CalendarDate(2026, 3, 1),
          ClockTime(8, 0),
          '3.30',
        );
        final januaryLate = await closedWith(
          s,
          CalendarDate(2026, 1, 15),
          ClockTime(18, 0),
          '3.40',
          abort: true,
        );
        // The other unit has a battery of the same name.
        await closedWith(o, CalendarDate(2026, 2, 1), null, '1.11');
        final januaryEarly = await closedWith(
          s,
          CalendarDate(2026, 1, 15),
          ClockTime(7, 0),
          '3.45',
        );
        final undated = await closedWith(
          s,
          CalendarDate(2026, 1, 15),
          null,
          '3.50',
        );
        // A run in progress can still be cancelled: not in the series.
        final open = await startRunOn(db, s, CalendarDate(2026, 1, 1), null);
        await db.saveValue(
          open,
          'invented.R2',
          'voltage',
          subject: const BatterySubject('invented battery'),
          number: ExactDecimal.parse('9.99'),
        );
        await db.saveValue(
          open,
          'invented.R2',
          'note',
          subject: const BatterySubject('invented battery'),
          text: 'no number',
        );
        final series = await db.batteryValues(s.unitId, 'invented battery');
        expect(series.map((v) => v.runId), [
          undated,
          januaryEarly,
          januaryLate,
          march,
        ]);
        expect(series.map((v) => v.value.toString()), [
          '3.50',
          '3.45',
          '3.40',
          '3.30',
        ]);
        expect(series[2].status, RunStatus.aborted);
        expect(series.last.status, RunStatus.completed);
        expect(series.last.date, CalendarDate(2026, 3, 1));
        expect(series.last.time, ClockTime(8, 0));
        expect(series.first.time, isNull);
        expect(series.first.stepKey, 'invented.R2');
        expect(series.first.valueKey, 'voltage');
        final theirs = await db.batteryValues(o.unitId, 'invented battery');
        expect(theirs.single.value.toString(), '1.11');
        expect(await db.batteryValues(s.unitId, 'unknown'), isEmpty);
        await db.close();
      },
    );

    test('a warning records its level and the limit applied', () async {
      final db = await openIn(testFolder());
      final s = await seed(db);
      final runId = await startInventedRun(db, s);
      final valueId = await db.saveValue(
        runId,
        'invented.R1',
        'mv',
        number: ExactDecimal.parse('7.00'),
      );
      final answerId = (await db.answersOf(runId)).single.id;
      final limit = AppliedLimit(
        limitKey: 'invented-level',
        side: LimitSide.low,
        value: ExactDecimal.parse('7.25'),
        unit: 'mV',
        numberRaisesLevel: true,
        source: 'invented-source',
        editedByUser: true,
      );
      final id = await db.recordWarning(
        NewWarning(
          runId: runId,
          level: WarningLevel.critical,
          cause: 'invented-cause',
          answerId: answerId,
          answerValueId: valueId,
          limit: limit,
        ),
      );
      await db.recordWarning(
        NewWarning(runId: runId, level: WarningLevel.info, cause: 'no-limit'),
      );
      final warnings = await db.warningsOf(runId);
      expect(
        warnings.first,
        WarningRow(
          id: id,
          runId: runId,
          level: WarningLevel.critical,
          cause: 'invented-cause',
          answerId: answerId,
          answerValueId: valueId,
          limit: limit,
        ),
      );
      final bare = warnings.last;
      expect(bare.answerId, isNull);
      expect(bare.limit, const AppliedLimit());
      expect(bare.limit.editedByUser, isFalse);
      await db.close();
    });

    test('a warning points to an answer of its own run only', () async {
      final db = await openIn(testFolder());
      final s = await seed(db);
      final closed = await closedRun(db, s, aborted: false);
      final answerOfClosed = (await db.answersOf(closed)).first.id;
      final valueOfClosed = (await db.valuesOf(closed)).first.id;
      final runId = await startInventedRun(db, s);
      // The answer or the value of a closed run: refused by immutability,
      // whatever the foreign keys say.
      for (final warning in [
        NewWarning(
          runId: runId,
          level: WarningLevel.info,
          cause: 'c',
          answerId: answerOfClosed,
        ),
        NewWarning(
          runId: runId,
          level: WarningLevel.info,
          cause: 'c',
          answerValueId: valueOfClosed,
        ),
      ]) {
        await expectLater(
          db.recordWarning(warning),
          throwsA(isA<ClosedRunException>()),
        );
      }
      await expectLater(
        db.recordWarning(
          NewWarning(
            runId: runId,
            level: WarningLevel.info,
            cause: 'c',
            answerId: 999,
          ),
        ),
        throwsConstraint(ConstraintKind.foreignKey),
      );
      expect(await db.warningsOf(runId), isEmpty);
      await db.close();
    });

    test(
      'a run is completed with its hash, or aborted with its reason',
      () async {
        final db = await openIn(testFolder());
        final s = await seed(db);
        final completed = await closedRun(db, s, aborted: false);
        final aborted = await closedRun(db, s, aborted: true);
        final c = (await db.run(completed))!;
        expect(c.status, RunStatus.completed);
        expect(c.contentHash, matches(RegExp(r'^[0-9a-f]{64}$')));
        expect(c.contentHashForm, 1);
        expect(c.abortReason, isNull);
        final a = (await db.run(aborted))!;
        expect(a.status, RunStatus.aborted);
        expect(a.contentHash, matches(RegExp(r'^[0-9a-f]{64}$')));
        expect(a.contentHashForm, 1);
        expect(a.abortReason, 'Invented reason');
        await db.close();
      },
    );

    test('an abort may give no reason', () async {
      final db = await openIn(testFolder());
      final s = await seed(db);
      final runId = await startInventedRun(db, s);
      await db.abortRun(runId, reason: null);
      expect((await db.run(runId))!.abortReason, isNull);
      await db.close();
    });

    test('REQUIREMENTS.md, "Checklists": "a cancelled checklist is not '
        'recorded": the run is deleted with its answers, values and warnings, '
        'in one transaction', () async {
      final dir = testFolder();
      final db = await openIn(dir);
      final s = await seed(db);
      final kept = await closedRun(db, s, aborted: false);
      final runId = await startInventedRun(db, s);
      final valueId = await db.saveValue(
        runId,
        'invented.R1',
        'mv',
        subject: CellSubject(s.cellId),
        number: ExactDecimal.parse('1'),
      );
      await db.saveStepState(runId, 'invented.R2', StepState.passed);
      await db.recordWarning(
        NewWarning(
          runId: runId,
          level: WarningLevel.info,
          cause: 'c',
          answerValueId: valueId,
        ),
      );
      await db.cancelRun(runId);
      expect(await db.run(runId), isNull);
      expect(await db.answersOf(runId), isEmpty);
      expect(await db.valuesOf(runId), isEmpty);
      expect(await db.warningsOf(runId), isEmpty);
      // Nothing is left that points to it, and the closed run is whole.
      final file = raw.sqlite3.open(databaseFile(dir).path);
      addTearDown(file.close);
      expect(file.select('PRAGMA foreign_key_check'), isEmpty);
      for (final t in ['answers', 'answer_values', 'recorded_warnings']) {
        expect(
          file.select('SELECT DISTINCT run_id FROM $t').map((r) => r['run_id']),
          [kept],
          reason: t,
        );
      }
      await expectLater(db.cancelRun(runId), throwsStateError);
      // Another run can start.
      await startInventedRun(db, s);
      await db.close();
    });
    test('REQUIREMENTS.md, "Checklists": "a cancelled checklist is not '
        'recorded": a cancel that fails at its last delete leaves the run '
        'whole, with its answers, values and warnings', () async {
      final dir = testFolder();
      final db = await openIn(dir);
      final s = await seed(db);
      final runId = await startInventedRun(db, s);
      final valueId = await db.saveValue(
        runId,
        'invented.R1',
        'mv',
        subject: CellSubject(s.cellId),
        number: ExactDecimal.parse('1'),
      );
      await db.saveStepState(runId, 'invented.R2', StepState.passed);
      await db.recordWarning(
        NewWarning(
          runId: runId,
          level: WarningLevel.info,
          cause: 'c',
          answerValueId: valueId,
        ),
      );
      final run = await db.run(runId);
      final answers = await db.answersOf(runId);
      final values = await db.valuesOf(runId);
      final warnings = await db.warningsOf(runId);
      expect(answers, isNotEmpty);
      expect(values, isNotEmpty);
      expect(warnings, isNotEmpty);
      // An invented trigger, a TEST FIXTURE, refuses the delete of the run,
      // the last delete of a cancel.
      final file = raw.sqlite3.open(databaseFile(dir).path);
      addTearDown(file.close);
      file.execute(
        'CREATE TRIGGER invented_refuse_run_delete BEFORE DELETE ON runs '
        "BEGIN SELECT RAISE(ABORT, 'invented refusal'); END",
      );
      await expectLater(
        db.cancelRun(runId),
        throwsConstraint(ConstraintKind.rule),
      );
      expect(await db.run(runId), run);
      expect(await db.answersOf(runId), answers);
      expect(await db.valuesOf(runId), values);
      expect(await db.warningsOf(runId), warnings);
      file.execute('DROP TRIGGER invented_refuse_run_delete');
      await db.cancelRun(runId);
      expect(await db.run(runId), isNull);
      await db.close();
    });
  });

  group('errors', () {
    test('a refusal is a closed run only when SQLite says so, never because '
        'the values of the statement hold the words of the trigger', () async {
      final db = await openIn(testFolder());
      final s = await seed(db);
      final runId = await startInventedRun(db, s);
      await expectLater(
        db.saveValue(
          runId,
          'invented.R1',
          'v',
          subject: const CellSubject(999),
          text: 'closed run is immutable',
        ),
        throwsConstraint(ConstraintKind.foreignKey),
      );
      await expectLater(
        db.recordWarning(
          NewWarning(
            runId: runId,
            level: WarningLevel.info,
            cause: 'closed run is immutable: recorded_warnings',
            answerId: 999,
          ),
        ),
        throwsConstraint(ConstraintKind.foreignKey),
      );
      await db.completeRun(runId);
      await expectLater(
        db.saveStepState(runId, 'invented.R1', StepState.passed),
        throwsA(
          isA<ClosedRunException>().having(
            (e) => e.message,
            'message',
            'closed run is immutable: runs',
          ),
        ),
      );
      await db.close();
    });

    test('the exceptions say what they are, with no type of the database '
        'package', () {
      expect(
        const ClosedRunException('closed run is immutable: runs').toString(),
        'ClosedRunException: closed run is immutable: runs',
      );
      expect(
        const RunAlreadyInProgressException('m').toString(),
        'RunAlreadyInProgressException: m',
      );
      expect(
        const ConstraintViolationException(
          ConstraintKind.check,
          'm',
        ).toString(),
        'ConstraintViolationException(check): m',
      );
      expect(
        DatabaseFailureException('X', 'm', StackTrace.empty).toString(),
        'DatabaseFailureException(X): m',
      );
    });

    test('every kind of refusal of SQLite has its kind, and anything else is '
        'a failure that keeps the type and the text of its cause', () {
      final stack = StackTrace.current;
      LocalDatabaseException map(int code, String message) => mapDatabaseError(
        raw.SqliteException(extendedResultCode: code, message: message),
        stack,
      );
      final kinds = {
        raw.SqlExtendedError.SQLITE_CONSTRAINT_FOREIGNKEY:
            ConstraintKind.foreignKey,
        raw.SqlExtendedError.SQLITE_CONSTRAINT_CHECK: ConstraintKind.check,
        raw.SqlExtendedError.SQLITE_CONSTRAINT_UNIQUE: ConstraintKind.unique,
        raw.SqlExtendedError.SQLITE_CONSTRAINT_PRIMARYKEY:
            ConstraintKind.unique,
        raw.SqlExtendedError.SQLITE_CONSTRAINT_NOTNULL: ConstraintKind.notNull,
        raw.SqlExtendedError.SQLITE_CONSTRAINT_TRIGGER: ConstraintKind.rule,
        raw.SqlExtendedError.SQLITE_CONSTRAINT_ROWID: ConstraintKind.other,
      };
      for (final MapEntry(key: code, value: kind) in kinds.entries) {
        expect(
          map(code, 'm'),
          isA<ConstraintViolationException>()
              .having((e) => e.kind, 'kind', kind)
              .having((e) => e.message, 'message', 'm'),
          reason: '$code',
        );
      }
      // The words of immutability anywhere but at the start: not a closed run.
      expect(
        map(
          raw.SqlExtendedError.SQLITE_CONSTRAINT_TRIGGER,
          'value of a cell: closed run is immutable',
        ),
        isA<ConstraintViolationException>(),
      );
      expect(
        map(
          raw.SqlExtendedError.SQLITE_CONSTRAINT_CHECK,
          'closed run is immutable',
        ),
        isA<ConstraintViolationException>(),
      );
      final failure = map(raw.SqlError.SQLITE_FULL, 'database or disk is full');
      expect(
        failure,
        isA<DatabaseFailureException>()
            .having((e) => e.causeType, 'causeType', 'SqliteException')
            .having((e) => e.message, 'message', 'database or disk is full')
            .having((e) => e.causeStackTrace, 'stack', stack),
      );
      expect(
        mapDatabaseError(StateError('s'), stack),
        isA<DatabaseFailureException>().having(
          (e) => e.causeType,
          'causeType',
          'StateError',
        ),
      );
    });

    test('a value the database should never hold is reported', () {
      expect(
        () => fromStorageName(StepState.values, (v) => v.storageName, 'bad'),
        throwsStateError,
      );
    });
  });

  group('saving', () {
    test(
      'each write of one answer is durable: another connection reads it '
      'before the first one is closed, and it is there after a reopen',
      () async {
        final dir = testFolder();
        var db = await openIn(dir);
        final s = await seed(db);
        final runId = await startInventedRun(db, s);
        await db.saveStepState(runId, 'invented.R1', StepState.failed);
        await db.saveValue(
          runId,
          'invented.R1',
          'mv',
          subject: CellSubject(s.cellId),
          number: ExactDecimal.parse('8.80'),
        );
        await db.saveRunText(runId, RunTextField.notes, 'typed');
        // A second connection of its own, while the first is still open.
        final other = raw.sqlite3.open(databaseFile(dir).path);
        final seen = other.select(
          'SELECT a.state, v.number_unscaled, v.number_scale, r.notes '
          'FROM answers a JOIN answer_values v ON v.answer_id = a.id '
          'JOIN runs r ON r.id = a.run_id WHERE r.id = ?',
          [runId],
        ).single;
        other.close();
        expect(seen['state'], 'failed');
        expect(seen['number_unscaled'], 880);
        expect(seen['number_scale'], 2);
        expect(seen['notes'], 'typed');
        await db.close();
        db = await openIn(dir);
        expect((await db.runInProgress())!.id, runId);
        expect((await db.answersOf(runId)).single.state, StepState.failed);
        expect((await db.valuesOf(runId)).single.number.toString(), '8.80');
        expect((await db.run(runId))!.notes, 'typed');
        await db.close();
      },
    );

    test('every write of a run marks the run as changed now', () async {
      var now = fixedNow();
      final dir = testFolder();
      final db = await openLocalDatabaseAt(dir, () => now);
      final s = await seed(db);
      final writes = <String, Future<Object?> Function(int)>{
        'saveRunText': (r) => db.saveRunText(r, RunTextField.notes, 'n'),
        'saveRunDateTime': (r) =>
            db.saveRunDateTime(r, CalendarDate(2026, 1, 3), null),
        'saveStepState': (r) =>
            db.saveStepState(r, 'invented.R1', StepState.passed),
        'saveStepTimer': (r) => db.saveStepTimer(
          r,
          'invented.R1',
          startedAt: fixedNow(),
          held: null,
        ),
        'saveValue': (r) => db.saveValue(
          r,
          'invented.R1',
          'mv',
          number: ExactDecimal.parse('1'),
        ),
        'recordWarning': (r) => db.recordWarning(
          NewWarning(runId: r, level: WarningLevel.info, cause: 'c'),
        ),
        'completeRun': (r) => db.completeRun(r),
        'abortRun': (r) => db.abortRun(r, reason: null),
      };
      var runId = await startInventedRun(db, s);
      for (final MapEntry(key: name, value: write) in writes.entries) {
        if ((await db.run(runId))!.status != RunStatus.inProgress) {
          runId = await startInventedRun(db, s);
        }
        now = now.add(const Duration(hours: 7));
        await write(runId);
        expect((await db.run(runId))!.lastChangedAt, now, reason: name);
      }
      await db.close();
    });

    test('a value that fails in the middle leaves nothing behind: one '
        'transaction per field change', () async {
      var now = fixedNow();
      final db = await openLocalDatabaseAt(testFolder(), () => now);
      final s = await seed(db);
      final runId = await startInventedRun(db, s);
      now = now.add(const Duration(hours: 1));
      // The answer of the new step and the time of the run are written
      // before the value, which points to a cell that does not exist.
      await expectLater(
        db.saveValue(
          runId,
          'invented.new',
          'v',
          subject: const CellSubject(999),
          number: ExactDecimal.parse('1'),
        ),
        throwsConstraint(ConstraintKind.foreignKey),
      );
      expect(await db.answersOf(runId), isEmpty);
      expect((await db.run(runId))!.lastChangedAt, fixedNow());
      await db.close();
    });

    test('a warning that fails in the middle leaves nothing behind: one '
        'transaction per field change', () async {
      var now = fixedNow();
      final db = await openLocalDatabaseAt(testFolder(), () => now);
      final s = await seed(db);
      final runId = await startInventedRun(db, s);
      now = now.add(const Duration(hours: 1));
      // The time of the run is written before the warning, which points to
      // an answer that does not exist.
      await expectLater(
        db.recordWarning(
          NewWarning(
            runId: runId,
            level: WarningLevel.info,
            cause: 'c',
            answerId: 999,
          ),
        ),
        throwsConstraint(ConstraintKind.foreignKey),
      );
      expect(await db.warningsOf(runId), isEmpty);
      expect((await db.run(runId))!.lastChangedAt, fixedNow());
      await db.close();
    });
  });

  group('value types', () {
    test(
      'their sets and lists cannot be changed, and they compare by value',
      () {
        final counts = {3, 4};
        final model = NewModel(
          modelKey: 'k',
          name: 'n',
          origin: Origin.created,
          cellCounts: counts,
          hardwareOptions: {'o'},
        );
        counts.add(5);
        expect(model.cellCounts, {3, 4});
        expect(() => model.cellCounts.add(6), throwsUnsupportedError);
        expect(() => model.hardwareOptions.add('p'), throwsUnsupportedError);
        final unit = NewUnit(
          modelId: 1,
          name: 'u',
          cellCount: 3,
          hardwareOptions: {'o'},
        );
        expect(() => unit.hardwareOptions.clear(), throwsUnsupportedError);
        final type = CellTypeRow(
          id: 1,
          typeKey: 't',
          technology: CellTechnology.galvanic,
          retired: false,
          levels: [],
        );
        expect(
          () => type.levels.add(
            const CellTypeLevel(
              levelKey: 'l',
              scope: LevelScope.all,
              quantity: 'q',
              limit: UndecidedLevel(),
            ),
          ),
          throwsUnsupportedError,
        );
        // Equal by value, sets in any order; a model is not its row.
        final same = NewModel(
          modelKey: 'k',
          name: 'n',
          origin: Origin.created,
          cellCounts: {4, 3},
          hardwareOptions: {'o'},
        );
        expect(same, model);
        expect(same.hashCode, model.hashCode);
        expect(
          ModelRow(
            id: 1,
            modelKey: 'k',
            name: 'n',
            origin: Origin.created,
            cellCounts: {3, 4},
            hardwareOptions: {'o'},
            retired: false,
          ),
          isNot(model),
        );
        // 1.50 and 1.5 are equal numbers, but not the same typed value.
        AppliedLimit limit(String v) =>
            AppliedLimit(value: ExactDecimal.parse(v));
        expect(limit('1.50'), isNot(limit('1.5')));
        expect(limit('1.50'), limit('1.50'));
        expect(limit('1.50').hashCode, limit('1.50').hashCode);
        AnswerValueRow value(List<int> ids) => AnswerValueRow(
          id: ids[0],
          runId: 1,
          answerId: 1,
          stepKey: 's',
          valueKey: 'v',
          subject: const BatterySubject('b'),
          number: null,
          text: null,
        );
        expect(value([1]), value([1]));
        expect(value([1]), isNot(value([2])));
        expect(
          const NewCell(unitId: 1, cellTypeId: 1, position: 1),
          const NewCell(unitId: 1, cellTypeId: 1, position: 1),
        );
        expect(
          const CellRow(
            id: 1,
            unitId: 1,
            cellTypeId: 1,
            position: 1,
            manufactureDate: null,
            installationDate: null,
            removalDate: null,
          ),
          isNot(const NewCell(unitId: 1, cellTypeId: 1, position: 1)),
        );
        final run = NewRun(
          unitId: 1,
          definitionId: 1,
          date: CalendarDate(2026, 1, 2),
          origin: RunOrigin.app,
          cellTypesJson: '[]',
          appTextsJson: inventedAppTextsJson,
        );
        expect(
          run,
          NewRun(
            unitId: 1,
            definitionId: 1,
            date: CalendarDate(2026, 1, 2),
            origin: RunOrigin.app,
            cellTypesJson: '[]',
            appTextsJson: inventedAppTextsJson,
          ),
        );
        expect(
          AnswerRow(
            id: 1,
            runId: 1,
            stepKey: 's',
            state: StepState.passed,
            timerStartedAt: null,
            held: Duration.zero,
          ),
          isNot(
            AnswerRow(
              id: 1,
              runId: 1,
              stepKey: 's',
              state: StepState.passed,
              timerStartedAt: null,
              held: null,
            ),
          ),
        );
        final battery = BatteryValue(
          runId: 1,
          status: RunStatus.completed,
          date: CalendarDate(2026, 1, 2),
          time: null,
          stepKey: 's',
          valueKey: 'v',
          value: ExactDecimal.parse('3.40'),
        );
        expect(
          battery,
          isNot(
            BatteryValue(
              runId: 1,
              status: RunStatus.completed,
              date: CalendarDate(2026, 1, 2),
              time: null,
              stepKey: 's',
              valueKey: 'v',
              value: ExactDecimal.parse('3.4'),
            ),
          ),
        );
        expect(
          const NewDefinition(
            modelId: 1,
            definitionKey: 'd',
            version: '1',
            kind: DefinitionKind.checklist,
            origin: Origin.created,
            bodyJson: '{}',
          ),
          isNot(
            const NewDefinition(
              modelId: 1,
              definitionKey: 'd',
              version: '2',
              kind: DefinitionKind.checklist,
              origin: Origin.created,
              bodyJson: '{}',
            ),
          ),
        );
        expect(
          const NewWarning(runId: 1, level: WarningLevel.info, cause: 'c'),
          const NewWarning(runId: 1, level: WarningLevel.info, cause: 'c'),
        );
        expect(
          const BatterySubject('a').hashCode,
          const BatterySubject('a').hashCode,
        );
        expect(const NoSubject().hashCode, 0);
        expect(const NoSubject().toString(), 'NoSubject()');
        expect(const CellSubject(1).toString(), 'CellSubject(1)');
        expect(const BatterySubject('b').toString(), 'BatterySubject(b)');
      },
    );
  });

  group('ManufactureDate', () {
    test('reads and writes YYYY-MM and YYYY-MM-DD', () {
      expect(
        ManufactureDate.tryParse('2026-08'),
        ManufactureDate.month(2026, 8),
      );
      expect(
        ManufactureDate.tryParse('2026-08-14'),
        ManufactureDate.day(CalendarDate(2026, 8, 14)),
      );
      expect(ManufactureDate.tryParse('2026-13'), isNull);
      expect(ManufactureDate.tryParse('2026-02-30'), isNull);
      expect(ManufactureDate.tryParse('2026-8'), isNull);
      expect(ManufactureDate.tryParse(''), isNull);
      expect(ManufactureDate.month(2026, 8).format(), '2026-08');
      expect(ManufactureDate.month(2026, 8).toString(), '2026-08');
      expect(ManufactureDate.month(2026, 8).date, isNull);
      expect(
        ManufactureDate.day(CalendarDate(2026, 8, 1)).format(),
        '2026-08-01',
      );
      expect(
        ManufactureDate.month(2026, 8).hashCode,
        ManufactureDate.month(2026, 8).hashCode,
      );
      expect(
        ManufactureDate.month(2026, 8) ==
            ManufactureDate.day(CalendarDate(2026, 8, 1)),
        isFalse,
      );
      expect(() => ManufactureDate.month(2026, 0), throwsArgumentError);
    });
  });
}
