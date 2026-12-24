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

// Test fixtures: the repositories of the diver's data held in memory, for
// the tests of the screens (tasks G, H and I). Every value they give is a
// TEST FIXTURE that a test puts in; they hold no rule and no domain value.
//
// Each fake records the writes it is asked in [calls], throws [writeFailure]
// from a write when it is set, throws [readFailure] from a read when it is
// set, holds its reads on [holdReads] when it is set, and announces a change
// only when a test calls [emit]: a write of a screen never changes what the
// screen shows by itself, the change signal does.
import 'dart:async';

import 'package:universal_ccr_checklist/core/numbers/exact_decimal.dart';
import 'package:universal_ccr_checklist/data/repositories/diver_settings_repository.dart'
    show DiverSettingsRepository, DiverSettingsView, MeasurementSystem;
import 'package:universal_ccr_checklist/data/repositories/level_editor.dart'
    show EditableLevel, LevelEditor, PartLimitToday, ShippedLevelRow;
import 'package:universal_ccr_checklist/data/repositories/units_repository.dart';

/// What every fake shares: the change signal, the reads held or failed, the
/// writes recorded or failed.
mixin _FakeParts {
  final StreamController<DataChange> _changes =
      StreamController<DataChange>.broadcast();

  /// The writes asked, in order, written as `name(arguments)`.
  final List<String> calls = [];

  /// Thrown by every read while it is set.
  Object? readFailure;

  /// Thrown by every write while it is set.
  Object? writeFailure;

  /// While it is set, every read waits for it to complete.
  Completer<void>? holdReads;

  /// How many reads were asked.
  int reads = 0;

  /// Announces [change], as the layer does once a write is kept.
  void emit(DataChange change) => _changes.add(change);

  /// Whether a screen listens to the change signal.
  bool get hasListener => _changes.hasListener;

  Stream<DataChange> changes() => _changes.stream;

  Future<void> _read() async {
    reads++;
    final hold = holdReads;
    if (hold != null) await hold.future;
    final failure = readFailure;
    if (failure != null) throw failure;
  }

  Future<void> _write(String call) async {
    calls.add(call);
    final failure = writeFailure;
    if (failure != null) throw failure;
  }
}

/// TEST FIXTURE: the units and the cells, in memory.
class FakeUnitsRepository with _FakeParts implements UnitsRepository {
  /// The repository that gives [home] on the home screen.
  FakeUnitsRepository({HomeUnits? home})
    : home = home ?? HomeUnits(const [], defaultUnitId: null);

  /// What [unitsToday] gives, whatever the day.
  HomeUnits home;

  /// What [archivedUnits] gives.
  List<UnitSummary> archived = [];

  /// What [unit] gives, by number; null for a number that is not there.
  Map<int, UnitDetail> units = {};

  /// What [cell] gives, by number.
  Map<int, CellDetail> cells = {};

  /// What [cellTypesOffered] gives.
  List<CellTypeChoice> cellTypes = [];

  /// The days [unitsToday], [unit] and [cell] were asked for, in order.
  final List<CalendarDate> daysAsked = [];

  /// The number that the next unit or cell created gets.
  int nextId = 1000;

  /// What [recordedChecklistsBefore] gives.
  int recordedBefore = 0;

  @override
  Future<HomeUnits> unitsToday(CalendarDate today) async {
    daysAsked.add(today);
    await _read();
    return home;
  }

  @override
  Future<List<UnitSummary>> currentUnits() async {
    await _read();
    return [for (final u in home.units) u.unit];
  }

  @override
  Future<List<UnitSummary>> archivedUnits() async {
    await _read();
    return archived;
  }

  @override
  Future<UnitDetail?> unit(int unitId, CalendarDate today) async {
    daysAsked.add(today);
    await _read();
    return units[unitId];
  }

  @override
  Future<CellDetail?> cell(int cellId, CalendarDate today) async {
    daysAsked.add(today);
    await _read();
    return cells[cellId];
  }

  @override
  Future<List<CellTypeChoice>> cellTypesOffered() async {
    await _read();
    return cellTypes;
  }

  @override
  Future<int> addUnit({
    required int modelId,
    required String name,
    required int cellCount,
    Set<String> hardwareOptions = const {},
  }) async {
    await _write('addUnit($modelId, $name, $cellCount, $hardwareOptions)');
    return nextId++;
  }

  @override
  Future<void> correctUnit(int unitId, UnitCorrection correction) =>
      _write('correctUnit($unitId)');

  @override
  Future<void> deleteUnit(int unitId) => _write('deleteUnit($unitId)');

  @override
  Future<void> archiveUnit(int unitId, CalendarDate date) =>
      _write('archiveUnit($unitId, $date)');

  @override
  Future<void> unarchiveUnit(int unitId) => _write('unarchiveUnit($unitId)');

  @override
  Future<int> addCell(NewCell cell) async {
    await _write('addCell(${cell.unitId}, ${cell.position})');
    return nextId++;
  }

  @override
  Future<void> correctCell(
    int cellId, {
    required int cellTypeId,
    required int position,
    required ManufactureDate? manufactureDate,
    required CalendarDate? installationDate,
  }) => _write('correctCell($cellId)');

  @override
  Future<int> recordedChecklistsBefore(
    int cellId,
    CalendarDate newInstallationDate,
  ) async {
    // A read, as in the repository: not among the writes of [calls].
    await _read();
    return recordedBefore;
  }

  @override
  Future<void> setRemovalDate(int cellId, CalendarDate date) =>
      _write('setRemovalDate($cellId, $date)');

  @override
  Future<void> clearRemovalDate(int cellId) =>
      _write('clearRemovalDate($cellId)');

  @override
  Future<int> changeCell(
    int unitId,
    int position, {
    required int cellTypeId,
    required CalendarDate date,
    ManufactureDate? manufactureDate,
  }) async {
    await _write('changeCell($unitId, $position, $date)');
    return nextId++;
  }

  @override
  Future<void> deleteCell(int cellId) => _write('deleteCell($cellId)');
}

/// TEST FIXTURE: the settings of the diver's data, in memory.
class FakeDiverSettingsRepository
    with _FakeParts
    implements DiverSettingsRepository {
  /// The settings that give [view].
  FakeDiverSettingsRepository({DiverSettingsView? view})
    : view =
          view ??
          DiverSettingsView(
            name: null,
            measurementSystem: null,
            chosenDefaultUnitId: null,
            defaultUnit: null,
            choosableUnits: const [],
          );

  /// What [read] gives.
  DiverSettingsView view;

  @override
  Future<DiverSettingsView> read() async {
    await _read();
    return view;
  }

  @override
  Future<void> setName(String? name) => _write('setName($name)');

  @override
  Future<void> setMeasurementSystem(MeasurementSystem system) =>
      _write('setMeasurementSystem(${system.name})');

  @override
  Future<void> chooseDefaultUnit(int? unitId) =>
      _write('chooseDefaultUnit($unitId)');
}

/// TEST FIXTURE: the editor of the levels, in memory. As the editor does,
/// its change signal gives the changes of the levels only, and a level that
/// is not there is a `DiverRowGoneException` of a level.
class FakeLevelEditor with _FakeParts implements LevelEditor {
  /// What [levels] gives.
  List<EditableLevel> all = [];

  /// What [shippedOf] gives, by number.
  Map<int, ShippedLevelRow> shipped = {};

  /// What [partLimitsOf] gives, by number.
  Map<int, List<PartLimitToday>> partLimits = {};

  @override
  Future<List<EditableLevel>> levels() async {
    await _read();
    return all;
  }

  @override
  Future<EditableLevel> level(int levelId) async {
    await _read();
    return all.where((l) => l.stored.id == levelId).firstOrNull ??
        (throw DiverRowGoneException(DiverRowKind.level, levelId));
  }

  @override
  Stream<DataChange> changes() =>
      super.changes().where((c) => c.areas.contains(DataArea.levels));

  @override
  Future<ShippedLevelRow?> shippedOf(int levelId) async {
    await _read();
    return shipped[levelId];
  }

  @override
  Future<List<PartLimitToday>?> partLimitsOf(int levelId) async {
    await _read();
    return partLimits[levelId];
  }

  @override
  Future<void> editNumber(int levelId, ExactDecimal number) =>
      _write('editNumber($levelId, $number)');

  @override
  Future<void> backToShipped(int levelId) => _write('backToShipped($levelId)');
}
