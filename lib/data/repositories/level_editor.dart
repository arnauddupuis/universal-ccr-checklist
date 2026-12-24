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
/// [LevelEditor] is an interface that holds no layer (decision D45 (d)):
/// nothing reachable from it gives the database or the shipped content, and
/// a test of a screen implements it with values it builds itself. Every
/// refusal that the diver's input or the state of the data can cause is a
/// [DiverRefusedException] (decision D45 (e)).
///
/// Pure Dart: no Flutter import.
library;

import '../../core/numbers/exact_decimal.dart';
import '../../rules/cell_age.dart' show isNotWholeCalendarCount;
import '../db/local_database.dart';
import '../format/format_model.dart' as format;
import '../format/format_values.dart';
import '../seeding/frozen_copies.dart' show editApplies, editsOutOfOrder;
import '../seeding/seeding.dart';
import '../seeding/shipped_content.dart';
import 'diver_refusal.dart';

// What a screen of the levels needs of the layer, so that it imports this
// file and never the layer (decisions D43 (ag), D45 (g)).
export '../db/local_database.dart'
    show
        BoundLevel,
        CellTypeLevel,
        DataArea,
        DataChange,
        LevelLimit,
        LevelScope,
        LimitSide,
        PartLevel,
        ShippedLevelRow,
        ToleranceLevel,
        UndecidedLevel,
        WarningLevel;
export 'diver_refusal.dart'
    show
        DiverRefusal,
        DiverRefusedException,
        DiverRowGoneException,
        DiverRowKind;

/// What the diver's edit of a level does now.
enum LevelEdit {
  /// The level was not edited: the shipped level applies.
  notEdited,

  /// The diver's number applies: the shipped level is still decided, at the
  /// place of the edit, with the warning level, the side, the edge and the
  /// unit it had when the diver edited its number.
  applies,

  /// The diver's number is kept, set aside, and does not apply: the sheet
  /// changed one of these since, or left the level or its cell type
  /// undecided, or moved it, or the installed application no longer ships
  /// it. The shipped level applies (decisions D41 (d), D45 (h)). Set aside
  /// too while, with it, the levels of its reading would be out of order
  /// ([EditableLevel.outOfOrder]; Arnaud's answer R11 (b)).
  setAside,
}

/// One level as the editor shows it: its [shipped] value, the [stored] row
/// (the diver's number when it is [LevelEdit.applies] or
/// [LevelEdit.setAside]), and what the edit does now ([edit]). A test of a
/// screen builds one with the exported types alone.
class EditableLevel {
  /// The level [stored], shipped as [shipped] (null when the installed
  /// application no longer ships it).
  const EditableLevel({
    required this.stored,
    required this.shipped,
    required this.edit,
    this.outOfOrder = false,
  });

  /// The level as the database holds it: the diver's limit when it was
  /// edited.
  final CellTypeLevel stored;

  /// The level as the installed application ships it, or null when it no
  /// longer ships it.
  final ShippedLevelRow? shipped;

  /// What the diver's edit does now.
  final LevelEdit edit;

  /// Whether the edit is [LevelEdit.setAside] because, with it, the levels
  /// of its reading would be strictly out of order (`editsOutOfOrder`;
  /// Arnaud's answer R11 (b), docs/step-7/questions-for-arnaud.md, line
  /// 334: "b) no he may not"), and for no other reason: the sheet still
  /// ships its level as it was when the diver edited it. False otherwise.
  final bool outOfOrder;

  /// The diver's number, when the level was edited and its limit is a
  /// bound; null otherwise.
  ExactDecimal? get diversNumber => switch ((edit, stored.limit)) {
    (LevelEdit.notEdited, _) => null,
    (_, final BoundLevel b) => b.value,
    _ => null,
  };

  /// Whether the diver can edit its number now: the shipped level is a
  /// decided bound of a decided place ([LevelEditor.editNumber] edits bounds
  /// only). A level that the sheet left undecided, its limit or its cell
  /// type (decision D45 (h)), the limit of a part, and a level that is no
  /// longer shipped are not edited.
  bool get editable => switch (shipped) {
    ShippedLevelRow(:final scope, :final limit) =>
      scope != LevelScope.undecided && limit is BoundLevel,
    null => false,
  };

  @override
  bool operator ==(Object other) =>
      other is EditableLevel &&
      other.stored == stored &&
      other.shipped == shipped &&
      other.edit == edit &&
      other.outOfOrder == outOfOrder;

  @override
  int get hashCode => Object.hash(stored, shipped, edit, outOfOrder);

  @override
  String toString() =>
      'EditableLevel(${stored.levelKey}, ${edit.name}'
      '${outOfOrder ? ' (out of order)' : ''}, shipped: $shipped)';
}

/// One limit of a part of a worksheet definition, as the shipped cell types
/// file decides it: what the editor gives for a level that is the limit of
/// a part (the linearity), which is shown and not edited (decisions D44
/// (s), D45 (g); question F14 (a)).
sealed class PartLimitToday {
  const PartLimitToday();
}

/// A bound that the file decides in every field: [bound] holds its warning
/// level, its side, its edge, its number and its unit as the file holds
/// them.
final class PartBoundDecided extends PartLimitToday {
  /// The decided [bound].
  const PartBoundDecided(this.bound);

  /// The bound, as the file holds it.
  final BoundLevel bound;

  @override
  bool operator ==(Object other) =>
      other is PartBoundDecided && other.bound == bound;

  @override
  int get hashCode => bound.hashCode;

  @override
  String toString() => 'PartBoundDecided($bound)';
}

/// A limit that the sheet leaves open, wholly or in one of its fields, until
/// the question [question] (its identifier in the file) is answered.
final class PartLimitNotDecided extends PartLimitToday {
  /// Not decided until [question] is answered.
  const PartLimitNotDecided(this.question);

  /// The identifier of the question it waits for.
  final String question;

  @override
  bool operator ==(Object other) =>
      other is PartLimitNotDecided && other.question == question;

  @override
  int get hashCode => question.hashCode;

  @override
  String toString() => 'PartLimitNotDecided($question)';
}

/// A limit that the editor does not give as a bound: a tolerance, no limit,
/// or a limit that applies only on some hardware. No shipped part has one.
final class PartLimitNotABound extends PartLimitToday {
  /// A limit that is not a bound.
  const PartLimitNotABound();

  @override
  bool operator ==(Object other) => other is PartLimitNotABound;

  @override
  int get hashCode => (PartLimitNotABound).hashCode;

  @override
  String toString() => 'PartLimitNotABound()';
}

/// The editor of the levels of the cell types, as a screen reaches it
/// (`DiverData.levelEditor()`).
///
/// Every call that names a level that does not exist throws a
/// [DiverRowGoneException] ([DiverRowKind.level]).
abstract interface class LevelEditor {
  /// The levels that the installed application ships now, each as the
  /// editor shows it, in the order of the shipped cell types file: the
  /// levels of each cell type, in the order of its cell types, each group
  /// in the order of its levels; then the levels of every cell type, then
  /// those whose cell type the sheet left undecided, each in the order of
  /// the file. A level is placed by its SHIPPED place, not by the place of
  /// an edit set aside.
  Future<List<EditableLevel>> levels();

  /// The level [levelId] as the editor shows it, also when the installed
  /// application no longer ships it.
  Future<EditableLevel> level(int levelId);

  /// The shipped value of the level [levelId], as the database would store
  /// it, or null when the installed application no longer ships it.
  Future<ShippedLevelRow?> shippedOf(int levelId);

  /// For a level that the installed application ships as the limit of a
  /// part (the linearity), the limits that the shipped file decides for that
  /// part, in the order of the file; null for any other level. A pure read:
  /// these limits are shown and never edited (question F14 (a)).
  Future<List<PartLimitToday>?> partLimitsOf(int levelId);

  /// Gives the level [levelId] the number [number], with the warning level,
  /// the side, the edge and the unit of the SHIPPED level, never those of
  /// the row as stored, which may hold an edit set aside (decision D41 (d)).
  /// The edit applies from the next run (decision D40 (h)).
  ///
  /// Throws a [DiverRefusedException], nothing written:
  /// [DiverRefusal.levelNotShipped] for a level that the installed
  /// application no longer ships; [DiverRefusal.levelNotDecided] for a level
  /// whose limit or cell type its sheet left undecided;
  /// [DiverRefusal.numberNotStorable] for a number that the checklist file
  /// format cannot write (a sign, too many characters or digits);
  /// [DiverRefusal.notWholeCount] for a number of months or years that is
  /// not whole, by the test of the rules; [DiverRefusal.levelsOutOfOrder]
  /// for a number that would put the levels of its reading strictly out of
  /// order, or that brings back beside it an edit set aside with which it
  /// is out of order (`editsOutOfOrder`; Arnaud's answer R11 (b),
  /// docs/step-7/questions-for-arnaud.md, line 334: "b) no he may not"):
  /// two levels with the same number are not refused (follow-up FU4 (3)).
  /// An [ArgumentError] only for a
  /// level whose shipped limit is not a bound (the limit of a part, a
  /// tolerance): the editor gives it as not editable, and no screen calls
  /// this for it.
  Future<void> editNumber(int levelId, ExactDecimal number);

  /// Puts the level [levelId] back to the value that the installed
  /// application ships, not edited: the diver's number is dropped, also an
  /// edit set aside. Throws a [DiverRefusedException]
  /// ([DiverRefusal.levelNotShipped]) for a level that the installed
  /// application no longer ships.
  Future<void> backToShipped(int levelId);

  /// The changes of the database that concern the levels (those whose areas
  /// hold [DataArea.levels]: an edit, a level back to shipped, a seeding),
  /// each once it is kept. A screen reads the levels again on each.
  Stream<DataChange> changes();
}

/// The quantity and the unit of a level, from the words [quantity] and
/// [unit] that its row holds. A word that the format does not know throws a
/// [StateError]: an error of the program (a level that the decoder of the
/// shipped files would not let through), never a refusal of the diver's
/// number, and never a reason to skip the test of a whole count that the
/// rules use (decision D48 (c)).
(format.Quantity, format.FormatUnit) knownQuantityAndUnit(
  String quantity,
  String unit,
) {
  final known = format.Quantity.values
      .where((q) => q.wire == quantity)
      .firstOrNull;
  final knownUnit = format.FormatUnit.values
      .where((u) => u.wire == unit)
      .firstOrNull;
  if (known == null || knownUnit == null) {
    throw StateError('a level of a quantity or a unit that is not known');
  }
  return (known, knownUnit);
}

/// The [LevelEditor] over a database and the content that the installed
/// application ships. Both stay private: nothing of this class gives them.
final class DatabaseLevelEditor implements LevelEditor {
  /// The editor of the levels of [_database]; [_content] is what the
  /// installed application ships.
  DatabaseLevelEditor(this._database, this._content);

  final LocalDatabase _database;

  final ShippedContent _content;

  late final List<ShippedLevelRow> _shippedRows = shippedRowsOf(_content)
      .levels;

  @override
  Future<void> editNumber(int levelId, ExactDecimal number) async {
    final shipped = _shippedOrRefused(await _level(levelId));
    final limit = shipped.limit;
    if (limit is UndecidedLevel || shipped.scope == LevelScope.undecided) {
      throw const DiverRefusedException(DiverRefusal.levelNotDecided);
    }
    if (limit is! BoundLevel) {
      throw ArgumentError.value(
        levelId,
        'levelId',
        'only the number of a bound is edited',
      );
    }
    if (!isFormatDecimal(number)) {
      throw const DiverRefusedException(DiverRefusal.numberNotStorable);
    }
    final (quantity, unit) = knownQuantityAndUnit(shipped.quantity, limit.unit);
    if (isNotWholeCalendarCount(quantity, unit, number)) {
      throw const DiverRefusedException(DiverRefusal.notWholeCount);
    }
    final edited = BoundLevel(
      level: limit.level,
      side: limit.side,
      numberRaisesLevel: limit.numberRaisesLevel,
      value: number,
      unit: limit.unit,
    );
    // Refused when, stored, the edit would be set aside at once because the
    // levels of its reading would be out of order (Arnaud's answer R11 (b)).
    final outOfOrder = editsOutOfOrder(
      _content,
      await _database.levels(),
      await _database.cellTypes(),
      editing: (shipped.levelKey, edited),
    );
    if (outOfOrder.contains(shipped.levelKey)) {
      throw const DiverRefusedException(DiverRefusal.levelsOutOfOrder);
    }
    await _write(
      levelId,
      () => _database.editLevel(levelId, edited, shipped: shipped),
    );
  }

  @override
  Future<void> backToShipped(int levelId) async {
    final shipped = _shippedOrRefused(await _level(levelId));
    await _write(levelId, () => _database.resetLevel(levelId, shipped));
  }

  @override
  Future<ShippedLevelRow?> shippedOf(int levelId) async =>
      _shipped(await _level(levelId));

  @override
  Future<EditableLevel> level(int levelId) async =>
      (await _views([await _level(levelId)])).single;

  @override
  Future<List<EditableLevel>> levels() async {
    final views = await _views(await _database.currentLevels());
    final file = _content.cellTypes;
    final typeOrder = {for (final (i, t) in file.cellTypes.indexed) t.id: i};
    final levelOrder = {for (final (i, l) in file.levels.indexed) l.id: i};
    // The place of a level in the file: its group (a cell type, in the
    // order of the cell types; then every cell type; then an undecided
    // one), then its place in the list of the levels.
    (int, int, int) placeOf(EditableLevel view) {
      final key = view.stored.levelKey;
      final shipped = view.shipped;
      final group = switch (shipped) {
        ShippedLevelRow(scope: LevelScope.type, :final cellTypeKey) =>
          typeOrder[cellTypeKey] ?? typeOrder.length,
        ShippedLevelRow(scope: LevelScope.all) => typeOrder.length + 1,
        ShippedLevelRow(scope: LevelScope.undecided) => typeOrder.length + 2,
        null => typeOrder.length + 3,
      };
      return (group, levelOrder[key] ?? levelOrder.length, view.stored.id!);
    }

    final placed = [for (final v in views) (placeOf(v), v)]
      ..sort((a, b) {
        final (ag, al, ai) = a.$1;
        final (bg, bl, bi) = b.$1;
        if (ag != bg) return ag.compareTo(bg);
        if (al != bl) return al.compareTo(bl);
        return ai.compareTo(bi);
      });
    return [for (final (_, v) in placed) v];
  }

  @override
  Future<List<PartLimitToday>?> partLimitsOf(int levelId) async {
    final shipped = _shipped(await _level(levelId));
    if (shipped?.limit case PartLevel(:final partKey)) {
      final part = [for (final d in _content.cellTypes.definitions) ...d.parts]
          .where((p) => p.id == partKey)
          .firstOrNull;
      if (part == null) return null;
      return [for (final limit in part.body.limits) _partLimit(limit)];
    }
    return null;
  }

  @override
  Stream<DataChange> changes() =>
      _database.changes().where((c) => c.areas.contains(DataArea.levels));

  /// The views of the [stored] levels, in their order.
  Future<List<EditableLevel>> _views(List<CellTypeLevel> stored) async {
    final cellTypes = await _database.cellTypes();
    final typeKeys = {for (final t in cellTypes) t.id: t.typeKey};
    final shippedLevels = {for (final l in _content.cellTypes.levels) l.id: l};
    // Judged on every level of the database, also for the view of one: the
    // order is that of a whole reading.
    final outOfOrder = editsOutOfOrder(
      _content,
      await _database.levels(),
      cellTypes,
    );
    EditableLevel view(CellTypeLevel level) {
      final valid =
          level.edited &&
          !level.retired &&
          switch (shippedLevels[level.levelKey]) {
            final shipped? => editApplies(shipped, level, typeKeys),
            null => false,
          };
      final aside = valid && outOfOrder.contains(level.levelKey);
      return EditableLevel(
        stored: level,
        shipped: _shipped(level),
        edit: !level.edited
            ? LevelEdit.notEdited
            : valid && !aside
            ? LevelEdit.applies
            : LevelEdit.setAside,
        outOfOrder: aside,
      );
    }

    return [for (final level in stored) view(level)];
  }

  ShippedLevelRow? _shipped(CellTypeLevel level) =>
      _shippedRows.where((l) => l.levelKey == level.levelKey).firstOrNull;

  ShippedLevelRow _shippedOrRefused(CellTypeLevel level) =>
      _shipped(level) ??
      (throw const DiverRefusedException(DiverRefusal.levelNotShipped));

  Future<CellTypeLevel> _level(int levelId) async =>
      (await _database.levels()).where((l) => l.id == levelId).firstOrNull ??
      (throw DiverRowGoneException(DiverRowKind.level, levelId));

  /// Runs [write] of the level [levelId], with the refusals of the layer
  /// typed for the screens and a level that is gone meanwhile typed too.
  Future<void> _write(int levelId, Future<void> Function() write) => withRowOf(
    DiverRowKind.level,
    levelId,
    () async => (await _database.levels()).any((l) => l.id == levelId),
    () => withDiverRefusals(write),
  );
}

/// The limit [limit] of a part, as the editor gives it.
PartLimitToday _partLimit(format.Limit limit) {
  if (limit.hardware != null) return const PartLimitNotABound();
  switch (limit) {
    case format.UndecidedLimit(:final question):
      return PartLimitNotDecided(question);
    case format.BoundLimit(
      :final level,
      :final side,
      :final numberRaises,
      :final number,
      :final unit,
    ):
      for (final field in <Decided<Object?>>[
        level,
        side,
        numberRaises,
        number,
        unit,
      ]) {
        if (field case Undecided(:final question)) {
          return PartLimitNotDecided(question);
        }
      }
      return switch (levelLimitOf(limit)) {
        final BoundLevel bound => PartBoundDecided(bound),
        _ => const PartLimitNotABound(),
      };
    case format.ToleranceLimit() || format.NoLimit() || format.PartLimit():
      return const PartLimitNotABound();
  }
}
