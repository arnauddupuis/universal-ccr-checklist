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

// The units and the cells of the diver as the screens of milestone M4 read
// and write them (decisions D40 (c) to (g), D43 (k) to (t)), on a real
// database in a temporary folder.
//
// TEST FIXTURES, INVENTED: the files are the invented cell types file "F"
// and model file "trial" of docs/step-7/rules.md, section 3
// (test/rules/support/trial.dart), and the invented files of
// test/data/format/fixtures.dart; every number, date, name and text typed
// here is made up. None is a limit, level or text of a real rebreather.
// The ages these tests expect are not written here: each is what the rules
// give for the same inputs (judgeCellAge, ageLimitDates).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as raw;
import 'package:universal_ccr_checklist/core/numbers/exact_decimal.dart';
import 'package:universal_ccr_checklist/data/db/local_database.dart' as db;
import 'package:universal_ccr_checklist/data/format/format_model.dart'
    show CellKind, CellTypesFile, FormatUnit, LimitSide, OptionHardware;
import 'package:universal_ccr_checklist/data/format/format_model.dart'
    as format
    show WarningLevel;
import 'package:universal_ccr_checklist/data/format/format_values.dart';
import 'package:universal_ccr_checklist/data/repositories/current_cell_types.dart';
import 'package:universal_ccr_checklist/data/repositories/level_editor.dart'
    show DatabaseLevelEditor;
import 'package:universal_ccr_checklist/data/repositories/run_closer.dart'
    show runCellOf;
import 'package:universal_ccr_checklist/data/repositories/run_starter.dart';
import 'package:universal_ccr_checklist/data/repositories/units_repository.dart';
import 'package:universal_ccr_checklist/data/seeding/frozen_copies.dart'
    show FrozenCopiesException;
import 'package:universal_ccr_checklist/data/seeding/seeding.dart';
import 'package:universal_ccr_checklist/data/seeding/shipped_content.dart';
import 'package:universal_ccr_checklist/rules/cell_age.dart';

import '../../rules/support/trial.dart' as trial;
import '../db/support.dart' show databaseFile, openIn, testFolder;
import '../format/fixtures.dart' show draftSheet, sealedModelJson, txt;
import '../migration_test.dart' show keptFileOfVersion;
import '../seeding/support.dart'
    show decidedAppTextsJson, decidedCellTypesJson, inventedFiles;
import 'support.dart';

/// TEST FIXTURE: the day these tests call "today", invented.
final CalendarDate _today = CalendarDate(2024, 7, 1);

/// A database seeded with [content], and the repository over it.
class _Fx {
  _Fx(this.database, this.content, {CurrentCellTypes? current})
    : current =
          current ??
          DatabaseCurrentCellTypes(database: database, content: content);

  final db.LocalDatabase database;
  final ShippedContent content;
  final CurrentCellTypes current;

  DatabaseUnitsRepository get units => DatabaseUnitsRepository(
    database: database,
    content: content,
    cellTypes: current,
  );

  Future<int> model(String key) async =>
      (await database.models()).singleWhere((m) => m.modelKey == key).id;

  Future<int> type(String key) async =>
      (await database.cellTypes()).singleWhere((t) => t.typeKey == key).id;

  Future<int> list(String key) async =>
      (await database.definitionsOf(await model('trial')))
          .singleWhere((d) => d.definitionKey == key)
          .id;

  /// A unit of "trial" named [name].
  Future<int> unit({
    String name = 'Invented unit',
    int cellCount = 2,
    Set<String> options = const {},
  }) async => database.addUnit(
    db.NewUnit(
      modelId: await model('trial'),
      name: name,
      cellCount: cellCount,
      hardwareOptions: options,
    ),
  );

  /// A cell of [type] at [position] of [unit].
  Future<int> cell(
    int unit,
    int position, {
    String type = 'cell-types.CT21',
    CalendarDate? installed,
    ManufactureDate? manufactured,
  }) async => database.addCell(
    db.NewCell(
      unitId: unit,
      cellTypeId: await this.type(type),
      position: position,
      installationDate: installed,
      manufactureDate: manufactured,
    ),
  );

  /// Starts a run of the list trial.L1 on [unit], on an invented date.
  Future<int> start(int unit) async =>
      RunStarter(database: database, content: content).start(
        unitId: unit,
        definitionId: await list('trial.L1'),
        date: CalendarDate(2024, 3, 1),
        origin: db.RunOrigin.app,
      );

  /// What the rules give for the cell [cellId] on [date]: judgeCellAge with
  /// its own type key, the cell types file as it applies now, and the
  /// hardware options of its unit; sorted by the one function of the
  /// repositories.
  Future<CellAgeToday> expectedAge(int cellId, CalendarDate date) async {
    final cell = (await database.cell(cellId))!;
    final unit = (await database.unit(cell.unitId))!;
    final key = (await database.cellTypes())
        .singleWhere((t) => t.id == cell.cellTypeId)
        .typeKey;
    return classifyCellAge(
      judgeCellAge(
        runCellOf(cell),
        key,
        await current.asTheyApplyNow(),
        date,
        hardwareOptions: unit.hardwareOptions,
      ),
    );
  }

  /// The dates of the age limits of the cell [cellId] as the rules give
  /// them: ageLimitDates with its own type key, the cell types file as it
  /// applies now, and the hardware options of its unit.
  Future<CellDatesToday> expectedDates(int cellId) async {
    final cell = (await database.cell(cellId))!;
    final unit = (await database.unit(cell.unitId))!;
    final key = (await database.cellTypes())
        .singleWhere((t) => t.id == cell.cellTypeId)
        .typeKey;
    return CellDatesRead(
      ageLimitDates(
        runCellOf(cell),
        key,
        await current.asTheyApplyNow(),
        hardwareOptions: unit.hardwareOptions,
      ),
    );
  }

  /// What the repository could change: the units, their cells, the
  /// settings, the memory of the notifications, and the runs of each unit
  /// with their values.
  Future<List<Object?>> snapshot() async => [
    await database.units(),
    for (final u in await database.units()) await database.cellsOf(u.id),
    await database.diverSettings(),
    await database.cellNotifications(),
    for (final u in await database.units())
      for (final r in await database.runsOf(u.id)) ...[
        r,
        await database.valuesOf(r.id),
      ],
  ];
}

Future<_Fx> _open(List<ShippedFile> files, {Directory? dir}) async {
  final database = await openIn(dir ?? testFolder());
  addTearDown(database.close);
  final content = decodeShippedFiles(files);
  await seedShippedContent(database, content);
  return _Fx(database, content);
}

/// The same database seeded again with [files], as a later version of the
/// application would.
Future<_Fx> _reseed(_Fx fx, List<ShippedFile> files) async {
  final content = decodeShippedFiles(files);
  await seedShippedContent(fx.database, content);
  return _Fx(fx.database, content);
}

/// The age that [home] gives to the cell [cellId].
CellAgeToday _ageIn(HomeUnits home, int cellId) => [
  for (final u in home.units)
    for (final p in u.positions)
      for (final c in p.cells)
        if (c.cell.id == cellId) c.age,
].single;

/// TEST FIXTURE: the invented model "mini" (sealedModelJson), its list at
/// [version], named [name], with the invented hardware options [options]
/// (identifier to name).
Map<String, Object?> _mini({
  required String name,
  required int version,
  Map<String, String> options = const {},
}) {
  final json = sealedModelJson();
  json['model'] = {
    ...json['model']! as Map<String, Object?>,
    'name': txt(name),
    'options': [
      for (final MapEntry(:key, :value) in options.entries)
        {'id': key, 'name': txt(value)},
    ],
  };
  final list = (json['lists']! as List<Object?>).single!;
  (list as Map<String, Object?>)['version'] = version;
  return json;
}

/// The dates that [home] gives to the cell [cellId].
CellDatesToday? _datesIn(HomeUnits home, int cellId) => [
  for (final u in home.units)
    for (final p in u.positions)
      for (final c in p.cells)
        if (c.cell.id == cellId) c.dates,
].single;

/// The warnings of [age], as "level/cause/key".
List<String> _warnings(CellAgeToday age) => switch (age) {
  CellAgeJudged(:final warnings) => [
    for (final w in warnings)
      '${w.warning.level.name}/${w.warning.cause.wire}/${w.warning.limit.key}',
  ],
  CellAgeNotJudged() => throw StateError('not judged'),
};

/// A cell types file that cannot be built.
class _Unbuildable implements CurrentCellTypes {
  @override
  Future<CellTypesFile> asTheyApplyNow() async =>
      throw FrozenCopiesException(const []);
}

/// A cell types file given by the test.
class _Given implements CurrentCellTypes {
  _Given(this.file);

  final CellTypesFile file;

  @override
  Future<CellTypesFile> asTheyApplyNow() async => file;
}

/// A cell types file whose reading fails for a reason that is not a file
/// that cannot be built.
class _Failing implements CurrentCellTypes {
  @override
  Future<CellTypesFile> asTheyApplyNow() async =>
      throw StateError('fixture: a failure of the database');
}

/// [write] is refused for [refusal], and nothing of [fx] changes.
Future<void> _refused(
  _Fx fx,
  Future<Object?> Function() write,
  DiverRefusal refusal,
) async {
  final before = await fx.snapshot();
  await expectLater(write(), throwsA(DiverRefusedException(refusal)));
  expect(await fx.snapshot(), before, reason: refusal.name);
}

void main() {
  group('the home screen', () {
    test('every unit that is not archived, by identifier, with each position '
        'from 1 to its number of cells and the cells installed there (no '
        'removal date); removed cells are not judged; the default unit by '
        'the rule of the layer; a unit whose cells are not entered has empty '
        'positions and no warning of the repository (the critical warning of '
        'Arnaud\'s answer R10 is drawn by the screens: '
        'test/ui/units/cells_not_entered_test.dart)', () async {
      final fx = await _open(trialFiles());
      final a = await fx.unit(name: 'Invented A');
      final archived = await fx.unit(name: 'Invented B', cellCount: 4);
      final empty = await fx.unit(name: 'Invented C');
      final installed = await fx.cell(
        a,
        1,
        installed: CalendarDate(2024, 1, 15),
        manufactured: ManufactureDate.month(2024, 1),
      );
      final removed = await fx.cell(a, 2, installed: CalendarDate(2023, 1, 15));
      await fx.database.setCellRemovalDate(removed, CalendarDate(2024, 2, 1));
      await fx.cell(archived, 1, installed: CalendarDate(2024, 1, 15));
      await fx.database.archiveUnit(archived, CalendarDate(2024, 6, 1));

      final home = await fx.units.unitsToday(_today);
      expect(home.units.map((u) => u.unit.id), [a, empty]);
      expect(home.units.map((u) => u.unit.name), ['Invented A', 'Invented C']);
      expect(home.defaultUnitId, (await fx.database.defaultUnit())!.id);
      expect(home.defaultUnitId, a);
      final first = home.units.first;
      expect(first.positions.map((p) => p.position), [1, 2]);
      expect(first.positions[0].cells.map((c) => c.cell.id), [installed]);
      expect(first.positions[1].cells, isEmpty);
      expect(first.positions[0].cells.single.cell.installed, isTrue);
      final none = home.units.last;
      expect(none.positions.map((p) => p.position), [1, 2]);
      expect(none.positions.every((p) => p.cells.isEmpty), isTrue);

      expect((await fx.units.currentUnits()).map((u) => u.id), [a, empty]);
      expect((await fx.units.archivedUnits()).map((u) => u.id), [archived]);
      expect(
        (await fx.units.archivedUnits()).single.archivedOn,
        CalendarDate(2024, 6, 1),
      );
      await fx.units.unarchiveUnit(archived);
      expect((await fx.units.unitsToday(_today)).units.map((u) => u.unit.id), [
        a,
        archived,
        empty,
      ]);
    });

    test('the age of each installed cell is what the rules give for it: its '
        'own type key, the cell types file as it applies now, the date given '
        'and the hardware options of its unit', () async {
      final fx = await _open(trialFiles());
      final unit = await fx.unit();
      final galvanic = await fx.cell(
        unit,
        1,
        installed: CalendarDate(2024, 1, 15),
        manufactured: ManufactureDate.month(2024, 1),
      );
      final solid = await fx.cell(
        unit,
        2,
        type: 'cell-types.CT22',
        installed: CalendarDate(2021, 8, 1),
      );
      final home = await fx.units.unitsToday(_today);
      for (final cell in [galvanic, solid]) {
        expect(_ageIn(home, cell), await fx.expectedAge(cell, _today));
      }
      // Both judged, and not alike: each by its own type.
      expect(_warnings(_ageIn(home, galvanic)), isNotEmpty);
      expect(_warnings(_ageIn(home, solid)), isNotEmpty);
      expect(
        _warnings(_ageIn(home, galvanic)),
        isNot(_warnings(_ageIn(home, solid))),
      );
      // Another day, another judgement: the day is the caller's.
      final later = CalendarDate(2030, 1, 1);
      expect(
        _ageIn(await fx.units.unitsToday(later), galvanic),
        await fx.expectedAge(galvanic, later),
      );
      expect(
        _ageIn(await fx.units.unitsToday(later), galvanic),
        isNot(_ageIn(home, galvanic)),
      );
      // The cell, as the screens show it, with the name and kind of its type
      // as the file gives them.
      final view = home.units.single.positions[1].cells.single.cell;
      final ct22 = fx.content.cellTypes.cellTypes.singleWhere(
        (t) => t.id == 'cell-types.CT22',
      );
      expect(view.typeKey, 'cell-types.CT22');
      expect(view.typeName, ct22.name);
      expect(view.kind, const Known(CellKind.solidState));
      expect(view.installationDate, CalendarDate(2021, 8, 1));
      expect(view.manufactureDate, isNull);
      expect(view.unitId, unit);
    });

    test('a level that applies only with a hardware option is judged for the '
        'options of each unit', () async {
      final t = trial.Trial()
        ..levelLimit(
          'LV21',
          trial.bound(
            format.WarningLevel.critical,
            LimitSide.high,
            true,
            '7',
            FormatUnit.months,
            hardware: const Known(OptionHardware('trial.O1', present: true)),
          ),
        );
      // No cell types file can hold a hardware condition on a level, shipped
      // or not (the decoder refuses it: limitHardwareNotAllowed), so the file
      // as it applies now is given by the test, built in memory as the rules
      // tests build it.
      final seeded = await _open(trialFiles());
      final fx = _Fx(
        seeded.database,
        seeded.content,
        current: _Given(t.cellTypes()),
      );
      final equipped = await fx.unit(options: {'trial.O1'});
      final bare = await fx.unit();
      final cells = [
        for (final u in [equipped, bare])
          await fx.cell(
            u,
            1,
            installed: CalendarDate(2024, 1, 15),
            manufactured: ManufactureDate.month(2024, 1),
          ),
      ];
      final home = await fx.units.unitsToday(_today);
      for (final c in cells) {
        expect(_ageIn(home, c), await fx.expectedAge(c, _today));
      }
      expect(
        _warnings(_ageIn(home, cells[0])),
        contains(endsWith('/cell-types.LV21')),
      );
      expect(
        _warnings(_ageIn(home, cells[1])),
        isNot(contains(endsWith('/cell-types.LV21'))),
      );
      // The dates of the age limits, on the home screen and on the screen
      // of a cell: the same call, with the options of each unit; the two
      // units do not get the same dates (review of the reads, 2).
      for (final c in cells) {
        final expected = await fx.expectedDates(c);
        expect(_datesIn(home, c), expected);
        expect((await fx.units.cell(c, _today))!.dates, expected);
      }
      expect(
        (await fx.units.cell(cells[0], _today))!.dates,
        isNot((await fx.units.cell(cells[1], _today))!.dates),
      );
      expect(_datesIn(home, cells[0]), isNot(_datesIn(home, cells[1])));
      final summary = home.units.first.unit;
      expect(summary.options.map((o) => o.key), ['trial.O1']);
      expect(summary.options.single.name, isNotNull);
    });

    test('an edit of a level applies at the next read: the file as it applies '
        'now is read again at each read, never the shipped file', () async {
      final fx = await _open(trialFiles());
      final unit = await fx.unit();
      final cell = await fx.cell(
        unit,
        1,
        installed: CalendarDate(2024, 1, 15),
        manufactured: ManufactureDate.month(2024, 1),
      );
      final repository = fx.units;
      final before = _ageIn(await repository.unitsToday(_today), cell);
      final level = (await fx.database.currentLevels())
          .singleWhere((l) => l.levelKey == 'cell-types.LV21')
          .id!;
      await DatabaseLevelEditor(
        fx.database,
        fx.content,
      ).editNumber(level, ExactDecimal.parse('5'));
      final after = _ageIn(await repository.unitsToday(_today), cell);
      expect(after, await fx.expectedAge(cell, _today));
      expect(after, isNot(before));
      final cellRow = (await fx.database.cell(cell))!;
      expect(
        after,
        isNot(
          classifyCellAge(
            judgeCellAge(
              runCellOf(cellRow),
              'cell-types.CT21',
              fx.content.cellTypes,
              _today,
            ),
          ),
        ),
      );
      expect(
        (await repository.cell(cell, _today))!.age,
        await fx.expectedAge(cell, _today),
      );
      // The dates of the age limits too, on the screen of the cell and on
      // the home screen: as the file applies now, not as it is shipped
      // (review of the reads, 1).
      final datesNow = await fx.expectedDates(cell);
      expect((await repository.cell(cell, _today))!.dates, datesNow);
      expect(_datesIn(await repository.unitsToday(_today), cell), datesNow);
      expect(
        datesNow,
        isNot(
          CellDatesRead(
            ageLimitDates(
              runCellOf(cellRow),
              'cell-types.CT21',
              fx.content.cellTypes,
            ),
          ),
        ),
      );
    });

    test('the default unit that the diver chose is the default unit of the '
        'home screen (decision D40 (c)), also when it is not the first '
        'listed', () async {
      final fx = await _open(trialFiles());
      final first = await fx.unit(name: 'Invented A');
      final second = await fx.unit(name: 'Invented B');
      expect((await fx.units.unitsToday(_today)).defaultUnitId, first);
      await fx.database.chooseDefaultUnit(second);
      final home = await fx.units.unitsToday(_today);
      expect(home.units.map((u) => u.unit.id), [first, second]);
      expect(home.defaultUnitId, second);
      expect(home.defaultUnitId, (await fx.database.defaultUnit())!.id);
    });

    test('a cell changed on a day after today: the home screen shows the cell '
        'installed now, the one with no removal date (decision D43 (l)); the '
        'day of the change itself is not read (decision D42 (c))', () async {
      final fx = await _open(trialFiles());
      final unit = await fx.unit();
      final old = await fx.cell(unit, 1, installed: CalendarDate(2024, 1, 15));
      final tomorrow = CalendarDate(2024, 7, 2);
      final fresh = await fx.units.changeCell(
        unit,
        1,
        cellTypeId: await fx.type('cell-types.CT21'),
        date: tomorrow,
      );
      final home = await fx.units.unitsToday(_today);
      expect(home.units.single.positions.first.cells.map((c) => c.cell.id), [
        fresh,
      ]);
      expect(_ageIn(home, fresh), await fx.expectedAge(fresh, _today));
      final detail = (await fx.units.unit(unit, _today))!;
      expect(detail.removedCells.map((c) => c.id), [old]);
      expect(detail.removedCells.single.removalDate, tomorrow);
    });

    test('a file of version 1 that holds two installed cells at one position: '
        'the home screen gives both, none is dropped', () async {
      final dir = keptFileOfVersion(1);
      final v1 = raw.sqlite3.open(databaseFile(dir).path);
      final first = v1
          .select(
            'SELECT id, unit_id, cell_type_id FROM cells '
            'WHERE position = 1 AND removal_date IS NULL ORDER BY id',
          )
          .single;
      v1.execute(
        'INSERT INTO cells (unit_id, cell_type_id, position, '
        "installation_date) VALUES (?, ?, 1, '2026-01-01')",
        [first['unit_id'], first['cell_type_id']],
      );
      final second = v1.lastInsertRowId;
      v1.close();
      final database = await openIn(dir);
      addTearDown(database.close);
      final content = decodeShippedFiles(inventedFiles());
      final repository = DatabaseUnitsRepository(
        database: database,
        content: content,
        cellTypes: DatabaseCurrentCellTypes(
          database: database,
          content: content,
        ),
      );
      final home = await repository.unitsToday(CalendarDate(2026, 1, 2));
      final unit = home.units.singleWhere((u) => u.unit.id == first['unit_id']);
      expect(unit.positions.first.cells.map((c) => c.cell.id), [
        first['id'],
        second,
      ]);
    });

    test('a cell types file that cannot be built: each installed cell "could '
        'not be judged", never "no warning", and its dates are not read '
        '(decision D43 (n)); any other failure is thrown', () async {
      final seeded = await _open(trialFiles());
      final unit = await seeded.unit();
      final cell = await seeded.cell(
        unit,
        1,
        installed: CalendarDate(2024, 1, 15),
      );
      final fx = _Fx(seeded.database, seeded.content, current: _Unbuildable());
      final home = await fx.units.unitsToday(_today);
      expect(_ageIn(home, cell), const CellAgeNotJudged());
      final detail = (await fx.units.cell(cell, _today))!;
      expect(detail.age, const CellAgeNotJudged());
      expect(detail.dates, const CellDatesNotRead());
      expect(
        (await fx.units.unit(
          unit,
          _today,
        ))!.today.positions.first.cells.single.age,
        const CellAgeNotJudged(),
      );
      final failing = _Fx(seeded.database, seeded.content, current: _Failing());
      await expectLater(failing.units.unitsToday(_today), throwsStateError);
    });
  });

  group('the screens of a unit and of a cell', () {
    test('the screen of a cell: its age and the dates of its age levels as '
        'the rules give them; a removed cell is not judged; a cell or a unit '
        'that does not exist is null', () async {
      final fx = await _open(trialFiles());
      final unit = await fx.unit(options: {'trial.O1'});
      final cell = await fx.cell(
        unit,
        1,
        installed: CalendarDate(2024, 1, 15),
        manufactured: ManufactureDate.month(2024, 1),
      );
      final detail = (await fx.units.cell(cell, _today))!;
      final row = (await fx.database.cell(cell))!;
      expect(detail.age, await fx.expectedAge(cell, _today));
      expect(
        detail.dates,
        CellDatesRead(
          ageLimitDates(
            runCellOf(row),
            'cell-types.CT21',
            await fx.current.asTheyApplyNow(),
            hardwareOptions: {'trial.O1'},
          ),
        ),
      );
      expect((detail.dates! as CellDatesRead).dates.limits, isNotEmpty);
      expect(detail.unit.id, unit);
      expect(detail.cell.id, cell);

      await fx.units.setRemovalDate(cell, CalendarDate(2024, 3, 1));
      final removed = (await fx.units.cell(cell, _today))!;
      expect(removed.age, isNull);
      expect(removed.dates, isNull);
      expect(removed.cell.removalDate, CalendarDate(2024, 3, 1));
      expect(removed.cell.installed, isFalse);

      expect(await fx.units.cell(9999, _today), isNull);
      expect(await fx.units.unit(9999, _today), isNull);
    });

    test('the screen of a unit: whether a checklist is in progress on it and '
        'whether one is recorded, in the four cases; the numbers of cells '
        'and the options its model allows', () async {
      final fx = await _open(trialFiles());
      final unit = await fx.unit();
      final other = await fx.unit(name: 'Invented other');
      Future<(bool, bool)> flags(int id) async {
        final d = (await fx.units.unit(id, _today))!;
        return (d.checklistInProgress, d.hasRecordedChecklists);
      }

      expect(await flags(unit), (false, false));
      final first = await fx.start(unit);
      expect(await flags(unit), (true, false));
      expect(await flags(other), (false, false));
      await fx.database.completeRun(first);
      expect(await flags(unit), (false, true));
      final second = await fx.start(unit);
      expect(await flags(unit), (true, true));
      await fx.database.abortRun(second, reason: null);
      expect(await flags(unit), (false, true));

      // A unit whose only checklist is aborted has a recorded checklist: it
      // is archived, not deleted (decision D40 (d); review of the reads, 5).
      final third = await fx.unit(name: 'Invented third');
      await fx.database.abortRun(await fx.start(third), reason: null);
      expect(await flags(third), (false, true));
      await expectLater(
        fx.units.deleteUnit(third),
        throwsA(const DiverRefusedException(DiverRefusal.recordedRuns)),
      );

      final detail = (await fx.units.unit(unit, _today))!;
      expect(detail.cellCountsAllowed, [2, 4]);
      expect(detail.optionsAllowed.map((o) => o.key), ['trial.O1']);
      expect(detail.optionsAllowed.single.name, isNotNull);
      expect(detail.modelRetired, isFalse);
      expect(detail.today.unit.modelKey, 'trial');
    });

    test(
      'CELL-06, decided by Arnaud\'s answer R9 (a), "a) yes": every cell type '
      'that the installed application ships is offered for a cell, on '
      'every unit, with its name and its kind as the file gives them, and '
      'a cell of any of them is added to a unit of any model. This holds '
      'what the application does today about REQUIREMENTS.md, line 138: '
      '"Some cells are galvanic, others are solid state sensors. The only '
      'CCR model on our list that officially supports solid state sensors '
      'is the Halcyon Symbios. Mixing them on a rEvo (2 solid state '
      'sensors and 3 galvanic) is an unsupported modification of the '
      'rEvo." It proves the kinds as the file gives them; the warning of R9 '
      '(b), "b) a warning", is proven in '
      'test/ui/cells/solid_state_warning_test.dart',
      () async {
        final fx = await _open(trialFiles());
        final offered = await fx.units.cellTypesOffered();
        expect(offered.map((c) => c.typeKey), [
          for (final t in fx.content.cellTypes.cellTypes) t.id,
        ]);
        expect(offered.map((c) => c.typeKey), [
          'cell-types.CT21',
          'cell-types.CT22',
        ]);
        expect(offered.map((c) => c.kind), [
          const Known(CellKind.galvanic),
          const Known(CellKind.solidState),
        ]);
        for (final c in offered) {
          expect(c.id, await fx.type(c.typeKey));
          expect(
            c.name,
            fx.content.cellTypes.cellTypes
                .singleWhere((t) => t.id == c.typeKey)
                .name,
          );
        }
        final unit = await fx.unit();
        for (final (position, c) in offered.indexed) {
          final added = await fx.units.addCell(
            db.NewCell(unitId: unit, cellTypeId: c.id, position: position + 1),
          );
          expect((await fx.database.cell(added))!.cellTypeId, c.id);
        }
      },
    );
  });

  group('the model of a unit and the notice of a draft', () {
    test('the notice by the one rule of the catalogue: none for a unit of a '
        'sealed model over sealed shared files, one for a unit of a draft '
        'model', () async {
      Future<bool> notice(Map<String, Object?> model) async {
        final fx = await _open(
          inventedFiles(
            cellTypes: decidedCellTypesJson(sealed: true),
            appTexts: decidedAppTextsJson(sealed: true),
            models: {'mini.json': model},
          ),
        );
        final unit = await fx.database.addUnit(
          db.NewUnit(
            modelId: await fx.model('mini'),
            name: 'Invented unit',
            cellCount: 2,
          ),
        );
        final summary = (await fx.units.unit(unit, _today))!.today.unit;
        expect(summary.modelName, isA<Known<LocalizedText>>());
        expect((await fx.units.unitsToday(_today)).units.single.unit, summary);
        return summary.showsDraftNotice;
      }

      expect(await notice(sealedModelJson()), isFalse);
      expect(
        await notice(sealedModelJson()..['sheet'] = draftSheet('mini.md')),
        isTrue,
      );
    });

    test('a unit of a model that a later seeding retired keeps the name of '
        'its model and of its options; no unit of a retired model is '
        'created', () async {
      final fx = await _open(inventedFiles());
      final trialModel = await fx.model('trial');
      final unit = await fx.database.addUnit(
        db.NewUnit(
          modelId: trialModel,
          name: 'Invented unit',
          cellCount: 2,
          hardwareOptions: {'trial.O1', 'trial.O2'},
        ),
      );
      final before = (await fx.units.unit(unit, _today))!;
      final later = await _reseed(
        fx,
        inventedFiles(models: {'mini.json': sealedModelJson()}),
      );
      final after = (await later.units.unit(unit, _today))!;
      expect(after.modelRetired, isTrue);
      expect(before.modelRetired, isFalse);
      expect(after.today.unit.modelName, before.today.unit.modelName);
      expect(after.today.unit.modelName, isA<Known<LocalizedText>>());
      expect(after.today.unit.options, before.today.unit.options);
      expect(after.today.unit.options.map((o) => o.key), [
        'trial.O1',
        'trial.O2',
      ]);
      expect(after.today.unit.options.first.name, isA<Known<LocalizedText>>());
      expect(
        after.today.unit.options.last.name,
        isA<Undecided<LocalizedText>>(),
      );
      await _refused(
        later,
        () => later.units.addUnit(
          modelId: trialModel,
          name: 'Invented unit',
          cellCount: 2,
        ),
        DiverRefusal.modelRetired,
      );
    });

    test('a unit of a model whose body can no longer be read: no name of '
        'its model or of its options, and the notice of a draft (decision '
        'D43 (t))', () async {
      final fx = await _open(inventedFiles());
      final unit = await fx.database.addUnit(
        db.NewUnit(
          modelId: await fx.model('trial'),
          name: 'Invented unit',
          cellCount: 2,
          hardwareOptions: {'trial.O1'},
        ),
      );
      // A later version whose cell types file no longer holds what the body
      // of "trial" names, and that no longer ships "trial".
      final later = await _reseed(
        fx,
        inventedFiles(
          cellTypes: decidedCellTypesJson(sealed: true),
          appTexts: decidedAppTextsJson(sealed: true),
          models: {'mini.json': sealedModelJson()},
        ),
      );
      final summary = (await later.units.unitsToday(_today)).units.single.unit;
      expect(summary.id, unit);
      expect(summary.modelName, isNull);
      expect(summary.options, [const NamedOption('trial.O1', null)]);
      expect(summary.showsDraftNotice, isTrue);
      expect(summary.modelKey, 'trial');
    });

    test('a model with one retired and one current body that name it '
        'differently: the unit is named by the current body, the newest that '
        'is not retired (review of the reads, 9)', () async {
      final fx = await _open(
        inventedFiles(
          cellTypes: decidedCellTypesJson(sealed: true),
          appTexts: decidedAppTextsJson(sealed: true),
          models: {'mini.json': _mini(name: 'Invented first name', version: 1)},
        ),
      );
      final model = await fx.model('mini');
      final unit = await fx.units.addUnit(
        modelId: model,
        name: 'Invented unit',
        cellCount: 2,
      );
      final later = await _reseed(
        fx,
        inventedFiles(
          cellTypes: decidedCellTypesJson(sealed: true),
          appTexts: decidedAppTextsJson(sealed: true),
          models: {
            'mini.json': _mini(name: 'Invented second name', version: 2),
          },
        ),
      );
      final definitions = await later.database.definitionsOf(model);
      expect(definitions.map((d) => (d.version, d.retired)), [
        ('1', true),
        ('2', false),
      ]);
      final first = fx.content.models.single.loaded.file.model.name;
      final current = later.content.models.single.loaded.file.model.name;
      expect(first, isNot(current));
      final summary = (await later.units.unit(unit, _today))!.today.unit;
      expect(summary.modelName, current);
      expect(
        (await later.units.unitsToday(_today)).units.single.unit.modelName,
        current,
      );
    });

    test('an option that the current body of its model, which can be read, '
        'no longer names keeps its identifier with no name; the others keep '
        'their names (review of the reads, 17)', () async {
      final fx = await _open(
        inventedFiles(
          cellTypes: decidedCellTypesJson(sealed: true),
          appTexts: decidedAppTextsJson(sealed: true),
          models: {
            'mini.json': _mini(
              name: 'Invented small rebreather',
              version: 1,
              options: {
                'mini.O1': 'Invented option one',
                'mini.O2': 'Invented option two',
              },
            ),
          },
        ),
      );
      final model = await fx.model('mini');
      final unit = await fx.units.addUnit(
        modelId: model,
        name: 'Invented unit',
        cellCount: 2,
        hardwareOptions: {'mini.O1', 'mini.O2'},
      );
      final later = await _reseed(
        fx,
        inventedFiles(
          cellTypes: decidedCellTypesJson(sealed: true),
          appTexts: decidedAppTextsJson(sealed: true),
          models: {
            'mini.json': _mini(
              name: 'Invented small rebreather',
              version: 2,
              options: {'mini.O1': 'Invented option one'},
            ),
          },
        ),
      );
      final named =
          later.content.models.single.loaded.file.model.options.single;
      final detail = (await later.units.unit(unit, _today))!;
      expect(detail.today.unit.modelName, isNotNull);
      expect(detail.today.unit.showsDraftNotice, isFalse);
      expect(detail.today.unit.options, [
        NamedOption('mini.O1', named.name),
        const NamedOption('mini.O2', null),
      ]);
      expect(detail.optionsAllowed, detail.today.unit.options);
    });
  });

  group('the writes, each refused with nothing written', () {
    test('a cell type that a later version no longer ships: not offered; a '
        'new cell or a change of cell of that type is refused with nothing '
        'written; the dates of a cell of that type are still corrected '
        '(decision D40 (f)); it has no name, no kind, and its age cannot be '
        'judged for a reason that is not an open question', () async {
      final fx = await _open(trialFiles());
      final unit = await fx.unit();
      final solid = await fx.cell(
        unit,
        1,
        type: 'cell-types.CT22',
        installed: CalendarDate(2024, 1, 15),
      );
      final ct22 = await fx.type('cell-types.CT22');
      // A later version that no longer ships CT22.
      final t = trial.Trial()
        ..kinds.remove('cell-types.CT22')
        ..levels.remove('cell-types.LV27')
        ..levels.remove('cell-types.LV28');
      final later = await _reseed(fx, trialFiles(t));
      expect((await later.units.cellTypesOffered()).map((c) => c.typeKey), [
        'cell-types.CT21',
      ]);
      await _refused(
        later,
        () => later.units.addCell(
          db.NewCell(unitId: unit, cellTypeId: ct22, position: 2),
        ),
        DiverRefusal.cellTypeNotOffered,
      );
      await _refused(
        later,
        () => later.units.changeCell(
          unit,
          1,
          cellTypeId: ct22,
          date: CalendarDate(2024, 6, 1),
        ),
        DiverRefusal.cellTypeNotOffered,
      );
      await later.units.correctCell(
        solid,
        cellTypeId: ct22,
        position: 1,
        manufactureDate: null,
        installationDate: CalendarDate(2024, 1, 16),
      );
      expect(
        (await later.database.cell(solid))!.installationDate,
        CalendarDate(2024, 1, 16),
      );
      // The cell of the retired type: no name, no kind, and its age cannot
      // be judged for a reason that is not an open question.
      final view = (await later.units.cell(solid, _today))!;
      expect(view.cell.typeName, isNull);
      expect(view.cell.kind, isNull);
      final age = view.age! as CellAgeJudged;
      expect(age.cannotJudge.map((n) => n.reason), [
        NotJudgedReason.cellTypeUnknown,
      ]);
      expect(age, await later.expectedAge(solid, _today));
      expect(
        (view.dates! as CellDatesRead).dates.notDated,
        const Because(NotJudgedReason.cellTypeUnknown),
      );
    });

    test('a unit: created with what its model allows; refused for a number '
        'of cells or an option that its model does not allow, a name empty '
        'once its spaces are cut, a name the database cannot store', () async {
      final fx = await _open(trialFiles());
      final model = await fx.model('trial');
      for (final (write, refusal) in [
        (
          () =>
              fx.units.addUnit(modelId: model, name: 'Invented', cellCount: 3),
          DiverRefusal.cellCountNotAllowed,
        ),
        (
          () => fx.units.addUnit(
            modelId: model,
            name: 'Invented',
            cellCount: 2,
            hardwareOptions: {'trial.O9'},
          ),
          DiverRefusal.optionNotOfModel,
        ),
        (
          () => fx.units.addUnit(modelId: model, name: '', cellCount: 2),
          DiverRefusal.emptyName,
        ),
        (
          () => fx.units.addUnit(modelId: model, name: ' \t ', cellCount: 2),
          DiverRefusal.emptyName,
        ),
        (
          () => fx.units.addUnit(modelId: model, name: '\uD800', cellCount: 2),
          DiverRefusal.textNotStorable,
        ),
      ]) {
        await _refused(fx, write, refusal);
      }
      await expectLater(
        fx.units.addUnit(modelId: 9999, name: 'Invented', cellCount: 2),
        throwsA(const DiverRowGoneException(DiverRowKind.model, 9999)),
      );
      final unit = await fx.units.addUnit(
        modelId: model,
        name: ' Invented ',
        cellCount: 4,
        hardwareOptions: {'trial.O1'},
      );
      final row = (await fx.database.unit(unit))!;
      expect(row.name, ' Invented ');
      expect(row.cellCount, 4);
      expect(row.hardwareOptions, {'trial.O1'});
    });

    test('a unit corrected: refused for a number of cells below an installed '
        'cell, a number or an option its model does not allow, an empty '
        'name, a name the database cannot store, and a change of its cells '
        'or options while a checklist is in progress', () async {
      final fx = await _open(trialFiles());
      final unit = await fx.unit(cellCount: 4);
      await fx.cell(unit, 4, installed: CalendarDate(2024, 1, 15));
      for (final (correction, refusal) in [
        (db.UnitCorrection(cellCount: 2), DiverRefusal.cellBeyondCount),
        (db.UnitCorrection(cellCount: 3), DiverRefusal.cellCountNotAllowed),
        (
          db.UnitCorrection(hardwareOptions: {'trial.O9'}),
          DiverRefusal.optionNotOfModel,
        ),
        (db.UnitCorrection(name: '  '), DiverRefusal.emptyName),
        (db.UnitCorrection(name: '\uD800'), DiverRefusal.textNotStorable),
      ]) {
        await _refused(
          fx,
          () => fx.units.correctUnit(unit, correction),
          refusal,
        );
      }
      final run = await fx.start(unit);
      await _refused(
        fx,
        () => fx.units.correctUnit(
          unit,
          db.UnitCorrection(hardwareOptions: {'trial.O1'}),
        ),
        DiverRefusal.runInProgress,
      );
      await fx.units.correctUnit(
        unit,
        db.UnitCorrection(name: 'Invented new name'),
      );
      expect((await fx.database.unit(unit))!.name, 'Invented new name');
      await fx.database.cancelRun(run);
      await fx.units.correctUnit(
        unit,
        db.UnitCorrection(hardwareOptions: {'trial.O1'}),
      );
      expect((await fx.database.unit(unit))!.hardwareOptions, {'trial.O1'});
      await expectLater(
        fx.units.correctUnit(9999, db.UnitCorrection(name: 'x')),
        throwsA(const DiverRowGoneException(DiverRowKind.unit, 9999)),
      );
    });

    test('a unit deleted, archived, brought back: refused while a checklist '
        'is in progress on it, and deleted only while no checklist is '
        'recorded on it', () async {
      final fx = await _open(trialFiles());
      final unit = await fx.unit();
      await fx.cell(unit, 1, installed: CalendarDate(2024, 1, 15));
      final run = await fx.start(unit);
      await _refused(
        fx,
        () => fx.units.deleteUnit(unit),
        DiverRefusal.runInProgress,
      );
      await _refused(
        fx,
        () => fx.units.archiveUnit(unit, _today),
        DiverRefusal.runInProgress,
      );
      await fx.database.completeRun(run);
      await _refused(
        fx,
        () => fx.units.deleteUnit(unit),
        DiverRefusal.recordedRuns,
      );
      await fx.units.archiveUnit(unit, _today);
      expect((await fx.database.unit(unit))!.archivedOn, _today);
      await fx.units.unarchiveUnit(unit);
      expect((await fx.database.unit(unit))!.archived, isFalse);

      final spare = await fx.unit(name: 'Invented spare');
      await fx.units.deleteUnit(spare);
      expect(await fx.database.unit(spare), isNull);
      await expectLater(
        fx.units.deleteUnit(spare),
        throwsA(DiverRowGoneException(DiverRowKind.unit, spare)),
      );
    });

    test('a cell added: refused for a type that is not offered, a position '
        'the unit does not have, a second installed cell at a position, two '
        'cells of one position on one day, and while a checklist is in '
        'progress', () async {
      final fx = await _open(trialFiles());
      final unit = await fx.unit();
      final ct21 = await fx.type('cell-types.CT21');
      await fx.cell(unit, 1, installed: CalendarDate(2024, 1, 15));
      final gone = await fx.cell(unit, 2, installed: CalendarDate(2024, 1, 1));
      await fx.database.setCellRemovalDate(gone, CalendarDate(2024, 3, 1));
      for (final (cell, refusal) in [
        (
          db.NewCell(unitId: unit, cellTypeId: 9999, position: 2),
          DiverRefusal.cellTypeNotOffered,
        ),
        (
          db.NewCell(unitId: unit, cellTypeId: ct21, position: 3),
          DiverRefusal.cellBeyondCount,
        ),
        (
          db.NewCell(unitId: unit, cellTypeId: ct21, position: 0),
          DiverRefusal.cellBeyondCount,
        ),
        (
          db.NewCell(unitId: unit, cellTypeId: ct21, position: 1),
          DiverRefusal.secondInstalledCell,
        ),
        (
          db.NewCell(
            unitId: unit,
            cellTypeId: ct21,
            position: 2,
            installationDate: CalendarDate(2024, 2, 1),
          ),
          DiverRefusal.cellsOverlap,
        ),
      ]) {
        await _refused(fx, () => fx.units.addCell(cell), refusal);
      }
      final run = await fx.start(unit);
      await _refused(
        fx,
        () => fx.units.addCell(
          db.NewCell(unitId: unit, cellTypeId: ct21, position: 2),
        ),
        DiverRefusal.runInProgress,
      );
      await fx.database.cancelRun(run);
      final added = await fx.units.addCell(
        db.NewCell(
          unitId: unit,
          cellTypeId: ct21,
          position: 2,
          installationDate: CalendarDate(2024, 3, 1),
          manufactureDate: ManufactureDate.month(2024, 2),
        ),
      );
      expect((await fx.database.cell(added))!.position, 2);
      await expectLater(
        fx.units.addCell(
          db.NewCell(unitId: 9999, cellTypeId: ct21, position: 1),
        ),
        throwsA(const DiverRowGoneException(DiverRowKind.unit, 9999)),
      );
    });

    test('a cell corrected, removed, put back and changed: the refusals of the '
        'layer reach the screen typed', () async {
      final fx = await _open(trialFiles());
      final unit = await fx.unit();
      final ct21 = await fx.type('cell-types.CT21');
      final ct22 = await fx.type('cell-types.CT22');
      final pointed = await fx.cell(
        unit,
        1,
        installed: CalendarDate(2024, 1, 15),
      );
      final run = await fx.start(unit);
      await _refused(
        fx,
        () => fx.units.correctCell(
          pointed,
          cellTypeId: ct22,
          position: 1,
          manufactureDate: null,
          installationDate: CalendarDate(2024, 1, 15),
        ),
        DiverRefusal.runInProgress,
      );
      await fx.database.saveValue(
        run,
        'trial.R1',
        'trial.V1',
        subject: db.CellSubject(pointed),
        number: ExactDecimal.parse('40'),
      );
      await _refused(
        fx,
        () => fx.units.changeCell(
          unit,
          1,
          cellTypeId: ct21,
          date: CalendarDate(2024, 6, 1),
        ),
        DiverRefusal.runInProgress,
      );
      await _refused(
        fx,
        () => fx.units.setRemovalDate(pointed, CalendarDate(2024, 6, 1)),
        DiverRefusal.runInProgress,
      );
      await fx.database.completeRun(run);
      await _refused(
        fx,
        () => fx.units.correctCell(
          pointed,
          cellTypeId: ct22,
          position: 1,
          manufactureDate: null,
          installationDate: CalendarDate(2024, 1, 15),
        ),
        DiverRefusal.valuesPointToCell,
      );
      // Its dates are still corrected (decision D40 (f)).
      await fx.units.correctCell(
        pointed,
        cellTypeId: ct21,
        position: 1,
        manufactureDate: ManufactureDate.month(2023, 12),
        installationDate: CalendarDate(2024, 1, 14),
      );
      await _refused(
        fx,
        () => fx.units.changeCell(
          unit,
          1,
          cellTypeId: ct21,
          date: CalendarDate(2024, 1, 1),
        ),
        DiverRefusal.removalBeforeInstallation,
      );
      await _refused(
        fx,
        () => fx.units.setRemovalDate(pointed, CalendarDate(2024, 1, 1)),
        DiverRefusal.removalBeforeInstallation,
      );
      await fx.units.setRemovalDate(pointed, CalendarDate(2024, 3, 1));
      await _refused(
        fx,
        () => fx.units.correctCell(
          pointed,
          cellTypeId: ct21,
          position: 1,
          manufactureDate: null,
          installationDate: CalendarDate(2024, 4, 1),
        ),
        DiverRefusal.removalBeforeInstallation,
      );
      final next = await fx.cell(unit, 1, installed: CalendarDate(2024, 3, 1));
      await _refused(
        fx,
        () => fx.units.clearRemovalDate(pointed),
        DiverRefusal.secondInstalledCell,
      );
      await _refused(
        fx,
        () => fx.units.changeCell(
          unit,
          3,
          cellTypeId: ct21,
          date: CalendarDate(2024, 6, 1),
        ),
        DiverRefusal.cellBeyondCount,
      );
      await _refused(
        fx,
        () => fx.units.changeCell(
          unit,
          1,
          cellTypeId: 9999,
          date: CalendarDate(2024, 6, 1),
        ),
        DiverRefusal.cellTypeNotOffered,
      );
      await _refused(
        fx,
        () => fx.units.correctCell(
          next,
          cellTypeId: 9999,
          position: 1,
          manufactureDate: null,
          installationDate: CalendarDate(2024, 3, 1),
        ),
        DiverRefusal.cellTypeNotOffered,
      );
      // A position below 1 is one that no unit has: a typed refusal before
      // the layer, never a raw constraint of the database (review of the
      // writes, S2).
      for (final position in [0, -1]) {
        await _refused(
          fx,
          () => fx.units.correctCell(
            next,
            cellTypeId: ct21,
            position: position,
            manufactureDate: null,
            installationDate: CalendarDate(2024, 3, 1),
          ),
          DiverRefusal.cellBeyondCount,
        );
      }
      // A change of cell, on a date the diver types (decision D40 (e)).
      final changed = await fx.units.changeCell(
        unit,
        1,
        cellTypeId: ct22,
        date: CalendarDate(2024, 6, 1),
        manufactureDate: ManufactureDate.month(2024, 5),
      );
      expect(
        (await fx.database.cell(next))!.removalDate,
        CalendarDate(2024, 6, 1),
      );
      final fresh = (await fx.database.cell(changed))!;
      expect(fresh.installationDate, CalendarDate(2024, 6, 1));
      expect(fresh.cellTypeId, ct22);
      expect(fresh.manufactureDate, ManufactureDate.month(2024, 5));
      await expectLater(
        fx.units.correctCell(
          9999,
          cellTypeId: ct21,
          position: 1,
          manufactureDate: null,
          installationDate: null,
        ),
        throwsA(const DiverRowGoneException(DiverRowKind.cell, 9999)),
      );
    });

    test('a removal date cleared, typed by mistake: the cell is installed '
        'again', () async {
      final fx = await _open(trialFiles());
      final unit = await fx.unit();
      final cell = await fx.cell(unit, 1, installed: CalendarDate(2024, 1, 15));
      await fx.units.setRemovalDate(cell, CalendarDate(2024, 3, 1));
      expect(
        (await fx.units.unitsToday(_today)).units.single.positions.first.cells,
        isEmpty,
      );
      await fx.units.clearRemovalDate(cell);
      expect(
        (await fx.units.unitsToday(_today)).units.single.positions.first.cells
            .map((c) => c.cell.id),
        [cell],
      );
    });

    test('before a corrected installation date is saved: how many recorded '
        'checklists hold values of the cell dated before it (decision D40 '
        '(g))', () async {
      final fx = await _open(trialFiles());
      final unit = await fx.unit();
      final cell = await fx.cell(unit, 1, installed: CalendarDate(2024, 1, 15));
      final run = await fx.start(unit);
      await fx.database.saveValue(
        run,
        'trial.R1',
        'trial.V1',
        subject: db.CellSubject(cell),
        number: ExactDecimal.parse('40'),
      );
      await fx.database.completeRun(run);
      // The run is dated 2024-03-01 (_Fx.start).
      expect(
        await fx.units.recordedChecklistsBefore(cell, CalendarDate(2024, 4, 1)),
        1,
      );
      expect(
        await fx.units.recordedChecklistsBefore(cell, CalendarDate(2024, 2, 1)),
        0,
      );
    });

    test('a recorded checklist dated on the new installation date itself is '
        'not counted: decision D40 (g) counts those "dated before the new '
        'date", strictly', () async {
      final fx = await _open(trialFiles());
      final unit = await fx.unit();
      final cell = await fx.cell(unit, 1, installed: CalendarDate(2024, 1, 15));
      final run = await fx.start(unit);
      await fx.database.saveValue(
        run,
        'trial.R1',
        'trial.V1',
        subject: db.CellSubject(cell),
        number: ExactDecimal.parse('40'),
      );
      await fx.database.completeRun(run);
      expect(
        await fx.units.recordedChecklistsBefore(cell, CalendarDate(2024, 3, 1)),
        0,
      );
    });
  });

  group('a cell deleted, entered by mistake (decisions D44 (ac), D45 (i))', () {
    test('refused while a checklist is in progress on its unit, then while a '
        'value of a run points to it, with nothing written; kept otherwise, '
        'with the memory of its notifications, also on an archived unit; '
        'the change of the cells is announced with the unit', () async {
      final fx = await _open(trialFiles());
      final unit = await fx.unit();
      final pointed = await fx.cell(
        unit,
        1,
        installed: CalendarDate(2024, 1, 15),
      );
      final mistake = await fx.cell(
        unit,
        2,
        installed: CalendarDate(2024, 2, 1),
      );
      await fx.database.rememberCellNotification(
        db.CellNotification(
          cellId: mistake,
          levelKey: 'cell-types.LV21',
          nearingStart: CalendarDate(2024, 8, 1),
          state: db.NotificationState.scheduled,
        ),
      );
      final run = await fx.start(unit);
      for (final cell in [mistake, pointed]) {
        await _refused(
          fx,
          () => fx.units.deleteCell(cell),
          DiverRefusal.runInProgress,
        );
      }
      await fx.database.saveValue(
        run,
        'trial.R1',
        'trial.V1',
        subject: db.CellSubject(pointed),
        number: ExactDecimal.parse('40'),
      );
      await fx.database.completeRun(run);
      await _refused(
        fx,
        () => fx.units.deleteCell(pointed),
        DiverRefusal.valuesPointToCell,
      );
      // An aborted run holds its values too.
      final aborted = await fx.unit(name: 'Invented aborted');
      final held = await fx.cell(aborted, 1);
      final abortedRun = await fx.start(aborted);
      await fx.database.saveValue(
        abortedRun,
        'trial.R1',
        'trial.V1',
        subject: db.CellSubject(held),
        number: ExactDecimal.parse('40'),
      );
      await fx.database.abortRun(abortedRun, reason: null);
      await _refused(
        fx,
        () => fx.units.deleteCell(held),
        DiverRefusal.valuesPointToCell,
      );

      final changes = <DataChange>[];
      final subscription = fx.units.changes().listen(changes.add);
      addTearDown(subscription.cancel);
      await fx.units.deleteCell(mistake);
      await pumpEventQueue();
      expect(await fx.database.cell(mistake), isNull);
      expect(await fx.database.cellNotificationsOf(mistake), isEmpty);
      expect(changes, hasLength(1));
      expect(changes.single.unitId, unit);
      expect(changes.single.areas, contains(DataArea.cells));
      expect(
        (await fx.units.unitsToday(_today)).units.first.positions[1].cells,
        isEmpty,
      );
      await expectLater(
        fx.units.deleteCell(mistake),
        throwsA(DiverRowGoneException(DiverRowKind.cell, mistake)),
      );

      // Not refused on an archived unit (decision D42 (e)).
      final spare = await fx.cell(unit, 2);
      await fx.units.archiveUnit(unit, _today);
      await fx.units.deleteCell(spare);
      expect(await fx.database.cell(spare), isNull);
    });

    test('a checklist in progress on another unit does not stop the '
        'deletion of a cell: only a checklist in progress on its own unit '
        'does (decision D48 (b))', () async {
      final fx = await _open(trialFiles());
      final busy = await fx.unit();
      final busyCell = await fx.cell(busy, 1);
      final other = await fx.unit(name: 'Invented other');
      final mistake = await fx.cell(other, 1);
      await fx.start(busy);
      await _refused(
        fx,
        () => fx.units.deleteCell(busyCell),
        DiverRefusal.runInProgress,
      );
      await fx.units.deleteCell(mistake);
      expect(await fx.database.cell(mistake), isNull);
      expect(await fx.database.cell(busyCell), isNotNull);
      expect(await fx.units.cell(mistake, _today), isNull);
    });

    test('a change of cell made by mistake is undone: the new cell deleted, '
        'then the removal date of the old one cleared; the unit is as before '
        'the change', () async {
      final fx = await _open(trialFiles());
      final unit = await fx.unit();
      final old = await fx.cell(
        unit,
        1,
        installed: CalendarDate(2024, 1, 15),
        manufactured: ManufactureDate.month(2023, 12),
      );
      final before = await fx.snapshot();
      final homeBefore = await fx.units.unitsToday(_today);
      final fresh = await fx.units.changeCell(
        unit,
        1,
        cellTypeId: await fx.type('cell-types.CT22'),
        date: CalendarDate(2024, 6, 1),
      );
      expect(await fx.snapshot(), isNot(before));
      await fx.units.deleteCell(fresh);
      await fx.units.clearRemovalDate(old);
      expect(await fx.snapshot(), before);
      expect(await fx.units.unitsToday(_today), homeBefore);
    });
  });

  group('a row that is gone (decision D45 (f))', () {
    test('every write and count of a unit or a cell that is gone throws a '
        'typed exception that says which kind of row, with nothing written; '
        'the reads of a unit and of a cell give null', () async {
      final fx = await _open(trialFiles());
      final unit = await fx.unit();
      final cell = await fx.cell(unit, 1, installed: CalendarDate(2024, 1, 15));
      final ct21 = await fx.type('cell-types.CT21');
      // A second cell first: the unit and the cell that are gone have
      // different numbers, so that a check of one kind of row cannot read
      // the other (decision D48 (b)); a cell that is there has the number
      // of the unit that is gone.
      await fx.cell(unit, 2);
      final goneUnit = await fx.unit(name: 'Invented gone');
      final goneCell = await fx.cell(goneUnit, 1);
      await fx.units.deleteUnit(goneUnit);
      expect(goneCell, isNot(goneUnit));
      expect(await fx.database.cell(goneUnit), isNotNull);
      expect(await fx.database.unit(goneCell), isNull);
      final model = await fx.model('trial');
      final before = await fx.snapshot();
      final unitGone = DiverRowGoneException(DiverRowKind.unit, goneUnit);
      final cellGone = DiverRowGoneException(DiverRowKind.cell, goneCell);
      for (final (name, write, gone)
          in <(String, Future<Object?> Function(), DiverRowGoneException)>[
            (
              'correctUnit',
              () =>
                  fx.units.correctUnit(goneUnit, db.UnitCorrection(name: 'x')),
              unitGone,
            ),
            ('deleteUnit', () => fx.units.deleteUnit(goneUnit), unitGone),
            (
              'archiveUnit',
              () => fx.units.archiveUnit(goneUnit, _today),
              unitGone,
            ),
            ('unarchiveUnit', () => fx.units.unarchiveUnit(goneUnit), unitGone),
            (
              'addCell',
              () => fx.units.addCell(
                db.NewCell(unitId: goneUnit, cellTypeId: ct21, position: 1),
              ),
              unitGone,
            ),
            (
              'changeCell',
              () => fx.units.changeCell(
                goneUnit,
                1,
                cellTypeId: ct21,
                date: _today,
              ),
              unitGone,
            ),
            (
              'correctCell',
              () => fx.units.correctCell(
                goneCell,
                cellTypeId: ct21,
                position: 1,
                manufactureDate: null,
                installationDate: null,
              ),
              cellGone,
            ),
            (
              'recordedChecklistsBefore',
              () => fx.units.recordedChecklistsBefore(goneCell, _today),
              cellGone,
            ),
            (
              'setRemovalDate',
              () => fx.units.setRemovalDate(goneCell, _today),
              cellGone,
            ),
            (
              'clearRemovalDate',
              () => fx.units.clearRemovalDate(goneCell),
              cellGone,
            ),
            ('deleteCell', () => fx.units.deleteCell(goneCell), cellGone),
            (
              'addUnit',
              () => fx.units.addUnit(
                modelId: model + 1000,
                name: 'Invented',
                cellCount: 2,
              ),
              DiverRowGoneException(DiverRowKind.model, model + 1000),
            ),
          ]) {
        await expectLater(write(), throwsA(gone), reason: name);
        expect(await fx.snapshot(), before, reason: name);
      }
      expect(await fx.units.unit(goneUnit, _today), isNull);
      expect(await fx.units.cell(goneCell, _today), isNull);
      // A row that is there is not taken for a row that is gone: what the
      // layer throws for it passes as it is.
      await expectLater(
        fx.units.addCell(
          db.NewCell(unitId: unit, cellTypeId: 9999, position: 2),
        ),
        throwsA(const DiverRefusedException(DiverRefusal.cellTypeNotOffered)),
      );
      expect(await fx.units.recordedChecklistsBefore(cell, _today), 0);
    });
  });

  test('the change signal of the layer, as it is: one kept write, one change, '
      'with its unit', () async {
    final fx = await _open(trialFiles());
    final unit = await fx.unit();
    final changes = <DataChange>[];
    final subscription = fx.units.changes().listen(changes.add);
    addTearDown(subscription.cancel);
    await fx.units.archiveUnit(unit, _today);
    await pumpEventQueue();
    expect(changes, hasLength(1));
    expect(changes.single.unitId, unit);
    expect(changes.single.areas, contains(DataArea.units));
  });
}
