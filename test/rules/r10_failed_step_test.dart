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
      line: r'''| R10.1 | FIELD-35 | R1 (mandatory) failed | warning / failedStep / `cell-types.GR9`, form none, about the answer of R1 | `warning/failedStep/cell-types.GR9 @R1` |''',
    ),
    RuleRow(
      'R10.2',
      'FIELD-35',
      field35,
      (t, r) {
        r.answer('R7', AnswerState.failed);
      },
      ['info/failedStep/cell-types.GR8 @R7'],
      line: r'''| R10.2 | FIELD-35 | R7 (optional) failed | info / failedStep / `cell-types.GR8` | `info/failedStep/cell-types.GR8 @R7` |''',
    ),
    RuleRow(
      'R10.3',
      'FIELD-35',
      field35,
      (t, r) {
        r.answer('R1', AnswerState.passed);
      },
      [],
      line: r'''| R10.3 | FIELD-35 | R1 passed | none | none |''',
    ),
    RuleRow(
      'R10.4',
      'FIELD-35',
      field35,
      (t, r) {
        r.answer('R7', AnswerState.skipped);
      },
      [],
      line: r'''| R10.4 | FIELD-35 | R7 skipped | none | none |''',
    ),
    RuleRow(
      'R10.5',
      'FIELD-35',
      field35,
      (t, r) {
        r.answer('R1', AnswerState.notAnswered);
      },
      [],
      line: r'''| R10.5 | FIELD-35 | R1 not answered | none | none |''',
    ),
    RuleRow(
      'R10.6',
      'FIELD-35',
      field35,
      (t, r) {
        t.r7Tick = const Undecided('trial.Q34');
        r.answer('R7', AnswerState.failed);
      },
      [
        'info/failedStep/cell-types.GR8 @R7',
        'nj cell-types.GR9/trial.Q34 raise @R7',
      ],
      line: r'''| R10.6 | FIELD-35 | R7's tick undecided (`trial.Q34`), failed | info / failedStep / `cell-types.GR8` (the lower of GR8 and GR9: every answer gives at least that level), and not judged `cell-types.GR9`, question `trial.Q34`, wouldRaise true (whether it is the higher one; decision D37 (c)) | `info/failedStep/cell-types.GR8 @R7`; `nj cell-types.GR9/trial.Q34 raise @R7` |''',
    ),
    RuleRow(
      'R10.7',
      'FIELD-35',
      field35,
      (t, r) {
        t.r7Tick = const Undecided('trial.Q34');
        t.ruleValue('GR8', const Known(LevelRuleValue(WarningLevel.warning)));
        r.answer('R7', AnswerState.failed);
      },
      ['warning/failedStep/cell-types.GR8 @R7'],
      line: r'''| R10.7 | FIELD-35 | the same, GR8 made warning (equal to GR9) | warning / failedStep / `cell-types.GR8`, and nothing not judged: both answers give the same level | `warning/failedStep/cell-types.GR8 @R7` |''',
    ),
    RuleRow(
      'R10.8',
      'FIELD-35',
      field35,
      (t, r) {
        t.ruleValue('GR9', const Undecided('cell-types.Q28'));
        r.answer('R1', AnswerState.failed);
      },
      [
        'info/failedStep/cell-types.GR9 @R1',
        'nj cell-types.GR9/cell-types.Q28 raise @R1',
      ],
      line: r'''| R10.8 | FIELD-35 | GR9 undecided (`cell-types.Q28`); R1 failed | info / failedStep / `cell-types.GR9`: every answer of GR9 is a level, and info is the lowest (decisions D39 (6) and D37 (c)); and not judged `cell-types.GR9`, question `cell-types.Q28`, wouldRaise true | `info/failedStep/cell-types.GR9 @R1`; `nj cell-types.GR9/cell-types.Q28 raise @R1` |''',
    ),
    RuleRow(
      'R10.9',
      'FIELD-35',
      field35,
      (t, r) {
        t.generalRules.remove('cell-types.GR9');
        r.answer('R1', AnswerState.failed);
      },
      ['nj cell-types.GR9/generalRuleMissing @R1'],
      line: r'''| R10.9 | FIELD-35 | GR9 absent from the file; R1 failed | not judged `cell-types.GR9`, reason `generalRuleMissing` | `nj cell-types.GR9/generalRuleMissing @R1` |''',
    ),
    RuleRow(
      'R10.10',
      'FIELD-35',
      field35,
      (t, r) {
        t.ruleValue('GR9', Known(NumberRuleValue(n('2'))));
        r.answer('R1', AnswerState.failed);
      },
      ['nj cell-types.GR9/generalRuleForm @R1'],
      line: r'''| R10.10 | FIELD-35 | GR9's value made a number; R1 failed | not judged `cell-types.GR9`, reason `generalRuleForm` | `nj cell-types.GR9/generalRuleForm @R1` |''',
    ),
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
      line: r'''| R10.11 | FIELD-35 | R3 failed, V3 = 6.0 | two warnings: warning / failedStep / `cell-types.GR9` on the answer, and warning / valueLimit / `trial.V3#limits[0]` on the value | `warning/failedStep/cell-types.GR9 @R3`; `warning/valueLimit/trial.V3#limits[0] @R3.V3 B1` |''',
    ),
    RuleRow(
      'R10.12',
      'FIELD-35',
      field35,
      (t, r) {
        t.r7Tick = const Undecided('trial.Q34');
        t.ruleValue('GR8', const Known(LevelRuleValue(WarningLevel.critical)));
        r.answer('R7', AnswerState.failed);
      },
      [
        'warning/failedStep/cell-types.GR9 @R7',
        'nj cell-types.GR8/trial.Q34 raise @R7',
      ],
      line: r'''| R10.12 | FIELD-35 | R7's tick undecided (`trial.Q34`), GR8 made critical (above GR9, a warning); R7 failed | warning / failedStep / `cell-types.GR9`: the lower of the two levels, not the optional one; and not judged `cell-types.GR8`, question `trial.Q34`, wouldRaise true | `warning/failedStep/cell-types.GR9 @R7`; `nj cell-types.GR8/trial.Q34 raise @R7` |''',
    ),
    RuleRow(
      'R10.13',
      'FIELD-35',
      field35,
      (t, r) {
        t.r7Tick = const Undecided('trial.Q34');
        t.ruleValue('GR9', const Undecided('cell-types.Q28'));
        r.answer('R7', AnswerState.failed);
      },
      [
        'info/failedStep/cell-types.GR8 @R7',
        'nj cell-types.GR9/trial.Q34 raise @R7',
        'nj cell-types.GR9/cell-types.Q28 raise @R7',
      ],
      line: r'''| R10.13 | FIELD-35 | R7's tick undecided (`trial.Q34`), GR9 undecided (`cell-types.Q28`); R7 failed | info / failedStep / `cell-types.GR8`: optional gives GR8 (info), mandatory gives GR9 at one of the three levels, and info is the lowest, the optional rule at equal levels; and not judged `cell-types.GR9`, question `trial.Q34` (decision 9.34), and not judged `cell-types.GR9`, question `cell-types.Q28` (the general rule is named, decision 9.40), both wouldRaise true | `info/failedStep/cell-types.GR8 @R7`; `nj cell-types.GR9/trial.Q34 raise @R7`; `nj cell-types.GR9/cell-types.Q28 raise @R7` |''',
    ),
    RuleRow(
      'R10.14',
      'FIELD-35',
      field35,
      (t, r) {
        t.r7Tick = const Undecided('trial.Q34');
        t.generalRules.remove('cell-types.GR8');
        t.generalRules.remove('cell-types.GR9');
        r.answer('R7', AnswerState.failed);
      },
      ['nj cell-types.GR8/generalRuleMissing @R7'],
      line: r'''| R10.14 | FIELD-35 | R7's tick undecided (`trial.Q34`), GR8 and GR9 both absent; R7 failed | not judged `cell-types.GR8`, reason `generalRuleMissing`: under every answer of the tick the level cannot be read, for that one reason | `nj cell-types.GR8/generalRuleMissing @R7` |''',
    ),
    RuleRow(
      'R10.15',
      'FIELD-35',
      field35,
      (t, r) {
        t.ruleValue('GR8', const Undecided('cell-types.Q73'));
        r.answer('R7', AnswerState.failed);
      },
      [
        'info/failedStep/cell-types.GR8 @R7',
        'nj cell-types.GR8/cell-types.Q73 raise @R7',
      ],
      line: r'''| R10.15 | FIELD-35 | GR8 undecided (`cell-types.Q73`); R7 (optional) failed | info / failedStep / `cell-types.GR8`, and not judged `cell-types.GR8`, question `cell-types.Q73`, wouldRaise true (decisions D39 (6) and D37 (c)) | `info/failedStep/cell-types.GR8 @R7`; `nj cell-types.GR8/cell-types.Q73 raise @R7` |''',
    ),
    RuleRow(
      'R10.16',
      'FIELD-35',
      field35,
      (t, r) {
        t.r7Tick = const Undecided('trial.Q34');
        t.ruleValue('GR8', const Undecided('cell-types.Q73'));
        r.answer('R7', AnswerState.failed);
      },
      [
        'info/failedStep/cell-types.GR8 @R7',
        'nj cell-types.GR9/trial.Q34 raise @R7',
        'nj cell-types.GR8/cell-types.Q73 raise @R7',
      ],
      line: r'''| R10.16 | FIELD-35 | R7's tick undecided (`trial.Q34`), GR8 undecided (`cell-types.Q73`); R7 failed | info / failedStep / `cell-types.GR8`: optional gives GR8 at one of the three levels, mandatory gives GR9 (a warning), and info is the lowest; and not judged `cell-types.GR9`, question `trial.Q34`, and not judged `cell-types.GR8`, question `cell-types.Q73`, both wouldRaise true (decisions 9.34 and 9.40) | `info/failedStep/cell-types.GR8 @R7`; `nj cell-types.GR9/trial.Q34 raise @R7`; `nj cell-types.GR8/cell-types.Q73 raise @R7` |''',
    ),
    RuleRow(
      'R10.17',
      'FIELD-35',
      field35,
      (t, r) {
        t.r7Tick = const Undecided('trial.Q34');
        t.ruleValue('GR9', Known(NumberRuleValue(n('3'))));
        r.answer('R7', AnswerState.failed);
      },
      ['nj cell-types.GR8/trial.Q34 @R7'],
      line: r'''| R10.17 | FIELD-35 | R7's tick undecided (`trial.Q34`), GR9's value made a number; R7 failed | not judged `cell-types.GR8`, question `trial.Q34`: the optional answer gives GR8, the mandatory one cannot be read, so the answers differ (decision D37 (d)) | `nj cell-types.GR8/trial.Q34 @R7` |''',
    ),
    RuleRow(
      'R10.18',
      'FIELD-35',
      field35,
      (t, r) {
        t.r7Tick = const Undecided('trial.Q34');
        t.ruleValue('GR8', const Undecided('cell-types.Q73'));
        t.ruleValue('GR9', const Undecided('cell-types.Q73'));
        r.answer('R7', AnswerState.failed);
      },
      [
        'info/failedStep/cell-types.GR8 @R7',
        'nj cell-types.GR9/trial.Q34 raise @R7',
        'nj cell-types.GR8/cell-types.Q73 raise @R7',
      ],
      line: r'''| R10.18 | FIELD-35 | R7's tick undecided (`trial.Q34`), GR8 and GR9 undecided with one question (`cell-types.Q73`); R7 failed | info / failedStep / `cell-types.GR8`, as R10.16; and the question `cell-types.Q73` named once, by the first of the two rules, beside the question of the tick: one entry for one question (decision 9.40; before: the entry of `cell-types.Q73` twice) | `info/failedStep/cell-types.GR8 @R7`; `nj cell-types.GR9/trial.Q34 raise @R7`; `nj cell-types.GR8/cell-types.Q73 raise @R7` |''',
    ),
  ]);
}

/// One test per row of a decision table.
void runTable(String title, List<RuleRow> rows) => group(title, () {
  for (final row in rows) {
    test(rowTitle(row), () => runRow(row));
  }
});
