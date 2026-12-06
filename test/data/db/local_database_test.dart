// The local database on a file of this machine, with no device. Every value
// is an invented TEST FIXTURE (support.dart).
import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/core/dates/calendar_date.dart';
import 'package:universal_ccr_checklist/core/dates/clock_time.dart';
import 'package:universal_ccr_checklist/core/numbers/exact_decimal.dart';
import 'package:universal_ccr_checklist/data/db/local_database.dart';
import 'package:universal_ccr_checklist/data/db/manufacture_date.dart';

import 'support.dart';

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
        expect(settings.journalMode, 'wal');
        expect(settings.synchronous, 2);
        expect(settings.foreignKeys, isTrue);
        expect(settings.recursiveTriggers, isTrue);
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

    test('a temporary folder can be given to SQLite', () async {
      final dir = testFolder();
      final db = await openLocalDatabaseWithTemp(dir);
      expect((await db.connectionSettings()).journalMode, 'wal');
      await db.close();
    });
  });

  group('models, units and cells', () {
    test(
      'MOD-01a "A CCR model is a type of rebreather (Sidewinder, JJ, etc.)." '
      'MOD-01b "Checklists are attached to a model."',
      () async {
        final db = await openIn(testFolder());
        final s = await seed(db);
        final d = await db.definition(s.definitionId);
        expect(d!.modelId, s.modelId);
        expect(d.definitionKey, 'invented-model.predive');
        expect(d.version, '1');
        expect(d.kind, DefinitionKind.checklist);
        expect(d.origin, Origin.shipped);
        expect(d.altered, isFalse);
        expect(d.copiedFromId, isNull);
        expect(d.bodyJson, inventedDefinitionJson);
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
          throwsA(anything),
        );
        expect(await db.definition(999), isNull);
        await db.close();
      },
    );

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
        throwsA(anything),
      );
      await db.close();
    });

    test('MOD-02a "A CCR unit is a rebreather owned by the user." MOD-02b "Its '
        'O2 cells and its checklist history belong to it."', () async {
      final db = await openIn(testFolder());
      final s = await seed(db);
      final unit = await db.unit(s.unitId);
      expect(unit!.modelId, s.modelId);
      expect(unit.name, 'My invented unit');
      expect(unit.cellCount, 3);
      expect(unit.hardwareOptions, {'invented-option'});
      expect(await db.unit(999), isNull);
      final cells = await db.cellsOf(s.unitId);
      expect(cells.single.id, s.cellId);
      expect(cells.single.unitId, s.unitId);
      final runId = await closedRun(db, s, aborted: false);
      expect((await db.run(runId))!.unitId, s.unitId);
      await db.close();
    });

    test('a unit has a number of cells that its model allows', () async {
      final db = await openIn(testFolder());
      final s = await seed(db);
      await expectLater(
        db.addUnit(NewUnit(modelId: s.modelId, name: 'u', cellCount: 5)),
        throwsA(anything),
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
        throwsA(anything),
      );
      await db.close();
    });

    test('a cell sits at a position that its unit has', () async {
      final db = await openIn(testFolder());
      final s = await seed(db);
      await expectLater(
        db.addCell(
          NewCell(unitId: s.unitId, cellTypeId: s.cellTypeId, position: 4),
        ),
        throwsA(anything),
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
      // Removed before it was installed: refused.
      await expectLater(
        db.setCellRemovalDate(replacement, CalendarDate(2026, 5, 1)),
        throwsA(anything),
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
      expect(shipped.factor, 'invented-factor');
      expect(shipped.side, LimitSide.low);
      expect(shipped.level, WarningLevel.warning);
      expect(shipped.value, ExactDecimal.parse('7.25'));
      expect(shipped.unit, 'mV');
      expect(shipped.numberRaisesLevel, isFalse);
      await db.editLevel(shipped.id!, ExactDecimal.parse('7.50'));
      final edited = (await db.levelsOf(s.cellTypeId)).single;
      expect(edited.edited, isTrue);
      expect(edited.value.toString(), '7.50');
      expect(edited == shipped, isFalse);
      expect(edited, (await db.levelsOf(s.cellTypeId)).single);
      expect(
        edited.hashCode,
        (await db.levelsOf(s.cellTypeId)).single.hashCode,
      );
      await expectLater(
        db.editLevel(999, ExactDecimal.parse('1')),
        throwsStateError,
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
      expect(run.cellTypesJson, isNull);
      expect(run.altered, isFalse);
      expect(run.contentHash, isNull);
      expect(run.abortReason, isNull);
      expect(run.startedAt, fixedNow());
      expect(run.lastChangedAt, fixedNow());
      expect((await db.runInProgress())!.id, runId);
      expect(await db.run(999), isNull);
      await db.close();
    });

    test('never more than one run in progress', () async {
      final db = await openIn(testFolder());
      final s = await seed(db);
      await startInventedRun(db, s);
      await expectLater(startInventedRun(db, s), throwsA(anything));
      await db.close();
    });

    test('no run in progress when every run is closed', () async {
      final db = await openIn(testFolder());
      final s = await seed(db);
      await closedRun(db, s, aborted: false);
      expect(await db.runInProgress(), isNull);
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
      final runId = await startInventedRun(db, s);
      final other = await db.addCell(
        NewCell(unitId: s.unitId, cellTypeId: s.cellTypeId, position: 2),
      );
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
        throwsA(anything),
      );
      await db.close();
    });

    test(
      'CELL-21 "A battery has no identity: a series of voltages per battery of '
      'the unit is enough."',
      () async {
        final db = await openIn(testFolder());
        final s = await seed(db);
        await closedRun(db, s, aborted: false);
        await closedRun(db, s, aborted: true);
        final runId = await startInventedRun(db, s);
        await db.saveValue(
          runId,
          'invented.R2',
          'voltage',
          subject: const BatterySubject('invented battery'),
          number: ExactDecimal.parse('3.45'),
        );
        await db.saveValue(
          runId,
          'invented.R2',
          'voltage',
          subject: const BatterySubject('other battery'),
          number: ExactDecimal.parse('1.5'),
        );
        await db.saveValue(
          runId,
          'invented.R2',
          'note',
          subject: const BatterySubject('invented battery'),
          text: 'no number',
        );
        final series = await db.batteryValues(s.unitId, 'invented battery');
        expect(series.map((v) => v.value.toString()), ['3.4', '3.4', '3.45']);
        expect(series.map((v) => v.status), [
          RunStatus.completed,
          RunStatus.aborted,
          RunStatus.inProgress,
        ]);
        expect(series.first.date, CalendarDate(2026, 1, 2));
        expect(series.first.time, ClockTime(3, 4));
        expect(series.first.stepKey, 'invented.R2');
        expect(series.first.valueKey, 'voltage');
        expect(
          const BatterySubject('a').hashCode,
          const BatterySubject('a').hashCode,
        );
        expect(const NoSubject().hashCode, 0);
        expect(await db.batteryValues(s.unitId, 'unknown'), isEmpty);
        await db.close();
      },
    );

    test('a battery value without a time of day', () async {
      final db = await openIn(testFolder());
      final s = await seed(db);
      final runId = await startInventedRun(db, s);
      await db.saveRunDateTime(runId, CalendarDate(2026, 1, 2), null);
      await db.saveValue(
        runId,
        'invented.R2',
        'voltage',
        subject: const BatterySubject('b'),
        number: ExactDecimal.parse('3'),
      );
      expect((await db.batteryValues(s.unitId, 'b')).single.time, isNull);
      await db.close();
    });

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
      final id = await db.recordWarning(
        NewWarning(
          runId: runId,
          level: WarningLevel.critical,
          cause: 'invented-cause',
          answerId: answerId,
          answerValueId: valueId,
          limit: AppliedLimit(
            limitKey: 'invented-level',
            side: LimitSide.low,
            value: ExactDecimal.parse('7.25'),
            unit: 'mV',
            numberRaisesLevel: true,
            source: 'invented-source',
            editedByUser: true,
          ),
        ),
      );
      await db.recordWarning(
        NewWarning(runId: runId, level: WarningLevel.info, cause: 'no-limit'),
      );
      final warnings = await db.warningsOf(runId);
      final w = warnings.first;
      expect(w.id, id);
      expect(w.level, WarningLevel.critical);
      expect(w.cause, 'invented-cause');
      expect(w.answerId, answerId);
      expect(w.answerValueId, valueId);
      expect(w.limit.limitKey, 'invented-level');
      expect(w.limit.side, LimitSide.low);
      expect(w.limit.value.toString(), '7.25');
      expect(w.limit.unit, 'mV');
      expect(w.limit.numberRaisesLevel, isTrue);
      expect(w.limit.source, 'invented-source');
      expect(w.limit.editedByUser, isTrue);
      final bare = warnings.last;
      expect(bare.answerId, isNull);
      expect(bare.limit.value, isNull);
      expect(bare.limit.side, isNull);
      expect(bare.limit.numberRaisesLevel, isNull);
      expect(bare.limit.editedByUser, isFalse);
      await db.close();
    });

    test('a warning cannot point to an answer of another run', () async {
      final db = await openIn(testFolder());
      final s = await seed(db);
      final closed = await closedRun(db, s, aborted: false);
      final answerOfClosed = (await db.answersOf(closed)).first.id;
      final runId = await startInventedRun(db, s);
      await expectLater(
        db.recordWarning(
          NewWarning(
            runId: runId,
            level: WarningLevel.info,
            cause: 'c',
            answerId: answerOfClosed,
          ),
        ),
        throwsA(anything),
      );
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
        expect(c.contentHash, 'h-c');
        expect(c.abortReason, isNull);
        final a = (await db.run(aborted))!;
        expect(a.status, RunStatus.aborted);
        expect(a.contentHash, 'h-a');
        expect(a.abortReason, 'Invented reason');
        await db.close();
      },
    );

    test('an abort may give no reason', () async {
      final db = await openIn(testFolder());
      final s = await seed(db);
      final runId = await startInventedRun(db, s);
      await db.abortRun(runId, reason: null, contentHash: 'h');
      expect((await db.run(runId))!.abortReason, isNull);
      await db.close();
    });

    test('a cancelled run is not kept, nor anything in it', () async {
      final db = await openIn(testFolder());
      final s = await seed(db);
      final runId = await startInventedRun(db, s);
      await db.saveValue(runId, 'invented.R1', 'mv', text: 'x');
      await db.recordWarning(
        NewWarning(runId: runId, level: WarningLevel.info, cause: 'c'),
      );
      await db.cancelRun(runId);
      expect(await db.run(runId), isNull);
      expect(await db.answersOf(runId), isEmpty);
      expect(await db.valuesOf(runId), isEmpty);
      expect(await db.warningsOf(runId), isEmpty);
      await expectLater(db.cancelRun(runId), throwsStateError);
      // Another run can start.
      await startInventedRun(db, s);
      await db.close();
    });
  });

  group('saving', () {
    test('each write of one answer is durable: it is there after the database '
        'is closed and reopened', () async {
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
      await db.close();
      db = await openIn(dir);
      expect((await db.runInProgress())!.id, runId);
      expect((await db.answersOf(runId)).single.state, StepState.failed);
      expect((await db.valuesOf(runId)).single.number.toString(), '8.80');
      expect((await db.run(runId))!.notes, 'typed');
      await db.close();
    });

    test('every write marks the run as changed now', () async {
      var now = fixedNow();
      final dir = testFolder();
      final db = await openLocalDatabaseAt(dir, () => now);
      final s = await seed(db);
      final runId = await startInventedRun(db, s);
      now = now.add(const Duration(hours: 7));
      await db.saveStepState(runId, 'invented.R1', StepState.passed);
      expect((await db.run(runId))!.lastChangedAt, now);
      await db.close();
    });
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

  test('a value the database should never hold is reported', () {
    expect(
      () => fromStorageName(StepState.values, (v) => v.storageName, 'bad'),
      throwsStateError,
    );
    expect(
      const ClosedRunException('cause').toString(),
      'ClosedRunException: cause',
    );
  });
}
