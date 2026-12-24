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

// The methods of the layer that milestone M4 needs (decision D40): the
// units, the cells, the settings of the diver's data, the memory of the cell
// notifications and the change signal, on a file of this machine, with no
// device. Every value is an invented TEST FIXTURE (support.dart): no limit,
// level, date or text of a real rebreather.
import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as raw;
import 'package:universal_ccr_checklist/core/dates/calendar_date.dart';
import 'package:universal_ccr_checklist/core/numbers/exact_decimal.dart';
import 'package:universal_ccr_checklist/data/db/local_database.dart';
import 'package:universal_ccr_checklist/data/db/manufacture_date.dart';

import 'support.dart';

/// Throws a [RefusalException] for [refusal].
Matcher _refused(Refusal refusal) => throwsA(
  isA<RefusalException>().having((e) => e.refusal, 'refusal', refusal),
);

/// Throws a [ConstraintViolationException] of [kind].
Matcher _constraint(ConstraintKind kind) => throwsA(
  isA<ConstraintViolationException>().having((e) => e.kind, 'kind', kind),
);

/// An invented day.
CalendarDate _day(int month, int day) => CalendarDate(2026, month, day);

/// A second unit of the invented model of [s], with no cell and no run.
Future<int> _secondUnit(LocalDatabase db, Seeded s, {String name = 'B'}) =>
    db.addUnit(NewUnit(modelId: s.modelId, name: name, cellCount: 3));

/// The tables of the runs.
const _runTables = ['runs', 'answers', 'answer_values', 'recorded_warnings'];

/// Every row of the [tables] of the database [file], read by a connection
/// of its own, each table sorted: what a write must leave as it was.
Map<String, List<String>> _rowsOf(File file, List<String> tables) {
  final connection = raw.sqlite3.open(file.path, mode: raw.OpenMode.readOnly);
  try {
    return {
      for (final t in tables)
        t: [
          for (final r in connection.select('SELECT * FROM "$t"'))
            '${r.values}',
        ]..sort(),
    };
  } finally {
    connection.close();
  }
}

/// Every row of every table of the database [file].
Map<String, List<String>> _everyRow(File file) {
  final connection = raw.sqlite3.open(file.path, mode: raw.OpenMode.readOnly);
  final List<String> tables;
  try {
    tables = [
      for (final r in connection.select(
        "SELECT name FROM sqlite_master WHERE type = 'table' "
        "AND name NOT LIKE 'sqlite_%' ORDER BY name",
      ))
        r['name'] as String,
    ];
  } finally {
    connection.close();
  }
  return _rowsOf(file, tables);
}

/// A database of a test with the invented data of [seed].
Future<(LocalDatabase, Seeded)> _seeded() async {
  final db = await openIn(testFolder());
  addTearDown(db.close);
  return (db, await seed(db));
}

void main() {
  group('the settings of the diver\'s data', () {
    test(
      'PLAT-11 "Units: a setting, Metric or Imperial." CHK-01a "Settings '
      'with the user\'s name, its owned CCR units and default one (if only '
      'one unit is owned it is the default one), the possibility to select '
      'dark/light/system mode, the units (Metric / Imperial) and the '
      'language.": the name and Metric or Imperial are stored in the file '
      'and read back after it is reopened; a new file holds none of them, '
      'not even a measurement system (REQUIREMENTS.md gives no default)',
      () async {
        final dir = testFolder();
        var db = await openIn(dir);
        expect(await db.diverSettings(), const DiverSettings());
        await db.setDiverName('Invented diver');
        await db.setMeasurementSystem(MeasurementSystem.imperial);
        await db.close();
        db = await openIn(dir);
        addTearDown(db.close);
        expect(
          await db.diverSettings(),
          const DiverSettings(
            diverName: 'Invented diver',
            measurementSystem: MeasurementSystem.imperial,
          ),
        );
        await db.setMeasurementSystem(MeasurementSystem.metric);
        expect(
          (await db.diverSettings()).measurementSystem,
          MeasurementSystem.metric,
        );
      },
    );

    test('an emptied name is stored as none; a name that the database cannot '
        'store as given is refused before anything is written', () async {
      final (db, _) = await _seeded();
      await db.setDiverName('Invented diver');
      await db.setDiverName('');
      expect((await db.diverSettings()).diverName, isNull);
      await db.setDiverName('Invented diver');
      await db.setDiverName(null);
      expect((await db.diverSettings()).diverName, isNull);
      await db.setDiverName('Invented diver');
      expect(() => db.setDiverName('\uD800'), throwsArgumentError);
      expect(() => db.setDiverName('﻿x'), throwsArgumentError);
      expect((await db.diverSettings()).diverName, 'Invented diver');
    });
  });

  group('the default unit (decision D40 (c))', () {
    test('CHK-01c "its owned CCR units and default one (if only one unit is '
        'owned it is the default one)": with one unit it is the default, '
        'whatever was chosen; with several, the one the diver chose; with '
        'none chosen, the unit created first', () async {
      final db = await openIn(testFolder());
      addTearDown(db.close);
      expect(await db.defaultUnit(), isNull);
      final s = await seed(db);
      expect((await db.defaultUnit())!.id, s.unitId);
      final b = await _secondUnit(db, s);
      expect((await db.defaultUnit())!.id, s.unitId, reason: 'first created');
      await db.chooseDefaultUnit(b);
      expect((await db.diverSettings()).chosenDefaultUnitId, b);
      expect((await db.defaultUnit())!.id, b);
      await db.chooseDefaultUnit(null);
      expect((await db.defaultUnit())!.id, s.unitId);
      await db.chooseDefaultUnit(b);
      // The only unit that is not archived is the default one.
      await db.archiveUnit(b, _day(2, 1));
      expect((await db.defaultUnit())!.id, s.unitId);
      await db.unarchiveUnit(b);
      expect((await db.defaultUnit())!.id, b);
    });

    test('the chosen unit archived or deleted: the unit created first; every '
        'unit archived: none; an archived unit is not chosen; a unit that '
        'does not exist is not chosen', () async {
      final (db, s) = await _seeded();
      final b = await _secondUnit(db, s);
      final c = await _secondUnit(db, s, name: 'C');
      await db.chooseDefaultUnit(c);
      await db.archiveUnit(c, _day(2, 1));
      expect((await db.defaultUnit())!.id, s.unitId);
      await db.unarchiveUnit(c);
      await db.deleteUnit(c);
      expect((await db.diverSettings()).chosenDefaultUnitId, isNull);
      expect((await db.defaultUnit())!.id, s.unitId);
      await db.archiveUnit(b, _day(2, 1));
      await expectLater(
        db.chooseDefaultUnit(b),
        _refused(Refusal.archivedUnit),
      );
      await expectLater(db.chooseDefaultUnit(999), throwsStateError);
      await db.archiveUnit(s.unitId, _day(2, 1));
      expect(await db.defaultUnit(), isNull);
    });
  });

  group('units', () {
    test('CHK-01b "its owned CCR units": the units of the diver, each with its '
        'model, name, number of cells and options. CELL-04 "The number of '
        'cells is mostly defined by the model: the vast majority of CCR '
        'models have 3 O2 cells, but some models like the rEvo *can* have 5." '
        'CELL-05a "The O2ptima CM exists with 3 or 4 cells: we support both, '
        'as both exist in the real world.": a unit takes each number of cells '
        'its model allows (an invented model of 3 or 4), never another one, '
        'at its creation and when it is corrected', () async {
      final (db, s) = await _seeded();
      final four = await db.addUnit(
        NewUnit(modelId: s.modelId, name: 'Four', cellCount: 4),
      );
      expect((await db.unit(four))!.cellCount, 4);
      expect((await db.unit(s.unitId))!.cellCount, 3);
      await expectLater(
        db.addUnit(NewUnit(modelId: s.modelId, name: 'Five', cellCount: 5)),
        _constraint(ConstraintKind.foreignKey),
      );
      await db.correctUnit(four, UnitCorrection(cellCount: 3));
      expect((await db.unit(four))!.cellCount, 3);
      await expectLater(
        db.correctUnit(four, UnitCorrection(cellCount: 5)),
        _constraint(ConstraintKind.foreignKey),
      );
      expect(
        [for (final u in await db.units()) u.name],
        ['My invented unit', 'Four'],
      );
    });

    test('a unit is corrected in one transaction: its name always, also '
        'while a checklist is in progress; its number of cells and its '
        'options within its model, and not while a checklist is in '
        'progress', () async {
      final (db, s) = await _seeded();
      await db.correctUnit(
        s.unitId,
        UnitCorrection(name: 'Renamed', cellCount: 4, hardwareOptions: {}),
      );
      var unit = (await db.unit(s.unitId))!;
      expect(unit.name, 'Renamed');
      expect(unit.cellCount, 4);
      expect(unit.hardwareOptions, isEmpty);
      // An option of no model, then a name that is empty: nothing written.
      await expectLater(
        db.correctUnit(
          s.unitId,
          UnitCorrection(name: 'Other', hardwareOptions: {'not-an-option'}),
        ),
        _constraint(ConstraintKind.foreignKey),
      );
      await expectLater(
        db.correctUnit(s.unitId, UnitCorrection(name: '')),
        _constraint(ConstraintKind.check),
      );
      expect((await db.unit(s.unitId))!.name, 'Renamed');
      final run = await startInventedRun(db, s);
      await db.correctUnit(s.unitId, UnitCorrection(name: 'During'));
      await expectLater(
        db.correctUnit(s.unitId, UnitCorrection(cellCount: 3)),
        _refused(Refusal.runInProgress),
      );
      await expectLater(
        db.correctUnit(
          s.unitId,
          UnitCorrection(hardwareOptions: {'invented-option'}),
        ),
        _refused(Refusal.runInProgress),
      );
      // The same number and options are no change.
      await db.correctUnit(
        s.unitId,
        UnitCorrection(cellCount: 4, hardwareOptions: {}),
      );
      await db.cancelRun(run);
      await db.correctUnit(
        s.unitId,
        UnitCorrection(cellCount: 3, hardwareOptions: {'invented-option'}),
      );
      unit = (await db.unit(s.unitId))!;
      expect(unit.name, 'During');
      expect(unit.cellCount, 3);
      expect(unit.hardwareOptions, {'invented-option'});
      await expectLater(
        db.correctUnit(999, UnitCorrection(name: 'x')),
        throwsStateError,
      );
    });

    test('the number of cells does not go below an installed cell; a removed '
        'cell does not hold it (decision D40 (a))', () async {
      final (db, s) = await _seeded();
      await db.correctUnit(s.unitId, UnitCorrection(cellCount: 4));
      final fourth = await db.addCell(
        NewCell(unitId: s.unitId, cellTypeId: s.cellTypeId, position: 4),
      );
      await expectLater(
        db.correctUnit(s.unitId, UnitCorrection(cellCount: 3)),
        _refused(Refusal.cellBeyondCount),
      );
      await db.setCellRemovalDate(fourth, _day(2, 1));
      await db.correctUnit(s.unitId, UnitCorrection(cellCount: 3));
      expect((await db.unit(s.unitId))!.cellCount, 3);
      await expectLater(
        db.clearCellRemovalDate(fourth),
        _refused(Refusal.cellBeyondCount),
      );
    });

    test('a unit on which no checklist was started is deleted with its '
        'cells, options, archive mark and remembered notifications (decision '
        'D40 (d)); one whose only checklist is in progress is refused as a '
        'checklist in progress (decision D41 (n)); one with a recorded '
        'checklist is refused and can be archived', () async {
      final (db, s) = await _seeded();
      final b = await _secondUnit(db, s);
      final cell = await db.addCell(
        NewCell(unitId: b, cellTypeId: s.cellTypeId, position: 1),
      );
      await db.rememberCellNotification(
        CellNotification(
          cellId: cell,
          levelKey: 'invented-level',
          nearingStart: _day(11, 1),
          state: NotificationState.shown,
        ),
      );
      await db.archiveUnit(b, _day(2, 1));
      await db.deleteUnit(b);
      expect(await db.unit(b), isNull);
      expect(await db.cell(cell), isNull);
      expect(await db.cellNotifications(), isEmpty);
      await expectLater(db.deleteUnit(b), throwsStateError);

      final run = await startInventedRun(db, s);
      await expectLater(
        db.deleteUnit(s.unitId),
        _refused(Refusal.runInProgress),
      );
      await db.completeRun(run);
      await expectLater(
        db.deleteUnit(s.unitId),
        _refused(Refusal.recordedRuns),
      );
      await db.archiveUnit(s.unitId, _day(2, 1));
      expect((await db.unit(s.unitId))!.archived, isTrue);
      expect(await db.runsOf(s.unitId), hasLength(1));
    });

    test('a unit with a recorded checklist AND a checklist in progress is '
        'refused as a checklist in progress, not with the advice to archive '
        'it, which archiving refuses then (decision D42 (a)); once the '
        'checklist is cancelled, the advice to archive is given', () async {
      final (db, s) = await _seeded();
      await db.completeRun(await startInventedRun(db, s));
      final open = await startInventedRun(db, s);
      await expectLater(
        db.deleteUnit(s.unitId),
        _refused(Refusal.runInProgress),
      );
      await expectLater(
        db.archiveUnit(s.unitId, _day(2, 1)),
        _refused(Refusal.runInProgress),
      );
      expect(await db.unit(s.unitId), isNotNull);
      expect(await db.runsOf(s.unitId), hasLength(2));
      await db.cancelRun(open);
      await expectLater(
        db.deleteUnit(s.unitId),
        _refused(Refusal.recordedRuns),
      );
    });

    test('a unit is archived with its date, once; not while a checklist is '
        'in progress on it; no run starts on it; taken out of the archive, '
        'it runs again', () async {
      final (db, s) = await _seeded();
      final run = await startInventedRun(db, s);
      await expectLater(
        db.archiveUnit(s.unitId, _day(2, 1)),
        _refused(Refusal.runInProgress),
      );
      await db.cancelRun(run);
      await db.archiveUnit(s.unitId, _day(2, 1));
      await db.archiveUnit(s.unitId, _day(3, 1));
      expect((await db.unit(s.unitId))!.archivedOn, _day(2, 1));
      expect((await db.units()).single.archived, isTrue);
      await expectLater(
        startInventedRun(db, s),
        _refused(Refusal.archivedUnit),
      );
      await db.unarchiveUnit(s.unitId);
      expect((await db.unit(s.unitId))!.archivedOn, isNull);
      await startInventedRun(db, s);
      await expectLater(db.archiveUnit(999, _day(2, 1)), throwsStateError);
      await expectLater(db.unarchiveUnit(999), throwsStateError);
    });
  });

  group('cells', () {
    test('CELL-01 "Every cell has its own identity." Two cells of one type, '
        'with the same dates, at two positions, are two cells, each read by '
        'its own identifier', () async {
      final (db, s) = await _seeded();
      final other = await db.addCell(
        NewCell(
          unitId: s.unitId,
          cellTypeId: s.cellTypeId,
          position: 2,
          installationDate: CalendarDate(2026, 1, 1),
        ),
      );
      final one = (await db.cell(s.cellId))!;
      final two = (await db.cell(other))!;
      expect(one.id, isNot(two.id));
      expect(one.cellTypeId, two.cellTypeId);
      expect(one.installationDate, two.installationDate);
      expect([one.position, two.position], [1, 2]);
      expect(await db.cell(999), isNull);
    });

    test('CELL-02 "A cell records its manufacture date as well as its '
        'installation date." CELL-22 "On my cells the manufacture date is '
        'just a year and a month, with no day (for example `2026-08`).": '
        'both dates are kept, the manufacture date with or without a day, '
        'and each may be empty', () async {
      final (db, s) = await _seeded();
      final month = await db.addCell(
        NewCell(
          unitId: s.unitId,
          cellTypeId: s.cellTypeId,
          position: 2,
          manufactureDate: ManufactureDate.tryParse('2026-08'),
          installationDate: CalendarDate(2026, 9, 1),
        ),
      );
      final day = await db.addCell(
        NewCell(
          unitId: s.unitId,
          cellTypeId: s.cellTypeId,
          position: 3,
          manufactureDate: ManufactureDate.day(CalendarDate(2026, 8, 15)),
        ),
      );
      final m = (await db.cell(month))!;
      expect(m.manufactureDate!.format(), '2026-08');
      expect(m.manufactureDate!.day, isNull);
      expect(m.installationDate, CalendarDate(2026, 9, 1));
      final d = (await db.cell(day))!;
      expect(d.manufactureDate!.format(), '2026-08-15');
      expect(d.installationDate, isNull);
      // Corrected: the dates of a cell can always be corrected, also to a
      // month without a day.
      await db.correctCell(
        day,
        cellTypeId: s.cellTypeId,
        position: 3,
        manufactureDate: ManufactureDate.tryParse('2025-12'),
        installationDate: CalendarDate(2026, 1, 3),
      );
      expect((await db.cell(day))!.manufactureDate!.format(), '2025-12');
      expect((await db.cell(day))!.installationDate, CalendarDate(2026, 1, 3));
    });

    test('CELL-03 "A cell does not need to record which device reads it '
        '(controller or backup)." The table of the cells holds no column for '
        'the device that reads it', () async {
      final dir = testFolder();
      final db = await openIn(dir);
      await db.close();
      final file = raw.sqlite3.open(databaseFile(dir).path);
      addTearDown(file.close);
      expect(
        [
          for (final r in file.select(
            "SELECT name FROM pragma_table_info('cells')",
          ))
            r['name'],
        ],
        [
          'id',
          'unit_id',
          'cell_type_id',
          'position',
          'manufacture_date',
          'installation_date',
          'removal_date',
        ],
      );
    });

    test('CELL-20 "A cell does not change position and does not move to '
        'another unit, not in the first version (technically possible but '
        'highly unlikely).": a cell is never moved to another unit, and once '
        'a recorded value points to it its position and its type are not '
        'corrected (decision D40 (f)); its dates still are', () async {
      final (db, s) = await _seeded();
      final run = await startInventedRun(db, s);
      await db.saveValue(
        run,
        'invented.R1',
        'mv-air',
        subject: CellSubject(s.cellId),
        number: ExactDecimal.parse('9.10'),
      );
      await db.cancelRun(run);
      final closed = await closedRun(db, s, aborted: false);
      expect(closed, isPositive);
      Future<void> correct({int position = 1, int? type}) => db.correctCell(
        s.cellId,
        cellTypeId: type ?? s.cellTypeId,
        position: position,
        manufactureDate: null,
        installationDate: CalendarDate(2025, 12, 1),
      );
      await expectLater(
        correct(position: 2),
        _refused(Refusal.valuesPointToCell),
      );
      final otherType = await db.addCellType(
        typeKey: 'invented-other-type',
        technology: CellTechnology.galvanic,
        levels: const [],
      );
      await expectLater(
        correct(type: otherType),
        _refused(Refusal.valuesPointToCell),
      );
      await correct();
      final cell = (await db.cell(s.cellId))!;
      expect(cell.position, 1);
      expect(cell.unitId, s.unitId);
      expect(cell.installationDate, CalendarDate(2025, 12, 1));
    });

    test('a cell no value points to: its type and its position are corrected '
        '(a mistake when it was typed), within its unit, never onto an '
        'installed cell, and not while a checklist is in progress; its dates '
        'are corrected also then', () async {
      final (db, s) = await _seeded();
      final otherType = await db.addCellType(
        typeKey: 'invented-other-type',
        technology: CellTechnology.solidState,
        levels: const [],
      );
      final cell = await db.addCell(
        NewCell(unitId: s.unitId, cellTypeId: s.cellTypeId, position: 2),
      );
      Future<void> correct({
        int position = 2,
        int? type,
        CalendarDate? installed,
      }) => db.correctCell(
        cell,
        cellTypeId: type ?? s.cellTypeId,
        position: position,
        manufactureDate: null,
        installationDate: installed,
      );
      await correct(position: 3, type: otherType);
      expect((await db.cell(cell))!.position, 3);
      expect((await db.cell(cell))!.cellTypeId, otherType);
      await expectLater(
        correct(position: 1),
        _refused(Refusal.secondInstalledCell),
      );
      await expectLater(
        correct(position: 4),
        _refused(Refusal.cellBeyondCount),
      );
      await expectLater(
        correct(type: 999),
        _constraint(ConstraintKind.foreignKey),
      );
      final run = await startInventedRun(db, s);
      await expectLater(correct(), _refused(Refusal.runInProgress));
      await correct(position: 3, type: otherType, installed: _day(1, 1));
      expect((await db.cell(cell))!.installationDate, _day(1, 1));
      await db.cancelRun(run);
      // An installation date after the removal date is refused, as a
      // refusal that a screen can explain (review of the first wave of M4,
      // S3).
      await db.setCellRemovalDate(cell, _day(1, 10));
      await expectLater(
        correct(position: 3, type: otherType, installed: _day(1, 20)),
        _refused(Refusal.removalBeforeInstallation),
      );
      await expectLater(
        db.correctCell(
          999,
          cellTypeId: s.cellTypeId,
          position: 1,
          manufactureDate: null,
          installationDate: null,
        ),
        throwsStateError,
      );
    });

    test('a removal date typed by mistake is cleared: the cell is installed '
        'again, unless another cell is installed at its position or a '
        'checklist is in progress', () async {
      final (db, s) = await _seeded();
      await db.setCellRemovalDate(s.cellId, _day(1, 5));
      await db.clearCellRemovalDate(s.cellId);
      expect((await db.cell(s.cellId))!.removalDate, isNull);
      // Clearing a cell that is installed changes nothing.
      await db.clearCellRemovalDate(s.cellId);
      final newer = await db.changeCell(
        s.unitId,
        1,
        cellTypeId: s.cellTypeId,
        date: _day(1, 6),
      );
      await expectLater(
        db.clearCellRemovalDate(s.cellId),
        _refused(Refusal.secondInstalledCell),
      );
      await db.setCellRemovalDate(newer, _day(1, 7));
      final run = await startInventedRun(db, s);
      await expectLater(
        db.clearCellRemovalDate(s.cellId),
        _refused(Refusal.runInProgress),
      );
      await db.cancelRun(run);
      // Installed again, the first cell would be installed on the days of
      // the second (decision D41 (b)).
      await expectLater(
        db.clearCellRemovalDate(s.cellId),
        _refused(Refusal.cellsOverlap),
      );
      expect((await db.cell(s.cellId))!.removalDate, _day(1, 6));
      await expectLater(db.clearCellRemovalDate(999), throwsStateError);
    });

    test('CELL-19 "Cells are changed one by one: we are not supposed to '
        'change all cells at the same time.": a change of cell is about one '
        'position, in one transaction: the cell in place gets its removal '
        'date and the new cell its installation date, the same day '
        '(decision D40 (e)); the other positions do not change', () async {
      final (db, s) = await _seeded();
      final second = await db.addCell(
        NewCell(
          unitId: s.unitId,
          cellTypeId: s.cellTypeId,
          position: 2,
          installationDate: CalendarDate(2026, 1, 1),
        ),
      );
      final newCell = await db.changeCell(
        s.unitId,
        1,
        cellTypeId: s.cellTypeId,
        date: _day(3, 4),
        manufactureDate: ManufactureDate.tryParse('2026-02'),
      );
      final old = (await db.cell(s.cellId))!;
      final now = (await db.cell(newCell))!;
      expect(old.removalDate, _day(3, 4));
      expect(now.installationDate, _day(3, 4));
      expect(now.removalDate, isNull);
      expect(now.position, 1);
      expect(now.manufactureDate!.format(), '2026-02');
      expect((await db.cell(second))!.removalDate, isNull);
      // The day before the change and the day after it; the day itself is
      // question R8, held by its own test only (decision D42 (c)).
      Future<List<int>> at(CalendarDate date) async => [
        for (final c in await db.cellsInstalledAt(s.unitId, date)) c.id,
      ];
      expect(await at(_day(3, 3)), [s.cellId, second]);
      expect(await at(_day(3, 5)), [newCell, second]);
    });

    test(
      'a change of cell that fails writes nothing: a type that does not '
      'exist, a day before the installation of the cell in place, a '
      'position the unit does not have, a run in progress, a unit that '
      'does not exist; at an empty position it installs the new cell',
      () async {
        final (db, s) = await _seeded();
        Future<List<CellRow>> cells() => db.cellsOf(s.unitId);
        final before = await cells();
        await expectLater(
          db.changeCell(s.unitId, 1, cellTypeId: 999, date: _day(3, 4)),
          _constraint(ConstraintKind.foreignKey),
        );
        await expectLater(
          db.changeCell(
            s.unitId,
            1,
            cellTypeId: s.cellTypeId,
            date: CalendarDate(2025, 12, 31),
          ),
          _refused(Refusal.removalBeforeInstallation),
        );
        for (final position in [0, 4]) {
          await expectLater(
            db.changeCell(
              s.unitId,
              position,
              cellTypeId: s.cellTypeId,
              date: _day(3, 4),
            ),
            _refused(Refusal.cellBeyondCount),
          );
        }
        final run = await startInventedRun(db, s);
        await expectLater(
          db.changeCell(
            s.unitId,
            1,
            cellTypeId: s.cellTypeId,
            date: _day(3, 4),
          ),
          _refused(Refusal.runInProgress),
        );
        await db.cancelRun(run);
        await expectLater(
          db.changeCell(999, 1, cellTypeId: s.cellTypeId, date: _day(3, 4)),
          throwsStateError,
        );
        expect(await cells(), before);
        final third = await db.changeCell(
          s.unitId,
          3,
          cellTypeId: s.cellTypeId,
          date: _day(3, 4),
        );
        expect((await cells()).map((c) => c.id), [
          ...before.map((c) => c.id),
          third,
        ]);
      },
    );

    test('present behaviour, not decided (R8): the cells installed in a unit '
        'at a date are those installed on or before it (or with no '
        'installation date), not removed on or before it; on the day of a '
        'change, the code gives the new cell, which question R8 asks Arnaud '
        '(decision D41 (c))', () async {
      final (db, s) = await _seeded();
      final undated = await db.addCell(
        NewCell(unitId: s.unitId, cellTypeId: s.cellTypeId, position: 2),
      );
      final newCell = await db.changeCell(
        s.unitId,
        1,
        cellTypeId: s.cellTypeId,
        date: _day(3, 4),
      );
      Future<List<int>> at(CalendarDate date) async => [
        for (final c in await db.cellsInstalledAt(s.unitId, date)) c.id,
      ];
      expect(await at(CalendarDate(2025, 12, 31)), [undated]);
      expect(await at(_day(1, 1)), [s.cellId, undated]);
      expect(await at(_day(3, 3)), [s.cellId, undated]);
      expect(await at(_day(3, 4)), [newCell, undated]);
      expect(await at(_day(12, 31)), [newCell, undated]);
    });

    test(
      'present behaviour, not decided (R2): a cell without an '
      'installation date counts as installed at every date before its '
      'removal, and at none from its removal on (decision D41 (c))',
      () async {
        final (db, s) = await _seeded();
        final undated = await db.addCell(
          NewCell(unitId: s.unitId, cellTypeId: s.cellTypeId, position: 2),
        );
        await db.setCellRemovalDate(undated, _day(3, 4));
        Future<bool> installedOn(CalendarDate date) async =>
            (await db.cellsInstalledAt(
              s.unitId,
              date,
            )).any((c) => c.id == undated);
        expect(await installedOn(CalendarDate(1900, 1, 1)), isTrue);
        expect(await installedOn(_day(3, 3)), isTrue);
        expect(await installedOn(_day(3, 4)), isFalse);
        expect(await installedOn(_day(12, 31)), isFalse);
      },
    );

    test('present behaviour, not decided (R2): a cell without an installation '
        'date is not compared by the overlap rule, and counts as installed at '
        'every date before its removal, so two cells can stand at one position '
        'on one date (decision D42 (b); review of the corrections, probe O2); '
        'milestone M5 settles it before it maps the positions of a past '
        'checklist to cells', () async {
      final (db, s) = await _seeded();
      final undated = await db.addCell(
        NewCell(unitId: s.unitId, cellTypeId: s.cellTypeId, position: 2),
      );
      await db.setCellRemovalDate(undated, CalendarDate(2026, 1, 1));
      final dated = await db.addCell(
        NewCell(
          unitId: s.unitId,
          cellTypeId: s.cellTypeId,
          position: 2,
          installationDate: CalendarDate(2025, 1, 1),
        ),
      );
      Future<List<int>> at(int position) async => [
        for (final c in await db.cellsInstalledAt(
          s.unitId,
          CalendarDate(2025, 6, 1),
        ))
          if (c.position == position) c.id,
      ];
      expect(await at(2), [undated, dated]);
      // The other order: a dated cell removed, then a cell without an
      // installation date added at its position.
      final first = await db.addCell(
        NewCell(
          unitId: s.unitId,
          cellTypeId: s.cellTypeId,
          position: 3,
          installationDate: CalendarDate(2025, 1, 1),
        ),
      );
      await db.setCellRemovalDate(first, CalendarDate(2026, 1, 1));
      final later = await db.addCell(
        NewCell(unitId: s.unitId, cellTypeId: s.cellTypeId, position: 3),
      );
      expect(await at(3), [first, later]);
    });

    test('while a checklist is in progress on a unit, no cell of it gets a '
        'removal date and no cell is added to it (decision D41 (a)), each '
        'method alone and the two calls in sequence that put two cells at '
        'one position in one run (review of the first wave of M4, M2 and M1): '
        'nothing is written, and the run keeps values of one cell', () async {
      final (db, s) = await _seeded();
      final run = await startInventedRun(db, s);
      await db.saveValue(
        run,
        'invented.R1',
        'mv-air',
        subject: CellSubject(s.cellId),
        number: ExactDecimal.parse('9.10'),
      );
      final before = await db.cellsOf(s.unitId);
      // Each method alone: a removal date; a cell at an empty position.
      await expectLater(
        db.setCellRemovalDate(s.cellId, _day(1, 2)),
        _refused(Refusal.runInProgress),
      );
      await expectLater(
        db.addCell(
          NewCell(
            unitId: s.unitId,
            cellTypeId: s.cellTypeId,
            position: 2,
            installationDate: _day(1, 2),
          ),
        ),
        _refused(Refusal.runInProgress),
      );
      // The sequence of the reviewers: the cell in place removed, then a new
      // cell at its position, then a value of each.
      await expectLater(
        db.setCellRemovalDate(s.cellId, _day(1, 2)),
        _refused(Refusal.runInProgress),
      );
      await expectLater(
        db.addCell(
          NewCell(
            unitId: s.unitId,
            cellTypeId: s.cellTypeId,
            position: 1,
            installationDate: _day(1, 2),
          ),
        ),
        _refused(Refusal.runInProgress),
      );
      expect(await db.cellsOf(s.unitId), before);
      // A cell of another unit is not under the run.
      final b = await _secondUnit(db, s);
      final cellOfB = await db.addCell(
        NewCell(unitId: b, cellTypeId: s.cellTypeId, position: 1),
      );
      await db.setCellRemovalDate(cellOfB, _day(1, 2));
      await db.completeRun(run);
      expect(
        {for (final v in await db.valuesOf(run)) v.subject},
        {CellSubject(s.cellId)},
      );
      // Once the run is closed, both are allowed again.
      await db.setCellRemovalDate(s.cellId, _day(1, 2));
      await db.addCell(
        NewCell(
          unitId: s.unitId,
          cellTypeId: s.cellTypeId,
          position: 1,
          installationDate: _day(1, 2),
        ),
      );
    });

    group('two cells of one position never overlap in time (decision D41 '
        '(b))', () {
      Future<List<int>> at(
        LocalDatabase db,
        int unitId,
        CalendarDate date,
        int position,
      ) async => [
        for (final c in await db.cellsInstalledAt(unitId, date))
          if (c.position == position) c.id,
      ];

      test('a change of cell dated inside the life of a cell removed since is '
          'refused (review of the migration of version 2, probe P2)', () async {
        final (db, s) = await _seeded();
        final h = await db.addCell(
          NewCell(
            unitId: s.unitId,
            cellTypeId: s.cellTypeId,
            position: 2,
            installationDate: CalendarDate(2025, 1, 1),
          ),
        );
        await db.setCellRemovalDate(h, CalendarDate(2025, 12, 1));
        final before = await db.cellsOf(s.unitId);
        await expectLater(
          db.changeCell(
            s.unitId,
            2,
            cellTypeId: s.cellTypeId,
            date: CalendarDate(2025, 6, 1),
          ),
          _refused(Refusal.cellsOverlap),
        );
        await expectLater(
          db.addCell(
            NewCell(
              unitId: s.unitId,
              cellTypeId: s.cellTypeId,
              position: 2,
              installationDate: CalendarDate(2025, 6, 1),
            ),
          ),
          _refused(Refusal.cellsOverlap),
        );
        expect(await db.cellsOf(s.unitId), before);
        expect(await at(db, s.unitId, CalendarDate(2025, 7, 1), 2), [h]);
        // On the day of its removal, or after it, the change is kept: the day
        // of a change belongs to both cells.
        final next = await db.changeCell(
          s.unitId,
          2,
          cellTypeId: s.cellTypeId,
          date: CalendarDate(2025, 12, 1),
        );
        expect(await at(db, s.unitId, CalendarDate(2025, 11, 30), 2), [h]);
        // The day itself is question R8, held by its own test only
        // (decision D42 (c)).
        expect(await at(db, s.unitId, CalendarDate(2025, 12, 2), 2), [next]);
      });

      test('a corrected installation date that puts the new cell inside the '
          'life of the cell it replaced is refused (review of what comes '
          'next, probe P1); so is a removal date moved into the life of the '
          'next cell; a correction inside its own days is kept', () async {
        final (db, s) = await _seeded();
        final newCell = await db.changeCell(
          s.unitId,
          1,
          cellTypeId: s.cellTypeId,
          date: _day(3, 4),
        );
        Future<void> installedOn(CalendarDate date) => db.correctCell(
          newCell,
          cellTypeId: s.cellTypeId,
          position: 1,
          manufactureDate: null,
          installationDate: date,
        );
        final before = await db.cellsOf(s.unitId);
        await expectLater(
          installedOn(_day(2, 1)),
          _refused(Refusal.cellsOverlap),
        );
        await expectLater(
          db.setCellRemovalDate(s.cellId, _day(3, 10)),
          _refused(Refusal.cellsOverlap),
        );
        expect(await db.cellsOf(s.unitId), before);
        expect(await at(db, s.unitId, _day(2, 15), 1), [s.cellId]);
        // Later: no overlap. The removal of the old cell moved earlier: none.
        await installedOn(_day(3, 6));
        await db.setCellRemovalDate(s.cellId, _day(3, 1));
        await installedOn(_day(3, 1));
        expect(await at(db, s.unitId, _day(2, 28), 1), [s.cellId]);
        // The day itself is question R8, held by its own test only
        // (decision D42 (c)).
        expect(await at(db, s.unitId, _day(3, 2), 1), [newCell]);
      });

      test('a cell changed twice on one day is installed and removed that '
          'day: it was installed on no day, and overlaps nothing', () async {
        final (db, s) = await _seeded();
        final first = await db.changeCell(
          s.unitId,
          1,
          cellTypeId: s.cellTypeId,
          date: _day(3, 4),
        );
        final second = await db.changeCell(
          s.unitId,
          1,
          cellTypeId: s.cellTypeId,
          date: _day(3, 4),
        );
        expect((await db.cell(first))!.installationDate, _day(3, 4));
        expect((await db.cell(first))!.removalDate, _day(3, 4));
        // The day before and the day after; the day itself is question R8,
        // held by its own test only (decision D42 (c)).
        expect(await at(db, s.unitId, _day(3, 3), 1), [s.cellId]);
        expect(await at(db, s.unitId, _day(3, 5), 1), [second]);
      });

      test('a file that already holds two cells of one position whose lives '
          'overlap still opens and reads both; each can be corrected or given '
          'a removal date when that leaves the overlap as it was or makes it '
          'smaller; a correction that makes it larger is refused', () async {
        final dir = testFolder();
        var db = await openIn(dir);
        final s = await seed(db);
        await db.close();
        // Written behind the layer, as a tool or version 1 could: a cell
        // removed on 2026-03-01 at position 1, installed on 2025-06-01,
        // overlaps the cell of the seed, installed on 2026-01-01.
        final file = raw.sqlite3.open(databaseFile(dir).path);
        file.execute(
          'INSERT INTO cells (unit_id, cell_type_id, position, '
          "installation_date, removal_date) VALUES (?, ?, 1, '2025-06-01', "
          "'2026-03-01')",
          [s.unitId, s.cellTypeId],
        );
        final old = file.lastInsertRowId;
        file.close();
        db = await openIn(dir);
        addTearDown(db.close);
        expect(await at(db, s.unitId, _day(2, 1), 1), [s.cellId, old]);
        Future<void> installOld(CalendarDate date) => db.correctCell(
          old,
          cellTypeId: s.cellTypeId,
          position: 1,
          manufactureDate: null,
          installationDate: date,
        );
        // As it was (its manufacture date corrected): kept.
        await db.correctCell(
          old,
          cellTypeId: s.cellTypeId,
          position: 1,
          manufactureDate: ManufactureDate.tryParse('2025-01'),
          installationDate: CalendarDate(2025, 6, 1),
        );
        // Smaller: kept. Larger: refused.
        await db.setCellRemovalDate(old, _day(2, 1));
        await expectLater(
          db.setCellRemovalDate(old, _day(2, 2)),
          _refused(Refusal.cellsOverlap),
        );
        // The overlap is now 2026-01-01 to 2026-02-01. Its first day later:
        // kept; then earlier again: refused, it would be larger than it is.
        await installOld(_day(1, 15));
        await expectLater(
          installOld(_day(1, 10)),
          _refused(Refusal.cellsOverlap),
        );
        // The other cell installed earlier leaves the overlap as it is (it
        // starts with the old cell): kept.
        await db.correctCell(
          s.cellId,
          cellTypeId: s.cellTypeId,
          position: 1,
          manufactureDate: null,
          installationDate: CalendarDate(2025, 12, 31),
        );
        await db.correctCell(
          s.cellId,
          cellTypeId: s.cellTypeId,
          position: 1,
          manufactureDate: null,
          installationDate: _day(1, 20),
        );
        expect(await at(db, s.unitId, _day(1, 25), 1), [s.cellId, old]);
        // The overlap ends once a correction takes it away.
        await db.setCellRemovalDate(old, _day(1, 20));
        expect(await at(db, s.unitId, _day(1, 25), 1), [s.cellId]);
      });
    });

    test(
      'how many recorded checklists hold values of a cell dated before a '
      'date (decision D40 (g)): completed and aborted runs only, each once',
      () async {
        final (db, s) = await _seeded();
        // Each closed run of the fixture is dated 2026-01-02 and holds a value
        // of the cell of the seed.
        final other = await db.addCell(
          NewCell(unitId: s.unitId, cellTypeId: s.cellTypeId, position: 2),
        );
        await closedRun(db, s, aborted: false);
        await closedRun(db, s, aborted: true);
        final open = await startInventedRun(db, s);
        await db.saveValue(
          open,
          'invented.R1',
          'mv-air',
          subject: CellSubject(s.cellId),
          number: ExactDecimal.parse('9.10'),
        );
        expect(
          await db.closedRunsWithValuesOfCellBefore(s.cellId, _day(1, 3)),
          2,
        );
        expect(
          await db.closedRunsWithValuesOfCellBefore(s.cellId, _day(1, 2)),
          0,
        );
        expect(
          await db.closedRunsWithValuesOfCellBefore(other, _day(12, 1)),
          0,
        );
      },
    );

    test('a cell entered by mistake is deleted with its remembered '
        'notifications, in one transaction, also on an archived unit; refused '
        'while a checklist is in progress on its unit, then while a value of a '
        'completed or an aborted run points to it, with nothing written; no '
        'row of a run changes and every hash still matches; the trigger of '
        'what a run points to still refuses a delete behind the layer '
        '(decisions D44 (ac), D45 (i))', () async {
      final dir = testFolder();
      final db = await openIn(dir);
      addTearDown(db.close);
      final s = await seed(db);
      final file = databaseFile(dir);
      final pointedByAborted = await db.addCell(
        NewCell(unitId: s.unitId, cellTypeId: s.cellTypeId, position: 3),
      );
      await closedRun(db, s, aborted: false);
      await closedRun(db, s, aborted: true, solidStateCellId: pointedByAborted);
      final mistake = await db.addCell(
        NewCell(unitId: s.unitId, cellTypeId: s.cellTypeId, position: 2),
      );
      for (final (cell, state) in [
        (mistake, NotificationState.scheduled),
        (mistake, NotificationState.shown),
        (s.cellId, NotificationState.scheduled),
      ]) {
        await db.rememberCellNotification(
          CellNotification(
            cellId: cell,
            levelKey: 'invented-level-${state.name}',
            nearingStart: _day(11, 1),
            state: state,
          ),
        );
      }
      final hashes = await db.verifyClosedRunHashes();
      expect(hashes.checkedRuns, 2);
      expect(hashes.mismatches, isEmpty);

      // A checklist in progress, with a value of the cell entered by
      // mistake: refused for the checklist in progress, for every cell.
      final open = await startInventedRun(db, s);
      await db.saveValue(
        open,
        'invented.R1',
        'mv-air',
        subject: CellSubject(mistake),
        number: ExactDecimal.parse('9.10'),
      );
      var before = _everyRow(file);
      for (final cell in [mistake, s.cellId, pointedByAborted]) {
        await expectLater(db.deleteCell(cell), _refused(Refusal.runInProgress));
        expect(_everyRow(file), before, reason: 'cell $cell');
      }
      await db.cancelRun(open);

      // A value of a completed run, of an aborted run: refused.
      before = _everyRow(file);
      for (final cell in [s.cellId, pointedByAborted]) {
        await expectLater(
          db.deleteCell(cell),
          _refused(Refusal.valuesPointToCell),
        );
        expect(_everyRow(file), before, reason: 'cell $cell');
      }

      // Kept: the cell and its notifications go; nothing else changes.
      final runRows = _rowsOf(file, _runTables);
      await db.deleteCell(mistake);
      expect(await db.cell(mistake), isNull);
      expect(await db.cellNotificationsOf(mistake), isEmpty);
      expect(await db.cellNotificationsOf(s.cellId), hasLength(1));
      expect(_rowsOf(file, _runTables), runRows);
      expect(await db.verifyClosedRunHashes(), hashes);
      await expectLater(db.deleteCell(mistake), throwsStateError);

      // On an archived unit too (decision D42 (e)).
      final spare = await db.addCell(
        NewCell(unitId: s.unitId, cellTypeId: s.cellTypeId, position: 2),
      );
      await db.archiveUnit(s.unitId, _day(2, 1));
      await db.deleteCell(spare);
      expect(await db.cell(spare), isNull);
      expect((await db.unit(s.unitId))!.archived, isTrue);

      // Behind the layer, the trigger of what a run points to still
      // refuses the delete of a cell that a value points to.
      final rawConnection = raw.sqlite3.open(file.path);
      addTearDown(rawConnection.close);
      expect(
        () =>
            rawConnection.execute('DELETE FROM cells WHERE id = ?', [s.cellId]),
        throwsA(
          isA<raw.SqliteException>().having(
            (e) => e.message,
            'message',
            contains('row that a run points to: cells'),
          ),
        ),
      );
      expect(await db.cell(s.cellId), isNotNull);
    });

    test('a checklist in progress on another unit does not stop the deletion '
        'of a cell: only a checklist in progress on its own unit does '
        '(decisions D45 (i), D48 (b))', () async {
      final dir = testFolder();
      final db = await openIn(dir);
      addTearDown(db.close);
      final s = await seed(db);
      final file = databaseFile(dir);
      final other = await _secondUnit(db, s);
      final mistake = await db.addCell(
        NewCell(unitId: other, cellTypeId: s.cellTypeId, position: 1),
      );
      await startInventedRun(db, s);
      // The cell of the unit of the checklist: refused.
      final before = _everyRow(file);
      await expectLater(
        db.deleteCell(s.cellId),
        _refused(Refusal.runInProgress),
      );
      expect(_everyRow(file), before);
      // The cell of the other unit: kept, and the checklist in progress is
      // as it was.
      final runRows = _rowsOf(file, _runTables);
      await db.deleteCell(mistake);
      expect(await db.cell(mistake), isNull);
      expect(await db.cell(s.cellId), isNotNull);
      expect(_rowsOf(file, _runTables), runRows);
    });
  });

  group('the memory of the cell notifications (decision D40 (l))', () {
    CellNotification note(
      int cellId, {
      String level = 'invented-level',
      CalendarDate? day,
      NotificationState state = NotificationState.scheduled,
    }) => CellNotification(
      cellId: cellId,
      levelKey: level,
      nearingStart: day ?? _day(11, 1),
      state: state,
    );

    test('a cell, a limit and a day are one entry, with an identifier of its '
        'own between 1 and 1999999999 (decision D41 (f)), the same when it is '
        'written over; once shown it is never scheduled again', () async {
      final (db, s) = await _seeded();
      final id = await db.rememberCellNotification(note(s.cellId));
      expect(id, inInclusiveRange(1, 1999999999));
      expect(await db.rememberCellNotification(note(s.cellId)), id);
      final other = await db.rememberCellNotification(
        note(s.cellId, day: _day(11, 2)),
      );
      expect(other, isNot(id));
      expect(
        await db.rememberCellNotification(
          note(s.cellId, state: NotificationState.shown),
        ),
        id,
      );
      await expectLater(
        db.rememberCellNotification(note(s.cellId)),
        _refused(Refusal.shownAlready),
      );
      expect(await db.cellNotificationsOf(s.cellId), [
        CellNotification(
          id: id,
          cellId: s.cellId,
          levelKey: 'invented-level',
          nearingStart: _day(11, 1),
          state: NotificationState.shown,
        ),
        CellNotification(
          id: other,
          cellId: s.cellId,
          levelKey: 'invented-level',
          nearingStart: _day(11, 2),
          state: NotificationState.scheduled,
        ),
      ]);
      await expectLater(
        db.rememberCellNotification(note(999)),
        _constraint(ConstraintKind.foreignKey),
      );
      await expectLater(
        db.rememberCellNotification(note(s.cellId, level: '\uD800')),
        throwsArgumentError,
      );
    });

    test('forgetting takes the scheduled entries only, of one limit when it '
        'is given; what was shown stays; an identifier is never given again, '
        'not even one forgotten; a removed cell keeps its entries', () async {
      final (db, s) = await _seeded();
      final a = await db.rememberCellNotification(note(s.cellId));
      await db.rememberCellNotification(
        note(s.cellId, level: 'invented-other-level'),
      );
      await db.rememberCellNotification(
        note(s.cellId, day: _day(10, 1), state: NotificationState.shown),
      );
      expect(
        await db.forgetScheduledCellNotifications(
          s.cellId,
          levelKey: 'invented-other-level',
        ),
        1,
      );
      expect(await db.forgetScheduledCellNotifications(s.cellId), 1);
      final left = await db.cellNotificationsOf(s.cellId);
      expect(left.single.state, NotificationState.shown);
      final again = await db.rememberCellNotification(note(s.cellId));
      expect(again, greaterThan(a));
      await db.setCellRemovalDate(s.cellId, _day(1, 9));
      expect(await db.cellNotificationsOf(s.cellId), hasLength(2));
      expect(await db.cellNotifications(), hasLength(2));
      await expectLater(
        db.forgetScheduledCellNotifications(999),
        throwsStateError,
      );
    });
  });

  group('the change signal', () {
    test('each kept write announces what it changed, once it is kept, with '
        'its unit; a write that fails announces nothing', () async {
      final (db, s) = await _seeded();
      final heard = <DataChange>[];
      final listening = db.changes().listen(heard.add);
      addTearDown(listening.cancel);
      Future<DataChange?> next(Future<Object?> Function() write) async {
        // What an earlier write announced arrives first.
        await pumpEventQueue();
        heard.clear();
        try {
          await write();
        } on Object {
          // A refused write: what it announced is checked below.
        }
        await pumpEventQueue();
        expect(heard.length, lessThanOrEqualTo(1), reason: '$heard');
        return heard.firstOrNull;
      }

      final b = await _secondUnit(db, s);
      Future<Object?> addCellB() =>
          db.addCell(NewCell(unitId: b, cellTypeId: s.cellTypeId, position: 1));
      final expected = <Future<Object?> Function(), DataChange?>{
        () => db.setDiverName('x'): DataChange({DataArea.settings}),
        () => db.setMeasurementSystem(MeasurementSystem.metric): DataChange({
          DataArea.settings,
        }),
        () => db.chooseDefaultUnit(b): DataChange({DataArea.settings}),
        () => db.correctUnit(b, UnitCorrection(name: 'y')): DataChange({
          DataArea.units,
        }, unitId: b),
        () => db.archiveUnit(b, _day(2, 1)): DataChange({
          DataArea.units,
        }, unitId: b),
        () => db.unarchiveUnit(b): DataChange({DataArea.units}, unitId: b),
        addCellB: DataChange({DataArea.cells}, unitId: b),
        () => db.changeCell(b, 2, cellTypeId: s.cellTypeId, date: _day(3, 1)):
            DataChange({DataArea.cells}, unitId: b),
        () => db.setCellRemovalDate(s.cellId, _day(3, 1)): DataChange({
          DataArea.cells,
        }, unitId: s.unitId),
        () => db.clearCellRemovalDate(s.cellId): DataChange({
          DataArea.cells,
        }, unitId: s.unitId),
        () async => db.deleteCell((await db.cellsOf(b)).last.id): DataChange({
          DataArea.cells,
          DataArea.cellNotifications,
        }, unitId: b),
        () => db.rememberCellNotification(
          CellNotification(
            cellId: s.cellId,
            levelKey: 'k',
            nearingStart: _day(11, 1),
            state: NotificationState.scheduled,
          ),
        ): DataChange({
          DataArea.cellNotifications,
        }, unitId: s.unitId),
        () => db.forgetScheduledCellNotifications(s.cellId): DataChange({
          DataArea.cellNotifications,
        }, unitId: s.unitId),
        () => startInventedRun(db, s): DataChange({
          DataArea.runs,
        }, unitId: s.unitId),
        // Refused: nothing is announced.
        () => db.correctUnit(b, UnitCorrection(name: '')): null,
        () => db.deleteUnit(s.unitId): null,
        () => db.deleteCell(s.cellId): null,
        () => db.setDiverName('\uD800'): null,
        () => db.deleteUnit(b): DataChange({
          DataArea.units,
          DataArea.cells,
          DataArea.settings,
          DataArea.cellNotifications,
        }, unitId: b),
        () => db.addCellType(
          typeKey: 'invented-announced-type',
          technology: CellTechnology.galvanic,
          levels: const [],
        ): DataChange({
          DataArea.levels,
        }),
      };
      for (final MapEntry(key: write, value: change) in expected.entries) {
        expect(await next(write), change);
      }
    });

    test('a listener that reads when the signal arrives finds what the write '
        'kept: a corrected cell, an edited level, a level back to its shipped '
        'value, a value of a run, the text, the date, a step, a timer and a '
        'recorded warning of a run, the closing of a run, a run cancelled, each '
        'announced with its unit when it is about one; a write that fails '
        'announces nothing (review of what comes next, S8)', () async {
      final (db, s) = await _seeded();
      final level = (await db.levelsOf(s.cellTypeId)).single;
      final shipped = await shippedAsStored(db, level.id!);
      // What the listener read when each signal arrived.
      Future<String> Function()? read;
      final heard = <(DataChange, String)>[];
      // The reads of the listener still running.
      final reading = <Future<void>>[];
      final listening = db.changes().listen((change) {
        final reader = read;
        reading.add(() async {
          heard.add((change, reader == null ? '' : await reader()));
        }());
      });
      addTearDown(listening.cancel);
      Future<void> settled() async {
        await pumpEventQueue();
        await Future.wait(reading);
        reading.clear();
      }

      Future<(DataChange, String)?> next(
        Future<Object?> Function() write,
        Future<String> Function() reader,
      ) async {
        await settled();
        heard.clear();
        read = reader;
        try {
          await write();
        } on Object {
          // A refused write: it announces nothing, checked below.
        }
        await settled();
        expect(heard.length, lessThanOrEqualTo(1), reason: '$heard');
        return heard.firstOrNull;
      }

      Future<String> installed() async =>
          '${(await db.cell(s.cellId))!.installationDate?.format()}';
      Future<String> number() async =>
          '${((await db.levels()).single.limit as BoundLevel).value} '
          '${(await db.levels()).single.edited}';
      expect(
        await next(
          () => db.correctCell(
            s.cellId,
            cellTypeId: s.cellTypeId,
            position: 1,
            manufactureDate: null,
            installationDate: CalendarDate(2025, 12, 1),
          ),
          installed,
        ),
        (DataChange({DataArea.cells}, unitId: s.unitId), '2025-12-01'),
      );
      expect(
        await next(
          () => db.editLevel(
            level.id!,
            BoundLevel(
              level: WarningLevel.warning,
              side: LimitSide.low,
              numberRaisesLevel: false,
              value: ExactDecimal.parse('7.50'),
              unit: 'mV',
            ),
            shipped: shipped,
          ),
          number,
        ),
        (DataChange({DataArea.levels}), '7.50 true'),
      );
      expect(await next(() => db.resetLevel(level.id!, shipped), number), (
        DataChange({DataArea.levels}),
        '7.25 false',
      ));
      final run = await startInventedRun(db, s);
      Future<String> values() async => '${(await db.valuesOf(run)).length}';
      Future<String> status() async => '${(await db.run(run))?.status}';
      expect(
        await next(
          () => db.saveValue(
            run,
            'invented.R1',
            'mv-air',
            subject: CellSubject(s.cellId),
            number: ExactDecimal.parse('9.10'),
          ),
          values,
        ),
        // A field saved announces what one run holds, not the runs
        // (task L of the trip build: a keystroke wakes no list of runs).
        (DataChange({DataArea.runContent}, unitId: s.unitId), '1'),
      );
      expect(
        await next(
          () => db.saveRunText(run, RunTextField.notes, 'Invented note'),
          () async => '${(await db.run(run))!.notes}',
        ),
        (DataChange({DataArea.runContent}, unitId: s.unitId), 'Invented note'),
      );
      // The other writes of a run each announce the unit of the run too
      // (review of the corrections, edits and overlap, S4).
      expect(
        await next(
          () => db.saveRunDateTime(run, CalendarDate(2026, 1, 3), null),
          () async {
            final row = (await db.run(run))!;
            return '${row.date.format()} ${row.time}';
          },
        ),
        // The date is a field, and orders a list of the runs.
        (
          DataChange({DataArea.runs, DataArea.runContent}, unitId: s.unitId),
          '2026-01-03 null',
        ),
      );
      Future<String> answer() async {
        final row = (await db.answersOf(run))
            .singleWhere((a) => a.stepKey == 'invented.R1');
        return '${row.state} ${row.held}';
      }

      expect(
        await next(
          () => db.saveStepState(run, 'invented.R1', StepState.passed),
          answer,
        ),
        (
          DataChange({DataArea.runContent}, unitId: s.unitId),
          '${StepState.passed} null',
        ),
      );
      expect(
        await next(
          () => db.saveStepTimer(
            run,
            'invented.R1',
            startedAt: fixedNow(),
            held: const Duration(seconds: 7),
          ),
          answer,
        ),
        (
          DataChange({DataArea.runContent}, unitId: s.unitId),
          '${StepState.passed} ${const Duration(seconds: 7)}',
        ),
      );
      expect(
        await next(
          () => db.recordWarning(
            NewWarning(
              runId: run,
              level: WarningLevel.info,
              cause: 'invented-cause',
            ),
          ),
          () async => '${(await db.warningsOf(run)).length}',
        ),
        (DataChange({DataArea.runs}, unitId: s.unitId), '1'),
      );
      expect(await next(() => db.completeRun(run), status), (
        DataChange({DataArea.runs}, unitId: s.unitId),
        '${RunStatus.completed}',
      ));
      // Writes that fail: nothing is announced.
      expect(await next(() => db.completeRun(run), status), isNull);
      expect(
        await next(
          () => db.saveValue(
            run,
            'invented.R2',
            'mv-air',
            subject: CellSubject(s.cellId),
            number: ExactDecimal.parse('9.20'),
          ),
          values,
        ),
        isNull,
      );
      expect(await next(() => db.cancelRun(999), status), isNull);
      final cancelled = await startInventedRun(db, s);
      expect(
        await next(
          () => db.cancelRun(cancelled),
          () async => '${await db.run(cancelled)}',
        ),
        (DataChange({DataArea.runs}, unitId: s.unitId), 'null'),
      );
    });

    test('the signal ends when the database is closed', () async {
      final db = await openIn(testFolder());
      final done = Completer<void>();
      db.changes().listen((_) {}, onDone: done.complete);
      await db.close();
      await done.future;
    });
  });
}
