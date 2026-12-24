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

/// What the form of a cell reads: the unit, the cell when it is corrected,
/// and the cell types that a cell may take.
final class CellFormData {
  /// The form of [cell] (null for a new cell) of [unit], with [types].
  const CellFormData({
    required this.unit,
    required this.cell,
    required this.types,
  });

  /// The unit of the cell.
  final UnitSummary unit;

  /// The cell corrected, or null for a new cell.
  final CellView? cell;

  /// The cell types offered (`UnitsRepository.cellTypesOffered`): every
  /// type on every unit (Arnaud's answer R9 (a): "a) yes").
  final List<CellTypeChoice> types;
}

/// Where a touch on "Save the cell" leads.
sealed class CellSaveStep {
  const CellSaveStep();
}

/// The cell is saved, or nothing had changed: the form closes.
final class CellSaved extends CellSaveStep {
  /// Saved.
  const CellSaved();
}

/// The form stays: something is missing or refused, said in place, or a
/// write already runs.
final class CellStays extends CellSaveStep {
  /// Stays.
  const CellStays();
}

/// Before a corrected installation date is saved, the diver is told how
/// many recorded checklists hold values of the cell dated before it, when
/// that number is not zero (decisions D40 (g), D44 (y)); then
/// [CellFormViewModel.confirmSave] saves.
final class CellAsks extends CellSaveStep {
  /// [count] recorded checklists before [date].
  const CellAsks(this.count, this.date);

  /// How many.
  final int count;

  /// The new installation date.
  final CalendarDate date;
}

/// The view model of the one form of a cell, new or corrected (decision
/// D44 (ad)). It reads ONE row, the unit of a new cell or the cell
/// corrected, with the cell types offered: a null is the row gone, and the
/// base reads nothing more (decisions D48 (d), D53 (h)). The fields take
/// the values of the first read; a later read never resets them, which
/// would erase the typing.
///
/// - A new cell: no type selected (decision D44 (ab)), no date; its
///   position is the one it was opened at.
/// - A corrected cell: its type, position and dates as read; on an
///   archived unit, its dates only (decision D44 (w)): its type and its
///   position are sent as read.
/// - A manufacture date after the installation date is refused by the form
///   (decision D44 (aa)); a field whose text is refused saves nothing.
/// - A corrected installation date asks first how many recorded checklists
///   hold values of the cell before it, said only when it is not zero
///   (decision D44 (y)).
class CellFormViewModel extends RowReadingViewModel<CellFormData?> {
  /// The form of a new cell at [position] of the unit [unitId].
  CellFormViewModel.newCell({
    required this.diver,
    required int this._unitId,
    required int position,
    required super.day,
    required super.log,
  }) : _cellId = null,
       _position = position,
       _initialPosition = position;

  /// The correction of the cell [cellId].
  CellFormViewModel.correct({
    required this.diver,
    required int this._cellId,
    required super.day,
    required super.log,
  }) : _unitId = null,
       _position = 0,
       _initialPosition = 0;

  /// The diver's data.
  final DiverData diver;

  final int? _unitId;
  final int? _cellId;

  bool _filled = false;
  int? _typeId;
  int? _initialTypeId;
  int _position;
  int _initialPosition;
  ManufactureDate? _made;
  ManufactureDate? _initialMade;
  bool _madeRefused = false;
  CalendarDate? _installed;
  CalendarDate? _initialInstalled;
  bool _installedRefused = false;
  bool _tried = false;
  bool _busy = false;
  bool _closed = false;
  WriteOutcome<Object?>? _outcome;

  /// Whether the form corrects a cell (false: a new cell).
  bool get correcting => _cellId != null;

  @override
  String get readFailure => 'The form of a cell could not be read';

  @override
  Future<Stream<DataChange>> changes() async => (await diver.units()).changes();

  @override
  bool concerns(DataChange change) => change.areas.any(
    {DataArea.units, DataArea.cells, DataArea.catalogue}.contains,
  );

  @override
  Future<CellFormData?> read(CalendarDate today) async {
    final units = await diver.units();
    final CellFormData data;
    final cellId = _cellId;
    if (cellId != null) {
      final detail = await units.cell(cellId, today);
      if (detail == null) return null;
      data = CellFormData(
        unit: detail.unit,
        cell: detail.cell,
        types: await units.cellTypesOffered(),
      );
    } else {
      final detail = await units.unit(_unitId!, today);
      if (detail == null) return null;
      data = CellFormData(
        unit: detail.today.unit,
        cell: null,
        types: await units.cellTypesOffered(),
      );
    }
    final cell = data.cell;
    if (!_filled && cell != null) {
      _typeId = _initialTypeId = cell.cellTypeId;
      _position = _initialPosition = cell.position;
      _made = _initialMade = cell.manufactureDate;
      _installed = _initialInstalled = cell.installationDate;
    }
    _filled = true;
    return data;
  }

  @override
  bool isGone(CellFormData? data) => data == null;

  /// What was read last, or null.
  CellFormData? get data => switch (state) {
    ScreenReady(:final data) => data,
    _ => null,
  };

  /// Whether only the dates can be corrected: a cell of an archived unit
  /// (decision D44 (w)).
  bool get datesOnly => data?.unit.archived ?? false;

  /// The positions offered to a corrected cell: those of its unit, and its
  /// own when it stands beyond them.
  static List<int> positionsOf(CellFormData data) => {
    for (var p = 1; p <= data.unit.cellCount; p++) p,
    if (data.cell case final cell?) cell.position,
  }.toList()..sort();

  /// The cell type chosen, or null.
  int? get typeId => _typeId;

  /// The position.
  int get position => _position;

  /// The manufacture date the form holds (the last one accepted).
  ManufactureDate? get made => _made;

  /// The installation date the form holds (the last one accepted).
  CalendarDate? get installed => _installed;

  /// Whether a write runs.
  bool get busy => _busy;

  /// How the last write ended, or null.
  WriteOutcome<Object?>? get outcome => _outcome;

  /// Whether to say that a type must be chosen: after a touch on "Save".
  bool get typeMissing => _tried && _typeId == null;

  /// Whether to say that the manufacture date is after the installation
  /// date (decision D44 (aa)): after a touch on "Save".
  bool get madeAfterInstalled => _tried && madeAfter(_made, _installed);

  /// Whether the form holds a change that is not saved.
  bool get dirty =>
      _typeId != _initialTypeId ||
      _position != _initialPosition ||
      _made != _initialMade ||
      _madeRefused ||
      _installed != _initialInstalled ||
      _installedRefused;

  /// The diver chose the type [id].
  void chooseType(int? id) {
    if (id == null || id == _typeId || datesOnly) return;
    _typeId = id;
    _changed();
  }

  /// The diver chose the position [position].
  void choosePosition(int? position) {
    if (position == null || position == _position || datesOnly) return;
    _position = position;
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

  /// The installation date field says [result].
  void typeInstalled(DateFieldResult result) {
    switch (result) {
      case Parsed(:final value):
        _installed = value;
        _installedRefused = false;
      case Refused():
        _installedRefused = true;
    }
    _changed();
  }

  void _changed() {
    _outcome = null;
    _notify();
  }

  /// Saves the cell, or says what stops it.
  Future<CellSaveStep> save() async {
    final read = data;
    if (_busy || read == null) return const CellStays();
    _tried = true;
    if (_typeId == null ||
        _madeRefused ||
        _installedRefused ||
        madeAfter(_made, _installed)) {
      _notify();
      return const CellStays();
    }
    if (!correcting) return _write(read);
    if (!dirty) return const CellSaved();
    final installed = _installed;
    if (installed != null && installed != _initialInstalled) {
      _busy = true;
      _outcome = null;
      _notify();
      final counted = await runWrite<int>(
        () async =>
            (await diver.units()).recordedChecklistsBefore(_cellId!, installed),
        log: log,
        failure: 'The recorded checklists of a cell could not be counted',
      );
      _busy = false;
      switch (counted) {
        case WriteDone(value: final count) when count > 0:
          _notify();
          return CellAsks(count, installed);
        case WriteDone():
          break;
        default:
          _outcome = counted;
          _notify();
          return const CellStays();
      }
    }
    return _write(read);
  }

  /// Saves the cell once the diver confirmed the new installation date.
  Future<CellSaveStep> confirmSave() async {
    final read = data;
    if (_busy || read == null) return const CellStays();
    return _write(read);
  }

  Future<CellSaveStep> _write(CellFormData read) async {
    final typeId = _typeId!;
    _busy = true;
    _outcome = null;
    _notify();
    final cellId = _cellId;
    final outcome = cellId == null
        ? await runWrite<Object?>(
            () async => (await diver.units()).addCell(
              NewCell(
                unitId: _unitId!,
                cellTypeId: typeId,
                position: _position,
                manufactureDate: _made,
                installationDate: _installed,
              ),
            ),
            log: log,
            failure: 'A cell could not be added',
          )
        : await runWrite<Object?>(
            () async => (await diver.units()).correctCell(
              cellId,
              // On an archived unit only the dates change (decision D44
              // (w)): the type and the position are sent as read.
              cellTypeId: datesOnly ? read.cell!.cellTypeId : typeId,
              position: datesOnly ? read.cell!.position : _position,
              manufactureDate: _made,
              installationDate: _installed,
            ),
            log: log,
            failure: 'A cell could not be corrected',
          );
    _busy = false;
    _outcome = outcome;
    _notify();
    return outcome is WriteDone<Object?>
        ? const CellSaved()
        : const CellStays();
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
