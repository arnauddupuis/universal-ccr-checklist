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

/// The arguments of the screen of a run: the run, and the row to bring into
/// view when it opens (a blocker of the final confirmation, a step to go
/// back to), or none: the screen then opens where the run was left.
@immutable
final class RunRoute {
  /// The screen of the run [runId], at the row [focusStepKey] when given.
  const RunRoute(this.runId, {this.focusStepKey});

  /// The run.
  final int runId;

  /// The key of a row of the run's frozen list, or null.
  final String? focusStepKey;

  @override
  bool operator ==(Object other) =>
      other is RunRoute &&
      other.runId == runId &&
      other.focusStepKey == focusStepKey;

  @override
  int get hashCode => Object.hash(runId, focusStepKey);

  @override
  String toString() => 'RunRoute($runId, $focusStepKey)';
}

/// The arguments of the record of a past run: the read-only representation
/// of a completed or aborted checklist (REQUIREMENTS.md, "Checklists": "List
/// past checklists: each element of the list is clickable and shows a
/// read-only representation of the checklist").
@immutable
final class RunRecordRoute {
  /// The record of the run [runId].
  const RunRecordRoute(this.runId);

  /// The run.
  final int runId;

  @override
  bool operator ==(Object other) =>
      other is RunRecordRoute && other.runId == runId;

  @override
  int get hashCode => runId.hashCode;

  @override
  String toString() => 'RunRecordRoute($runId)';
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

/// The arguments of the "About" tab of one shipped list (REQUIREMENTS.md,
/// line 223): the list of the stored definition [definitionId].
@immutable
final class AboutRoute {
  /// The "About" tab of the list of the stored definition [definitionId].
  const AboutRoute(this.definitionId);

  /// The stored definition of the list.
  final int definitionId;

  @override
  bool operator ==(Object other) =>
      other is AboutRoute && other.definitionId == definitionId;

  @override
  int get hashCode => definitionId.hashCode;

  @override
  String toString() => 'AboutRoute($definitionId)';
}

/// The arguments of the screen of a reminder list (REQUIREMENTS.md, line
/// 100: "it can be shown at any time from the unit"): the list of the stored
/// definition [definitionId], as the unit [unitId] sees it (the rows that
/// apply to its hardware).
@immutable
final class ReminderListRoute {
  /// The reminder list of the stored definition [definitionId] for the unit
  /// [unitId].
  const ReminderListRoute(this.definitionId, this.unitId);

  /// The stored definition of the list.
  final int definitionId;

  /// The unit it is shown for.
  final int unitId;

  @override
  bool operator ==(Object other) =>
      other is ReminderListRoute &&
      other.definitionId == definitionId &&
      other.unitId == unitId;

  @override
  int get hashCode => Object.hash(definitionId, unitId);

  @override
  String toString() => 'ReminderListRoute($definitionId, $unitId)';
}
