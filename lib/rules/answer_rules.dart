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
      return LimitUnjudged(question: question);
    case CompareRule():
      final question = firstQuestion([
        rule.level,
        rule.first,
        rule.side,
        rule.equalRaises,
        rule.second,
      ]);
      final unitsKnown = firstQuestion([firstUnit, secondUnit]) == null;
      final sameUnit =
          unitsKnown && firstUnit.valueOrNull == secondUnit.valueOrNull;
      if (question != null) {
        return LimitUnjudged(
          question: question,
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
      if (unitQuestion != null) return LimitUnjudged(question: unitQuestion);
      if (!sameUnit) {
        return const LimitUnjudged(reason: NotJudgedReason.unitsDiffer);
      }
      final side = rule.side.valueOrNull!;
      final equal = rule.equalRaises.valueOrNull!;
      if (!boundRaises(first, side, second, equal)) {
        return const LimitNotRaised();
      }
      return LimitRaised(
        rule.level.valueOrNull!,
        AppliedLimitSpec(
          key: key,
          form: LimitForm.comparison,
          side: side,
          number: second,
          numberRaises: equal,
          unit: secondUnit.valueOrNull,
          source: recordedSource(rule.sources),
          editedByUser: editedByUser(rule.sources),
        ),
      );
    case ToleranceRule():
      final question = firstQuestion([
        rule.level,
        rule.first,
        rule.second,
        rule.distance,
        rule.distanceRaises,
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
          question: question,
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
      if (unitQuestion != null) return LimitUnjudged(question: unitQuestion);
      if (!unitsMatch) {
        return const LimitUnjudged(reason: NotJudgedReason.unitsDiffer);
      }
      final raises = rule.distanceRaises.valueOrNull!;
      if (!toleranceRaises(first, second, distance!, raises)) {
        return const LimitNotRaised();
      }
      return LimitRaised(
        rule.level.valueOrNull!,
        AppliedLimitSpec(
          key: key,
          form: LimitForm.answerTolerance,
          number: second,
          distance: distance,
          distanceRaises: raises,
          unit: unit,
          source: recordedSource(rule.sources),
          editedByUser: editedByUser(rule.sources),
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
  if (tick is Undecided<Tick>) {
    final optional = readLevelRule(cellTypes, failedOptionalLevelRule);
    final mandatory = readLevelRule(cellTypes, failedMandatoryLevelRule);
    return RunJudgement(
      notJudged: [
        NotJudged(
          place: place,
          what: failedOptionalLevelRule,
          question: tick.question,
          wouldRaise: optional is RuleUsable && mandatory is RuleUsable,
        ),
      ],
    );
  }
  final ruleId = switch (tick.valueOrNull!) {
    Tick.mandatory => failedMandatoryLevelRule,
    Tick.optional => failedOptionalLevelRule,
    Tick.none => null,
  };
  if (ruleId == null) return RunJudgement();
  return switch (readLevelRule(cellTypes, ruleId)) {
    RuleNotUsable(:final question, :final reason) => RunJudgement(
      notJudged: [
        NotJudged(
          place: place,
          what: ruleId,
          question: question,
          reason: reason,
        ),
      ],
    ),
    RuleUsable(:final value, :final rule) => RunJudgement(
      warnings: [
        JudgedWarning(
          level: value,
          cause: WarningCause.failedStep,
          place: place,
          limit: AppliedLimitSpec(
            key: rule.id,
            form: LimitForm.none,
            source: recordedSource(rule.sources),
            editedByUser: editedByUser(rule.sources),
          ),
        ),
      ],
    ),
  };
}
