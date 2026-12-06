// R10 of docs/step-7/rules.md: a failed step. The levels of the invented
// general rules GR8 (optional) and GR9 (mandatory) are an info and a
// warning, unlike any shipped level (test/rules/support/trial.dart).

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/format/format_values.dart';
import 'package:universal_ccr_checklist/rules/judgement.dart';
import 'package:universal_ccr_checklist/rules/run_input.dart';

import 'support/trial.dart';

const field35 =
    'L86: "A failed step is a warning if the step is optional and a critical '
    'warning if it is mandatory, which means every step that is not '
    'optional."';

void main() {
  runTable('R10, a failed step', [
    RuleRow(
      'R10.1',
      'FIELD-35',
      field35,
      (t, r) => r.answer('R1', AnswerState.failed),
      ['warning/failedStep/cell-types.GR9 @R1'],
      check: (j, t, r) {
        final w = j.warnings.single;
        expect(w.limit.form, LimitForm.none);
        expect(w.place.answerId, isNotNull);
        expect(w.place.valueId, isNull);
      },
    ),
    RuleRow('R10.2', 'FIELD-35', field35, (t, r) {
      r.answer('R7', AnswerState.failed);
    }, ['info/failedStep/cell-types.GR8 @R7']),
    RuleRow('R10.3', 'FIELD-35', field35, (t, r) {
      r.answer('R1', AnswerState.passed);
    }, []),
    RuleRow('R10.4', 'FIELD-35', field35, (t, r) {
      r.answer('R7', AnswerState.skipped);
    }, []),
    RuleRow('R10.5', 'FIELD-35', field35, (t, r) {
      r.answer('R1', AnswerState.notAnswered);
    }, []),
    RuleRow('R10.6', 'FIELD-35', field35, (t, r) {
      t.r7Tick = const Undecided('trial.Q34');
      r.answer('R7', AnswerState.failed);
    }, ['nj cell-types.GR8/trial.Q34 raise @R7']),
    RuleRow('R10.7', 'FIELD-35', field35, (t, r) {
      t.r7Tick = const Undecided('trial.Q34');
      t.ruleValue('GR8', const Known(LevelRuleValue(WarningLevel.warning)));
      r.answer('R7', AnswerState.failed);
    }, ['nj cell-types.GR8/trial.Q34 raise @R7']),
    RuleRow('R10.8', 'FIELD-35', field35, (t, r) {
      t.ruleValue('GR9', const Undecided('cell-types.Q28'));
      r.answer('R1', AnswerState.failed);
    }, ['nj cell-types.GR9/cell-types.Q28 @R1']),
    RuleRow('R10.9', 'FIELD-35', field35, (t, r) {
      t.generalRules.remove('cell-types.GR9');
      r.answer('R1', AnswerState.failed);
    }, ['nj cell-types.GR9/generalRuleMissing @R1']),
    RuleRow('R10.10', 'FIELD-35', field35, (t, r) {
      t.ruleValue('GR9', Known(NumberRuleValue(n('2'))));
      r.answer('R1', AnswerState.failed);
    }, ['nj cell-types.GR9/generalRuleForm @R1']),
    RuleRow(
      'R10.11',
      'FIELD-35',
      field35,
      (t, r) {
        r.answer('R3', AnswerState.failed);
        r.value('R3', 'V3', '6.0', battery: true);
      },
      [
        'warning/failedStep/cell-types.GR9 @R3',
        'warning/valueLimit/trial.V3#limits[0] @R3.V3 B1',
      ],
    ),
  ]);
}

/// One test per row of a decision table.
void runTable(String title, List<RuleRow> rows) => group(title, () {
  for (final row in rows) {
    test(rowTitle(row), () => runRow(row));
  }
});
