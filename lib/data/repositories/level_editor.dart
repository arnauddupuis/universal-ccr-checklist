/// The editor of the levels of the cell types, as the screen of milestone M4
/// reaches it (decision D40 (i)): it changes the NUMBER of a level and
/// nothing else, puts an edited level back to its shipped value, and says,
/// for each level, its shipped value, the diver's number and whether the
/// edit applies or is set aside (decision D41 (d)).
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
import '../seeding/frozen_copies.dart' show editApplies;
import '../seeding/seeding.dart';
import '../seeding/shipped_content.dart';

// What a screen of the levels needs of the layer, so that it imports this
// file and never the layer (decision D43 (ag)).
export '../db/local_database.dart'
    show
        BoundLevel,
        CellTypeLevel,
        LevelLimit,
        LevelScope,
        PartLevel,
        Refusal,
        RefusalException,
        ToleranceLevel,
        UndecidedLevel;

/// What the diver's edit of a level does now.
enum LevelEdit {
  /// The level was not edited: the shipped level applies.
  notEdited,

  /// The diver's number applies: the shipped level is still decided, at the
  /// place of the edit, with the warning level, the side, the edge and the
  /// unit it had when the diver edited its number.
  applies,

  /// The diver's number is kept, set aside, and does not apply: the sheet
  /// changed one of these since, or left the level undecided, or moved it,
  /// or the installed application no longer ships it. The shipped level
  /// applies (decision D41 (d)).
  setAside,
}

/// One level as the editor shows it: its [shipped] value, the [stored] row
/// (the diver's number when it is [LevelEdit.applies] or
/// [LevelEdit.setAside]), and what the edit does now ([edit]).
class EditableLevel {
  /// The level [stored], shipped as [shipped] (null when the installed
  /// application no longer ships it).
  const EditableLevel({
    required this.stored,
    required this.shipped,
    required this.edit,
  });

  /// The level as the database holds it: the diver's limit when it was
  /// edited.
  final CellTypeLevel stored;

  /// The level as the installed application ships it, or null when it no
  /// longer ships it.
  final ShippedLevelRow? shipped;

  /// What the diver's edit does now.
  final LevelEdit edit;

  /// The diver's number, when the level was edited and its limit is a
  /// bound; null otherwise.
  ExactDecimal? get diversNumber => switch ((edit, stored.limit)) {
    (LevelEdit.notEdited, _) => null,
    (_, final BoundLevel b) => b.value,
    _ => null,
  };

  /// Whether the diver can edit its number now: the shipped level is a
  /// decided bound ([LevelEditor.editNumber] edits bounds only). A level
  /// that the sheet left undecided, the limit of a part, and a level that is
  /// no longer shipped are not edited.
  bool get editable => shipped?.limit is BoundLevel;
}

/// Edits the levels of [database]; [content] is what the installed
/// application ships.
class LevelEditor {
  /// The editor of the levels of [database].
  const LevelEditor({required this.database, required this.content});

  /// Where the levels are.
  final LocalDatabase database;

  /// The shipped content of this start: the shipped value of each level.
  final ShippedContent content;

  /// Gives the level [levelId] the number [number], with the warning level,
  /// the side, the edge and the unit of the SHIPPED level
  /// (`LocalDatabase.editLevel`, decision D41 (d)), never those of the row
  /// as stored, which may hold an edit set aside. Only a bound is edited: a
  /// tolerance holds two numbers and no shipped level is one, a level that
  /// the sheet left undecided is not decided by the user, and the limit of a
  /// part (the linearity, question F14 (a)) is not edited.
  ///
  /// Throws a [StateError] when there is no such level; a
  /// [RefusalException]: [Refusal.notShipped] for a level that the installed
  /// application no longer ships, [Refusal.levelNotDecided] for a level that
  /// its sheet left undecided; an [ArgumentError] for a level whose shipped
  /// limit is not a bound, and for a number that the file format cannot
  /// write.
  Future<void> editNumber(int levelId, ExactDecimal number) async {
    final shipped = _shippedOrRefused(await _level(levelId));
    final limit = shipped.limit;
    if (limit is UndecidedLevel) {
      throw const RefusalException(
        Refusal.levelNotDecided,
        'this level is not decided by its sheet: it is not edited',
      );
    }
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
      shipped: shipped,
    );
  }

  /// Puts the level [levelId] back to the value that the installed
  /// application ships, not edited (`LocalDatabase.resetLevel`).
  ///
  /// Throws a [StateError] when there is no such level; a
  /// [RefusalException] ([Refusal.notShipped]) for a level that the
  /// installed application no longer ships.
  Future<void> backToShipped(int levelId) async {
    final shipped = _shippedOrRefused(await _level(levelId));
    await database.resetLevel(levelId, shipped);
  }

  /// The shipped value of the level [levelId], as the database would store
  /// it, or null when the installed application no longer ships it. Throws a
  /// [StateError] when there is no such level.
  Future<ShippedLevelRow?> shippedOf(int levelId) async =>
      _shipped(await _level(levelId));

  /// The level [levelId] as the editor shows it. Throws a [StateError] when
  /// there is no such level.
  Future<EditableLevel> level(int levelId) async =>
      (await levels(including: levelId)).single;

  /// The levels that the installed application ships now
  /// (`LocalDatabase.currentLevels`), by identifier, each as the editor
  /// shows it; with [including], that level alone, also when it is retired.
  Future<List<EditableLevel>> levels({int? including}) async {
    final stored = including == null
        ? await database.currentLevels()
        : [await _level(including)];
    final typeKeys = {
      for (final t in await database.cellTypes()) t.id: t.typeKey,
    };
    final shippedLevels = {for (final l in content.cellTypes.levels) l.id: l};
    return [
      for (final level in stored)
        EditableLevel(
          stored: level,
          shipped: _shipped(level),
          edit: !level.edited
              ? LevelEdit.notEdited
              : !level.retired &&
                    switch (shippedLevels[level.levelKey]) {
                      final shipped? => editApplies(shipped, level, typeKeys),
                      null => false,
                    }
              ? LevelEdit.applies
              : LevelEdit.setAside,
        ),
    ];
  }

  ShippedLevelRow? _shipped(CellTypeLevel level) =>
      shippedRowsOf(content).levels
          .where((l) => l.levelKey == level.levelKey)
          .firstOrNull;

  ShippedLevelRow _shippedOrRefused(CellTypeLevel level) =>
      _shipped(level) ??
      (throw const RefusalException(
        Refusal.notShipped,
        'the installed application no longer ships this level',
      ));

  Future<CellTypeLevel> _level(int levelId) async =>
      (await database.levels()).where((l) => l.id == levelId).firstOrNull ??
      (throw StateError('no level $levelId'));
}
