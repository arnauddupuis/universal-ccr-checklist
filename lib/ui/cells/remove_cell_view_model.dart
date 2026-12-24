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

import '../../core/dates/parse_result.dart';
import '../../data/repositories/units_repository.dart';
import '../../startup/application_data.dart';
import '../../widgets/date_field/date_field.dart' show DateFieldResult;
import '../common/reading_view_model.dart';
import '../common/write_outcome.dart';

/// The view model of the removal of ONE cell with no cell in its place, or
/// of the correction of its removal date ([RemoveCellScreen]). It reads the
/// cell: a null is the cell gone, and the base reads nothing more
/// (decisions D48 (d), D53 (h)). Which of the two it is follows the cell as
/// read: an installed cell is removed, a removed cell has its removal date
/// corrected (decision D40 (f): the dates of a cell can always be
/// corrected). The date takes the value of the first read, today for an
/// installed cell, and is never reset by a later read.
class RemoveCellViewModel extends RowReadingViewModel<CellDetail?> {
  /// The removal of the cell [cellId].
  RemoveCellViewModel({
    required this.diver,
    required this.cellId,
    required super.day,
    required super.log,
  });

  /// The diver's data.
  final DiverData diver;

  /// The cell.
  final int cellId;

  bool _filled = false;
  CalendarDate? _date;
  CalendarDate? _initialDate;
  bool _dateRefused = false;
  bool _busy = false;
  bool _closed = false;
  WriteOutcome<void>? _outcome;

  @override
  String get readFailure => 'The cell to remove could not be read';

  @override
  Future<Stream<DataChange>> changes() async => (await diver.units()).changes();

  @override
  bool concerns(DataChange change) =>
      change.areas.any({DataArea.units, DataArea.cells}.contains);

  @override
  Future<CellDetail?> read(CalendarDate today) async {
    final detail = await (await diver.units()).cell(cellId, today);
    if (detail == null) return null;
    if (!_filled) {
      _filled = true;
      _date = _initialDate = detail.cell.removalDate ?? today;
    }
    return detail;
  }

  @override
  bool isGone(CellDetail? data) => data == null;

  /// What was read last, or null.
  CellDetail? get detail => switch (state) {
    ScreenReady(:final data) => data,
    _ => null,
  };

  /// The removal date the form holds.
  CalendarDate? get date => _date;

  /// Whether a write runs.
  bool get busy => _busy;

  /// How the last write ended, or null.
  WriteOutcome<void>? get outcome => _outcome;

  /// Whether the form holds a change that is not saved.
  bool get dirty => _date != _initialDate || _dateRefused;

  /// The date field says [result].
  void typeDate(DateFieldResult result) {
    switch (result) {
      case Parsed(:final value):
        _date = value;
        _dateRefused = false;
      case Refused():
        _dateRefused = true;
    }
    _outcome = null;
    _notify();
  }

  /// Records the removal date; true once it is kept. False when the date is
  /// refused, the write was refused or failed, or a write already runs.
  Future<bool> save() async {
    final date = _date;
    if (_busy || detail == null || date == null || _dateRefused) return false;
    _busy = true;
    _outcome = null;
    _notify();
    final outcome = await runWrite<void>(
      () async => (await diver.units()).setRemovalDate(cellId, date),
      log: log,
      failure: 'A removal date could not be saved',
    );
    _busy = false;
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
