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

import '../../data/repositories/units_repository.dart';
import '../../startup/application_data.dart';
import '../common/diver_deletions.dart';
import '../common/reading_view_model.dart';
import '../common/write_outcome.dart';

/// The writes of the screen of a cell, each said in place under its own
/// button.
enum CellAction {
  /// Clear the removal date of a cell removed by mistake.
  putBack,

  /// Delete a cell entered by mistake.
  delete,
}

/// The view model of the screen of ONE cell ([CellScreen]): it reads
/// `UnitsRepository.cell` on the day of [day], again on each change of the
/// cells, the units, the levels and the shipped catalogue (the cell types
/// as they apply now judge its age), and again when the day changes. A null
/// from the repository is the cell gone: the base then reads nothing more,
/// also when a new cell takes its number (decisions D48 (d), D53 (h)).
///
/// It clears a removal date through the repository, and deletes a cell
/// entered by mistake ONLY through the seam of the frame ([DiverDeletions],
/// decisions D44 (ac), D45 (o)): never by a call of the repository. A write
/// is shown by the read that the change signal brings, never by itself.
class CellViewModel extends RowReadingViewModel<CellDetail?> {
  /// The screen of the cell [cellId] of [diver], deleted through
  /// [deletions].
  CellViewModel({
    required this.diver,
    required this.deletions,
    required this.cellId,
    required super.day,
    required super.log,
  });

  /// The diver's data.
  final DiverData diver;

  /// The one way to delete a cell.
  final DiverDeletions deletions;

  /// The cell.
  final int cellId;

  /// The areas of the database that the screen of a cell shows.
  static const Set<DataArea> areas = {
    DataArea.cells,
    DataArea.units,
    DataArea.levels,
    DataArea.catalogue,
  };

  CellAction? _running;
  CellAction? _lastAction;
  WriteOutcome<void>? _outcome;
  bool _closed = false;

  @override
  String get readFailure => 'The cell could not be read';

  @override
  Future<Stream<DataChange>> changes() async => (await diver.units()).changes();

  @override
  bool concerns(DataChange change) => change.areas.any(areas.contains);

  @override
  Future<CellDetail?> read(CalendarDate today) async =>
      (await diver.units()).cell(cellId, today);

  @override
  bool isGone(CellDetail? data) => data == null;

  /// The write that runs, or null.
  CellAction? get running => _running;

  /// How the last write ended, and which it was; null before any.
  (CellAction, WriteOutcome<void>)? get lastOutcome {
    final action = _lastAction;
    final outcome = _outcome;
    return action == null || outcome == null ? null : (action, outcome);
  }

  /// Puts a cell removed by mistake back as installed: its removal date is
  /// cleared.
  Future<bool> putBack() => _write(
    CellAction.putBack,
    () async => (await diver.units()).clearRemovalDate(cellId),
    'A removal date could not be cleared',
  );

  /// Deletes the cell, entered by mistake, through the seam of the
  /// deletions; true once the deletion is kept.
  Future<bool> delete() => _write(
    CellAction.delete,
    () => deletions.deleteCell(cellId),
    'A cell could not be deleted',
  );

  /// Runs [write] unless a write already runs (a second touch writes
  /// nothing); true once it is kept.
  Future<bool> _write(
    CellAction action,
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
