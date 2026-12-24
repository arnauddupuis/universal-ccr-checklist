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

/// A rule between two answers of a run, and a failed step
/// (docs/step-7/rules.md, R9 and R10).
library;

import '../core/numbers/exact_decimal.dart';
import '../data/format/format_model.dart';
import '../data/format/format_values.dart';
import 'events.dart';
import 'general_rules.dart';
import 'judgement.dart';
import 'limits.dart';
import 'run_input.dart';

const List<bool> _bothBooleans = [false, true];

/// What [rule], named [key], says of the answers [first] (in [firstUnit])
/// and [second] (in [secondUnit]). No unit is converted: a comparison needs
/// the same unit on both answers, a tolerance its own unit on both.
/// [measuresDiffer]: the two answers do not measure the same thing although
/// their units are equal (decision D50 (b); rules.md, R9, rule 4), so the
/// rule is not judged, as for two units that differ.
LimitCheck judgeAnswerRule(
  AnswerRule rule, {
  required String key,
  required ExactDecimal first,
  required ExactDecimal second,
  required Decided<FormatUnit?> firstUnit,
  required Decided<FormatUnit?> secondUnit,
  bool measuresDiffer = false,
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
      if (measuresDiffer || firstUnit.valueOrNull != secondUnit.valueOrNull) {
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
      if (measuresDiffer ||
          unit == null ||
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
///
/// A tick that the sheet has not decided (decisions D36 (1) and D37;
/// rules.md, R10): a failed step with a tick is optional or mandatory, so
/// every answer gives one of the two levels: the lower is recorded, by its
/// general rule (the optional one when they are equal), and whether it is
/// the higher one is not judged, with the question of the tick. A general
/// rule of the two whose level the sheet left open has the three levels for
/// answers (decision D39 (6)), and its question is named.
RunJudgement judgeFailedStep(
  ChecklistRow row,
  RunAnswer answer,
  CellTypesFile cellTypes,
) {
  final tick = row.tick;
  if (answer.state != AnswerState.failed || tick == null) {
    return RunJudgement();
  }
  final ruleOfTick = {
    Tick.mandatory: failedMandatoryLevelRule,
    Tick.optional: failedOptionalLevelRule,
  };
  if (tick is Known<Tick> && ruleOfTick[tick.value] == null) {
    return RunJudgement();
  }
  return judgeEvent(
    place: RunPlace(answerId: answer.answerId, stepKey: row.id),
    cause: WarningCause.failedStep,
    cellTypes: cellTypes,
    rules: const [failedOptionalLevelRule, failedMandatoryLevelRule],
    parts: [
      OpenPart.of(tick, const [Tick.optional, Tick.mandatory]),
    ],
    ruleOf: (answer) {
      final [ticked as Tick] = answer;
      return EventAnswer.raises(ruleOfTick[ticked]!);
    },
  );
}
