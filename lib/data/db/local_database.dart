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
  /// The sets are copied: the model never changes.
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

  /// The name of the model.
  final String name;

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
  });

  /// Its identifier.
  final int id;

  @override
  List<Object?> get _fields => [id, ...super._fields];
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
  });

  /// Its identifier.
  final int id;

  @override
  List<Object?> get _fields => [id, ...super._fields];
}

/// One level of a cell type (plan, "Data model": Cell type).
@immutable
class CellTypeLevel with _ValueEquality {
  /// A level; [edited] tells whether the user changed it.
  const CellTypeLevel({
    required this.levelKey,
    required this.factor,
    required this.side,
    required this.level,
    required this.value,
    required this.unit,
    required this.numberRaisesLevel,
    this.edited = false,
    this.id,
  });

  /// Its identifier in the database, or null before it is stored.
  final int? id;

  /// The identifier of the level in the cell-type file.
  final String levelKey;

  /// What the level is about, as the cell-type file names it.
  final String factor;

  /// Its side.
  final LimitSide side;

  /// The warning it raises.
  final WarningLevel level;

  /// Its number.
  final ExactDecimal value;

  /// The unit of [value], as the cell-type file writes it.
  final String unit;

  /// Whether a value equal to [value] raises the level.
  final bool numberRaisesLevel;

  /// Whether the user edited it (false: it is the shipped value).
  final bool edited;

  @override
  List<Object?> get _fields => [
    id,
    levelKey,
    factor,
    side,
    level,
    ..._decimal(value),
    unit,
    numberRaisesLevel,
    edited,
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
    required List<CellTypeLevel> levels,
  }) : levels = List.unmodifiable(levels);

  /// Its identifier.
  final int id;

  /// The identifier of the type in the cell-type file.
  final String typeKey;

  /// Galvanic or solid state.
  final CellTechnology technology;

  /// Its levels, in the order they were added.
  final List<CellTypeLevel> levels;

  @override
  List<Object?> get _fields => [id, typeKey, technology, levels];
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

  /// Checklist or reminder.
  final DefinitionKind kind;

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
  });

  /// Its identifier.
  final int id;

  @override
  List<Object?> get _fields => [id, ...super._fields];
}

/// A run to start (plan, "Data model": Run). Neither the frozen copy of its
/// checklist nor its altered mark is given: both are copied from its
/// definition when it starts (default P26 of the plan: "a run in progress
/// finishes on the version it started with").
@immutable
class NewRun with _ValueEquality {
  /// A run of [definitionId] on [unitId]; [cellTypesJson] is the frozen copy
  /// of the cell-type levels, taken when the run starts, so that it can
  /// always be completed or aborted.
  const NewRun({
    required this.unitId,
    required this.definitionId,
    required this.date,
    required this.origin,
    required this.cellTypesJson,
    this.time,
    this.diverName,
  });

  /// Its unit.
  final int unitId;

  /// Its definition: a checklist of the model of the unit.
  final int definitionId;

  /// Its date.
  final CalendarDate date;

  /// Its time of day, if known.
  final ClockTime? time;

  /// How it is entered.
  final RunOrigin origin;

  /// The diver's name, if known.
  final String? diverName;

  /// The frozen copy of the cell-type levels it is judged with, as JSON text
  /// (an empty array when its checklist has none), taken when the run
  /// starts.
  final String cellTypesJson;

  @override
  List<Object?> get _fields => [
    unitId,
    definitionId,
    date,
    time,
    origin,
    diverName,
    cellTypesJson,
  ];
}

/// A stored run.
@immutable
class RunRow with _ValueEquality {
  /// Built by the database layer.
  RunRow({
    required this.id,
    required this.unitId,
    required this.definitionId,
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

  /// The frozen copy of the cell-type levels, taken when the run started.
  final String cellTypesJson;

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
/// Recorded warning).
@immutable
class AppliedLimit with _ValueEquality {
  /// A limit; any part of it may be unknown.
  const AppliedLimit({
    this.limitKey,
    this.side,
    this.value,
    this.unit,
    this.numberRaisesLevel,
    this.source,
    this.editedByUser = false,
  });

  /// The identifier of the limit in the definition or the cell-type file.
  final String? limitKey;

  /// Its side.
  final LimitSide? side;

  /// Its number.
  final ExactDecimal? value;

  /// The unit of [value], as the file format writes it.
  final String? unit;

  /// Whether a value equal to [value] raises the level.
  final bool? numberRaisesLevel;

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
/// reason...) is stored and read back exactly as it is given, or refused: a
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
  /// [ConstraintViolationException] ([ConstraintKind.foreignKey]) for a model
  /// that does not exist, a number of cells that its model does not allow,
  /// or an option that is not one of its model.
  Future<int> addUnit(NewUnit unit);

  /// The unit [id], or null.
  Future<UnitRow?> unit(int id);

  /// Every unit, by identifier.
  Future<List<UnitRow>> units();

  /// Adds a cell type with its levels. Throws a
  /// [ConstraintViolationException] for a key used twice
  /// ([ConstraintKind.unique]).
  Future<int> addCellType({
    required String typeKey,
    required CellTechnology technology,
    required List<CellTypeLevel> levels,
  });

  /// Every cell type with its levels, by identifier.
  Future<List<CellTypeRow>> cellTypes();

  /// The levels of the cell type [cellTypeId].
  Future<List<CellTypeLevel>> levelsOf(int cellTypeId);

  /// Gives the level [levelId] the number [value], marked as edited. Throws
  /// a [StateError] when there is no such level.
  Future<void> editLevel(int levelId, ExactDecimal value);

  /// Adds a cell. Throws a [ConstraintViolationException]: for a unit or a
  /// type that does not exist ([ConstraintKind.foreignKey]), a position the
  /// unit does not have ([ConstraintKind.rule]), a date that does not exist
  /// ([ConstraintKind.check]).
  Future<int> addCell(NewCell cell);

  /// Records that the cell [cellId] was removed on [date]. Throws a
  /// [StateError] when there is no such cell, a
  /// [ConstraintViolationException] ([ConstraintKind.check]) for a date
  /// before its installation.
  Future<void> setCellRemovalDate(int cellId, CalendarDate date);

  /// The cells of the unit [unitId], by position, then oldest first.
  Future<List<CellRow>> cellsOf(int unitId);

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
  /// never from the caller; the copy of the cell-type levels is the
  /// caller's ([NewRun.cellTypesJson]). Throws a [RunAlreadyInProgressException] when another
  /// run is in progress; a [StateError] when the definition or the unit does
  /// not exist; a [ConstraintViolationException] ([ConstraintKind.rule]) for
  /// a definition that is a reminder or of another model than the unit's,
  /// and when rows that a run deleted behind the triggers left are under the
  /// key the new run would take (it never takes them over).
  Future<int> startRun(NewRun run);

  /// The run [id], or null.
  Future<RunRow?> run(int id);

  /// The runs of the unit [unitId], whatever their status, oldest first (by
  /// date, time, then identifier).
  Future<List<RunRow>> runsOf(int unitId);

  /// The run in progress, or null.
  Future<RunRow?> runInProgress();

  /// Saves one text field of a run in progress. Throws a
  /// [ClosedRunException] for a completed or aborted run, a [StateError]
  /// when there is no such run.
  Future<void> saveRunText(int runId, RunTextField field, String? text);

  /// Saves the date and the time of a run in progress. Throws as
  /// [saveRunText].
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

  /// Records a warning in a run in progress. Throws as [saveRunText]. A
  /// warning that points to an answer or a value of a completed or aborted
  /// run is refused by immutability: a [ClosedRunException], although the
  /// run written to is in progress. A [ConstraintViolationException]
  /// ([ConstraintKind.foreignKey]) for an answer or a value that does not
  /// exist. Nothing is then written.
  Future<int> recordWarning(NewWarning warning);

  /// Marks the run as completed. The hash of its content is computed here,
  /// in the transaction that closes it, never given by the caller, and read
  /// back in that transaction: a run closed here always matches its hash
  /// (docs/step-7/database.md, "The hash of a closed run"). Throws as
  /// [saveRunText]; a [StateError] if the database does not hold what was
  /// hashed, and the run then stays in progress.
  Future<void> completeRun(int runId);

  /// Marks the run as aborted, with an optional reason; its hash is computed
  /// as by [completeRun]. Throws as [completeRun].
  Future<void> abortRun(int runId, {required String? reason});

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

  /// The settings of the connection, read from SQLite.
  Future<ConnectionSettings> connectionSettings();

  /// Closes the database.
  Future<void> close();
}
