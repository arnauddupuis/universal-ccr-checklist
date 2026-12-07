// The cases of the units and of the cells (task I)
// (test/ui/screen_cases/screen_case.dart says what a case is). The data is
// INVENTED (test/support/units_fixtures.dart, home_fixtures.dart).
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show BuildContext, Key, ValueKey;
import 'package:universal_ccr_checklist/data/repositories/units_repository.dart';
import 'package:universal_ccr_checklist/navigation/app_navigation.dart';
import 'package:universal_ccr_checklist/navigation/routes/units_routes.dart';
import 'package:universal_ccr_checklist/ui/cells/cell_screen.dart';
import 'package:universal_ccr_checklist/ui/cells/change_cell_screen.dart';
import 'package:universal_ccr_checklist/ui/cells/new_cell_screen.dart';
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
  ScreenCase(
    name: 'a cell (the stub of the second part of task I)',
    screen: CellScreen,
    data: fixtureUnitsData,
    open: _from((c) => UnitsRoutes.openCell(c, 71)),
  ),
  ScreenCase(
    name: 'a new cell (the stub of the second part of task I)',
    screen: NewCellScreen,
    data: fixtureUnitsData,
    open: _from((c) => UnitsRoutes.openNewCell(c, 7, 3)),
  ),
  ScreenCase(
    name: 'the change of a cell (the stub of the second part of task I)',
    screen: ChangeCellScreen,
    data: fixtureUnitsData,
    open: _from((c) => UnitsRoutes.openChangeCell(c, 7, 1)),
  ),
];
