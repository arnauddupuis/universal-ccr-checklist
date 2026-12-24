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

import 'dart:async';

import '../../core/numbers/exact_decimal.dart';
import '../../data/repositories/level_editor.dart';
import '../../data/repositories/units_repository.dart'
    show CalendarDate, CellTypeChoice;
import '../../startup/application_data.dart';
import '../common/reading_view_model.dart';
import '../common/write_outcome.dart';

/// What a group of the editor gathers: the levels of one cell type, of
/// every cell type, of a cell type that the sheet left undecided, or (a
/// guard) the levels that the application no longer ships.
enum LevelGroupKind {
  /// The levels of one cell type.
  cellType,

  /// The levels of every cell type (the linearity).
  all,

  /// The levels whose cell type the sheet left undecided.
  typeNotDecided,

  /// Levels that the application no longer ships.
  notShipped,
}

/// One level of the editor, with the limits of its part when it is the
/// limit of a part (the linearity).
final class LevelRowData {
  /// The row of [level].
  const LevelRowData({required this.level, this.partLimits});

  /// The level as the editor gives it.
  final EditableLevel level;

  /// The limits of its part, as the shipped file decides them, when the
  /// level is the limit of a part; null otherwise.
  final List<PartLimitToday>? partLimits;

  /// Its number in the database.
  int get id => level.stored.id!;
}

/// The levels of one group, in the order of the shipped file.
final class LevelGroup {
  /// The group of [kind]; [cellTypeKey] and [cellType] for a cell type.
  const LevelGroup({
    required this.kind,
    required this.levels,
    this.cellTypeKey,
    this.cellType,
  });

  /// What it gathers.
  final LevelGroupKind kind;

  /// The identifier of its cell type in the file, for [LevelGroupKind.cellType].
  final String? cellTypeKey;

  /// Its cell type as the units offer it (its name), or null when it is not
  /// among them.
  final CellTypeChoice? cellType;

  /// Its levels.
  final List<LevelRowData> levels;
}

/// What the editor of the levels shows: the groups, in the order of the
/// shipped file (decision D44 (s)).
final class LevelsView {
  /// The view of [groups].
  const LevelsView(this.groups);

  /// The groups.
  final List<LevelGroup> groups;

  /// Whether no level is shipped (a guard: the shipped files ship some).
  bool get isEmpty => groups.isEmpty;
}

/// The view model of the editor of the levels of the cell types: a list.
///
/// It reads the levels through the editor (`DiverData.levelEditor()`, never
/// the layer: decisions D42 (d), D45 (d)), in the order of the shipped file,
/// grouped by the SHIPPED place of each level (an edit set aside at an old
/// place shows under the place that applies), with the names of the cell
/// types that the units offer. It reads again on each change of the levels
/// (the editor's own change signal) and when the day changes.
class LevelsViewModel extends ReadingViewModel<LevelsView> {
  /// The editor of [diver], on [day]; a failed read is logged to `log`.
  LevelsViewModel({
    required this.diver,
    required super.day,
    required super.log,
  });

  /// The diver's data.
  final DiverData diver;

  @override
  String get readFailure => 'The levels of the cell types could not be read';

  @override
  Future<Stream<DataChange>> changes() async =>
      (await diver.levelEditor()).changes();

  @override
  bool concerns(DataChange change) => change.areas.contains(DataArea.levels);

  @override
  Future<LevelsView> read(CalendarDate today) async {
    final editor = await diver.levelEditor();
    final levels = await editor.levels();
    final types = await (await diver.units()).cellTypesOffered();
    final groups = <(LevelGroupKind, String?), List<LevelRowData>>{};
    for (final level in levels) {
      final shipped = level.shipped;
      final key = switch (shipped) {
        ShippedLevelRow(scope: LevelScope.type, :final cellTypeKey) => (
          LevelGroupKind.cellType,
          cellTypeKey,
        ),
        ShippedLevelRow(scope: LevelScope.all) => (LevelGroupKind.all, null),
        ShippedLevelRow(scope: LevelScope.undecided) => (
          LevelGroupKind.typeNotDecided,
          null,
        ),
        null => (LevelGroupKind.notShipped, null),
      };
      final partLimits = shipped?.limit is PartLevel
          ? await editor.partLimitsOf(level.stored.id!)
          : null;
      (groups[key] ??= []).add(
        LevelRowData(level: level, partLimits: partLimits),
      );
    }
    return LevelsView([
      for (final MapEntry(key: (kind, typeKey), value: rows) in groups.entries)
        LevelGroup(
          kind: kind,
          cellTypeKey: typeKey,
          cellType: types.where((t) => t.typeKey == typeKey).firstOrNull,
          levels: List.unmodifiable(rows),
        ),
    ]);
  }

  /// Puts the level [levelId] back to its shipped value. The change signal
  /// brings the read that shows it.
  Future<WriteOutcome<void>> backToShipped(int levelId) => runWrite(
    () async => (await diver.levelEditor()).backToShipped(levelId),
    log: log,
    failure: 'A level could not be put back to its shipped value',
  );
}

/// What a read of one level gave: the level, or the fact that it is gone.
sealed class LevelReading {
  const LevelReading();
}

/// The level, as the editor gives it now.
final class LevelFound extends LevelReading {
  /// Found, as [level].
  const LevelFound(this.level);

  /// The level.
  final EditableLevel level;
}

/// The level is gone: deleted meanwhile (decision D45 (f)).
final class LevelGone extends LevelReading {
  /// Gone.
  const LevelGone();
}

/// The view model of the dialog that changes the number of ONE level: it
/// reads that level again on each change of the levels, and stops for good
/// once the level is gone, also when a new level later takes its number
/// (decisions D48 (d), D53 (h)).
class LevelViewModel extends RowReadingViewModel<LevelReading> {
  /// The level [levelId] of [diver], on [day]; a failed read is logged to
  /// `log`.
  LevelViewModel({
    required this.diver,
    required this.levelId,
    required super.day,
    required super.log,
  });

  /// The diver's data.
  final DiverData diver;

  /// The level.
  final int levelId;

  @override
  String get readFailure => 'A level of the cell types could not be read';

  @override
  Future<Stream<DataChange>> changes() async =>
      (await diver.levelEditor()).changes();

  @override
  bool concerns(DataChange change) => change.areas.contains(DataArea.levels);

  @override
  Future<LevelReading> read(CalendarDate today) async {
    try {
      return LevelFound(await (await diver.levelEditor()).level(levelId));
    } on DiverRowGoneException catch (gone) {
      if (gone.kind == DiverRowKind.level && gone.id == levelId) {
        return const LevelGone();
      }
      rethrow;
    }
  }

  @override
  bool isGone(LevelReading data) => data is LevelGone;

  /// Gives the level the diver's [number]. A number equal to the shipped one,
  /// as a value ("12" and "12.0" alike), puts the level back to its shipped
  /// value, so that no "changed" mark is left (decision D44 (n)). The editor
  /// refuses what it cannot store or count (decision D44 (m)); the screen
  /// refuses nothing else (question R11 is open).
  Future<WriteOutcome<void>> save(ExactDecimal number) async {
    final shipped = switch (state) {
      ScreenReady(data: LevelFound(:final level)) => level.shipped?.limit,
      _ => null,
    };
    if (shipped case BoundLevel(:final value) when value == number) {
      return runWrite(
        () async => (await diver.levelEditor()).backToShipped(levelId),
        log: log,
        failure: 'A level could not be put back to its shipped value',
      );
    }
    return runWrite(
      () async => (await diver.levelEditor()).editNumber(levelId, number),
      log: log,
      failure: 'The number of a level could not be saved',
    );
  }
}
