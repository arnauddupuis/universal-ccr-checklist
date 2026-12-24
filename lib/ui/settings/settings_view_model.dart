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

import 'dart:async';

import '../../data/repositories/diver_settings_repository.dart';
import '../../data/repositories/units_repository.dart' show CalendarDate;
import '../../startup/application_data.dart';
import '../common/reading_view_model.dart';
import '../common/write_outcome.dart';

/// What the part of the settings that lives in the database shows: the
/// diver's settings (the name, Metric or Imperial, the units and the default
/// one) and the archived units.
final class SettingsData {
  /// The [settings] and the [archived] units, read once
  /// [nameWritesBefore] writes of the name had been saved.
  SettingsData({
    required this.settings,
    required List<UnitSummary> archived,
    this.nameWritesBefore = 0,
  }) : archived = List.unmodifiable(archived);

  /// The diver's settings.
  final DiverSettingsView settings;

  /// The archived units, by identifier (decision D44 (j)).
  final List<UnitSummary> archived;

  /// How many writes of the name had been saved when this read started:
  /// a read that started before the last one was saved may hold an older
  /// name (decision D56 (j)).
  final int nameWritesBefore;
}

/// The three writes of the settings, each with its own outcome.
enum SettingsWrite {
  /// The diver's name.
  name,

  /// Metric or Imperial.
  measurement,

  /// The default unit.
  defaultUnit,
}

/// The view model of the part of the settings that lives in the database
/// (decision D40 (b)): it reads through the repositories of [diver], never
/// the layer, reads again on each change of the settings, the units or the
/// catalogue (a name of a model), and when the day changes. The theme and
/// the language are the shell's (`ShellSettings`): the screen draws them at
/// once, never waiting for this one (decision D45 (b)).
///
/// A write never changes what the screen shows by itself: the change signal
/// brings the read that shows it. Each write keeps the outcome of the last
/// call of its kind, so that the screen says why the last change was not
/// saved; a later change that is saved clears it.
class SettingsViewModel extends ReadingViewModel<SettingsData> {
  /// The settings of [diver], on [day]; a failure is logged to `log`.
  SettingsViewModel({
    required this.diver,
    required super.day,
    required super.log,
  });

  /// The diver's data.
  final DiverData diver;

  /// The areas of the database that the settings show.
  static const Set<DataArea> areas = {
    DataArea.settings,
    DataArea.units,
    DataArea.catalogue,
  };

  final Map<SettingsWrite, WriteOutcome<void>> _outcomes = {};
  final Map<SettingsWrite, int> _asked = {};
  final Map<SettingsWrite, int> _running = {};
  int _nameWritesSaved = 0;
  bool _closed = false;

  @override
  String get readFailure => 'The settings could not be read';

  @override
  Future<Stream<DataChange>> changes() async =>
      (await diver.diverSettings()).changes();

  @override
  bool concerns(DataChange change) => change.areas.any(areas.contains);

  @override
  Future<SettingsData> read(CalendarDate today) async {
    final nameWritesBefore = _nameWritesSaved;
    final settings = await (await diver.diverSettings()).read();
    final archived = await (await diver.units()).archivedUnits();
    return SettingsData(
      settings: settings,
      archived: archived,
      nameWritesBefore: nameWritesBefore,
    );
  }

  /// Whether [shown] was read before the last write of the name was saved:
  /// the name it holds may be older than the one the diver typed, until the
  /// read that follows that write comes back (decision D56 (j)).
  bool olderThanLastName(SettingsData shown) =>
      shown.nameWritesBefore < _nameWritesSaved;

  /// The outcome of the last write of [write] when it was not saved (a
  /// refusal, a row gone, a failure); null when it was saved or none ran.
  WriteOutcome<void>? outcomeOf(SettingsWrite write) => _outcomes[write];

  /// Whether a write of [write] has not ended yet.
  bool isWriting(SettingsWrite write) => (_running[write] ?? 0) > 0;

  /// Records the diver's name as typed; a name of spaces is no name
  /// (decision D43 (q)): the repository decides it.
  Future<void> setName(String name) => _write(
    SettingsWrite.name,
    () async => (await diver.diverSettings()).setName(name),
    'The name of the diver could not be saved',
  );

  /// Records Metric or Imperial.
  Future<void> setMeasurementSystem(MeasurementSystem system) => _write(
    SettingsWrite.measurement,
    () async => (await diver.diverSettings()).setMeasurementSystem(system),
    'Metric or Imperial could not be saved',
  );

  /// Records the unit [unitId] as the diver's default unit.
  Future<void> chooseDefaultUnit(int unitId) => _write(
    SettingsWrite.defaultUnit,
    () async => (await diver.diverSettings()).chooseDefaultUnit(unitId),
    'The default unit could not be saved',
  );

  Future<void> _write(
    SettingsWrite kind,
    Future<void> Function() write,
    String failure,
  ) async {
    final number = _asked[kind] = (_asked[kind] ?? 0) + 1;
    _running[kind] = (_running[kind] ?? 0) + 1;
    _notify();
    final outcome = await runWrite(write, log: log, failure: failure);
    _running[kind] = _running[kind]! - 1;
    if (kind == SettingsWrite.name && outcome is WriteDone<void>) {
      // A read that starts now sees the name saved; it is asked here, so
      // that one follows for sure, whatever the change signal does.
      _nameWritesSaved++;
      unawaited(reload());
    }
    // Only the last call of a kind says how it went.
    if (number == _asked[kind]) {
      if (outcome is WriteDone<void>) {
        _outcomes.remove(kind);
      } else {
        _outcomes[kind] = outcome;
      }
    }
    _notify();
  }

  void _notify() {
    if (!_closed) notifyListeners();
  }

  @override
  void dispose() {
    _closed = true;
    super.dispose();
  }
}
