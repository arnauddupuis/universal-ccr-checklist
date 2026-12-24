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

// R12 of docs/step-7/rules.md: a limit to confirm and a value to record.
// Every number is an invented fixture (test/rules/support/trial.dart).

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/rules/run_input.dart';

import 'support/trial.dart';

const field23 =
    'L102: "when a step has a limit to confirm and a value to record (the '
    'Sidewinder battery voltage, the Symbios "GF O2 Sensor" cell with its '
    '">2.6v"), ticking is mandatory and writing the value is optional."';

void main() {
  void v3(Run r, String? value) => r.value('R3', 'V3', value, battery: true);

  runTable('R12, a limit to confirm and a value to record', [
    RuleRow(
      'R12.1',
      'FIELD-23',
      field23,
      (t, r) {
        r.answer('R3', AnswerState.passed);
        v3(r, null);
      },
      [],
      line: r'''| R12.1 | FIELD-23 | R3 passed, V3 empty | none | none |''',
    ),
    RuleRow(
      'R12.2',
      'FIELD-23',
      field23,
      (t, r) {
        r.answer('R3', AnswerState.passed);
        v3(r, '6.3');
      },
      ['warning/valueLimit/trial.V3#limits[0] @R3.V3 B1'],
      line: r'''| R12.2 | FIELD-23 | R3 passed, V3 = 6.3 | warning / valueLimit / `trial.V3#limits[0]` | `warning/valueLimit/trial.V3#limits[0] @R3.V3 B1` |''',
    ),
    RuleRow(
      'R12.3',
      'FIELD-23',
      field23,
      (t, r) {
        r.answer('R3', AnswerState.passed);
        v3(r, '6.4');
      },
      [],
      line: r'''| R12.3 | FIELD-23 | R3 passed, V3 = 6.4 | none | none |''',
    ),
    RuleRow(
      'R12.4',
      'FIELD-23',
      field23,
      (t, r) {
        r.answer('R3', AnswerState.failed);
        v3(r, null);
      },
      ['warning/failedStep/cell-types.GR9 @R3'],
      line: r'''| R12.4 | FIELD-23 | R3 failed, V3 empty | warning / failedStep / `cell-types.GR9` | `warning/failedStep/cell-types.GR9 @R3` |''',
    ),
    RuleRow(
      'R12.5',
      'FIELD-23',
      field23,
      (t, r) {
        r.answer('R3', AnswerState.failed);
        v3(r, '6.3');
      },
      [
        'warning/failedStep/cell-types.GR9 @R3',
        'warning/valueLimit/trial.V3#limits[0] @R3.V3 B1',
      ],
      line: r'''| R12.5 | FIELD-23 | R3 failed, V3 = 6.3 | two warnings, as R10.11 | `warning/failedStep/cell-types.GR9 @R3`; `warning/valueLimit/trial.V3#limits[0] @R3.V3 B1` |''',
    ),
    RuleRow(
      'R12.6',
      'FIELD-23',
      field23,
      (t, r) {
        r.answer('R3', AnswerState.notAnswered);
        v3(r, '6.3');
      },
      ['warning/valueLimit/trial.V3#limits[0] @R3.V3 B1'],
      line: r'''| R12.6 | FIELD-23 | R3 not answered, V3 = 6.3 | warning / valueLimit / `trial.V3#limits[0]` | `warning/valueLimit/trial.V3#limits[0] @R3.V3 B1` |''',
    ),
  ]);
}

/// One test per row of a decision table.
void runTable(String title, List<RuleRow> rows) => group(title, () {
  for (final row in rows) {
    test(rowTitle(row), () => runRow(row));
  }
});
