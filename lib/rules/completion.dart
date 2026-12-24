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

/// Whether a run can be completed, and if not, every reason with its place
/// (docs/step-7/rules.md, section 10, "Completion"; decisions D46 (a), D61
/// (b) and (g), D63 (a) and (b) of the main session).
///
/// REQUIREMENTS.md, "Mandatory": "a checklist cannot be completed while a
/// mandatory value is missing. A mandatory value of an optional step is
/// needed only when the step is ticked."; "Optional steps": "a checklist can
/// be completed with a step left unanswered if and only if that step is
/// marked optional."; "Failed and skipped steps": "A step that is not
/// optional cannot be skipped." and "An optional step left unanswered when
/// the checklist is completed is recorded as skipped."
///
/// A pure function of its input, as `judgeRun` is (decision A of milestone
/// M3): no database, no clock, no file, and no value of a sheet in the code.
/// What a sheet leaves open is never given a default: a completion that one
/// answer of the sheet would refuse is refused, with the question.
///
/// One function decides which rows apply ([rowApplies]) and when a value is
/// present ([valuePresent], [partValuePresent]), for the completion and for
/// the screens that show a run, so that the two never disagree.
library;

import '../core/numbers/exact_decimal.dart';
import '../data/format/format_model.dart';
import '../data/format/format_values.dart';
import 'limits.dart';
import 'run_input.dart';

/// Why a run cannot be completed, at one place.
enum CompletionBlockerKind {
  /// A step that is not optional is left unanswered (REQUIREMENTS.md: "a
  /// checklist can be completed with a step left unanswered if and only if
  /// that step is marked optional.").
  mandatoryStepUnanswered,

  /// A step that is not optional is marked skipped (REQUIREMENTS.md: "A
  /// step that is not optional cannot be skipped.").
  mandatoryStepSkipped,

  /// A required value is missing where it is asked (REQUIREMENTS.md: "a
  /// checklist cannot be completed while a mandatory value is missing.").
  requiredValueMissing,

  /// The sheet has not decided a part that would refuse the completion
  /// under one of its answers: the tick of a step left unanswered or
  /// skipped, the kind of a row with a tick left unanswered or skipped, the
  /// kind of a row with no tick or the tick `none` (always), the
  /// `required` of a value or of a worksheet part that is missing, whether
  /// a step has values, what a column holds (decisions D61 (g), D63 (b)).
  /// [CompletionBlocker.question] names it.
  notDecided,

  /// The frozen files do not say what a column of a worksheet holds (a
  /// worksheet, a column, a definition or a part that they do not have, or
  /// a part filled by the diver with no `required`): files that the decoder
  /// refuses. The value is missing, and nothing says it may be: refused.
  notReadable,
}

/// One reason why a run cannot be completed, with its place: the row
/// ([stepKey]), the value or the column ([valueKey]), the position of the
/// cell ([position], from the number of cells that the run froze) and the
/// cell of a value stored there ([cellId]), and the question of the sheet
/// for [CompletionBlockerKind.notDecided].
final class CompletionBlocker extends FormatValue {
  /// A reason of [kind] at [stepKey].
  const CompletionBlocker({
    required this.kind,
    required this.stepKey,
    this.valueKey,
    this.position,
    this.cellId,
    this.question,
  });

  /// What is missing or wrong.
  final CompletionBlockerKind kind;

  /// The row: the step, or the header row of a value of a header.
  final String stepKey;

  /// The value of the row, or the column of a worksheet that the row
  /// fills; null for a reason about the step itself.
  final String? valueKey;

  /// The position of the cell, for a value per cell or a column.
  final int? position;

  /// The cell of a value stored at [position] that is not a value yet (a
  /// number half typed); null when nothing is stored there.
  final int? cellId;

  /// The question of the sheet, for [CompletionBlockerKind.notDecided].
  final String? question;

  @override
  List<Object?> get props => [
    kind,
    stepKey,
    valueKey,
    position,
    cellId,
    question,
  ];
}

/// What the completion of a run reads: what the rules read of it
/// ([run], the same input as `judgeRun`, docs/step-7/rules.md, 2.2), the
/// number of cells that the run froze when it started ([cellCount],
/// `RunRow.unitCellCount`: the positions 1 to [cellCount] are the blanks of
/// each value per cell and of each column), and the text stored with each
/// value ([texts], by `RunValue.valueId`: `AnswerValueRow.text`), which a
/// value of type text or choice is made of and which `judgeRun` does not
/// read.
final class CompletionInput extends FormatValue {
  /// The input of the completion of [run].
  CompletionInput({
    required this.run,
    required this.cellCount,
    Map<int, String> texts = const {},
  }) : texts = Map.unmodifiable(texts);

  /// The input of the rules for the run.
  final RunJudgementInput run;

  /// The number of cells of the unit when the run started.
  final int cellCount;

  /// The text stored with each value, by value identifier; a value with no
  /// text is not in the map.
  final Map<int, String> texts;

  @override
  List<Object?> get props => [run, cellCount, texts];
}

/// Whether a run can be completed: every reason why not, in the order of
/// the list (its rows, then in a row its values and the columns of its
/// fills, then the cells by position), and the optional steps left
/// unanswered, which the closing records as skipped (REQUIREMENTS.md: "An
/// optional step left unanswered when the checklist is completed is
/// recorded as skipped."), in the order of the list.
final class CompletionCheck extends FormatValue {
  /// The result.
  CompletionCheck({
    required List<CompletionBlocker> blockers,
    required List<String> skippedAtCompletion,
  }) : blockers = List.unmodifiable(blockers),
       skippedAtCompletion = List.unmodifiable(skippedAtCompletion);

  /// Every reason why the run cannot be completed; empty when it can.
  final List<CompletionBlocker> blockers;

  /// The keys of the optional steps left unanswered, never a step that is
  /// not optional, never a step whose tick is not decided.
  final List<String> skippedAtCompletion;

  /// Whether the run can be completed.
  bool get canComplete => blockers.isEmpty;

  @override
  List<Object?> get props => [blockers, skippedAtCompletion];
}

/// Every row of [list], its header rows first, then the rows of its
/// sections, in order.
List<ChecklistRow> rowsOfList(ChecklistList list) => [
  ...list.headers,
  for (final section in list.sections) ...section.rows,
];

/// The rows of [list] by identifier, for [rowApplies].
Map<String, ChecklistRow> rowsByIdOf(ChecklistList list) => {
  for (final row in rowsOfList(list)) row.id: row,
};

/// Whether [row] applies to a unit with [hardwareOptions]: its hardware,
/// or, when it has none, its parent's (docs/step-7/rules.md, R6: "A row
/// without hardware follows its parent."); null when the hardware that
/// decides is not decided. [rowsById] is [rowsByIdOf] of its list.
///
/// The one function that says which rows apply, for the completion and for
/// the screens that show a run. A row that does not apply is not shown and
/// asks nothing; a row whose hardware is not decided is shown, and asks
/// what a row that applies asks (rules.md, open point O6, decided).
bool? rowApplies(
  ChecklistRow row,
  Map<String, ChecklistRow> rowsById,
  Set<String> hardwareOptions,
) {
  final seen = <String>{};
  var current = row;
  while (true) {
    final hardware = current.hardware;
    if (hardware != null) return hardwareApplies(hardware, hardwareOptions);
    final parent = rowsById[current.parent];
    // A row without parent, or a loop of parents, is for every unit.
    if (parent == null || !seen.add(current.id)) return true;
    current = parent;
  }
}

/// Whether the values of a step whose tick is [tick] are asked in [state]
/// (docs/step-7/rules.md, section 10, rule 3):
///
/// - passed: asked, whatever the tick (docs/content/FORMAT.md, "`required`
///   or `optional`": "A `required` value belongs to its step: it is asked
///   when the step is marked as passed.");
/// - failed: asked when the tick is `mandatory`, or not decided (a
///   completion that one answer of the sheet would refuse is refused);
///   not asked when it is `optional` (REQUIREMENTS.md: "a checklist cannot
///   be completed while a mandatory value is missing. A mandatory value of
///   an optional step is needed only when the step is ticked."; decision D63
///   (a), which corrects D61 (g) for a mandatory step);
/// - left unanswered or skipped: not asked. On an optional step, FORMAT.md:
///   "On an optional step that is skipped or left unanswered, no value is
///   asked"; on a step that is not optional the step itself refuses the
///   completion, and its values are not listed beside it.
///
/// A value of a header row has no step: it is always asked.
bool valuesAskedIn(Decided<Tick>? tick, AnswerState state) => switch (state) {
  AnswerState.passed => true,
  AnswerState.failed => switch (tick) {
    Known<Tick>(value: Tick.mandatory) || Undecided<Tick>() => true,
    _ => false,
  },
  _ => false,
};

/// Whether a value of [value] is there, as stored: [number] and [text] of
/// one `AnswerValueRow` (the screen gives what it stores; the completion
/// gives what the run holds).
///
/// - A number, the two millivolt types, a battery and a duration in hours
///   and minutes: a number. A number half typed is stored as its text with
///   no number, and is missing (decision D61 (b): what is judged is what
///   the screen shows).
/// - A text and a date: a text with a character that is not a space.
/// - A choice: the identifier of one of its options, as its text.
/// - The age of a cell, which the application fills: never missing.
/// - A type that the sheet has not decided: a number, or a text with a
///   character that is not a space.
bool valuePresent(RowValue value, {ExactDecimal? number, String? text}) =>
    switch (value.type) {
      Known<ValueType>(value: ValueType.cellAgeFromInstallation) => true,
      Known<ValueType>(value: ValueType.text || ValueType.date) => _hasText(
        text,
      ),
      Known<ValueType>(value: ValueType.choice) => value.options.any(
        (o) => o.id == text,
      ),
      Known<ValueType>() => number != null,
      Undecided<ValueType>() => number != null || _hasText(text),
    };

/// Whether a value of a column of a worksheet whose part holds [type] is
/// there, as [valuePresent] says it: a number for a number, the two
/// millivolt types and a linearity; a text for a text and a date; a number
/// or a text when what the part holds is not decided or not known (null).
bool partValuePresent(
  Decided<PartType>? type, {
  ExactDecimal? number,
  String? text,
}) => switch (type) {
  Known<PartType>(value: PartType.text || PartType.date) => _hasText(text),
  Known<PartType>() => number != null,
  _ => number != null || _hasText(text),
};

bool _hasText(String? text) => text != null && text.trim().isNotEmpty;

/// Whether the run of [input] can be completed, every reason why not, and
/// the optional steps left unanswered (docs/step-7/rules.md, section 10).
CompletionCheck checkCompletion(CompletionInput input) =>
    _Completion(input).check();

/// What a value or a column asks when it is missing: nothing, a refusal of
/// its own, or a question of the sheet.
final class _Need {
  const _Need(this.kind, [this.question]);

  /// The reason when the value is missing; null when nothing is asked.
  final CompletionBlockerKind? kind;
  final String? question;

  static const _Need none = _Need(null);
  static const _Need required = _Need(
    CompletionBlockerKind.requiredValueMissing,
  );
  static const _Need unreadable = _Need(CompletionBlockerKind.notReadable);
  static _Need open(String question) =>
      _Need(CompletionBlockerKind.notDecided, question);
}

final class _Completion {
  _Completion(this.input);

  final CompletionInput input;

  /// Positions are counted from one ("Its position, from 1, in the order of
  /// the dive computer", the cells of the database): index arithmetic, not
  /// a value of a sheet (rules.md, 2.7).
  static final int _firstPosition = BigInt.one.toInt();

  RunJudgementInput get _run => input.run;

  late final List<ChecklistRow> _rows = rowsOfList(_run.list);
  late final Map<String, ChecklistRow> _rowsById = rowsByIdOf(_run.list);

  /// The answer of each step: the first of the input, as `judgeRun` reads
  /// it.
  late final Map<String, RunAnswer> _answers = {
    for (final answer in _run.answers.reversed) answer.stepKey: answer,
  };

  late final List<int> _positions = [
    for (final index in Iterable<int>.generate(input.cellCount))
      index + _firstPosition,
  ];

  final List<CompletionBlocker> _blockers = [];
  final List<String> _skipped = [];

  CompletionCheck check() {
    for (final row in _rows) {
      if (rowApplies(row, _rowsById, _run.hardwareOptions) == false) continue;
      _row(row);
    }
    return CompletionCheck(blockers: _blockers, skippedAtCompletion: _skipped);
  }

  AnswerState _stateOf(String stepKey) =>
      _answers[stepKey]?.state ?? AnswerState.notAnswered;

  /// Whether [row] holds a tick: a step or a sub-step whose tick is
  /// mandatory, optional or not decided (checklist-format.md, "A row with a
  /// tick"), or a row whose kind is not decided and that has such a tick
  /// (decision D63 (b)). A row of another kind has no tick to answer.
  static bool _hasTick(ChecklistRow row) {
    final kind = row.kind;
    if (kind is Known<RowKind> &&
        kind.value != RowKind.step &&
        kind.value != RowKind.subStep) {
      return false;
    }
    final tick = row.tick;
    return tick != null && tick != const Known(Tick.none);
  }

  /// The tick of [row] as the completion reads it: a row whose kind is not
  /// decided may not be a step at all, so its tick is not decided either,
  /// with the question of its kind (decision D63 (b)).
  static Decided<Tick>? _tickOf(ChecklistRow row) => switch (row.kind) {
    Undecided<RowKind>(:final question) => Undecided(question),
    _ => row.tick,
  };

  /// The row that holds the tick of [row]: itself, or the first row above
  /// it through its parents that has one (FORMAT.md, "Sub-steps": a value
  /// printed inside a sub-item "is written on the row that holds the
  /// tick"); null when none has one.
  ChecklistRow? _tickHolder(ChecklistRow row) {
    final seen = <String>{};
    ChecklistRow? current = row;
    while (current != null && seen.add(current.id)) {
      if (_hasTick(current)) return current;
      current = _rowsById[current.parent];
    }
    return null;
  }

  void _row(ChecklistRow row) {
    final kind = row.kind.valueOrNull;
    if (kind == RowKind.header) {
      // A value of a header row belongs to no step: it is always asked
      // (REQUIREMENTS.md: "If a field is marked mandatory, a value is
      // needed to move forward").
      if (row.field == HeaderField.other) _valuesOf(row);
      return;
    }
    final hasTick = _hasTick(row);
    // A row whose kind is not decided stops a completion and names its
    // question (decision D63 (b)): with no tick, or the tick `none`, it
    // has nothing to answer and is never passed in silence.
    if (row.kind case Undecided<RowKind>(:final question) when !hasTick) {
      _blockers.add(
        CompletionBlocker(
          kind: CompletionBlockerKind.notDecided,
          stepKey: row.id,
          question: question,
        ),
      );
      return;
    }
    if (kind != RowKind.step && kind != RowKind.subStep && !hasTick) return;
    if (hasTick) _tick(row);
    final holder = _tickHolder(row);
    if (holder == null || valuesAskedIn(_tickOf(holder), _stateOf(holder.id))) {
      _valuesOf(row);
    }
  }

  /// What the tick of [row] asks of its answer.
  void _tick(ChecklistRow row) {
    final state = _stateOf(row.id);
    final open =
        state == AnswerState.notAnswered || state == AnswerState.skipped;
    if (!open) return;
    switch (_tickOf(row)) {
      case Known<Tick>(value: Tick.mandatory):
        _blockers.add(
          CompletionBlocker(
            kind: state == AnswerState.skipped
                ? CompletionBlockerKind.mandatoryStepSkipped
                : CompletionBlockerKind.mandatoryStepUnanswered,
            stepKey: row.id,
          ),
        );
      case Known<Tick>(value: Tick.optional):
        if (state == AnswerState.notAnswered) _skipped.add(row.id);
      case Undecided<Tick>(:final question):
        // Mandatory under one answer of the sheet: neither left unanswered
        // nor skipped (decision D61 (g)); not recorded as skipped either.
        // The question is that of the tick, or of the kind of the row when
        // its kind is not decided (decision D63 (b)).
        _blockers.add(
          CompletionBlocker(
            kind: CompletionBlockerKind.notDecided,
            stepKey: row.id,
            question: question,
          ),
        );
      default:
        break;
    }
  }

  /// The values and the columns of [row], asked.
  void _valuesOf(ChecklistRow row) {
    switch (row.values) {
      case null:
        break;
      case Undecided<List<RowValue>>(:final question):
        // Whether the row has values is not decided: one answer may give
        // it a required value that is not there.
        _blockers.add(
          CompletionBlocker(
            kind: CompletionBlockerKind.notDecided,
            stepKey: row.id,
            question: question,
          ),
        );
      case Known<List<RowValue>>(value: final values):
        for (final value in values) {
          _value(row, value);
        }
    }
    for (final fill in row.fills) {
      final worksheet = _run.model.worksheets
          .where((w) => w.id == fill.worksheet)
          .firstOrNull;
      for (final columnKey in fill.columns) {
        _column(row, worksheet, columnKey);
      }
    }
  }

  void _value(ChecklistRow row, RowValue value) {
    if (hardwareApplies(value.hardware, _run.hardwareOptions) == false) return;
    final need = switch (value.required) {
      Known<bool>(value: true) => _Need.required,
      Known<bool>() => _Need.none,
      Undecided<bool>(:final question) => _Need.open(question),
    };
    if (need.kind == null) return;
    bool present(RunValue v) =>
        valuePresent(value, number: v.number, text: input.texts[v.valueId]);
    if (value.perCell) {
      _perCell(row.id, value.id, need, present);
    } else if (!_storedAt(row.id, value.id).any(present)) {
      _block(need, row.id, value.id);
    }
  }

  void _column(ChecklistRow row, Worksheet? worksheet, String columnKey) {
    final (need, type) = _columnNeed(worksheet, columnKey);
    if (need.kind == null) return;
    _perCell(
      row.id,
      columnKey,
      need,
      (v) => partValuePresent(
        type,
        number: v.number,
        text: input.texts[v.valueId],
      ),
    );
  }

  /// What the column [columnKey] of [worksheet] asks when it is missing,
  /// and what its part holds.
  (_Need, Decided<PartType>?) _columnNeed(
    Worksheet? worksheet,
    String columnKey,
  ) {
    final column = worksheet?.columns
        .where((c) => c.id == columnKey)
        .firstOrNull;
    if (worksheet == null || column == null) return (_Need.unreadable, null);
    final PartBody body;
    final own = column.own;
    if (own != null) {
      body = own;
    } else {
      final definition = worksheet.definition;
      if (definition is Undecided<String?>) {
        return (_Need.open(definition.question), null);
      }
      final part = column.part;
      if (part is Undecided<String>) return (_Need.open(part.question), null);
      final found = _run.cellTypes.definitions
          .where((d) => d.id == definition.valueOrNull)
          .firstOrNull
          ?.parts
          .where((p) => p.id == part?.valueOrNull)
          .firstOrNull;
      if (found == null) return (_Need.unreadable, null);
      body = found.body;
    }
    final holds = body.holds;
    final type = holds?.valueOrNull?.type;
    final required = holds?.valueOrNull?.required;
    switch (body.filled) {
      case Known<FilledBy>(value: FilledBy.diver):
        return switch ((holds, required)) {
          (Undecided<Holds>(:final question), _) => (
            _Need.open(question),
            type,
          ),
          (_, Known<bool>(value: true)) => (_Need.required, type),
          (_, Known<bool>()) => (_Need.none, type),
          (_, Undecided<bool>(:final question)) => (_Need.open(question), type),
          _ => (_Need.unreadable, type),
        };
      case Known<FilledBy>():
        // Computed by the application or printed on the form: never typed.
        return (_Need.none, type);
      case Undecided<FilledBy>(:final question):
        // Filled by the diver under one answer: asked, unless the part
        // says that it is not required.
        if (required == const Known(false)) return (_Need.none, type);
        return (_Need.open(question), type);
    }
  }

  /// The values of the run written at [stepKey] for [valueKey].
  Iterable<RunValue> _storedAt(String stepKey, String valueKey) =>
      _run.values.where((v) => v.stepKey == stepKey && v.valueKey == valueKey);

  int? _positionOf(RunValue v) => switch (v.subject) {
    AboutCell(:final cellId) => _run.cells[cellId]?.position,
    _ => null,
  };

  int? _cellOf(RunValue v) => switch (v.subject) {
    AboutCell(:final cellId) => cellId,
    _ => null,
  };

  /// Each position of the run must hold a value about the cell at that
  /// position that [present] accepts.
  void _perCell(
    String stepKey,
    String valueKey,
    _Need need,
    bool Function(RunValue) present,
  ) {
    final stored = _storedAt(stepKey, valueKey).toList();
    for (final position in _positions) {
      final here = stored.where((v) => _positionOf(v) == position).toList();
      if (here.any(present)) continue;
      _block(
        need,
        stepKey,
        valueKey,
        position: position,
        cellId: here.map(_cellOf).nonNulls.firstOrNull,
      );
    }
  }

  void _block(
    _Need need,
    String stepKey,
    String valueKey, {
    int? position,
    int? cellId,
  }) => _blockers.add(
    CompletionBlocker(
      kind: need.kind!,
      stepKey: stepKey,
      valueKey: valueKey,
      position: position,
      cellId: cellId,
      question: need.question,
    ),
  );
}
