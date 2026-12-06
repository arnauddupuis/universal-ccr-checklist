/// The implementation of [LocalDatabase] on drift. Only `lib/data/db` imports
/// drift (docs/step-7/database.md).
library;

import 'package:drift/drift.dart';

import '../../core/dates/calendar_date.dart';
import '../../core/dates/clock_time.dart';
import '../../core/dates/parse_result.dart';
import '../../core/numbers/exact_decimal.dart';
import 'app_database.dart' hide BatteryValue;
import 'local_database.dart';
import 'manufacture_date.dart';

/// The text that every trigger of immutability puts in its error.
const String closedRunMarker = 'closed run is immutable';

/// [LocalDatabase] on an [AppDriftDatabase].
class DriftLocalDatabase implements LocalDatabase {
  /// Wraps [_db]; [now] gives the time of each change.
  DriftLocalDatabase(this._db, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final AppDriftDatabase _db;
  final DateTime Function() _now;

  int _instant() => _now().toUtc().millisecondsSinceEpoch;

  /// Runs [write] in one transaction, and turns a refusal of the triggers
  /// into a [ClosedRunException].
  Future<T> _write<T>(Future<T> Function() write) async {
    try {
      return await _db.transaction(write);
    } catch (e) {
      if ('$e'.contains(closedRunMarker)) throw ClosedRunException(e);
      rethrow;
    }
  }

  /// Marks the run as changed now. Refused by the database for a completed or
  /// aborted run.
  Future<void> _touch(int runId) async {
    final n = await (_db.update(_db.runs)..where((r) => r.id.equals(runId)))
        .write(RunsCompanion(lastChangedAt: Value(_instant())));
    if (n != 1) throw StateError('no run $runId');
  }

  @override
  Future<int> addModel(NewModel model) => _write(() async {
    final id = await _db
        .into(_db.models)
        .insert(
          ModelsCompanion.insert(
            modelKey: model.modelKey,
            name: model.name,
            origin: model.origin.storageName,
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
  });

  @override
  Future<int> addUnit(NewUnit unit) => _write(() async {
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
    return id;
  });

  @override
  Future<UnitRow?> unit(int id) async {
    final row = await (_db.select(
      _db.units,
    )..where((u) => u.id.equals(id))).getSingleOrNull();
    if (row == null) return null;
    final options = await (_db.select(
      _db.unitHardwareOptions,
    )..where((o) => o.unitId.equals(id))).get();
    return UnitRow(
      id: row.id,
      modelId: row.modelId,
      name: row.name,
      cellCount: row.cellCount,
      hardwareOptions: {for (final o in options) o.optionKey},
    );
  }

  @override
  Future<int> addCellType({
    required String typeKey,
    required CellTechnology technology,
    required List<CellTypeLevel> levels,
  }) => _write(() async {
    final id = await _db
        .into(_db.cellTypes)
        .insert(
          CellTypesCompanion.insert(
            typeKey: typeKey,
            technology: technology.storageName,
          ),
        );
    for (final level in levels) {
      await _db
          .into(_db.cellTypeLevels)
          .insert(
            CellTypeLevelsCompanion.insert(
              cellTypeId: id,
              levelKey: level.levelKey,
              factor: level.factor,
              side: level.side.storageName,
              level: level.level.storageName,
              valueUnscaled: _scaled(level.value),
              valueScale: level.value.scale,
              unit: level.unit,
              numberRaisesLevel: _bit(level.numberRaisesLevel),
              edited: _bit(level.edited),
            ),
          );
    }
    return id;
  });

  @override
  Future<List<CellTypeLevel>> levelsOf(int cellTypeId) async {
    final rows =
        await (_db.select(_db.cellTypeLevels)
              ..where((l) => l.cellTypeId.equals(cellTypeId))
              ..orderBy([(l) => OrderingTerm.asc(l.id)]))
            .get();
    return [
      for (final r in rows)
        CellTypeLevel(
          id: r.id,
          levelKey: r.levelKey,
          factor: r.factor,
          side: _enum(LimitSide.values, (v) => v.storageName, r.side),
          level: _enum(WarningLevel.values, (v) => v.storageName, r.level),
          value: ExactDecimal.fromScaledInt(r.valueUnscaled, r.valueScale),
          unit: r.unit,
          numberRaisesLevel: r.numberRaisesLevel == 1,
          edited: r.edited == 1,
        ),
    ];
  }

  @override
  Future<void> editLevel(int levelId, ExactDecimal value) => _write(() async {
    final n =
        await (_db.update(
          _db.cellTypeLevels,
        )..where((l) => l.id.equals(levelId))).write(
          CellTypeLevelsCompanion(
            valueUnscaled: Value(_scaled(value)),
            valueScale: Value(value.scale),
            edited: const Value(1),
          ),
        );
    if (n != 1) throw StateError('no level $levelId');
  });

  @override
  Future<int> addCell(NewCell cell) => _write(
    () => _db
        .into(_db.cells)
        .insert(
          CellsCompanion.insert(
            unitId: cell.unitId,
            cellTypeId: cell.cellTypeId,
            position: cell.position,
            manufactureDate: Value(cell.manufactureDate?.format()),
            installationDate: Value(cell.installationDate?.format()),
          ),
        ),
  );

  @override
  Future<void> setCellRemovalDate(int cellId, CalendarDate date) => _write(
    () async {
      final n = await (_db.update(_db.cells)..where((c) => c.id.equals(cellId)))
          .write(CellsCompanion(removalDate: Value(date.format())));
      if (n != 1) throw StateError('no cell $cellId');
    },
  );

  @override
  Future<List<CellRow>> cellsOf(int unitId) async {
    final rows =
        await (_db.select(_db.cells)
              ..where((c) => c.unitId.equals(unitId))
              ..orderBy([
                (c) => OrderingTerm.asc(c.position),
                (c) => OrderingTerm.asc(c.id),
              ]))
            .get();
    return [
      for (final r in rows)
        CellRow(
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
        ),
    ];
  }

  @override
  Future<int> addDefinition(NewDefinition definition) => _write(
    () => _db
        .into(_db.checklistDefinitions)
        .insert(
          ChecklistDefinitionsCompanion.insert(
            modelId: definition.modelId,
            definitionKey: definition.definitionKey,
            version: definition.version,
            kind: definition.kind.storageName,
            origin: definition.origin.storageName,
            altered: _bit(definition.altered),
            copiedFromId: Value(definition.copiedFromId),
            bodyJson: definition.bodyJson,
          ),
        ),
  );

  @override
  Future<DefinitionRow?> definition(int id) async {
    final r = await (_db.select(
      _db.checklistDefinitions,
    )..where((d) => d.id.equals(id))).getSingleOrNull();
    if (r == null) return null;
    return DefinitionRow(
      id: r.id,
      modelId: r.modelId,
      definitionKey: r.definitionKey,
      version: r.version,
      kind: _enum(DefinitionKind.values, (v) => v.storageName, r.kind),
      origin: _enum(Origin.values, (v) => v.storageName, r.origin),
      bodyJson: r.bodyJson,
      altered: r.altered == 1,
      copiedFromId: r.copiedFromId,
    );
  }

  @override
  Future<int> startRun(NewRun run) => _write(() {
    final now = _instant();
    return _db
        .into(_db.runs)
        .insert(
          RunsCompanion.insert(
            unitId: run.unitId,
            definitionId: run.definitionId,
            status: RunStatus.inProgress.storageName,
            runDate: run.date.format(),
            runTime: Value(run.time?.format()),
            diverName: Value(run.diverName),
            origin: run.origin.storageName,
            definitionJson: run.definitionJson,
            cellTypesJson: Value(run.cellTypesJson),
            altered: _bit(run.altered),
            startedAt: now,
            lastChangedAt: now,
          ),
        );
  });

  @override
  Future<RunRow?> run(int id) async {
    final r = await (_db.select(
      _db.runs,
    )..where((x) => x.id.equals(id))).getSingleOrNull();
    return r == null ? null : _runRow(r);
  }

  @override
  Future<RunRow?> runInProgress() async {
    final r =
        await (_db.select(_db.runs)
              ..where((x) => x.status.equals(RunStatus.inProgress.storageName)))
            .getSingleOrNull();
    return r == null ? null : _runRow(r);
  }

  @override
  Future<void> saveRunText(int runId, RunTextField field, String? text) =>
      _write(() async {
        final value = Value(text);
        await _updateRun(runId, switch (field) {
          RunTextField.diverName => RunsCompanion(diverName: value),
          RunTextField.notes => RunsCompanion(notes: value),
          RunTextField.location => RunsCompanion(location: value),
          RunTextField.buddy => RunsCompanion(buddy: value),
        });
      });

  @override
  Future<void> saveRunDateTime(int runId, CalendarDate date, ClockTime? time) =>
      _write(
        () => _updateRun(
          runId,
          RunsCompanion(
            runDate: Value(date.format()),
            runTime: Value(time?.format()),
          ),
        ),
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
      _write(() async {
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
  }) => _write(() async {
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
  }) => _write(() async {
    final unscaled = number == null ? null : _scaled(number);
    await _touch(runId);
    final answerId = await _answerId(runId, stepKey);
    final cellId = subject is CellSubject ? subject.cellId : null;
    final battery = subject is BatterySubject ? subject.name : null;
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
  Future<int> recordWarning(NewWarning warning) => _write(() async {
    final limit = warning.limit;
    final value = limit.value;
    await _touch(warning.runId);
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
            limitUnscaled: Value(value == null ? null : _scaled(value)),
            limitScale: Value(value?.scale),
            limitUnit: Value(limit.unit),
            limitNumberRaisesLevel: Value(
              limit.numberRaisesLevel == null
                  ? null
                  : _bit(limit.numberRaisesLevel!),
            ),
            limitSource: Value(limit.source),
            limitEditedByUser: _bit(limit.editedByUser),
          ),
        );
  });

  @override
  Future<void> completeRun(int runId, {required String contentHash}) => _write(
    () => _updateRun(
      runId,
      RunsCompanion(
        status: Value(RunStatus.completed.storageName),
        contentHash: Value(contentHash),
      ),
    ),
  );

  @override
  Future<void> abortRun(
    int runId, {
    required String? reason,
    required String contentHash,
  }) => _write(
    () => _updateRun(
      runId,
      RunsCompanion(
        status: Value(RunStatus.aborted.storageName),
        abortReason: Value(reason),
        contentHash: Value(contentHash),
      ),
    ),
  );

  @override
  Future<void> cancelRun(int runId) => _write(() async {
    final run = await (_db.select(
      _db.runs,
    )..where((r) => r.id.equals(runId))).getSingleOrNull();
    if (run == null) throw StateError('no run $runId');
    await (_db.delete(_db.runs)..where((r) => r.id.equals(runId))).go();
  });

  @override
  Future<List<AnswerRow>> answersOf(int runId) async {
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
  }

  @override
  Future<List<AnswerValueRow>> valuesOf(int runId) async {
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
  }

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
      );

  @override
  Future<List<WarningRow>> warningsOf(int runId) async {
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
            source: r.limitSource,
            editedByUser: r.limitEditedByUser == 1,
          ),
        ),
    ];
  }

  @override
  Future<List<BatteryValue>> batteryValues(int unitId, String name) async {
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
          value: ExactDecimal.fromScaledInt(r.numberUnscaled!, r.numberScale!),
        ),
    ];
  }

  @override
  Future<ConnectionSettings> connectionSettings() async {
    Future<Object?> pragma(String name) async {
      final row = await _db.customSelect('PRAGMA $name').getSingle();
      return row.data.values.single;
    }

    return ConnectionSettings(
      journalMode: (await pragma('journal_mode'))! as String,
      synchronous: (await pragma('synchronous'))! as int,
      foreignKeys: (await pragma('foreign_keys')) == 1,
      recursiveTriggers: (await pragma('recursive_triggers')) == 1,
    );
  }

  @override
  Future<void> close() => _db.close();

  RunRow _runRow(RunRecord r) => RunRow(
    id: r.id,
    unitId: r.unitId,
    definitionId: r.definitionId,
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
    altered: r.altered == 1,
    contentHash: r.contentHash,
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
