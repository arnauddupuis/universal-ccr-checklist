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

/// The local database of the application, as the rest of the code sees it.
///
/// One plain SQLite file (plan, "Technical choices", row "Database"; the
/// tables are listed in docs/step-7/database.md). This file is the interface:
/// it imports no database package, so that no code outside `lib/data/db`
/// depends on one. `openLocalDatabase` (open_local_database.dart) gives the
/// implementation.
///
/// Every write is one transaction (plan, row "Saving": "One transaction per
/// field change"). A completed or aborted run, and every answer, value and
/// warning of it, cannot be changed or deleted: the database itself refuses
/// it, and a refused write throws a [ClosedRunException]. Nothing here can
/// turn that protection off (docs/step-7/database.md, "Immutability").
///
/// Every value type here is immutable, its collections included, and has
/// value equality.
library;

import 'package:flutter/foundation.dart';

import '../../core/dates/calendar_date.dart';
import '../../core/dates/clock_time.dart';
import '../../core/numbers/exact_decimal.dart';
import 'manufacture_date.dart';
import 'run_reads.dart';

/// Where a model or a checklist definition comes from (plan, "Data model").
enum Origin {
  /// Shipped with the application.
  shipped('shipped'),

  /// Created by the user.
  created('created'),

  /// Read from an imported file.
  imported('imported');

  const Origin(this.storageName);

  /// The text stored in the database. Never change it.
  final String storageName;
}

/// Whether a definition is a checklist that is run, or a reminder that is
/// only shown (plan, "Data model": Checklist definition).
enum DefinitionKind {
  /// A checklist, run on a unit.
  checklist('checklist'),

  /// A reminder: text only, never run.
  reminder('reminder');

  const DefinitionKind(this.storageName);

  /// The text stored in the database. Never change it.
  final String storageName;
}

/// The technology of a cell type (plan, "Data model": Cell type).
enum CellTechnology {
  /// A galvanic cell.
  galvanic('galvanic'),

  /// A solid state sensor.
  solidState('solidState');

  const CellTechnology(this.storageName);

  /// The text stored in the database. Never change it.
  final String storageName;
}

/// The side of a limit or a level.
enum LimitSide {
  /// The value must not go below the number.
  low('low'),

  /// The value must not go above the number.
  high('high');

  const LimitSide(this.storageName);

  /// The text stored in the database. Never change it.
  final String storageName;
}

/// The three warning levels of REQUIREMENTS.md ("Warning levels": "there are
/// three levels, info (in blue for example), warning (in orange) and
/// critical warning (in red)").
enum WarningLevel {
  /// Info.
  info('info'),

  /// Warning.
  warning('warning'),

  /// Critical warning.
  critical('critical');

  const WarningLevel(this.storageName);

  /// The text stored in the database. Never change it.
  final String storageName;
}

/// The status of a run. A cancelled checklist is not recorded, so it has no
/// status: its run is deleted.
enum RunStatus {
  /// Being filled.
  inProgress('in_progress'),

  /// Marked as completed: immutable.
  completed('completed'),

  /// Ended as "Aborted / Do not dive": immutable.
  aborted('aborted');

  const RunStatus(this.storageName);

  /// The text stored in the database. Never change it.
  final String storageName;
}

/// How a run was entered (plan, "Data model": Run).
enum RunOrigin {
  /// Run in the application.
  app('app'),

  /// A paper checklist typed by hand.
  typed('typed'),

  /// A paper checklist scanned.
  scanned('scanned');

  const RunOrigin(this.storageName);

  /// The text stored in the database. Never change it.
  final String storageName;

  /// THE ONE FUNCTION that decides how a run in progress is entered, from
  /// its [date] (the date of the run, which the diver can change) and the
  /// moment it was started, [startedAt] (the column `started_at`), and from
  /// nothing else: [RunOrigin.typed], "a past checklist typed by hand",
  /// exactly when [date] is an earlier calendar day than the day of
  /// [startedAt]; [RunOrigin.app] otherwise. [LocalDatabase.saveRunDateTime]
  /// writes what it gives in the same `UPDATE` as the date, at every save
  /// that CHANGES the date, so the last change of the date decides and a
  /// date the typing only passes through leaves no trace; a save of the
  /// time alone (the date written equal to the date stored) keeps the
  /// origin stored (review of round B of his answers of 2026-12-25, S2).
  /// A run started by the screens is dated from the same instant as its
  /// [startedAt] (`RunsRepository.startAt`, S1 of the same review), so it
  /// starts with its date on the day of its start.
  ///
  /// REQUIREMENTS.md, line 172: "They are not shown when a scanned sheet or
  /// a past checklist typed by hand is validated: it is a past sheet."
  /// Follow-up FU8 of docs/step-7/questions-for-arnaud.md (line 83) asked
  /// when a checklist is "a past checklist typed by hand": "a) as soon as
  /// you change its date to an earlier day; b) something else, in your
  /// words."; his words, line 85: "a". An earlier time of the same day is
  /// not an earlier day.
  ///
  /// NOT SETTLED BY HIS WORDS: a date brought back to the day of the start,
  /// or moved to a later day, makes the run an ordinary checklist again
  /// ([RunOrigin.app]), and its two closing lines are shown again. That is
  /// what follow-up FU18 (a) of docs/step-7/questions-for-arnaud.md (line
  /// 127) asks him; until he answers, decision D131 (c) of
  /// docs/step-7/decisions.md takes it as the safe side: the two lines are
  /// safety reminders, and a diver who mistypes a date and corrects it must
  /// not lose them. Only this function changes if he answers otherwise.
  ///
  /// THE DAY OF THE START: [startedAt] is read in its own time zone
  /// (`CalendarDate.fromDateTime`); the layer gives it in the local time of
  /// the phone AT THE MOMENT OF THE SAVE, as the diver reads a day on the
  /// phone. Its limits, held by test/data/db/past_checklist_origin_test.dart:
  /// - after the phone moves to a time zone further EAST, the day of the
  ///   start can read one day later than it did (a run started late in the
  ///   evening). A save of the time alone keeps the origin, so a run whose
  ///   date was never changed stays [RunOrigin.app]. WHAT IS LEFT: a diver
  ///   who then CHANGES THE DATE has the date he types compared with the day
  ///   of the start as the phone reads it now, one day later: the day of
  ///   the start as he knew it, typed back after another date, makes the
  ///   run [RunOrigin.typed], and its two lines are not shown;
  /// - after it moves further WEST, the day of the start can read one day
  ///   earlier (a run started early in the morning): a date moved back by
  ///   one day reads as the day of the start, the run stays
  ///   [RunOrigin.app] and shows its two lines;
  /// - a change of the clock of the phone after the start changes nothing
  ///   here ([startedAt] is the moment written then); a clock that was wrong
  ///   when the run started gave a wrong [startedAt] and the same wrong day
  ///   as the date of the run, so a date set right afterwards to an earlier
  ///   day than that wrong day makes the run [RunOrigin.typed].
  static RunOrigin ofRunInProgress({
    required CalendarDate date,
    required DateTime startedAt,
  }) => date.isBefore(CalendarDate.fromDateTime(startedAt))
      ? RunOrigin.typed
      : RunOrigin.app;
}

/// The four states of a step (plan, "Data model": Answer).
enum StepState {
  /// Not answered yet.
  notAnswered('not_answered'),

  /// Passed.
  passed('passed'),

  /// Failed.
  failed('failed'),

  /// Skipped, or not applicable.
  skipped('skipped');

  const StepState(this.storageName);

  /// The text stored in the database. Never change it.
  final String storageName;
}

/// A text field of a run that the diver can change.
enum RunTextField {
  /// The diver's name.
  diverName,

  /// The free notes.
  notes,

  /// The dive location.
  location,

  /// The dive buddy.
  buddy,
}

/// The value with this [storageName] among [values]; throws a [StateError]
/// for a text the database should never hold.
T fromStorageName<T extends Enum>(
  List<T> values,
  String Function(T) name,
  String storageName,
) => values.firstWhere(
  (v) => name(v) == storageName,
  orElse: () => throw StateError('unknown stored value: $storageName'),
);

/// An error of the local database. Every method of [LocalDatabase] throws
/// only these for a failure of the database itself; the type of the
/// database package never leaves `lib/data/db`.
sealed class LocalDatabaseException implements Exception {
  const LocalDatabaseException(this.message);

  /// What SQLite said, without the values of the statement.
  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// A write was refused because the run is completed or aborted
/// (REQUIREMENTS.md: "Once a checklist is marked completed it is immutable").
final class ClosedRunException extends LocalDatabaseException {
  /// The refusal of a trigger of immutability, with its [message].
  const ClosedRunException(super.message);
}

/// A run could not start because another run is in progress ("One checklist
/// at a time").
final class RunAlreadyInProgressException extends LocalDatabaseException {
  /// The refusal of the unique index of the runs in progress.
  const RunAlreadyInProgressException(super.message);
}

/// The kind of rule of the schema that refused a write.
enum ConstraintKind {
  /// A foreign key: the row points to a row that does not exist, or a row
  /// that another row points to would go.
  foreignKey,

  /// A `CHECK` of a column or of a table.
  check,

  /// A unique key or a primary key.
  unique,

  /// A `NOT NULL` column.
  notNull,

  /// A trigger of the schema, other than those of immutability (its message
  /// says which rule: for example a cell of another unit).
  rule,

  /// A trigger that refuses a new row on a shipped row that the installed
  /// application no longer ships: a run on a retired list, a unit of a
  /// retired model (docs/step-7/seeding.md).
  retired,

  /// Another constraint of SQLite.
  other,
}

/// A write was refused by a rule of the schema.
final class ConstraintViolationException extends LocalDatabaseException {
  /// A refusal of [kind] with the [message] of SQLite.
  const ConstraintViolationException(this.kind, super.message);

  /// Which kind of rule refused it.
  final ConstraintKind kind;

  @override
  String toString() => 'ConstraintViolationException(${kind.name}): $message';
}

/// Why the layer refused a change that a screen can explain (decision D40,
/// milestone M4). Each is checked in the transaction of the change, before
/// anything is written.
enum Refusal {
  /// A checklist is in progress on the unit: the type and the position of
  /// its cells, its number of cells and its hardware options cannot change
  /// until it is completed, aborted or cancelled (decision D40 (f)).
  runInProgress,

  /// A recorded value points to the cell: its type and its position cannot
  /// be corrected; the cell is changed, not corrected (decision D40 (f)).
  valuesPointToCell,

  /// A checklist was recorded on the unit: it cannot be deleted, only
  /// archived (decision D40 (d)).
  recordedRuns,

  /// The unit is archived: it is not chosen as the default unit, and no run
  /// starts on it (decision D40 (c) and (d)).
  archivedUnit,

  /// Another cell is installed at that position of the unit: one installed
  /// cell per position (decision D40 (a) and (e)).
  secondInstalledCell,

  /// A cell would be installed beyond the number of cells of its unit, or
  /// the number of cells of a unit would go below the position of one of
  /// its installed cells.
  cellBeyondCount,

  /// The level is no longer shipped by the installed application: there is
  /// no shipped value to go back to.
  notShipped,

  /// The notification was shown already: a cell, a limit and a day notify
  /// once (decision D40 (l)), so it is never scheduled again.
  shownAlready,

  /// The removal date of a cell would come before its installation date: a
  /// change of the cell of a position dated before the installation of the
  /// cell in place, a removal date before the installation, or an
  /// installation date corrected to after the removal.
  removalBeforeInstallation,

  /// Two cells of one position of a unit would be installed on the same day
  /// (decision D41 (b)): the life of a cell, from its installation to its
  /// removal, would overlap the life of another cell of that position. The
  /// day of a change belongs to both cells: the removal of one and the
  /// installation of the next on the same day do not overlap.
  cellsOverlap,

  /// The shipped level is not decided by its sheet, its limit or its cell
  /// type: its number is not edited (decision D40 (i): "A level that the
  /// sheet has not decided cannot be edited"; decisions D41 (d), D45 (h)).
  levelNotDecided,
}

/// A change was refused for a [Refusal] that a screen can explain; nothing
/// was written.
final class RefusalException extends LocalDatabaseException {
  /// A change refused for [refusal], said in [message].
  const RefusalException(this.refusal, super.message);

  /// Why it was refused.
  final Refusal refusal;

  @override
  String toString() => 'RefusalException(${refusal.name}): $message';
}

/// Why a database file is not opened (`openLocalDatabase`).
enum DatabaseFileProblem {
  /// The file is not a SQLite database.
  notADatabase,

  /// The file is a SQLite database that this application did not write: it
  /// is not empty and does not carry the identifier of this application.
  notThisApplication,

  /// The file was written by a version of the schema that this application
  /// does not know (a later version of the application).
  unknownSchemaVersion,

  /// The file is of a version of the schema that this application knows,
  /// but its tables, indexes, triggers or views are not those of that
  /// version (another tool changed them).
  schemaNotKept,
}

/// A database file was not opened, and nothing of this application was
/// written to it: it is left byte for byte as it was, with its `-wal`,
/// except a file left with a hot journal (a transaction that another tool
/// left half written in rollback journal mode), which SQLite rolls back
/// before the file is checked: its bytes change and its `-journal` goes,
/// its committed rows and its schema stay the same (docs/step-7/database.md,
/// "The file and its connection", which also says what SQLite may write in
/// a `-shm` that was already there). The file is never deleted, renamed or
/// created again.
final class DatabaseFileRefusedException extends LocalDatabaseException {
  /// A file refused for [problem]; [message] says it without any content of
  /// the file.
  const DatabaseFileRefusedException(this.problem, super.message);

  /// Why it was refused.
  final DatabaseFileProblem problem;

  @override
  String toString() =>
      'DatabaseFileRefusedException(${problem.name}): $message';
}

/// Any other failure of the database (the file cannot be opened, the disk is
/// full...). It keeps the type, the text and the stack of its cause as plain
/// values.
final class DatabaseFailureException extends LocalDatabaseException {
  /// A failure whose cause had the type [causeType].
  const DatabaseFailureException(
    this.causeType,
    super.message,
    this.causeStackTrace,
  );

  /// The name of the type of the cause.
  final String causeType;

  /// Where the cause was thrown.
  final StackTrace causeStackTrace;

  @override
  String toString() => 'DatabaseFailureException($causeType): $message';
}

/// Value equality over [_fields]: two values are equal when they have the
/// same type and the same fields. A set is compared as a set, a list as a
/// list.
mixin _ValueEquality {
  List<Object?> get _fields;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is _ValueEquality &&
          other.runtimeType == runtimeType &&
          _deepEquals(other._fields, _fields);

  @override
  int get hashCode => _deepHash(_fields);
}

bool _deepEquals(Object? a, Object? b) {
  if (a is Set && b is Set) {
    return a.length == b.length && a.every(b.contains);
  }
  if (a is List && b is List) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (!_deepEquals(a[i], b[i])) return false;
    }
    return true;
  }
  return a == b;
}

int _deepHash(Object? value) => switch (value) {
  final Set<Object?> set => Object.hashAllUnordered(set),
  final List<Object?> list => Object.hashAll(list.map(_deepHash)),
  _ => value.hashCode,
};

/// The number of [value] and its scale, so that 1.50 and 1.5 differ.
List<Object?> _decimal(ExactDecimal? value) => [value, value?.scale];

/// A model to add.
@immutable
class NewModel with _ValueEquality {
  /// A model with its allowed numbers of cells and its hardware options.
  /// The sets are copied: the model never changes. [name] is null only for a
  /// shipped model whose sheet leaves its name undecided.
  NewModel({
    required this.modelKey,
    required this.name,
    required this.origin,
    required Set<int> cellCounts,
    Set<String> hardwareOptions = const {},
  }) : cellCounts = Set.unmodifiable(cellCounts),
       hardwareOptions = Set.unmodifiable(hardwareOptions);

  /// The identifier of the model in its checklist file.
  final String modelKey;

  /// The name of the model, or null when its sheet leaves it undecided (a
  /// shipped model only).
  final String? name;

  /// Where the model comes from.
  final Origin origin;

  /// The numbers of cells a unit of this model may have.
  final Set<int> cellCounts;

  /// The identifiers of the hardware options of the model.
  final Set<String> hardwareOptions;

  @override
  List<Object?> get _fields => [
    modelKey,
    name,
    origin,
    cellCounts,
    hardwareOptions,
  ];
}

/// A stored model (plan, "Data model": Model).
@immutable
class ModelRow extends NewModel {
  /// Built by the database layer.
  ModelRow({
    required this.id,
    required super.modelKey,
    required super.name,
    required super.origin,
    required super.cellCounts,
    required super.hardwareOptions,
    required this.retired,
  });

  /// Its identifier.
  final int id;

  /// Whether it is a shipped model that the installed application no longer
  /// ships (docs/step-7/seeding.md).
  final bool retired;

  @override
  List<Object?> get _fields => [id, ...super._fields, retired];
}

/// A unit to add.
@immutable
class NewUnit with _ValueEquality {
  /// A unit of [modelId] with [cellCount] cells and [hardwareOptions]. The
  /// set is copied.
  NewUnit({
    required this.modelId,
    required this.name,
    required this.cellCount,
    Set<String> hardwareOptions = const {},
  }) : hardwareOptions = Set.unmodifiable(hardwareOptions);

  /// Its model.
  final int modelId;

  /// Its name.
  final String name;

  /// Its number of cells: one that its model allows.
  final int cellCount;

  /// The hardware options it is equipped with: options of its model.
  final Set<String> hardwareOptions;

  @override
  List<Object?> get _fields => [modelId, name, cellCount, hardwareOptions];
}

/// A stored unit.
@immutable
class UnitRow extends NewUnit {
  /// Built by the database layer.
  UnitRow({
    required this.id,
    required super.modelId,
    required super.name,
    required super.cellCount,
    required super.hardwareOptions,
    this.archivedOn,
  });

  /// Its identifier.
  final int id;

  /// The day the diver archived it, or null when it is not archived
  /// (decision D40 (d): it leaves the home screen, its history stays).
  final CalendarDate? archivedOn;

  /// Whether it is archived.
  bool get archived => archivedOn != null;

  @override
  List<Object?> get _fields => [id, ...super._fields, archivedOn];
}

/// A correction of a unit (decision D40 (f)): its name always; its number
/// of cells and its hardware options within what its model allows, and not
/// while a checklist is in progress on it. A field left null is not changed.
@immutable
class UnitCorrection with _ValueEquality {
  /// The correction; the set is copied.
  UnitCorrection({this.name, this.cellCount, Set<String>? hardwareOptions})
    : hardwareOptions = hardwareOptions == null
          ? null
          : Set.unmodifiable(hardwareOptions);

  /// The new name, or null to keep it.
  final String? name;

  /// The new number of cells, or null to keep it.
  final int? cellCount;

  /// The new hardware options (the whole set), or null to keep them.
  final Set<String>? hardwareOptions;

  @override
  List<Object?> get _fields => [name, cellCount, hardwareOptions];
}

/// The measurement system of the settings (REQUIREMENTS.md, "Platform and
/// distribution": "Units: a setting, Metric or Imperial.").
enum MeasurementSystem {
  /// Metric.
  metric('metric'),

  /// Imperial.
  imperial('imperial');

  const MeasurementSystem(this.storageName);

  /// The text stored in the database. Never change it.
  final String storageName;
}

/// The settings that belong to the diver's data, kept in the database so
/// that they travel with it (decision D40 (b)). A new database holds none:
/// every field is null until the diver writes it.
@immutable
class DiverSettings with _ValueEquality {
  /// Built by the database layer.
  const DiverSettings({
    this.diverName,
    this.chosenDefaultUnitId,
    this.measurementSystem,
  });

  /// The diver's name, or null when none is given (never empty).
  final String? diverName;

  /// The unit the diver chose as the default one, or null when none is
  /// chosen or the chosen one was deleted. The default unit itself follows
  /// the rule of decision D40 (c): `LocalDatabase.defaultUnit`.
  final int? chosenDefaultUnitId;

  /// Metric or Imperial; null while the diver has not chosen: REQUIREMENTS.md
  /// gives no default ("Units: a setting, Metric or Imperial.").
  final MeasurementSystem? measurementSystem;

  @override
  List<Object?> get _fields => [
    diverName,
    chosenDefaultUnitId,
    measurementSystem,
  ];
}

/// What a level of the cell types applies to (docs/step-7/seeding.md).
enum LevelScope {
  /// One cell type.
  type('type'),

  /// Every cell type.
  all('all'),

  /// A cell type that the sheet leaves undecided.
  undecided('undecided');

  const LevelScope(this.storageName);

  /// The text stored in the database. Never change it.
  final String storageName;
}

/// The limit of a level of the cell types, in one of the four forms that the
/// cell types file gives (docs/step-7/checklist-format.md, "The cell types
/// file"): the database stores it as the file says, and judges nothing.
@immutable
sealed class LevelLimit with _ValueEquality {
  const LevelLimit();
}

/// A bound: values beyond [value] on [side] raise [level].
final class BoundLevel extends LevelLimit {
  /// A bound.
  const BoundLevel({
    required this.level,
    required this.side,
    required this.numberRaisesLevel,
    required this.value,
    required this.unit,
  });

  /// The warning it raises.
  final WarningLevel level;

  /// Its side.
  final LimitSide side;

  /// Whether a value equal to [value] raises the level.
  final bool numberRaisesLevel;

  /// Its number.
  final ExactDecimal value;

  /// The unit of [value], as the cell types file writes it.
  final String unit;

  @override
  List<Object?> get _fields => [
    level,
    side,
    numberRaisesLevel,
    ..._decimal(value),
    unit,
  ];
}

/// A centre and a tolerance: values farther than [distance] from [centre]
/// raise [level].
final class ToleranceLevel extends LevelLimit {
  /// A tolerance.
  const ToleranceLevel({
    required this.level,
    required this.centre,
    required this.distance,
    required this.distanceRaisesLevel,
    required this.unit,
  });

  /// The warning it raises.
  final WarningLevel level;

  /// The centre.
  final ExactDecimal centre;

  /// The distance from the centre.
  final ExactDecimal distance;

  /// Whether a value exactly [distance] away raises the level.
  final bool distanceRaisesLevel;

  /// The unit of both numbers.
  final String unit;

  @override
  List<Object?> get _fields => [
    level,
    ..._decimal(centre),
    ..._decimal(distance),
    distanceRaisesLevel,
    unit,
  ];
}

/// The limit of a part of a worksheet definition: no number is copied, the
/// part holds it.
final class PartLevel extends LevelLimit {
  /// The limit of the part [partKey].
  const PartLevel(this.partKey);

  /// The identifier of the part in the cell types file.
  final String partKey;

  @override
  List<Object?> get _fields => [partKey];
}

/// A limit that the sheet leaves undecided, wholly or in part: no number is
/// stored.
final class UndecidedLevel extends LevelLimit {
  /// An undecided limit.
  const UndecidedLevel();

  @override
  List<Object?> get _fields => const [];
}

/// Whether [edit] is the decided limit [shipped] with other numbers only:
/// the same form (a bound or a tolerance), warning level, side, edges and
/// unit (decision D40 (i): "the level word, the side and the edge stay those
/// of the shipped level"; decision D41 (d)). False when [shipped] is the
/// limit of a part or undecided: such a level is not edited, and an edit of
/// it does not apply.
bool sameButTheNumbers(LevelLimit shipped, LevelLimit edit) =>
    switch ((shipped, edit)) {
      (final BoundLevel a, final BoundLevel b) =>
        a.level == b.level &&
            a.side == b.side &&
            a.numberRaisesLevel == b.numberRaisesLevel &&
            a.unit == b.unit,
      (final ToleranceLevel a, final ToleranceLevel b) =>
        a.level == b.level &&
            a.distanceRaisesLevel == b.distanceRaisesLevel &&
            a.unit == b.unit,
      _ => false,
    };

/// One level of the cell types (plan, "Data model": Cell type, "Each level
/// remembers whether it is the shipped value or was edited by the user").
@immutable
class CellTypeLevel with _ValueEquality {
  /// A level of [quantity] with [limit]; [scope] says what it applies to,
  /// [cellTypeId] the cell type when [scope] is [LevelScope.type]. [edited]
  /// tells whether the user changed it, [retired] whether the installed
  /// application no longer ships it.
  const CellTypeLevel({
    required this.levelKey,
    required this.scope,
    required this.quantity,
    required this.limit,
    this.cellTypeId,
    this.edited = false,
    this.retired = false,
    this.id,
  });

  /// Its identifier in the database, or null before it is stored.
  final int? id;

  /// The identifier of the level in the cell types file.
  final String levelKey;

  /// What it applies to.
  final LevelScope scope;

  /// The cell type it applies to, when [scope] is [LevelScope.type].
  final int? cellTypeId;

  /// What it judges, as the cell types file names it.
  final String quantity;

  /// Its limit.
  final LevelLimit limit;

  /// Whether the user edited it (false: it is the shipped value).
  final bool edited;

  /// Whether the installed application no longer ships it.
  final bool retired;

  @override
  List<Object?> get _fields => [
    id,
    levelKey,
    scope,
    cellTypeId,
    quantity,
    limit,
    edited,
    retired,
  ];
}

/// A stored cell type with its levels (plan, "Data model": Cell type).
@immutable
class CellTypeRow with _ValueEquality {
  /// Built by the database layer. The list is copied.
  CellTypeRow({
    required this.id,
    required this.typeKey,
    required this.technology,
    required this.retired,
    required List<CellTypeLevel> levels,
  }) : levels = List.unmodifiable(levels);

  /// Its identifier.
  final int id;

  /// The identifier of the type in the cell types file.
  final String typeKey;

  /// Galvanic or solid state; null when the sheet leaves it undecided.
  final CellTechnology? technology;

  /// Whether the installed application no longer ships it.
  final bool retired;

  /// The levels that apply to this type alone, in the order they were
  /// added.
  final List<CellTypeLevel> levels;

  @override
  List<Object?> get _fields => [id, typeKey, technology, retired, levels];
}

/// A cell to add (plan, "Data model": Cell). Both dates may be empty.
@immutable
class NewCell with _ValueEquality {
  /// A cell of [unitId] at [position], in the order of the dive computer.
  const NewCell({
    required this.unitId,
    required this.cellTypeId,
    required this.position,
    this.manufactureDate,
    this.installationDate,
  });

  /// Its unit.
  final int unitId;

  /// Its type.
  final int cellTypeId;

  /// Its position, from 1, in the order of the dive computer.
  final int position;

  /// Its manufacture date, or null when it has none.
  final ManufactureDate? manufactureDate;

  /// Its installation date, or null when it has none.
  final CalendarDate? installationDate;

  @override
  List<Object?> get _fields => [
    unitId,
    cellTypeId,
    position,
    manufactureDate,
    installationDate,
  ];
}

/// A stored cell.
@immutable
class CellRow extends NewCell {
  /// Built by the database layer.
  const CellRow({
    required this.id,
    required super.unitId,
    required super.cellTypeId,
    required super.position,
    required super.manufactureDate,
    required super.installationDate,
    required this.removalDate,
  });

  /// Its identifier: the identity of the cell.
  final int id;

  /// The date it was removed, or null while it is installed.
  final CalendarDate? removalDate;

  @override
  List<Object?> get _fields => [id, ...super._fields, removalDate];
}

/// Whether a remembered notification of a cell is scheduled or was shown
/// (decision D40 (l)).
enum NotificationState {
  /// Scheduled, not shown yet.
  scheduled('scheduled'),

  /// Shown: the same cell, limit and day never notify again.
  shown('shown');

  const NotificationState(this.storageName);

  /// The text stored in the database. Never change it.
  final String storageName;
}

/// What the application remembers of a notification of the age of a cell
/// (REQUIREMENTS.md, "Checklists": "The notification is sent once per cell
/// and per limit, when the month before the limit starts."): the cell, the
/// key of the level of its limit, the day the time before the limit starts,
/// and whether it is scheduled or was shown.
@immutable
class CellNotification with _ValueEquality {
  /// A notification of [cellId] for the level [levelKey], whose time before
  /// starts on [nearingStart].
  const CellNotification({
    required this.cellId,
    required this.levelKey,
    required this.nearingStart,
    required this.state,
    this.id,
  });

  /// The identifier of the entry, as the layer reads it back: never given
  /// to two entries, the same while the entry lives, between 1 and
  /// 1999999999, so that it is the number of the notification on Android
  /// (a 32-bit signed integer); 2000000000 and above are kept for the
  /// notifications that are not rows (decision D41 (f)). Null in what a caller gives to
  /// [LocalDatabase.rememberCellNotification], which returns it.
  final int? id;

  /// The cell.
  final int cellId;

  /// The key of the level of the limit, as the cell types file names it.
  final String levelKey;

  /// The day the time before the limit starts.
  final CalendarDate nearingStart;

  /// Scheduled, or shown.
  final NotificationState state;

  @override
  List<Object?> get _fields => [id, cellId, levelKey, nearingStart, state];
}

/// What a write of the layer changed, as [LocalDatabase.changes] announces
/// it once the write is kept (a write that fails announces nothing).
enum DataArea {
  /// The models and their lists (the seeding, a model or a list added).
  catalogue,

  /// A unit: added, corrected, archived, unarchived, deleted.
  units,

  /// The cells of a unit: added, corrected, removed, changed.
  cells,

  /// The levels of the cell types: added, edited, back to shipped, seeded.
  levels,

  /// The settings of the diver's data.
  settings,

  /// A run: started, completed, aborted, cancelled; its date or time
  /// changed. What a list of the runs shows changes (their number, their
  /// status, their order, their warnings).
  runs,

  /// What a run in progress holds, saved field by field: a text field, the
  /// state or the timer of a step, a value; and its date or time, which
  /// also changes [runs]. A field is saved at each change, a keystroke
  /// included (REQUIREMENTS.md: "every time a field is changed, we need to
  /// save the current state of the checklist"), so a reader that shows
  /// only lists of runs does not listen to it (the plan of the trip build,
  /// risk 5). A reader of what one run holds listens to both areas: the
  /// start and the closing of a run announce [runs] only.
  runContent,

  /// The remembered notifications of the cells.
  cellNotifications,
}

/// One kept write of the layer: the [areas] it changed, and the unit it is
/// about when it is about one unit ([unitId]; null otherwise).
@immutable
class DataChange with _ValueEquality {
  /// A change of [areas]; the set is copied.
  DataChange(Set<DataArea> areas, {this.unitId})
    : areas = Set.unmodifiable(areas);

  /// What changed.
  final Set<DataArea> areas;

  /// The unit whose rows changed, or null when the change is not about one
  /// unit.
  final int? unitId;

  @override
  List<Object?> get _fields => [areas, unitId];

  @override
  String toString() =>
      'DataChange(${[for (final a in areas) a.name].join(', ')}'
      '${unitId == null ? '' : ', unit $unitId'})';
}

/// A checklist definition to add (plan, "Data model": Checklist definition).
@immutable
class NewDefinition with _ValueEquality {
  /// A definition of [modelId]; [bodyJson] is the JSON text of the checklist
  /// file format, kept as it is given.
  const NewDefinition({
    required this.modelId,
    required this.definitionKey,
    required this.version,
    required this.kind,
    required this.origin,
    required this.bodyJson,
    this.altered = false,
    this.copiedFromId,
  });

  /// Its model.
  final int modelId;

  /// The identifier of the definition in its file.
  final String definitionKey;

  /// Our version of it.
  final String version;

  /// Checklist or reminder; null when the sheet of a shipped list leaves it
  /// undecided (such a list is never run).
  final DefinitionKind? kind;

  /// Where it comes from.
  final Origin origin;

  /// Whether the user altered a shipped definition to make it.
  final bool altered;

  /// The definition it was copied from, if any.
  final int? copiedFromId;

  /// The definition, as JSON text.
  final String bodyJson;

  @override
  List<Object?> get _fields => [
    modelId,
    definitionKey,
    version,
    kind,
    origin,
    altered,
    copiedFromId,
    bodyJson,
  ];
}

/// A stored checklist definition.
@immutable
class DefinitionRow extends NewDefinition {
  /// Built by the database layer.
  const DefinitionRow({
    required this.id,
    required super.modelId,
    required super.definitionKey,
    required super.version,
    required super.kind,
    required super.origin,
    required super.bodyJson,
    required super.altered,
    required super.copiedFromId,
    required this.retired,
  });

  /// Its identifier.
  final int id;

  /// Whether it is a shipped list, or a version of one, that the installed
  /// application no longer ships (docs/step-7/seeding.md).
  final bool retired;

  @override
  List<Object?> get _fields => [id, ...super._fields, retired];
}

/// A run to start (plan, "Data model": Run). Neither the frozen copy of its
/// checklist, nor the key of its list, nor its altered mark is given: they
/// are copied from its definition when it starts (default P26 of the plan:
/// "a run in progress finishes on the version it started with"). The frozen
/// copies of the cell types file and of the application texts file are
/// given by the caller (docs/step-7/seeding.md, "What a run freezes").
@immutable
class NewRun with _ValueEquality {
  /// A run of [definitionId] on [unitId]; [cellTypesJson] and
  /// [appTextsJson] are the frozen copies of the cell types file and of the
  /// application texts file, taken when the run starts, so that it can
  /// always be completed or aborted and read from its own row.
  const NewRun({
    required this.unitId,
    required this.definitionId,
    required this.date,
    required this.origin,
    required this.cellTypesJson,
    required this.appTextsJson,
    this.time,
    this.diverName,
    this.startedAt,
  });

  /// Its unit.
  final int unitId;

  /// Its definition: a checklist of the model of the unit.
  final int definitionId;

  /// Its date.
  final CalendarDate date;

  /// Its time of day, if known.
  final ClockTime? time;

  /// The moment it is started, written in the column `started_at`: the
  /// instant from which the caller took [date] and [time], so that the date
  /// written at the start and the day of the start come from ONE reading of
  /// the clock and cannot differ (review of round B of his answers of
  /// 2026-12-25, S1; `RunsRepository.startAt`). Null: the clock of the
  /// layer, read when the row is written, as before.
  final DateTime? startedAt;

  /// How it is entered.
  final RunOrigin origin;

  /// The diver's name, if known. An empty name is stored as nothing (NULL),
  /// as null is.
  final String? diverName;

  /// The frozen copy of the cell types file it is judged with, as JSON text,
  /// taken when the run starts: the levels as they applied, those the user
  /// edited marked as edited, the worksheet definitions and the general
  /// rules.
  final String cellTypesJson;

  /// The frozen copy of the application texts file, as JSON text, taken
  /// when the run starts.
  final String appTextsJson;

  @override
  List<Object?> get _fields => [
    unitId,
    definitionId,
    date,
    time,
    origin,
    diverName,
    cellTypesJson,
    appTextsJson,
    startedAt?.toUtc(),
  ];
}

/// A check of the run that [LocalDatabase.startRun] is about to keep, given
/// the row as the database holds it, in the transaction that starts it: it
/// throws to refuse the run, and nothing of it is then kept.
typedef RunCheck = void Function(RunRow run);

/// What a run holds when it closes, read by [LocalDatabase.completeRun] and
/// [LocalDatabase.abortRun] in the transaction that closes it: the run, its
/// answers, its values, and the cells of its unit (removed ones included: a
/// run dated in the past has values about them).
@immutable
class RunAtClosing with _ValueEquality {
  /// Built by the database layer; the lists are copied.
  RunAtClosing({
    required this.run,
    required List<AnswerRow> answers,
    required List<AnswerValueRow> values,
    required List<CellRow> cells,
  }) : answers = List.unmodifiable(answers),
       values = List.unmodifiable(values),
       cells = List.unmodifiable(cells);

  /// The run: in progress when it closes; as the file holds it in a
  /// snapshot (`RunSnapshot`, run_reads.dart).
  final RunRow run;

  /// Its answers.
  final List<AnswerRow> answers;

  /// Its values.
  final List<AnswerValueRow> values;

  /// The cells of its unit.
  final List<CellRow> cells;

  @override
  List<Object?> get _fields => [run, answers, values, cells];
}

/// The warnings to record when a run closes, given what it holds as the
/// transaction that closes it reads it (docs/step-7/database.md, "Closing a
/// run with its warnings"). Synchronous: it runs inside that transaction, so
/// what it judges is exactly what is closed and hashed. What it throws
/// stops the closing, and nothing of it is kept. Every warning it gives must
/// be of that run ([NewWarning.runId]).
typedef ClosingWarnings = List<NewWarning> Function(RunAtClosing run);

/// A stored run.
@immutable
class RunRow with _ValueEquality {
  /// Built by the database layer.
  RunRow({
    required this.id,
    required this.unitId,
    required this.definitionId,
    required this.definitionKey,
    required this.status,
    required this.abortReason,
    required this.date,
    required this.time,
    required this.diverName,
    required this.origin,
    required this.notes,
    required this.location,
    required this.buddy,
    required this.definitionJson,
    required this.cellTypesJson,
    required this.appTextsJson,
    required this.altered,
    required this.definitionOrigin,
    required this.unitCellCount,
    required Set<String> unitHardwareOptions,
    required this.contentHash,
    required this.contentHashForm,
    required this.startedAt,
    required this.lastChangedAt,
  }) : unitHardwareOptions = Set.unmodifiable(unitHardwareOptions);

  /// Its identifier.
  final int id;

  /// Its unit.
  final int unitId;

  /// Its definition.
  final int definitionId;

  /// The key of its list in [definitionJson], copied from the definition
  /// when the run started.
  final String definitionKey;

  /// Its status.
  final RunStatus status;

  /// The reason given for an abort, if any.
  final String? abortReason;

  /// Its date.
  final CalendarDate date;

  /// Its time of day, if known.
  final ClockTime? time;

  /// The diver's name, if known.
  final String? diverName;

  /// How it was entered.
  final RunOrigin origin;

  /// The free notes.
  final String? notes;

  /// The dive location.
  final String? location;

  /// The dive buddy.
  final String? buddy;

  /// The frozen copy of the definition: its body when the run started.
  final String definitionJson;

  /// The frozen copy of the cell types file, taken when the run started.
  final String cellTypesJson;

  /// The frozen copy of the application texts file, taken when the run
  /// started.
  final String appTextsJson;

  /// Whether its definition was altered by the user from a shipped one,
  /// copied from the definition when the run started.
  final bool altered;

  /// Where its definition comes from (shipped, created, imported), copied
  /// from the definition when the run started. A recorded warning of this
  /// run says through it that its limit came from a created or an imported
  /// checklist.
  final Origin definitionOrigin;

  /// The number of cells of its unit when it started: the millivolt blanks
  /// of the run, whatever the unit has since.
  final int unitCellCount;

  /// The hardware options of its unit when it started: the steps that depend
  /// on hardware, whatever the unit has since.
  final Set<String> unitHardwareOptions;

  /// The SHA-256 of its content, computed by the database when it was
  /// completed or aborted (null while it is in progress).
  final String? contentHash;

  /// The version of the canonical form [contentHash] was computed on.
  final int? contentHashForm;

  /// When it was started, in UTC.
  final DateTime startedAt;

  /// When it was last changed, in UTC.
  final DateTime lastChangedAt;

  @override
  List<Object?> get _fields => [
    id,
    unitId,
    definitionId,
    definitionKey,
    status,
    abortReason,
    date,
    time,
    diverName,
    origin,
    notes,
    location,
    buddy,
    definitionJson,
    cellTypesJson,
    appTextsJson,
    altered,
    definitionOrigin,
    unitCellCount,
    unitHardwareOptions,
    contentHash,
    contentHashForm,
    startedAt,
    lastChangedAt,
  ];
}

/// The answer to one step of a run.
@immutable
class AnswerRow with _ValueEquality {
  /// Built by the database layer.
  const AnswerRow({
    required this.id,
    required this.runId,
    required this.stepKey,
    required this.state,
    required this.timerStartedAt,
    required this.held,
  });

  /// Its identifier.
  final int id;

  /// Its run.
  final int runId;

  /// The identifier of the step in the frozen definition.
  final String stepKey;

  /// Its state.
  final StepState state;

  /// When the timer of the step started, in UTC, if it did.
  final DateTime? timerStartedAt;

  /// The time the test was really held, if recorded.
  final Duration? held;

  @override
  List<Object?> get _fields => [
    id,
    runId,
    stepKey,
    state,
    timerStartedAt,
    held,
  ];
}

/// What a value is about: a cell, a battery, or neither.
@immutable
sealed class ValueSubject {
  const ValueSubject();
}

/// A value about no cell and no battery.
final class NoSubject extends ValueSubject {
  /// The only value about nothing in particular.
  const NoSubject();

  @override
  bool operator ==(Object other) => other is NoSubject;

  @override
  int get hashCode => 0;

  @override
  String toString() => 'NoSubject()';
}

/// A value about the cell [cellId] (plan, "Data model": "A value points to
/// the cell, not to its position"). The cell is one of the unit of the run.
final class CellSubject extends ValueSubject {
  /// A value about [cellId].
  const CellSubject(this.cellId);

  /// The cell.
  final int cellId;

  @override
  bool operator ==(Object other) =>
      other is CellSubject && other.cellId == cellId;

  @override
  int get hashCode => cellId.hashCode;

  @override
  String toString() => 'CellSubject($cellId)';
}

/// A value about the battery named [name] (REQUIREMENTS.md: "A battery has
/// no identity: a series of voltages per battery of the unit is enough.").
final class BatterySubject extends ValueSubject {
  /// A value about the battery [name].
  const BatterySubject(this.name);

  /// The name of the battery on the unit.
  final String name;

  @override
  bool operator ==(Object other) =>
      other is BatterySubject && other.name == name;

  @override
  int get hashCode => name.hashCode;

  @override
  String toString() => 'BatterySubject($name)';
}

/// What a value about a cell keeps of that cell, as it was when the value
/// was written: the cell may be corrected later (milestone M4), and the past
/// record must not change with it.
@immutable
class CellAtWriting with _ValueEquality {
  /// Built by the database layer.
  const CellAtWriting({
    required this.position,
    required this.typeKey,
    required this.technology,
  });

  /// Its position, in the order of the dive computer.
  final int position;

  /// The key of its type, as in the frozen copy of the cell-type levels.
  final String typeKey;

  /// The kind of its type.
  final CellTechnology technology;

  @override
  List<Object?> get _fields => [position, typeKey, technology];
}

/// One value of an answer.
@immutable
class AnswerValueRow with _ValueEquality {
  /// Built by the database layer.
  const AnswerValueRow({
    required this.id,
    required this.runId,
    required this.answerId,
    required this.stepKey,
    required this.valueKey,
    required this.subject,
    required this.number,
    required this.text,
    this.cellAtWriting,
  });

  /// Its identifier.
  final int id;

  /// Its run.
  final int runId;

  /// Its answer.
  final int answerId;

  /// The step of its answer.
  final String stepKey;

  /// The identifier of the value in the step.
  final String valueKey;

  /// What it is about.
  final ValueSubject subject;

  /// Its number, exactly as stored, scale included.
  final ExactDecimal? number;

  /// Its text (a choice, a date, a text answer, or the text being typed).
  final String? text;

  /// For a value about a cell, that cell as it was when the value was last
  /// written; null otherwise.
  final CellAtWriting? cellAtWriting;

  @override
  List<Object?> get _fields => [
    id,
    runId,
    answerId,
    stepKey,
    valueKey,
    subject,
    ..._decimal(number),
    text,
    cellAtWriting,
  ];
}

/// The limit a recorded warning was judged with (plan, "Data model":
/// Recorded warning: "the limit applied"): a bound (its [side], its [value],
/// whether that number itself raises the level) or a centre and a tolerance
/// (the centre in [value], the [distance], whether a value exactly that far
/// raises the level), never both: the database refuses a [distance] beside a
/// [side] or [numberRaisesLevel], and a [distance] without its centre.
@immutable
class AppliedLimit with _ValueEquality {
  /// A limit; any part of it may be unknown.
  const AppliedLimit({
    this.limitKey,
    this.side,
    this.value,
    this.unit,
    this.numberRaisesLevel,
    this.distance,
    this.distanceRaisesLevel,
    this.source,
    this.editedByUser = false,
  });

  /// The identifier of the limit in the definition or the cell-type file.
  final String? limitKey;

  /// The side of a bound.
  final LimitSide? side;

  /// Its number: the bound, or the centre of a tolerance.
  final ExactDecimal? value;

  /// The unit of [value] and [distance], as the file format writes it.
  final String? unit;

  /// Whether a value equal to the bound [value] raises the level.
  final bool? numberRaisesLevel;

  /// The distance of a tolerance from its centre [value].
  final ExactDecimal? distance;

  /// Whether a value exactly [distance] away from the centre raises the
  /// level.
  final bool? distanceRaisesLevel;

  /// The kind of its source, as the file format writes it.
  final String? source;

  /// Whether the user had edited it.
  final bool editedByUser;

  @override
  List<Object?> get _fields => [
    limitKey,
    side,
    ..._decimal(value),
    unit,
    numberRaisesLevel,
    ..._decimal(distance),
    distanceRaisesLevel,
    source,
    editedByUser,
  ];
}

/// A warning to record.
@immutable
class NewWarning with _ValueEquality {
  /// A warning of [level] in [runId], about a step, a value, or the run.
  const NewWarning({
    required this.runId,
    required this.level,
    required this.cause,
    this.answerId,
    this.answerValueId,
    this.limit = const AppliedLimit(),
  });

  /// Its run.
  final int runId;

  /// The answer it is about, if any: one of its run.
  final int? answerId;

  /// The value it is about, if any: one of its run.
  final int? answerValueId;

  /// Its level.
  final WarningLevel level;

  /// The identifier of its cause, as the rules name it.
  final String cause;

  /// The limit applied.
  final AppliedLimit limit;

  @override
  List<Object?> get _fields => [
    runId,
    answerId,
    answerValueId,
    level,
    cause,
    limit,
  ];
}

/// A recorded warning.
@immutable
class WarningRow extends NewWarning {
  /// Built by the database layer.
  const WarningRow({
    required this.id,
    required super.runId,
    required super.level,
    required super.cause,
    required super.answerId,
    required super.answerValueId,
    required super.limit,
  });

  /// Its identifier.
  final int id;

  @override
  List<Object?> get _fields => [id, ...super._fields];
}

/// One value of the series of a battery.
@immutable
class BatteryValue with _ValueEquality {
  /// Built by the database layer.
  const BatteryValue({
    required this.runId,
    required this.status,
    required this.date,
    required this.time,
    required this.stepKey,
    required this.valueKey,
    required this.value,
  });

  /// The run it was recorded in.
  final int runId;

  /// The status of that run: completed or aborted.
  final RunStatus status;

  /// The date of that run.
  final CalendarDate date;

  /// The time of that run, if known.
  final ClockTime? time;

  /// The step it was recorded at.
  final String stepKey;

  /// The value of the step.
  final String valueKey;

  /// The value.
  final ExactDecimal value;

  @override
  List<Object?> get _fields => [
    runId,
    status,
    date,
    time,
    stepKey,
    valueKey,
    ..._decimal(value),
  ];
}

/// A completed or aborted run whose stored hash does not match its content.
@immutable
class RunHashMismatch with _ValueEquality {
  /// Built by the database layer.
  const RunHashMismatch({
    required this.runId,
    required this.storedHash,
    required this.storedForm,
    required this.computedHash,
  });

  /// The run.
  final int runId;

  /// The hash it holds (null if it was removed behind the triggers).
  final String? storedHash;

  /// The version of the canonical form it holds.
  final int? storedForm;

  /// The hash of its content today, on the form [storedForm]; null when that
  /// form is unknown to this version of the application or the content
  /// cannot be read.
  final String? computedHash;

  @override
  List<Object?> get _fields => [runId, storedHash, storedForm, computedHash];
}

/// What [LocalDatabase.verifyClosedRunHashes] found.
@immutable
class RunHashReport with _ValueEquality {
  /// Built by the database layer. The list is copied.
  RunHashReport({
    required this.checkedRuns,
    required List<RunHashMismatch> mismatches,
  }) : mismatches = List.unmodifiable(mismatches);

  /// How many completed and aborted runs were checked.
  final int checkedRuns;

  /// The runs whose hash does not match, by identifier.
  final List<RunHashMismatch> mismatches;

  @override
  List<Object?> get _fields => [checkedRuns, mismatches];
}

/// A shipped model, as the seeding writes it (docs/step-7/seeding.md).
@immutable
class ShippedModelRow with _ValueEquality {
  /// The model [modelKey]; the sets are copied.
  ShippedModelRow({
    required this.modelKey,
    required this.name,
    required Set<int> cellCounts,
    required Set<String> hardwareOptions,
  }) : cellCounts = Set.unmodifiable(cellCounts),
       hardwareOptions = Set.unmodifiable(hardwareOptions);

  /// The identifier of the model in its file.
  final String modelKey;

  /// Its name in the default language of its file, or null when undecided.
  final String? name;

  /// The numbers of cells it allows (empty when undecided).
  final Set<int> cellCounts;

  /// The identifiers of its hardware options.
  final Set<String> hardwareOptions;

  @override
  List<Object?> get _fields => [modelKey, name, cellCounts, hardwareOptions];
}

/// A shipped list of a model, as the seeding writes it.
@immutable
class ShippedDefinitionRow with _ValueEquality {
  /// The list [definitionKey], version [version], of the model [modelKey].
  const ShippedDefinitionRow({
    required this.modelKey,
    required this.definitionKey,
    required this.version,
    required this.kind,
    required this.bodyJson,
  });

  /// The model it belongs to.
  final String modelKey;

  /// The identifier of the list in its file.
  final String definitionKey;

  /// Our version of the list.
  final String version;

  /// Checklist or reminder; null when undecided.
  final DefinitionKind? kind;

  /// The text of the model file that holds it, exactly as shipped.
  final String bodyJson;

  @override
  List<Object?> get _fields => [
    modelKey,
    definitionKey,
    version,
    kind,
    bodyJson,
  ];
}

/// A shipped cell type, as the seeding writes it.
@immutable
class ShippedCellTypeRow with _ValueEquality {
  /// The cell type [typeKey].
  const ShippedCellTypeRow({required this.typeKey, required this.technology});

  /// The identifier of the type in the cell types file.
  final String typeKey;

  /// Galvanic or solid state; null when undecided.
  final CellTechnology? technology;

  @override
  List<Object?> get _fields => [typeKey, technology];
}

/// A shipped level of the cell types, as the seeding writes it.
@immutable
class ShippedLevelRow with _ValueEquality {
  /// The level [levelKey]; [cellTypeKey] is the cell type when [scope] is
  /// [LevelScope.type], and null otherwise.
  const ShippedLevelRow({
    required this.levelKey,
    required this.scope,
    required this.cellTypeKey,
    required this.quantity,
    required this.limit,
  });

  /// The identifier of the level in the cell types file.
  final String levelKey;

  /// What it applies to.
  final LevelScope scope;

  /// The identifier of its cell type, for [LevelScope.type].
  final String? cellTypeKey;

  /// What it judges.
  final String quantity;

  /// Its limit, as shipped.
  final LevelLimit limit;

  @override
  List<Object?> get _fields => [levelKey, scope, cellTypeKey, quantity, limit];
}

/// Everything shipped that the database holds, as the installed application
/// ships it: what the seeding writes over the shipped rows at every start.
@immutable
class ShippedContentRows with _ValueEquality {
  /// The rows; the lists are copied.
  ShippedContentRows({
    required List<ShippedModelRow> models,
    required List<ShippedDefinitionRow> definitions,
    required List<ShippedCellTypeRow> cellTypes,
    required List<ShippedLevelRow> levels,
  }) : models = List.unmodifiable(models),
       definitions = List.unmodifiable(definitions),
       cellTypes = List.unmodifiable(cellTypes),
       levels = List.unmodifiable(levels);

  /// The models.
  final List<ShippedModelRow> models;

  /// Their lists.
  final List<ShippedDefinitionRow> definitions;

  /// The cell types.
  final List<ShippedCellTypeRow> cellTypes;

  /// The levels of the cell types.
  final List<ShippedLevelRow> levels;

  @override
  List<Object?> get _fields => [models, definitions, cellTypes, levels];
}

/// What [LocalDatabase.writeShippedContent] changed: how many rows it
/// inserted, updated and deleted. A second start with the same files
/// changes nothing.
@immutable
class ShippedWriteReport with _ValueEquality {
  /// Built by the database layer.
  const ShippedWriteReport({
    required this.inserted,
    required this.updated,
    required this.deleted,
  });

  /// Rows inserted.
  final int inserted;

  /// Rows updated.
  final int updated;

  /// Rows deleted (numbers of cells and hardware options of a model that no
  /// unit uses and that the model no longer allows).
  final int deleted;

  /// Whether nothing was written.
  bool get isEmpty => inserted == 0 && updated == 0 && deleted == 0;

  @override
  List<Object?> get _fields => [inserted, updated, deleted];
}

/// The SQLite library of the connection, read from SQLite itself.
@immutable
class DatabaseEngine with _ValueEquality {
  /// Built by the database layer; the list is copied.
  DatabaseEngine({
    required this.version,
    required this.versionNumber,
    required this.sourceId,
    required List<String> compileOptions,
  }) : compileOptions = List.unmodifiable(compileOptions);

  /// `sqlite_version()`, for example 3.54.1.
  final String version;

  /// The same as one number, for example 3054001.
  final int versionNumber;

  /// `sqlite_source_id()`: the date and the hash of its sources.
  final String sourceId;

  /// `PRAGMA compile_options`.
  final List<String> compileOptions;

  @override
  List<Object?> get _fields => [
    version,
    versionNumber,
    sourceId,
    compileOptions,
  ];
}

/// The settings of the connection, read back from SQLite.
@immutable
class ConnectionSettings with _ValueEquality {
  /// Built by the database layer.
  const ConnectionSettings({
    required this.journalMode,
    required this.synchronous,
    required this.foreignKeys,
    required this.recursiveTriggers,
  });

  /// `PRAGMA journal_mode`.
  final String journalMode;

  /// `PRAGMA synchronous`, as a number (2 is FULL).
  final int synchronous;

  /// `PRAGMA foreign_keys`.
  final bool foreignKeys;

  /// `PRAGMA recursive_triggers`.
  final bool recursiveTriggers;

  @override
  List<Object?> get _fields => [
    journalMode,
    synchronous,
    foreignKeys,
    recursiveTriggers,
  ];
}

/// The local database. See the library comment.
///
/// Every method throws a [LocalDatabaseException] when the database fails:
/// [DatabaseFailureException] for a failure that no rule of the schema
/// explains. What else each method throws is said on it. A method given the
/// identifier of a row that does not exist throws a [StateError] where it
/// says so; a number that does not fit the database is an [ArgumentError],
/// thrown before anything is written.
///
/// Every text that a method writes (a key, a name, a JSON text, a step or a
/// value key, a battery name, a text of a run or of a value, a cause, a
/// reason...) is stored and read back exactly as it is given, or refused
/// (one exception: an empty diver's name, location or buddy of a run is
/// stored as nothing, [saveRunText] and [NewRun.diverName]): a
/// text that holds half of a character (a lone UTF-16 surrogate, which UTF-8
/// cannot encode and SQLite would store as U+FFFD), or that starts with
/// U+FEFF (which SQLite stores but Dart's UTF-8 decoder drops when the text
/// is read back), is an [ArgumentError], thrown before anything is written,
/// so that what a diver typed is never silently changed. The error does not
/// hold the text.
abstract interface class LocalDatabase {
  /// Adds a model with its numbers of cells and hardware options. Throws a
  /// [ConstraintViolationException] for a key that exists already
  /// ([ConstraintKind.unique]; [ConstraintKind.rule] when a run points to
  /// the model of that key) or a number of cells below 1
  /// ([ConstraintKind.check]).
  Future<int> addModel(NewModel model);

  /// The model [id], with its numbers of cells and options, or null.
  Future<ModelRow?> model(int id);

  /// Every model, by identifier.
  Future<List<ModelRow>> models();

  /// Adds a unit with its hardware options. Throws a
  /// [ConstraintViolationException]: [ConstraintKind.foreignKey] for a model
  /// that does not exist, a number of cells that its model does not allow,
  /// or an option that is not one of its model; [ConstraintKind.retired] for
  /// a model that the installed application no longer ships;
  /// [ConstraintKind.check] for an empty name.
  Future<int> addUnit(NewUnit unit);

  /// The unit [id], or null.
  Future<UnitRow?> unit(int id);

  /// Every unit, by identifier.
  Future<List<UnitRow>> units();

  /// Corrects the unit [unitId] in one transaction (decision D40 (f)): its
  /// name always; its number of cells and its hardware options within what
  /// its model allows, the number never below the position of one of its
  /// installed cells. A field of [correction] left null is kept. Throws a
  /// [StateError] when there is no such unit; a [RefusalException]:
  /// [Refusal.runInProgress] when the number of cells or the options change
  /// while a checklist is in progress on the unit, [Refusal.cellBeyondCount]
  /// for a number of cells below the position of an installed cell; a
  /// [ConstraintViolationException]: [ConstraintKind.foreignKey] for a
  /// number of cells or an option that its model does not allow,
  /// [ConstraintKind.check] for an empty name. Nothing is then written. A
  /// run keeps its own copies of the number of cells and of the options.
  Future<void> correctUnit(int unitId, UnitCorrection correction);

  /// Deletes the unit [unitId], on which no checklist was ever started or
  /// recorded, with its cells, its hardware options, its archive mark and
  /// the notifications remembered for its cells, in one transaction; when
  /// it was the default unit chosen in the settings, none is chosen any
  /// more (decision D40 (d)). Throws a [StateError] when there is no such
  /// unit; a [RefusalException]: [Refusal.runInProgress] when a checklist
  /// is in progress on it, whatever its other checklists (decisions D41 (n)
  /// and D42 (a): it is completed or cancelled first; archiving is refused
  /// too while it is in progress), else [Refusal.recordedRuns] when a
  /// completed or aborted run points to it (such a unit is archived).
  Future<void> deleteUnit(int unitId);

  /// Archives the unit [unitId] on [date] (decision D40 (d)): it leaves the
  /// home screen, its history stays, no run starts on it. Archiving it
  /// again keeps the first date. Throws a [StateError] when there is no
  /// such unit; a [RefusalException] ([Refusal.runInProgress]) while a
  /// checklist is in progress on it.
  Future<void> archiveUnit(int unitId, CalendarDate date);

  /// Takes the unit [unitId] out of the archive. Throws a [StateError] when
  /// there is no such unit.
  Future<void> unarchiveUnit(int unitId);

  /// The default unit (REQUIREMENTS.md, "Checklists": "its owned CCR units
  /// and default one (if only one unit is owned it is the default one)"),
  /// by the rule of decision D40 (c), among the units that are not
  /// archived: the only one when there is one; else the one the diver chose
  /// ([chooseDefaultUnit]); when none is chosen, or the chosen one is
  /// archived, the unit created first (the smallest identifier). Null when
  /// every unit is archived or there is none.
  Future<UnitRow?> defaultUnit();

  /// Records the diver's choice of the default unit, or none when [unitId]
  /// is null. Throws a [StateError] when there is no such unit; a
  /// [RefusalException] ([Refusal.archivedUnit]) for an archived unit.
  Future<void> chooseDefaultUnit(int? unitId);

  /// The settings of the diver's data; every field null in a new database.
  Future<DiverSettings> diverSettings();

  /// Records the diver's name; an empty [name] is stored as none, as null
  /// is.
  Future<void> setDiverName(String? name);

  /// Records Metric or Imperial.
  Future<void> setMeasurementSystem(MeasurementSystem system);

  /// Adds a cell type with its levels, which apply to it alone (their
  /// [CellTypeLevel.scope] and [CellTypeLevel.cellTypeId] are not read).
  /// Throws a [ConstraintViolationException] for a key used twice
  /// ([ConstraintKind.unique]; [ConstraintKind.rule] when a cell or a value
  /// points to the type of that key), and for an empty unit of a level
  /// ([ConstraintKind.check]).
  Future<int> addCellType({
    required String typeKey,
    required CellTechnology? technology,
    required List<CellTypeLevel> levels,
  });

  /// Every cell type with the levels that apply to it alone, by identifier.
  /// A level that the user edited stands at the place the edit was made
  /// for, which may no longer be the place of the shipped level
  /// (docs/step-7/seeding.md, "Which read judges a value").
  Future<List<CellTypeRow>> cellTypes();

  /// The levels that apply to the cell type [cellTypeId] alone; an edited
  /// level at the place the edit was made for, as [cellTypes] says.
  Future<List<CellTypeLevel>> levelsOf(int cellTypeId);

  /// Every level of the cell types, whatever it applies to, by identifier,
  /// those that are retired included.
  Future<List<CellTypeLevel>> levels();

  /// The levels of the cell types that the installed application ships now,
  /// by identifier: [levels] without the retired ones. A level that the user
  /// edited holds the edit at the place it was made for (what it applies
  /// to, its cell type, its quantity), which may no longer be the place of
  /// the shipped level; the edit applies to a run only while it is valid for
  /// the level as shipped (docs/step-7/seeding.md, "Which read judges a
  /// value").
  Future<List<CellTypeLevel>> currentLevels();

  /// Gives the level [levelId] the limit [limit], a bound or a tolerance,
  /// marked as edited by the user: the seeding keeps it (the plan,
  /// "Upgrades": "The user's edits of levels are kept, as edits"). Only its
  /// NUMBER changes (decision D40 (i)), and it is compared with the SHIPPED
  /// level, [shipped] (its place and its limit as the installed application
  /// ships them), never with the row as stored, which may hold an earlier
  /// edit (decision D41 (d)): [limit] must be of the form of the shipped
  /// limit, with its warning level, its side, whether its number (or its
  /// distance) raises the level, and its unit. A level that the sheet left
  /// undecided, its limit or its cell type (decision D45 (h)), and the limit
  /// of a part of a worksheet definition, are not edited. The edit is made for the shipped place (what the level applies
  /// to, its cell type, its quantity), which the seeding then leaves as it
  /// is; it applies to a run only while the shipped level at that place is
  /// decided with the warning level, the side, the edge and the unit of the
  /// edit (`editApplies` of lib/data/seeding). A run keeps the levels it
  /// started with (decision D40 (h)): an edit applies from the next run.
  ///
  /// Throws a [StateError] when there is no such level; a
  /// [RefusalException] ([Refusal.levelNotDecided]) when the shipped limit,
  /// or the cell type it applies to, is undecided; an [ArgumentError], before anything is written, when
  /// [shipped] is not of that level (another key) or of a cell type that the
  /// database does not hold, for a limit that is not a bound or a tolerance,
  /// a shipped limit that is the limit of a part, a limit that differs from
  /// the shipped one in anything but its numbers, a level of a quantity that
  /// the file format does not know, a unit that is not one of the quantity
  /// of the level (docs/step-7/checklist-format.md, "The cell types file"),
  /// and a number that the file format cannot write (a sign, or more
  /// characters or digits than the format allows), so that every edit can be
  /// frozen in a run.
  Future<void> editLevel(
    int levelId,
    LevelLimit limit, {
    required ShippedLevelRow shipped,
  });

  /// Puts the level [levelId] back to its shipped value, [shipped] (its
  /// place and its limit as the installed application ships them), not
  /// edited: the seeding then treats it as never edited. Throws a
  /// [StateError] when there is no such level; an [ArgumentError] when
  /// [shipped] is not of that level (another key).
  Future<void> resetLevel(int levelId, ShippedLevelRow shipped);

  /// Adds a cell, installed. Throws a [RefusalException]:
  /// [Refusal.runInProgress] while a checklist is in progress on the unit
  /// (decision D41 (a): which cell is installed at a position does not
  /// change under a run), [Refusal.secondInstalledCell] when a cell is
  /// installed at that position, [Refusal.cellsOverlap] when another cell of
  /// that position was installed on its installation date or after it
  /// (decision D41 (b)); a [ConstraintViolationException]: for a unit or a
  /// type that does not exist ([ConstraintKind.foreignKey]), a position the
  /// unit does not have ([ConstraintKind.rule]), a date that does not exist
  /// ([ConstraintKind.check]). Nothing is then written.
  Future<int> addCell(NewCell cell);

  /// Records that the cell [cellId] was removed on [date], or corrects its
  /// removal date. Throws a [StateError] when there is no such cell; a
  /// [RefusalException]: [Refusal.runInProgress] while a checklist is in
  /// progress on its unit (decision D41 (a)),
  /// [Refusal.removalBeforeInstallation] for a date before its
  /// installation, [Refusal.cellsOverlap] when the cell would then be
  /// installed on a day that another cell of its position was installed
  /// (decision D41 (b)). Nothing is then written.
  Future<void> setCellRemovalDate(int cellId, CalendarDate date);

  /// The cells of the unit [unitId], by position, then oldest first.
  Future<List<CellRow>> cellsOf(int unitId);

  /// The cell [cellId], or null.
  Future<CellRow?> cell(int cellId);

  /// Corrects the cell [cellId] in one transaction (decision D40 (f)): its
  /// dates always, given here whole ([manufactureDate] and
  /// [installationDate], null for none); its type and its position only
  /// while no value of a run points to it and no checklist is in progress
  /// on its unit. Its removal date is not changed here. A run keeps the
  /// copy of the position and the type that each of its values holds.
  ///
  /// Throws a [StateError] when there is no such cell; a
  /// [RefusalException]: [Refusal.valuesPointToCell] or
  /// [Refusal.runInProgress] when its type or its position would change,
  /// [Refusal.runInProgress] when its installation date would change whether
  /// it is installed at the date of a checklist in progress on its unit (as
  /// [cellsInstalledAt] reads it: a reading typed would be hidden; decision
  /// D68 (d)), [Refusal.cellBeyondCount] for a position beyond the number of cells of
  /// its unit, [Refusal.secondInstalledCell] for a position where another
  /// cell is installed, [Refusal.removalBeforeInstallation] for an
  /// installation date after its removal date, [Refusal.cellsOverlap] when
  /// the cell would be installed on a day that another cell of that position
  /// was installed and that it did not share with it before (decision D41
  /// (b): a correction that leaves an overlap already in the file as it was,
  /// or makes it smaller, is kept); a [ConstraintViolationException]
  /// ([ConstraintKind.foreignKey]) for a type that does not exist. Nothing is
  /// then written.
  Future<void> correctCell(
    int cellId, {
    required int cellTypeId,
    required int position,
    required ManufactureDate? manufactureDate,
    required CalendarDate? installationDate,
  });

  /// Clears the removal date of the cell [cellId], typed by mistake: it is
  /// installed again. Throws a [StateError] when there is no such cell; a
  /// [RefusalException]: [Refusal.runInProgress] while a checklist is in
  /// progress on its unit, [Refusal.secondInstalledCell] when another cell
  /// is installed at its position, [Refusal.cellBeyondCount] when its
  /// position is beyond the number of cells of its unit now,
  /// [Refusal.cellsOverlap] when another cell of its position was installed
  /// after its removal (decision D41 (b)).
  Future<void> clearCellRemovalDate(int cellId);

  /// Changes the cell at [position] of the unit [unitId], in one
  /// transaction (decision D40 (e); REQUIREMENTS.md, "Checklists": "the user
  /// need to have the ability to tell the application that it changed the
  /// O2 cells (this sets the change date to now)"): every cell installed
  /// there gets the removal date [date], and a new cell of [cellTypeId],
  /// with [manufactureDate], is installed there on [date], the same day.
  /// With no cell installed at the position, the new cell is installed and
  /// nothing is removed. Returns the identifier of the new cell.
  ///
  /// Not while a checklist is in progress on the unit: which cell is
  /// installed at a position does not change under a run, so that two
  /// values of one run never belong to two cells of one position because of
  /// a change made during it (the rule of decision D40 (f) for the type and
  /// the position of a cell, applied to a change of cell).
  ///
  /// Throws a [StateError] when there is no such unit; a
  /// [RefusalException]: [Refusal.cellBeyondCount] for a position that
  /// the unit does not have, [Refusal.runInProgress] while a checklist is
  /// in progress on the unit, [Refusal.removalBeforeInstallation] for a
  /// date before the installation of the cell in place,
  /// [Refusal.cellsOverlap] for a date on which a cell of that position,
  /// removed since, was still installed (decision D41 (b)); a
  /// [ConstraintViolationException] ([ConstraintKind.foreignKey]) for a type
  /// that does not exist. Nothing is then written. Changed twice on one day,
  /// the cell of the first change is installed and removed that day: it was
  /// installed on no day, and overlaps nothing.
  Future<int> changeCell(
    int unitId,
    int position, {
    required int cellTypeId,
    required CalendarDate date,
    ManufactureDate? manufactureDate,
  });

  /// Deletes the cell [cellId], entered by mistake (decisions D44 (ac) and
  /// D45 (i)), with the notifications remembered for it, in one
  /// transaction. A mistaken change of cell is undone by deleting the new
  /// cell and clearing the removal date of the old one
  /// ([clearCellRemovalDate]).
  ///
  /// Throws a [StateError] when there is no such cell; a
  /// [RefusalException]: [Refusal.runInProgress] while a checklist is in
  /// progress on its unit (which cell is installed at a position does not
  /// change under a run, decision D41 (a)), else [Refusal.valuesPointToCell]
  /// when a value of a run, whatever its state, points to it (a completed or
  /// aborted run never changes). Nothing is then written. Not refused on an
  /// archived unit, as a change of cell is not (decision D42 (e)).
  ///
  /// No row of a run changes: a run holds a cell only in its values, and
  /// none points to a cell that is deleted. The numbers of its remembered
  /// notifications may still be pending on the phone: the caller deletes
  /// through the scheduler of the cell reminders, which cancels them once
  /// the deletion is kept (decision D45 (o)).
  Future<void> deleteCell(int cellId);

  /// The cells of the unit [unitId] installed on [date], by position, then
  /// oldest first: installed on or before [date] (or with no installation
  /// date), and not removed on or before it. Several cells at one position
  /// are all given: a file of version 1 may hold two installed cells, or two
  /// cells whose lives overlap, at one position; and a file of any version
  /// may hold a cell without an installation date beside a cell dated
  /// before its removal (below).
  ///
  /// Present behaviour, not decided (question R8 of
  /// docs/step-7/questions-for-arnaud.md, decision D41 (c)): on the day of a
  /// change, the new cell is given, not the cell removed that day. Present
  /// behaviour, not decided either (question R2, decisions D41 (c) and D42
  /// (b)): a cell without an installation date counts as installed at every
  /// date before its removal, and the overlap rule (D41 (b)) compares only
  /// cells that both have an installation date. So the writes of version 2
  /// too can put two cells at one position on one date: an undated cell
  /// removed on 2026-01-01, then a cell added at its position installed on
  /// 2025-01-01, are both given on 2025-06-01. Milestone M5 settles it
  /// before it maps the positions of a past checklist to cells.
  Future<List<CellRow>> cellsInstalledAt(int unitId, CalendarDate date);

  /// How many completed or aborted runs dated before [date] hold a value
  /// of the cell [cellId] (decision D40 (g): said before a corrected
  /// installation date is saved).
  Future<int> closedRunsWithValuesOfCellBefore(int cellId, CalendarDate date);

  /// Adds a checklist definition. Throws a [ConstraintViolationException]:
  /// for a model that does not exist ([ConstraintKind.foreignKey]), a body
  /// that is not JSON ([ConstraintKind.check]), a key and version that exist
  /// already for its origin ([ConstraintKind.unique]; [ConstraintKind.rule]
  /// when a run points to the definition of that key).
  Future<int> addDefinition(NewDefinition definition);

  /// The definition [id], or null.
  Future<DefinitionRow?> definition(int id);

  /// The definitions of the model [modelId], checklists and reminders, by
  /// identifier.
  Future<List<DefinitionRow>> definitionsOf(int modelId);

  /// Starts a run, in progress, with the copies of what it shows of its
  /// definition (its body, the altered mark, the origin) and of its unit (the
  /// number of cells, the hardware options), taken here from those rows,
  /// never from the caller; the copies of the cell types file and of the
  /// application texts file are the caller's ([NewRun.cellTypesJson],
  /// [NewRun.appTextsJson]). [check], when given, is run on the row as the
  /// database holds it, before the transaction that starts the run ends:
  /// what it throws refuses the run, and nothing of it is kept. The
  /// application starts a run only through `RunStarter`
  /// (lib/data/repositories), which builds the copies and checks that the
  /// row decodes (docs/step-7/seeding.md, "What a run freezes").
  ///
  /// Throws a [RunAlreadyInProgressException] when another run is in
  /// progress; a [StateError] when the definition or the unit does not
  /// exist; a [RefusalException] ([Refusal.archivedUnit]) for an archived
  /// unit; a [ConstraintViolationException]: [ConstraintKind.retired] for a
  /// definition that the installed application no longer ships,
  /// [ConstraintKind.rule] for a definition that is a reminder or of another
  /// model than the unit's, and when rows that a run deleted behind the
  /// triggers left are under the key the new run would take (it never takes
  /// them over).
  Future<int> startRun(NewRun run, {RunCheck? check});

  /// The run [id], or null.
  Future<RunRow?> run(int id);

  /// The runs of the unit [unitId], whatever their status, oldest first (by
  /// date, time, then identifier).
  Future<List<RunRow>> runsOf(int unitId);

  /// The run in progress, or null.
  Future<RunRow?> runInProgress();

  /// The run [runId] as the file holds it now, in one read transaction:
  /// the run with its frozen copies, its answers, its values, the cells of
  /// its unit (removed ones included) and the cells installed at the date of
  /// the run ([RunSnapshot]); null when there is no such run. Whatever its
  /// status. It writes nothing and announces nothing. What a screen judges
  /// from it (`judgementInputOf` and `completionInputOf` of
  /// lib/data/repositories/run_closer.dart) is what the closing would judge
  /// on the same state of the file.
  Future<RunSnapshot?> runSnapshot(int runId);

  /// The runs of the unit [unitId], whatever their status, newest first (by
  /// date, then time, a run with no time after those of its day that have
  /// one, then the latest started), each without its frozen copies (no
  /// column of a frozen copy is read), with the number of warnings it has
  /// recorded at each level ([RunSummary]). One read transaction.
  Future<List<RunSummary>> runSummariesOf(int unitId);

  /// Saves one text field of a run in progress. An empty [text] given for
  /// the diver's name, the location or the buddy is stored as nothing
  /// (NULL), as null is, so that a screen that clears one of these fields
  /// is never refused; the notes are stored as given. Throws a
  /// [ClosedRunException] for a completed or aborted run, a [StateError]
  /// when there is no such run.
  Future<void> saveRunText(int runId, RunTextField field, String? text);

  /// Saves the date and the time of a run in progress. Throws as
  /// [saveRunText].
  ///
  /// In the same `UPDATE`, when [date] differs from the date stored, the
  /// origin of the run becomes what [RunOrigin.ofRunInProgress] gives from
  /// [date] and the moment the run was started, read in the local time of
  /// the phone now: a run dated an earlier day than the day it was started
  /// is "a past checklist typed by hand" (REQUIREMENTS.md, line 172; his
  /// answer "a" to FU8), any other is run in the application. A save of the
  /// time alone, [date] equal to the date stored, keeps the origin stored
  /// (review of round B of his answers of 2026-12-25, S2). A
  /// [RunOrigin.scanned] run keeps its origin (the import of a scanned sheet
  /// is not built).
  Future<void> saveRunDateTime(int runId, CalendarDate date, ClockTime? time);

  /// Saves the state of one step: one transaction. Throws as [saveRunText].
  Future<void> saveStepState(int runId, String stepKey, StepState state);

  /// Saves the timer of one step: when it started and the time held. One
  /// transaction. Throws as [saveRunText].
  Future<void> saveStepTimer(
    int runId,
    String stepKey, {
    required DateTime? startedAt,
    required Duration? held,
  });

  /// Saves one value of one step: one transaction. A step not answered yet
  /// gets its answer, not answered. Returns the identifier of the value.
  /// Throws as [saveRunText]; also a [ConstraintViolationException] for a
  /// cell that does not exist ([ConstraintKind.foreignKey]), a cell of
  /// another unit, or a cell at a position beyond the number of cells that
  /// the run froze when it started ([ConstraintKind.rule]); nothing is then
  /// written.
  Future<int> saveValue(
    int runId,
    String stepKey,
    String valueKey, {
    ValueSubject subject = const NoSubject(),
    ExactDecimal? number,
    String? text,
  });

  /// Records a warning in a run in progress, for the tests of this layer
  /// only: the application records the warnings of a run when it closes it
  /// ([completeRun], [abortRun] with their `warnings`), so that a value
  /// being typed never leaves a warning and nothing is ever withdrawn
  /// (docs/step-7/database.md, "Closing a run with its warnings"); a test
  /// refuses any other caller in `lib/`. Throws as [saveRunText]. A
  /// warning that points to an answer or a value of a completed or aborted
  /// run is refused by immutability: a [ClosedRunException], although the
  /// run written to is in progress. A [ConstraintViolationException]
  /// ([ConstraintKind.foreignKey]) for an answer or a value that does not
  /// exist. Nothing is then written.
  Future<int> recordWarning(NewWarning warning);

  /// Marks the run as completed, with the steps of [skipped] recorded as
  /// skipped and its [warnings]: in one transaction, the run is marked as
  /// changed (refused for a closed run) and read ([RunAtClosing]);
  /// [skipped] is called on it, and each step it names is recorded as
  /// skipped (its answer created, or written over when it is not answered;
  /// an [ArgumentError] named `skipped`, before anything of it is written,
  /// for a key whose answer is passed, failed or skipped already, or named
  /// twice); the run is read again, so that [warnings] judges the run as it
  /// is closed; [warnings] is called on it, each warning it gives is
  /// written, and only then is the hash of the content
  /// computed (the warnings are part of it), never given by the caller, and
  /// read back in that transaction: a run closed here always matches its
  /// hash (docs/step-7/database.md, "The hash of a closed run"). Warnings
  /// already recorded on the run stay; those of [warnings] are added. The
  /// application closes a run only through `RunCloser`
  /// (lib/data/repositories), which gives the warnings of the rules; a test
  /// refuses any other caller in `lib/`. Without [warnings], no warning is
  /// written (the tests of this layer); without [skipped], no step is
  /// recorded as skipped.
  ///
  /// Throws as [saveRunText]; an [ArgumentError] for a warning of another
  /// run, a step that cannot be recorded as skipped, or a text that cannot
  /// be stored; what [skipped] and [warnings] throw, as it was thrown; a
  /// [StateError] if the database does not hold what was hashed. In every
  /// case nothing is written: the run stays in progress as it was, with no
  /// step skipped and no warning of this closing.
  Future<void> completeRun(
    int runId, {
    ClosingWarnings? warnings,
    ClosingSkips? skipped,
  });

  /// Marks the run as aborted, with an optional reason and its [warnings],
  /// as [completeRun] does; a step left unanswered stays as it is (no step
  /// is recorded as skipped: REQUIREMENTS.md records as skipped an optional
  /// step left unanswered "when the checklist is completed"). Throws as
  /// [completeRun]; an [ArgumentError]
  /// named `reason` for a reason that cannot be stored, before anything is
  /// written and before [warnings] is called.
  ///
  /// [emptyValues], when given, is called on the run as the transaction
  /// reads it, before [warnings], with the cells of its unit installed at
  /// its date and the cell types: each value it gives is stored with no
  /// number and no text, about its cell (its answer created not answered
  /// when the step has none, the position and the type of the cell copied
  /// as for any value about a cell), and the run is read again, so that
  /// [warnings] judges it with them (docs/step-7/rules.md, 2.8: the age of a
  /// cell in an abort before any reading). An [ArgumentError] named
  /// `emptyValues`, before any of them is written, for a value named twice,
  /// a value that the run already holds (an empty value never writes over a
  /// value), or a key that cannot be stored; what the database refuses (a
  /// cell of another unit, a cell whose type has no kind) fails the abort
  /// as any write does. In every such case nothing is written.
  Future<void> abortRun(
    int runId, {
    required String? reason,
    ClosingWarnings? warnings,
    ClosingEmptyValues? emptyValues,
  });

  /// Cancels a run in progress: it is deleted with everything in it, in one
  /// transaction. Throws as [saveRunText].
  Future<void> cancelRun(int runId);

  /// The answers of a run.
  Future<List<AnswerRow>> answersOf(int runId);

  /// The values of a run.
  Future<List<AnswerValueRow>> valuesOf(int runId);

  /// The warnings of a run.
  Future<List<WarningRow>> warningsOf(int runId);

  /// The values recorded for the battery [name] of the unit [unitId] in its
  /// completed and aborted runs, oldest first.
  Future<List<BatteryValue>> batteryValues(int unitId, String name);

  /// Remembers [notification] (decision D40 (l)): its cell, its level and
  /// its day are one entry, written over with its state; its
  /// [CellNotification.id] is not read. Returns the identifier of the
  /// entry, the same when it is written over ([CellNotification.id]). Throws a
  /// [RefusalException] ([Refusal.shownAlready]) to schedule an entry that
  /// was shown: the same three never notify twice; a
  /// [ConstraintViolationException] ([ConstraintKind.foreignKey]) for a
  /// cell that does not exist.
  Future<int> rememberCellNotification(CellNotification notification);

  /// The notifications remembered for the cell [cellId], scheduled and
  /// shown, by level and day. What is pending is what is scheduled.
  Future<List<CellNotification>> cellNotificationsOf(int cellId);

  /// Every remembered notification, by cell, level and day.
  Future<List<CellNotification>> cellNotifications();

  /// Forgets the notifications of the cell [cellId] that are scheduled and
  /// not shown, those of the level [levelKey] only when it is given (a cell
  /// that is changed loses its pending notifications: decision D40 (l)).
  /// What was shown is kept, so that it never notifies again. Returns how
  /// many were forgotten.
  Future<int> forgetScheduledCellNotifications(int cellId, {String? levelKey});

  /// Every kept write of this layer, once it is kept: what it changed
  /// ([DataChange]). A write that fails announces nothing. A screen listens
  /// to it and reads again what it shows. Only the writes of this
  /// connection are announced.
  Stream<DataChange> changes();

  /// Checks the hash of the completed or aborted run [runId] against its
  /// content: null when it matches, else what differs. Changes nothing. A
  /// run that says it is in progress but holds a hash or its form (a closed
  /// run set back behind the triggers) is checked too. A run whose content
  /// cannot be read (bytes that are not UTF-8, a frozen copy that is not
  /// what it must be) is a mismatch with no computed hash, never an error.
  /// Throws a [StateError] when there is no such run, or when it is in
  /// progress with no hash; a [LocalDatabaseException] only for a failure of
  /// the database itself.
  Future<RunHashMismatch?> verifyRunHash(int runId);

  /// Checks the hash of every run that [verifyRunHash] checks: how many were
  /// checked, and those that do not match. A run that cannot be read is one
  /// mismatch, and the others are still checked. Changes nothing.
  Future<RunHashReport> verifyClosedRunHashes();

  /// Writes [rows], the shipped content of the installed application, over
  /// what the database holds of shipped content, in one transaction: all of
  /// it is written, or nothing (docs/step-7/seeding.md). Only what differs
  /// is written, by `INSERT` of a new row or `UPDATE` of an existing one,
  /// never by `REPLACE`, an upsert or `INSERT OR IGNORE`; a level that the
  /// user edited keeps its edit and the place it was made for (only
  /// `retired` follows [rows]); a shipped row that [rows] no longer holds
  /// is kept and marked retired; a number of cells or a hardware option
  /// that a model no longer allows is deleted only when no unit uses it.
  /// Throws a [StateError] when a model of the user holds the key of a
  /// shipped model, and what the rules of the schema throw (a
  /// [ConstraintViolationException] when a list that a run points to would
  /// change its kind without a new version).
  Future<ShippedWriteReport> writeShippedContent(ShippedContentRows rows);

  /// The SQLite library of the connection: its version and its compile
  /// options.
  Future<DatabaseEngine> databaseEngine();

  /// The settings of the connection, read from SQLite.
  Future<ConnectionSettings> connectionSettings();

  /// Closes the database.
  Future<void> close();
}
