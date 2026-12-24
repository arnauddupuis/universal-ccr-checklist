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

import '../../data/repositories/catalogue_repository.dart';
import '../../data/repositories/units_repository.dart';
import '../../startup/application_data.dart';
import '../common/reading_view_model.dart';
import '../common/write_outcome.dart';

/// The view model of the creation of a unit ([NewUnitScreen]): it reads the
/// models that the installed application ships (a list: a
/// `ReadingViewModel`, read again when the shipped catalogue changes), and
/// holds what the diver chose: the model, the name, the number of cells and
/// an answer for each hardware option.
///
/// It offers nothing that the catalogue does not give: a model can be
/// chosen only when its sheet decides its numbers of cells; the numbers of
/// cells are those the model allows, from the smallest (map I, A2); the
/// number that the sheet gives as the default is chosen when the model
/// allows it (decision D44 (v)); each option asks for an explicit answer,
/// none is answered at the start (D44 (v)). The name is written as typed
/// (decision D43 (q): the repository cuts nothing).
class NewUnitViewModel extends ReadingViewModel<List<CatalogueModel>> {
  /// The creation of a unit of a model of [data], written through the units
  /// of [diver].
  NewUnitViewModel({
    required this.data,
    required this.diver,
    required super.day,
    required super.log,
  });

  /// What the application ships.
  final ApplicationData data;

  /// The diver's data.
  final DiverData diver;

  String? _modelKey;
  String _name = '';
  int? _count;
  final Map<String, bool> _answers = {};
  bool _nameLeft = false;
  bool _showMissing = false;
  bool _busy = false;
  bool _closed = false;
  WriteOutcome<int>? _outcome;

  @override
  String get readFailure => 'The models could not be read';

  @override
  Future<Stream<DataChange>> changes() async => (await diver.units()).changes();

  @override
  bool concerns(DataChange change) => change.areas.contains(DataArea.catalogue);

  @override
  Future<List<CatalogueModel>> read(CalendarDate today) async =>
      (await data.catalogue()).shippedModels();

  /// Whether a unit of [model] can be created: its sheet decides its
  /// numbers of cells, and it is stored.
  static bool choosable(CatalogueModel model) =>
      model.modelId != null && model.cellsAllowed.isNotEmpty;

  /// The numbers of cells [model] allows, from the smallest, each once.
  static List<int> countsOf(CatalogueModel model) =>
      model.cellsAllowed.toSet().toList()..sort();

  /// The models read last, or none.
  List<CatalogueModel> get models => switch (state) {
    ScreenReady(:final data) => data,
    _ => const [],
  };

  /// The model chosen: the one the diver chose, or the only model that can
  /// be chosen; null when none is, or when the one chosen is no longer
  /// shipped.
  CatalogueModel? get model {
    final key = _modelKey;
    final choosables = models.where(choosable).toList();
    if (key == null) return choosables.length == 1 ? choosables.single : null;
    return choosables.where((m) => m.modelKey == key).firstOrNull;
  }

  /// The number of cells chosen: the one the diver chose, else the default
  /// of the model when it allows it, else its only number; null otherwise.
  int? get count {
    final m = model;
    if (m == null) return null;
    final counts = countsOf(m);
    final chosen = _count;
    if (chosen != null && counts.contains(chosen)) return chosen;
    final byDefault = m.cellsByDefault;
    if (byDefault != null && counts.contains(byDefault)) return byDefault;
    return counts.length == 1 ? counts.single : null;
  }

  /// The name as typed.
  String get name => _name;

  /// The answer for the option [key]: true fitted, false not fitted, null
  /// not answered.
  bool? answer(String key) => _answers[key];

  /// Whether the form holds a choice or a text of the diver.
  bool get dirty =>
      _name.isNotEmpty ||
      _modelKey != null ||
      _count != null ||
      _answers.isNotEmpty;

  /// Whether a write runs.
  bool get busy => _busy;

  /// How the last write ended, or null.
  WriteOutcome<int>? get outcome => _outcome;

  /// Whether the name is to be said missing: once the field was left, or
  /// once the diver tried to create the unit, while it is empty once its
  /// spaces are cut (decision D43 (q); rule R3.18: checked when the field
  /// loses focus).
  bool get nameMissing => (_nameLeft || _showMissing) && _name.trim().isEmpty;

  /// Whether the model is to be said missing.
  bool get modelMissing => _showMissing && model == null;

  /// Whether the number of cells is to be said missing.
  bool get countMissing => _showMissing && model != null && count == null;

  /// Whether the option [key] is to be said unanswered.
  bool optionMissing(String key) => _showMissing && _answers[key] == null;

  /// The diver chose the model [key]: the number of cells and the answers
  /// of another model are forgotten.
  void chooseModel(String? key) {
    if (key == null || key == _modelKey) return;
    _modelKey = key;
    _count = null;
    _answers.clear();
    _changedForm();
  }

  /// The diver typed [name].
  void typeName(String name) {
    if (name == _name) return;
    _name = name;
    _changedForm();
  }

  /// The diver left the field of the name.
  void leftName() {
    if (_nameLeft) return;
    _nameLeft = true;
    _notify();
  }

  /// The diver chose [count] cells.
  void chooseCount(int? count) {
    if (count == null) return;
    _count = count;
    _changedForm();
  }

  /// The diver answered [fitted] for the option [key].
  void answerOption(String key, bool? fitted) {
    if (fitted == null) return;
    _answers[key] = fitted;
    _changedForm();
  }

  void _changedForm() {
    // A refusal is said until the next edit.
    _outcome = null;
    _notify();
  }

  /// Creates the unit; returns its number once it is kept, null otherwise
  /// (something is missing, the write was refused or failed, or a write
  /// already runs: a second touch writes nothing).
  Future<int?> create() async {
    if (_busy) return null;
    _showMissing = true;
    final m = model;
    final c = count;
    if (m == null ||
        c == null ||
        _name.trim().isEmpty ||
        m.hardwareOptions.any((o) => _answers[o.id] == null)) {
      _notify();
      return null;
    }
    _busy = true;
    _outcome = null;
    _notify();
    final options = {
      for (final option in m.hardwareOptions)
        if (_answers[option.id]!) option.id,
    };
    final name = _name;
    final outcome = await runWrite(
      () async => (await diver.units()).addUnit(
        modelId: m.modelId!,
        name: name,
        cellCount: c,
        hardwareOptions: options,
      ),
      log: log,
      failure: 'A unit could not be created',
    );
    _busy = false;
    _outcome = outcome;
    _notify();
    return outcome is WriteDone<int> ? outcome.value : null;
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
