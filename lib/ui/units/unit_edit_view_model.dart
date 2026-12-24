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
import '../common/reading_view_model.dart';
import '../common/write_outcome.dart';

/// The view model of the correction of ONE unit ([UnitEditScreen]): it reads
/// the unit as the screen of a unit does (a null is the unit gone, and the
/// base reads nothing more: decisions D48 (d), D53 (h)), and holds what the
/// diver typed and chose. The fields take the values of the first read, and
/// a later read (a change signal) never resets them: it would erase the
/// typing (map I, 4.4).
///
/// The name can always be corrected; the number of cells and the hardware
/// options only within what the model allows (decision D40 (f)), and not on
/// an archived unit (decision D44 (w): its name only). [save] sends only
/// what changed against the unit as read last (a name alone is not refused
/// while a checklist is in progress, its number of cells or options are).
class UnitEditViewModel extends RowReadingViewModel<UnitDetail?> {
  /// The correction of the unit [unitId] of [diver].
  UnitEditViewModel({
    required this.diver,
    required this.unitId,
    required super.day,
    required super.log,
  });

  /// The diver's data.
  final DiverData diver;

  /// The unit.
  final int unitId;

  bool _filled = false;
  String _name = '';
  int _count = 0;
  final Map<String, bool> _fitted = {};
  bool _busy = false;
  bool _closed = false;
  WriteOutcome<void>? _outcome;

  @override
  String get readFailure => 'The unit to correct could not be read';

  @override
  Future<Stream<DataChange>> changes() async => (await diver.units()).changes();

  @override
  bool concerns(DataChange change) =>
      change.areas.any({DataArea.units, DataArea.catalogue}.contains);

  @override
  Future<UnitDetail?> read(CalendarDate today) async {
    final detail = await (await diver.units()).unit(unitId, today);
    if (detail == null) return null;
    final unit = detail.today.unit;
    if (!_filled) {
      _filled = true;
      _name = unit.name;
      _count = unit.cellCount;
    }
    // An option first offered by a later read starts as the unit has it;
    // an answer of the diver is never reset.
    final fitted = {for (final o in unit.options) o.key};
    for (final option in optionsOf(detail)) {
      _fitted.putIfAbsent(option.key, () => fitted.contains(option.key));
    }
    return detail;
  }

  @override
  bool isGone(UnitDetail? data) => data == null;

  /// The unit as read last, or null.
  UnitDetail? get detail => switch (state) {
    ScreenReady(:final data) => data,
    _ => null,
  };

  /// The numbers of cells offered: those the model allows, and the number
  /// of the unit itself, from the smallest.
  static List<int> countsOf(UnitDetail detail) =>
      {...detail.cellCountsAllowed, detail.today.unit.cellCount}.toList()
        ..sort();

  /// The options offered: those of the model, then those the unit has and
  /// the model no longer names.
  static List<NamedOption> optionsOf(UnitDetail detail) {
    final keys = {for (final o in detail.optionsAllowed) o.key};
    return [
      ...detail.optionsAllowed,
      for (final o in detail.today.unit.options)
        if (!keys.contains(o.key)) o,
    ];
  }

  /// The name as typed.
  String get name => _name;

  /// The number of cells chosen.
  int get count => _count;

  /// Whether the option [key] is chosen fitted.
  bool fitted(String key) => _fitted[key] ?? false;

  /// Whether a write runs.
  bool get busy => _busy;

  /// How the last write ended, or null.
  WriteOutcome<void>? get outcome => _outcome;

  /// Whether the name is to be said missing: empty once its spaces are cut.
  bool get nameMissing => _filled && _name.trim().isEmpty;

  /// What would be sent: only what differs from the unit as read last;
  /// null when nothing does.
  UnitCorrection? get correction {
    final d = detail;
    if (d == null) return null;
    final unit = d.today.unit;
    final name = _name == unit.name ? null : _name;
    final archived = unit.archived;
    final count = archived || _count == unit.cellCount ? null : _count;
    final now = {for (final o in unit.options) o.key};
    final chosen = {
      for (final MapEntry(:key, :value) in _fitted.entries)
        if (value) key,
    };
    final same = chosen.length == now.length && chosen.containsAll(now);
    final options = archived || same ? null : chosen;
    if (name == null && count == null && options == null) return null;
    return UnitCorrection(
      name: name,
      cellCount: count,
      hardwareOptions: options,
    );
  }

  /// Whether the form holds a change that is not saved.
  bool get dirty => correction != null;

  /// The diver typed [name].
  void typeName(String name) {
    if (name == _name) return;
    _name = name;
    _changedForm();
  }

  /// The diver chose [count] cells.
  void chooseCount(int? count) {
    if (count == null || count == _count) return;
    _count = count;
    _changedForm();
  }

  /// The diver chose whether the option [key] is [fitted].
  void chooseOption(String key, bool? fitted) {
    if (fitted == null) return;
    _fitted[key] = fitted;
    _changedForm();
  }

  void _changedForm() {
    _outcome = null;
    _notify();
  }

  /// Saves the correction; true once it is kept, or when nothing changed
  /// (nothing is written then). False when the name is missing, the write
  /// was refused or failed, or a write already runs.
  Future<bool> save() async {
    if (_busy || !_filled || detail == null) return false;
    if (_name.trim().isEmpty) {
      _notify();
      return false;
    }
    final correction = this.correction;
    if (correction == null) return true;
    _busy = true;
    _outcome = null;
    _notify();
    final outcome = await runWrite<void>(
      () async => (await diver.units()).correctUnit(unitId, correction),
      log: log,
      failure: 'A unit could not be corrected',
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
