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

// R8 of docs/step-7/rules.md: computed values and the linearity. Every
// number is an invented fixture (test/rules/support/trial.dart): the
// theoretical value divides by 0.37, the linearity is shown with 3
// decimals, cut, and is critical below 61.5 %. The numbers quoted in the
// sentences are REQUIREMENTS.md's; they are never asserted here.

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/core/numbers/exact_decimal.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/format/format_values.dart';
import 'package:universal_ccr_checklist/rules/computed.dart';
import 'package:universal_ccr_checklist/rules/judgement.dart';
import 'package:universal_ccr_checklist/rules/run_input.dart';

import 'support/trial.dart';

const lin01 =
    'L109: "The linearity worksheet is a specific field type. It is '
    'configured with the number of sensors (usually 3, but some units like '
    'the rEvo can have 5)."';
const lin02 = 'L113: "Note the millivolts of the O2 sensor in the air."';
const lin03 =
    'L114: "Divide that number by 0.21. This gives the theoretical value in '
    'O2. (Computed by the application.)"';
const lin04 = 'L115: "When doing the O2 flush, note the millivolts."';
const lin05 =
    'L116: "Divide the actual millivolts by the theoretical value. This '
    'gives a coefficient that tells us how close to the theoretical value we '
    'are. (Computed by the application.)"';
const lin10 =
    'L124: "I wouldn\'t dive with a number below 75%: it is a critical '
    'warning."';
const lin11 =
    'L124: "There is no warning level above 75% and no rule for a result '
    'above 100%"';
const lin18 = 'L124: "The 75% is judged on the value shown with 2 decimals."';
const lin19 =
    'L124: "That value is cut, not rounded: 74.996 is shown as 74.99 and '
    'raises the critical warning."';
const cell17 = 'L150: "Linearity: below 75% is a critical warning."';
const cell28 =
    'L151: "Solid state sensors can be tested with the same linearity '
    'worksheet as galvanic cells: there is no difference for the linearity '
    'check."';

/// The readings of one cell: C1 in air at R8, C3 in oxygen at R9.
void readings(Run r, String? air, String? oxygen, int cell) {
  r.value('R8', 'C1', air, cell: cell);
  r.value('R9', 'C3', oxygen, cell: cell);
}

/// The linearity of the invented worksheet as shown, for [air] and
/// [oxygen], with the parts of [t].
ExactDecimal? shownLinearity(Trial t, String air, String oxygen) {
  final typed = {
    'cell-types.WP21': RunValue(
      valueId: 1,
      answerId: 1,
      stepKey: 'trial.R8',
      valueKey: 'trial.C1',
      number: n(air),
    ),
    'cell-types.WP23': RunValue(
      valueId: 2,
      answerId: 2,
      stepKey: 'trial.R9',
      valueKey: 'trial.C3',
      number: n(oxygen),
    ),
  };
  final computed = computePart('cell-types.WP24', t.parts, typed);
  if (computed is! Computed) return null;
  final shown = shownForLimits(computed, t.parts['cell-types.WP24']!);
  return shown is ShownNumber ? shown.value : null;
}

void Function(RunJudgement, Trial, Run) shows(
  String air,
  String oxygen,
  String expected,
) => (j, t, r) {
  final shown = shownLinearity(t, air, oxygen)!;
  expect(shown, n(expected));
  expect(shown.toString(), expected, reason: 'cut at the decimals');
};

const _wp24 = 'cell-types.WP24#limits[0]';

/// An invented level LV31 of the linearity, warning when below 61.51 %,
/// naming [type].
CellLevel lv31(Decided<String?> type) => CellLevel(
  id: 'cell-types.LV31',
  cellType: type,
  quantity: Quantity.linearity,
  limit: bound(
    WarningLevel.warning,
    LimitSide.low,
    false,
    '61.51',
    FormatUnit.percent,
  ),
);

/// [b] with the parts given in place of its own.
PartBody withBody(
  PartBody b, {
  Decided<FilledBy>? filled,
  Decided<Holds>? holds,
  Decided<Formula>? formula,
}) => PartBody(
  filled: filled ?? b.filled,
  content: b.content,
  holds: holds ?? b.holds,
  formula: formula ?? b.formula,
  shown: b.shown,
  limits: b.limits,
);

void main() {
  runTable('R8, computed values and the linearity', [
    RuleRow(
      'R8.1',
      'LIN-19',
      lin19,
      (t, r) => readings(r, '20.66', '34.34', 2),
      ['critical/computedLimit/$_wp24 @R9.C3 c2'],
      check: (j, t, r) {
        shows('20.66', '34.34', '61.499')(j, t, r);
        final l = j.warnings.single.limit;
        expect(l.side, LimitSide.low);
        expect(l.number, n('61.5'));
        expect(l.unit, FormatUnit.percent);
      },
      line: r'''| R8.1 | LIN-19 | 20.66, 34.34, cell 2 | exact 61.49951…%, shown 61.499 (cut); critical / computedLimit / `cell-types.WP24#limits[0]`, bound low 61.5 %, attached to C3 of R9. Rounded at 3 decimals it would be 61.500 and raise nothing: the row tells cut from rounded | `critical/computedLimit/cell-types.WP24#limits[0] @R9.C3 c2` |''',
    ),
    RuleRow(
      'R8.2',
      'LIN-18',
      lin18,
      (t, r) => readings(r, '20.60', '34.24', 2),
      ['critical/computedLimit/$_wp24 @R9.C3 c2'],
      check: shows('20.60', '34.24', '61.499'),
      line: r'''| R8.2 | LIN-18 | 20.60, 34.24, cell 2 | exact 61.49902…%, shown 61.499; critical / computedLimit / `cell-types.WP24#limits[0]` | `critical/computedLimit/cell-types.WP24#limits[0] @R9.C3 c2` |''',
    ),
    RuleRow(
      'R8.3',
      'LIN-18',
      lin18,
      (t, r) => readings(r, '20.72', '34.44', 2),
      [],
      check: shows('20.72', '34.44', '61.500'),
      line: r'''| R8.3 | LIN-18 | 20.72, 34.44, cell 2 | exactly 61.5 %, shown 61.500; none (below is not raised by the number) | none |''',
    ),
    RuleRow(
      'R8.4',
      'LIN-10',
      lin10,
      (t, r) => readings(r, '20.72', '34.45', 2),
      [],
      check: shows('20.72', '34.45', '61.517'),
      line: r'''| R8.4 | LIN-10 | 20.72, 34.45, cell 2 | 61.517…%, shown 61.517; none | none |''',
    ),
    RuleRow(
      'R8.5',
      'LIN-11',
      lin11,
      (t, r) => readings(r, '20.00', '58.00', 2),
      [],
      check: shows('20.00', '58.00', '107.300'),
      line: r'''| R8.5 | LIN-11 | 20.00, 58.00, cell 2 | 107.300 %; none | none |''',
    ),
    RuleRow(
      'R8.6',
      'LIN-05',
      lin05,
      (t, r) {
        readings(r, '0', '34.34', 2);
      },
      [
        'warning/solidStateReadsZero/cell-types.GR13 @R8.C1 c2',
        'nj $_wp24/zeroDivisor @R9.C3 c2',
      ],
      line: r'''| R8.6 | LIN-05 | 0, 34.34, cell 2 | not judged `cell-types.WP24#limits[0]`, reason `zeroDivisor`: the linearity still cannot be computed; and warning / solidStateReadsZero / `cell-types.GR13` on C1 of R8, since cell 2 is of the kind solid state (decision D39 (3), R4.29) | `warning/solidStateReadsZero/cell-types.GR13 @R8.C1 c2`; `nj cell-types.WP24#limits[0]/zeroDivisor @R9.C3 c2` |''',
    ),
    RuleRow(
      'R8.7',
      'LIN-04',
      lin04,
      (t, r) => readings(r, '20.66', '0', 2),
      ['critical/computedLimit/$_wp24 @R9.C3 c2'],
      check: shows('20.66', '0', '0.000'),
      line: r'''| R8.7 | LIN-04 | 20.66, 0, cell 2 | 0.000 %; critical / computedLimit / `cell-types.WP24#limits[0]` | `critical/computedLimit/cell-types.WP24#limits[0] @R9.C3 c2` |''',
    ),
    RuleRow(
      'R8.8',
      'LIN-02',
      lin02,
      (t, r) {
        readings(r, null, '34.34', 2);
      },
      [],
      line:
          r'''| R8.8 | LIN-02 | C1 empty, C3 = 34.34, cell 2 | none | none |''',
    ),
    RuleRow(
      'R8.9',
      'LIN-04',
      lin04,
      (t, r) {
        readings(r, '20.66', null, 2);
      },
      [],
      line:
          r'''| R8.9 | LIN-04 | C1 = 20.66, C3 empty, cell 2 | none | none |''',
    ),
    RuleRow(
      'R8.10',
      'LIN-03',
      lin03,
      (t, r) {
        t.changePart(
          'WP22',
          (b) => PartBody(
            filled: b.filled,
            holds: b.holds,
            formula: Known(
              Formula(dividend: 'cell-types.WP21', divisorNumber: n('0.41')),
            ),
            shown: b.shown,
          ),
        );
        readings(r, '20.66', '34.34', 2);
      },
      [],
      check: shows('20.66', '34.34', '68.148'),
      line: r'''| R8.10 | LIN-03 | WP22's divisor made 0.41; 20.66, 34.34, cell 2 | 41 × 34.34 / 20.66 = 68.1481…%, shown 68.148; none | none |''',
    ),
    RuleRow(
      'R8.11',
      'LIN-18',
      lin18,
      (t, r) {
        t.changePart(
          'WP24',
          (b) => PartBody(
            filled: b.filled,
            holds: b.holds,
            formula: b.formula,
            shown: const Known(
              Shown(
                decimals: Undecided('cell-types.Q27'),
                rounding: Known(Rounding.cut),
              ),
            ),
            limits: b.limits,
          ),
        );
        readings(r, '20.66', '34.34', 2);
      },
      ['nj $_wp24/cell-types.Q27 @R9.C3 c2'],
      line: r'''| R8.11 | LIN-18 | WP24's `shown` decimals made undecided (`cell-types.Q27`); 20.66, 34.34, cell 2 | not judged `cell-types.WP24#limits[0]`, question `cell-types.Q27` | `nj cell-types.WP24#limits[0]/cell-types.Q27 @R9.C3 c2` |''',
    ),
    RuleRow(
      'R8.12',
      'LIN-19',
      lin19,
      (t, r) {
        t.changePart(
          'WP24',
          (b) => PartBody(
            filled: b.filled,
            holds: b.holds,
            formula: b.formula,
            shown: const Known(
              Shown(decimals: Known(3), rounding: Known(Rounding.rounded)),
            ),
            limits: b.limits,
          ),
        );
        readings(r, '20.66', '34.34', 2);
      },
      ['nj $_wp24/roundingNotDefined @R9.C3 c2'],
      line: r'''| R8.12 | LIN-19 | WP24's `shown` made `3 decimals, rounded`; 20.66, 34.34, cell 2 | not judged, reason `roundingNotDefined` | `nj cell-types.WP24#limits[0]/roundingNotDefined @R9.C3 c2` |''',
    ),
    RuleRow(
      'R8.13',
      'CELL-28',
      cell28,
      (t, r) {
        readings(r, '20.66', '34.34', 2);
      },
      ['critical/computedLimit/$_wp24 @R9.C3 c2'],
      line: r'''| R8.13 | CELL-28 | 20.66, 34.34, cell 2 (CT22) | critical / computedLimit / `cell-types.WP24#limits[0]` | `critical/computedLimit/cell-types.WP24#limits[0] @R9.C3 c2` |''',
    ),
    RuleRow(
      'R8.14',
      'LIN-01',
      lin01,
      (t, r) {
        r.cells[3] = Run.cell(3, 3);
        r.cells[4] = Run.cell(4, 4);
        r.typeOfCell[3] = 'cell-types.CT22';
        r.typeOfCell[4] = 'cell-types.CT22';
        readings(r, '20.72', '34.45', 2);
        readings(r, '20.66', '34.34', 3);
        readings(r, '20.72', '34.45', 4);
      },
      ['critical/computedLimit/$_wp24 @R9.C3 c3'],
      line: r'''| R8.14 | LIN-01 | a unit of four cells, cells 2, 3 and 4 of type CT22 with the default dates (cell 1 left without values); C1 and C3 of cell 3 = (20.66, 34.34), of cells 2 and 4 = (20.72, 34.45) | one warning: critical / computedLimit / `cell-types.WP24#limits[0]`, about cell 3 only | `critical/computedLimit/cell-types.WP24#limits[0] @R9.C3 c3` |''',
    ),
    RuleRow(
      'R8.15',
      'LIN-05',
      lin05,
      (t, r) {
        r.value('R8', 'C1', '20.66', cell: 2);
        r.value('R9', 'C3', '34.34', cell: 1);
      },
      ['warning/valueLimit/cell-types.LV26 @R9.C3 c1'],
      line: r'''| R8.15 | LIN-05 | C1 of cell 2 = 20.66, C3 of cell 1 = 34.34 (one reading each) | warning / valueLimit / `cell-types.LV26` on C3 of cell 1 (its own oxygen level), and no linearity: the readings of two cells never pair | `warning/valueLimit/cell-types.LV26 @R9.C3 c1` |''',
    ),
    RuleRow(
      'R8.16',
      'LIN-03',
      lin03,
      (t, r) {
        t.changePart(
          'WP22',
          (b) => PartBody(
            filled: b.filled,
            holds: b.holds,
            formula: b.formula,
            shown: const Known(
              Shown(decimals: Known(1), rounding: Known(Rounding.cut)),
            ),
            limits: [
              bound(
                WarningLevel.warning,
                LimitSide.low,
                false,
                '50',
                FormatUnit.millivolts,
              ),
            ],
          ),
        );
        readings(r, '20.66', '34.34', 2);
      },
      [
        'critical/computedLimit/$_wp24 @R9.C3 c2',
        'nj cell-types.WP22#limits[0]/computedJudgementNotDecided @R8.C1 c2',
      ],
      line: r'''| R8.16 | LIN-03 | WP22 (the quotient by the divisor, not a linearity) given a limit `[0]` warning when below 50 mV, and its `shown` made 1 decimal, cut; 20.66, 34.34, cell 2 | not judged `cell-types.WP22#limits[0]`, reason `computedJudgementNotDecided` (rule 5a), attached to C1 of R8, the only input of WP22; and critical / computedLimit / `cell-types.WP24#limits[0]`: the linearity is still computed and judged | `critical/computedLimit/cell-types.WP24#limits[0] @R9.C3 c2`; `nj cell-types.WP22#limits[0]/computedJudgementNotDecided @R8.C1 c2` |''',
    ),
    RuleRow(
      'R8.17',
      'CELL-17',
      cell17,
      (t, r) {
        t.levelType('LV29', const Known('cell-types.CT21'));
        readings(r, '20.66', '34.34', 2);
      },
      ['critical/computedLimit/$_wp24 @R9.C3 c2'],
      line: r'''| R8.17 | CELL-17 | LV29 made to name CT21 only; 20.66, 34.34, cell 2 (CT22) | critical / computedLimit / `cell-types.WP24#limits[0]`: the part's own limit applies to every cell (open point O8) | `critical/computedLimit/cell-types.WP24#limits[0] @R9.C3 c2` |''',
    ),
    RuleRow(
      'R8.18',
      'CELL-17',
      cell17,
      (t, r) => readings(r, '20.66', '34.34', 1),
      [
        'critical/valueLimit/cell-types.LV25 @R8.C1 c1',
        'warning/valueLimit/cell-types.LV26 @R9.C3 c1',
        'critical/computedLimit/$_wp24 @R9.C3 c1',
      ],
      check: (j, t, r) => expect(j.warnings[1].limit.numberRaises, isTrue),
      line: r'''| R8.18 | CELL-17 | 20.66, 34.34, cell 1 (CT21) | three warnings: critical / valueLimit / `cell-types.LV25` on C1 (R8); warning / valueLimit / `cell-types.LV26` on C3 (R9), numberRaises true; critical / computedLimit / `cell-types.WP24#limits[0]` on C3 (R9) | `critical/valueLimit/cell-types.LV25 @R8.C1 c1`; `warning/valueLimit/cell-types.LV26 @R9.C3 c1`; `critical/computedLimit/cell-types.WP24#limits[0] @R9.C3 c1` |''',
    ),
    RuleRow(
      'R8.19',
      'LIN-02',
      lin02,
      (t, r) {
        t.changePart(
          'WP21',
          (b) => PartBody(
            filled: const Undecided('cell-types.Q37'),
            holds: b.holds,
          ),
        );
        readings(r, '20.66', '34.34', 2);
      },
      ['nj -/cell-types.Q37 @R8.C1 c2', 'nj $_wp24/cell-types.Q37 @R9.C3 c2'],
      line: r'''| R8.19 | LIN-02 | WP21's `filled` made undecided (`cell-types.Q37`); C1 = 20.66, C3 = 34.34, cell 2 | not judged, `what` null, question `cell-types.Q37`, about C1 of R8; and not judged `cell-types.WP24#limits[0]`, question `cell-types.Q37`, attached to C3 of R9 (rule 11) | `nj -/cell-types.Q37 @R8.C1 c2`; `nj cell-types.WP24#limits[0]/cell-types.Q37 @R9.C3 c2` |''',
    ),
    RuleRow(
      'R8.20',
      'LIN-05',
      lin05,
      (t, r) {
        t.w1Columns.remove('trial.C4');
        readings(r, '20.66', '34.34', 2);
      },
      ['critical/computedLimit/$_wp24 @R9.C3 c2'],
      line: r'''| R8.20 | LIN-05 | column C4 removed from W1, so that no column shows WP24; C1 = 20.66, C3 = 34.34, cell 2 | critical / computedLimit / `cell-types.WP24#limits[0]`, attached to C3 of R9 (rule 10) | `critical/computedLimit/cell-types.WP24#limits[0] @R9.C3 c2` |''',
    ),
    RuleRow(
      'R8.21',
      'LIN-01',
      lin01,
      (t, r) {
        t.w1Columns['trial.C1'] = const Undecided('trial.Q39');
        r.value('R8', 'C1', '20.66', cell: 2);
      },
      ['nj -/trial.Q39 @R8.C1 c2'],
      line: r'''| R8.21 | LIN-01 | the part of column C1 made undecided (`trial.Q39`); C1 = 20.66, cell 2 | not judged, `what` null, question `trial.Q39`, about C1 of R8 (rule 11) | `nj -/trial.Q39 @R8.C1 c2` |''',
    ),
    RuleRow(
      'R8.22',
      'LIN-01',
      lin01,
      (t, r) {
        t.w1Definition = const Undecided('trial.Q40');
        r.value('R8', 'C1', '20.66', cell: 2);
      },
      ['nj -/trial.Q40 @R8.C1 c2'],
      line: r'''| R8.22 | LIN-01 | the definition of W1 made undecided (`trial.Q40`); C1 = 20.66, cell 2 | not judged, `what` null, question `trial.Q40`, about C1 of R8 | `nj -/trial.Q40 @R8.C1 c2` |''',
    ),
    RuleRow(
      'R8.23',
      'LIN-05',
      lin05,
      (t, r) {
        t.changePart(
          'WP24',
          (b) => withBody(b, filled: const Undecided('cell-types.Q42')),
        );
        readings(r, '20.66', '34.34', 2);
      },
      ['nj $_wp24/cell-types.Q42 @R9.C3 c2'],
      line: r'''| R8.23 | LIN-05 | WP24's `filled` made undecided (`cell-types.Q42`); 20.66, 34.34, cell 2 | not judged `cell-types.WP24#limits[0]`, question `cell-types.Q42`, attached to C3 of R9 (the cell's typed reading whose row comes last) | `nj cell-types.WP24#limits[0]/cell-types.Q42 @R9.C3 c2` |''',
    ),
    RuleRow(
      'R8.24',
      'LIN-05',
      lin05,
      (t, r) {
        t.changePart(
          'WP24',
          (b) => withBody(b, formula: const Undecided('cell-types.Q43')),
        );
        readings(r, '20.66', '34.34', 2);
      },
      ['nj $_wp24/cell-types.Q43 @R9.C3 c2'],
      line: r'''| R8.24 | LIN-05 | WP24's `formula` made undecided (`cell-types.Q43`); 20.66, 34.34, cell 2 | not judged `cell-types.WP24#limits[0]`, question `cell-types.Q43`, attached to C3 of R9 | `nj cell-types.WP24#limits[0]/cell-types.Q43 @R9.C3 c2` |''',
    ),
    RuleRow(
      'R8.25',
      'LIN-10',
      lin10,
      (t, r) {
        t.changePart(
          'WP24',
          (b) => withBody(b, holds: const Undecided('cell-types.Q44')),
        );
        readings(r, '20.66', '34.34', 2);
      },
      ['nj $_wp24/cell-types.Q44 @R9.C3 c2'],
      line: r'''| R8.25 | LIN-10 | WP24's `holds` made undecided (`cell-types.Q44`); 20.66, 34.34, cell 2 | not judged `cell-types.WP24#limits[0]`, question `cell-types.Q44`, attached to C3 of R9 | `nj cell-types.WP24#limits[0]/cell-types.Q44 @R9.C3 c2` |''',
    ),
    RuleRow(
      'R8.26',
      'LIN-10',
      lin10,
      (t, r) {
        t.changePart(
          'WP24',
          (b) => withBody(
            b,
            holds: const Known(
              Holds(
                type: Undecided('cell-types.Q45'),
                unit: Known(FormatUnit.percent),
              ),
            ),
          ),
        );
        readings(r, '20.66', '34.34', 2);
      },
      ['nj $_wp24/cell-types.Q45 @R9.C3 c2'],
      line: r'''| R8.26 | LIN-10 | the type that WP24 holds made undecided (`cell-types.Q45`); 20.66, 34.34, cell 2 | not judged `cell-types.WP24#limits[0]`, question `cell-types.Q45`, attached to C3 of R9 | `nj cell-types.WP24#limits[0]/cell-types.Q45 @R9.C3 c2` |''',
    ),
    RuleRow(
      'R8.27',
      'LIN-01',
      lin01,
      (t, r) {
        t.w1Columns['trial.C1'] = const Known('cell-types.WP99');
        readings(r, '20.66', '34.34', 2);
      },
      ['nj -/notInDefinition @R8.C1 c2'],
      line: r'''| R8.27 | LIN-01 | the part of column C1 made `cell-types.WP99`, which WD21 does not have; 20.66, 34.34, cell 2 | not judged, `what` null, reason `notInDefinition`, about C1 of R8; no linearity (its reading in air is not known) | `nj -/notInDefinition @R8.C1 c2` |''',
    ),
    RuleRow(
      'R8.28',
      'LIN-01',
      lin01,
      (t, r) {
        t.w1Definition = const Known('cell-types.WD99');
        r.value('R8', 'C1', '20.66', cell: 2);
      },
      ['nj -/notInDefinition @R8.C1 c2'],
      line: r'''| R8.28 | LIN-01 | the definition of W1 made `cell-types.WD99`, which the file does not have; C1 = 20.66, cell 2 | not judged, `what` null, reason `notInDefinition`, about C1 of R8 | `nj -/notInDefinition @R8.C1 c2` |''',
    ),
    RuleRow(
      'R8.29',
      'LIN-10',
      lin10,
      (t, r) {
        t.levels['cell-types.LV31'] = lv31(const Undecided('cell-types.Q57'));
        readings(r, '20.66', '34.34', 2);
      },
      [
        'critical/computedLimit/$_wp24 @R9.C3 c2',
        'nj cell-types.LV31/cell-types.Q57 @R9.C3 c2',
      ],
      line: r'''| R8.29 | LIN-10 | a level LV31 added: `linearity`, warning when below 61.51 %, its `cellType` undecided (`cell-types.Q57`); 20.66, 34.34, cell 2 | critical / computedLimit / `cell-types.WP24#limits[0]`, and not judged `cell-types.LV31`, question `cell-types.Q57` (61.499 raises it, under the answers that name CT22) | `critical/computedLimit/cell-types.WP24#limits[0] @R9.C3 c2`; `nj cell-types.LV31/cell-types.Q57 @R9.C3 c2` |''',
    ),
    RuleRow(
      'R8.30',
      'LIN-10',
      lin10,
      (t, r) {
        t.levels['cell-types.LV31'] = lv31(const Undecided('cell-types.Q57'));
        readings(r, '20.72', '34.45', 2);
      },
      [],
      line: r'''| R8.30 | LIN-10 | the same; 20.72, 34.45, cell 2 | none: 61.517 raises LV31 under no answer | none |''',
    ),
    RuleRow(
      'R8.31',
      'CELL-17',
      cell17,
      (t, r) {
        t.levelType('LV29', const Undecided('cell-types.Q58'));
        readings(r, '20.66', '34.34', 2);
      },
      ['critical/computedLimit/$_wp24 @R9.C3 c2'],
      line: r'''| R8.31 | CELL-17 | LV29's `cellType` made undecided (`cell-types.Q58`); 20.66, 34.34, cell 2 | critical / computedLimit / `cell-types.WP24#limits[0]`, and nothing not judged: the part's own limit judges every cell (open point O8), whatever type LV29 names | `critical/computedLimit/cell-types.WP24#limits[0] @R9.C3 c2` |''',
    ),
    RuleRow(
      'R8.32',
      'LIN-10',
      lin10,
      (t, r) {
        t.changePart(
          'WP24',
          (b) => withBody(b, holds: const Undecided('cell-types.Q44')),
        );
        t.levels['cell-types.LV31'] = lv31(const Known(null));
        readings(r, '20.66', '34.34', 2);
      },
      [
        'nj $_wp24/cell-types.Q44 @R9.C3 c2',
        'nj cell-types.LV31/cell-types.Q44 @R9.C3 c2',
      ],
      line: r'''| R8.32 | LIN-10 | WP24's `holds` made undecided (`cell-types.Q44`), and a level LV31 added for all types: `linearity`, warning when below 61.51 %; 20.66, 34.34, cell 2 | not judged `cell-types.WP24#limits[0]` and not judged `cell-types.LV31`, both question `cell-types.Q44`: a part that may hold the linearity brings the linearity levels | `nj cell-types.WP24#limits[0]/cell-types.Q44 @R9.C3 c2`; `nj cell-types.LV31/cell-types.Q44 @R9.C3 c2` |''',
    ),
    RuleRow(
      'R8.33',
      'LIN-10',
      lin10,
      (t, r) {
        t.kinds.remove('cell-types.CT21');
        t.levels['cell-types.LV31'] = lv31(const Undecided('cell-types.Q57'));
        readings(r, '20.66', '34.34', 2);
      },
      ['critical/computedLimit/cell-types.WP24#limits[0] @R9.C3 c2'],
      line: r'''| R8.33 | LIN-10 | the file with one cell type, CT22; a level LV31 added as in R8.29, its `cellType` undecided (`cell-types.Q57`); 20.66, 34.34, cell 2 | critical / computedLimit / `cell-types.WP24#limits[0]`, and nothing not judged: LV31 applies under every answer of its cell type and raises a warning, below the critical limit of the part (decision D37 (b)) | `critical/computedLimit/cell-types.WP24#limits[0] @R9.C3 c2` |''',
    ),
    RuleRow(
      'R8.34',
      'LIN-10',
      lin10,
      (t, r) {
        t.levels['cell-types.LV31'] = CellLevel(
          id: 'cell-types.LV31',
          cellType: const Known(null),
          quantity: Quantity.linearity,
          limit: BoundLimit(
            level: const Undecided('cell-types.Q67'),
            side: const Known(LimitSide.low),
            numberRaises: const Known(false),
            number: Known(n('61.51')),
            unit: const Known(FormatUnit.percent),
            sources: src(SourceKind.requirements),
          ),
        );
        readings(r, '20.66', '34.34', 2);
      },
      [
        'critical/computedLimit/cell-types.WP24#limits[0] @R9.C3 c2',
        'nj cell-types.LV31/cell-types.Q67 raise @R9.C3 c2',
      ],
      line: r'''| R8.34 | LIN-10 | a level LV31 added for all types: `linearity`, below 61.51 %, its `level` undecided (`cell-types.Q67`); 20.66, 34.34, cell 2 | critical / computedLimit / `cell-types.WP24#limits[0]`, and not judged `cell-types.LV31`, question `cell-types.Q67`, wouldRaise true: 61.499 raises LV31 at info at least (decision D37 (c)), below the critical limit of the part | `critical/computedLimit/cell-types.WP24#limits[0] @R9.C3 c2`; `nj cell-types.LV31/cell-types.Q67 raise @R9.C3 c2` |''',
    ),
    RuleRow(
      'R8.35',
      'LIN-10',
      lin10,
      (t, r) {
        // A part of WD21 that the diver fills, that no column shows, with a
        // limit in per cent; LV31 brings that limit to the linearity.
        t.parts['cell-types.WP25'] = PartBody(
          filled: const Known(FilledBy.diver),
          holds: const Known(
            Holds(
              type: Known(PartType.number),
              unit: Known(FormatUnit.percent),
            ),
          ),
          limits: [
            bound(
              WarningLevel.warning,
              LimitSide.low,
              false,
              '61.51',
              FormatUnit.percent,
            ),
          ],
        );
        t.levels['cell-types.LV31'] = CellLevel(
          id: 'cell-types.LV31',
          cellType: const Undecided('cell-types.Q78'),
          quantity: Quantity.linearity,
          limit: const PartLimit('cell-types.WP25'),
        );
        readings(r, '20.66', '34.34', 2);
      },
      [
        'critical/computedLimit/cell-types.WP24#limits[0] @R9.C3 c2',
        'nj cell-types.WP25#limits[0]/cell-types.Q78 @R9.C3 c2',
      ],
      line: r'''| R8.35 | LIN-10 | a part WP25 added, filled by the diver and shown by no column, with a limit `[0]` warning when below 61.51 %; a level LV31 added: `linearity`, part `cell-types.WP25`, its `cellType` undecided (`cell-types.Q78`), in the file of two types; 20.66, 34.34, cell 2 | critical / computedLimit / `cell-types.WP24#limits[0]`, and not judged `cell-types.WP25#limits[0]`, question `cell-types.Q78`: 61.499 raises the limit of WP25 under the answers that name CT22 or all, and nothing under CT21 (decision D37 (d)); the cell type of a level that names another part's limits is read (review of D37, N4) | `critical/computedLimit/cell-types.WP24#limits[0] @R9.C3 c2`; `nj cell-types.WP25#limits[0]/cell-types.Q78 @R9.C3 c2` |''',
    ),
  ]);

  group('the exact fraction of a computation', () {
    test('a computed divisor enters exact, never as shown, cut once', () {
      final t = Trial();
      // 34.34 x 0.37 / 20.66 x 100 = 61.4995...: a divisor cut at one
      // decimal first (55.8) would give 61.54, above the invented limit.
      expect(shownLinearity(t, '20.66', '34.34'), n('61.499'));
    });

    test('a computation never throws on a zero or a negative reading', () {
      final t = Trial();
      expect(shownLinearity(t, '0', '0'), isNull);
      expect(shownLinearity(t, '-20.66', '34.34'), n('-61.499'));
    });
  });
}

/// One test per row of a decision table.
void runTable(String title, List<RuleRow> rows) => group(title, () {
  for (final row in rows) {
    test(rowTitle(row), () => runRow(row));
  }
});
