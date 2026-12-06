/// A rule between two answers of a run, and a failed step
/// (docs/step-7/rules.md, R9 and R10).
library;

import '../core/numbers/exact_decimal.dart';
import '../data/format/format_model.dart';
import '../data/format/format_values.dart';
import 'general_rules.dart';
import 'judgement.dart';
import 'limits.dart';
import 'run_input.dart';

const List<bool> _bothBooleans = [false, true];

/// What [rule], named [key], says of the answers [first] (in [firstUnit])
/// and [second] (in [secondUnit]). No unit is converted: a comparison needs
/// the same unit on both answers, a tolerance its own unit on both.
LimitCheck judgeAnswerRule(
  AnswerRule rule, {
  required String key,
  required ExactDecimal first,
  required ExactDecimal second,
  required Decided<FormatUnit?> firstUnit,
  required Decided<FormatUnit?> secondUnit,
}) {
  switch (rule) {
    case UndecidedRule(:final question):
      return LimitUnjudged(WaitsFor(question));
    case CompareRule():
      // The answers that are compared, when open, have no list of answers.
      if (firstQuestion([rule.first, rule.second]) != null) {
        return LimitUnjudged(
          WaitsFor(
            firstQuestion([rule.level, rule.first, rule.side, rule.second])!,
          ),
        );
      }
      final unitQuestion = firstQuestion([firstUnit, secondUnit]);
      if (unitQuestion != null) return LimitUnjudged(WaitsFor(unitQuestion));
      if (firstUnit.valueOrNull != secondUnit.valueOrNull) {
        return const LimitUnjudged(Because(NotJudgedReason.unitsDiffer));
      }
      // The level, the side and whether two equal answers raise the rule
      // are judged under every answer (decision D37; rules.md, R9 and R5).
      return judgeAnswers(
        [
          OpenPart.of(rule.level, WarningLevel.values),
          OpenPart.of(rule.side, LimitSide.values),
          OpenPart.of(rule.equalRaises, _bothBooleans),
        ],
        AppliedLimitSpec(
          key: key,
          form: LimitForm.comparison,
          side: rule.side.valueOrNull,
          number: second,
          numberRaises: rule.equalRaises.valueOrNull,
          unit: secondUnit.valueOrNull,
          source: recordedSource(rule.sources),
          editedByUser: editedByUser(rule.sources),
        ),
        (answer) {
          final [level as WarningLevel, side as LimitSide, equal as bool] =
              answer;
          return boundRaises(first, side, second, equal) ? level : null;
        },
      );
    case ToleranceRule():
      // The answers, the distance and the unit, when open, have no list of
      // answers.
      if (firstQuestion([rule.first, rule.second, rule.distance, rule.unit]) !=
          null) {
        return LimitUnjudged(
          WaitsFor(
            firstQuestion([
              rule.level,
              rule.first,
              rule.second,
              rule.distance,
              rule.unit,
            ])!,
          ),
        );
      }
      final unit = rule.unit.valueOrNull;
      final distance = rule.distance.valueOrNull!;
      final unitQuestion = firstQuestion([firstUnit, secondUnit]);
      if (unitQuestion != null) return LimitUnjudged(WaitsFor(unitQuestion));
      if (unit == null ||
          firstUnit.valueOrNull != unit ||
          secondUnit.valueOrNull != unit) {
        return const LimitUnjudged(Because(NotJudgedReason.unitsDiffer));
      }
      return judgeAnswers(
        [
          OpenPart.of(rule.level, WarningLevel.values),
          OpenPart.of(rule.distanceRaises, _bothBooleans),
        ],
        AppliedLimitSpec(
          key: key,
          form: LimitForm.answerTolerance,
          number: second,
          distance: distance,
          distanceRaises: rule.distanceRaises.valueOrNull,
          unit: unit,
          source: recordedSource(rule.sources),
          editedByUser: editedByUser(rule.sources),
        ),
        (answer) {
          final [level as WarningLevel, edge as bool] = answer;
          return toleranceRaises(first, second, distance, edge) ? level : null;
        },
      );
  }
}

/// The warning of a failed step (REQUIREMENTS.md, "Fields": a failed step
/// is a warning if the step is optional and a critical warning if it is
/// mandatory; the two levels are general rules of the file). Nothing for an
/// answer that is not failed, or a row without a tick.
RunJudgement judgeFailedStep(
  ChecklistRow row,
  RunAnswer answer,
  CellTypesFile cellTypes,
) {
  final tick = row.tick;
  if (answer.state != AnswerState.failed || tick == null) {
    return RunJudgement();
  }
  final place = RunPlace(answerId: answer.answerId, stepKey: row.id);
  if (tick is Undecided<Tick>) return _undecidedTick(tick, place, cellTypes);
  final ruleId = switch (tick.valueOrNull!) {
    Tick.mandatory => failedMandatoryLevelRule,
    Tick.optional => failedOptionalLevelRule,
    Tick.none => null,
  };
  if (ruleId == null) return RunJudgement();
  return switch (readLevelRule(cellTypes, ruleId)) {
    RuleNotUsable(:final why) => RunJudgement(
      notJudged: [NotJudged(place: place, what: ruleId, why: why)],
    ),
    RuleUsable(:final value, :final rule) => RunJudgement(
      warnings: [_failed(value, rule, place)],
    ),
  };
}

JudgedWarning _failed(WarningLevel level, GeneralRule rule, RunPlace place) =>
    JudgedWarning(
      level: level,
      cause: WarningCause.failedStep,
      place: place,
      limit: AppliedLimitSpec(
        key: rule.id,
        form: LimitForm.none,
        source: recordedSource(rule.sources),
        editedByUser: editedByUser(rule.sources),
      ),
    );

/// A failed step whose tick the sheet has not decided (decision D36 (1),
/// and decision D37: one enumeration for every open part; rules.md, R10).
/// A failed step with a tick is optional or mandatory, so every answer
/// gives one of the two levels: the lower is recorded, by its general rule
/// (the optional one when they are equal), and whether it is the higher one
/// is not judged, with the question of the tick. When either level cannot
/// be read, nothing is recorded.
RunJudgement _undecidedTick(
  Undecided<Tick> tick,
  RunPlace place,
  CellTypesFile cellTypes,
) {
  final every = everyAnswer<RuleUsable<WarningLevel>>(
    parts: [
      OpenPart(tick.question, const [
        failedOptionalLevelRule,
        failedMandatoryLevelRule,
      ]),
    ],
    outcomeOf: (answer) {
      final [ruleId as String] = answer;
      return switch (readLevelRule(cellTypes, ruleId)) {
        RuleNotUsable(:final why) => CannotTell(why),
        final RuleUsable<WarningLevel> usable => Raises(usable),
      };
    },
    same: (a, b) => a.value == b.value,
    lower: (a, b) => lowerLevel(a.value, b.value),
  );
  switch (every.outcome) {
    case Raises<RuleUsable<WarningLevel>>(value: final lower):
      final higher = every.mayBeHigher;
      return RunJudgement(
        warnings: [_failed(lower.value, lower.rule, place)],
        notJudged: [
          if (higher != null)
            NotJudged(
              place: place,
              what: every.raised
                  .firstWhere((r) => r.rule.id != lower.rule.id)
                  .rule
                  .id,
              why: higher,
              wouldRaise: true,
            ),
        ],
      );
    case CannotTell<RuleUsable<WarningLevel>>(:final why):
      return RunJudgement(
        notJudged: [
          NotJudged(place: place, what: failedOptionalLevelRule, why: why),
        ],
      );
    case RaisesNothing<RuleUsable<WarningLevel>>():
      // A failed step with a tick raises a level under every answer.
      return RunJudgement();
  }
}
