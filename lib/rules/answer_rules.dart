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
      // Whether two equal answers raise the rule is the one part that
      // decision D36 goes through (rules.md, R9 and R5).
      final question = firstQuestion([
        rule.level,
        rule.first,
        rule.side,
        rule.second,
      ]);
      final unitsKnown = firstQuestion([firstUnit, secondUnit]) == null;
      final sameUnit =
          unitsKnown && firstUnit.valueOrNull == secondUnit.valueOrNull;
      if (question != null) {
        return LimitUnjudged(
          WaitsFor(question),
          wouldRaise:
              sameUnit &&
              rule.first.isKnown &&
              rule.second.isKnown &&
              candidates(rule.side, LimitSide.values).every(
                (side) => candidates(
                  rule.equalRaises,
                  _bothBooleans,
                ).every((equal) => boundRaises(first, side, second, equal)),
              ),
        );
      }
      final unitQuestion = firstQuestion([firstUnit, secondUnit]);
      if (unitQuestion != null) return LimitUnjudged(WaitsFor(unitQuestion));
      if (!sameUnit) {
        return const LimitUnjudged(Because(NotJudgedReason.unitsDiffer));
      }
      final side = rule.side.valueOrNull!;
      return everyAnswer(
        raisedBy: {
          for (final equal in candidates(rule.equalRaises, _bothBooleans))
            boundRaises(first, side, second, equal),
        },
        applies: true,
        edge: rule.equalRaises,
        hardware: null,
        raised: () => LimitRaised(
          rule.level.valueOrNull!,
          AppliedLimitSpec(
            key: key,
            form: LimitForm.comparison,
            side: side,
            number: second,
            numberRaises: rule.equalRaises.valueOrNull,
            unit: secondUnit.valueOrNull,
            source: recordedSource(rule.sources),
            editedByUser: editedByUser(rule.sources),
          ),
        ),
      );
    case ToleranceRule():
      final question = firstQuestion([
        rule.level,
        rule.first,
        rule.second,
        rule.distance,
        rule.unit,
      ]);
      final unit = rule.unit.valueOrNull;
      final unitsMatch =
          unit != null &&
          firstQuestion([firstUnit, secondUnit]) == null &&
          firstUnit.valueOrNull == unit &&
          secondUnit.valueOrNull == unit;
      final distance = rule.distance.valueOrNull;
      if (question != null) {
        return LimitUnjudged(
          WaitsFor(question),
          wouldRaise:
              unitsMatch &&
              distance != null &&
              rule.first.isKnown &&
              rule.second.isKnown &&
              candidates(rule.distanceRaises, _bothBooleans).every(
                (raises) => toleranceRaises(first, second, distance, raises),
              ),
        );
      }
      final unitQuestion = firstQuestion([firstUnit, secondUnit]);
      if (unitQuestion != null) return LimitUnjudged(WaitsFor(unitQuestion));
      if (!unitsMatch) {
        return const LimitUnjudged(Because(NotJudgedReason.unitsDiffer));
      }
      return everyAnswer(
        raisedBy: {
          for (final raises in candidates(rule.distanceRaises, _bothBooleans))
            toleranceRaises(first, second, distance!, raises),
        },
        applies: true,
        edge: rule.distanceRaises,
        hardware: null,
        raised: () => LimitRaised(
          rule.level.valueOrNull!,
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
        ),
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

/// A failed step whose tick the sheet has not decided (decision D36 (1);
/// rules.md, R10): a failed step with a tick is optional or mandatory, so
/// every answer gives at least the lower of the two levels. That level is
/// recorded, by its general rule (the optional one when they are equal);
/// whether it is the higher one is not judged, with the question of the
/// tick. When either level cannot be read, nothing is recorded.
RunJudgement _undecidedTick(
  Undecided<Tick> tick,
  RunPlace place,
  CellTypesFile cellTypes,
) {
  final optional = readLevelRule(cellTypes, failedOptionalLevelRule);
  final mandatory = readLevelRule(cellTypes, failedMandatoryLevelRule);
  if (optional is! RuleUsable<WarningLevel> ||
      mandatory is! RuleUsable<WarningLevel>) {
    return RunJudgement(
      notJudged: [
        NotJudged(
          place: place,
          what: failedOptionalLevelRule,
          why: WaitsFor(tick.question),
        ),
      ],
    );
  }
  final (lower, higher) = mandatory.value.index < optional.value.index
      ? (mandatory, optional)
      : (optional, mandatory);
  return RunJudgement(
    warnings: [_failed(lower.value, lower.rule, place)],
    notJudged: [
      if (higher.value != lower.value)
        NotJudged(
          place: place,
          what: higher.rule.id,
          why: WaitsFor(tick.question),
        ),
    ],
  );
}
