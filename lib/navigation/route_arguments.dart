import 'package:flutter/foundation.dart';

/// The arguments of the routes that take some: small values, compared by
/// what they hold. A route given arguments of another type, or none when it
/// needs some, is not built (`AppNavigation.onGenerateRoute` gives null).
///
/// A screen opened with a number reads its row again on each change of the
/// database and keeps no number across a deletion (decision D48 (d)): the
/// number of a deleted unit or cell can be given again to a new one.
@immutable
final class UnitRoute {
  /// The screen of the unit [unitId].
  const UnitRoute(this.unitId);

  /// The unit.
  final int unitId;

  @override
  bool operator ==(Object other) =>
      other is UnitRoute && other.unitId == unitId;

  @override
  int get hashCode => unitId.hashCode;

  @override
  String toString() => 'UnitRoute($unitId)';
}

/// The arguments of a screen about one cell.
@immutable
final class CellRoute {
  /// The screen of the cell [cellId].
  const CellRoute(this.cellId);

  /// The cell.
  final int cellId;

  @override
  bool operator ==(Object other) =>
      other is CellRoute && other.cellId == cellId;

  @override
  int get hashCode => cellId.hashCode;

  @override
  String toString() => 'CellRoute($cellId)';
}

/// The arguments of a screen about one position of a unit: a new cell
/// there, or the change of the cell there.
@immutable
final class PositionRoute {
  /// The position [position] of the unit [unitId].
  const PositionRoute(this.unitId, this.position);

  /// The unit.
  final int unitId;

  /// The position, from 1.
  final int position;

  @override
  bool operator ==(Object other) =>
      other is PositionRoute &&
      other.unitId == unitId &&
      other.position == position;

  @override
  int get hashCode => Object.hash(unitId, position);

  @override
  String toString() => 'PositionRoute($unitId, $position)';
}

/// The arguments of the editor of the levels: the level to show first, or
/// none.
@immutable
final class LevelsRoute {
  /// The editor, open at [levelId] when it is given.
  const LevelsRoute({this.levelId});

  /// The level to show first, or null.
  final int? levelId;

  @override
  bool operator ==(Object other) =>
      other is LevelsRoute && other.levelId == levelId;

  @override
  int get hashCode => levelId.hashCode;

  @override
  String toString() => 'LevelsRoute($levelId)';
}
