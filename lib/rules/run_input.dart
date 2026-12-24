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

/// What the rules read of one run (docs/step-7/rules.md, 2.2).
///
/// Plain, immutable classes with value equality: the rules import no class
/// of the database (decision A of milestone M3: pure functions, no database,
/// no clock, no file). An adapter outside `lib/rules` fills them from a run
/// and its frozen copies.
///
/// No number of a content sheet is written here: every limit, level,
/// duration and rule comes from the decoded files of the input.
library;

import '../core/dates/calendar_date.dart';
import '../core/numbers/exact_decimal.dart';
import '../data/format/format_model.dart';
import '../data/format/format_values.dart';

/// The state of the answer of a step, as the run holds it.
enum AnswerState {
  /// Not answered yet.
  notAnswered,

  /// Passed.
  passed,

  /// Failed.
  failed,

  /// Skipped, or not applicable.
  skipped,
}

/// The answer of one step of the run.
final class RunAnswer extends FormatValue {
  /// The answer [answerId] of the row [stepKey], in [state]; [held] is the
  /// time a timed test was really held, when the timer was used.
  const RunAnswer({
    required this.answerId,
    required this.stepKey,
    required this.state,
    this.held,
  });

  /// The identifier of the answer in the run.
  final int answerId;

  /// The identifier of the row of the frozen checklist.
  final String stepKey;

  /// Its state.
  final AnswerState state;

  /// The time the test was really held; null when no timer was used.
  final Duration? held;

  @override
  List<Object?> get props => [answerId, stepKey, state, held];
}

/// What a value is about.
sealed class ValueSubject extends FormatValue {
  const ValueSubject();
}

/// A value about one cell of the unit.
final class AboutCell extends ValueSubject {
  /// About the cell [cellId].
  const AboutCell(this.cellId);

  /// The identifier of the cell.
  final int cellId;

  @override
  List<Object?> get props => [cellId];
}

/// A value about one battery of the unit.
final class AboutBattery extends ValueSubject {
  /// About the battery whose identifier in the model file is [name].
  const AboutBattery(this.name);

  /// The identifier of the battery in the model file.
  final String name;

  @override
  List<Object?> get props => [name];
}

/// A value about no cell and no battery.
final class AboutNothing extends ValueSubject {
  /// About nothing in particular.
  const AboutNothing();

  @override
  List<Object?> get props => const [];
}

/// A value of the run: a number typed by the diver for a value of a row, or
/// for a column of a worksheet that the row fills.
final class RunValue extends FormatValue {
  /// A value.
  const RunValue({
    required this.valueId,
    required this.answerId,
    required this.stepKey,
    required this.valueKey,
    this.subject = const AboutNothing(),
    this.number,
    this.cellTypeKey,
  });

  /// The identifier of the value in the run.
  final int valueId;

  /// The identifier of the answer it belongs to.
  final int answerId;

  /// The identifier of the row it was written at.
  final String stepKey;

  /// The identifier of the value of the row, or of the worksheet column.
  final String valueKey;

  /// What it is about.
  final ValueSubject subject;

  /// The number; null when it is missing (also a number half typed, kept as
  /// text only: decision C, a missing value gives no warning).
  final ExactDecimal? number;

  /// For a value about a cell: the type of the cell that the value froze
  /// when it was written, never the type of today.
  final String? cellTypeKey;

  @override
  List<Object?> get props => [
    valueId,
    answerId,
    stepKey,
    valueKey,
    subject,
    number,
    cellTypeKey,
  ];
}

/// A manufacture date: a year and a month, and a day when the cell has one.
final class MonthDate extends FormatValue {
  /// [year]-[month], and [day] when known.
  const MonthDate(this.year, this.month, [this.day]);

  /// The year.
  final int year;

  /// The month.
  final int month;

  /// The day, or null when the date has none.
  final int? day;

  @override
  List<Object?> get props => [year, month, day];
}

/// A cell of the unit, as it is when the run is judged.
final class RunCell extends FormatValue {
  /// A cell.
  const RunCell({
    required this.cellId,
    required this.position,
    this.installationDate,
    this.manufacture,
  });

  /// The identifier of the cell.
  final int cellId;

  /// Its position in the unit.
  final int position;

  /// The date of installation, if known.
  final CalendarDate? installationDate;

  /// The date of manufacture, if known.
  final MonthDate? manufacture;

  @override
  List<Object?> get props => [cellId, position, installationDate, manufacture];
}

/// Everything the rules need to judge one run, and nothing else.
final class RunJudgementInput extends FormatValue {
  /// The input of [list] of [model], with the cell types file [cellTypes]
  /// as it applied to the run, at [date].
  RunJudgementInput({
    required this.list,
    required this.model,
    required this.cellTypes,
    required this.date,
    Set<String> hardwareOptions = const {},
    List<RunAnswer> answers = const [],
    List<RunValue> values = const [],
    Map<int, RunCell> cells = const {},
  }) : hardwareOptions = Set.unmodifiable(hardwareOptions),
       answers = List.unmodifiable(answers),
       values = List.unmodifiable(values),
       cells = Map.unmodifiable(cells);

  /// The list of the run, in its frozen model file.
  final ChecklistList list;

  /// The frozen model file.
  final ModelFile model;

  /// The frozen cell types file, its levels as they applied to the run.
  final CellTypesFile cellTypes;

  /// The date of the run, never the clock.
  final CalendarDate date;

  /// The hardware options of the unit, as the run froze them.
  final Set<String> hardwareOptions;

  /// The answers of the run.
  final List<RunAnswer> answers;

  /// The values of the run.
  final List<RunValue> values;

  /// The cells that the values are about, by identifier.
  final Map<int, RunCell> cells;

  @override
  List<Object?> get props => [
    list,
    model,
    cellTypes,
    date,
    hardwareOptions.toList()..sort(),
    answers,
    values,
    cells,
  ];
}
