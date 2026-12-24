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

/// The settings of the diver that are kept in the database, as the screens
/// read and write them (decision D40 (b)): the diver's name, Metric or
/// Imperial, and the default unit. The theme and the language belong to
/// the phone (lib/data/settings), not here.
///
/// A screen imports this file, never the database layer (decision D43
/// (ag)).
///
/// Pure Dart: no Flutter import.
library;

import '../db/local_database.dart' as db;
import '../format/format_values.dart';
import 'diver_refusal.dart';
import 'units_repository.dart';

export '../db/local_database.dart' show DataArea, DataChange, MeasurementSystem;
export 'diver_refusal.dart'
    show
        DiverRefusal,
        DiverRefusedException,
        DiverRowGoneException,
        DiverRowKind;
export 'units_repository.dart' show NamedOption, UnitSummary;

/// The settings of the diver's data, as the settings screen shows them.
final class DiverSettingsView extends FormatValue {
  /// The settings; the list is copied.
  DiverSettingsView({
    required this.name,
    required this.measurementSystem,
    required this.chosenDefaultUnitId,
    required this.defaultUnit,
    required List<UnitSummary> choosableUnits,
  }) : choosableUnits = List.unmodifiable(choosableUnits);

  /// The diver's name, or null when none is given (never empty).
  final String? name;

  /// Metric or Imperial; null while the diver has not chosen, a state of
  /// its own: REQUIREMENTS.md gives no default ("Units: a setting, Metric
  /// or Imperial.").
  final db.MeasurementSystem? measurementSystem;

  /// The unit the diver chose as the default one, or null when none is
  /// chosen.
  final int? chosenDefaultUnitId;

  /// The default unit by the rule of decision D40 (c) (with one unit, that
  /// one; with several, the one chosen; else the unit created first), or
  /// null when there is no unit that is not archived.
  final UnitSummary? defaultUnit;

  /// The units that may be chosen as the default one: those that are not
  /// archived, by identifier.
  final List<UnitSummary> choosableUnits;

  @override
  List<Object?> get props => [
    name,
    measurementSystem,
    chosenDefaultUnitId,
    defaultUnit,
    choosableUnits,
  ];
}

/// The settings of the diver's data.
abstract interface class DiverSettingsRepository {
  /// The settings as they are kept.
  Future<DiverSettingsView> read();

  /// Records the diver's name; a name empty once its spaces are cut, and
  /// null, are "no name" (decision D43 (q)); another name is stored as
  /// typed. Refuses [DiverRefusal.textNotStorable].
  Future<void> setName(String? name);

  /// Records Metric or Imperial.
  Future<void> setMeasurementSystem(db.MeasurementSystem system);

  /// Records the diver's choice of the default unit, or none when [unitId]
  /// is null. Refuses [DiverRefusal.archivedUnit]. A
  /// [DiverRowGoneException] ([DiverRowKind.unit]) when there is no such
  /// unit (deleted meanwhile, decision D45 (f)).
  Future<void> chooseDefaultUnit(int? unitId);

  /// Every kept write of the database, as the layer announces it.
  Stream<db.DataChange> changes();
}

/// The [DiverSettingsRepository] of [database]; the units are named by
/// [units].
class DatabaseDiverSettingsRepository implements DiverSettingsRepository {
  /// The settings of [database].
  const DatabaseDiverSettingsRepository({
    required this._database,
    required this._units,
  });

  /// Where the settings are.
  final db.LocalDatabase _database;

  /// The units, as the screens name them.
  final UnitsRepository _units;

  @override
  Future<DiverSettingsView> read() async {
    final settings = await _database.diverSettings();
    final choosable = await _units.currentUnits();
    final defaultId = (await _database.defaultUnit())?.id;
    return DiverSettingsView(
      name: settings.diverName,
      measurementSystem: settings.measurementSystem,
      chosenDefaultUnitId: settings.chosenDefaultUnitId,
      defaultUnit: choosable.where((u) => u.id == defaultId).firstOrNull,
      choosableUnits: choosable,
    );
  }

  @override
  Future<void> setName(String? name) async {
    try {
      await _database.setDiverName(
        name == null || name.trim().isEmpty ? null : name,
      );
    } on ArgumentError catch (e) {
      if (e.name == 'name') {
        throw const DiverRefusedException(DiverRefusal.textNotStorable);
      }
      rethrow;
    }
  }

  @override
  Future<void> setMeasurementSystem(db.MeasurementSystem system) =>
      _database.setMeasurementSystem(system);

  @override
  Future<void> chooseDefaultUnit(int? unitId) async {
    Future<void> write() =>
        withDiverRefusals(() => _database.chooseDefaultUnit(unitId));
    if (unitId == null) return write();
    return withRowOf(
      DiverRowKind.unit,
      unitId,
      () async => await _database.unit(unitId) != null,
      write,
    );
  }

  @override
  Stream<db.DataChange> changes() => _database.changes();
}
