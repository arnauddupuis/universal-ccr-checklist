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

// The cases of Arnaud's answers R9, R10 and R11 (b) (decision D117 (b), T2)
// (test/ui/screen_cases/screen_case.dart says what a case is): the warning
// of a solid state sensor on a model that does not support them, the
// critical warning of a unit with none of its cells entered, and a level
// set aside because the levels of its reading would be out of order (the
// refusal in the dialog: test/ui/levels/levels_out_of_order_test.dart; a
// dialog over a screen is not a case, the guidelines read the screen dimmed
// under it). The data is INVENTED (test/support/, test/ui/levels/).
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show BuildContext, ValueKey;
import 'package:universal_ccr_checklist/data/repositories/level_editor.dart';
import 'package:universal_ccr_checklist/data/repositories/units_repository.dart';
import 'package:universal_ccr_checklist/navigation/app_navigation.dart';
import 'package:universal_ccr_checklist/navigation/routes/settings_routes.dart';
import 'package:universal_ccr_checklist/navigation/routes/units_routes.dart';
import 'package:universal_ccr_checklist/ui/cells/cell_form_screen.dart';
import 'package:universal_ccr_checklist/ui/cells/cell_screen.dart';
import 'package:universal_ccr_checklist/ui/cells/change_cell_screen.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';
import 'package:universal_ccr_checklist/ui/levels/levels_screen.dart';
import 'package:universal_ccr_checklist/ui/units/unit_screen.dart';

import '../../support/app_fixtures.dart';
import '../../support/home_fixtures.dart' show fixtureBothDates, fixtureNothing;
import '../../support/units_fixtures.dart';
import '../levels/level_fixtures.dart';
import 'screen_case.dart';

/// Opens [open] from the home screen and waits until it is drawn.
Future<void> Function(WidgetTester) _from(
  Future<void> Function(BuildContext context) open,
) => (tester) async {
  unawaited(open(tester.element(find.byType(HomeScreen))));
  await tester.pumpAndSettle();
};

/// TEST FIXTURE: the unit 6, with a long name, of 3 cells: a solid state
/// sensor at position 1 when [solid], and nothing else.
UnitDetail _unit6({required bool solid}) => fixtureUnitDetail(
  fixtureUnitWith(
    id: 6,
    name:
        'Fixture unit six with a long invented name that does not fit on one '
        'line of a small phone',
  ),
  positions: [
    PositionToday(1, [
      if (solid)
        CellToday(
          fixtureSolidCell(
            id: 61,
            unitId: 6,
            position: 1,
            installationDate: CalendarDate(2025, 6, 1),
          ),
          fixtureNothing(),
          fixtureBothDates(),
        ),
    ]),
    PositionToday(2, const []),
    PositionToday(3, const []),
  ],
);

/// Units of the fake that give the units 6 [details] on the home screen and
/// on their screens, the cell 61 and the invented cell types.
RecordingUnits _units(UnitDetail detail) => fixtureCellUnits(
  units: [detail],
  cells: [
    for (final p in detail.today.positions)
      for (final c in p.cells)
        fixtureCellDetail(c.cell, unit: detail.today.unit),
  ],
)..home = HomeUnits([detail.today], defaultUnitId: detail.today.unit.id);

/// TEST FIXTURE: the levels of every state, and a level whose edit is set
/// aside because the levels of its reading would be out of order.
FixedApplicationData _levelsOutOfOrder() {
  final data = fixtureLevelsData();
  data.levelEditor_.all = [
    ...fixtureLevels(),
    EditableLevel(
      stored: CellTypeLevel(
        id: 10,
        levelKey: 'fixture.LV10',
        scope: LevelScope.type,
        cellTypeId: 1,
        quantity: 'millivoltsInAir',
        limit: fixtureBound(WarningLevel.warning, LimitSide.low, '7.75', 'mV'),
        edited: true,
      ),
      shipped: ShippedLevelRow(
        levelKey: 'fixture.LV10',
        scope: LevelScope.type,
        cellTypeKey: fixtureTypeA,
        quantity: 'millivoltsInAir',
        limit: fixtureBound(WarningLevel.warning, LimitSide.low, '8.75', 'mV'),
      ),
      edit: LevelEdit.setAside,
      outOfOrder: true,
    ),
  ];
  return data;
}

/// The cases of the answers R9, R10 and R11 (b).
final List<ScreenCase> cellsAnswersCases = [
  ScreenCase(
    name: 'home, a unit with none of its cells entered (R10)',
    screen: HomeScreen,
    data: () => fixtureUnitsData(units: _units(_unit6(solid: false))),
  ),
  ScreenCase(
    name: 'a unit with none of its cells entered (R10)',
    screen: UnitScreen,
    data: () => fixtureUnitsData(units: _units(_unit6(solid: false))),
    open: _from((c) => AppNavigation.openUnit(c, 6)),
  ),
  ScreenCase(
    name:
        'home, a solid state sensor on a model that does not support them '
        '(R9)',
    screen: HomeScreen,
    data: () => fixtureUnitsData(units: _units(_unit6(solid: true))),
  ),
  ScreenCase(
    name:
        'a unit, a solid state sensor on a model that does not support '
        'them (R9)',
    screen: UnitScreen,
    data: () => fixtureUnitsData(units: _units(_unit6(solid: true))),
    open: _from((c) => AppNavigation.openUnit(c, 6)),
  ),
  ScreenCase(
    name:
        'a cell, a solid state sensor on a model that does not support '
        'them (R9)',
    screen: CellScreen,
    data: () => fixtureUnitsData(units: _units(_unit6(solid: true))),
    open: _from((c) => UnitsRoutes.openCell(c, 61)),
  ),
  ScreenCase(
    name: 'a new cell, a solid state sensor chosen (R9)',
    screen: CellFormScreen,
    data: () => fixtureUnitsData(units: _units(_unit6(solid: false))),
    open: (tester) async {
      await _from((c) => UnitsRoutes.openNewCell(c, 6, 2))(tester);
      await tapScrolled(
        tester,
        find.byKey(const ValueKey('type:fixture.CT-solid')),
      );
    },
  ),
  ScreenCase(
    name: 'the change of a cell, a solid state sensor in place (R9)',
    screen: ChangeCellScreen,
    data: () => fixtureUnitsData(units: _units(_unit6(solid: true))),
    open: _from((c) => UnitsRoutes.openChangeCell(c, 6, 1)),
  ),
  ScreenCase(
    name: 'levels, an edit set aside out of order (R11 (b))',
    screen: LevelsScreen,
    data: _levelsOutOfOrder,
    open: (tester) async {
      unawaited(
        SettingsRoutes.openLevels(
          tester.element(find.byType(HomeScreen)),
          levelId: 10,
        ),
      );
      await tester.pumpAndSettle();
    },
  ),
];
