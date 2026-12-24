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

/// Why the repositories of the diver's data refused a write, as a screen
/// reaches it: one typed exception, with a value and no text (decision D43
/// (m)). The screen holds the words; the value is all it needs to choose
/// them. A row that a screen names and that is gone meanwhile reaches it as
/// one typed exception too, [DiverRowGoneException] (decision D45 (f)).
///
/// Pure Dart: no Flutter import.
library;

import '../db/local_database.dart'
    show
        ConstraintKind,
        ConstraintViolationException,
        Refusal,
        RefusalException;

/// Why a write of the units, the cells or the diver's settings was refused.
/// Nothing was written.
enum DiverRefusal {
  // ------------------------------------------- refused by the database layer

  /// A checklist is in progress on the unit: complete or cancel it first
  /// (decision D40 (f), D41 (a), D42 (a)).
  runInProgress,

  /// A recorded value points to the cell: its type and its position are not
  /// corrected, the cell is changed instead (decision D40 (f)); it is not
  /// deleted, it is removed instead (decision D45 (i)). The screen chooses
  /// the sentence by the write it made.
  valuesPointToCell,

  /// A checklist was recorded on the unit: it is archived, not deleted
  /// (decision D40 (d)).
  recordedRuns,

  /// The unit is archived: it is not chosen as the default unit (decision
  /// D40 (c)).
  archivedUnit,

  /// Another cell is installed at that position of the unit (decision D40
  /// (a)).
  secondInstalledCell,

  /// A cell would be installed beyond the number of cells of its unit, or
  /// the number of cells of the unit would go below the position of one of
  /// its installed cells.
  cellBeyondCount,

  /// The removal date of a cell would come before its installation date.
  removalBeforeInstallation,

  /// Two cells of one position would be installed on the same day (decision
  /// D41 (b)).
  cellsOverlap,

  /// The level is no longer shipped by the installed application: it has no
  /// shipped value to edit or to go back to (the editor of the levels).
  levelNotShipped,

  /// The level is not decided by its sheet, its limit or its cell type: its
  /// number is not edited (decisions D40 (i), D41 (d), D45 (h)).
  levelNotDecided,

  // ---------------------------------- checked by the repository before a write

  /// The name of a unit is empty once its spaces are cut (decision D43 (q)).
  emptyName,

  /// A text that the database cannot store as it was typed: half of a
  /// character, or a leading byte order mark (docs/step-7/database.md,
  /// "Texts are stored and read back as given, or refused").
  textNotStorable,

  /// A number of cells that the model of the unit does not allow.
  cellCountNotAllowed,

  /// A hardware option that is not one of the model of the unit.
  optionNotOfModel,

  /// The model is no longer shipped by the installed application: no unit
  /// of it is created.
  modelRetired,

  /// A cell type that a new cell, or a corrected or changed cell, cannot
  /// take: it is retired, or the installed application does not ship it.
  cellTypeNotOffered,

  /// A number of months or of years that is not whole, for a level counted
  /// on the calendar: the rules could not count it (decision D44 (m), D45
  /// (g); the test of the rules, `isNotWholeCalendarCount`).
  notWholeCount,

  /// A number that the checklist file format cannot write (a sign, or more
  /// characters or digits than it allows), so that no run could freeze it.
  numberNotStorable,

  /// A number of a level that would put the levels of its reading strictly
  /// out of order (Arnaud's answer R11 (b), docs/step-7/questions-for-
  /// arnaud.md, line 334: "b) no he may not"; decision D117 (b), T2; the
  /// rule: `editsOutOfOrder`). Two levels with the same number are not
  /// refused (follow-up FU4 (3)).
  levelsOutOfOrder,
}

/// A write of the diver's data was refused for [refusal]; nothing was
/// written.
final class DiverRefusedException implements Exception {
  /// A write refused for [refusal].
  const DiverRefusedException(this.refusal);

  /// Why it was refused.
  final DiverRefusal refusal;

  @override
  bool operator ==(Object other) =>
      other is DiverRefusedException && other.refusal == refusal;

  @override
  int get hashCode => refusal.hashCode;

  @override
  String toString() => 'DiverRefusedException(${refusal.name})';
}

/// A kind of row of the diver's data that a screen names by its identifier.
enum DiverRowKind {
  /// A unit.
  unit,

  /// A cell.
  cell,

  /// A model (a unit is created of it).
  model,

  /// A level of the cell types (the editor of the levels).
  level,
}

/// The row [kind] [id] that a screen gave is gone: deleted meanwhile (by
/// another screen, or before the screen read it again). Nothing was written.
/// The screen reads again what it shows (decision D45 (f)). An [Exception],
/// not an [Error]: it is not a fault of the code.
final class DiverRowGoneException implements Exception {
  /// The row [kind] [id] is gone.
  const DiverRowGoneException(this.kind, this.id);

  /// Which kind of row.
  final DiverRowKind kind;

  /// Its identifier, as the screen gave it.
  final int id;

  @override
  bool operator ==(Object other) =>
      other is DiverRowGoneException && other.kind == kind && other.id == id;

  @override
  int get hashCode => Object.hash(kind, id);

  @override
  String toString() => 'DiverRowGoneException(${kind.name} $id)';
}

/// Runs [write], a write of the row [kind] [id], and turns what the layer
/// throws for a row that is not there (a [StateError], or a foreign key
/// that points to nothing) into a [DiverRowGoneException], when [exists]
/// then says that the row is gone. Every other error, and those two when
/// the row is still there, pass as they are.
Future<T> withRowOf<T>(
  DiverRowKind kind,
  int id,
  Future<bool> Function() exists,
  Future<T> Function() write,
) async {
  try {
    return await write();
  } on StateError {
    if (await exists()) rethrow;
    throw DiverRowGoneException(kind, id);
  } on ConstraintViolationException catch (e) {
    if (e.kind != ConstraintKind.foreignKey || await exists()) rethrow;
    throw DiverRowGoneException(kind, id);
  }
}

/// The refusal of the repositories for the [refusal] of the database layer,
/// or null for the one that no write of the repositories of the diver's data
/// can meet ([Refusal.shownAlready], which belongs to the scheduler of the
/// reminders): a caller rethrows it as it is.
///
/// The switch has no default: a value added to [Refusal] does not compile
/// here until it is placed.
DiverRefusal? diverRefusalOf(Refusal refusal) => switch (refusal) {
  Refusal.runInProgress => DiverRefusal.runInProgress,
  Refusal.valuesPointToCell => DiverRefusal.valuesPointToCell,
  Refusal.recordedRuns => DiverRefusal.recordedRuns,
  Refusal.archivedUnit => DiverRefusal.archivedUnit,
  Refusal.secondInstalledCell => DiverRefusal.secondInstalledCell,
  Refusal.cellBeyondCount => DiverRefusal.cellBeyondCount,
  Refusal.removalBeforeInstallation => DiverRefusal.removalBeforeInstallation,
  Refusal.cellsOverlap => DiverRefusal.cellsOverlap,
  Refusal.notShipped => DiverRefusal.levelNotShipped,
  Refusal.shownAlready => null,
  Refusal.levelNotDecided => DiverRefusal.levelNotDecided,
};

/// Runs [write] and turns a [RefusalException] of the layer into a
/// [DiverRefusedException] by [diverRefusalOf]. A refusal that it does not
/// place, and every other error (a row that is gone, which [withRowOf]
/// places; a failure of the database), pass as they are.
Future<T> withDiverRefusals<T>(Future<T> Function() write) async {
  try {
    return await write();
  } on RefusalException catch (e) {
    final refusal = diverRefusalOf(e.refusal);
    if (refusal == null) rethrow;
    throw DiverRefusedException(refusal);
  }
}
