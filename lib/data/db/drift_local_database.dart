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

/// The implementation of [LocalDatabase] on drift. Only `lib/data/db` imports
/// drift (docs/step-7/database.md).
library;

import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift/isolate.dart' show DriftRemoteException;
import 'package:sqlite3/sqlite3.dart'
    show SqlError, SqlExtendedError, SqliteException;

import '../../core/dates/calendar_date.dart';
import '../../core/dates/clock_time.dart';
import '../../core/dates/parse_result.dart';
import '../../core/numbers/exact_decimal.dart';
import '../format/format_model.dart' show Quantity;
import '../format/format_values.dart'
    show isFormatDecimal, maxDecimalCharacters;
import 'app_database.dart' hide BatteryValue, DiverSettings;
import 'local_database.dart';
import 'manufacture_date.dart';
import 'run_hash.dart';
import 'run_reads.dart';

/// The text that starts the error of every trigger of immutability.
const String closedRunMarker = 'closed run is immutable';

/// The text that starts the error of every trigger that refuses a new row on
/// a shipped row that the installed application no longer ships.
const String retiredRowMarker = 'retired row';

/// The text that starts the error of the triggers that refuse a second
/// installed cell at a position of a unit (schema version 2).
const String secondInstalledCellMarker = 'second installed cell';

/// The text that starts the error of the trigger that refuses a run on an
/// archived unit (schema version 2).
const String archivedUnitMarker = 'archived unit';

/// The key of the one row of `diver_settings` (a `CHECK` holds it).
const int _settingsRow = 1;

/// The message of SQLite when the unique index `runs_one_in_progress` refuses
/// a second run in progress.
const String _secondRunInProgress = 'UNIQUE constraint failed: runs.status';

// Result codes of SQLite (https://sqlite.org/rescode.html), as package:sqlite3
// names them.
const int _constraint = SqlError.SQLITE_CONSTRAINT;
const int _constraintCheck = SqlExtendedError.SQLITE_CONSTRAINT_CHECK;
const int _constraintForeignKey = SqlExtendedError.SQLITE_CONSTRAINT_FOREIGNKEY;
const int _constraintNotNull = SqlExtendedError.SQLITE_CONSTRAINT_NOTNULL;
const int _constraintPrimaryKey = SqlExtendedError.SQLITE_CONSTRAINT_PRIMARYKEY;
const int _constraintTrigger = SqlExtendedError.SQLITE_CONSTRAINT_TRIGGER;
const int _constraintUnique = SqlExtendedError.SQLITE_CONSTRAINT_UNIQUE;

/// [error], thrown at [stack] by drift or SQLite, as the exception of
/// local_database.dart that it means. It reads the SQLite error itself (its
/// extended result code and its message), never the text of a drift error,
/// which holds the values of the statement.
LocalDatabaseException mapDatabaseError(Object error, StackTrace stack) {
  var cause = error;
  var causeStack = stack;
  if (error is DriftRemoteException) {
    cause = error.remoteCause;
    causeStack = error.remoteStackTrace ?? stack;
  }
  // A file refused before anything was written (open_local_database.dart).
  if (cause is DatabaseFileRefusedException) return cause;
  if (cause is SqliteException && cause.resultCode == _constraint) {
    final message = cause.message;
    final code = cause.extendedResultCode;
    if (code == _constraintTrigger && message.startsWith(closedRunMarker)) {
      return ClosedRunException(message);
    }
    if (code == _constraintUnique && message == _secondRunInProgress) {
      return RunAlreadyInProgressException(message);
    }
    if (code == _constraintTrigger &&
        message.startsWith(secondInstalledCellMarker)) {
      return RefusalException(Refusal.secondInstalledCell, message);
    }
    if (code == _constraintTrigger && message.startsWith(archivedUnitMarker)) {
      return RefusalException(Refusal.archivedUnit, message);
    }
    return ConstraintViolationException(switch (code) {
      _constraintForeignKey => ConstraintKind.foreignKey,
      _constraintCheck => ConstraintKind.check,
      _constraintUnique || _constraintPrimaryKey => ConstraintKind.unique,
      _constraintNotNull => ConstraintKind.notNull,
      _constraintTrigger when message.startsWith(retiredRowMarker) =>
        ConstraintKind.retired,
      _constraintTrigger => ConstraintKind.rule,
      _ => ConstraintKind.other,
    }, message);
  }
  return DatabaseFailureException(
    '${cause.runtimeType}',
    cause is SqliteException ? cause.message : '$cause',
    causeStack,
  );
}

/// Runs [action] and turns an error of drift or SQLite into the exception
/// of local_database.dart that it means. The errors of this layer itself
/// ([StateError], [ArgumentError]) and those already mapped pass unchanged.
Future<T> guardDatabase<T>(Future<T> Function() action) async {
  try {
    return await action();
  } on LocalDatabaseException {
    rethrow;
  } on StateError {
    rethrow;
  } on ArgumentError {
    rethrow;
  } catch (e, s) {
    Error.throwWithStackTrace(mapDatabaseError(e, s), s);
  }
}

/// [LocalDatabase] on an [AppDriftDatabase].
class DriftLocalDatabase implements LocalDatabase {
  /// Wraps [_db]; [now] gives the time of each change.
  DriftLocalDatabase(this._db, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final AppDriftDatabase _db;
  final DateTime Function() _now;
  final StreamController<DataChange> _changes =
      StreamController<DataChange>.broadcast();

  int _instant() => _now().toUtc().millisecondsSinceEpoch;

  /// Runs [write] in one transaction: all of it is written, or nothing.
  /// Once it is kept, [changed] says what it changed, which [changes]
  /// announces; a write that fails announces nothing.
  Future<T> _write<T>(
    Future<T> Function() write,
    DataChange Function() changed,
  ) async {
    final result = await guardDatabase(() => _db.transaction(write));
    if (!_changes.isClosed) _changes.add(changed());
    return result;
  }

  /// Runs [write], a write of the run [runId], as [_write] does; once it is
  /// kept, [changes] announces [areas] of the unit of that run (review of
  /// the first wave of M4: a history that listens to one unit): the runs
  /// (a start, a closing, a cancel, a date), or what one run holds (a field
  /// saved, [DataArea.runContent]).
  Future<T> _writeOfRun<T>(
    int runId,
    Future<T> Function() write, {
    Set<DataArea> areas = const {DataArea.runs},
  }) {
    int? unit;
    return _write(() async {
      unit = await _unitOfRun(runId);
      return write();
    }, () => DataChange(areas, unitId: unit));
  }

  /// The area of a field saved on a run in progress.
  static const Set<DataArea> _fieldSaved = {DataArea.runContent};

  /// The unit of the run [runId], or null when there is no such run.
  Future<int?> _unitOfRun(int runId) async {
    final runs = _db.runs;
    final row =
        await (_db.selectOnly(runs)
              ..addColumns([runs.unitId])
              ..where(runs.id.equals(runId)))
            .getSingleOrNull();
    return row?.read(runs.unitId);
  }

  @override
  Stream<DataChange> changes() => _changes.stream;

  /// Runs the reading [read].
  Future<T> _read<T>(Future<T> Function() read) => guardDatabase(read);

  /// Marks the run as changed now. Refused by the database for a completed or
  /// aborted run.
  Future<void> _touch(int runId) async {
    final n = await (_db.update(_db.runs)..where((r) => r.id.equals(runId)))
        .write(RunsCompanion(lastChangedAt: Value(_instant())));
    if (n != 1) throw StateError('no run $runId');
  }

  @override
  Future<int> addModel(NewModel model) => _write(() async {
    _storable(model.modelKey, 'modelKey');
    _storable(model.name, 'name');
    for (final o in model.hardwareOptions) {
      _storable(o, 'hardwareOptions');
    }
    final id = await _db
        .into(_db.models)
        .insert(
          ModelsCompanion.insert(
            modelKey: model.modelKey,
            name: Value(model.name),
            origin: model.origin.storageName,
            retired: const Value(0),
          ),
        );
    for (final count in model.cellCounts) {
      await _db
          .into(_db.modelCellCounts)
          .insert(
            ModelCellCountsCompanion.insert(modelId: id, cellCount: count),
          );
    }
    for (final option in model.hardwareOptions) {
      await _db
          .into(_db.modelHardwareOptions)
          .insert(
            ModelHardwareOptionsCompanion.insert(
              modelId: id,
              optionKey: option,
            ),
          );
    }
    return id;
  }, () => DataChange({DataArea.catalogue}));

  @override
  Future<int> addUnit(NewUnit unit) {
    int? added;
    return _write(() async {
      _storable(unit.name, 'name');
      for (final o in unit.hardwareOptions) {
        _storable(o, 'hardwareOptions');
      }
      final id = await _db
          .into(_db.units)
          .insert(
            UnitsCompanion.insert(
              modelId: unit.modelId,
              name: unit.name,
              cellCount: unit.cellCount,
            ),
          );
      for (final option in unit.hardwareOptions) {
        await _db
            .into(_db.unitHardwareOptions)
            .insert(
              UnitHardwareOptionsCompanion.insert(
                unitId: id,
                modelId: unit.modelId,
                optionKey: option,
              ),
            );
      }
      return added = id;
    }, () => DataChange({DataArea.units}, unitId: added));
  }

  @override
  Future<ModelRow?> model(int id) => _read(() async {
    final row = await (_db.select(
      _db.models,
    )..where((m) => m.id.equals(id))).getSingleOrNull();
    return row == null ? null : _modelRow(row);
  });

  @override
  Future<List<ModelRow>> models() => _read(() async {
    final rows = await (_db.select(
      _db.models,
    )..orderBy([(m) => OrderingTerm.asc(m.id)])).get();
    return [for (final r in rows) await _modelRow(r)];
  });

  Future<ModelRow> _modelRow(ModelRecord row) async {
    final counts = await (_db.select(
      _db.modelCellCounts,
    )..where((c) => c.modelId.equals(row.id))).get();
    final options = await (_db.select(
      _db.modelHardwareOptions,
    )..where((o) => o.modelId.equals(row.id))).get();
    return ModelRow(
      id: row.id,
      modelKey: row.modelKey,
      name: row.name,
      origin: _enum(Origin.values, (v) => v.storageName, row.origin),
      cellCounts: {for (final c in counts) c.cellCount},
      hardwareOptions: {for (final o in options) o.optionKey},
      retired: row.retired == 1,
    );
  }

  @override
  Future<UnitRow?> unit(int id) => _read(() async {
    final row = await (_db.select(
      _db.units,
    )..where((u) => u.id.equals(id))).getSingleOrNull();
    return row == null ? null : _unitRow(row);
  });

  @override
  Future<List<UnitRow>> units() => _read(() async {
    final rows = await (_db.select(
      _db.units,
    )..orderBy([(u) => OrderingTerm.asc(u.id)])).get();
    return [for (final r in rows) await _unitRow(r)];
  });

  Future<UnitRow> _unitRow(UnitRecord row) async {
    final options = await (_db.select(
      _db.unitHardwareOptions,
    )..where((o) => o.unitId.equals(row.id))).get();
    final archive = await (_db.select(
      _db.unitArchives,
    )..where((a) => a.unitId.equals(row.id))).getSingleOrNull();
    return UnitRow(
      id: row.id,
      modelId: row.modelId,
      name: row.name,
      cellCount: row.cellCount,
      hardwareOptions: {for (final o in options) o.optionKey},
      archivedOn: _dateOrNull(archive?.archivedOn),
    );
  }

  @override
  Future<int> addCellType({
    required String typeKey,
    required CellTechnology? technology,
    required List<CellTypeLevel> levels,
  }) => _write(() async {
    _storable(typeKey, 'typeKey');
    for (final level in levels) {
      _storableLevel(level.levelKey, level.quantity, level.limit);
    }
    final id = await _db
        .into(_db.cellTypes)
        .insert(
          CellTypesCompanion.insert(
            typeKey: typeKey,
            technology: Value(technology?.storageName),
            retired: const Value(0),
          ),
        );
    for (final level in levels) {
      await _db
          .into(_db.cellTypeLevels)
          .insert(
            _levelColumns(level.limit).copyWith(
              levelKey: Value(level.levelKey),
              appliesTo: Value(LevelScope.type.storageName),
              cellTypeId: Value(id),
              quantity: Value(level.quantity),
              edited: Value(_bit(level.edited)),
              retired: Value(_bit(level.retired)),
            ),
          );
    }
    return id;
  }, () => DataChange({DataArea.levels}));

  @override
  Future<List<CellTypeRow>> cellTypes() => _read(() async {
    final rows = await (_db.select(
      _db.cellTypes,
    )..orderBy([(t) => OrderingTerm.asc(t.id)])).get();
    return [
      for (final r in rows)
        CellTypeRow(
          id: r.id,
          typeKey: r.typeKey,
          technology: r.technology == null
              ? null
              : _enum(
                  CellTechnology.values,
                  (v) => v.storageName,
                  r.technology!,
                ),
          retired: r.retired == 1,
          levels: await _levelsOf(r.id),
        ),
    ];
  });

  @override
  Future<List<CellTypeLevel>> levelsOf(int cellTypeId) =>
      _read(() => _levelsOf(cellTypeId));

  Future<List<CellTypeLevel>> _levelsOf(int cellTypeId) async {
    final rows =
        await (_db.select(_db.cellTypeLevels)
              ..where((l) => l.cellTypeId.equals(cellTypeId))
              ..orderBy([(l) => OrderingTerm.asc(l.id)]))
            .get();
    return [for (final r in rows) _levelRow(r)];
  }

  @override
  Future<List<CellTypeLevel>> levels() => _read(() async {
    final rows = await (_db.select(
      _db.cellTypeLevels,
    )..orderBy([(l) => OrderingTerm.asc(l.id)])).get();
    return [for (final r in rows) _levelRow(r)];
  });

  @override
  Future<List<CellTypeLevel>> currentLevels() => _read(() async {
    final rows =
        await (_db.select(_db.cellTypeLevels)
              ..where((l) => l.retired.equals(0))
              ..orderBy([(l) => OrderingTerm.asc(l.id)]))
            .get();
    return [for (final r in rows) _levelRow(r)];
  });

  CellTypeLevel _levelRow(CellTypeLevelRecord r) => CellTypeLevel(
    id: r.id,
    levelKey: r.levelKey,
    scope: _enum(LevelScope.values, (v) => v.storageName, r.appliesTo),
    cellTypeId: r.cellTypeId,
    quantity: r.quantity,
    limit: _levelLimit(r),
    edited: r.edited == 1,
    retired: r.retired == 1,
  );

  @override
  Future<void> editLevel(
    int levelId,
    LevelLimit limit, {
    required ShippedLevelRow shipped,
  }) => _write(() async {
    if (limit is! BoundLevel && limit is! ToleranceLevel) {
      throw ArgumentError.value(
        limit.runtimeType,
        'limit',
        'only a bound or a tolerance can be edited',
      );
    }
    _storableLevel('level', 'quantity', limit);
    _storable(shipped.cellTypeKey, 'cellTypeKey');
    // Every number of the edit is one that the checklist file format can
    // write and read back (no sign, no more characters than the format
    // allows, digits that fit its integer: `isFormatDecimal`, the rule of the
    // format itself), so that a run can freeze it (review of the correction
    // round of part b, database B1). The error does not hold the number.
    final numbers = switch (limit) {
      BoundLevel(:final value) => [value],
      ToleranceLevel(:final centre, :final distance) => [centre, distance],
      PartLevel() || UndecidedLevel() => const <ExactDecimal>[],
    };
    if (!numbers.every(isFormatDecimal)) {
      throw ArgumentError(
        'a number that the checklist file format cannot write: no sign, at '
            'most $maxDecimalCharacters characters, digits that fit a 64-bit '
            'integer',
        'limit',
      );
    }
    final row = await (_db.select(
      _db.cellTypeLevels,
    )..where((l) => l.id.equals(levelId))).getSingleOrNull();
    if (row == null) throw StateError('no level $levelId');
    if (row.levelKey != shipped.levelKey) {
      throw ArgumentError.value(
        shipped.levelKey,
        'shipped',
        'not the shipped value of this level',
      );
    }
    // The edit is compared with the SHIPPED level, never with the row as
    // stored, which may hold an earlier edit made for a level that the sheet
    // has changed since (decision D41 (d)).
    switch (shipped.limit) {
      // The limit of a part lives in the worksheet definition: the level
      // holds no number to edit, and a bound written over it would leave the
      // part.
      case PartLevel():
        throw ArgumentError.value(
          levelId,
          'levelId',
          'the limit of this level is that of a part of a worksheet '
              'definition: it is not edited as a level',
        );
      // The user does not decide what the sheet has not (decision D40 (i)).
      case UndecidedLevel():
        throw const RefusalException(
          Refusal.levelNotDecided,
          'this level is not decided by its sheet: it is not edited',
        );
      case BoundLevel() || ToleranceLevel():
        break;
    }
    // The place of a level is part of what the sheet decides: a level whose
    // cell type the sheet left open is not edited either (decision D45 (h),
    // D44 (l)).
    if (shipped.scope == LevelScope.undecided) {
      throw const RefusalException(
        Refusal.levelNotDecided,
        'the cell type of this level is not decided by its sheet: it is not '
        'edited',
      );
    }
    if (!sameButTheNumbers(shipped.limit, limit)) {
      throw ArgumentError(
        'only the number of a level is edited: its form, warning level, '
            'side, edge and unit stay those of the shipped level',
        'limit',
      );
    }
    // The unit of the edit is one that the quantity of the level allows
    // (docs/step-7/checklist-format.md, "The cell types file"), so that the
    // cell types file with the edit decodes.
    final quantity =
        Quantity.values.where((q) => q.wire == shipped.quantity).firstOrNull ??
        (throw ArgumentError.value(
          levelId,
          'levelId',
          'the quantity of this level is not one of the file format',
        ));
    final unit = switch (limit) {
      BoundLevel(:final unit) || ToleranceLevel(:final unit) => unit,
      PartLevel() || UndecidedLevel() => null,
    };
    if (!quantity.units.any((u) => u.wire == unit)) {
      throw ArgumentError(
        'the unit is not one of the quantity ${quantity.wire} of the level',
        'limit',
      );
    }
    // The edit is made for the shipped place, so that a new edit of a level
    // that a later sheet moved is not left at the old place.
    await (_db.update(
      _db.cellTypeLevels,
    )..where((l) => l.id.equals(levelId))).write(
      _levelColumns(limit).copyWith(
        appliesTo: Value(shipped.scope.storageName),
        cellTypeId: Value(await _cellTypeIdOf(shipped)),
        quantity: Value(shipped.quantity),
        edited: const Value(1),
      ),
    );
  }, () => DataChange({DataArea.levels}));

  /// The identifier of the cell type of the shipped level [shipped], or null
  /// when it applies to every type or to an undecided one. Throws an
  /// [ArgumentError] for a cell type that the database does not hold.
  Future<int?> _cellTypeIdOf(ShippedLevelRow shipped) async {
    if (shipped.scope != LevelScope.type) return null;
    final type = await (_db.select(
      _db.cellTypes,
    )..where((t) => t.typeKey.equals(shipped.cellTypeKey!))).getSingleOrNull();
    if (type == null) {
      throw ArgumentError.value(
        shipped.levelKey,
        'shipped',
        'a level of a cell type that the database does not hold',
      );
    }
    return type.id;
  }

  @override
  Future<int> addCell(NewCell cell) => _write(() async {
    // A new cell is an installed cell: which cell is installed at a position
    // does not change under a run (decision D41 (a)).
    await _noRunInProgressOn(cell.unitId, 'the cells installed in it');
    // The triggers hold it too; said first, as the plainer refusal.
    if ((await _installedAt(cell.unitId, cell.position)).isNotEmpty) {
      throw const RefusalException(
        Refusal.secondInstalledCell,
        'another cell is installed at that position',
      );
    }
    final installation = cell.installationDate?.format();
    await _noNewOverlap(
      cell.unitId,
      cell.position,
      cellId: null,
      installation: installation,
      removal: null,
    );
    return _db
        .into(_db.cells)
        .insert(
          CellsCompanion.insert(
            unitId: cell.unitId,
            cellTypeId: cell.cellTypeId,
            position: cell.position,
            manufactureDate: Value(cell.manufactureDate?.format()),
            installationDate: Value(installation),
          ),
        );
  }, () => DataChange({DataArea.cells}, unitId: cell.unitId));

  @override
  Future<void> setCellRemovalDate(int cellId, CalendarDate date) {
    int? unit;
    return _write(() async {
      final old = await _cellRecord(cellId);
      unit = old.unitId;
      // No cell of a unit gets a removal date under a run (decision D41 (a)).
      await _noRunInProgressOn(old.unitId, 'the cells installed in it');
      final removal = date.format();
      _removalNotBeforeInstallation(old.installationDate, removal);
      await _noNewOverlap(
        old.unitId,
        old.position,
        cellId: cellId,
        installation: old.installationDate,
        removal: removal,
      );
      await (_db.update(_db.cells)..where((c) => c.id.equals(cellId))).write(
        CellsCompanion(removalDate: Value(removal)),
      );
    }, () => DataChange({DataArea.cells}, unitId: unit));
  }

  @override
  Future<List<CellRow>> cellsOf(int unitId) => _read(() async {
    final rows =
        await (_db.select(_db.cells)
              ..where((c) => c.unitId.equals(unitId))
              ..orderBy([
                (c) => OrderingTerm.asc(c.position),
                (c) => OrderingTerm.asc(c.id),
              ]))
            .get();
    return [for (final r in rows) _cellRow(r)];
  });

  @override
  Future<int> addDefinition(NewDefinition definition) => _write(() {
    _storable(definition.definitionKey, 'definitionKey');
    _storable(definition.version, 'version');
    _storable(definition.bodyJson, 'bodyJson');
    return _db
        .into(_db.checklistDefinitions)
        .insert(
          ChecklistDefinitionsCompanion.insert(
            modelId: definition.modelId,
            definitionKey: definition.definitionKey,
            version: definition.version,
            kind: Value(definition.kind?.storageName),
            origin: definition.origin.storageName,
            altered: _bit(definition.altered),
            copiedFromId: Value(definition.copiedFromId),
            bodyJson: definition.bodyJson,
            retired: const Value(0),
          ),
        );
  }, () => DataChange({DataArea.catalogue}));

  @override
  Future<DefinitionRow?> definition(int id) => _read(() async {
    final r = await (_db.select(
      _db.checklistDefinitions,
    )..where((d) => d.id.equals(id))).getSingleOrNull();
    return r == null ? null : _definitionRow(r);
  });

  @override
  Future<List<DefinitionRow>> definitionsOf(int modelId) => _read(() async {
    final rows =
        await (_db.select(_db.checklistDefinitions)
              ..where((d) => d.modelId.equals(modelId))
              ..orderBy([(d) => OrderingTerm.asc(d.id)]))
            .get();
    return [for (final r in rows) _definitionRow(r)];
  });

  DefinitionRow _definitionRow(ChecklistDefinitionRecord r) => DefinitionRow(
    id: r.id,
    modelId: r.modelId,
    definitionKey: r.definitionKey,
    version: r.version,
    kind: r.kind == null
        ? null
        : _enum(DefinitionKind.values, (v) => v.storageName, r.kind!),
    origin: _enum(Origin.values, (v) => v.storageName, r.origin),
    bodyJson: r.bodyJson,
    altered: r.altered == 1,
    copiedFromId: r.copiedFromId,
    retired: r.retired == 1,
  );

  @override
  Future<int> startRun(NewRun run, {RunCheck? check}) async {
    // What [check] throws refuses the run as it is, not as a failure of the
    // database: it is kept here, the transaction is rolled back, and it is
    // thrown again.
    Object? refusal;
    StackTrace? refusalStack;
    try {
      return await _write(() async {
        final id = await _insertRun(run);
        if (check != null) {
          final row = await (_db.select(
            _db.runs,
          )..where((x) => x.id.equals(id))).getSingle();
          try {
            check(_runRow(row));
          } catch (e, s) {
            refusal = e;
            refusalStack = s;
            rethrow;
          }
        }
        return id;
      }, () => DataChange({DataArea.runs}, unitId: run.unitId));
    } catch (_) {
      final refused = refusal;
      if (refused != null) Error.throwWithStackTrace(refused, refusalStack!);
      rethrow;
    }
  }

  Future<int> _insertRun(NewRun run) async {
    _storable(run.diverName, 'diverName');
    _storable(run.cellTypesJson, 'cellTypesJson');
    _storable(run.appTextsJson, 'appTextsJson');
    final now = _instant();
    // What the run shows of its definition and of its unit is copied from
    // them, never taken from the caller: the body of the definition (default
    // P26 of the plan: "a run in progress finishes on the version it started
    // with"), the key of its list in that body, its altered mark
    // (REQUIREMENTS.md: "its records are marked as modified from the
    // original"), its origin, the number of cells and the hardware options
    // of the unit. A trigger refuses any other copy.
    final definition = await (_db.select(
      _db.checklistDefinitions,
    )..where((d) => d.id.equals(run.definitionId))).getSingleOrNull();
    if (definition == null) {
      throw StateError('no definition ${run.definitionId}');
    }
    final unit = await (_db.select(
      _db.units,
    )..where((u) => u.id.equals(run.unitId))).getSingleOrNull();
    if (unit == null) throw StateError('no unit ${run.unitId}');
    // No run starts on an archived unit (decision D40 (d)); the schema
    // refuses it too, on any connection.
    if (await _archived(run.unitId)) {
      throw const RefusalException(
        Refusal.archivedUnit,
        'no run starts on an archived unit',
      );
    }
    final options =
        await (_db.select(_db.unitHardwareOptions)
              ..where((o) => o.unitId.equals(run.unitId))
              ..orderBy([(o) => OrderingTerm.asc(o.optionKey)]))
            .get();
    return _db
        .into(_db.runs)
        .insert(
          RunsCompanion.insert(
            unitId: run.unitId,
            definitionId: run.definitionId,
            definitionKey: definition.definitionKey,
            status: RunStatus.inProgress.storageName,
            runDate: run.date.format(),
            runTime: Value(run.time?.format()),
            diverName: Value(run.diverName == '' ? null : run.diverName),
            origin: run.origin.storageName,
            definitionJson: definition.bodyJson,
            cellTypesJson: run.cellTypesJson,
            appTextsJson: run.appTextsJson,
            altered: definition.altered,
            definitionOrigin: definition.origin,
            unitCellCount: unit.cellCount,
            unitHardwareOptionsJson: jsonEncode([
              for (final o in options) o.optionKey,
            ]),
            // The instant the caller dated the run from, when it gives one
            // (NewRun.startedAt): the date and the day of the start cannot
            // then differ.
            startedAt: run.startedAt?.toUtc().millisecondsSinceEpoch ?? now,
            lastChangedAt: now,
          ),
        );
  }

  @override
  Future<RunRow?> run(int id) => _read(() async {
    final r = await (_db.select(
      _db.runs,
    )..where((x) => x.id.equals(id))).getSingleOrNull();
    return r == null ? null : _runRow(r);
  });

  @override
  Future<List<RunRow>> runsOf(int unitId) => _read(() async {
    final rows =
        await (_db.select(_db.runs)
              ..where((x) => x.unitId.equals(unitId))
              ..orderBy([
                (x) => OrderingTerm.asc(x.runDate),
                (x) => OrderingTerm.asc(x.runTime),
                (x) => OrderingTerm.asc(x.id),
              ]))
            .get();
    return [for (final r in rows) _runRow(r)];
  });

  @override
  Future<RunRow?> runInProgress() => _read(() async {
    final r =
        await (_db.select(_db.runs)
              ..where((x) => x.status.equals(RunStatus.inProgress.storageName)))
            .getSingleOrNull();
    return r == null ? null : _runRow(r);
  });

  @override
  Future<RunSnapshot?> runSnapshot(int runId) => _readConsistently(() async {
    final r = await (_db.select(
      _db.runs,
    )..where((x) => x.id.equals(runId))).getSingleOrNull();
    if (r == null) return null;
    final row = _runRow(r);
    return RunSnapshot(
      atClosing: RunAtClosing(
        run: row,
        answers: await answersOf(runId),
        values: await valuesOf(runId),
        cells: await cellsOf(row.unitId),
      ),
      cellsAtRunDate: await cellsInstalledAt(row.unitId, row.date),
    );
  });

  @override
  Future<List<RunSummary>> runSummariesOf(
    int unitId,
  ) => _readConsistently(() async {
    final runs = _db.runs;
    // The columns a list shows, by name: never a frozen copy.
    final rows =
        await (_db.selectOnly(runs)
              ..addColumns([
                runs.id,
                runs.definitionId,
                runs.definitionKey,
                runs.status,
                runs.runDate,
                runs.runTime,
                runs.origin,
              ])
              ..where(runs.unitId.equals(unitId))
              ..orderBy([
                OrderingTerm.desc(runs.runDate),
                OrderingTerm.desc(runs.runTime),
                OrderingTerm.desc(runs.id),
              ]))
            .get();
    final w = _db.recordedWarnings;
    final count = w.id.count();
    final counted =
        await (_db.selectOnly(w).join([
                innerJoin(runs, runs.id.equalsExp(w.runId), useColumns: false),
              ])
              ..addColumns([w.runId, w.level, count])
              ..where(runs.unitId.equals(unitId))
              ..groupBy([w.runId, w.level]))
            .get();
    final counts = <(int, WarningLevel), int>{
      for (final c in counted)
        (
          c.read(w.runId)!,
          _enum(WarningLevel.values, (v) => v.storageName, c.read(w.level)!),
        ): c.read(
          count,
        )!,
    };
    int countOf(int run, WarningLevel level) => counts[(run, level)] ?? 0;
    return [
      for (final r in rows)
        RunSummary(
          id: r.read(runs.id)!,
          unitId: unitId,
          definitionId: r.read(runs.definitionId)!,
          definitionKey: r.read(runs.definitionKey)!,
          status: _enum(
            RunStatus.values,
            (v) => v.storageName,
            r.read(runs.status)!,
          ),
          date: _date(r.read(runs.runDate)!),
          time: switch (r.read(runs.runTime)) {
            null => null,
            final t => _time(t),
          },
          origin: _enum(
            RunOrigin.values,
            (v) => v.storageName,
            r.read(runs.origin)!,
          ),
          infoCount: countOf(r.read(runs.id)!, WarningLevel.info),
          warningCount: countOf(r.read(runs.id)!, WarningLevel.warning),
          criticalCount: countOf(r.read(runs.id)!, WarningLevel.critical),
        ),
    ];
  });

  @override
  Future<void> saveRunText(int runId, RunTextField field, String? text) =>
      _writeOfRun(runId, areas: _fieldSaved, () async {
        _storable(text, field.name);
        // An empty name, location or buddy is "nothing": a screen that
        // clears the field stores NULL, never a refused empty text (review
        // of the correction round of part b, database R-a).
        final value = Value(
          field != RunTextField.notes && text == '' ? null : text,
        );
        await _updateRun(runId, switch (field) {
          RunTextField.diverName => RunsCompanion(diverName: value),
          RunTextField.notes => RunsCompanion(notes: value),
          RunTextField.location => RunsCompanion(location: value),
          RunTextField.buddy => RunsCompanion(buddy: value),
        });
      });

  @override
  Future<void> saveRunDateTime(int runId, CalendarDate date, ClockTime? time) =>
      _writeOfRun(
        runId,
        // A field of the run, and what a list of the runs shows and orders.
        areas: const {DataArea.runs, DataArea.runContent},
        () async {
          // The moment the run was started, its origin and its date, read
          // in the transaction that writes the date: the origin follows the
          // date (REQUIREMENTS.md, line 172; his answer "a" to FU8;
          // RunOrigin.ofRunInProgress). No column of a frozen copy is read.
          final runs = _db.runs;
          final row =
              await (_db.selectOnly(runs)
                    ..addColumns([runs.startedAt, runs.origin, runs.runDate])
                    ..where(runs.id.equals(runId)))
                  .getSingleOrNull();
          if (row == null) throw StateError('no run $runId');
          final origin = _enum(
            RunOrigin.values,
            (v) => v.storageName,
            row.read(runs.origin)!,
          );
          // The origin is decided again only when the date written differs
          // from the date stored: a save of the time alone keeps it (review
          // of round B of his answers of 2026-12-25, S2), so that a run
          // whose date was never changed is not made a past checklist by a
          // save of its time after the phone moved to a time zone further
          // east (the day of the start would then read one day later).
          final dateChanged = _date(row.read(runs.runDate)!) != date;
          await _updateRun(
            runId,
            RunsCompanion(
              runDate: Value(date.format()),
              runTime: Value(time?.format()),
              // A scanned run keeps its origin (the import is not built).
              origin: origin == RunOrigin.scanned || !dateChanged
                  ? const Value.absent()
                  : Value(
                      RunOrigin.ofRunInProgress(
                        date: date,
                        // The day of the start in the local time of the
                        // phone now, as the diver reads a day.
                        startedAt: DateTime.fromMillisecondsSinceEpoch(
                          row.read(runs.startedAt)!,
                        ),
                      ).storageName,
                    ),
            ),
          );
        },
      );

  /// Writes [change] on the run [runId] and marks it as changed now.
  Future<void> _updateRun(int runId, RunsCompanion change) async {
    final n = await (_db.update(_db.runs)..where((r) => r.id.equals(runId)))
        .write(change.copyWith(lastChangedAt: Value(_instant())));
    if (n != 1) throw StateError('no run $runId');
  }

  /// The identifier of the answer of [stepKey] in [runId], created not
  /// answered when there is none.
  Future<int> _answerId(int runId, String stepKey) async {
    final existing =
        await (_db.select(_db.answers)
              ..where((a) => a.runId.equals(runId) & a.stepKey.equals(stepKey)))
            .getSingleOrNull();
    if (existing != null) return existing.id;
    return _db
        .into(_db.answers)
        .insert(
          AnswersCompanion.insert(
            runId: runId,
            stepKey: stepKey,
            state: StepState.notAnswered.storageName,
          ),
        );
  }

  @override
  Future<void> saveStepState(int runId, String stepKey, StepState state) =>
      _writeOfRun(runId, areas: _fieldSaved, () async {
        _storable(stepKey, 'stepKey');
        await _touch(runId);
        final id = await _answerId(runId, stepKey);
        await (_db.update(_db.answers)..where((a) => a.id.equals(id))).write(
          AnswersCompanion(state: Value(state.storageName)),
        );
      });

  @override
  Future<void> saveStepTimer(
    int runId,
    String stepKey, {
    required DateTime? startedAt,
    required Duration? held,
  }) => _writeOfRun(runId, areas: _fieldSaved, () async {
    _storable(stepKey, 'stepKey');
    await _touch(runId);
    final id = await _answerId(runId, stepKey);
    await (_db.update(_db.answers)..where((a) => a.id.equals(id))).write(
      AnswersCompanion(
        timerStartedAt: Value(startedAt?.toUtc().millisecondsSinceEpoch),
        heldMs: Value(held?.inMilliseconds),
      ),
    );
  });

  @override
  Future<int> saveValue(
    int runId,
    String stepKey,
    String valueKey, {
    ValueSubject subject = const NoSubject(),
    ExactDecimal? number,
    String? text,
  }) => _writeOfRun(runId, areas: _fieldSaved, () async {
    final unscaled = number == null ? null : _scaled(number);
    final cellId = subject is CellSubject ? subject.cellId : null;
    final battery = subject is BatterySubject ? subject.name : null;
    _storable(stepKey, 'stepKey');
    _storable(valueKey, 'valueKey');
    _storable(battery, 'subject');
    _storable(text, 'text');
    await _touch(runId);
    final answerId = await _answerId(runId, stepKey);
    // The cell as it is now: its position and its type are copied into the
    // value, so that a later correction of the cell does not change what
    // this record shows. A cell that does not exist is left to the foreign
    // key, which refuses the value.
    final cell = cellId == null ? null : await _cellNow(cellId);
    final query = _db.select(_db.answerValues)
      ..where(
        (v) =>
            v.answerId.equals(answerId) &
            v.valueKey.equals(valueKey) &
            (cellId == null ? v.cellId.isNull() : v.cellId.equals(cellId)) &
            (battery == null
                ? v.batteryName.isNull()
                : v.batteryName.equals(battery)),
      );
    final existing = await query.getSingleOrNull();
    final values = AnswerValuesCompanion(
      cellPosition: Value(cell?.position),
      cellTypeKey: Value(cell?.typeKey),
      cellTechnology: Value(cell?.technology),
      numberUnscaled: Value(unscaled),
      numberScale: Value(number?.scale),
      textValue: Value(text),
    );
    if (existing != null) {
      await (_db.update(
        _db.answerValues,
      )..where((v) => v.id.equals(existing.id))).write(values);
      return existing.id;
    }
    return _db
        .into(_db.answerValues)
        .insert(
          values.copyWith(
            runId: Value(runId),
            answerId: Value(answerId),
            valueKey: Value(valueKey),
            cellId: Value(cellId),
            batteryName: Value(battery),
          ),
        );
  });

  @override
  Future<int> recordWarning(NewWarning warning) =>
      _writeOfRun(warning.runId, () async {
        _storableWarning(warning);
        await _touch(warning.runId);
        return _insertWarning(warning);
      });

  /// Refuses, before anything is written, a warning whose texts the
  /// database cannot store as given, or whose numbers it cannot hold.
  void _storableWarning(NewWarning warning) {
    final limit = warning.limit;
    _storable(warning.cause, 'cause');
    _storable(limit.limitKey, 'limitKey');
    _storable(limit.unit, 'unit');
    _storable(limit.source, 'source');
    if (limit.value != null) _scaled(limit.value!);
    if (limit.distance != null) _scaled(limit.distance!);
  }

  /// Inserts [warning], in the transaction of the caller.
  Future<int> _insertWarning(NewWarning warning) {
    final limit = warning.limit;
    final value = limit.value;
    final distance = limit.distance;
    final unscaled = value == null ? null : _scaled(value);
    final distanceUnscaled = distance == null ? null : _scaled(distance);
    return _db
        .into(_db.recordedWarnings)
        .insert(
          RecordedWarningsCompanion.insert(
            runId: warning.runId,
            answerId: Value(warning.answerId),
            answerValueId: Value(warning.answerValueId),
            level: warning.level.storageName,
            cause: warning.cause,
            limitKey: Value(limit.limitKey),
            limitSide: Value(limit.side?.storageName),
            limitUnscaled: Value(unscaled),
            limitScale: Value(value?.scale),
            limitUnit: Value(limit.unit),
            limitNumberRaisesLevel: Value(
              limit.numberRaisesLevel == null
                  ? null
                  : _bit(limit.numberRaisesLevel!),
            ),
            limitDistanceUnscaled: Value(distanceUnscaled),
            limitDistanceScale: Value(distance?.scale),
            limitDistanceRaisesLevel: Value(
              limit.distanceRaisesLevel == null
                  ? null
                  : _bit(limit.distanceRaisesLevel!),
            ),
            limitSource: Value(limit.source),
            limitEditedByUser: _bit(limit.editedByUser),
          ),
        );
  }

  /// The cell [cellId] as it is now, or null when there is none. Its kind is
  /// null when the sheet leaves the kind of its type undecided: the schema
  /// then refuses a value about it.
  Future<({int position, String typeKey, String? technology})?> _cellNow(
    int cellId,
  ) async {
    final row = await (_db.select(_db.cells).join([
      innerJoin(
        _db.cellTypes,
        _db.cellTypes.id.equalsExp(_db.cells.cellTypeId),
      ),
    ])..where(_db.cells.id.equals(cellId))).getSingleOrNull();
    if (row == null) return null;
    final type = row.readTable(_db.cellTypes);
    return (
      position: row.readTable(_db.cells).position,
      typeKey: type.typeKey,
      technology: type.technology,
    );
  }

  @override
  Future<void> completeRun(
    int runId, {
    ClosingWarnings? warnings,
    ClosingSkips? skipped,
  }) => _closeWith(runId, RunStatus.completed, null, warnings, skipped, null);

  @override
  Future<void> abortRun(
    int runId, {
    required String? reason,
    ClosingWarnings? warnings,
    ClosingEmptyValues? emptyValues,
  }) =>
      _closeWith(runId, RunStatus.aborted, reason, warnings, null, emptyValues);

  /// Closes the run [runId] in one transaction, in this order: the run is
  /// marked as changed and read; the steps that [skipped] names on it are
  /// recorded as skipped (a completion only); the values that [emptyValues]
  /// gives on it are stored with no number and no text (an abort only); the
  /// run is read again; the [warnings] that it gives on the run as it is now
  /// are written; the hash is computed and the run closed. What [skipped],
  /// [emptyValues] or [warnings] throws is kept here, the transaction is
  /// rolled back, and it is thrown again as it was (as in [startRun]).
  Future<void> _closeWith(
    int runId,
    RunStatus status,
    String? reason,
    ClosingWarnings? warnings,
    ClosingSkips? skipped,
    ClosingEmptyValues? emptyValues,
  ) async {
    Object? refusal;
    StackTrace? refusalStack;
    T kept<T>(T Function() call) {
      try {
        return call();
      } catch (e, s) {
        refusal = e;
        refusalStack = s;
        rethrow;
      }
    }

    try {
      await _writeOfRun(runId, () async {
        _storable(reason, 'reason');
        if (warnings != null || skipped != null || emptyValues != null) {
          // Refused here for a completed or aborted run (a
          // [ClosedRunException]) or one that does not exist (a
          // [StateError]), before [skipped], [emptyValues] and [warnings]
          // are called.
          await _touch(runId);
          var atClosing = await _atClosing(runId);
          if (skipped != null) {
            final keys = kept(() => skipped(atClosing));
            await _recordSkipped(runId, atClosing, keys);
            // What is judged and hashed is the run with its skips.
            atClosing = await _atClosing(runId);
          }
          if (emptyValues != null) {
            final cellsAtRunDate = await cellsInstalledAt(
              atClosing.run.unitId,
              atClosing.run.date,
            );
            final types = await cellTypes();
            final given = kept(
              () => emptyValues(atClosing, cellsAtRunDate, types),
            );
            if (given.isNotEmpty) {
              await _recordEmptyValues(runId, atClosing, given);
              // What is judged and hashed is the run with these values.
              atClosing = await _atClosing(runId);
            }
          }
          final given = warnings == null
              ? const <NewWarning>[]
              : kept(() => warnings(atClosing));
          for (final w in given) {
            if (w.runId != runId) {
              throw ArgumentError.value(
                w.runId,
                'warnings',
                'a warning of another run than the one closed',
              );
            }
            _storableWarning(w);
          }
          for (final w in given) {
            await _insertWarning(w);
          }
        }
        await _close(runId, status, reason);
      });
    } catch (_) {
      final refused = refusal;
      if (refused != null) Error.throwWithStackTrace(refused, refusalStack!);
      rethrow;
    }
  }

  /// The run [runId] as the transaction of the caller reads it.
  Future<RunAtClosing> _atClosing(int runId) async {
    final row = _runRow(
      await (_db.select(
        _db.runs,
      )..where((x) => x.id.equals(runId))).getSingle(),
    );
    return RunAtClosing(
      run: row,
      answers: await answersOf(runId),
      values: await valuesOf(runId),
      cells: await cellsOf(row.unitId),
    );
  }

  /// Records as skipped, in the transaction of the caller, the steps [keys]
  /// of the run [runId] as [run] holds it: each must have no answer or an
  /// answer not answered, and be named once; else an [ArgumentError] named
  /// `skipped`, before any of them is written.
  Future<void> _recordSkipped(
    int runId,
    RunAtClosing run,
    List<String> keys,
  ) async {
    final states = {for (final a in run.answers) a.stepKey: a.state};
    final seen = <String>{};
    for (final key in keys) {
      _storable(key, 'skipped');
      if (!seen.add(key)) {
        throw ArgumentError.value(key, 'skipped', 'a step named twice');
      }
      final state = states[key];
      if (state != null && state != StepState.notAnswered) {
        throw ArgumentError.value(
          key,
          'skipped',
          'a step that is answered cannot be recorded as skipped',
        );
      }
    }
    for (final key in keys) {
      final id = await _answerId(runId, key);
      await (_db.update(_db.answers)..where((a) => a.id.equals(id))).write(
        AnswersCompanion(state: Value(StepState.skipped.storageName)),
      );
    }
  }

  /// Stores, in the transaction of the caller, the values [given] of the
  /// run [runId] as [run] holds it, each with no number and no text, about
  /// its cell: each must be named once, and the run must hold no value of
  /// its step, its key and its cell; else an [ArgumentError] named
  /// `emptyValues`, before any of them is written. The answer of its step
  /// is created not answered when there is none; the position and the type
  /// of its cell are copied as [saveValue] copies them.
  Future<void> _recordEmptyValues(
    int runId,
    RunAtClosing run,
    List<EmptyCellValue> given,
  ) async {
    final seen = <EmptyCellValue>{};
    for (final e in given) {
      _storable(e.stepKey, 'emptyValues');
      _storable(e.valueKey, 'emptyValues');
      if (!seen.add(e)) {
        throw ArgumentError.value(e, 'emptyValues', 'a value named twice');
      }
      final held = run.values.any(
        (v) =>
            v.stepKey == e.stepKey &&
            v.valueKey == e.valueKey &&
            v.subject == CellSubject(e.cellId),
      );
      if (held) {
        throw ArgumentError.value(
          e,
          'emptyValues',
          'a value that the run holds already',
        );
      }
    }
    for (final e in given) {
      final answerId = await _answerId(runId, e.stepKey);
      final cell = await _cellNow(e.cellId);
      await _db
          .into(_db.answerValues)
          .insert(
            AnswerValuesCompanion.insert(
              runId: runId,
              answerId: answerId,
              valueKey: e.valueKey,
              cellId: Value(e.cellId),
              cellPosition: Value(cell?.position),
              cellTypeKey: Value(cell?.typeKey),
              cellTechnology: Value(cell?.technology),
            ),
          );
    }
  }

  /// Closes the run [runId] with [status] and [reason], in the transaction
  /// of the caller: its content is read as the update that closes it will
  /// leave it (the status, the reason, the instant of closing), hashed, and
  /// written with its hash in that one update, the one update of a run that
  /// the triggers allow. No caller gives the hash, so none can give a wrong
  /// one.
  ///
  /// The reason cannot be stored before that update (a `CHECK` keeps it for
  /// an aborted run), so the run is then read back from the database, in the
  /// same transaction, and hashed again: if what the database holds is not
  /// what was hashed, a [StateError] rolls the closing back. A run closed
  /// here always matches its hash.
  Future<void> _close(int runId, RunStatus status, String? reason) async {
    _storable(reason, 'reason');
    final now = _instant();
    final content = await _hashedRun(
      runId,
      closing: (status: status.storageName, reason: reason, at: now),
    );
    if (content == null) throw StateError('no run $runId');
    final hash = runContentHash(content);
    await (_db.update(_db.runs)..where((r) => r.id.equals(runId))).write(
      RunsCompanion(
        status: Value(status.storageName),
        abortReason: Value(reason),
        contentHash: Value(hash),
        contentHashForm: const Value(currentRunHashForm),
        lastChangedAt: Value(now),
      ),
    );
    final stored = await _hashedRun(runId);
    if (stored == null || runContentHash(stored) != hash) {
      throw StateError(
        'run $runId: the database does not hold what was hashed; '
        'it stays in progress',
      );
    }
  }

  /// Everything the run [runId] holds and freezes, as the canonical form of
  /// its hash reads it (run_hash.dart), or null when there is no such run.
  /// [closing], when given, replaces the status, the reason of an abort and
  /// the instant of the last change that are stored: the content as the
  /// update that closes the run will leave it.
  ///
  /// This is the one reader of the hash: a later version of the schema
  /// changes how it reads its columns, never the canonical form.
  ///
  /// Every text is read as its bytes and decoded here, once SQLite has
  /// finished stepping (`_rowsOf`): bytes that are not UTF-8 then fail
  /// in Dart, never in the middle of a statement, which would be left half
  /// read and would hold the file (review of the corrections, N2).
  Future<HashedRun?> _hashedRun(
    int runId, {
    ({String status, String? reason, int at})? closing,
  }) async {
    final r = _db.runs;
    final a = _db.answers;
    final v = _db.answerValues;
    final w = _db.recordedWarnings;
    final run = (await _rowsOf(r, r.id.equals(runId))).singleOrNull;
    if (run == null) return null;
    final answers = await _rowsOf(a, a.runId.equals(runId));
    final values = await _rowsOf(v, v.runId.equals(runId));
    final warnings = await _rowsOf(w, w.runId.equals(runId));
    return HashedRun(
      unitId: run.integer(r.unitId)!,
      definitionId: run.integer(r.definitionId)!,
      definitionKey: run.text(r.definitionKey)!,
      status: closing?.status ?? run.text(r.status)!,
      abortReason: closing == null ? run.text(r.abortReason) : closing.reason,
      date: run.text(r.runDate)!,
      time: run.text(r.runTime),
      diverName: run.text(r.diverName),
      origin: run.text(r.origin)!,
      notes: run.text(r.notes),
      location: run.text(r.location),
      buddy: run.text(r.buddy),
      definitionJson: run.text(r.definitionJson)!,
      cellTypesJson: run.text(r.cellTypesJson)!,
      appTextsJson: run.text(r.appTextsJson)!,
      altered: run.integer(r.altered)!,
      definitionOrigin: run.text(r.definitionOrigin)!,
      unitCellCount: run.integer(r.unitCellCount)!,
      unitHardwareOptions: _texts(run.text(r.unitHardwareOptionsJson)!),
      startedAt: run.integer(r.startedAt)!,
      lastChangedAt: closing?.at ?? run.integer(r.lastChangedAt)!,
      answers: [
        for (final row in answers)
          HashedAnswer(
            id: row.integer(a.id)!,
            stepKey: row.text(a.stepKey)!,
            state: row.text(a.state)!,
            timerStartedAt: row.integer(a.timerStartedAt),
            heldMs: row.integer(a.heldMs),
          ),
      ],
      values: [
        for (final row in values)
          HashedValue(
            id: row.integer(v.id)!,
            answerId: row.integer(v.answerId)!,
            valueKey: row.text(v.valueKey)!,
            cellId: row.integer(v.cellId),
            cellPosition: row.integer(v.cellPosition),
            cellTypeKey: row.text(v.cellTypeKey),
            cellTechnology: row.text(v.cellTechnology),
            batteryName: row.text(v.batteryName),
            numberUnscaled: row.integer(v.numberUnscaled),
            numberScale: row.integer(v.numberScale),
            text: row.text(v.textValue),
          ),
      ],
      warnings: [
        for (final row in warnings)
          HashedWarning(
            answerId: row.integer(w.answerId),
            answerValueId: row.integer(w.answerValueId),
            level: row.text(w.level)!,
            cause: row.text(w.cause)!,
            limitKey: row.text(w.limitKey),
            limitSide: row.text(w.limitSide),
            limitUnscaled: row.integer(w.limitUnscaled),
            limitScale: row.integer(w.limitScale),
            limitUnit: row.text(w.limitUnit),
            limitNumberRaisesLevel: row.integer(w.limitNumberRaisesLevel),
            limitDistanceUnscaled: row.integer(w.limitDistanceUnscaled),
            limitDistanceScale: row.integer(w.limitDistanceScale),
            limitDistanceRaisesLevel: row.integer(w.limitDistanceRaisesLevel),
            limitSource: row.text(w.limitSource),
            limitEditedByUser: row.integer(w.limitEditedByUser)!,
          ),
      ],
    );
  }

  /// The rows of [table] that [where] keeps, with every column, each text
  /// read as its bytes (`CAST(... AS BLOB)`), so that SQLite hands over
  /// bytes and nothing is decoded while it steps.
  Future<List<_StoredRow>> _rowsOf(
    TableInfo<Table, Object?> table,
    Expression<bool> where,
  ) async {
    final bytes = <String, Expression<Uint8List>>{};
    final columns = <Expression<Object>>[
      for (final column in table.$columns)
        if (column is GeneratedColumn<String>)
          bytes[column.name] = column.cast<Uint8List>(DriftSqlType.blob)
        else
          column,
    ];
    final rows =
        await (_db.selectOnly(table)
              ..addColumns(columns)
              ..where(where))
            .get();
    return [for (final row in rows) _StoredRow(row, bytes)];
  }

  @override
  Future<RunHashMismatch?> verifyRunHash(int runId) =>
      _readConsistently(() async {
        final checked = _closedOrHashed();
        final row =
            await (_db.selectOnly(_db.runs)
                  ..addColumns([checked])
                  ..where(_db.runs.id.equals(runId)))
                .getSingleOrNull();
        if (row == null) throw StateError('no run $runId');
        if (row.read(checked) != true) {
          throw StateError('run $runId is in progress: it has no hash yet');
        }
        return _verify(runId);
      });

  @override
  Future<RunHashReport> verifyClosedRunHashes() => _readConsistently(() async {
    // Only the identifiers: a run whose texts cannot be read must not stop
    // the listing of the others.
    final ids = [
      for (final row
          in await (_db.selectOnly(_db.runs)
                ..addColumns([_db.runs.id])
                ..where(_closedOrHashed())
                ..orderBy([OrderingTerm.asc(_db.runs.id)]))
              .get())
        row.read(_db.runs.id)!,
    ];
    final mismatches = <RunHashMismatch>[];
    for (final id in ids) {
      final mismatch = await _verify(id);
      if (mismatch != null) mismatches.add(mismatch);
    }
    return RunHashReport(checkedRuns: ids.length, mismatches: mismatches);
  });

  /// Whether a run is checked by the verification: a completed or aborted
  /// run, and also a run that holds a hash or its form although it says it
  /// is in progress (a closed run set back behind the triggers). Computed by
  /// SQLite, so that no text of the run is decoded to know it.
  Expression<bool> _closedOrHashed() =>
      _db.runs.status.equals(RunStatus.inProgress.storageName).not() |
      _db.runs.contentHash.isNotNull() |
      _db.runs.contentHashForm.isNotNull();

  /// Runs the reading [read] in one transaction, so that it sees one state
  /// of the file. It writes nothing.
  Future<T> _readConsistently<T>(Future<T> Function() read) =>
      guardDatabase(() => _db.transaction(read));

  /// The mismatch of the closed run [runId], or null when its hash matches.
  /// A form this version does not know, or a content that cannot be read
  /// (bytes that are not UTF-8 in any of its texts, a copy of the hardware
  /// options that is not a JSON array of texts...), is a mismatch with no
  /// computed hash: the content of one run never stops the check of the
  /// others. Only a failure of SQLite itself (the file, not one run) is
  /// thrown.
  Future<RunHashMismatch?> _verify(int runId) async {
    String? storedHash;
    int? storedForm;
    String? computed;
    try {
      final hash = _db.runs.contentHash.cast<Uint8List>(DriftSqlType.blob);
      final row =
          await (_db.selectOnly(_db.runs)
                ..addColumns([_db.runs.contentHashForm, hash])
                ..where(_db.runs.id.equals(runId)))
              .getSingle();
      storedForm = row.read(_db.runs.contentHashForm);
      storedHash = _decodeStored(row.read(hash));
      if (storedForm == currentRunHashForm) {
        computed = runContentHash((await _hashedRun(runId))!);
      }
    } on Object catch (e) {
      if (_isFailureOfSqlite(e)) rethrow;
      computed = null;
    }
    if (computed != null && computed == storedHash) return null;
    return RunHashMismatch(
      runId: runId,
      storedHash: storedHash,
      storedForm: storedForm,
      computedHash: computed,
    );
  }

  /// The one deletion of a run and of its rows: a cancel ("a cancelled
  /// checklist is not recorded"). No foreign key deletes in cascade towards a
  /// run table, so that a mistake fails loudly (docs/step-7/database.md):
  /// the rows are deleted here, children first, in one transaction. The
  /// triggers refuse it for a completed or aborted run.
  @override
  Future<void> cancelRun(int runId) => _writeOfRun(runId, () async {
    final run = await (_db.select(
      _db.runs,
    )..where((r) => r.id.equals(runId))).getSingleOrNull();
    if (run == null) throw StateError('no run $runId');
    await (_db.delete(
      _db.recordedWarnings,
    )..where((w) => w.runId.equals(runId))).go();
    await (_db.delete(
      _db.answerValues,
    )..where((v) => v.runId.equals(runId))).go();
    await (_db.delete(_db.answers)..where((a) => a.runId.equals(runId))).go();
    await (_db.delete(_db.runs)..where((r) => r.id.equals(runId))).go();
  });

  @override
  Future<List<AnswerRow>> answersOf(int runId) => _read(() async {
    final rows =
        await (_db.select(_db.answers)
              ..where((a) => a.runId.equals(runId))
              ..orderBy([(a) => OrderingTerm.asc(a.id)]))
            .get();
    return [
      for (final r in rows)
        AnswerRow(
          id: r.id,
          runId: r.runId,
          stepKey: r.stepKey,
          state: _enum(StepState.values, (v) => v.storageName, r.state),
          timerStartedAt: r.timerStartedAt == null
              ? null
              : DateTime.fromMillisecondsSinceEpoch(
                  r.timerStartedAt!,
                  isUtc: true,
                ),
          held: r.heldMs == null ? null : Duration(milliseconds: r.heldMs!),
        ),
    ];
  });

  @override
  Future<List<AnswerValueRow>> valuesOf(int runId) => _read(() async {
    final query =
        _db.select(_db.answerValues).join([
            innerJoin(
              _db.answers,
              _db.answers.id.equalsExp(_db.answerValues.answerId),
            ),
          ])
          ..where(_db.answerValues.runId.equals(runId))
          ..orderBy([OrderingTerm.asc(_db.answerValues.id)]);
    final rows = await query.get();
    return [
      for (final row in rows)
        _valueRow(
          row.readTable(_db.answerValues),
          row.readTable(_db.answers).stepKey,
        ),
    ];
  });

  AnswerValueRow _valueRow(AnswerValueRecord r, String stepKey) =>
      AnswerValueRow(
        id: r.id,
        runId: r.runId,
        answerId: r.answerId,
        stepKey: stepKey,
        valueKey: r.valueKey,
        subject: r.cellId != null
            ? CellSubject(r.cellId!)
            : r.batteryName != null
            ? BatterySubject(r.batteryName!)
            : const NoSubject(),
        number: r.numberUnscaled == null
            ? null
            : ExactDecimal.fromScaledInt(r.numberUnscaled!, r.numberScale!),
        text: r.textValue,
        cellAtWriting: r.cellPosition == null
            ? null
            : CellAtWriting(
                position: r.cellPosition!,
                typeKey: r.cellTypeKey!,
                technology: _enum(
                  CellTechnology.values,
                  (v) => v.storageName,
                  r.cellTechnology!,
                ),
              ),
      );

  @override
  Future<List<WarningRow>> warningsOf(int runId) => _read(() async {
    final rows =
        await (_db.select(_db.recordedWarnings)
              ..where((w) => w.runId.equals(runId))
              ..orderBy([(w) => OrderingTerm.asc(w.id)]))
            .get();
    return [
      for (final r in rows)
        WarningRow(
          id: r.id,
          runId: r.runId,
          answerId: r.answerId,
          answerValueId: r.answerValueId,
          level: _enum(WarningLevel.values, (v) => v.storageName, r.level),
          cause: r.cause,
          limit: AppliedLimit(
            limitKey: r.limitKey,
            side: r.limitSide == null
                ? null
                : _enum(LimitSide.values, (v) => v.storageName, r.limitSide!),
            value: r.limitUnscaled == null
                ? null
                : ExactDecimal.fromScaledInt(r.limitUnscaled!, r.limitScale!),
            unit: r.limitUnit,
            numberRaisesLevel: r.limitNumberRaisesLevel == null
                ? null
                : r.limitNumberRaisesLevel == 1,
            distance: r.limitDistanceUnscaled == null
                ? null
                : ExactDecimal.fromScaledInt(
                    r.limitDistanceUnscaled!,
                    r.limitDistanceScale!,
                  ),
            distanceRaisesLevel: r.limitDistanceRaisesLevel == null
                ? null
                : r.limitDistanceRaisesLevel == 1,
            source: r.limitSource,
            editedByUser: r.limitEditedByUser == 1,
          ),
        ),
    ];
  });

  @override
  Future<List<BatteryValue>> batteryValues(int unitId, String name) =>
      _read(() async {
        final rows = await _db.batteryValuesOf(unitId, name).get();
        return [
          for (final r in rows)
            BatteryValue(
              runId: r.runId,
              status: _enum(RunStatus.values, (v) => v.storageName, r.status),
              date: _date(r.runDate),
              time: r.runTime == null ? null : _time(r.runTime!),
              stepKey: r.stepKey,
              valueKey: r.valueKey,
              value: ExactDecimal.fromScaledInt(
                r.numberUnscaled!,
                r.numberScale!,
              ),
            ),
        ];
      });

  /// The rows of `PRAGMA [name]`, each as the value of its one column.
  Future<List<Object?>> _pragma(String name) async => [
    for (final row in await _db.customSelect('PRAGMA $name').get())
      row.data.values.single,
  ];

  @override
  Future<DatabaseEngine> databaseEngine() => _read(() async {
    final version = FunctionCallExpression<String>('sqlite_version', const []);
    final sourceId = FunctionCallExpression<String>(
      'sqlite_source_id',
      const [],
    );
    final row = await _db.selectExpressions([version, sourceId]).getSingle();
    final text = row.read(version)!;
    final parts = [for (final p in text.split('.')) int.parse(p)];
    while (parts.length < 3) {
      parts.add(0);
    }
    return DatabaseEngine(
      version: text,
      versionNumber: parts[0] * 1000000 + parts[1] * 1000 + parts[2],
      sourceId: row.read(sourceId)!,
      compileOptions: [
        for (final option in await _pragma('compile_options'))
          option! as String,
      ],
    );
  });

  @override
  Future<ShippedWriteReport> writeShippedContent(ShippedContentRows rows) =>
      _write(
        () => _writeShipped(rows),
        () => DataChange({DataArea.catalogue, DataArea.levels}),
      );

  Future<ShippedWriteReport> _writeShipped(ShippedContentRows rows) async {
    for (final m in rows.models) {
      _storable(m.modelKey, 'modelKey');
      _storable(m.name, 'name');
      for (final o in m.hardwareOptions) {
        _storable(o, 'hardwareOptions');
      }
    }
    for (final d in rows.definitions) {
      _storable(d.modelKey, 'modelKey');
      _storable(d.definitionKey, 'definitionKey');
      _storable(d.version, 'version');
      _storable(d.bodyJson, 'bodyJson');
    }
    for (final t in rows.cellTypes) {
      _storable(t.typeKey, 'typeKey');
    }
    for (final l in rows.levels) {
      _storable(l.cellTypeKey, 'cellTypeKey');
      _storableLevel(l.levelKey, l.quantity, l.limit);
    }
    var inserted = 0;
    var updated = 0;
    var deleted = 0;
    const shipped = 'shipped';

    // The models, their numbers of cells and their hardware options.
    final oldModels = {
      for (final m in await _db.select(_db.models).get()) m.modelKey: m,
    };
    final modelIds = <String, int>{};
    for (final m in rows.models) {
      final old = oldModels[m.modelKey];
      final int id;
      if (old == null) {
        id = await _db
            .into(_db.models)
            .insert(
              ModelsCompanion.insert(
                modelKey: m.modelKey,
                name: Value(m.name),
                origin: shipped,
                retired: const Value(0),
              ),
            );
        inserted++;
      } else {
        if (old.origin != shipped) {
          throw StateError(
            'a model that is not shipped holds the key of a shipped model',
          );
        }
        id = old.id;
        if (old.name != m.name || old.retired != 0) {
          await (_db.update(_db.models)..where((x) => x.id.equals(id))).write(
            ModelsCompanion(name: Value(m.name), retired: const Value(0)),
          );
          updated++;
        }
      }
      modelIds[m.modelKey] = id;
      final units = await (_db.select(
        _db.units,
      )..where((u) => u.modelId.equals(id))).get();
      final counts = {
        for (final c in await (_db.select(
          _db.modelCellCounts,
        )..where((c) => c.modelId.equals(id))).get())
          c.cellCount,
      };
      for (final count in m.cellCounts.difference(counts)) {
        await _db
            .into(_db.modelCellCounts)
            .insert(
              ModelCellCountsCompanion.insert(modelId: id, cellCount: count),
            );
        inserted++;
      }
      final usedCounts = {for (final u in units) u.cellCount};
      for (final count in counts.difference(m.cellCounts)) {
        if (usedCounts.contains(count)) continue;
        await (_db.delete(
          _db.modelCellCounts,
        )..where((c) => c.modelId.equals(id) & c.cellCount.equals(count))).go();
        deleted++;
      }
      final options = {
        for (final o in await (_db.select(
          _db.modelHardwareOptions,
        )..where((o) => o.modelId.equals(id))).get())
          o.optionKey,
      };
      for (final option in m.hardwareOptions.difference(options)) {
        await _db
            .into(_db.modelHardwareOptions)
            .insert(
              ModelHardwareOptionsCompanion.insert(
                modelId: id,
                optionKey: option,
              ),
            );
        inserted++;
      }
      final usedOptions = {
        for (final o in await (_db.select(
          _db.unitHardwareOptions,
        )..where((o) => o.modelId.equals(id))).get())
          o.optionKey,
      };
      for (final option in options.difference(m.hardwareOptions)) {
        if (usedOptions.contains(option)) continue;
        await (_db.delete(_db.modelHardwareOptions)
              ..where((o) => o.modelId.equals(id) & o.optionKey.equals(option)))
            .go();
        deleted++;
      }
    }
    for (final old in oldModels.values) {
      if (old.origin == shipped &&
          old.retired == 0 &&
          !modelIds.containsKey(old.modelKey)) {
        await (_db.update(_db.models)..where((x) => x.id.equals(old.id))).write(
          const ModelsCompanion(retired: Value(1)),
        );
        updated++;
      }
    }

    // The lists: one row per list and version; the same version with
    // another body is written over in place.
    final oldDefinitions = {
      for (final d in await (_db.select(
        _db.checklistDefinitions,
      )..where((d) => d.origin.equals(shipped))).get())
        (d.definitionKey, d.version): d,
    };
    final seen = <(String, String)>{};
    for (final d in rows.definitions) {
      final modelId =
          modelIds[d.modelKey] ??
          (throw ArgumentError.value(
            d.definitionKey,
            'definitions',
            'a list of a model that is not shipped',
          ));
      final key = (d.definitionKey, d.version);
      seen.add(key);
      final old = oldDefinitions[key];
      if (old == null) {
        await _db
            .into(_db.checklistDefinitions)
            .insert(
              ChecklistDefinitionsCompanion.insert(
                modelId: modelId,
                definitionKey: d.definitionKey,
                version: d.version,
                kind: Value(d.kind?.storageName),
                origin: shipped,
                altered: 0,
                bodyJson: d.bodyJson,
                retired: const Value(0),
              ),
            );
        inserted++;
        continue;
      }
      if (old.modelId != modelId ||
          old.kind != d.kind?.storageName ||
          old.bodyJson != d.bodyJson ||
          old.retired != 0) {
        await (_db.update(
          _db.checklistDefinitions,
        )..where((x) => x.id.equals(old.id))).write(
          ChecklistDefinitionsCompanion(
            modelId: Value(modelId),
            kind: Value(d.kind?.storageName),
            bodyJson: Value(d.bodyJson),
            retired: const Value(0),
          ),
        );
        updated++;
      }
    }
    for (final MapEntry(:key, value: old) in oldDefinitions.entries) {
      if (old.retired == 0 && !seen.contains(key)) {
        await (_db.update(_db.checklistDefinitions)
              ..where((x) => x.id.equals(old.id)))
            .write(const ChecklistDefinitionsCompanion(retired: Value(1)));
        updated++;
      }
    }

    // The cell types.
    final oldTypes = {
      for (final t in await _db.select(_db.cellTypes).get()) t.typeKey: t,
    };
    final typeIds = <String, int>{};
    for (final t in rows.cellTypes) {
      final old = oldTypes[t.typeKey];
      final technology = t.technology?.storageName;
      if (old == null) {
        typeIds[t.typeKey] = await _db
            .into(_db.cellTypes)
            .insert(
              CellTypesCompanion.insert(
                typeKey: t.typeKey,
                technology: Value(technology),
                retired: const Value(0),
              ),
            );
        inserted++;
        continue;
      }
      typeIds[t.typeKey] = old.id;
      if (old.technology != technology || old.retired != 0) {
        await (_db.update(
          _db.cellTypes,
        )..where((x) => x.id.equals(old.id))).write(
          CellTypesCompanion(
            technology: Value(technology),
            retired: const Value(0),
          ),
        );
        updated++;
      }
    }
    for (final old in oldTypes.values) {
      if (old.retired == 0 && !typeIds.containsKey(old.typeKey)) {
        await (_db.update(_db.cellTypes)..where((x) => x.id.equals(old.id)))
            .write(const CellTypesCompanion(retired: Value(1)));
        updated++;
      }
    }

    // The levels: a level that the user edited keeps its limit and its
    // place.
    final oldLevels = {
      for (final l in await _db.select(_db.cellTypeLevels).get()) l.levelKey: l,
    };
    final seenLevels = <String>{};
    for (final l in rows.levels) {
      seenLevels.add(l.levelKey);
      final cellTypeId = l.scope == LevelScope.type
          ? typeIds[l.cellTypeKey] ??
                (throw ArgumentError.value(
                  l.levelKey,
                  'levels',
                  'a level of a cell type that is not shipped',
                ))
          : null;
      final place = CellTypeLevelsCompanion(
        appliesTo: Value(l.scope.storageName),
        cellTypeId: Value(cellTypeId),
        quantity: Value(l.quantity),
        retired: const Value(0),
      );
      final old = oldLevels[l.levelKey];
      if (old == null) {
        await _db
            .into(_db.cellTypeLevels)
            .insert(
              _levelColumns(l.limit).copyWith(
                levelKey: Value(l.levelKey),
                appliesTo: place.appliesTo,
                cellTypeId: place.cellTypeId,
                quantity: place.quantity,
                edited: const Value(0),
                retired: const Value(0),
              ),
            );
        inserted++;
        continue;
      }
      final update = _db.update(_db.cellTypeLevels)
        ..where((x) => x.id.equals(old.id));
      // A level that the user edited keeps its edit and the place it was
      // made for: what it applies to, its cell type and its quantity. Only
      // `retired` follows the file. The edit applies to a run only while
      // that place is the shipped one (`editApplies`, lib/data/seeding;
      // review of the correction round of part b, database B2).
      if (old.edited == 1) {
        if (old.retired == 0) continue;
        await update.write(const CellTypeLevelsCompanion(retired: Value(0)));
        updated++;
        continue;
      }
      final samePlace =
          old.appliesTo == l.scope.storageName &&
          old.cellTypeId == cellTypeId &&
          old.quantity == l.quantity &&
          old.retired == 0;
      if (samePlace && _levelLimit(old) == l.limit) continue;
      await update.write(
        _levelColumns(l.limit).copyWith(
          appliesTo: place.appliesTo,
          cellTypeId: place.cellTypeId,
          quantity: place.quantity,
          retired: place.retired,
        ),
      );
      updated++;
    }
    for (final old in oldLevels.values) {
      if (old.retired == 0 && !seenLevels.contains(old.levelKey)) {
        await (_db.update(_db.cellTypeLevels)
              ..where((x) => x.id.equals(old.id)))
            .write(const CellTypeLevelsCompanion(retired: Value(1)));
        updated++;
      }
    }
    return ShippedWriteReport(
      inserted: inserted,
      updated: updated,
      deleted: deleted,
    );
  }

  @override
  Future<ConnectionSettings> connectionSettings() => _read(() async {
    Future<Object?> pragma(String name) async => (await _pragma(name)).single;

    return ConnectionSettings(
      journalMode: (await pragma('journal_mode'))! as String,
      synchronous: (await pragma('synchronous'))! as int,
      foreignKeys: (await pragma('foreign_keys')) == 1,
      recursiveTriggers: (await pragma('recursive_triggers')) == 1,
    );
  });

  @override
  Future<void> close() async {
    try {
      await guardDatabase(_db.close);
    } finally {
      await _changes.close();
    }
  }

  // Milestone M4: units, cells, settings, levels, notifications (schema
  // version 2; decision D40).

  /// The row of the cell [cellId]; a [StateError] when there is none.
  Future<CellRecord> _cellRecord(int cellId) async =>
      await (_db.select(
        _db.cells,
      )..where((c) => c.id.equals(cellId))).getSingleOrNull() ??
      (throw StateError('no cell $cellId'));

  /// The row of the unit [unitId]; a [StateError] when there is none.
  Future<UnitRecord> _unitRecord(int unitId) async =>
      await (_db.select(
        _db.units,
      )..where((u) => u.id.equals(unitId))).getSingleOrNull() ??
      (throw StateError('no unit $unitId'));

  /// Whether the unit [unitId] is archived.
  Future<bool> _archived(int unitId) async =>
      await (_db.select(
        _db.unitArchives,
      )..where((a) => a.unitId.equals(unitId))).getSingleOrNull() !=
      null;

  /// Refuses with [Refusal.runInProgress] while a run of the unit [unitId] is
  /// in progress: [what] says what cannot change.
  Future<void> _noRunInProgressOn(int unitId, String what) async {
    final inProgress =
        await (_db.select(_db.runs)..where(
              (r) =>
                  r.unitId.equals(unitId) &
                  r.status.equals(RunStatus.inProgress.storageName),
            ))
            .get();
    if (inProgress.isNotEmpty) {
      throw RefusalException(
        Refusal.runInProgress,
        '$what cannot change while a checklist is in progress on the unit',
      );
    }
  }

  /// Refuses with [Refusal.runInProgress] a new [installation] date of the
  /// cell [old] (text `YYYY-MM-DD`, null for none) that changes whether it is
  /// installed at the date of the run in progress on its unit, as
  /// [cellsInstalledAt] reads it (installed on that day or before, or with
  /// no installation date; not removed on that day or before): the values
  /// of that run would no longer meet their cell, and a reading typed would
  /// be hidden (decision D61 (a): "cells cannot be entered while a run is in
  /// progress"; review of task R, data, S1; decision D68 (d)). A correction
  /// that changes nothing at that date is not refused.
  Future<void> _sameCellAtTheRunInProgress(
    CellRecord old,
    String? installation,
  ) async {
    if (installation == old.installationDate) return;
    final inProgress =
        await (_db.select(_db.runs)..where(
              (r) =>
                  r.unitId.equals(old.unitId) &
                  r.status.equals(RunStatus.inProgress.storageName),
            ))
            .get();
    bool installedOn(String day, String? from) =>
        (from == null || from.compareTo(day) <= 0) &&
        (old.removalDate == null || old.removalDate!.compareTo(day) > 0);
    for (final run in inProgress) {
      if (installedOn(run.runDate, old.installationDate) !=
          installedOn(run.runDate, installation)) {
        throw const RefusalException(
          Refusal.runInProgress,
          'the installation date of a cell cannot change which cell is '
          'installed at the date of the checklist in progress on the unit',
        );
      }
    }
  }

  /// Refuses with [Refusal.removalBeforeInstallation] a cell whose
  /// [removal] date would come before its [installation] date (texts
  /// `YYYY-MM-DD`, which compare as the days they are).
  static void _removalNotBeforeInstallation(
    String? installation,
    String? removal,
  ) {
    if (installation != null &&
        removal != null &&
        removal.compareTo(installation) < 0) {
      throw const RefusalException(
        Refusal.removalBeforeInstallation,
        'the removal date of the cell would come before its installation date',
      );
    }
  }

  /// Refuses with [Refusal.cellsOverlap] a write that gives the cell
  /// [cellId] (null for a new cell) of the unit [unitId] the [position], the
  /// [installation] and the [removal] dates, when its life would then overlap
  /// the life of another cell of that position more than it already did
  /// (decision D41 (b)). The life of a cell runs from its installation date
  /// to its removal date, or for ever while it is installed; the day of a
  /// change belongs to both cells, so a removal and an installation on the
  /// same day do not overlap. Only cells that both have an installation date
  /// are compared.
  ///
  /// A file written before this rule (by version 1, or by a tool) may already
  /// hold two cells of one position whose lives overlap: each can still be
  /// corrected or given a removal date. A write is refused only when the
  /// overlap of the cell with another one, after it, holds a day that the
  /// overlap of the two did not hold before it (at another position, or
  /// without an installation date, the cell overlapped nothing): a write that
  /// leaves an existing overlap as it was, or makes it smaller, is kept.
  Future<void> _noNewOverlap(
    int unitId,
    int position, {
    required int? cellId,
    required String? installation,
    required String? removal,
  }) async {
    if (installation == null) return;
    final old = cellId == null ? null : await _cellRecord(cellId);
    final others =
        await (_db.select(_db.cells)..where(
              (c) =>
                  c.unitId.equals(unitId) &
                  c.position.equals(position) &
                  c.installationDate.isNotNull() &
                  (cellId == null
                      ? const Constant(true)
                      : c.id.equals(cellId).not()),
            ))
            .get();
    for (final other in others) {
      final after = _overlap(
        (installation, removal),
        (other.installationDate!, other.removalDate),
      );
      if (after == null) continue;
      final oldInstallation = old?.installationDate;
      final before =
          old == null || old.position != position || oldInstallation == null
          ? null
          : _overlap(
              (oldInstallation, old.removalDate),
              (other.installationDate!, other.removalDate),
            );
      if (before == null || !_within(after, before)) {
        throw const RefusalException(
          Refusal.cellsOverlap,
          'another cell of that position was installed on one of these days',
        );
      }
    }
  }

  /// The days that two lives of cells, each from its installation to its
  /// removal (null: still installed), have in common, or null when they have
  /// none; the day of a removal and an installation is not in common.
  static (String, String?)? _overlap((String, String?) a, (String, String?) b) {
    final start = a.$1.compareTo(b.$1) >= 0 ? a.$1 : b.$1;
    final String? end;
    if (a.$2 == null) {
      end = b.$2;
    } else if (b.$2 == null) {
      end = a.$2;
    } else {
      end = a.$2!.compareTo(b.$2!) <= 0 ? a.$2 : b.$2;
    }
    if (end != null && start.compareTo(end) >= 0) return null;
    return (start, end);
  }

  /// Whether the days [inner] are all days of [outer].
  static bool _within((String, String?) inner, (String, String?) outer) =>
      inner.$1.compareTo(outer.$1) >= 0 &&
      (outer.$2 == null ||
          (inner.$2 != null && inner.$2!.compareTo(outer.$2!) <= 0));

  /// The cells installed at [position] of the unit [unitId], [except] one.
  Future<List<CellRecord>> _installedAt(
    int unitId,
    int position, {
    int? except,
  }) =>
      (_db.select(_db.cells)..where(
            (c) =>
                c.unitId.equals(unitId) &
                c.position.equals(position) &
                c.removalDate.isNull() &
                (except == null
                    ? const Constant(true)
                    : c.id.equals(except).not()),
          ))
          .get();

  CellRow _cellRow(CellRecord r) => CellRow(
    id: r.id,
    unitId: r.unitId,
    cellTypeId: r.cellTypeId,
    position: r.position,
    manufactureDate: r.manufactureDate == null
        ? null
        : ManufactureDate.tryParse(r.manufactureDate!) ??
              (throw StateError('bad date ${r.manufactureDate}')),
    installationDate: _dateOrNull(r.installationDate),
    removalDate: _dateOrNull(r.removalDate),
  );

  @override
  Future<void> correctUnit(int unitId, UnitCorrection correction) =>
      _write(() async {
        final name = correction.name;
        final count = correction.cellCount;
        final options = correction.hardwareOptions;
        _storable(name, 'name');
        for (final o in options ?? const <String>{}) {
          _storable(o, 'hardwareOptions');
        }
        final unit = await _unitRecord(unitId);
        final oldOptions = {
          for (final o in await (_db.select(
            _db.unitHardwareOptions,
          )..where((o) => o.unitId.equals(unitId))).get())
            o.optionKey,
        };
        final countChanges = count != null && count != unit.cellCount;
        final optionsChange =
            options != null &&
            (options.length != oldOptions.length ||
                !options.every(oldOptions.contains));
        if (countChanges || optionsChange) {
          await _noRunInProgressOn(
            unitId,
            'its number of cells and its hardware options',
          );
        }
        if (countChanges) {
          final beyond =
              await (_db.select(_db.cells)..where(
                    (c) =>
                        c.unitId.equals(unitId) &
                        c.removalDate.isNull() &
                        c.position.isBiggerThanValue(count),
                  ))
                  .get();
          if (beyond.isNotEmpty) {
            throw const RefusalException(
              Refusal.cellBeyondCount,
              'an installed cell of the unit is beyond this number of cells',
            );
          }
        }
        await (_db.update(_db.units)..where((u) => u.id.equals(unitId))).write(
          UnitsCompanion(
            name: name == null ? const Value.absent() : Value(name),
            cellCount: count == null ? const Value.absent() : Value(count),
          ),
        );
        if (optionsChange) {
          await (_db.delete(
            _db.unitHardwareOptions,
          )..where((o) => o.unitId.equals(unitId))).go();
          for (final option in options) {
            await _db
                .into(_db.unitHardwareOptions)
                .insert(
                  UnitHardwareOptionsCompanion.insert(
                    unitId: unitId,
                    modelId: unit.modelId,
                    optionKey: option,
                  ),
                );
          }
        }
      }, () => DataChange({DataArea.units}, unitId: unitId));

  @override
  Future<void> deleteUnit(int unitId) => _write(
    () async {
      await _unitRecord(unitId);
      final runs = await (_db.select(
        _db.runs,
      )..where((r) => r.unitId.equals(unitId))).get();
      // A checklist in progress is refused first, whatever the other
      // checklists of the unit (decisions D41 (n) and D42 (a)): the diver
      // completes or cancels it first. The advice of the other refusal, to
      // archive the unit, cannot be followed while it is in progress, as
      // archiving is refused then too.
      if (runs.any((r) => r.status == RunStatus.inProgress.storageName)) {
        throw const RefusalException(
          Refusal.runInProgress,
          'a checklist is in progress on the unit: it is completed or '
          'cancelled first',
        );
      }
      if (runs.isNotEmpty) {
        throw const RefusalException(
          Refusal.recordedRuns,
          'a checklist was recorded on the unit: it is archived, not deleted',
        );
      }
      final cells = await (_db.select(
        _db.cells,
      )..where((c) => c.unitId.equals(unitId))).get();
      for (final c in cells) {
        await (_db.delete(
          _db.cellNotifications,
        )..where((n) => n.cellId.equals(c.id))).go();
      }
      await (_db.delete(_db.cells)..where((c) => c.unitId.equals(unitId))).go();
      await (_db.delete(
        _db.unitHardwareOptions,
      )..where((o) => o.unitId.equals(unitId))).go();
      await (_db.delete(
        _db.unitArchives,
      )..where((a) => a.unitId.equals(unitId))).go();
      await (_db.update(_db.diverSettings)
            ..where((d) => d.defaultUnitId.equals(unitId)))
          .write(const DiverSettingsCompanion(defaultUnitId: Value(null)));
      await (_db.delete(_db.units)..where((u) => u.id.equals(unitId))).go();
    },
    () => DataChange({
      DataArea.units,
      DataArea.cells,
      DataArea.settings,
      DataArea.cellNotifications,
    }, unitId: unitId),
  );

  @override
  Future<void> archiveUnit(int unitId, CalendarDate date) => _write(() async {
    await _unitRecord(unitId);
    await _noRunInProgressOn(unitId, 'whether it is archived');
    if (await _archived(unitId)) return;
    await _db
        .into(_db.unitArchives)
        .insert(
          UnitArchivesCompanion.insert(
            unitId: Value(unitId),
            archivedOn: date.format(),
          ),
        );
  }, () => DataChange({DataArea.units}, unitId: unitId));

  @override
  Future<void> unarchiveUnit(int unitId) => _write(() async {
    await _unitRecord(unitId);
    await (_db.delete(
      _db.unitArchives,
    )..where((a) => a.unitId.equals(unitId))).go();
  }, () => DataChange({DataArea.units}, unitId: unitId));

  @override
  Future<UnitRow?> defaultUnit() => _readConsistently(() async {
    final archived = {
      for (final a in await _db.select(_db.unitArchives).get()) a.unitId,
    };
    final units = [
      for (final u in await (_db.select(
        _db.units,
      )..orderBy([(u) => OrderingTerm.asc(u.id)])).get())
        if (!archived.contains(u.id)) u,
    ];
    if (units.isEmpty) return null;
    final chosen = (await _settingsRecord())?.defaultUnitId;
    final unit = units.length == 1
        ? units.single
        : units.where((u) => u.id == chosen).firstOrNull ?? units.first;
    return _unitRow(unit);
  });

  @override
  Future<void> chooseDefaultUnit(int? unitId) => _write(() async {
    if (unitId != null) {
      await _unitRecord(unitId);
      if (await _archived(unitId)) {
        throw const RefusalException(
          Refusal.archivedUnit,
          'an archived unit is not chosen as the default unit',
        );
      }
    }
    await _writeSettings(DiverSettingsCompanion(defaultUnitId: Value(unitId)));
  }, () => DataChange({DataArea.settings}));

  @override
  Future<DiverSettings> diverSettings() => _read(() async {
    final r = await _settingsRecord();
    return DiverSettings(
      diverName: r?.diverName,
      chosenDefaultUnitId: r?.defaultUnitId,
      measurementSystem: r?.measurementSystem == null
          ? null
          : _enum(
              MeasurementSystem.values,
              (v) => v.storageName,
              r!.measurementSystem!,
            ),
    );
  });

  @override
  Future<void> setDiverName(String? name) => _write(() async {
    _storable(name, 'name');
    await _writeSettings(
      DiverSettingsCompanion(diverName: Value(name == '' ? null : name)),
    );
  }, () => DataChange({DataArea.settings}));

  @override
  Future<void> setMeasurementSystem(MeasurementSystem system) => _write(
    () => _writeSettings(
      DiverSettingsCompanion(measurementSystem: Value(system.storageName)),
    ),
    () => DataChange({DataArea.settings}),
  );

  /// The one row of the settings, or null while none was written.
  Future<DiverSettingsRecord?> _settingsRecord() => (_db.select(
    _db.diverSettings,
  )..where((d) => d.id.equals(_settingsRow))).getSingleOrNull();

  /// Writes [change] on the one row of the settings, created when there is
  /// none, in the transaction of the caller.
  Future<void> _writeSettings(DiverSettingsCompanion change) async {
    if (await _settingsRecord() == null) {
      await _db
          .into(_db.diverSettings)
          .insert(change.copyWith(id: const Value(_settingsRow)));
      return;
    }
    await (_db.update(
      _db.diverSettings,
    )..where((d) => d.id.equals(_settingsRow))).write(change);
  }

  @override
  Future<void> resetLevel(int levelId, ShippedLevelRow shipped) =>
      _write(() async {
        _storable(shipped.cellTypeKey, 'cellTypeKey');
        _storableLevel(shipped.levelKey, shipped.quantity, shipped.limit);
        final row = await (_db.select(
          _db.cellTypeLevels,
        )..where((l) => l.id.equals(levelId))).getSingleOrNull();
        if (row == null) throw StateError('no level $levelId');
        if (row.levelKey != shipped.levelKey) {
          throw ArgumentError.value(
            shipped.levelKey,
            'shipped',
            'not the shipped value of this level',
          );
        }
        final cellTypeId = await _cellTypeIdOf(shipped);
        await (_db.update(
          _db.cellTypeLevels,
        )..where((l) => l.id.equals(levelId))).write(
          _levelColumns(shipped.limit).copyWith(
            appliesTo: Value(shipped.scope.storageName),
            cellTypeId: Value(cellTypeId),
            quantity: Value(shipped.quantity),
            edited: const Value(0),
            retired: const Value(0),
          ),
        );
      }, () => DataChange({DataArea.levels}));

  @override
  Future<CellRow?> cell(int cellId) => _read(() async {
    final r = await (_db.select(
      _db.cells,
    )..where((c) => c.id.equals(cellId))).getSingleOrNull();
    return r == null ? null : _cellRow(r);
  });

  @override
  Future<void> correctCell(
    int cellId, {
    required int cellTypeId,
    required int position,
    required ManufactureDate? manufactureDate,
    required CalendarDate? installationDate,
  }) {
    int? unit;
    return _write(() async {
      final old = await _cellRecord(cellId);
      unit = old.unitId;
      if (cellTypeId != old.cellTypeId || position != old.position) {
        final values = await (_db.select(
          _db.answerValues,
        )..where((v) => v.cellId.equals(cellId))).get();
        if (values.isNotEmpty) {
          throw const RefusalException(
            Refusal.valuesPointToCell,
            'a recorded value points to the cell: its type and its position '
            'are not corrected, the cell is changed',
          );
        }
        await _noRunInProgressOn(
          old.unitId,
          'the type and the position of its cells',
        );
      }
      if (position != old.position) {
        final owner = await _unitRecord(old.unitId);
        if (position > owner.cellCount) {
          throw const RefusalException(
            Refusal.cellBeyondCount,
            'the unit does not have that position',
          );
        }
        if (old.removalDate == null &&
            (await _installedAt(
              old.unitId,
              position,
              except: cellId,
            )).isNotEmpty) {
          throw const RefusalException(
            Refusal.secondInstalledCell,
            'another cell is installed at that position',
          );
        }
      }
      final installation = installationDate?.format();
      await _sameCellAtTheRunInProgress(old, installation);
      _removalNotBeforeInstallation(installation, old.removalDate);
      await _noNewOverlap(
        old.unitId,
        position,
        cellId: cellId,
        installation: installation,
        removal: old.removalDate,
      );
      await (_db.update(_db.cells)..where((c) => c.id.equals(cellId))).write(
        CellsCompanion(
          cellTypeId: Value(cellTypeId),
          position: Value(position),
          manufactureDate: Value(manufactureDate?.format()),
          installationDate: Value(installation),
        ),
      );
    }, () => DataChange({DataArea.cells}, unitId: unit));
  }

  @override
  Future<void> clearCellRemovalDate(int cellId) {
    int? unit;
    return _write(() async {
      final old = await _cellRecord(cellId);
      unit = old.unitId;
      if (old.removalDate == null) return;
      await _noRunInProgressOn(old.unitId, 'the cells installed in it');
      final owner = await _unitRecord(old.unitId);
      if (old.position > owner.cellCount) {
        throw const RefusalException(
          Refusal.cellBeyondCount,
          'the unit no longer has the position of this cell',
        );
      }
      if ((await _installedAt(
        old.unitId,
        old.position,
        except: cellId,
      )).isNotEmpty) {
        throw const RefusalException(
          Refusal.secondInstalledCell,
          'another cell is installed at the position of this cell',
        );
      }
      await _noNewOverlap(
        old.unitId,
        old.position,
        cellId: cellId,
        installation: old.installationDate,
        removal: null,
      );
      await (_db.update(_db.cells)..where((c) => c.id.equals(cellId))).write(
        const CellsCompanion(removalDate: Value(null)),
      );
    }, () => DataChange({DataArea.cells}, unitId: unit));
  }

  @override
  Future<int> changeCell(
    int unitId,
    int position, {
    required int cellTypeId,
    required CalendarDate date,
    ManufactureDate? manufactureDate,
  }) => _write(() async {
    final unit = await _unitRecord(unitId);
    if (position < 1 || position > unit.cellCount) {
      throw const RefusalException(
        Refusal.cellBeyondCount,
        'the unit does not have that position',
      );
    }
    await _noRunInProgressOn(unitId, 'the cells installed in it');
    final day = date.format();
    for (final old in await _installedAt(unitId, position)) {
      _removalNotBeforeInstallation(old.installationDate, day);
      await (_db.update(_db.cells)..where((c) => c.id.equals(old.id))).write(
        CellsCompanion(removalDate: Value(day)),
      );
    }
    // The cells in place are removed on [day]: the new cell, installed on
    // that day, overlaps none of them, but may overlap a cell removed before
    // that the diver dated after [day] (decision D41 (b)).
    await _noNewOverlap(
      unitId,
      position,
      cellId: null,
      installation: day,
      removal: null,
    );
    return _db
        .into(_db.cells)
        .insert(
          CellsCompanion.insert(
            unitId: unitId,
            cellTypeId: cellTypeId,
            position: position,
            manufactureDate: Value(manufactureDate?.format()),
            installationDate: Value(day),
          ),
        );
  }, () => DataChange({DataArea.cells}, unitId: unitId));

  @override
  Future<void> deleteCell(int cellId) {
    int? unit;
    return _write(
      () async {
        final old = await _cellRecord(cellId);
        unit = old.unitId;
        // Which cell is installed at a position does not change under a run
        // (decision D41 (a)); said first, as for a unit (decision D42 (a)):
        // the run is completed or cancelled first.
        await _noRunInProgressOn(old.unitId, 'the cells of the unit');
        final values = await (_db.select(
          _db.answerValues,
        )..where((v) => v.cellId.equals(cellId))).get();
        if (values.isNotEmpty) {
          throw const RefusalException(
            Refusal.valuesPointToCell,
            'a recorded value points to the cell: it is not deleted',
          );
        }
        await (_db.delete(
          _db.cellNotifications,
        )..where((n) => n.cellId.equals(cellId))).go();
        await (_db.delete(_db.cells)..where((c) => c.id.equals(cellId))).go();
      },
      () => DataChange({
        DataArea.cells,
        DataArea.cellNotifications,
      }, unitId: unit),
    );
  }

  @override
  Future<List<CellRow>> cellsInstalledAt(int unitId, CalendarDate date) =>
      _read(() async {
        final day = date.format();
        final rows =
            await (_db.select(_db.cells)
                  ..where(
                    (c) =>
                        c.unitId.equals(unitId) &
                        (c.installationDate.isNull() |
                            c.installationDate.isSmallerOrEqualValue(day)) &
                        (c.removalDate.isNull() |
                            c.removalDate.isBiggerThanValue(day)),
                  )
                  ..orderBy([
                    (c) => OrderingTerm.asc(c.position),
                    (c) => OrderingTerm.asc(c.id),
                  ]))
                .get();
        return [for (final r in rows) _cellRow(r)];
      });

  @override
  Future<int> closedRunsWithValuesOfCellBefore(int cellId, CalendarDate date) =>
      _read(() async {
        final runs = _db.runs;
        final values = _db.answerValues;
        final query =
            _db.selectOnly(runs, distinct: true).join([
                innerJoin(values, values.runId.equalsExp(runs.id)),
              ])
              ..addColumns([runs.id])
              ..where(
                values.cellId.equals(cellId) &
                    runs.status.isIn([
                      RunStatus.completed.storageName,
                      RunStatus.aborted.storageName,
                    ]) &
                    runs.runDate.isSmallerThanValue(date.format()),
              );
        return (await query.get()).length;
      });

  @override
  Future<int> rememberCellNotification(CellNotification notification) {
    int? unit;
    return _write(() async {
      _storable(notification.levelKey, 'levelKey');
      final key = _notificationKey(
        notification.cellId,
        notification.levelKey,
        notification.nearingStart.format(),
      );
      final old = await (_db.select(
        _db.cellNotifications,
      )..where(key)).getSingleOrNull();
      if (old != null &&
          old.state == NotificationState.shown.storageName &&
          notification.state != NotificationState.shown) {
        throw const RefusalException(
          Refusal.shownAlready,
          'this notification was shown: it is never scheduled again',
        );
      }
      final int id;
      if (old == null) {
        id = await _db
            .into(_db.cellNotifications)
            .insert(
              CellNotificationsCompanion.insert(
                cellId: notification.cellId,
                levelKey: notification.levelKey,
                nearingStart: notification.nearingStart.format(),
                state: notification.state.storageName,
              ),
            );
      } else {
        id = old.id;
        await (_db.update(_db.cellNotifications)..where(key)).write(
          CellNotificationsCompanion(
            state: Value(notification.state.storageName),
          ),
        );
      }
      unit = (await _cellRecord(notification.cellId)).unitId;
      return id;
    }, () => DataChange({DataArea.cellNotifications}, unitId: unit));
  }

  /// The one entry of [cellId], [levelKey] and [nearingStart].
  Expression<bool> Function(CellNotifications) _notificationKey(
    int cellId,
    String levelKey,
    String nearingStart,
  ) =>
      (n) =>
          n.cellId.equals(cellId) &
          n.levelKey.equals(levelKey) &
          n.nearingStart.equals(nearingStart);

  @override
  Future<List<CellNotification>> cellNotificationsOf(int cellId) =>
      _read(() => _notifications(cellId));

  @override
  Future<List<CellNotification>> cellNotifications() =>
      _read(() => _notifications(null));

  Future<List<CellNotification>> _notifications(int? cellId) async {
    final rows =
        await (_db.select(_db.cellNotifications)
              ..where(
                (n) => cellId == null
                    ? const Constant(true)
                    : n.cellId.equals(cellId),
              )
              ..orderBy([
                (n) => OrderingTerm.asc(n.cellId),
                (n) => OrderingTerm.asc(n.levelKey),
                (n) => OrderingTerm.asc(n.nearingStart),
              ]))
            .get();
    return [
      for (final r in rows)
        CellNotification(
          id: r.id,
          cellId: r.cellId,
          levelKey: r.levelKey,
          nearingStart: _date(r.nearingStart),
          state: _enum(NotificationState.values, (v) => v.storageName, r.state),
        ),
    ];
  }

  @override
  Future<int> forgetScheduledCellNotifications(int cellId, {String? levelKey}) {
    int? unit;
    return _write(() async {
      unit = (await _cellRecord(cellId)).unitId;
      return (_db.delete(_db.cellNotifications)..where(
            (n) =>
                n.cellId.equals(cellId) &
                n.state.equals(NotificationState.scheduled.storageName) &
                (levelKey == null
                    ? const Constant(true)
                    : n.levelKey.equals(levelKey)),
          ))
          .go();
    }, () => DataChange({DataArea.cellNotifications}, unitId: unit));
  }

  RunRow _runRow(RunRecord r) => RunRow(
    id: r.id,
    unitId: r.unitId,
    definitionId: r.definitionId,
    definitionKey: r.definitionKey,
    status: _enum(RunStatus.values, (v) => v.storageName, r.status),
    abortReason: r.abortReason,
    date: _date(r.runDate),
    time: r.runTime == null ? null : _time(r.runTime!),
    diverName: r.diverName,
    origin: _enum(RunOrigin.values, (v) => v.storageName, r.origin),
    notes: r.notes,
    location: r.location,
    buddy: r.buddy,
    definitionJson: r.definitionJson,
    cellTypesJson: r.cellTypesJson,
    appTextsJson: r.appTextsJson,
    altered: r.altered == 1,
    definitionOrigin: _enum(
      Origin.values,
      (v) => v.storageName,
      r.definitionOrigin,
    ),
    unitCellCount: r.unitCellCount,
    unitHardwareOptions: _texts(r.unitHardwareOptionsJson).toSet(),
    contentHash: r.contentHash,
    contentHashForm: r.contentHashForm,
    startedAt: DateTime.fromMillisecondsSinceEpoch(r.startedAt, isUtc: true),
    lastChangedAt: DateTime.fromMillisecondsSinceEpoch(
      r.lastChangedAt,
      isUtc: true,
    ),
  );
}

T _enum<T extends Enum>(
  List<T> values,
  String Function(T) name,
  String stored,
) => fromStorageName(values, name, stored);

int _bit(bool value) => value ? 1 : 0;

/// The columns of [limit] in `cell_type_levels`: those of its form, the
/// others null.
CellTypeLevelsCompanion _levelColumns(LevelLimit limit) => switch (limit) {
  BoundLevel() => CellTypeLevelsCompanion(
    form: const Value('bound'),
    level: Value(limit.level.storageName),
    side: Value(limit.side.storageName),
    numberRaisesLevel: Value(_bit(limit.numberRaisesLevel)),
    valueUnscaled: Value(_scaled(limit.value)),
    valueScale: Value(limit.value.scale),
    distanceUnscaled: const Value(null),
    distanceScale: const Value(null),
    distanceRaisesLevel: const Value(null),
    unit: Value(limit.unit),
    partKey: const Value(null),
  ),
  ToleranceLevel() => CellTypeLevelsCompanion(
    form: const Value('tolerance'),
    level: Value(limit.level.storageName),
    side: const Value(null),
    numberRaisesLevel: const Value(null),
    valueUnscaled: Value(_scaled(limit.centre)),
    valueScale: Value(limit.centre.scale),
    distanceUnscaled: Value(_scaled(limit.distance)),
    distanceScale: Value(limit.distance.scale),
    distanceRaisesLevel: Value(_bit(limit.distanceRaisesLevel)),
    unit: Value(limit.unit),
    partKey: const Value(null),
  ),
  PartLevel() => CellTypeLevelsCompanion(
    form: const Value('part'),
    level: const Value(null),
    side: const Value(null),
    numberRaisesLevel: const Value(null),
    valueUnscaled: const Value(null),
    valueScale: const Value(null),
    distanceUnscaled: const Value(null),
    distanceScale: const Value(null),
    distanceRaisesLevel: const Value(null),
    unit: const Value(null),
    partKey: Value(limit.partKey),
  ),
  UndecidedLevel() => const CellTypeLevelsCompanion(
    form: Value('undecided'),
    level: Value(null),
    side: Value(null),
    numberRaisesLevel: Value(null),
    valueUnscaled: Value(null),
    valueScale: Value(null),
    distanceUnscaled: Value(null),
    distanceScale: Value(null),
    distanceRaisesLevel: Value(null),
    unit: Value(null),
    partKey: Value(null),
  ),
};

/// The limit that the columns of [r] hold.
LevelLimit _levelLimit(CellTypeLevelRecord r) => switch (r.form) {
  'bound' => BoundLevel(
    level: _enum(WarningLevel.values, (v) => v.storageName, r.level!),
    side: _enum(LimitSide.values, (v) => v.storageName, r.side!),
    numberRaisesLevel: r.numberRaisesLevel == 1,
    value: ExactDecimal.fromScaledInt(r.valueUnscaled!, r.valueScale!),
    unit: r.unit!,
  ),
  'tolerance' => ToleranceLevel(
    level: _enum(WarningLevel.values, (v) => v.storageName, r.level!),
    centre: ExactDecimal.fromScaledInt(r.valueUnscaled!, r.valueScale!),
    distance: ExactDecimal.fromScaledInt(r.distanceUnscaled!, r.distanceScale!),
    distanceRaisesLevel: r.distanceRaisesLevel == 1,
    unit: r.unit!,
  ),
  'part' => PartLevel(r.partKey!),
  'undecided' => const UndecidedLevel(),
  _ => throw StateError('unknown stored form of a level: ${r.form}'),
};

/// [_storable] for the texts of a level, before anything is written; the
/// numbers are checked by [_scaled].
void _storableLevel(String levelKey, String quantity, LevelLimit limit) {
  _storable(levelKey, 'levelKey');
  _storable(quantity, 'quantity');
  switch (limit) {
    case BoundLevel(:final unit) || ToleranceLevel(:final unit):
      _storable(unit, 'unit');
    case PartLevel(:final partKey):
      _storable(partKey, 'partKey');
    case UndecidedLevel():
      break;
  }
}

/// Whether [error] is a failure of SQLite itself, also when it comes from
/// the isolate of the connection, as opposed to a content that this code
/// cannot read.
bool _isFailureOfSqlite(Object error) =>
    (error is DriftRemoteException ? error.remoteCause : error)
        is SqliteException;

/// A row read by `_rowsOf`: its integers as SQLite gives them, its texts
/// as their stored bytes, decoded only when asked.
final class _StoredRow {
  _StoredRow(this._row, this._bytes);

  final TypedResult _row;
  final Map<String, Expression<Uint8List>> _bytes;

  int? integer(GeneratedColumn<int> column) => _row.read(column);

  /// The text of [column] exactly as stored; a [FormatException] when its
  /// bytes are not UTF-8.
  String? text(GeneratedColumn<String> column) =>
      _decodeStored(_row.read(_bytes[column.name]!));
}

/// The byte order mark, U+FEFF, as a character and as UTF-8.
const String _byteOrderMark = '﻿';
const List<int> _byteOrderMarkUtf8 = [0xEF, 0xBB, 0xBF];

/// The text whose UTF-8 bytes are [bytes], exactly: a [FormatException] when
/// they are not UTF-8. Dart's decoder drops one leading U+FEFF; it is put
/// back, so that a text stored with one is read as it is stored.
String? _decodeStored(Uint8List? bytes) {
  if (bytes == null) return null;
  final text = utf8.decode(bytes);
  final leadingMark =
      bytes.length >= _byteOrderMarkUtf8.length &&
      bytes[0] == _byteOrderMarkUtf8[0] &&
      bytes[1] == _byteOrderMarkUtf8[1] &&
      bytes[2] == _byteOrderMarkUtf8[2];
  return leadingMark ? '$_byteOrderMark$text' : text;
}

/// Throws an [ArgumentError], before anything is written, when [text] cannot
/// be stored and read back exactly as it is given:
/// - it holds half of a character, a lone UTF-16 surrogate, which UTF-8
///   cannot encode, so that SQLite would store U+FFFD in its place;
/// - it starts with U+FEFF, which SQLite stores but which Dart's UTF-8
///   decoder, the one that reads every text of the database, drops when the
///   text is read back (review of the corrections, N1).
///
/// Either way the text would be changed without a word. The text itself is
/// not put in the error: a diver typed it (decision D7). [name] says which
/// text it is.
void _storable(String? text, String name) {
  if (text == null) return;
  if (text.startsWith(_byteOrderMark)) {
    throw ArgumentError(
      'starts with U+FEFF (a byte order mark), which the database cannot '
      'give back as it is',
      name,
    );
  }
  for (var i = 0; i < text.length; i++) {
    final unit = text.codeUnitAt(i);
    if (unit < 0xD800 || unit > 0xDFFF) continue;
    final pair =
        unit <= 0xDBFF &&
        i + 1 < text.length &&
        text.codeUnitAt(i + 1) >= 0xDC00 &&
        text.codeUnitAt(i + 1) <= 0xDFFF;
    if (!pair) {
      throw ArgumentError(
        'holds half of a character (a lone surrogate) at index $i, '
        'which the database cannot store as it is',
        name,
      );
    }
    i++;
  }
}

/// The texts of the JSON array [json]; a [FormatException] when it is not an
/// array of texts.
List<String> _texts(String json) {
  final decoded = jsonDecode(json);
  if (decoded is List && decoded.every((e) => e is String)) {
    return decoded.cast<String>();
  }
  throw FormatException('not a JSON array of texts', json);
}

/// The scaled integer of [value] at its own scale; throws an
/// [ArgumentError] before anything is written when it does not fit.
int _scaled(ExactDecimal value) {
  if (!value.fitsScaledInt(value.scale)) {
    throw ArgumentError.value('$value', 'value', 'does not fit the database');
  }
  return value.toScaledInt(value.scale);
}

CalendarDate _date(String text) => switch (CalendarDate.parse(text)) {
  Parsed(:final value) => value,
  Refused() => throw StateError('bad date in the database: $text'),
};

CalendarDate? _dateOrNull(String? text) => text == null ? null : _date(text);

ClockTime _time(String text) => switch (ClockTime.parse(text)) {
  Parsed(:final value) => value,
  Refused() => throw StateError('bad time in the database: $text'),
};
