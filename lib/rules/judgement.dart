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

/// What the rules return (docs/step-7/rules.md, 2.3 and 2.4): the warnings,
/// each with the limit applied and where it came from, and what could not
/// be judged.
library;

import '../core/numbers/exact_decimal.dart';
import '../data/format/format_model.dart';
import '../data/format/format_values.dart';

/// What raised a warning: a closed list, part of the record of a closed run
/// (rules.md, 2.4.2). [wire] is the word recorded.
enum WarningCause {
  /// A number typed by the diver, against a limit or a level.
  valueLimit('valueLimit'),

  /// A number computed by the application, as shown, against a limit.
  computedLimit('computedLimit'),

  /// A rule between two answers of the run.
  answersRule('answersRule'),

  /// A step marked failed.
  failedStep('failedStep'),

  /// A timed test stopped before its duration: a time held recorded below
  /// the duration of the row (decision D39 (1) and (2)).
  timedTestStopped('timedTestStopped'),

  /// A solid state sensor whose reading in air is zero (decision D39 (3)).
  solidStateReadsZero('solidStateReadsZero'),

  /// A cell at or past an age level.
  cellAge('cellAge'),

  /// A cell in the time before an age level.
  cellAgeNearing('cellAgeNearing'),

  /// A cell without installation date (decision D39 (4)).
  cellInstallationDateMissing('cellInstallationDateMissing'),

  /// A cell without manufacture date.
  cellManufactureDateMissing('cellManufactureDateMissing'),

  /// The run could not be judged when it was aborted: the rules threw, or
  /// its frozen copies could not be read from its own row. Written by the
  /// closing of an aborted run, never by the rules (decision D36 (2) of the
  /// main session; rules.md, 2.8), so that its record never reads as "no
  /// warning".
  notJudgedAtClosing('notJudgedAtClosing');

  const WarningCause(this.wire);

  /// The word recorded.
  final String wire;
}

/// The form of an applied limit (rules.md, 2.4.4).
enum LimitForm {
  /// A bound: a side, a number, whether the number raises.
  bound,

  /// A centre and a distance.
  tolerance,

  /// A rule between two answers with a side.
  comparison,

  /// A rule between two answers with a distance.
  answerTolerance,

  /// No number: a failed step, a missing date.
  none,
}

/// The limit that raised a warning, as the record keeps it.
final class AppliedLimitSpec extends FormatValue {
  /// A limit of [form], named [key] in the frozen copy of the run.
  const AppliedLimitSpec({
    required this.key,
    required this.form,
    this.side,
    this.number,
    this.numberRaises,
    this.distance,
    this.distanceRaises,
    this.unit,
    this.source,
    this.editedByUser = false,
  });

  /// The key of the limit (rules.md, 2.4.3).
  final String key;

  /// Its form.
  final LimitForm form;

  /// The side, for a bound and a comparison; null when the sheet left it
  /// open and every answer of it raises the warning (decision D37;
  /// rules.md, 2.4.4).
  final LimitSide? side;

  /// The bound, the centre of a tolerance, or the number of the second
  /// answer of a rule, at its own scale.
  final ExactDecimal? number;

  /// For a bound: whether the number itself raises the level; for a
  /// comparison: whether two equal answers raise it. Null when the sheet
  /// left it open (decision D37; rules.md, 2.4.4).
  final bool? numberRaises;

  /// The distance of a tolerance.
  final ExactDecimal? distance;

  /// Whether a value exactly [distance] away raises the level; null when the
  /// sheet left it open.
  final bool? distanceRaises;

  /// The unit, or null when the answers have none.
  final FormatUnit? unit;

  /// One kind of source (rules.md, 2.4.5), or null when the limit has none.
  final SourceKind? source;

  /// Whether a source of the limit is the user.
  final bool editedByUser;

  @override
  List<Object?> get props => [
    key,
    form,
    side,
    number,
    numberRaises,
    distance,
    distanceRaises,
    unit,
    source,
    editedByUser,
  ];
}

/// What an entry of the result is about in the run.
final class RunPlace extends FormatValue {
  /// A place; every part may be null.
  const RunPlace({
    this.answerId,
    this.valueId,
    this.stepKey,
    this.valueKey,
    this.cellId,
    this.batteryName,
  });

  /// The answer.
  final int? answerId;

  /// The value.
  final int? valueId;

  /// The row.
  final String? stepKey;

  /// The value of the row, or the worksheet column.
  final String? valueKey;

  /// The cell.
  final int? cellId;

  /// The battery.
  final String? batteryName;

  @override
  List<Object?> get props => [
    answerId,
    valueId,
    stepKey,
    valueKey,
    cellId,
    batteryName,
  ];
}

/// A warning of a run.
final class JudgedWarning extends FormatValue {
  /// A warning of [level], raised by [cause], about [place], by [limit].
  const JudgedWarning({
    required this.level,
    required this.cause,
    required this.place,
    required this.limit,
  });

  /// The level.
  final WarningLevel level;

  /// What raised it.
  final WarningCause cause;

  /// What it is about.
  final RunPlace place;

  /// The limit that raised it.
  final AppliedLimitSpec limit;

  /// The same warning about [other].
  JudgedWarning at(RunPlace other) =>
      JudgedWarning(level: level, cause: cause, place: other, limit: limit);

  @override
  List<Object?> get props => [level, cause, place, limit];
}

/// Why something was not judged, when no question of a sheet says it
/// (rules.md, 2.3): a closed list.
enum NotJudgedReason {
  /// A value of a cell quantity about no cell.
  noCell,

  /// The type that the value froze is not in the frozen cell types file,
  /// or the value froze none.
  cellTypeUnknown,

  /// A value is about a cell that the input does not hold: its age cannot
  /// be judged.
  cellNotInInput,

  /// A manufacture date that is not a date of the calendar (a day 0, a
  /// month 13, the 31st of February).
  manufactureDateNotADate,

  /// Two values of the run about one cell froze two types.
  cellTypesDiffer,

  /// A number of months or years that is not whole.
  notWholeCalendarCount,

  /// A level of an age that is not a bound.
  ageNotABound,

  /// A formula divides by zero.
  zeroDivisor,

  /// A computed value shown rounded: no rounding mode is decided.
  roundingNotDefined,

  /// A computed value that is not a linearity: whether a limit judges it
  /// as shown or exact is not settled (rules.md, open point O15).
  computedJudgementNotDecided,

  /// A limit or a rule whose unit is not the unit of what it judges.
  unitsDiffer,

  /// A limit of a column of a worksheet on a part that the application
  /// fills: a column limits a part only where the diver fills it (the
  /// decoder refuses such a file, `columnLimitNotDiverAcross`).
  partNotFilledByDiver,

  /// A column names a part, or a worksheet a definition, that the frozen
  /// cell types file does not hold (the decoder refuses such a file).
  notInDefinition,

  /// The second value of a rule is not in this run.
  secondNotInRun,

  /// A rule between a value per cell and a value that is not.
  cellsDoNotPair,

  /// A general rule that the rules need is not in the file.
  generalRuleMissing,

  /// That general rule has a value of another form.
  generalRuleForm,
}

/// Why something was not judged: the question of a sheet that it waits
/// for, or a reason of the closed list (rules.md, 2.3). Exactly one of the
/// two, by its type.
sealed class Why extends FormatValue {
  const Why();

  /// The question, for [WaitsFor]; null otherwise.
  String? get question => null;

  /// The reason, for [Because]; null otherwise.
  NotJudgedReason? get reason => null;
}

/// Not judged until the sheet answers [question].
final class WaitsFor extends Why {
  /// Waits for [question], an identifier as the file writes it.
  const WaitsFor(this.question);

  @override
  final String question;

  @override
  List<Object?> get props => [question];
}

/// Not judged, for [reason].
final class Because extends Why {
  /// Because of [reason].
  const Because(this.reason);

  @override
  final NotJudgedReason reason;

  @override
  List<Object?> get props => [reason];
}

/// Something the run holds that a rule needed, and that could not be
/// judged. Never recorded.
final class NotJudged extends FormatValue {
  /// Not judged, [why].
  const NotJudged({
    required this.place,
    required this.what,
    required this.why,
    this.wouldRaise = false,
  });

  /// What it is about.
  final RunPlace place;

  /// The key that the warning would have had, or null for a reason about a
  /// cell or a value as a whole.
  final String? what;

  /// The question it waits for, or the reason.
  final Why why;

  /// The question of the sheet that it waits for, or null.
  String? get question => why.question;

  /// The reason, when no question says it, or null.
  NotJudgedReason? get reason => why.reason;

  /// A hint for a screen, never recorded: true when this entry is what is
  /// left of a warning recorded at the lowest level that every answer of
  /// the open parts raises (decision D37 (c)): the warning recorded for the
  /// same thing judged means "at least" its level, and this entry asks
  /// whether it is higher. False otherwise (rules.md, 2.3 and 2.4.4).
  final bool wouldRaise;

  /// The same entry about [other].
  NotJudged at(RunPlace other) =>
      NotJudged(place: other, what: what, why: why, wouldRaise: wouldRaise);

  @override
  List<Object?> get props => [place, what, why, wouldRaise];
}

/// The result of judging a run, or a part of one.
final class RunJudgement extends FormatValue {
  /// The [warnings] and what is [notJudged].
  RunJudgement({
    List<JudgedWarning> warnings = const [],
    List<NotJudged> notJudged = const [],
  }) : warnings = List.unmodifiable(warnings),
       notJudged = List.unmodifiable(notJudged);

  /// The warnings, in the order of the checklist.
  final List<JudgedWarning> warnings;

  /// What could not be judged, in the same order.
  final List<NotJudged> notJudged;

  @override
  List<Object?> get props => [warnings, notJudged];
}
