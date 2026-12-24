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

/// The units and the cells of the diver as the screens of milestone M4 read
/// and write them (decisions D40 (c) to (g), D43 (k) to (t);
/// docs/step-7/database.md, "The repositories of the screens").
///
/// A screen imports this file, never the database layer (decision D43
/// (ag)): the value types of the layer that a screen needs are exported
/// here, and the layer itself is not handed out. The age of a cell is
/// judged here, by the rules, with the cell types file as it applies now
/// and the hardware options of its unit, on the day the caller gives
/// (decision D43 (k)); this file holds no limit, no level and no question.
///
/// Pure Dart: no Flutter import.
library;

import '../../core/dates/calendar_date.dart';
import '../../rules/cell_age.dart';
import '../db/local_database.dart' as db;
import '../db/manufacture_date.dart';
import '../format/format_model.dart';
import '../format/format_values.dart';
import '../format/model_decoder.dart';
import '../seeding/frozen_copies.dart' show FrozenCopiesException;
import '../seeding/shipped_content.dart';
import 'catalogue_repository.dart' show showsDraftNoticeOf;
import 'cell_age_today.dart';
import 'current_cell_types.dart';
import 'diver_refusal.dart';
import 'run_closer.dart' show runCellOf;

export '../../core/dates/calendar_date.dart' show CalendarDate;
export '../db/local_database.dart'
    show DataArea, DataChange, NewCell, UnitCorrection;
export '../db/manufacture_date.dart' show ManufactureDate;
export 'cell_age_today.dart';
export 'diver_refusal.dart'
    show
        DiverRefusal,
        DiverRefusedException,
        DiverRowGoneException,
        DiverRowKind;

/// A hardware option of a unit or of a model: its identifier in the model
/// file, and its name, or null when the model file, as it can be read now,
/// does not name it.
final class NamedOption extends FormatValue {
  /// The option [key], named [name].
  const NamedOption(this.key, this.name);

  /// The identifier of the option (`UnitCorrection.hardwareOptions`).
  final String key;

  /// Its name, or undecided; null when no model file names it.
  final Decided<LocalizedText>? name;

  @override
  List<Object?> get props => [key, name];
}

/// A unit, as every screen that lists or names it reads it.
final class UnitSummary extends FormatValue {
  /// The unit [id]; the list is copied.
  UnitSummary({
    required this.id,
    required this.name,
    required this.modelId,
    required this.modelKey,
    required this.modelName,
    required this.cellCount,
    required List<NamedOption> options,
    required this.archivedOn,
    required this.showsDraftNotice,
  }) : options = List.unmodifiable(options);

  /// Its identifier.
  final int id;

  /// The name the diver gave it.
  final String name;

  /// Its model.
  final int modelId;

  /// The identifier of its model in its file.
  final String modelKey;

  /// The name of its model, or undecided; null when no body of the model
  /// can be read now (decision D43 (t)).
  final Decided<LocalizedText>? modelName;

  /// Its number of cells.
  final int cellCount;

  /// The hardware options it is equipped with, in the order of its model
  /// file, then those that the file does not name, by identifier.
  final List<NamedOption> options;

  /// The day it was archived, or null.
  final CalendarDate? archivedOn;

  /// Whether it is archived.
  bool get archived => archivedOn != null;

  /// Whether the screen of the unit shows the notice of a unit that Arnaud
  /// has not validated yet: by the one rule of the catalogue
  /// (`showsDraftNoticeOf`), on the body of its model; true when no body
  /// can be read (decision D43 (t)).
  final bool showsDraftNotice;

  @override
  List<Object?> get props => [
    id,
    name,
    modelId,
    modelKey,
    modelName,
    cellCount,
    options,
    archivedOn,
    showsDraftNotice,
  ];
}

/// A cell, as the screens show it.
final class CellView extends FormatValue {
  /// The cell [id].
  const CellView({
    required this.id,
    required this.unitId,
    required this.position,
    required this.cellTypeId,
    required this.typeKey,
    required this.typeName,
    required this.kind,
    required this.manufactureDate,
    required this.installationDate,
    required this.removalDate,
  });

  /// Its identifier: the identity of the cell.
  final int id;

  /// Its unit.
  final int unitId;

  /// Its position, from 1, in the order of the dive computer.
  final int position;

  /// Its cell type.
  final int cellTypeId;

  /// The identifier of its cell type in the cell types file.
  final String typeKey;

  /// The name of its cell type, or undecided; null when the installed
  /// application no longer ships the type.
  final Decided<LocalizedText>? typeName;

  /// Galvanic or solid state, or undecided by its sheet; null when the
  /// installed application no longer ships the type.
  final Decided<CellKind>? kind;

  /// Its manufacture date, or null.
  final ManufactureDate? manufactureDate;

  /// Its installation date, or null.
  final CalendarDate? installationDate;

  /// Its removal date, or null while it is installed.
  final CalendarDate? removalDate;

  /// Whether it is installed: it has no removal date (decision D43 (l)).
  bool get installed => removalDate == null;

  @override
  List<Object?> get props => [
    id,
    unitId,
    position,
    cellTypeId,
    typeKey,
    typeName,
    kind,
    manufactureDate,
    installationDate,
    removalDate,
  ];
}

/// An installed cell, its age on the day asked and the dates of its age
/// limits.
final class CellToday extends FormatValue {
  /// [cell], aged [age], with the [dates] of its age limits.
  const CellToday(this.cell, this.age, this.dates);

  /// The cell.
  final CellView cell;

  /// Its age on the day asked.
  final CellAgeToday age;

  /// The dates of its age limits, from the same `ageLimitDates` call as
  /// [CellDetail.dates] (the cell types file as it applies now, the
  /// hardware options of its unit; decision D45 (j)): a warning of [age] is
  /// paired with its limit by `warning.limit.key` and the `levelKey` of a
  /// date, which says which of the age limits raised it. [CellDatesNotRead]
  /// when the cell types file cannot be built. Null where [CellDetail.dates]
  /// is null: for a removed cell, which the home screen never holds (a
  /// screen tells a removed cell by [CellView.installed], never by a null).
  final CellDatesToday? dates;

  @override
  List<Object?> get props => [cell, age, dates];
}

/// One position of a unit and the cells installed there.
final class PositionToday extends FormatValue {
  /// The position [position]; the list is copied.
  PositionToday(this.position, List<CellToday> cells)
    : cells = List.unmodifiable(cells);

  /// The position, from 1.
  final int position;

  /// The cells installed there: none when no cell is entered at it, one as
  /// a rule, two or more only in a file that already held them (a file of
  /// schema version 1). None is left out.
  final List<CellToday> cells;

  @override
  List<Object?> get props => [position, cells];
}

/// A unit and its installed cells, each judged on the day asked.
final class UnitToday extends FormatValue {
  /// [unit] with its [positions]; the list is copied.
  UnitToday(this.unit, List<PositionToday> positions)
    : positions = List.unmodifiable(positions);

  /// The unit.
  final UnitSummary unit;

  /// Each position from 1 to its number of cells (further when a cell is
  /// installed beyond it), in order.
  final List<PositionToday> positions;

  @override
  List<Object?> get props => [unit, positions];
}

/// What the home screen reads.
final class HomeUnits extends FormatValue {
  /// The [units] and the [defaultUnitId]; the list is copied.
  HomeUnits(List<UnitToday> units, {required this.defaultUnitId})
    : units = List.unmodifiable(units);

  /// Every unit that is not archived, by identifier, with its installed
  /// cells judged on the day asked (decision D40 (k)).
  final List<UnitToday> units;

  /// The default unit, by the rule of decision D40 (c), or null when there
  /// is none.
  final int? defaultUnitId;

  @override
  List<Object?> get props => [units, defaultUnitId];
}

/// What the screen of a unit reads.
final class UnitDetail extends FormatValue {
  /// The unit [today], with what the screen of a unit adds; the lists are
  /// copied.
  UnitDetail({
    required this.today,
    required List<CellView> removedCells,
    required this.checklistInProgress,
    required this.hasRecordedChecklists,
    required this.modelRetired,
    required List<int> cellCountsAllowed,
    required List<NamedOption> optionsAllowed,
  }) : removedCells = List.unmodifiable(removedCells),
       cellCountsAllowed = List.unmodifiable(cellCountsAllowed),
       optionsAllowed = List.unmodifiable(optionsAllowed);

  /// The unit and its installed cells, judged on the day asked.
  final UnitToday today;

  /// The cells removed from it, by position, then oldest first.
  final List<CellView> removedCells;

  /// Whether a checklist is in progress on it: its cells, its number of
  /// cells and its options are not changed, and it is neither deleted nor
  /// archived, until that checklist is completed, aborted or cancelled
  /// (decisions D40 (f), D41 (a), D42 (a)).
  final bool checklistInProgress;

  /// Whether a completed or aborted checklist is recorded on it: it can be
  /// archived, not deleted (decision D40 (d)).
  final bool hasRecordedChecklists;

  /// Whether its model is no longer shipped by the installed application.
  final bool modelRetired;

  /// The numbers of cells its model allows, from the smallest.
  final List<int> cellCountsAllowed;

  /// The hardware options its model has, in the order of its model file,
  /// then those that the file does not name, by identifier.
  final List<NamedOption> optionsAllowed;

  @override
  List<Object?> get props => [
    today,
    removedCells,
    checklistInProgress,
    hasRecordedChecklists,
    modelRetired,
    cellCountsAllowed,
    optionsAllowed,
  ];
}

/// What the screen of a cell reads.
final class CellDetail extends FormatValue {
  /// The cell [cell] of [unit].
  const CellDetail({
    required this.cell,
    required this.unit,
    required this.age,
    required this.dates,
  });

  /// The cell.
  final CellView cell;

  /// Its unit.
  final UnitSummary unit;

  /// Its age on the day asked; null for a removed cell, which is not
  /// judged: a removed cell has no age. A screen tells a removed cell by
  /// [CellView.installed], never by this null.
  final CellAgeToday? age;

  /// The dates of its age levels (`ageLimitDates`), the same as
  /// [CellToday.dates]; null for a removed cell, which has no dates (a
  /// screen tells it by [CellView.installed]).
  final CellDatesToday? dates;

  @override
  List<Object?> get props => [cell, unit, age, dates];
}

/// A cell type that a cell may take.
final class CellTypeChoice extends FormatValue {
  /// The cell type [id].
  const CellTypeChoice({
    required this.id,
    required this.typeKey,
    required this.name,
    required this.kind,
  });

  /// Its identifier (`NewCell.cellTypeId`).
  final int id;

  /// Its identifier in the cell types file.
  final String typeKey;

  /// Its name, or undecided.
  final Decided<LocalizedText> name;

  /// Galvanic or solid state, or undecided by its sheet: given as the sheet
  /// gives it, never hidden.
  final Decided<CellKind> kind;

  @override
  List<Object?> get props => [id, typeKey, name, kind];
}

/// The units and the cells of the diver, for the screens.
///
/// Every write refuses with a [DiverRefusedException] what a screen can
/// explain; nothing is then written. A [DiverRowGoneException] says that a
/// row the screen named is gone (deleted meanwhile): the screen reads again
/// (decision D45 (f)); the reads [unit] and [cell] give null instead. A
/// `LocalDatabaseException` is a failure of the database.
///
/// The number of a deleted cell or unit can be given again to the next cell
/// or unit created (decision D48 (d): the closed schema of version 2 counts
/// them so; version 3 will not). A screen that kept the number of a deleted
/// cell could then write on the new one, and no [DiverRowGoneException]
/// would come. So a screen reads again on [changes] and keeps no number of a
/// cell or a unit across a deletion.
abstract interface class UnitsRepository {
  /// The home screen on [today]: every unit that is not archived, by
  /// identifier, with its installed cells (those with no removal date)
  /// judged on [today], and the default unit.
  Future<HomeUnits> unitsToday(CalendarDate today);

  /// The units that are not archived, by identifier.
  Future<List<UnitSummary>> currentUnits();

  /// The archived units, by identifier, for a screen that brings one back.
  Future<List<UnitSummary>> archivedUnits();

  /// The screen of the unit [unitId] on [today], archived or not; null when
  /// it no longer exists.
  Future<UnitDetail?> unit(int unitId, CalendarDate today);

  /// The screen of the cell [cellId] on [today]; null when it no longer
  /// exists.
  Future<CellDetail?> cell(int cellId, CalendarDate today);

  /// The cell types that a new cell may take: those that the installed
  /// application ships, in the order of the cell types file, on every unit.
  /// Every type is offered on every model (Arnaud's answer R9 (a), "a)
  /// yes"); the screens warn of a solid state sensor on a model that does
  /// not officially support them (`solidStateSensorWarns`, R9 (b)).
  Future<List<CellTypeChoice>> cellTypesOffered();

  /// Creates a unit of [modelId] named [name], with [cellCount] cells and
  /// [hardwareOptions]; returns its identifier. Refuses
  /// [DiverRefusal.modelRetired], [DiverRefusal.cellCountNotAllowed],
  /// [DiverRefusal.optionNotOfModel], [DiverRefusal.emptyName] (a name
  /// empty once its spaces are cut) and [DiverRefusal.textNotStorable]. The
  /// name is stored as typed. A [DiverRowGoneException] ([DiverRowKind.model])
  /// when there is no such model.
  Future<int> addUnit({
    required int modelId,
    required String name,
    required int cellCount,
    Set<String> hardwareOptions = const {},
  });

  /// Corrects the unit [unitId]: what [correction] gives, and only that.
  /// Refuses as [addUnit] does for the fields given, and
  /// [DiverRefusal.runInProgress], [DiverRefusal.cellBeyondCount]. A
  /// [DiverRowGoneException] ([DiverRowKind.unit]) when there is no such
  /// unit.
  Future<void> correctUnit(int unitId, db.UnitCorrection correction);

  /// Deletes the unit [unitId] with its cells and the memory of their
  /// notifications. Refuses [DiverRefusal.runInProgress], then
  /// [DiverRefusal.recordedRuns] (it is archived instead). A
  /// [DiverRowGoneException] ([DiverRowKind.unit]) when there is no such
  /// unit.
  ///
  /// It cancels no notification itself. The caller deletes THROUGH the
  /// scheduler of the cell reminders (decision D45 (o)): the scheduler reads
  /// the numbers of the cells of the unit, runs this deletion, and cancels
  /// those numbers only once the deletion is kept. A deletion can be
  /// refused (above): then nothing was deleted and nothing was cancelled,
  /// and the reminders of the unit stay as they were.
  Future<void> deleteUnit(int unitId);

  /// Archives the unit [unitId] on [date]. Refuses
  /// [DiverRefusal.runInProgress]. A [DiverRowGoneException]
  /// ([DiverRowKind.unit]) when there is no such unit.
  ///
  /// It cancels no notification: the scheduler of the cell reminders treats
  /// the cells of an archived unit as removed (decision D43 (z)) and runs
  /// again on the change signal.
  Future<void> archiveUnit(int unitId, CalendarDate date);

  /// Brings the unit [unitId] back from the archive. A
  /// [DiverRowGoneException] ([DiverRowKind.unit]) when there is no such
  /// unit.
  Future<void> unarchiveUnit(int unitId);

  /// Adds the installed cell [cell]; returns its identifier. Refuses
  /// [DiverRefusal.cellTypeNotOffered], [DiverRefusal.cellBeyondCount] (a
  /// position the unit does not have), [DiverRefusal.runInProgress],
  /// [DiverRefusal.secondInstalledCell], [DiverRefusal.cellsOverlap]. A
  /// [DiverRowGoneException] ([DiverRowKind.unit]) when there is no such
  /// unit. A date after today is not refused (decision D43 (s)).
  Future<int> addCell(db.NewCell cell);

  /// Corrects the cell [cellId]: its dates always; its type and its
  /// position while no recorded value points to it (decision D40 (f); the
  /// write is tried and the refusal shown, decision D43 (r)). Refuses
  /// [DiverRefusal.cellTypeNotOffered] for a type that changes to one that
  /// is not offered (the dates of a cell of a retired type can still be
  /// corrected), [DiverRefusal.valuesPointToCell],
  /// [DiverRefusal.runInProgress], [DiverRefusal.cellBeyondCount] (a
  /// position the unit does not have, below 1 included),
  /// [DiverRefusal.secondInstalledCell],
  /// [DiverRefusal.removalBeforeInstallation], [DiverRefusal.cellsOverlap].
  /// A [DiverRowGoneException] ([DiverRowKind.cell]) when there is no such
  /// cell.
  Future<void> correctCell(
    int cellId, {
    required int cellTypeId,
    required int position,
    required ManufactureDate? manufactureDate,
    required CalendarDate? installationDate,
  });

  /// How many recorded checklists hold values of the cell [cellId] dated
  /// before [newInstallationDate]: said before a corrected installation
  /// date is saved (decision D40 (g)). A [DiverRowGoneException]
  /// ([DiverRowKind.cell]) when there is no such cell, never 0.
  Future<int> recordedChecklistsBefore(
    int cellId,
    CalendarDate newInstallationDate,
  );

  /// Records, or corrects, the removal date of the cell [cellId]. Refuses
  /// [DiverRefusal.runInProgress], [DiverRefusal.removalBeforeInstallation],
  /// [DiverRefusal.cellsOverlap]. A [DiverRowGoneException]
  /// ([DiverRowKind.cell]) when there is no such cell.
  ///
  /// The reminders of the cell: a removed cell loses its pending reminders
  /// (decision D40 (l)), and a reminder of it already shown leaves the
  /// notification shade, staying recorded as shown (decision D43 (ab)). This
  /// write cancels none: the scheduler of the cell reminders does, when it
  /// runs on the change signal.
  Future<void> setRemovalDate(int cellId, CalendarDate date);

  /// Clears the removal date of the cell [cellId], typed by mistake.
  /// Refuses [DiverRefusal.runInProgress],
  /// [DiverRefusal.secondInstalledCell], [DiverRefusal.cellBeyondCount],
  /// [DiverRefusal.cellsOverlap]. A [DiverRowGoneException]
  /// ([DiverRowKind.cell]) when there is no such cell.
  ///
  /// The reminders of the cell: installed again, it is scheduled again by
  /// the scheduler of the cell reminders when it runs on the change signal,
  /// and what was shown for it is not shown again (decision D40 (l): the
  /// same cell, limit and day never notify twice). This write schedules
  /// nothing itself.
  Future<void> clearRemovalDate(int cellId);

  /// Changes the cell at [position] of the unit [unitId] on [date], in one
  /// transaction (decision D40 (e)): the cell in place is removed on
  /// [date] and a new cell of [cellTypeId] is installed on [date]; returns
  /// its identifier. The date is the caller's: today by default on the
  /// screen, or a date the diver types. Refuses
  /// [DiverRefusal.cellTypeNotOffered], [DiverRefusal.cellBeyondCount],
  /// [DiverRefusal.runInProgress],
  /// [DiverRefusal.removalBeforeInstallation], [DiverRefusal.cellsOverlap].
  /// A [DiverRowGoneException] ([DiverRowKind.unit]) when there is no such
  /// unit.
  ///
  /// The reminders: the removed cell loses its pending reminders (decision
  /// D40 (l): "A cell that is changed loses its pending notifications"), a
  /// reminder of it already shown leaves the notification shade and stays
  /// recorded as shown (decision D43 (ab)), and the new cell is scheduled.
  /// This write cancels, forgets and schedules nothing itself: the
  /// scheduler of the cell reminders does, when it runs on the change
  /// signal.
  Future<int> changeCell(
    int unitId,
    int position, {
    required int cellTypeId,
    required CalendarDate date,
    ManufactureDate? manufactureDate,
  });

  /// Deletes the cell [cellId], entered by mistake (decisions D44 (ac) and
  /// D45 (i)), with the memory of its notifications. A mistaken change of
  /// cell is undone so: the new cell deleted, then the removal date of the
  /// old one cleared ([clearRemovalDate]). Refuses
  /// [DiverRefusal.runInProgress] while a checklist is in progress on its
  /// unit, then [DiverRefusal.valuesPointToCell] while a value of a run,
  /// whatever its state, points to it (it is removed instead); nothing is
  /// then written. Not refused on an archived unit, as a change of cell is
  /// not (decision D42 (e)): no screen offers it there. A
  /// [DiverRowGoneException] ([DiverRowKind.cell]) when there is no such
  /// cell.
  ///
  /// It cancels no notification itself. The caller deletes THROUGH the
  /// scheduler of the cell reminders (decision D45 (o)): the scheduler reads
  /// the numbers of the cell, runs this deletion, and cancels those numbers
  /// only once the deletion is kept. A deletion can be refused (above):
  /// then nothing was deleted and nothing was cancelled.
  Future<void> deleteCell(int cellId);

  /// Every kept write of the database, as the layer announces it: a screen
  /// listens and reads again.
  Stream<db.DataChange> changes();
}

/// The [UnitsRepository] of the database [database], with the shipped
/// [content] of this start and the cell types file as it applies now
/// ([cellTypes]).
class DatabaseUnitsRepository implements UnitsRepository {
  /// The repository over [database].
  const DatabaseUnitsRepository({
    required this._database,
    required this._content,
    required this._cellTypes,
  });

  /// Where the units and the cells are.
  final db.LocalDatabase _database;

  /// The shipped files of this start: the names and kinds of the cell
  /// types, and the shared files a model body is read with.
  final ShippedContent _content;

  /// The cell types file as it applies now, read again at each read: the
  /// one file that judges a cell outside a run.
  final CurrentCellTypes _cellTypes;

  // ------------------------------------------------------------- the reads

  @override
  Future<HomeUnits> unitsToday(CalendarDate today) async {
    final reading = await _Reading.start(this);
    final units = [
      for (final u in await _database.units())
        if (!u.archived) await _unitToday(u, reading, today),
    ];
    return HomeUnits(units, defaultUnitId: (await _database.defaultUnit())?.id);
  }

  @override
  Future<List<UnitSummary>> currentUnits() => _summaries(archived: false);

  @override
  Future<List<UnitSummary>> archivedUnits() => _summaries(archived: true);

  Future<List<UnitSummary>> _summaries({required bool archived}) async {
    final reading = _Reading(this);
    return [
      for (final u in await _database.units())
        if (u.archived == archived) await reading.summary(u),
    ];
  }

  @override
  Future<UnitDetail?> unit(int unitId, CalendarDate today) async {
    final row = await _database.unit(unitId);
    if (row == null) return null;
    final reading = await _Reading.start(this);
    final model = await reading.model(row.modelId);
    final file = await reading.modelFile(row.modelId);
    final inProgress = await _database.runInProgress();
    final runs = await _database.runsOf(unitId);
    return UnitDetail(
      today: await _unitToday(row, reading, today),
      removedCells: [
        for (final c in await _database.cellsOf(unitId))
          if (c.removalDate != null) reading.view(c),
      ],
      checklistInProgress: inProgress?.unitId == unitId,
      hasRecordedChecklists: runs.any(
        (r) =>
            r.status == db.RunStatus.completed ||
            r.status == db.RunStatus.aborted,
      ),
      modelRetired: model.retired,
      cellCountsAllowed: [...model.cellCounts]..sort(),
      optionsAllowed: _named(model.hardwareOptions, file),
    );
  }

  @override
  Future<CellDetail?> cell(int cellId, CalendarDate today) async {
    final row = await _database.cell(cellId);
    if (row == null) return null;
    final unit = await _database.unit(row.unitId);
    if (unit == null) return null;
    final reading = await _Reading.start(this);
    final view = reading.view(row);
    if (row.removalDate != null) {
      return CellDetail(
        cell: view,
        unit: await reading.summary(unit),
        age: null,
        dates: null,
      );
    }
    final file = reading.fileNow;
    return CellDetail(
      cell: view,
      unit: await reading.summary(unit),
      age: _age(row, view.typeKey, unit, file, today),
      dates: _dates(row, view.typeKey, unit, file),
    );
  }

  @override
  Future<List<CellTypeChoice>> cellTypesOffered() async {
    final stored = {
      for (final t in await _database.cellTypes())
        if (!t.retired) t.typeKey: t,
    };
    return [
      for (final t in _content.cellTypes.cellTypes)
        if (stored[t.id] case final row?)
          CellTypeChoice(id: row.id, typeKey: t.id, name: t.name, kind: t.kind),
    ];
  }

  Future<UnitToday> _unitToday(
    db.UnitRow unit,
    _Reading reading,
    CalendarDate today,
  ) async {
    final installed = [
      for (final c in await _database.cellsOf(unit.id))
        if (c.removalDate == null) c,
    ];
    var last = unit.cellCount;
    for (final c in installed) {
      if (c.position > last) last = c.position;
    }
    return UnitToday(await reading.summary(unit), [
      for (var position = 1; position <= last; position++)
        PositionToday(position, [
          for (final c in installed)
            if (c.position == position)
              CellToday(
                reading.view(c),
                _age(
                  c,
                  reading.typeKeyOf(c.cellTypeId),
                  unit,
                  reading.fileNow,
                  today,
                ),
                _dates(
                  c,
                  reading.typeKeyOf(c.cellTypeId),
                  unit,
                  reading.fileNow,
                ),
              ),
        ]),
    ]);
  }

  /// The age of [cell], of type [typeKey], of [unit], on [today], judged
  /// with [file]; "could not be judged" when there is no file.
  CellAgeToday _age(
    db.CellRow cell,
    String typeKey,
    db.UnitRow unit,
    CellTypesFile? file,
    CalendarDate today,
  ) => file == null
      ? const CellAgeNotJudged()
      : classifyCellAge(
          judgeCellAge(
            runCellOf(cell),
            typeKey,
            file,
            today,
            hardwareOptions: unit.hardwareOptions,
          ),
        );

  /// The dates of the age limits of [cell], of type [typeKey], of [unit],
  /// with [file]: the one `ageLimitDates` call of the home screen and of the
  /// screen of a cell; "not read" when there is no file.
  CellDatesToday _dates(
    db.CellRow cell,
    String typeKey,
    db.UnitRow unit,
    CellTypesFile? file,
  ) => file == null
      ? const CellDatesNotRead()
      : CellDatesRead(
          ageLimitDates(
            runCellOf(cell),
            typeKey,
            file,
            hardwareOptions: unit.hardwareOptions,
          ),
        );

  // ------------------------------------------------------------ the writes

  @override
  Future<int> addUnit({
    required int modelId,
    required String name,
    required int cellCount,
    Set<String> hardwareOptions = const {},
  }) async {
    final model =
        await _database.model(modelId) ??
        (throw DiverRowGoneException(DiverRowKind.model, modelId));
    if (model.retired) _refuse(DiverRefusal.modelRetired);
    _checkUnitFields(
      model,
      name: name,
      cellCount: cellCount,
      hardwareOptions: hardwareOptions,
    );
    return _unitWrite(
      () => _database.addUnit(
        db.NewUnit(
          modelId: modelId,
          name: name,
          cellCount: cellCount,
          hardwareOptions: hardwareOptions,
        ),
      ),
    );
  }

  @override
  Future<void> correctUnit(int unitId, db.UnitCorrection correction) async {
    final unit =
        await _database.unit(unitId) ??
        (throw DiverRowGoneException(DiverRowKind.unit, unitId));
    // A unit always has its model (a foreign key, and no model is ever
    // deleted): a missing one is a broken file, not a row deleted meanwhile.
    final model =
        await _database.model(unit.modelId) ??
        (throw StateError('no model ${unit.modelId}'));
    _checkUnitFields(
      model,
      name: correction.name,
      cellCount: correction.cellCount,
      hardwareOptions: correction.hardwareOptions,
    );
    await _ofUnit(
      unitId,
      () => _unitWrite(() => _database.correctUnit(unitId, correction)),
    );
  }

  @override
  Future<void> deleteUnit(int unitId) => _ofUnit(
    unitId,
    () => withDiverRefusals(() => _database.deleteUnit(unitId)),
  );

  @override
  Future<void> archiveUnit(int unitId, CalendarDate date) => _ofUnit(
    unitId,
    () => withDiverRefusals(() => _database.archiveUnit(unitId, date)),
  );

  @override
  Future<void> unarchiveUnit(int unitId) => _ofUnit(
    unitId,
    () => withDiverRefusals(() => _database.unarchiveUnit(unitId)),
  );

  @override
  Future<int> addCell(db.NewCell cell) async {
    final unit =
        await _database.unit(cell.unitId) ??
        (throw DiverRowGoneException(DiverRowKind.unit, cell.unitId));
    await _checkOffered(cell.cellTypeId);
    if (cell.position < 1 || cell.position > unit.cellCount) {
      _refuse(DiverRefusal.cellBeyondCount);
    }
    return _ofUnit(
      cell.unitId,
      () => withDiverRefusals(() => _database.addCell(cell)),
    );
  }

  @override
  Future<void> correctCell(
    int cellId, {
    required int cellTypeId,
    required int position,
    required ManufactureDate? manufactureDate,
    required CalendarDate? installationDate,
  }) async {
    final cell =
        await _database.cell(cellId) ??
        (throw DiverRowGoneException(DiverRowKind.cell, cellId));
    if (cell.cellTypeId != cellTypeId) await _checkOffered(cellTypeId);
    // A position below 1 is one that no unit has: refused as the other
    // positions a unit does not have, before the layer, whose CHECK would
    // refuse it as a raw constraint.
    if (position < 1) _refuse(DiverRefusal.cellBeyondCount);
    await _ofCell(
      cellId,
      () => withDiverRefusals(
        () => _database.correctCell(
          cellId,
          cellTypeId: cellTypeId,
          position: position,
          manufactureDate: manufactureDate,
          installationDate: installationDate,
        ),
      ),
    );
  }

  @override
  Future<int> recordedChecklistsBefore(
    int cellId,
    CalendarDate newInstallationDate,
  ) async {
    if (await _database.cell(cellId) == null) {
      throw DiverRowGoneException(DiverRowKind.cell, cellId);
    }
    return _database.closedRunsWithValuesOfCellBefore(
      cellId,
      newInstallationDate,
    );
  }

  @override
  Future<void> setRemovalDate(int cellId, CalendarDate date) => _ofCell(
    cellId,
    () => withDiverRefusals(() => _database.setCellRemovalDate(cellId, date)),
  );

  @override
  Future<void> clearRemovalDate(int cellId) => _ofCell(
    cellId,
    () => withDiverRefusals(() => _database.clearCellRemovalDate(cellId)),
  );

  @override
  Future<void> deleteCell(int cellId) => _ofCell(
    cellId,
    () => withDiverRefusals(() => _database.deleteCell(cellId)),
  );

  @override
  Future<int> changeCell(
    int unitId,
    int position, {
    required int cellTypeId,
    required CalendarDate date,
    ManufactureDate? manufactureDate,
  }) async {
    await _checkOffered(cellTypeId);
    return _ofUnit(
      unitId,
      () => withDiverRefusals(
        () => _database.changeCell(
          unitId,
          position,
          cellTypeId: cellTypeId,
          date: date,
          manufactureDate: manufactureDate,
        ),
      ),
    );
  }

  @override
  Stream<db.DataChange> changes() => _database.changes();

  // ------------------------------------------------------------- private

  /// [write], a write of the unit [unitId]: a row that is not there is a
  /// [DiverRowGoneException] once the unit is read as gone.
  Future<T> _ofUnit<T>(int unitId, Future<T> Function() write) => withRowOf(
    DiverRowKind.unit,
    unitId,
    () async => await _database.unit(unitId) != null,
    write,
  );

  /// [write], a write of the cell [cellId], as [_ofUnit].
  Future<T> _ofCell<T>(int cellId, Future<T> Function() write) => withRowOf(
    DiverRowKind.cell,
    cellId,
    () async => await _database.cell(cellId) != null,
    write,
  );

  /// The checks of the fields of a unit that are given, against its
  /// [model], before anything is written.
  void _checkUnitFields(
    db.ModelRow model, {
    String? name,
    int? cellCount,
    Set<String>? hardwareOptions,
  }) {
    if (name != null && name.trim().isEmpty) {
      _refuse(DiverRefusal.emptyName);
    }
    if (cellCount != null && !model.cellCounts.contains(cellCount)) {
      _refuse(DiverRefusal.cellCountNotAllowed);
    }
    if (hardwareOptions != null &&
        !hardwareOptions.every(model.hardwareOptions.contains)) {
      _refuse(DiverRefusal.optionNotOfModel);
    }
  }

  /// A write of a unit: its refusals, and a name that the database cannot
  /// store as typed.
  Future<T> _unitWrite<T>(Future<T> Function() write) async {
    try {
      return await withDiverRefusals(write);
    } on ArgumentError catch (e) {
      if (e.name == 'name') _refuse(DiverRefusal.textNotStorable);
      rethrow;
    }
  }

  /// Refuses a cell type that is retired, or that the installed
  /// application does not ship.
  Future<void> _checkOffered(int cellTypeId) async {
    final row = (await _database.cellTypes())
        .where((t) => t.id == cellTypeId)
        .firstOrNull;
    if (row == null ||
        row.retired ||
        !_content.cellTypes.cellTypes.any((t) => t.id == row.typeKey)) {
      _refuse(DiverRefusal.cellTypeNotOffered);
    }
  }

  /// The options [keys], named from [file]: in its order, then those it
  /// does not name, by identifier.
  static List<NamedOption> _named(Set<String> keys, ModelFile? file) {
    final named = file?.model.options ?? const <NamedThing>[];
    return [
      for (final o in named)
        if (keys.contains(o.id)) NamedOption(o.id, o.name),
      for (final key in [...keys]..sort())
        if (!named.any((o) => o.id == key)) NamedOption(key, null),
    ];
  }
}

Never _refuse(DiverRefusal refusal) => throw DiverRefusedException(refusal);

/// What one read of the repository reads once: the cell types, the cell
/// types file as it applies now, and each model and its body.
class _Reading {
  _Reading(this.repository);

  /// A reading that has read the cell types and the file as it applies now.
  static Future<_Reading> start(DatabaseUnitsRepository repository) async {
    final reading = _Reading(repository);
    reading._types = {
      for (final t in await repository._database.cellTypes()) t.id: t,
    };
    try {
      reading.fileNow = await repository._cellTypes.asTheyApplyNow();
    } on FrozenCopiesException {
      // The file cannot be built: each cell is "could not be judged",
      // never "no warning" (decision D43 (n)).
      reading.fileNow = null;
    }
    return reading;
  }

  final DatabaseUnitsRepository repository;

  Map<int, db.CellTypeRow> _types = const {};

  /// The cell types file as it applies now, or null when it cannot be
  /// built.
  CellTypesFile? fileNow;

  final Map<int, db.ModelRow> _models = {};
  final Map<int, ModelFile?> _files = {};

  db.LocalDatabase get _database => repository._database;

  ShippedContent get _content => repository._content;

  /// The type key of the cell type [id]. A cell always has its type (a
  /// foreign key, and no cell type is ever deleted): a [StateError] here is
  /// a broken file, not a row deleted meanwhile.
  String typeKeyOf(int id) =>
      (_types[id] ?? (throw StateError('no cell type $id'))).typeKey;

  /// [cell], with the name and the kind of its type.
  CellView view(db.CellRow cell) {
    final typeKey = typeKeyOf(cell.cellTypeId);
    final shipped = _content.cellTypes.cellTypes
        .where((t) => t.id == typeKey)
        .firstOrNull;
    return CellView(
      id: cell.id,
      unitId: cell.unitId,
      position: cell.position,
      cellTypeId: cell.cellTypeId,
      typeKey: typeKey,
      typeName: shipped?.name,
      kind: shipped?.kind,
      manufactureDate: cell.manufactureDate,
      installationDate: cell.installationDate,
      removalDate: cell.removalDate,
    );
  }

  /// The model [id] of a unit. A unit always has its model (a foreign key,
  /// and no model is ever deleted): a [StateError] here is a broken file,
  /// not a row deleted meanwhile.
  Future<db.ModelRow> model(int id) async => _models[id] ??=
      await _database.model(id) ?? (throw StateError('no model $id'));

  /// The body of the model [id]: the newest definition that is not
  /// retired, else the newest retired one, the first that can be read with
  /// the shipped files of this start; null when none can.
  Future<ModelFile?> modelFile(int id) async {
    if (_files.containsKey(id)) return _files[id];
    final definitions = [...await _database.definitionsOf(id)]
      ..sort((a, b) {
        if (a.retired != b.retired) return a.retired ? 1 : -1;
        return b.id.compareTo(a.id);
      });
    ModelFile? file;
    for (final d in definitions) {
      file = decodeModelFileText(
        d.bodyJson,
        origin: switch (d.origin) {
          db.Origin.shipped => ChecklistOrigin.shipped,
          db.Origin.created => ChecklistOrigin.created,
          db.Origin.imported => ChecklistOrigin.imported,
        },
        cellTypes: _content.cellTypes,
        appTexts: _content.appTexts,
      ).file?.file;
      if (file != null) break;
    }
    return _files[id] = file;
  }

  Future<UnitSummary> summary(db.UnitRow unit) async {
    final model = await this.model(unit.modelId);
    final file = await modelFile(unit.modelId);
    return UnitSummary(
      id: unit.id,
      name: unit.name,
      modelId: unit.modelId,
      modelKey: model.modelKey,
      modelName: file?.model.name,
      cellCount: unit.cellCount,
      options: DatabaseUnitsRepository._named(unit.hardwareOptions, file),
      archivedOn: unit.archivedOn,
      showsDraftNotice:
          file == null ||
          showsDraftNoticeOf(file, _content.cellTypes, _content.appTexts),
    );
  }
}
