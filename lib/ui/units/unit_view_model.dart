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

import '../../core/time/clock.dart';
import '../../data/repositories/runs_repository.dart'
    show RunHead, StartableList;
import '../../data/repositories/units_repository.dart';
import '../../startup/application_data.dart';
import '../common/diver_deletions.dart';
import '../common/reading_view_model.dart';
import '../common/write_outcome.dart';
import '../home/home_view_model.dart' show RunStartWrites, unitsAndRunsChanges;

/// The writes of the screen of a unit, each said in place under its own
/// button.
enum UnitAction {
  /// Archive the unit.
  archive,

  /// Bring it back from the archive.
  unarchive,

  /// Delete it.
  delete,
}

/// The view model of the screen of ONE unit ([UnitScreen]): it reads
/// `UnitsRepository.unit` on the day of [day], again on each change of the
/// units, the cells, the levels, the shipped catalogue and the checklists
/// (a checklist started or ended changes what the screen offers), and again
/// when the day changes. A null from the repository is the unit gone: the
/// base then reads nothing more, also when a new unit takes its number
/// (decisions D48 (d), D53 (h)).
///
/// It archives and brings back the unit through the repository, and deletes
/// it ONLY through the seam of the frame ([DiverDeletions], decision D45
/// (o)): never by a call of the repository. A write is shown by the read
/// that the change signal brings, never by itself.
class UnitViewModel extends RowReadingViewModel<UnitDetail?> {
  /// The screen of the unit [unitId] of [diver], deleted through
  /// [deletions].
  UnitViewModel({
    required this.diver,
    required this.deletions,
    required this.unitId,
    required super.day,
    required super.log,
  });

  /// The diver's data.
  final DiverData diver;

  /// The one way to delete a unit.
  final DiverDeletions deletions;

  /// The unit.
  final int unitId;

  /// The areas of the database that the screen of a unit shows.
  static const Set<DataArea> areas = {
    DataArea.units,
    DataArea.cells,
    DataArea.levels,
    DataArea.catalogue,
    DataArea.runs,
  };

  UnitAction? _running;
  UnitAction? _lastAction;
  WriteOutcome<void>? _outcome;
  bool _closed = false;

  @override
  String get readFailure => 'The unit could not be read';

  @override
  Future<Stream<DataChange>> changes() async => (await diver.units()).changes();

  @override
  bool concerns(DataChange change) => change.areas.any(areas.contains);

  @override
  Future<UnitDetail?> read(CalendarDate today) async =>
      (await diver.units()).unit(unitId, today);

  @override
  bool isGone(UnitDetail? data) => data == null;

  /// The write that runs, or null.
  UnitAction? get running => _running;

  /// How the last write ended, and which it was; null before any.
  (UnitAction, WriteOutcome<void>)? get lastOutcome {
    final action = _lastAction;
    final outcome = _outcome;
    return action == null || outcome == null ? null : (action, outcome);
  }

  /// Archives the unit on the day of today (decision D40 (d)).
  Future<bool> archive() => _write(
    UnitAction.archive,
    () async => (await diver.units()).archiveUnit(unitId, day.today),
    'A unit could not be archived',
  );

  /// Brings the unit back from the archive.
  Future<bool> unarchive() => _write(
    UnitAction.unarchive,
    () async => (await diver.units()).unarchiveUnit(unitId),
    'A unit could not be brought back',
  );

  /// Deletes the unit through the seam of the deletions; true once the
  /// deletion is kept.
  Future<bool> delete() => _write(
    UnitAction.delete,
    () => deletions.deleteUnit(unitId),
    'A unit could not be deleted',
  );

  /// Runs [write] unless a write already runs (a second touch writes
  /// nothing); true once it is kept.
  Future<bool> _write(
    UnitAction action,
    Future<void> Function() write,
    String failure,
  ) async {
    if (_running != null) return false;
    _running = action;
    _lastAction = action;
    _outcome = null;
    _notify();
    final outcome = await runWrite<void>(write, log: log, failure: failure);
    _running = null;
    _outcome = outcome;
    _notify();
    return outcome is WriteDone<void>;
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

/// What the section "Checklists" of the screen of a unit shows: the
/// checklist in progress, on this unit or another, and the lists that the
/// runs repository says can be started on this unit.
final class UnitRuns {
  /// The run [running] in progress, if any, and the lists [startable].
  UnitRuns({required this.running, required List<StartableList> startable})
    : startable = List.unmodifiable(startable);

  /// The checklist in progress, on any unit, or null.
  final RunHead? running;

  /// The lists that can be started on the unit, in the order of its model
  /// file; empty for an archived unit, a model no longer shipped, or a unit
  /// gone.
  final List<StartableList> startable;
}

/// The view model of the section "Checklists" of the screen of ONE unit
/// (task E of the trip build): it reads the runs repository (the run in
/// progress, the lists that can be started on the unit [unitId]), again
/// when a run is started, closed or cancelled (`DataArea.runs`, NEVER
/// `DataArea.runContent`: a field saved in a run wakes nothing here, the
/// plan of the trip build, risk 5), when the unit is archived or brought
/// back, when a cell of a unit changes (a refusal for the cells is then
/// forgotten), and when the shipped catalogue changes; and it starts a checklist
/// on the unit ([RunStartWrites]). The screen of the unit says when the
/// unit is gone ([UnitViewModel]): this one is a part of it, not a screen
/// of a row.
class UnitRunsViewModel extends ReadingViewModel<UnitRuns> with RunStartWrites {
  /// The checklists of the unit [unitId] of [diver]. [now] gives the date,
  /// the time and the moment of a start: by default the clock of [day]
  /// ([AppDay.now]), the clock of the screens ([RunStartWrites]).
  UnitRunsViewModel({
    required this.diver,
    required this.unitId,
    required super.day,
    required super.log,
    Now? now,
  }) : now = now ?? day.now;

  /// The diver's data.
  @override
  final DiverData diver;

  /// The unit.
  final int unitId;

  /// The clock of a start: its date, its time and its moment.
  @override
  final Now now;

  /// The areas of the units that change what can be started, or whether a
  /// start is refused (the cells: a refusal for the cells is forgotten when
  /// a cell is entered, review of task E, "Should" 2).
  static const Set<DataArea> areas = {
    DataArea.units,
    DataArea.cells,
    DataArea.catalogue,
  };

  @override
  String get readFailure => 'The checklists of a unit could not be read';

  @override
  Future<Stream<DataChange>> changes() async =>
      unitsAndRunsChanges(await diver.units(), await diver.runs(), areas);

  @override
  bool concerns(DataChange change) {
    forgetSaidOn(change);
    return change.areas.any(areas.contains) ||
        change.areas.contains(DataArea.runs);
  }

  @override
  Future<UnitRuns> read(CalendarDate today) async {
    final runs = await diver.runs();
    final running = await runs.inProgress();
    final startable = running == null
        ? await runs.startableLists(unitId)
        : const <StartableList>[];
    return UnitRuns(running: running, startable: startable);
  }
}
