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

// The view models of the cells, without a screen: each view model of ONE
// row stops for good once its row is gone, also when a new row takes its
// number (decisions D48 (d), D53 (h)); a cell is deleted only through the
// seam of the deletions (decisions D44 (ac), D45 (o)); a second touch
// writes nothing; the form of a cell asks the number of recorded checklists
// only when a corrected installation date is given, and says it only when
// it is not zero (decision D44 (y)); the change of a cell is dated today by
// default. INVENTED data (test/support/units_fixtures.dart). Engineering of
// the screens; the requirements are named in the tests of the screens.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/core/dates/app_day.dart';
import 'package:universal_ccr_checklist/core/dates/parse_result.dart';
import 'package:universal_ccr_checklist/data/repositories/units_repository.dart';
import 'package:universal_ccr_checklist/ui/cells/cell_form_view_model.dart';
import 'package:universal_ccr_checklist/ui/cells/cell_view_model.dart';
import 'package:universal_ccr_checklist/ui/cells/change_cell_view_model.dart';
import 'package:universal_ccr_checklist/ui/cells/remove_cell_view_model.dart';
import 'package:universal_ccr_checklist/ui/common/diver_deletions.dart';
import 'package:universal_ccr_checklist/ui/common/reading_view_model.dart';
import 'package:universal_ccr_checklist/ui/common/write_outcome.dart';
import 'package:universal_ccr_checklist/widgets/date_field/date_field.dart'
    show DateFieldError;
import 'package:universal_ccr_checklist/widgets/manufacture_date_field/manufacture_date_field.dart'
    show ManufactureDateError;

import '../../support/app_fixtures.dart';
import '../../support/home_fixtures.dart' show fixtureNothing;
import '../../support/units_fixtures.dart';

/// TEST FIXTURE: the deletions, recorded; [failure] thrown when set.
class _Deletions implements DiverDeletions {
  final List<String> calls = [];
  Object? failure;

  @override
  Future<void> deleteUnit(int unitId) async => calls.add('deleteUnit($unitId)');

  @override
  Future<void> deleteCell(int cellId) async {
    calls.add('deleteCell($cellId)');
    final f = failure;
    if (f != null) throw f;
  }
}

/// TEST FIXTURE: the units that also count the reads of `cell`.
class _Units extends RecordingUnits {
  int cellReads = 0;

  @override
  Future<CellDetail?> cell(int cellId, CalendarDate today) {
    cellReads++;
    return super.cell(cellId, today);
  }
}

/// TEST FIXTURE: an invented day.
final CalendarDate _today = CalendarDate(2026, 12, 7);
AppDay _day() => AppDay(now: () => DateTime(2026, 12, 7, 10));

/// Lets the reads that a signal started end.
Future<void> _settle() async {
  for (var i = 0; i < 5; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

/// TEST FIXTURE: an installed cell [id] of the unit 5 at [position].
CellDetail _cell(
  int id, {
  int position = 1,
  ManufactureDate? made,
  CalendarDate? installed,
  CalendarDate? removed,
  bool archived = false,
}) => fixtureCellDetail(
  fixtureCellWith(
    id: id,
    unitId: 5,
    position: position,
    manufactureDate: made,
    installationDate: installed,
    removalDate: removed,
  ),
  unit: fixtureUnitWith(
    id: 5,
    archivedOn: archived ? CalendarDate(2026, 11, 2) : null,
  ),
);

/// TEST FIXTURE: the unit 5, with the cell [cellId] at position 1 installed
/// on [installed].
UnitDetail _unit({int cellId = 51, CalendarDate? installed}) {
  final unit = fixtureUnitWith(id: 5);
  return fixtureUnitDetail(
    unit,
    positions: [
      PositionToday(1, [
        CellToday(
          fixtureCellWith(
            id: cellId,
            unitId: 5,
            position: 1,
            installationDate: installed ?? CalendarDate(2025, 1, 1),
          ),
          fixtureNothing(),
          null,
        ),
      ]),
      PositionToday(2, const []),
      PositionToday(3, const []),
    ],
  );
}

void main() {
  late _Units units;
  late FixedApplicationData data;
  late AppDay day;
  late RecordingLog log;

  setUp(() {
    units = _Units()..cellTypes = fixtureCellTypes();
    data = fixtureUnitsData(units: units);
    day = _day();
    log = RecordingLog();
  });

  tearDown(() => day.dispose());

  group('a view model of ONE row, once its row is gone, a signal and a new '
      'row with the same number show nothing new (D48 (d), D53 (h))', () {
    final cells = <String, RowReadingViewModel<Object?> Function()>{
      'the screen of a cell': () => CellViewModel(
        diver: data,
        deletions: _Deletions(),
        cellId: 51,
        day: day,
        log: log,
      ),
      'the correction of a cell': () => CellFormViewModel.correct(
        diver: data,
        cellId: 51,
        day: day,
        log: log,
      ),
      'the removal of a cell': () =>
          RemoveCellViewModel(diver: data, cellId: 51, day: day, log: log),
    };
    for (final MapEntry(key: name, value: build) in cells.entries) {
      test(name, () async {
        units.cells = {51: _cell(51)};
        final model = build();
        addTearDown(model.dispose);
        await model.start();
        expect(model.state, isA<ScreenReady<Object?>>());

        units.cells = {};
        units.emit(DataChange({DataArea.cells}, unitId: 5));
        await _settle();
        expect(model.state, isA<ScreenGone<Object?>>());
        final reads = units.cellReads;

        // A new cell takes the number 51 (the closed schema can give it
        // again).
        units.cells = {51: _cell(51, position: 2)};
        units.emit(DataChange({DataArea.cells}, unitId: 5));
        await _settle();
        await model.retry();
        await model.reload();
        expect(model.state, isA<ScreenGone<Object?>>());
        expect(units.cellReads, reads);
        expect(units.hasListener, isFalse);
      });
    }

    final ofUnits = <String, RowReadingViewModel<Object?> Function()>{
      'the form of a new cell': () => CellFormViewModel.newCell(
        diver: data,
        unitId: 5,
        position: 2,
        day: day,
        log: log,
      ),
      'the change of a cell': () => ChangeCellViewModel(
        diver: data,
        unitId: 5,
        position: 1,
        day: day,
        log: log,
      ),
    };
    for (final MapEntry(key: name, value: build) in ofUnits.entries) {
      test(name, () async {
        units.units = {5: _unit()};
        final model = build();
        addTearDown(model.dispose);
        await model.start();
        expect(model.state, isA<ScreenReady<Object?>>());

        units.units = {};
        units.emit(DataChange({DataArea.units}, unitId: 5));
        await _settle();
        expect(model.state, isA<ScreenGone<Object?>>());
        final reads = units.unitReads;

        units.units = {5: _unit(cellId: 99)};
        units.emit(DataChange({DataArea.units}, unitId: 5));
        await _settle();
        await model.retry();
        await model.reload();
        expect(model.state, isA<ScreenGone<Object?>>());
        expect(units.unitReads, reads);
        expect(units.hasListener, isFalse);
      });
    }
  });

  group('the screen of a cell', () {
    test('reads again on a change of the cells, the units, the levels and '
        'the catalogue, and on a new day; not on a change of the settings', () {
      final model = CellViewModel(
        diver: data,
        deletions: _Deletions(),
        cellId: 51,
        day: day,
        log: log,
      );
      addTearDown(model.dispose);
      for (final area in [
        DataArea.cells,
        DataArea.units,
        DataArea.levels,
        DataArea.catalogue,
      ]) {
        expect(model.concerns(DataChange({area})), isTrue, reason: '$area');
      }
      expect(model.concerns(DataChange({DataArea.settings})), isFalse);
    });

    test('deletes ONLY through the seam of the deletions, never through the '
        'repository; a second touch deletes nothing', () async {
      units.cells = {51: _cell(51)};
      final deletions = _Deletions();
      final model = CellViewModel(
        diver: data,
        deletions: deletions,
        cellId: 51,
        day: day,
        log: log,
      );
      addTearDown(model.dispose);
      await model.start();
      final first = model.delete();
      final second = model.delete();
      expect(await first, isTrue);
      expect(await second, isFalse);
      expect(deletions.calls, ['deleteCell(51)']);
      expect(units.calls, isEmpty);
      expect(model.lastOutcome?.$1, CellAction.delete);
      expect(model.lastOutcome?.$2, isA<WriteDone<void>>());
    });

    test('a refusal of the seam is kept, nothing logged', () async {
      units.cells = {51: _cell(51)};
      final deletions = _Deletions()
        ..failure = const DiverRefusedException(DiverRefusal.valuesPointToCell);
      final model = CellViewModel(
        diver: data,
        deletions: deletions,
        cellId: 51,
        day: day,
        log: log,
      );
      addTearDown(model.dispose);
      await model.start();
      expect(await model.delete(), isFalse);
      final outcome = model.lastOutcome!.$2;
      expect(outcome, isA<WriteRefused<void>>());
      expect(
        (outcome as WriteRefused<void>).refusal,
        DiverRefusal.valuesPointToCell,
      );
      expect(log.entries, isEmpty);
    });

    test('puts a removed cell back by clearing its removal date', () async {
      units.cells = {51: _cell(51, removed: CalendarDate(2026, 1, 1))};
      final model = CellViewModel(
        diver: data,
        deletions: _Deletions(),
        cellId: 51,
        day: day,
        log: log,
      );
      addTearDown(model.dispose);
      await model.start();
      expect(await model.putBack(), isTrue);
      expect(units.calls, ['clearRemovalDate(51)']);
    });
  });

  group('the form of a cell', () {
    test('a new cell starts with no type, no date, at its position; the '
        'form is not changed until the diver changes it', () async {
      units.units = {5: _unit()};
      final model = CellFormViewModel.newCell(
        diver: data,
        unitId: 5,
        position: 2,
        day: day,
        log: log,
      );
      addTearDown(model.dispose);
      await model.start();
      expect(model.typeId, isNull);
      expect(model.made, isNull);
      expect(model.installed, isNull);
      expect(model.position, 2);
      expect(model.dirty, isFalse);
      model.chooseType(1);
      expect(model.dirty, isTrue);
    });

    test('a new cell is saved with what the diver gave, once; a type is '
        'required first', () async {
      units.units = {5: _unit()};
      final model = CellFormViewModel.newCell(
        diver: data,
        unitId: 5,
        position: 2,
        day: day,
        log: log,
      );
      addTearDown(model.dispose);
      await model.start();
      expect(await model.save(), isA<CellStays>());
      expect(model.typeMissing, isTrue);
      expect(units.addedCells, isEmpty);

      model
        ..chooseType(2)
        ..typeMade(Parsed(ManufactureDate.month(2026, 8)))
        ..typeInstalled(Parsed(CalendarDate(2026, 9, 1)));
      final first = model.save();
      final second = model.save();
      expect(await first, isA<CellSaved>());
      expect(await second, isA<CellStays>());
      expect(units.addedCells, [
        NewCell(
          unitId: 5,
          cellTypeId: 2,
          position: 2,
          manufactureDate: ManufactureDate.month(2026, 8),
          installationDate: CalendarDate(2026, 9, 1),
        ),
      ]);
      expect(units.countsAsked, isEmpty);
    });

    test('a field whose text is refused saves nothing (decision D43 (s): a '
        'day after today is refused by the field)', () async {
      units.units = {5: _unit()};
      final model = CellFormViewModel.newCell(
        diver: data,
        unitId: 5,
        position: 2,
        day: day,
        log: log,
      )..chooseType(1);
      addTearDown(model.dispose);
      await model.start();
      model.typeMade(const Refused(ManufactureDateError.afterLatest));
      expect(await model.save(), isA<CellStays>());
      expect(units.addedCells, isEmpty);
    });

    test(
      'a manufacture date after the installation date is refused by the '
      'form (decision D44 (aa)), a month alone of the same month is not',
      () async {
        units.units = {5: _unit()};
        final model = CellFormViewModel.newCell(
          diver: data,
          unitId: 5,
          position: 2,
          day: day,
          log: log,
        );
        addTearDown(model.dispose);
        await model.start();
        model
          ..chooseType(1)
          ..typeInstalled(Parsed(CalendarDate(2026, 8, 1)))
          ..typeMade(Parsed(ManufactureDate.month(2026, 9)));
        expect(await model.save(), isA<CellStays>());
        expect(model.madeAfterInstalled, isTrue);
        model.typeMade(Parsed(ManufactureDate.day(CalendarDate(2026, 8, 2))));
        expect(await model.save(), isA<CellStays>());
        model.typeMade(Parsed(ManufactureDate.month(2026, 8)));
        expect(model.madeAfterInstalled, isFalse);
        expect(await model.save(), isA<CellSaved>());
        expect(
          units.addedCells.single.manufactureDate,
          ManufactureDate.month(2026, 8),
        );
      },
    );

    test(
      'a correction with nothing changed writes nothing and closes',
      () async {
        units.cells = {51: _cell(51, installed: CalendarDate(2025, 1, 1))};
        final model = CellFormViewModel.correct(
          diver: data,
          cellId: 51,
          day: day,
          log: log,
        );
        addTearDown(model.dispose);
        await model.start();
        expect(model.dirty, isFalse);
        expect(await model.save(), isA<CellSaved>());
        expect(units.calls, isEmpty);
        expect(units.countsAsked, isEmpty);
      },
    );

    test('a corrected installation date asks the number first, with the new '
        'date; nothing is said and the cell is saved when it is 0 (decision '
        'D44 (y))', () async {
      units.cells = {51: _cell(51, installed: CalendarDate(2025, 1, 1))};
      final model = CellFormViewModel.correct(
        diver: data,
        cellId: 51,
        day: day,
        log: log,
      );
      addTearDown(model.dispose);
      await model.start();
      model.typeInstalled(Parsed(CalendarDate(2025, 3, 1)));
      expect(await model.save(), isA<CellSaved>());
      expect(units.countsAsked, [(51, CalendarDate(2025, 3, 1))]);
      expect(
        units.correctedCells.single.installationDate,
        CalendarDate(2025, 3, 1),
      );
    });

    test('a number that is not zero is said before anything is written; '
        'confirmed, all four fields are sent', () async {
      units
        ..cells = {
          51: _cell(
            51,
            installed: CalendarDate(2025, 1, 1),
            made: ManufactureDate.month(2024, 6),
          ),
        }
        ..recordedBefore = 2;
      final model = CellFormViewModel.correct(
        diver: data,
        cellId: 51,
        day: day,
        log: log,
      );
      addTearDown(model.dispose);
      await model.start();
      model.typeInstalled(Parsed(CalendarDate(2025, 3, 1)));
      final step = await model.save();
      expect(step, isA<CellAsks>());
      expect((step as CellAsks).count, 2);
      expect(step.date, CalendarDate(2025, 3, 1));
      expect(units.calls, isEmpty);
      expect(await model.confirmSave(), isA<CellSaved>());
      expect(units.correctedCells, [
        (
          cellId: 51,
          cellTypeId: 1,
          position: 1,
          manufactureDate: ManufactureDate.month(2024, 6),
          installationDate: CalendarDate(2025, 3, 1),
        ),
      ]);
    });

    test('an installation date moved EARLIER with recorded checklists before '
        'the new date: the number is said before anything is written, as '
        'for a later date (decisions D40 (g), D44 (y); fault O14 of the '
        'review wave-3-review-i-cells.md)', () async {
      units
        ..cells = {51: _cell(51, installed: CalendarDate(2025, 3, 1))}
        ..recordedBefore = 3;
      final model = CellFormViewModel.correct(
        diver: data,
        cellId: 51,
        day: day,
        log: log,
      );
      addTearDown(model.dispose);
      await model.start();
      model.typeInstalled(Parsed(CalendarDate(2024, 11, 1)));
      final step = await model.save();
      expect(step, isA<CellAsks>());
      expect((step as CellAsks).count, 3);
      expect(step.date, CalendarDate(2024, 11, 1));
      expect(units.countsAsked, [(51, CalendarDate(2024, 11, 1))]);
      expect(units.calls, isEmpty);
      expect(await model.confirmSave(), isA<CellSaved>());
      expect(
        units.correctedCells.single.installationDate,
        CalendarDate(2024, 11, 1),
      );
    });

    test('a second confirmation while the first one is written writes '
        'nothing more (decision D56 (e))', () async {
      units
        ..cells = {51: _cell(51, installed: CalendarDate(2025, 1, 1))}
        ..recordedBefore = 2
        ..holdWrites = Completer<void>();
      final model = CellFormViewModel.correct(
        diver: data,
        cellId: 51,
        day: day,
        log: log,
      );
      addTearDown(model.dispose);
      await model.start();
      model.typeInstalled(Parsed(CalendarDate(2025, 3, 1)));
      expect(await model.save(), isA<CellAsks>());
      final first = model.confirmSave();
      await _settle();
      expect(model.busy, isTrue);
      expect(await model.confirmSave(), isA<CellStays>());
      expect(await model.save(), isA<CellStays>());
      units.holdWrites!.complete();
      expect(await first, isA<CellSaved>());
      expect(units.writesAsked, 1);
      expect(units.correctedCells, hasLength(1));
    });

    test('the number is not asked when the installation date is emptied or '
        'only the manufacture date changes', () async {
      units.cells = {51: _cell(51, installed: CalendarDate(2025, 1, 1))};
      final model = CellFormViewModel.correct(
        diver: data,
        cellId: 51,
        day: day,
        log: log,
      );
      addTearDown(model.dispose);
      await model.start();
      model.typeMade(Parsed(ManufactureDate.month(2024, 6)));
      expect(await model.save(), isA<CellSaved>());
      model.typeInstalled(const Parsed(null));
      expect(await model.save(), isA<CellSaved>());
      expect(units.countsAsked, isEmpty);
      expect(units.correctedCells, hasLength(2));
    });

    test('a change signal never resets what the diver typed', () async {
      units.cells = {51: _cell(51, installed: CalendarDate(2025, 1, 1))};
      final model = CellFormViewModel.correct(
        diver: data,
        cellId: 51,
        day: day,
        log: log,
      );
      addTearDown(model.dispose);
      await model.start();
      model
        ..chooseType(2)
        ..typeInstalled(Parsed(CalendarDate(2025, 2, 2)));
      units.cells = {51: _cell(51, installed: CalendarDate(2024, 1, 1))};
      units.emit(DataChange({DataArea.cells}, unitId: 5));
      await _settle();
      expect(model.typeId, 2);
      expect(model.installed, CalendarDate(2025, 2, 2));
    });

    test('on an archived unit only the dates change: the type and the '
        'position are sent as read (decision D44 (w))', () async {
      units.cells = {
        51: _cell(51, position: 2, installed: null, archived: true),
      };
      final model = CellFormViewModel.correct(
        diver: data,
        cellId: 51,
        day: day,
        log: log,
      );
      addTearDown(model.dispose);
      await model.start();
      expect(model.datesOnly, isTrue);
      model
        ..chooseType(2)
        ..choosePosition(3)
        ..typeMade(Parsed(ManufactureDate.month(2020, 2)));
      expect(model.typeId, 1);
      expect(model.position, 2);
      expect(await model.save(), isA<CellSaved>());
      expect(units.correctedCells.single.cellTypeId, 1);
      expect(units.correctedCells.single.position, 2);
      expect(
        units.correctedCells.single.manufactureDate,
        ManufactureDate.month(2020, 2),
      );
    });

    test('a refusal is kept until the next edit; a row gone is said', () async {
      units
        ..cells = {51: _cell(51)}
        ..writeFailure = const DiverRefusedException(
          DiverRefusal.valuesPointToCell,
        );
      final model = CellFormViewModel.correct(
        diver: data,
        cellId: 51,
        day: day,
        log: log,
      );
      addTearDown(model.dispose);
      await model.start();
      model.choosePosition(2);
      expect(await model.save(), isA<CellStays>());
      expect(model.outcome, isA<WriteRefused<Object?>>());
      model.choosePosition(3);
      expect(model.outcome, isNull);
      units.writeFailure = const DiverRowGoneException(DiverRowKind.cell, 51);
      expect(await model.save(), isA<CellStays>());
      expect(model.outcome, isA<WriteGone<Object?>>());
    });
  });

  group('the change of a cell', () {
    test('is dated today by default, proposes the type in place, and writes '
        'one change for one position', () async {
      units.units = {5: _unit()};
      final model = ChangeCellViewModel(
        diver: data,
        unitId: 5,
        position: 1,
        day: day,
        log: log,
      );
      addTearDown(model.dispose);
      await model.start();
      expect(model.date, _today);
      expect(model.typeId, 1);
      expect(model.dirty, isFalse);
      final first = model.change();
      final second = model.change();
      expect(await first, isTrue);
      expect(await second, isFalse);
      expect(units.changedCells, [
        (
          unitId: 5,
          position: 1,
          cellTypeId: 1,
          date: _today,
          manufactureDate: null,
        ),
      ]);
    });

    test('takes the earliest day it accepts from the cell in place', () async {
      units.units = {5: _unit(installed: CalendarDate(2025, 4, 5))};
      final model = ChangeCellViewModel(
        diver: data,
        unitId: 5,
        position: 1,
        day: day,
        log: log,
      );
      addTearDown(model.dispose);
      await model.start();
      final read = model.data!;
      expect(model.earliestOf(read), CalendarDate(2025, 4, 5));
      expect(model.cellsInPlace(read).single.id, 51);
    });

    test('a manufacture date after the date of the change is refused by the '
        'form (decision D44 (aa))', () async {
      units.units = {5: _unit()};
      final model = ChangeCellViewModel(
        diver: data,
        unitId: 5,
        position: 1,
        day: day,
        log: log,
      );
      addTearDown(model.dispose);
      await model.start();
      model
        ..typeDate(Parsed(CalendarDate(2026, 6, 1)))
        ..typeMade(Parsed(ManufactureDate.month(2026, 7)));
      expect(await model.change(), isFalse);
      expect(model.madeAfterChange, isTrue);
      expect(units.changedCells, isEmpty);
    });

    test('a refusal is said, nothing written', () async {
      units
        ..units = {5: _unit()}
        ..writeFailure = const DiverRefusedException(
          DiverRefusal.runInProgress,
        );
      final model = ChangeCellViewModel(
        diver: data,
        unitId: 5,
        position: 1,
        day: day,
        log: log,
      );
      addTearDown(model.dispose);
      await model.start();
      expect(await model.change(), isFalse);
      expect(
        (model.outcome! as WriteRefused<int>).refusal,
        DiverRefusal.runInProgress,
      );
    });
  });

  group('the removal of a cell', () {
    test('an installed cell is removed today by default', () async {
      units.cells = {51: _cell(51)};
      final model = RemoveCellViewModel(
        diver: data,
        cellId: 51,
        day: day,
        log: log,
      );
      addTearDown(model.dispose);
      await model.start();
      expect(model.date, _today);
      expect(model.dirty, isFalse);
      expect(await model.save(), isTrue);
      expect(units.calls, ['setRemovalDate(51, ${_today.format()})']);
    });

    test('a removed cell starts on its removal date, and a refused text '
        'saves nothing', () async {
      units.cells = {51: _cell(51, removed: CalendarDate(2026, 1, 2))};
      final model = RemoveCellViewModel(
        diver: data,
        cellId: 51,
        day: day,
        log: log,
      );
      addTearDown(model.dispose);
      await model.start();
      expect(model.date, CalendarDate(2026, 1, 2));
      model.typeDate(const Refused(DateFieldError.afterLatest));
      expect(model.dirty, isTrue);
      expect(await model.save(), isFalse);
      expect(units.calls, isEmpty);
    });
  });
}
