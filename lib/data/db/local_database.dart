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
  solidState('solid_state');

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

/// A write was refused because the run is completed or aborted.
class ClosedRunException implements Exception {
  /// Wraps the [cause] reported by the database.
  const ClosedRunException(this.cause);

  /// The error of the database.
  final Object cause;

  @override
  String toString() => 'ClosedRunException: $cause';
}

/// A model to add.
@immutable
class NewModel {
  /// A model with its allowed numbers of cells and its hardware options.
  const NewModel({
    required this.modelKey,
    required this.name,
    required this.origin,
    required this.cellCounts,
    this.hardwareOptions = const {},
  });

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
}

/// A unit to add.
@immutable
class NewUnit {
  /// A unit of [modelId] with [cellCount] cells and [hardwareOptions].
  const NewUnit({
    required this.modelId,
    required this.name,
    required this.cellCount,
    this.hardwareOptions = const {},
  });

  /// Its model.
  final int modelId;

  /// Its name.
  final String name;

  /// Its number of cells: one that its model allows.
  final int cellCount;

  /// The hardware options it is equipped with: options of its model.
  final Set<String> hardwareOptions;
}

/// A stored unit.
@immutable
class UnitRow {
  /// Built by the database layer.
  const UnitRow({
    required this.id,
    required this.modelId,
    required this.name,
    required this.cellCount,
    required this.hardwareOptions,
  });

  /// Its identifier.
  final int id;

  /// Its model.
  final int modelId;

  /// Its name.
  final String name;

  /// Its number of cells.
  final int cellCount;

  /// The hardware options it is equipped with.
  final Set<String> hardwareOptions;
}

/// One level of a cell type (plan, "Data model": Cell type).
@immutable
class CellTypeLevel {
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

  /// The unit of [value].
  final String unit;

  /// Whether a value equal to [value] raises the level.
  final bool numberRaisesLevel;

  /// Whether the user edited it (false: it is the shipped value).
  final bool edited;

  @override
  bool operator ==(Object other) =>
      other is CellTypeLevel &&
      other.id == id &&
      other.levelKey == levelKey &&
      other.factor == factor &&
      other.side == side &&
      other.level == level &&
      other.value == value &&
      other.value.scale == value.scale &&
      other.unit == unit &&
      other.numberRaisesLevel == numberRaisesLevel &&
      other.edited == edited;

  @override
  int get hashCode => Object.hash(
    id,
    levelKey,
    factor,
    side,
    level,
    value,
    unit,
    numberRaisesLevel,
    edited,
  );
}

/// A cell to add (plan, "Data model": Cell). Both dates may be empty.
@immutable
class NewCell {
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
}

/// A stored cell.
@immutable
class CellRow {
  /// Built by the database layer.
  const CellRow({
    required this.id,
    required this.unitId,
    required this.cellTypeId,
    required this.position,
    required this.manufactureDate,
    required this.installationDate,
    required this.removalDate,
  });

  /// Its identifier: the identity of the cell.
  final int id;

  /// Its unit.
  final int unitId;

  /// Its type.
  final int cellTypeId;

  /// Its position.
  final int position;

  /// Its manufacture date, or null.
  final ManufactureDate? manufactureDate;

  /// Its installation date, or null.
  final CalendarDate? installationDate;

  /// The date it was removed, or null while it is installed.
  final CalendarDate? removalDate;
}

/// A checklist definition to add (plan, "Data model": Checklist definition).
@immutable
class NewDefinition {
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
}

/// A run to start (plan, "Data model": Run).
@immutable
class NewRun {
  /// A run of [definitionId] on [unitId]; [definitionJson] is the frozen copy
  /// of the definition, and [cellTypesJson] that of the cell types, if given.
  const NewRun({
    required this.unitId,
    required this.definitionId,
    required this.date,
    required this.origin,
    required this.definitionJson,
    this.time,
    this.diverName,
    this.cellTypesJson,
    this.altered = false,
  });

  /// Its unit.
  final int unitId;

  /// Its definition.
  final int definitionId;

  /// Its date.
  final CalendarDate date;

  /// Its time of day, if known.
  final ClockTime? time;

  /// How it is entered.
  final RunOrigin origin;

  /// The diver's name, if known.
  final String? diverName;

  /// The frozen copy of the definition it is run with.
  final String definitionJson;

  /// The frozen copy of the cell-type levels it is judged with, if any.
  final String? cellTypesJson;

  /// Whether its definition was altered by the user from a shipped one.
  final bool altered;
}

/// A stored run.
@immutable
class RunRow {
  /// Built by the database layer.
  const RunRow({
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
    required this.contentHash,
    required this.startedAt,
    required this.lastChangedAt,
  });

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

  /// The frozen copy of the definition.
  final String definitionJson;

  /// The frozen copy of the cell-type levels, if any.
  final String? cellTypesJson;

  /// Whether its definition was altered by the user from a shipped one.
  final bool altered;

  /// The hash of its content, given when it was completed or aborted.
  final String? contentHash;

  /// When it was started, in UTC.
  final DateTime startedAt;

  /// When it was last changed, in UTC.
  final DateTime lastChangedAt;
}

/// The answer to one step of a run.
@immutable
class AnswerRow {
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
/// the cell, not to its position").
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

/// One value of an answer.
@immutable
class AnswerValueRow {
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
}

/// The limit a recorded warning was judged with (plan, "Data model":
/// Recorded warning).
@immutable
class AppliedLimit {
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

  /// The unit of [value].
  final String? unit;

  /// Whether a value equal to [value] raises the level.
  final bool? numberRaisesLevel;

  /// Where it came from, as the definition or the cell-type file names it.
  final String? source;

  /// Whether the user had edited it.
  final bool editedByUser;
}

/// A warning to record.
@immutable
class NewWarning {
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

  /// The answer it is about, if any.
  final int? answerId;

  /// The value it is about, if any.
  final int? answerValueId;

  /// Its level.
  final WarningLevel level;

  /// The identifier of its cause, as the rules name it.
  final String cause;

  /// The limit applied.
  final AppliedLimit limit;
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
}

/// One value of the series of a battery.
@immutable
class BatteryValue {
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

  /// The status of that run.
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
}

/// The settings of the connection, read back from SQLite.
@immutable
class ConnectionSettings {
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
}

/// The local database. See the library comment.
abstract interface class LocalDatabase {
  /// Adds a model with its numbers of cells and hardware options.
  Future<int> addModel(NewModel model);

  /// Adds a unit with its hardware options.
  Future<int> addUnit(NewUnit unit);

  /// The unit [id], or null.
  Future<UnitRow?> unit(int id);

  /// Adds a cell type with its levels.
  Future<int> addCellType({
    required String typeKey,
    required CellTechnology technology,
    required List<CellTypeLevel> levels,
  });

  /// The levels of the cell type [cellTypeId].
  Future<List<CellTypeLevel>> levelsOf(int cellTypeId);

  /// Gives the level [levelId] the number [value], marked as edited.
  Future<void> editLevel(int levelId, ExactDecimal value);

  /// Adds a cell.
  Future<int> addCell(NewCell cell);

  /// Records that the cell [cellId] was removed on [date].
  Future<void> setCellRemovalDate(int cellId, CalendarDate date);

  /// The cells of the unit [unitId], by position, then oldest first.
  Future<List<CellRow>> cellsOf(int unitId);

  /// Adds a checklist definition.
  Future<int> addDefinition(NewDefinition definition);

  /// The definition [id], or null.
  Future<DefinitionRow?> definition(int id);

  /// Starts a run, in progress. Throws if another run is in progress.
  Future<int> startRun(NewRun run);

  /// The run [id], or null.
  Future<RunRow?> run(int id);

  /// The run in progress, or null.
  Future<RunRow?> runInProgress();

  /// Saves one text field of a run in progress.
  Future<void> saveRunText(int runId, RunTextField field, String? text);

  /// Saves the date and the time of a run in progress.
  Future<void> saveRunDateTime(int runId, CalendarDate date, ClockTime? time);

  /// Saves the state of one step: one transaction.
  Future<void> saveStepState(int runId, String stepKey, StepState state);

  /// Saves the timer of one step: when it started and the time held. One
  /// transaction.
  Future<void> saveStepTimer(
    int runId,
    String stepKey, {
    required DateTime? startedAt,
    required Duration? held,
  });

  /// Saves one value of one step: one transaction. A step not answered yet
  /// gets its answer, not answered. Returns the identifier of the value.
  Future<int> saveValue(
    int runId,
    String stepKey,
    String valueKey, {
    ValueSubject subject = const NoSubject(),
    ExactDecimal? number,
    String? text,
  });

  /// Records a warning in a run in progress.
  Future<int> recordWarning(NewWarning warning);

  /// Marks the run as completed, with the hash of its content.
  Future<void> completeRun(int runId, {required String contentHash});

  /// Marks the run as aborted, with an optional reason and the hash of its
  /// content.
  Future<void> abortRun(
    int runId, {
    required String? reason,
    required String contentHash,
  });

  /// Cancels a run in progress: it is deleted with everything in it.
  Future<void> cancelRun(int runId);

  /// The answers of a run.
  Future<List<AnswerRow>> answersOf(int runId);

  /// The values of a run.
  Future<List<AnswerValueRow>> valuesOf(int runId);

  /// The warnings of a run.
  Future<List<WarningRow>> warningsOf(int runId);

  /// The values recorded for the battery [name] of the unit [unitId], oldest
  /// first.
  Future<List<BatteryValue>> batteryValues(int unitId, String name);

  /// The settings of the connection, read from SQLite.
  Future<ConnectionSettings> connectionSettings();

  /// Closes the database.
  Future<void> close();
}
