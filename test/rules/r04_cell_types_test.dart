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

// R4 of docs/step-7/rules.md: which levels apply to a cell, and the solid
// state sensor. Every number is an invented fixture
// (test/rules/support/trial.dart).

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/format/format_values.dart';
import 'package:universal_ccr_checklist/rules/judgement.dart';

import 'support/trial.dart';

const cell07a = 'L139: "The rules live in the **cell type**."';
const cell07c =
    'L139: "They are a configuration option that the user can edit, with 3 '
    'limiting factors:"';
const cell28 =
    'L151: "Solid state sensors can be tested with the same linearity '
    'worksheet as galvanic cells: there is no difference for the linearity '
    'check."';
const cell29 =
    'L151: "For the millivolts I have no answer, so we use this default: if '
    'the documentation of the CCR model gives values for the galvanic cells, '
    'we use the same values for the solid state cells; if it does not, we '
    'use the 75% threshold by default."';
const cell30 =
    'L151: "So my own millivolt levels for galvanic cells, which come from no '
    'model\'s documentation, do not apply to a solid state sensor"';
const cell31 =
    'L151: "a millivolt range printed by the model\'s checklist or manual '
    'does"';
const cell32 =
    'L151: "the age limit and the 75% linearity limit always apply."';
const cell34 =
    'L151: "When a solid state sensor reads 0 mV in air, it is a critical '
    'warning: the potential causes are multiple (lack of power, faulty '
    'wiring, sensor failure, reversed polarity, etc.) but are all life '
    'threatening."';

void main() {
  runTable('R4, which levels apply to a cell', [
    RuleRow(
      'R4.1',
      'CELL-07a',
      cell07a,
      (t, r) {
        r.value('R1', 'V1', '37.69', cell: 1);
      },
      ['warning/valueLimit/cell-types.LV24 @R1.V1 c1'],
      line: r'''| R4.1 | CELL-07a | V1 = 37.69 about cell 1 (CT21) | warning / valueLimit / `cell-types.LV24` | `warning/valueLimit/cell-types.LV24 @R1.V1 c1` |''',
    ),
    RuleRow(
      'R4.2',
      'CELL-30',
      cell30,
      (t, r) {
        r.value('R1', 'V1', '37.69', cell: 2);
      },
      [],
      line: r'''| R4.2 | CELL-30 | V1 = 37.69 about cell 2 (CT22) | none: no millivolt level names CT22 | none |''',
    ),
    RuleRow(
      'R4.3',
      'CELL-31',
      cell31,
      (t, r) {
        r.value('R1', 'V1', '30.0', cell: 2);
      },
      ['warning/valueLimit/trial.V1#limits[0] @R1.V1 c2'],
      line: r'''| R4.3 | CELL-31 | V1 = 30.0 about cell 2 (CT22) | warning / valueLimit / `trial.V1#limits[0]` | `warning/valueLimit/trial.V1#limits[0] @R1.V1 c2` |''',
    ),
    RuleRow(
      'R4.4',
      'CELL-07a',
      cell07a,
      (t, r) {
        r.value('R2', 'V2', '52.25', cell: 1);
      },
      ['warning/valueLimit/cell-types.LV26 @R2.V2 c1'],
      line: r'''| R4.4 | CELL-07a | V2 (oxygen) = 52.25 about cell 1 | warning / valueLimit / `cell-types.LV26`, numberRaises true | `warning/valueLimit/cell-types.LV26 @R2.V2 c1` |''',
    ),
    RuleRow(
      'R4.5',
      'CELL-30',
      cell30,
      (t, r) {
        r.value('R2', 'V2', '52.25', cell: 2);
      },
      [],
      line: r'''| R4.5 | CELL-30 | V2 = 52.25 about cell 2 | none | none |''',
    ),
    RuleRow(
      'R4.6',
      'CELL-07a',
      cell07a,
      (t, r) {
        t.levelType('LV24', const Known(null));
        r.value('R1', 'V1', '37.69', cell: 2);
      },
      ['warning/valueLimit/cell-types.LV24 @R1.V1 c2'],
      line: r'''| R4.6 | CELL-07a | LV24's `cellType` made `all`; V1 = 37.69 about cell 2 | warning / valueLimit / `cell-types.LV24` | `warning/valueLimit/cell-types.LV24 @R1.V1 c2` |''',
    ),
    RuleRow(
      'R4.7',
      'CELL-07a',
      cell07a,
      (t, r) {
        t.kinds['cell-types.CT21'] = CellKind.solidState;
        r.value('R1', 'V1', '37.69', cell: 1);
      },
      ['warning/valueLimit/cell-types.LV24 @R1.V1 c1'],
      line: r'''| R4.7 | CELL-07a | CT21's kind made `solidState` (LV23 to LV26 still name CT21); V1 = 37.69 about cell 1 | warning / valueLimit / `cell-types.LV24`: the kind does not choose the levels (it is read only for a reading of zero in air, R4.28) | `warning/valueLimit/cell-types.LV24 @R1.V1 c1` |''',
    ),
    RuleRow(
      'R4.8',
      'CELL-07c',
      cell07c,
      (t, r) {
        t.levelType('LV24', const Undecided('cell-types.Q24'));
        r.value('R1', 'V1', '37.69', cell: 2);
      },
      ['nj cell-types.LV24/cell-types.Q24 @R1.V1 c2'],
      line: r'''| R4.8 | CELL-07c | LV24's `cellType` made undecided (`cell-types.Q24`); V1 = 37.69 about cell 2 | not judged `cell-types.LV24`, question `cell-types.Q24`, wouldRaise false (the answer CT21 raises nothing for cell 2) | `nj cell-types.LV24/cell-types.Q24 @R1.V1 c2` |''',
    ),
    RuleRow(
      'R4.9',
      'CELL-07c',
      cell07c,
      (t, r) {
        t.levelType('LV24', const Undecided('cell-types.Q24'));
        r.value('R1', 'V1', '45', cell: 2);
      },
      [],
      line: r'''| R4.9 | CELL-07c | the same; V1 = 45 about cell 2 | none: LV24 raises nothing at 45, whatever type it names (decision D36 (1): every answer gives the same result) | none |''',
    ),
    RuleRow(
      'R4.10',
      'CELL-07a',
      cell07a,
      (t, r) {
        r.value('R1', 'V1', '37.69');
      },
      ['nj -/noCell @R1.V1'],
      line: r'''| R4.10 | CELL-07a | V1 = 37.69 about no cell (`NoSubject`) | one entry: not judged, `what` null, reason `noCell`, about the value, wouldRaise false; the checklist's limits judge it and raise nothing | `nj -/noCell @R1.V1` |''',
    ),
    RuleRow(
      'R4.11',
      'CELL-07a',
      cell07a,
      (t, r) {
        r.cells[3] = Run.cell(3, 3);
        r.value('R1', 'V1', '37.69', cell: 3, typeKey: 'cell-types.CT99');
      },
      ['nj -/cellTypeUnknown @R1.V1 c3'],
      line: r'''| R4.11 | CELL-07a | V1 = 37.69 about a cell whose frozen type key is `cell-types.CT99` (a cell 3 of the unit, default dates) | one entry: not judged, `what` null, reason `cellTypeUnknown`, about the value and cell 3, wouldRaise false; no age is judged for cell 3 | `nj -/cellTypeUnknown @R1.V1 c3` |''',
    ),
    RuleRow(
      'R4.12',
      'CELL-07c',
      cell07c,
      (t, r) {
        t.extraRows = [
          Trial.row(
            'R12',
            values: [
              Trial.value(
                'V10',
                ValueType.number,
                const Known(FormatUnit.millivolts),
                perCell: true,
              ),
            ],
          ),
        ];
        r.value('R12', 'V10', '30.0', cell: 1);
      },
      [],
      line: r'''| R4.12 | CELL-07c | a value of type `number`, mV, per cell, = 30.0, about cell 1, no limit | none: no level judges a `number` | none |''',
    ),
    RuleRow(
      'R4.13',
      'CELL-07a',
      cell07a,
      (t, r) {
        r.value('R8', 'C1', '37.69', cell: 1);
      },
      ['warning/valueLimit/cell-types.LV24 @R8.C1 c1'],
      line: r'''| R4.13 | CELL-07a | column C1 (part WP21, `cellMillivoltsInAir`) = 37.69 for cell 1, filled at R8 | warning / valueLimit / `cell-types.LV24`, about the value (`trial.R8`, `trial.C1`, cell 1) | `warning/valueLimit/cell-types.LV24 @R8.C1 c1` |''',
    ),
    RuleRow(
      'R4.14',
      'CELL-28',
      cell28,
      (t, r) {
        r.value('R8', 'C1', '20.66', cell: 2);
        r.value('R9', 'C3', '34.34', cell: 2);
      },
      ['critical/computedLimit/cell-types.WP24#limits[0] @R9.C3 c2'],
      line: r'''| R4.14 | CELL-28 | C1 = 20.66, C3 = 34.34 for cell 2 (CT22) | critical / computedLimit / `cell-types.WP24#limits[0]` (R8) | `critical/computedLimit/cell-types.WP24#limits[0] @R9.C3 c2` |''',
    ),
    RuleRow(
      'R4.15',
      'CELL-32',
      cell32,
      (t, r) {
        r.dates(2, installed: '2021-06-15');
        r.value('R1', 'V1', '45', cell: 2);
      },
      ['critical/cellAge/cell-types.LV27 @R1.V1 c2'],
      line: r'''| R4.15 | CELL-32 | V1 = 45 about cell 2; cell 2 installed 2021-06-15; run 2024-06-15 | critical / cellAge / `cell-types.LV27` (R7), attached to V1 of cell 2 | `critical/cellAge/cell-types.LV27 @R1.V1 c2` |''',
    ),
    RuleRow(
      'R4.16',
      'CELL-29',
      cell29,
      (t, r) {
        r.value('R1', 'V1', '30.0', cell: 2);
        r.value('R8', 'C1', '20.66', cell: 2);
        r.value('R9', 'C3', '34.34', cell: 2);
      },
      [
        'warning/valueLimit/trial.V1#limits[0] @R1.V1 c2',
        'critical/computedLimit/cell-types.WP24#limits[0] @R9.C3 c2',
      ],
      line: r'''| R4.16 | CELL-29 | V1 = 30.0 about cell 2 (CT22), and C1 = 20.66, C3 = 34.34 for cell 2 | warning / valueLimit / `trial.V1#limits[0]` on V1 of cell 2 (the range of the model's checklist applies), and critical / computedLimit / `cell-types.WP24#limits[0]` on C3 of R9 for cell 2 (the linearity limit applies) | `warning/valueLimit/trial.V1#limits[0] @R1.V1 c2`; `critical/computedLimit/cell-types.WP24#limits[0] @R9.C3 c2` |''',
    ),
    RuleRow(
      'R4.17',
      'CELL-07a',
      cell07a,
      (t, r) {
        t.levels.remove('cell-types.LV26');
        r.cells[3] = Run.cell(3, 3, installed: '2000-01-01');
        r.value('R2', 'V2', '58.3', cell: 3, typeKey: 'cell-types.CT99');
      },
      ['nj -/cellTypeUnknown @R2.V2 c3'],
      line: r'''| R4.17 | CELL-07a | LV26 removed (no level of the oxygen); V2 = 58.3 about a cell 3 of the unit, installed 2000-01-01, whose frozen type key is `cell-types.CT99` | one entry: not judged, `what` null, reason `cellTypeUnknown`, about V2 and cell 3: its age is not judged, and says so | `nj -/cellTypeUnknown @R2.V2 c3` |''',
    ),
    RuleRow(
      'R4.18',
      'CELL-07a',
      cell07a,
      (t, r) {
        t.levels.remove('cell-types.LV26');
        r.typeOfCell.remove(1);
        r.value('R2', 'V2', '58.3', cell: 1);
      },
      ['nj -/cellTypeUnknown @R2.V2 c1'],
      line: r'''| R4.18 | CELL-07a | LV26 removed; V2 = 58.3 about cell 1, a value that froze no type | one entry: not judged, `what` null, reason `cellTypeUnknown`, about V2 and cell 1 | `nj -/cellTypeUnknown @R2.V2 c1` |''',
    ),
    RuleRow(
      'R4.19',
      'CELL-07c',
      cell07c,
      (t, r) {
        t.kinds.remove('cell-types.CT22');
        t.levelType('LV24', const Undecided('cell-types.Q24'));
        r.value('R1', 'V1', '37.69', cell: 1);
      },
      ['warning/valueLimit/cell-types.LV24 @R1.V1 c1'],
      line: r'''| R4.19 | CELL-07c | the file with one cell type, CT21; LV24's `cellType` made undecided (`cell-types.Q24`); V1 = 37.69 about cell 1 | warning / valueLimit / `cell-types.LV24`, as a decided level: every answer of its cell type (the one type of the file, or all) applies to cell 1 (decision D37 (b)) | `warning/valueLimit/cell-types.LV24 @R1.V1 c1` |''',
    ),
    RuleRow(
      'R4.20',
      'CELL-07a',
      cell07a,
      (t, r) {
        t.levelLimit(
          'LV24',
          BoundLimit(
            level: const Undecided('cell-types.Q65'),
            side: const Known(LimitSide.low),
            numberRaises: const Known(false),
            number: Known(n('37.7')),
            unit: const Known(FormatUnit.millivolts),
            sources: src(SourceKind.requirements),
          ),
        );
        r.value('R1', 'V1', '37.69', cell: 1);
      },
      [
        'info/valueLimit/cell-types.LV23 @R1.V1 c1',
        'nj cell-types.LV24/cell-types.Q65 raise @R1.V1 c1',
      ],
      line: r'''| R4.20 | CELL-07a | LV24's `level` made undecided (`cell-types.Q65`); V1 = 37.69 about cell 1 | info / valueLimit / `cell-types.LV23`: LV23 raises info and LV24 at least info, and at equal levels the first in the order of the file is recorded; and not judged `cell-types.LV24`, question `cell-types.Q65`, wouldRaise true (decision D37 (c)) | `info/valueLimit/cell-types.LV23 @R1.V1 c1`; `nj cell-types.LV24/cell-types.Q65 raise @R1.V1 c1` |''',
    ),
    RuleRow(
      'R4.21',
      'CELL-34',
      cell34,
      (t, r) {
        r.value('R1', 'V1', '0', cell: 2);
      },
      [
        'warning/valueLimit/trial.V1#limits[0] @R1.V1 c2',
        'warning/solidStateReadsZero/cell-types.GR13 @R1.V1 c2',
      ],
      check: (j, t, r) {
        final w = j.warnings.last;
        expect(w.limit.form, LimitForm.none);
        expect(w.limit.number, isNull);
        expect(w.place.valueId, isNotNull);
      },
      line: r'''| R4.21 | CELL-34 | V1 = 0 about cell 2 (CT22, of the kind solid state) | warning / valueLimit / `trial.V1#limits[0]` (the range of the checklist), and warning / solidStateReadsZero / `cell-types.GR13` (the level of GR13 in F), form none, about the same value: two things judged (decision D39 (3) and (5)) | `warning/valueLimit/trial.V1#limits[0] @R1.V1 c2`; `warning/solidStateReadsZero/cell-types.GR13 @R1.V1 c2` |''',
    ),
    RuleRow(
      'R4.22',
      'CELL-34',
      cell34,
      (t, r) {
        r.value('R1', 'V1', '0.00', cell: 2);
      },
      [
        'warning/valueLimit/trial.V1#limits[0] @R1.V1 c2',
        'warning/solidStateReadsZero/cell-types.GR13 @R1.V1 c2',
      ],
      line: r'''| R4.22 | CELL-34 | V1 = 0.00 (scale 2) about cell 2 | the same two warnings: zero is a value, whatever its decimals | `warning/valueLimit/trial.V1#limits[0] @R1.V1 c2`; `warning/solidStateReadsZero/cell-types.GR13 @R1.V1 c2` |''',
    ),
    RuleRow(
      'R4.23',
      'CELL-34',
      cell34,
      (t, r) {
        r.value('R1', 'V1', '0.01', cell: 2);
      },
      ['warning/valueLimit/trial.V1#limits[0] @R1.V1 c2'],
      line: r'''| R4.23 | CELL-34 | V1 = 0.01 about cell 2 | warning / valueLimit / `trial.V1#limits[0]` only: 0.01 is not zero | `warning/valueLimit/trial.V1#limits[0] @R1.V1 c2` |''',
    ),
    RuleRow(
      'R4.24',
      'CELL-34',
      cell34,
      (t, r) {
        r.value('R1', 'V1', '-0.5', cell: 2);
      },
      ['warning/valueLimit/trial.V1#limits[0] @R1.V1 c2'],
      line: r'''| R4.24 | CELL-34 | V1 = -0.5 about cell 2 | warning / valueLimit / `trial.V1#limits[0]` only: a negative number is not zero (decision D39 (3)) | `warning/valueLimit/trial.V1#limits[0] @R1.V1 c2` |''',
    ),
    RuleRow(
      'R4.25',
      'CELL-34',
      cell34,
      (t, r) {
        r.value('R1', 'V1', '0', cell: 1);
      },
      ['critical/valueLimit/cell-types.LV25 @R1.V1 c1'],
      line: r'''| R4.25 | CELL-34 | V1 = 0 about cell 1 (CT21, of the kind galvanic) | critical / valueLimit / `cell-types.LV25` only: the levels of its type judge a galvanic cell, as before, and nothing comes from GR13 | `critical/valueLimit/cell-types.LV25 @R1.V1 c1` |''',
    ),
    RuleRow(
      'R4.26',
      'CELL-34',
      cell34,
      (t, r) {
        r.value('R2', 'V2', '0', cell: 2);
      },
      [],
      line: r'''| R4.26 | CELL-34 | V2 (the reading in oxygen) = 0 about cell 2 | none: GR13 judges the reading in air only | none |''',
    ),
    RuleRow(
      'R4.27',
      'CELL-34',
      cell34,
      (t, r) {
        t.openKinds['cell-types.CT22'] = 'cell-types.Q76';
        r.value('R1', 'V1', '0', cell: 2);
      },
      [
        'warning/valueLimit/trial.V1#limits[0] @R1.V1 c2',
        'nj cell-types.GR13/cell-types.Q76 @R1.V1 c2',
      ],
      line: r'''| R4.27 | CELL-34 | CT22's kind made undecided (`cell-types.Q76`); V1 = 0 about cell 2 | warning / valueLimit / `trial.V1#limits[0]`, and not judged `cell-types.GR13`, question `cell-types.Q76`, wouldRaise false: a solid state sensor raises GR13, a galvanic cell does not (decision D37 (d)) | `warning/valueLimit/trial.V1#limits[0] @R1.V1 c2`; `nj cell-types.GR13/cell-types.Q76 @R1.V1 c2` |''',
    ),
    RuleRow(
      'R4.28',
      'CELL-34',
      cell34,
      (t, r) {
        t.kinds['cell-types.CT21'] = CellKind.solidState;
        r.value('R1', 'V1', '0', cell: 1);
      },
      [
        'critical/valueLimit/cell-types.LV25 @R1.V1 c1',
        'warning/solidStateReadsZero/cell-types.GR13 @R1.V1 c1',
      ],
      line: r'''| R4.28 | CELL-34 | CT21's kind made `solidState` (LV23 to LV26 still name CT21); V1 = 0 about cell 1 | critical / valueLimit / `cell-types.LV25` (the levels are chosen by the type each names, not by its kind), and warning / solidStateReadsZero / `cell-types.GR13`: GR13 reads the kind of the type | `critical/valueLimit/cell-types.LV25 @R1.V1 c1`; `warning/solidStateReadsZero/cell-types.GR13 @R1.V1 c1` |''',
    ),
    RuleRow(
      'R4.29',
      'CELL-34',
      cell34,
      (t, r) {
        r.value('R8', 'C1', '0', cell: 2);
      },
      ['warning/solidStateReadsZero/cell-types.GR13 @R8.C1 c2'],
      line: r'''| R4.29 | CELL-34 | column C1 (part WP21, the millivolts in air of the worksheet) = 0 for cell 2, filled at R8; no reading in oxygen | warning / solidStateReadsZero / `cell-types.GR13`, about the value (`trial.R8`, `trial.C1`, cell 2) | `warning/solidStateReadsZero/cell-types.GR13 @R8.C1 c2` |''',
    ),
    RuleRow(
      'R4.30',
      'CELL-34',
      cell34,
      (t, r) {
        r.cells[3] = Run.cell(3, 3);
        r.value('R1', 'V1', '0', cell: 3, typeKey: 'cell-types.CT99');
      },
      [
        'warning/valueLimit/trial.V1#limits[0] @R1.V1 c3',
        'nj -/cellTypeUnknown @R1.V1 c3',
      ],
      line: r'''| R4.30 | CELL-34 | V1 = 0 about a cell 3 of the unit (default dates) whose frozen type key is `cell-types.CT99` | warning / valueLimit / `trial.V1#limits[0]`, and one entry not judged, `what` null, reason `cellTypeUnknown`: GR13 is never applied without the kind of the type | `warning/valueLimit/trial.V1#limits[0] @R1.V1 c3`; `nj -/cellTypeUnknown @R1.V1 c3` |''',
    ),
    RuleRow(
      'R4.31',
      'CELL-34',
      cell34,
      (t, r) {
        t.ruleValue('GR13', const Undecided('cell-types.Q77'));
        r.value('R1', 'V1', '0', cell: 2);
      },
      [
        'warning/valueLimit/trial.V1#limits[0] @R1.V1 c2',
        'info/solidStateReadsZero/cell-types.GR13 @R1.V1 c2',
        'nj cell-types.GR13/cell-types.Q77 raise @R1.V1 c2',
      ],
      line: r'''| R4.31 | CELL-34 | GR13 undecided (`cell-types.Q77`); V1 = 0 about cell 2 | warning / valueLimit / `trial.V1#limits[0]`; info / solidStateReadsZero / `cell-types.GR13`, and not judged `cell-types.GR13`, question `cell-types.Q77`, wouldRaise true (decisions D39 (6) and D37 (c)) | `warning/valueLimit/trial.V1#limits[0] @R1.V1 c2`; `info/solidStateReadsZero/cell-types.GR13 @R1.V1 c2`; `nj cell-types.GR13/cell-types.Q77 raise @R1.V1 c2` |''',
    ),
    RuleRow(
      'R4.32',
      'CELL-34',
      cell34,
      (t, r) {
        t.generalRules.remove('cell-types.GR13');
        r.value('R1', 'V1', '0', cell: 2);
      },
      [
        'warning/valueLimit/trial.V1#limits[0] @R1.V1 c2',
        'nj cell-types.GR13/generalRuleMissing @R1.V1 c2',
      ],
      line: r'''| R4.32 | CELL-34 | GR13 absent from the file; V1 = 0 about cell 2 | warning / valueLimit / `trial.V1#limits[0]`, and not judged `cell-types.GR13`, reason `generalRuleMissing` | `warning/valueLimit/trial.V1#limits[0] @R1.V1 c2`; `nj cell-types.GR13/generalRuleMissing @R1.V1 c2` |''',
    ),
    RuleRow(
      'R4.33',
      'CELL-34',
      cell34,
      (t, r) {
        for (final id in ['LV23', 'LV24', 'LV25']) {
          t.levels.remove('cell-types.$id');
        }
        r.value('R1', 'V1', '0');
      },
      ['warning/valueLimit/trial.V1#limits[0] @R1.V1', 'nj -/noCell @R1.V1'],
      line: r'''| R4.33 | CELL-34 | LV23, LV24 and LV25 removed (no level of the millivolts in air); V1 = 0 about no cell | warning / valueLimit / `trial.V1#limits[0]`, and not judged, `what` null, reason `noCell`: a reading of zero in air needs the kind of the type of its cell | `warning/valueLimit/trial.V1#limits[0] @R1.V1`; `nj -/noCell @R1.V1` |''',
    ),
  ]);
}

/// One test per row of a decision table.
void runTable(String title, List<RuleRow> rows) => group(title, () {
  for (final row in rows) {
    test(rowTitle(row), () => runRow(row));
  }
});
