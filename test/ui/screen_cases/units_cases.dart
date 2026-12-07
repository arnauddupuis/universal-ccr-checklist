// The cases of the units and of the cells (task I)
// (test/ui/screen_cases/screen_case.dart says what a case is). The data is
// INVENTED (test/support/units_fixtures.dart, home_fixtures.dart).
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart'
    show BuildContext, Key, TextField, ValueKey;
import 'package:universal_ccr_checklist/data/repositories/units_repository.dart';
import 'package:universal_ccr_checklist/navigation/app_navigation.dart';
import 'package:universal_ccr_checklist/navigation/routes/units_routes.dart';
import 'package:universal_ccr_checklist/ui/cells/cell_form_screen.dart';
import 'package:universal_ccr_checklist/ui/cells/cell_screen.dart';
import 'package:universal_ccr_checklist/ui/cells/change_cell_screen.dart';
import 'package:universal_ccr_checklist/ui/cells/remove_cell_screen.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';
import 'package:universal_ccr_checklist/ui/units/archived_units_screen.dart';
import 'package:universal_ccr_checklist/ui/units/new_unit_screen.dart';
import 'package:universal_ccr_checklist/ui/units/unit_edit_screen.dart';
import 'package:universal_ccr_checklist/ui/units/unit_screen.dart';

import '../../support/app_fixtures.dart';
import '../../support/units_fixtures.dart';
import 'screen_case.dart';

/// Opens [open] from the home screen and waits until it is drawn.
Future<void> Function(WidgetTester) _from(
  Future<void> Function(BuildContext context) open,
) => (tester) async {
  unawaited(open(tester.element(find.byType(HomeScreen))));
  await tester.pumpAndSettle();
};

/// Units of the fake that give [details], by number.
RecordingUnits _units(List<UnitDetail> details) =>
    RecordingUnits()..units = {for (final d in details) d.today.unit.id: d};

/// The screens of task I, in the states worth trying.
final List<ScreenCase> unitsCases = [
  ScreenCase(
    name: 'creation of a unit, every kind of model',
    screen: NewUnitScreen,
    data: fixtureUnitsData,
    open: _from(AppNavigation.openNewUnit),
  ),
  ScreenCase(
    name:
        'creation of a unit, a model of 3 or 4 cells chosen, and what is '
        'missing said',
    screen: NewUnitScreen,
    data: fixtureUnitsData,
    open: (tester) async {
      await _from(AppNavigation.openNewUnit)(tester);
      await tapScrolled(
        tester,
        find.byKey(const ValueKey('newUnitModel:fixture-three-or-four')),
      );
      await tapScrolled(tester, find.byKey(const Key('createUnit')));
    },
  ),
  ScreenCase(
    name: 'creation of a unit, a refusal said under the button',
    screen: NewUnitScreen,
    data: () {
      final units = RecordingUnits()
        ..writeFailure = const DiverRefusedException(
          DiverRefusal.textNotStorable,
        );
      return fixtureUnitsData(units: units);
    },
    open: (tester) async {
      await _from(AppNavigation.openNewUnit)(tester);
      await tapScrolled(
        tester,
        find.byKey(const ValueKey('newUnitModel:fixture-three')),
      );
      await typeScrolled(tester, find.byKey(const Key('unitName')), 'Fixture');
      await tapScrolled(tester, find.byKey(const Key('createUnit')));
    },
  ),
  ScreenCase(
    name: 'creation of a unit, no model',
    screen: NewUnitScreen,
    data: () => fixtureUnitsData(models: const []),
    open: _from(AppNavigation.openNewUnit),
  ),
  ScreenCase(
    name: 'creation of a unit, models that cannot be read',
    screen: NewUnitScreen,
    data: () => FixedApplicationData(
      catalogue: FailingCatalogue(),
      units: RecordingUnits(),
    ),
    open: _from(AppNavigation.openNewUnit),
  ),
  ScreenCase(
    name: 'a unit with every part its screen can show',
    screen: UnitScreen,
    data: () => fixtureUnitsData(units: _units([fixtureFullUnitDetail()])),
    open: _from((c) => AppNavigation.openUnit(c, 7)),
  ),
  ScreenCase(
    name: 'an archived unit, which can be deleted',
    screen: UnitScreen,
    data: () => fixtureUnitsData(units: _units([fixtureArchivedUnitDetail()])),
    open: _from((c) => AppNavigation.openUnit(c, 8)),
  ),
  ScreenCase(
    name: 'a unit, its deletion refused',
    screen: UnitScreen,
    data: () {
      final units = _units(
        [fixtureArchivedUnitDetail()],
      )..writeFailure = const DiverRefusedException(DiverRefusal.runInProgress);
      return fixtureUnitsData(units: units);
    },
    open: (tester) async {
      await _from((c) => AppNavigation.openUnit(c, 8))(tester);
      await tapScrolled(tester, find.byKey(const Key('deleteUnit')));
      await tapScrolled(tester, find.byKey(const Key('confirmDeleteUnit')));
    },
  ),
  ScreenCase(
    name: 'a unit that no longer exists',
    screen: UnitScreen,
    data: fixtureUnitsData,
    open: _from((c) => AppNavigation.openUnit(c, 404)),
  ),
  ScreenCase(
    name: 'a unit that cannot be read',
    screen: UnitScreen,
    data: () {
      final data = fixtureUnitsData();
      data.units_.readFailure = StateError('fixture: invented');
      return data;
    },
    open: _from((c) => AppNavigation.openUnit(c, 7)),
  ),
  ScreenCase(
    name: 'correction of a unit, its numbers of cells and its options',
    screen: UnitEditScreen,
    data: () => fixtureUnitsData(units: _units([fixtureFullUnitDetail()])),
    open: _from((c) => UnitsRoutes.openUnitEdit(c, 7)),
  ),
  ScreenCase(
    name: 'correction of an archived unit, a refusal said',
    screen: UnitEditScreen,
    data: () {
      final units = _units([fixtureArchivedUnitDetail()])
        ..writeFailure = const DiverRefusedException(
          DiverRefusal.cellBeyondCount,
        );
      return fixtureUnitsData(units: units);
    },
    open: (tester) async {
      await _from((c) => UnitsRoutes.openUnitEdit(c, 8))(tester);
      await typeScrolled(tester, find.byKey(const Key('unitName')), 'Fixture');
      await tapScrolled(tester, find.byKey(const Key('saveUnit')));
    },
  ),
  ScreenCase(
    name: 'archived units, two',
    screen: ArchivedUnitsScreen,
    data: () {
      final units = RecordingUnits()
        ..archived = [
          fixtureArchivedUnitDetail().today.unit,
          fixtureFullUnitDetail().today.unit,
        ];
      return fixtureUnitsData(units: units);
    },
    open: _from(UnitsRoutes.openArchivedUnits),
  ),
  ScreenCase(
    name: 'archived units, none',
    screen: ArchivedUnitsScreen,
    data: fixtureUnitsData,
    open: _from(UnitsRoutes.openArchivedUnits),
  ),
  ...cellsCases,
];

/// Data whose units hold [units] and [cells], with the invented cell types;
/// every write refused for [refusal] when it is given.
FixedApplicationData _cells({
  List<UnitDetail> units = const [],
  List<CellDetail> cells = const [],
  DiverRefusal? refusal,
}) {
  final fake = fixtureCellUnits(units: units, cells: cells);
  if (refusal != null) fake.writeFailure = DiverRefusedException(refusal);
  return fixtureUnitsData(units: fake);
}

/// The archived unit 8, and its cell 81.
CellDetail _archivedCell() {
  final unit = fixtureArchivedUnitDetail();
  return fixtureCellDetail(
    unit.today.positions.first.cells.single.cell,
    unit: unit.today.unit,
  );
}

/// The screens of the cells (the second part of task I).
final List<ScreenCase> cellsCases = [
  ScreenCase(
    name: 'a cell with every part its screen can show',
    screen: CellScreen,
    data: () => _cells(cells: [fixtureFullCellDetail()]),
    open: _from((c) => UnitsRoutes.openCell(c, 71)),
  ),
  ScreenCase(
    name: 'a removed cell, its deletion refused',
    screen: CellScreen,
    data: () => _cells(
      cells: [fixtureRemovedCellDetail()],
      refusal: DiverRefusal.valuesPointToCell,
    ),
    open: (tester) async {
      await _from((c) => UnitsRoutes.openCell(c, 77))(tester);
      await tapScrolled(tester, find.byKey(const Key('deleteCell')));
      await tapScrolled(tester, find.byKey(const Key('confirmDeleteCell')));
    },
  ),
  ScreenCase(
    name: 'a cell of an archived unit',
    screen: CellScreen,
    data: () => _cells(cells: [_archivedCell()]),
    open: _from((c) => UnitsRoutes.openCell(c, 81)),
  ),
  ScreenCase(
    name: 'a cell whose age and dates cannot be read',
    screen: CellScreen,
    data: () => _cells(
      cells: [
        fixtureCellDetail(
          fixtureCellWith(id: 72, unitId: 7, position: 2, typeShipped: false),
          age: const CellAgeNotJudged(),
          dates: const CellDatesNotRead(),
        ),
      ],
    ),
    open: _from((c) => UnitsRoutes.openCell(c, 72)),
  ),
  ScreenCase(
    name: 'a cell that no longer exists',
    screen: CellScreen,
    data: _cells,
    open: _from((c) => UnitsRoutes.openCell(c, 404)),
  ),
  ScreenCase(
    name: 'a new cell, its form',
    screen: CellFormScreen,
    data: () => _cells(units: [fixtureFullUnitDetail()]),
    open: _from((c) => UnitsRoutes.openNewCell(c, 7, 3)),
  ),
  ScreenCase(
    name: 'a new cell, what is missing said',
    screen: CellFormScreen,
    data: () => _cells(units: [fixtureFullUnitDetail()]),
    open: (tester) async {
      await _from((c) => UnitsRoutes.openNewCell(c, 7, 3))(tester);
      await typeScrolled(
        tester,
        find.descendant(
          of: find.byKey(const Key('cellMade')),
          matching: find.byType(TextField),
        ),
        '2026-09',
      );
      await typeScrolled(
        tester,
        find.descendant(
          of: find.byKey(const Key('cellInstalled')),
          matching: find.byType(TextField),
        ),
        '2026-08-01',
      );
      await tapScrolled(tester, find.byKey(const Key('saveCell')));
    },
  ),
  // A refused date in each kind of date field: its message is never cut at
  // the largest text (decision D56 (b)). TEST FIXTURES: the typed texts,
  // the longest messages of each field (a part of the date, the form).
  ScreenCase(
    name: 'a new cell, a refused installation date said under its field',
    screen: CellFormScreen,
    data: () => _cells(units: [fixtureFullUnitDetail()]),
    open: (tester) async {
      await _from((c) => UnitsRoutes.openNewCell(c, 7, 3))(tester);
      await typeScrolled(
        tester,
        find.descendant(
          of: find.byKey(const Key('cellInstalled')),
          matching: find.byType(TextField),
        ),
        '2026-04-31',
      );
      await tapScrolled(tester, find.byKey(const Key('saveCell')));
    },
  ),
  ScreenCase(
    name: 'a new cell, a refused manufacture date said under its field',
    screen: CellFormScreen,
    data: () => _cells(units: [fixtureFullUnitDetail()]),
    open: (tester) async {
      await _from((c) => UnitsRoutes.openNewCell(c, 7, 3))(tester);
      await typeScrolled(
        tester,
        find.descendant(
          of: find.byKey(const Key('cellMade')),
          matching: find.byType(TextField),
        ),
        '2026-1',
      );
      await tapScrolled(tester, find.byKey(const Key('saveCell')));
    },
  ),
  ScreenCase(
    name: 'a new cell, a refusal said under the button',
    screen: CellFormScreen,
    data: () => _cells(
      units: [fixtureFullUnitDetail()],
      refusal: DiverRefusal.secondInstalledCell,
    ),
    open: (tester) async {
      await _from((c) => UnitsRoutes.openNewCell(c, 7, 3))(tester);
      await tapScrolled(tester, find.byKey(const ValueKey('type:fixture.CT')));
      await tapScrolled(tester, find.byKey(const Key('saveCell')));
    },
  ),
  ScreenCase(
    name: 'a new cell on an archived unit',
    screen: CellFormScreen,
    data: () => _cells(units: [fixtureArchivedUnitDetail()]),
    open: _from((c) => UnitsRoutes.openNewCell(c, 8, 2)),
  ),
  ScreenCase(
    name: 'the correction of a cell of a type no longer offered',
    screen: CellFormScreen,
    data: () => _cells(
      cells: [
        fixtureCellDetail(
          fixtureCellWith(
            id: 78,
            unitId: 7,
            position: 5,
            typeShipped: false,
            manufactureDate: ManufactureDate.month(2019, 8),
            installationDate: CalendarDate(2020, 1, 1),
          ),
          unit: fixtureFullUnitDetail().today.unit,
        ),
      ],
    )..units_.cellTypes = [fixtureCellTypes()[1]],
    open: _from((c) => UnitsRoutes.openCellEdit(c, 78)),
  ),
  ScreenCase(
    name: 'the correction of a cell of an archived unit',
    screen: CellFormScreen,
    data: () => _cells(cells: [_archivedCell()]),
    open: _from((c) => UnitsRoutes.openCellEdit(c, 81)),
  ),
  ScreenCase(
    name: 'the change of a cell',
    screen: ChangeCellScreen,
    data: () => _cells(units: [fixtureFullUnitDetail()]),
    open: _from((c) => UnitsRoutes.openChangeCell(c, 7, 4)),
  ),
  ScreenCase(
    name: 'the change of a cell, a refusal said',
    screen: ChangeCellScreen,
    data: () => _cells(
      units: [fixtureFullUnitDetail()],
      refusal: DiverRefusal.runInProgress,
    ),
    open: (tester) async {
      await _from((c) => UnitsRoutes.openChangeCell(c, 7, 1))(tester);
      await tapScrolled(tester, find.byKey(const Key('confirmChangeCell')));
    },
  ),
  ScreenCase(
    name: 'the change of a cell at a position with no cell',
    screen: ChangeCellScreen,
    data: () => _cells(units: [fixtureFullUnitDetail()]),
    open: _from((c) => UnitsRoutes.openChangeCell(c, 7, 3)),
  ),
  ScreenCase(
    name: 'the removal of a cell',
    screen: RemoveCellScreen,
    data: () => _cells(cells: [fixtureFullCellDetail()]),
    open: _from((c) => UnitsRoutes.openRemoveCell(c, 71)),
  ),
  ScreenCase(
    name: 'the correction of a removal date, a refusal said',
    screen: RemoveCellScreen,
    data: () => _cells(
      cells: [fixtureRemovedCellDetail()],
      refusal: DiverRefusal.cellsOverlap,
    ),
    open: (tester) async {
      await _from((c) => UnitsRoutes.openRemoveCell(c, 77))(tester);
      await tapScrolled(tester, find.byKey(const Key('saveRemoval')));
    },
  ),
  ScreenCase(
    name: 'the removal of a cell of an archived unit',
    screen: RemoveCellScreen,
    data: () => _cells(cells: [_archivedCell()]),
    open: _from((c) => UnitsRoutes.openRemoveCell(c, 81)),
  ),
];
