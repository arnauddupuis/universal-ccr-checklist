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

/// A number against one limit of a file: a bound or a tolerance
/// (docs/step-7/rules.md, R1, R2, R5, R6), and the one enumeration of the
/// answers of what a sheet left open (decision D37 of the main session).
///
/// Every side, level, number, unit and edge is read from the limit; the
/// code decides none of them. A part that the sheet left open is never
/// given a default: when it can only take a few answers, the limit is
/// judged under every answer and the result is what the answers share
/// ([everyAnswer]); an open number, unit, centre, distance or whole limit
/// gives the question it waits for, whatever the value.
library;

import '../core/numbers/exact_decimal.dart';
import '../data/format/format_model.dart';
import '../data/format/format_values.dart';
import 'judgement.dart';

/// Whether [value] raises a bound on [side] of [number]: below it (low) or
/// above it (high), or equal to it when [numberRaises]. Exact, whatever the
/// scales.
bool boundRaises(
  ExactDecimal value,
  LimitSide side,
  ExactDecimal number,
  bool numberRaises,
) => switch (side) {
  LimitSide.low => value < number || (numberRaises && value == number),
  LimitSide.high => value > number || (numberRaises && value == number),
};

/// Whether [value] is too far from [centre]: more than [distance] away, or
/// exactly that far when [distanceRaises]. Exact, whatever the scales.
bool toleranceRaises(
  ExactDecimal value,
  ExactDecimal centre,
  ExactDecimal distance,
  bool distanceRaises,
) {
  final away = (value - centre).abs();
  return away > distance || (distanceRaises && away == distance);
}

/// Whether a limit or a value with [hardware] applies to a unit with
/// [options]: true, false, or null when the hardware is undecided.
bool? hardwareApplies(Decided<Hardware>? hardware, Set<String> options) =>
    switch (hardware) {
      null || Known<Hardware>(value: AlwaysHardware()) => true,
      Known<Hardware>(value: OptionHardware(:final option, :final present)) =>
        options.contains(option) == present,
      _ => null,
    };

/// The question of [hardware] when it is undecided.
String? hardwareQuestion(Decided<Hardware>? hardware) =>
    hardware is Undecided<Hardware> ? hardware.question : null;

/// The one word of source recorded for [sources] (rules.md, 2.4.5): the
/// first kind, in this order, that the list holds; null for no source.
SourceKind? recordedSource(List<SourceRef> sources) {
  for (final kind in sourceOrder) {
    if (sources.any((s) => s.kind == kind)) return kind;
  }
  return null;
}

/// The order in which a kind of source is recorded (rules.md, 2.4.5).
const List<SourceKind> sourceOrder = [
  SourceKind.user,
  SourceKind.printed,
  SourceKind.manual,
  SourceKind.requirements,
  SourceKind.arnaud,
  SourceKind.proposed,
];

/// Whether a source of [sources] is the user.
bool editedByUser(List<SourceRef> sources) =>
    sources.any((s) => s.kind == SourceKind.user);

/// What one limit says of one number.
sealed class LimitCheck extends FormatValue {
  const LimitCheck();
}

/// The limit does not apply: its hardware excludes the unit, or it is a
/// decision that the application applies no limit.
final class LimitNotApplicable extends LimitCheck {
  /// Does not apply.
  const LimitNotApplicable();

  @override
  List<Object?> get props => const [];
}

/// The limit applies and is not raised.
final class LimitNotRaised extends LimitCheck {
  /// Not raised.
  const LimitNotRaised();

  @override
  List<Object?> get props => const [];
}

/// The limit raises [level]; [spec] is what the record keeps of it.
///
/// When a part of the limit is open and its answers raise different
/// levels (decision D37 (c)), [level] is the lowest of them, the one that
/// no answer can make false, and [mayBeHigher] gives the question whose
/// answer may raise it higher: the warning then means "at least [level]".
final class LimitRaised extends LimitCheck {
  /// Raised.
  const LimitRaised(this.level, this.spec, {this.mayBeHigher});

  /// The level raised; the lowest of the answers when [mayBeHigher] is set.
  final WarningLevel level;

  /// The limit, as recorded.
  final AppliedLimitSpec spec;

  /// Whether an answer of the sheet may raise a higher level: the question
  /// it waits for; null when every answer raises [level].
  final Why? mayBeHigher;

  @override
  List<Object?> get props => [level, spec, mayBeHigher];
}

/// The limit cannot be judged, [why].
final class LimitUnjudged extends LimitCheck {
  /// Not judged.
  const LimitUnjudged(this.why);

  /// The question it waits for, or the reason.
  final Why why;

  /// The question it waits for, or null.
  String? get question => why.question;

  /// The reason, or null.
  NotJudgedReason? get reason => why.reason;

  @override
  List<Object?> get props => [why];
}

/// The first question among [parts], or null when all are decided.
String? firstQuestion(Iterable<Decided<Object?>?> parts) {
  for (final part in parts) {
    if (part is Undecided<Object?>) return part.question;
  }
  return null;
}

const List<bool> _bothBooleans = [false, true];

// ------------------------------------------------- every answer (D37)

/// One part of a limit, a level or a step, with the answers it can take: a
/// part that the sheet decided has its one answer and no [question]; a part
/// left open has every answer it can take and the [question] it waits for.
final class OpenPart extends FormatValue {
  /// A part with [answers]; [question] null when it is decided.
  const OpenPart(this.question, this.answers) : ofGeneralRule = false;

  /// The part [part] of a file, whose answers are [all] when it is open.
  OpenPart.of(Decided<Object?> part, List<Object?> all)
    : question = part is Undecided<Object?> ? part.question : null,
      answers = part is Known<Object?> ? [part.value] : all,
      ofGeneralRule = false;

  /// Whether a limit applies, by [applies] (true, false, or null when its
  /// part is open, then [question] gives its question).
  OpenPart.gate(bool? applies, this.question)
    : answers = applies == null ? _bothBooleans : [applies],
      ofGeneralRule = false;

  /// The value of a general rule whose value is a level ([answers]: its one
  /// level, or the three levels when the sheet left it open, [question]
  /// then its question; decision D39 (6)). When its answers raise
  /// different levels, its question is always named ([EveryAnswer.alsoHigher]).
  const OpenPart.generalRule(this.question, this.answers)
    : ofGeneralRule = true;

  /// The question that the part waits for, or null when it is decided.
  final String? question;

  /// Every answer the part can take.
  final List<Object?> answers;

  /// Whether the part is the level of a general rule.
  final bool ofGeneralRule;

  @override
  List<Object?> get props => [question, answers, ofGeneralRule];
}

/// Whether [level] applies to a cell of type [typeKey] in [file], under
/// every answer of its cell type: decided, its one answer; left open, the
/// answers are the cell types of the file and `all`, so it applies under
/// some answer always, and does not apply under some answer only when the
/// file has another cell type (decision D37).
OpenPart levelTypePart(CellLevel level, String typeKey, CellTypesFile file) {
  final type = level.cellType;
  if (type is Undecided<String?>) {
    final other = file.cellTypes.any((t) => t.id != typeKey);
    return OpenPart(type.question, other ? _bothBooleans : const [true]);
  }
  final named = type.valueOrNull;
  return OpenPart(null, [named == null || named == typeKey]);
}

/// What one answer of the open parts gives: nothing, a warning [Raises],
/// or nothing that can be told ([CannotTell], for a reason that is not one
/// of the parts, such as a general rule that cannot be read).
sealed class AnswerOutcome<T> extends FormatValue {
  const AnswerOutcome();
}

/// No warning under this answer.
final class RaisesNothing<T> extends AnswerOutcome<T> {
  /// Nothing.
  const RaisesNothing();

  @override
  List<Object?> get props => const [];
}

/// A warning, [value], under this answer.
final class Raises<T> extends AnswerOutcome<T> {
  /// Raises [value].
  const Raises(this.value);

  /// The warning.
  final T value;

  @override
  List<Object?> get props => [value];
}

/// Nothing can be told under this answer, [why].
final class CannotTell<T> extends AnswerOutcome<T> {
  /// Cannot tell, [why].
  const CannotTell(this.why);

  /// Why.
  final Why why;

  @override
  List<Object?> get props => [why];
}

/// What every answer of the open parts shares (decision D37).
final class EveryAnswer<T> extends FormatValue {
  /// The [outcome] that is judged, with [mayBeHigher], [alsoHigher] and
  /// [raised].
  const EveryAnswer(
    this.outcome, {
    this.mayBeHigher,
    this.alsoHigher = const [],
    this.raised = const [],
  });

  /// Nothing (no answer raises anything), the warning recorded (every
  /// answer raises it, or the lowest of what they raise), or not judged
  /// with its question.
  final AnswerOutcome<T> outcome;

  /// When every answer raises something but not the same: the question of
  /// the part whose answer may make it higher.
  final Why? mayBeHigher;

  /// Then, beside [mayBeHigher], the question of every other part that is
  /// the level of a general rule ([OpenPart.generalRule]) and whose answers
  /// may make it higher, in the order of the parts (rules.md, decision
  /// 9.40).
  final List<WaitsFor> alsoHigher;

  /// Then every warning that an answer raises, in the order of the answers.
  final List<T> raised;

  @override
  List<Object?> get props => [outcome, mayBeHigher, alsoHigher, raised];
}

/// The one enumeration of decision D37: [outcomeOf] gives what each answer
/// of [parts] gives (one value of each part, in the order of [parts]), and
/// every combination of their answers is worked out.
///
/// (a) No answer raises anything: nothing. (b) Every answer gives the same
/// warning ([same]): that warning. (c) Every answer raises something, not
/// the same: the lowest ([lower]: true when its first warning is lower than
/// its second), with the question of the part whose answers may make it
/// higher. (d) Some answers raise and others do not, or one of them cannot
/// tell: not judged, with the question of the part whose answers differ,
/// the first in the order of [parts].
///
/// [allowed], when given, keeps only the answers it accepts (an answer that
/// the format refuses is no answer); when it accepts none, every answer is
/// kept, so that there is always one.
EveryAnswer<T> everyAnswer<T>({
  required List<OpenPart> parts,
  required AnswerOutcome<T> Function(List<Object?> answer) outcomeOf,
  required bool Function(T a, T b) same,
  required bool Function(T a, T b) lower,
  bool Function(List<Object?> answer)? allowed,
}) {
  var answers = <List<Object?>>[const []];
  for (final part in parts) {
    answers = [
      for (final answer in answers)
        for (final value in part.answers) [...answer, value],
    ];
  }
  if (allowed != null) {
    final kept = answers.where(allowed).toList();
    if (kept.isNotEmpty) answers = kept;
  }
  // The question named when no single part changes the outcome by itself
  // (answers kept by [allowed] may differ in two parts at once): the first
  // open part.
  final firstOpen = parts
      .map((p) => p.question)
      .whereType<String>()
      .firstOrNull;
  final outcomes = [for (final answer in answers) outcomeOf(answer)];
  bool alike(AnswerOutcome<T> a, AnswerOutcome<T> b) => switch ((a, b)) {
    (Raises<T>(value: final x), Raises<T>(value: final y)) => same(x, y),
    _ => a == b,
  };
  final first = outcomes.first;
  if (outcomes.every((o) => alike(o, first))) return EveryAnswer(first);
  if (outcomes.every((o) => o is Raises<T>)) {
    final why = WaitsFor(
      _differingPart(parts, answers, outcomes, alike) ?? firstOpen!,
    );
    final raised = [for (final o in outcomes) (o as Raises<T>).value];
    var lowest = raised.first;
    for (final r in raised) {
      if (lower(r, lowest)) lowest = r;
    }
    return EveryAnswer(
      Raises(lowest),
      mayBeHigher: why,
      // One entry for one question, also when two general rules share it.
      alsoHigher: {
        for (final (k, part) in parts.indexed)
          if (part.ofGeneralRule &&
              part.question != null &&
              part.question != why.question &&
              _changes(k, answers, outcomes, alike))
            WaitsFor(part.question!),
      }.toList(),
      raised: raised,
    );
  }
  // Some answers raise and others do not: the question of the part that
  // decides whether anything is raised, before one that only changes the
  // level.
  bool sameKind(AnswerOutcome<T> a, AnswerOutcome<T> b) =>
      (a is Raises<T> && b is Raises<T>) || alike(a, b);
  return EveryAnswer(
    CannotTell(
      WaitsFor(
        _differingPart(parts, answers, outcomes, sameKind) ??
            _differingPart(parts, answers, outcomes, alike) ??
            firstOpen!,
      ),
    ),
  );
}

/// The question of the first part of [parts] whose answers change the
/// outcome ([alike] false), the others being the same; null when none does.
String? _differingPart<T>(
  List<OpenPart> parts,
  List<List<Object?>> answers,
  List<AnswerOutcome<T>> outcomes,
  bool Function(AnswerOutcome<T>, AnswerOutcome<T>) alike,
) {
  for (final (k, part) in parts.indexed) {
    final question = part.question;
    if (question == null) continue;
    if (_changes(k, answers, outcomes, alike)) return question;
  }
  return null;
}

/// Whether the answers of the part at [k] change the outcome ([alike]
/// false), the answers of the other parts being the same.
bool _changes<T>(
  int k,
  List<List<Object?>> answers,
  List<AnswerOutcome<T>> outcomes,
  bool Function(AnswerOutcome<T>, AnswerOutcome<T>) alike,
) {
  final byOthers = <String, AnswerOutcome<T>>{};
  for (final (i, answer) in answers.indexed) {
    final others = [
      for (final (j, value) in answer.indexed)
        if (j != k) '$value',
    ].join('|');
    final seen = byOthers[others];
    if (seen == null) {
      byOthers[others] = outcomes[i];
    } else if (!alike(seen, outcomes[i])) {
      return true;
    }
  }
  return false;
}

/// Whether the level [a] is lower than [b], in the order of the levels.
bool lowerLevel(WarningLevel a, WarningLevel b) => a.index < b.index;

/// The check of a limit from what its answers share: nothing, the warning
/// of [spec] at the level shared or at the lowest, or not judged.
LimitCheck _checkOf(EveryAnswer<WarningLevel> every, AppliedLimitSpec spec) =>
    switch (every.outcome) {
      RaisesNothing<WarningLevel>() => const LimitNotRaised(),
      Raises<WarningLevel>(value: final level) => LimitRaised(
        level,
        spec,
        mayBeHigher: every.mayBeHigher,
      ),
      CannotTell<WarningLevel>(:final why) => LimitUnjudged(why),
    };

/// The checks of a limit whose parts are [parts], each answer judged by
/// [raises]: the level of the answer when it raises the limit (decision
/// D37). The last two parts of [parts] are the gates (its hardware, and
/// the cell type of its level).
LimitCheck judgeAnswers(
  List<OpenPart> parts,
  AppliedLimitSpec spec,
  WarningLevel? Function(List<Object?> answer) raises,
) => _checkOf(
  everyAnswer<WarningLevel>(
    parts: parts,
    outcomeOf: (answer) => switch (raises(answer)) {
      null => const RaisesNothing(),
      final level => Raises(level),
    },
    same: (a, b) => a == b,
    lower: lowerLevel,
  ),
  spec,
);

/// What [limit], named [key], says of [value], a number in [valueUnit], on
/// a unit with [options]. [cellType], for a level of the cell types file,
/// says whether the level applies to the cell under each answer of its
/// cell type ([levelTypePart]); a limit of a checklist applies to every
/// cell.
LimitCheck judgeLimit(
  Limit limit,
  ExactDecimal value, {
  required String key,
  required Decided<FormatUnit?> valueUnit,
  required Set<String> options,
  OpenPart? cellType,
}) {
  final applies = hardwareApplies(limit.hardware, options);
  if (applies == false) return const LimitNotApplicable();
  final gates = [
    OpenPart.gate(applies, hardwareQuestion(limit.hardware)),
    cellType ?? OpenPart.gate(true, null),
  ];
  switch (limit) {
    case NoLimit() || PartLimit():
      return const LimitNotApplicable();
    case UndecidedLimit(:final question):
      return LimitUnjudged(WaitsFor(question));
    case BoundLimit():
      return _judgeBound(limit, value, key, valueUnit, gates);
    case ToleranceLimit():
      return _judgeTolerance(limit, value, key, valueUnit, gates);
  }
}

LimitCheck _judgeBound(
  BoundLimit limit,
  ExactDecimal value,
  String key,
  Decided<FormatUnit?> valueUnit,
  List<OpenPart> gates,
) {
  // An open number or unit has no list of answers: not judged, whatever
  // the value, with the first question of the limit.
  if (firstQuestion([limit.number, limit.unit]) != null) {
    return LimitUnjudged(
      WaitsFor(
        firstQuestion([limit.level, limit.side, limit.number, limit.unit])!,
      ),
    );
  }
  final number = limit.number.valueOrNull!;
  final unit = limit.unit.valueOrNull;
  final unitCheck = _unitCheck(unit, valueUnit);
  if (unitCheck != null) return unitCheck;
  return judgeAnswers(
    [
      OpenPart.of(limit.level, WarningLevel.values),
      OpenPart.of(limit.side, LimitSide.values),
      OpenPart.of(limit.numberRaises, _bothBooleans),
      ...gates,
    ],
    AppliedLimitSpec(
      key: key,
      form: LimitForm.bound,
      side: limit.side.valueOrNull,
      number: number,
      numberRaises: limit.numberRaises.valueOrNull,
      unit: unit,
      source: recordedSource(limit.sources),
      editedByUser: editedByUser(limit.sources),
    ),
    (answer) {
      final [
        level as WarningLevel,
        side as LimitSide,
        edge as bool,
        applies as bool,
        typed as bool,
      ] = answer;
      return applies && typed && boundRaises(value, side, number, edge)
          ? level
          : null;
    },
  );
}

LimitCheck _judgeTolerance(
  ToleranceLimit limit,
  ExactDecimal value,
  String key,
  Decided<FormatUnit?> valueUnit,
  List<OpenPart> gates,
) {
  // An open centre, distance or unit has no list of answers.
  if (firstQuestion([limit.centre, limit.distance, limit.unit]) != null) {
    return LimitUnjudged(
      WaitsFor(
        firstQuestion([limit.level, limit.centre, limit.distance, limit.unit])!,
      ),
    );
  }
  final centre = limit.centre.valueOrNull!;
  final distance = limit.distance.valueOrNull!;
  final unit = limit.unit.valueOrNull;
  final unitCheck = _unitCheck(unit, valueUnit);
  if (unitCheck != null) return unitCheck;
  return judgeAnswers(
    [
      OpenPart.of(limit.level, WarningLevel.values),
      OpenPart.of(limit.distanceRaises, _bothBooleans),
      ...gates,
    ],
    AppliedLimitSpec(
      key: key,
      form: LimitForm.tolerance,
      number: centre,
      distance: distance,
      distanceRaises: limit.distanceRaises.valueOrNull,
      unit: unit,
      source: recordedSource(limit.sources),
      editedByUser: editedByUser(limit.sources),
    ),
    (answer) {
      final [
        level as WarningLevel,
        edge as bool,
        applies as bool,
        typed as bool,
      ] = answer;
      return applies && typed && toleranceRaises(value, centre, distance, edge)
          ? level
          : null;
    },
  );
}

/// Null when [unit] is the unit of the value; otherwise why the limit is
/// not judged. No unit is ever converted.
LimitUnjudged? _unitCheck(FormatUnit? unit, Decided<FormatUnit?> valueUnit) {
  if (valueUnit is Undecided<FormatUnit?>) {
    return LimitUnjudged(WaitsFor(valueUnit.question));
  }
  if (valueUnit.valueOrNull != unit) {
    return const LimitUnjudged(Because(NotJudgedReason.unitsDiffer));
  }
  return null;
}
