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

/// The values that the application computes in a worksheet: the
/// theoretical value and the linearity (docs/step-7/rules.md, R8).
///
/// A computed value is one exact fraction of the readings and of the
/// numbers of the file, cut once at the end (decision F of milestone M3).
/// The divisor, the number of decimals and cut or rounded all come from
/// the worksheet definition.
library;

import '../core/numbers/exact_decimal.dart';
import '../data/format/format_model.dart';
import '../data/format/format_values.dart';
import 'judgement.dart';
import 'run_input.dart';

/// "Per cent": a part that holds a linearity is the quotient of its
/// formula shown as a percentage (checklist-format.md, "Worksheet
/// definitions"). Arithmetic of the unit `%`, not a value of a sheet: the
/// one numeric literal of `lib/rules` (docs/step-7/rules.md, 2.7).
final ExactDecimal _perCent = ExactDecimal.fromInt(100);

/// One, at no decimal.
final ExactDecimal _one = ExactDecimal.fromBigInt(
  BigInt.one,
  ExactDecimal.zero.scale,
);

/// The result of a computation for one cell.
sealed class Computation extends FormatValue {
  const Computation();
}

/// The exact value [numerator] / [denominator], computed from [inputs], the
/// values typed by the diver, the dividend's first.
final class Computed extends Computation {
  /// A value.
  Computed(this.numerator, this.denominator, List<RunValue> inputs)
    : inputs = List.unmodifiable(inputs);

  /// The numerator.
  final ExactDecimal numerator;

  /// The denominator, never zero.
  final ExactDecimal denominator;

  /// The values typed by the diver that it was computed from.
  final List<RunValue> inputs;

  @override
  List<Object?> get props => [numerator, denominator, inputs];
}

/// An input is missing: no value, and nothing to say (decision C).
final class ComputationMissing extends Computation {
  /// Missing.
  const ComputationMissing();

  @override
  List<Object?> get props => const [];
}

/// The computation cannot be done, [why].
final class ComputationNotDone extends Computation {
  /// Not done.
  const ComputationNotDone(this.why);

  /// The question it waits for, or the reason.
  final Why why;

  /// The question, or null.
  String? get question => why.question;

  /// The reason, or null.
  NotJudgedReason? get reason => why.reason;

  @override
  List<Object?> get props => [why];
}

/// The value of the part or column [id] for one cell: [bodies] holds every
/// part (or column of a printed table) by identifier, and [typed] the
/// values the diver typed for that cell, by the same identifier.
Computation computePart(
  String id,
  Map<String, PartBody> bodies,
  Map<String, RunValue> typed, {
  Set<String> seen = const {},
}) {
  final body = bodies[id];
  // An identifier that names nothing, or a formula that names itself: the
  // decoder refuses both, so there is nothing to compute.
  if (body == null || seen.contains(id)) return const ComputationMissing();
  final filled = body.filled;
  if (filled is Undecided<FilledBy>) {
    return ComputationNotDone(WaitsFor(filled.question));
  }
  switch (filled.valueOrNull!) {
    case FilledBy.printed:
      return const ComputationMissing();
    case FilledBy.diver:
      final value = typed[id];
      final number = value?.number;
      if (value == null || number == null) return const ComputationMissing();
      return Computed(number, _one, [value]);
    case FilledBy.application:
      final formula = body.formula;
      if (formula == null) return const ComputationMissing();
      if (formula is Undecided<Formula>) {
        return ComputationNotDone(WaitsFor(formula.question));
      }
      final f = formula.valueOrNull!;
      final inner = {...seen, id};
      final dividend = computePart(f.dividend, bodies, typed, seen: inner);
      if (dividend is! Computed) return dividend;
      final divisorNumber = f.divisorNumber;
      if (divisorNumber != null) {
        return Computed(
          dividend.numerator,
          dividend.denominator * divisorNumber,
          dividend.inputs,
        );
      }
      final divisor = computePart(f.divisorPart!, bodies, typed, seen: inner);
      if (divisor is! Computed) return divisor;
      if (divisor.numerator.isZero) {
        return const ComputationNotDone(Because(NotJudgedReason.zeroDivisor));
      }
      return Computed(
        dividend.numerator * divisor.denominator,
        dividend.denominator * divisor.numerator,
        [...dividend.inputs, ...divisor.inputs],
      );
  }
}

/// Whether [body] holds the linearity.
bool holdsLinearity(PartBody body) =>
    body.holds?.valueOrNull?.type.valueOrNull == PartType.linearity;

/// The question of what [body] holds, when the sheet has not decided it
/// (its `holds`, or the type it holds); null otherwise.
String? holdsQuestion(PartBody body) {
  final holds = body.holds;
  if (holds is Undecided<Holds>) return holds.question;
  final type = holds?.valueOrNull?.type;
  return type is Undecided<PartType> ? type.question : null;
}

/// The value of [computed] as [body] shows it: [ShownNumber], or why no
/// limit may judge it ([ComputationNotDone]).
///
/// Only the linearity is judged as shown (REQUIREMENTS.md, "Linearity
/// worksheet": the limit "is judged on the value shown", "cut, not
/// rounded"). Any other computed value is not judged: whether its limit
/// judges it as shown or exact is not settled (rules.md, open point O15).
Computation shownForLimits(Computed computed, PartBody body) {
  final holds = holdsQuestion(body);
  if (holds != null) return ComputationNotDone(WaitsFor(holds));
  if (!holdsLinearity(body)) {
    return const ComputationNotDone(
      Because(NotJudgedReason.computedJudgementNotDecided),
    );
  }
  final shown = body.shown;
  if (shown == null) {
    return const ComputationNotDone(
      Because(NotJudgedReason.roundingNotDefined),
    );
  }
  if (shown is Undecided<Shown>) {
    return ComputationNotDone(WaitsFor(shown.question));
  }
  final s = shown.valueOrNull!;
  final decimals = s.decimals;
  if (decimals is Undecided<int>) {
    return ComputationNotDone(WaitsFor(decimals.question));
  }
  final rounding = s.rounding;
  if (rounding is Undecided<Rounding>) {
    return ComputationNotDone(WaitsFor(rounding.question));
  }
  final places = decimals.valueOrNull!;
  if (rounding.valueOrNull != Rounding.cut || places.isNegative) {
    return const ComputationNotDone(
      Because(NotJudgedReason.roundingNotDefined),
    );
  }
  return ShownNumber(
    (computed.numerator * _perCent).divideCut(computed.denominator, places),
  );
}

/// A computed value as it is shown.
final class ShownNumber extends Computation {
  /// [value], as shown.
  const ShownNumber(this.value);

  /// The value as shown.
  final ExactDecimal value;

  @override
  List<Object?> get props => [value];
}
