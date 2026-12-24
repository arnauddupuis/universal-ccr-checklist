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
import '../../widgets/manufacture_date_field/manufacture_date_field.dart'
    show ManufactureDateResult;
import '../common/reading_view_model.dart';
import '../common/write_outcome.dart';
import 'cell_parts.dart';

/// What the change of a cell reads: the unit, and the cell types offered.
final class CellChangeData {
  /// The change on [unit], with [types].
  const CellChangeData({required this.unit, required this.types});

  /// The unit, with its installed cells.
  final UnitDetail unit;

  /// The cell types offered to the new cell (every type on every unit,
  /// Arnaud's answer R9 (a): "a) yes").
  final List<CellTypeChoice> types;
}

/// The view model of the change of the cell at ONE position of ONE unit
/// ([ChangeCellScreen]). It reads that unit, with the cell types offered: a
/// null is the unit gone, and the base reads nothing more (decisions D48
/// (d), D53 (h)). The fields take the values of the first read and are never
/// reset by a later one.
///
/// REQUIREMENTS.md, line 179: the diver tells the application that the cell
/// was changed, "this sets the change date to now": the date starts on the
/// day of today, and the diver can type another past date (decision D40
/// (e)). The type of the cell in place is proposed when it is offered
/// (decision D44 (ab)). One write, `changeCell`, for one position: the
/// cell in place gets its removal date and the new cell its installation
/// date, the same day (decision D40 (e)); cells are changed one by one
/// (REQUIREMENTS.md, line 132).
class ChangeCellViewModel extends RowReadingViewModel<CellChangeData?> {
  /// The change of the cell at [position] of the unit [unitId].
  ChangeCellViewModel({
    required this.diver,
    required this.unitId,
    required this.position,
    required super.day,
    required super.log,
  });

  /// The diver's data.
  final DiverData diver;

  /// The unit.
  final int unitId;

  /// The position, from 1.
  final int position;

  bool _filled = false;
  CalendarDate? _date;
  CalendarDate? _initialDate;
  bool _dateRefused = false;
  int? _typeId;
  int? _initialTypeId;
  ManufactureDate? _made;
  bool _madeRefused = false;
  bool _tried = false;
  bool _busy = false;
  bool _closed = false;
  WriteOutcome<int>? _outcome;

  @override
  String get readFailure => 'The unit of a change of cell could not be read';

  @override
  Future<Stream<DataChange>> changes() async => (await diver.units()).changes();

  @override
  bool concerns(DataChange change) => change.areas.any(
    {DataArea.units, DataArea.cells, DataArea.catalogue}.contains,
  );

  @override
  Future<CellChangeData?> read(CalendarDate today) async {
    final units = await diver.units();
    final unit = await units.unit(unitId, today);
    if (unit == null) return null;
    final data = CellChangeData(
      unit: unit,
      types: await units.cellTypesOffered(),
    );
    if (!_filled) {
      _filled = true;
      // The change date is now (REQUIREMENTS.md, line 179).
      _date = _initialDate = today;
      final inPlace = cellsInPlace(data);
      if (inPlace.length == 1 &&
          data.types.any((t) => t.id == inPlace.single.cellTypeId)) {
        _typeId = _initialTypeId = inPlace.single.cellTypeId;
      }
    }
    return data;
  }

  @override
  bool isGone(CellChangeData? data) => data == null;

  /// What was read last, or null.
  CellChangeData? get data => switch (state) {
    ScreenReady(:final data) => data,
    _ => null,
  };

  /// The cells installed at the position: one as a rule, several only in an
  /// old file, none when no cell is entered there.
  List<CellView> cellsInPlace(CellChangeData data) => [
    for (final p in data.unit.today.positions)
      if (p.position == position)
        for (final c in p.cells) c.cell,
  ];

  /// The latest installation date of the cells in place: no change is dated
  /// before it (the repository refuses it too).
  CalendarDate? earliestOf(CellChangeData data) {
    CalendarDate? latest;
    for (final cell in cellsInPlace(data)) {
      final d = cell.installationDate;
      if (d != null && (latest == null || d.isAfter(latest))) latest = d;
    }
    return latest;
  }

  /// The date of the change the form holds.
  CalendarDate? get date => _date;

  /// The type of the new cell, or null.
  int? get typeId => _typeId;

  /// The manufacture date of the new cell the form holds.
  ManufactureDate? get made => _made;

  /// Whether a write runs.
  bool get busy => _busy;

  /// How the last write ended, or null.
  WriteOutcome<int>? get outcome => _outcome;

  /// Whether to say that a type must be chosen: after a touch on the
  /// button.
  bool get typeMissing => _tried && _typeId == null;

  /// Whether to say that the manufacture date of the new cell is after the
  /// date of the change, its installation date (decision D44 (aa)).
  bool get madeAfterChange => _tried && madeAfter(_made, _date);

  /// Whether the form holds a change that is not saved.
  bool get dirty =>
      _date != _initialDate ||
      _dateRefused ||
      _typeId != _initialTypeId ||
      _made != null ||
      _madeRefused;

  /// The date field says [result].
  void typeDate(DateFieldResult result) {
    switch (result) {
      case Parsed(:final value):
        _date = value;
        _dateRefused = false;
      case Refused():
        _dateRefused = true;
    }
    _changed();
  }

  /// The diver chose the type [id].
  void chooseType(int? id) {
    if (id == null || id == _typeId) return;
    _typeId = id;
    _changed();
  }

  /// The manufacture date field says [result].
  void typeMade(ManufactureDateResult result) {
    switch (result) {
      case Parsed(:final value):
        _made = value;
        _madeRefused = false;
      case Refused():
        _madeRefused = true;
    }
    _changed();
  }

  void _changed() {
    _outcome = null;
    _notify();
  }

  /// Changes the cell; true once the change is kept. False when something
  /// is missing or refused, said in place, or a write already runs.
  Future<bool> change() async {
    if (_busy || data == null) return false;
    _tried = true;
    final date = _date;
    final typeId = _typeId;
    if (date == null ||
        _dateRefused ||
        typeId == null ||
        _madeRefused ||
        madeAfter(_made, date)) {
      _notify();
      return false;
    }
    _busy = true;
    _outcome = null;
    _notify();
    final outcome = await runWrite<int>(
      () async => (await diver.units()).changeCell(
        unitId,
        position,
        cellTypeId: typeId,
        date: date,
        manufactureDate: _made,
      ),
      log: log,
      failure: 'A cell could not be changed',
    );
    _busy = false;
    _outcome = outcome;
    _notify();
    return outcome is WriteDone<int>;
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
