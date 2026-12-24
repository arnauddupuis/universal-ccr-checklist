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

import 'package:material_ui/material_ui.dart';

import '../../ui/cells/cell_form_screen.dart';
import '../../ui/cells/cell_screen.dart';
import '../../ui/cells/change_cell_screen.dart';
import '../../ui/cells/remove_cell_screen.dart';
import '../../ui/units/archived_units_screen.dart';
import '../../ui/units/new_unit_screen.dart';
import '../../ui/units/unit_edit_screen.dart';
import '../../ui/units/unit_screen.dart';
import '../app_screen.dart';
import '../route_arguments.dart';

/// The routes of the units and the cells: task I owns this file.
///
/// The screens open each other with the helpers below, never with a name
/// written in a screen. A screen opened with a number reads its row again on
/// each change and keeps no number across a deletion (decision D48 (d)).
abstract final class UnitsRoutes {
  /// The creation of a unit (no arguments).
  static const String newUnit = '/units/new';

  /// The screen of a unit ([UnitRoute]).
  static const String unit = '/unit';

  /// The correction of a unit ([UnitRoute]).
  static const String unitEdit = '/unit/edit';

  /// The archived units (no arguments), reached from the settings (decision
  /// D44 (j)).
  static const String archivedUnits = '/units/archived';

  /// The screen of a cell ([CellRoute]).
  static const String cell = '/cell';

  /// A new cell at a position of a unit ([PositionRoute]).
  static const String newCell = '/cell/new';

  /// The correction of a cell ([CellRoute]): the same form as a new cell
  /// (decision D44 (ad)).
  static const String cellEdit = '/cell/edit';

  /// The removal of a cell with no cell in its place, or the correction of
  /// its removal date when it is removed ([CellRoute]).
  static const String removeCell = '/cell/remove';

  /// The change of the cell at a position of a unit ([PositionRoute]).
  static const String changeCell = '/cell/change';

  /// The screens of these routes, by name.
  static final Map<String, AppScreen<Object?>> screens = {
    newUnit: AppScreen<Null>((context, _) => const NewUnitScreen()),
    unit: AppScreen<UnitRoute>(
      (context, route) => UnitScreen(unitId: route.unitId),
    ),
    unitEdit: AppScreen<UnitRoute>(
      (context, route) => UnitEditScreen(unitId: route.unitId),
    ),
    archivedUnits: AppScreen<Null>((context, _) => const ArchivedUnitsScreen()),
    cell: AppScreen<CellRoute>(
      (context, route) => CellScreen(cellId: route.cellId),
    ),
    newCell: AppScreen<PositionRoute>(
      (context, route) => CellFormScreen.newCell(
        unitId: route.unitId,
        position: route.position,
      ),
    ),
    cellEdit: AppScreen<CellRoute>(
      (context, route) => CellFormScreen.correct(cellId: route.cellId),
    ),
    removeCell: AppScreen<CellRoute>(
      (context, route) => RemoveCellScreen(cellId: route.cellId),
    ),
    changeCell: AppScreen<PositionRoute>(
      (context, route) =>
          ChangeCellScreen(unitId: route.unitId, position: route.position),
    ),
  };

  /// Puts the screen of the unit [unitId] in the place of the screen of
  /// [navigator] (once the unit is created): back then leaves both.
  static Future<void> replaceWithUnit(NavigatorState navigator, int unitId) =>
      navigator.pushReplacementNamed<void, void>(
        unit,
        arguments: UnitRoute(unitId),
      );

  /// Opens the correction of the unit [unitId].
  static Future<void> openUnitEdit(BuildContext context, int unitId) =>
      Navigator.of(context)
          .pushNamed<void>(unitEdit, arguments: UnitRoute(unitId));

  /// Opens the archived units (for the settings: decision D44 (j)).
  static Future<void> openArchivedUnits(BuildContext context) =>
      Navigator.of(context).pushNamed<void>(archivedUnits);

  /// Opens the screen of the cell [cellId].
  static Future<void> openCell(BuildContext context, int cellId) =>
      Navigator.of(context).pushNamed<void>(cell, arguments: CellRoute(cellId));

  /// Opens the form of a new cell at [position] of the unit [unitId].
  static Future<void> openNewCell(
    BuildContext context,
    int unitId,
    int position,
  ) =>
      Navigator.of(context)
          .pushNamed<void>(newCell, arguments: PositionRoute(unitId, position));

  /// Opens the change of the cell at [position] of the unit [unitId].
  static Future<void> openChangeCell(
    BuildContext context,
    int unitId,
    int position,
  ) => Navigator.of(context)
      .pushNamed<void>(changeCell, arguments: PositionRoute(unitId, position));

  /// Opens the correction of the cell [cellId].
  static Future<void> openCellEdit(BuildContext context, int cellId) =>
      Navigator.of(context)
          .pushNamed<void>(cellEdit, arguments: CellRoute(cellId));

  /// Opens the removal of the cell [cellId], or the correction of its
  /// removal date when it is removed.
  static Future<void> openRemoveCell(BuildContext context, int cellId) =>
      Navigator.of(context)
          .pushNamed<void>(removeCell, arguments: CellRoute(cellId));
}
