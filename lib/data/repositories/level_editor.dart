/// The editor of the levels of the cell types, as the screen of milestone M4
/// reaches it (decision D40 (i)): it changes the NUMBER of a level and
/// nothing else, and puts an edited level back to its shipped value.
///
/// REQUIREMENTS.md, "O2 cells": "They are a configuration option that the
/// user can edit, with 3 limiting factors". The editor holds no value: the
/// number is the diver's, the shipped value comes from the shipped cell
/// types file.
///
/// Pure Dart: no Flutter import.
library;

import '../../core/numbers/exact_decimal.dart';
import '../db/local_database.dart';
import '../seeding/seeding.dart';
import '../seeding/shipped_content.dart';

/// Edits the levels of [database]; [content] is what the installed
/// application ships.
class LevelEditor {
  /// The editor of the levels of [database].
  const LevelEditor({required this.database, required this.content});

  /// Where the levels are.
  final LocalDatabase database;

  /// The shipped content of this start: the shipped value of each level.
  final ShippedContent content;

  /// Gives the level [levelId] the number [number], its warning level, its
  /// side, its edge and its unit unchanged (`LocalDatabase.editLevel`). Only
  /// a bound is edited: a tolerance holds two numbers and no shipped level
  /// is one, a level that the sheet left undecided is not decided by the
  /// user, and the limit of a part (the linearity, question F14 (a)) is not
  /// edited.
  ///
  /// Throws a [StateError] when there is no such level; an [ArgumentError]
  /// for a level that is not a bound, and for a number that the file format
  /// cannot write.
  Future<void> editNumber(int levelId, ExactDecimal number) async {
    final level = await _level(levelId);
    final limit = level.limit;
    if (limit is! BoundLevel) {
      throw ArgumentError.value(
        levelId,
        'levelId',
        'only the number of a bound is edited',
      );
    }
    await database.editLevel(
      levelId,
      BoundLevel(
        level: limit.level,
        side: limit.side,
        numberRaisesLevel: limit.numberRaisesLevel,
        value: number,
        unit: limit.unit,
      ),
    );
  }

  /// Puts the level [levelId] back to the value that the installed
  /// application ships, not edited (`LocalDatabase.resetLevel`).
  ///
  /// Throws a [StateError] when there is no such level; a
  /// [RefusalException] ([Refusal.notShipped]) for a level that the
  /// installed application no longer ships.
  Future<void> backToShipped(int levelId) async {
    final level = await _level(levelId);
    final shipped = shippedRowsOf(content).levels
        .where((l) => l.levelKey == level.levelKey)
        .firstOrNull;
    if (shipped == null) {
      throw const RefusalException(
        Refusal.notShipped,
        'the installed application no longer ships this level',
      );
    }
    await database.resetLevel(levelId, shipped);
  }

  Future<CellTypeLevel> _level(int levelId) async =>
      (await database.levels()).where((l) => l.id == levelId).firstOrNull ??
      (throw StateError('no level $levelId'));
}
