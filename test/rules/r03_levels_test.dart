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

// R3 of docs/step-7/rules.md: three levels, several limits on one value,
// and the most conservative of two. Every number is an invented fixture
// (test/rules/support/trial.dart).

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';

import 'support/trial.dart';

const field05 =
    'L89: "**Warning levels:** there are three levels, info (in blue for '
    'example), warning (in orange) and critical warning (in red)."';
const cell08 =
    'L143: "When a checklist gives its own range for a value and the cell '
    'type has its own levels, the most conservative of the two applies."';
const cell09 =
    'L143: "A value outside the range printed by a checklist is a warning."';

void main() {
  void air(Run r, String value, [int cell = 1]) =>
      r.value('R1', 'V1', value, cell: cell);

  runTable('R3, three levels and the most conservative of two', [
    RuleRow(
      'R3.1',
      'FIELD-05',
      field05,
      (t, r) => air(r, '45'),
      [],
      line: r'''| R3.1 | FIELD-05 | V1 = 45 | none | none |''',
    ),
    RuleRow(
      'R3.2',
      'FIELD-05',
      field05,
      (t, r) => air(r, '41.3'),
      [],
      line: r'''| R3.2 | FIELD-05 | V1 = 41.3 | none | none |''',
    ),
    RuleRow(
      'R3.3',
      'FIELD-05',
      field05,
      (t, r) => air(r, '41.29'),
      ['info/valueLimit/cell-types.LV23 @R1.V1 c1'],
      line: r'''| R3.3 | FIELD-05 | V1 = 41.29 | info / valueLimit / `cell-types.LV23` | `info/valueLimit/cell-types.LV23 @R1.V1 c1` |''',
    ),
    RuleRow(
      'R3.4',
      'FIELD-05',
      field05,
      (t, r) => air(r, '37.7'),
      ['info/valueLimit/cell-types.LV23 @R1.V1 c1'],
      line: r'''| R3.4 | FIELD-05 | V1 = 37.7 | info / valueLimit / `cell-types.LV23` (LV24 not raised by its number) | `info/valueLimit/cell-types.LV23 @R1.V1 c1` |''',
    ),
    RuleRow(
      'R3.5',
      'FIELD-05',
      field05,
      (t, r) => air(r, '37.69'),
      ['warning/valueLimit/cell-types.LV24 @R1.V1 c1'],
      line: r'''| R3.5 | FIELD-05 | V1 = 37.69 | warning / valueLimit / `cell-types.LV24`; one warning, not two | `warning/valueLimit/cell-types.LV24 @R1.V1 c1` |''',
    ),
    RuleRow(
      'R3.6',
      'FIELD-05',
      field05,
      (t, r) => air(r, '33.1'),
      ['warning/valueLimit/cell-types.LV24 @R1.V1 c1'],
      line: r'''| R3.6 | FIELD-05 | V1 = 33.1 | warning / valueLimit / `cell-types.LV24` | `warning/valueLimit/cell-types.LV24 @R1.V1 c1` |''',
    ),
    RuleRow(
      'R3.7',
      'FIELD-05',
      field05,
      (t, r) => air(r, '33.09'),
      ['critical/valueLimit/cell-types.LV25 @R1.V1 c1'],
      line: r'''| R3.7 | FIELD-05 | V1 = 33.09 | critical / valueLimit / `cell-types.LV25`; one warning, not three | `critical/valueLimit/cell-types.LV25 @R1.V1 c1` |''',
    ),
    RuleRow(
      'R3.8',
      'CELL-08',
      cell08,
      (t, r) => air(r, '31.0'),
      ['critical/valueLimit/cell-types.LV25 @R1.V1 c1'],
      line: r'''| R3.8 | CELL-08 | V1 = 31.0: inside the printed range (30.55 to 52.6), below LV25 | critical / valueLimit / `cell-types.LV25` | `critical/valueLimit/cell-types.LV25 @R1.V1 c1` |''',
    ),
    RuleRow(
      'R3.9',
      'CELL-08',
      cell08,
      (t, r) => air(r, '30.54'),
      ['critical/valueLimit/cell-types.LV25 @R1.V1 c1'],
      line: r'''| R3.9 | CELL-08 | V1 = 30.54: outside the printed range (warning) and below LV25 (critical) | critical / valueLimit / `cell-types.LV25`; one warning | `critical/valueLimit/cell-types.LV25 @R1.V1 c1` |''',
    ),
    RuleRow(
      'R3.10',
      'CELL-09',
      cell09,
      (t, r) => air(r, '52.61'),
      ['warning/valueLimit/trial.V1#limits[1] @R1.V1 c1'],
      line: r'''| R3.10 | CELL-09 | V1 = 52.61: above the printed range; no level of CT21 has a high side | warning / valueLimit / `trial.V1#limits[1]` | `warning/valueLimit/trial.V1#limits[1] @R1.V1 c1` |''',
    ),
    RuleRow(
      'R3.11',
      'CELL-08',
      cell08,
      (t, r) {
        t.v1Limits = [
          bound(
            WarningLevel.critical,
            LimitSide.low,
            false,
            '30.55',
            FormatUnit.millivolts,
          ),
          t.v1Limits[1],
        ];
        air(r, '30.0');
      },
      ['critical/valueLimit/trial.V1#limits[0] @R1.V1 c1'],
      line: r'''| R3.11 | CELL-08 | V1's limit `[0]` made critical; V1 = 30.0: two limits raise critical | critical / valueLimit / `trial.V1#limits[0]` (the checklist's comes first) | `critical/valueLimit/trial.V1#limits[0] @R1.V1 c1` |''',
    ),
    RuleRow(
      'R3.12',
      'CELL-08',
      cell08,
      (t, r) => air(r, '30.0', 2),
      ['warning/valueLimit/trial.V1#limits[0] @R1.V1 c2'],
      line: r'''| R3.12 | CELL-08 | V1 = 30.0, cell 2 (CT22) | warning / valueLimit / `trial.V1#limits[0]` | `warning/valueLimit/trial.V1#limits[0] @R1.V1 c2` |''',
    ),
    RuleRow(
      'R3.13',
      'FIELD-05',
      field05,
      (t, r) {
        t.levelLimit('LV23', const UndecidedLimit('cell-types.Q23'));
        air(r, '33.09');
      },
      [
        'critical/valueLimit/cell-types.LV25 @R1.V1 c1',
        'nj cell-types.LV23/cell-types.Q23 @R1.V1 c1',
      ],
      line: r'''| R3.13 | FIELD-05 | V1 = 33.09, and LV23 made undecided (`cell-types.Q23`) | critical / valueLimit / `cell-types.LV25`, and not judged `cell-types.LV23`, question `cell-types.Q23`, wouldRaise false | `critical/valueLimit/cell-types.LV25 @R1.V1 c1`; `nj cell-types.LV23/cell-types.Q23 @R1.V1 c1` |''',
    ),
    RuleRow(
      'R3.14',
      'FIELD-05',
      field05,
      (t, r) {
        t.levelLimit(
          'LV23',
          bound(
            WarningLevel.critical,
            LimitSide.low,
            false,
            '41.3',
            FormatUnit.millivolts,
          ),
        );
        t.levelLimit(
          'LV25',
          bound(
            WarningLevel.info,
            LimitSide.low,
            false,
            '33.1',
            FormatUnit.millivolts,
          ),
        );
        air(r, '33.09');
      },
      ['critical/valueLimit/cell-types.LV23 @R1.V1 c1'],
      line: r'''| R3.14 | FIELD-05 | LV23 made critical and LV25 made info (their numbers unchanged); V1 = 33.09 | critical / valueLimit / `cell-types.LV23`: the highest level, not the lowest bound | `critical/valueLimit/cell-types.LV23 @R1.V1 c1` |''',
    ),
  ]);
}

/// One test per row of a decision table.
void runTable(String title, List<RuleRow> rows) => group(title, () {
  for (final row in rows) {
    test(rowTitle(row), () => runRow(row));
  }
});
