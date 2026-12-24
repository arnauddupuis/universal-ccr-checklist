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

// R14 of docs/step-7/rules.md: the limits of a column of a worksheet that
// has a definition (decision D47). Every number is an invented fixture
// (test/rules/support/trial.dart and below): column C1 of W1 shows the part
// WP21, the millivolts in air, and carries its own limits, warning above
// 56.7 mV and below 39.5 mV, from an invented manual. The numbers that the
// sentences quote are REQUIREMENTS.md's; they are never asserted here.

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/format/format_values.dart';
import 'package:universal_ccr_checklist/rules/judgement.dart';

import 'support/trial.dart';

const cell31 =
    'L151: "a millivolt range printed by the model\'s checklist or manual '
    'does"';
const cell08 =
    'L143: "When a checklist gives its own range for a value and the cell '
    'type has its own levels, the most conservative of the two applies."';
const field04 =
    'L87: "**Out of range or failed item:** warn and record. The application '
    'does not block: ultimately the diver is responsible for diving its unit '
    'or not."';

const _warning = WarningLevel.warning;
const _mV = FormatUnit.millivolts;

/// The invented limits of column C1: `[0]` warning when above 56.7 mV,
/// whose edge is [raises]; `[1]` warning when below 39.5 mV. Both from an
/// invented manual.
List<Limit> c1Limits({Decided<bool> raises = const Known(false)}) => [
  BoundLimit(
    level: const Known(_warning),
    side: const Known(LimitSide.high),
    numberRaises: raises,
    number: Known(n('56.7')),
    unit: const Known(_mV),
    sources: src(SourceKind.manual),
  ),
  bound(
    _warning,
    LimitSide.low,
    false,
    '39.5',
    _mV,
    sources: src(SourceKind.manual),
  ),
];

/// Column C1 with its invented limits, and a reading of it at R8.
void air(
  Trial t,
  Run r,
  String reading,
  int cell, {
  Decided<bool> raises = const Known(false),
}) {
  t.w1ColumnLimits['trial.C1'] = c1Limits(raises: raises);
  r.value('R8', 'C1', reading, cell: cell);
}

void main() {
  runTable('R14, the limits of a column of a worksheet with a definition', [
    RuleRow(
      'R14.1',
      'CELL-31',
      cell31,
      (t, r) => air(t, r, '56.71', 2),
      ['warning/valueLimit/trial.C1#limits[0] @R8.C1 c2'],
      check: (j, t, r) {
        final w = j.warnings.single;
        expect(
          w.limit,
          AppliedLimitSpec(
            key: 'trial.C1#limits[0]',
            form: LimitForm.bound,
            side: LimitSide.high,
            number: n('56.7'),
            numberRaises: false,
            unit: _mV,
            source: SourceKind.manual,
          ),
        );
        expect(w.place.valueKey, 'trial.C1');
        expect(w.place.stepKey, 'trial.R8');
      },
      line: r'''| R14.1 | CELL-31 | C1 = 56.71, cell 2 (CT22) | warning / valueLimit / `trial.C1#limits[0]`, bound high 56.7 mV, numberRaises false, source `manual`, about C1 of R8: the key names the model file, not the part of the cell types file | `warning/valueLimit/trial.C1#limits[0] @R8.C1 c2` |''',
    ),
    RuleRow(
      'R14.2',
      'CELL-31',
      cell31,
      (t, r) => air(t, r, '56.7', 2),
      [],
      line: r'''| R14.2 | CELL-31 | C1 = 56.7, cell 2 | none: "above" is not raised by the number itself | none |''',
    ),
    RuleRow(
      'R14.3',
      'CELL-31',
      cell31,
      (t, r) => air(t, r, '39.49', 2),
      ['warning/valueLimit/trial.C1#limits[1] @R8.C1 c2'],
      line: r'''| R14.3 | CELL-31 | C1 = 39.49, cell 2 | warning / valueLimit / `trial.C1#limits[1]`: no millivolt level names CT22, the range of the column judges it | `warning/valueLimit/trial.C1#limits[1] @R8.C1 c2` |''',
    ),
    RuleRow(
      'R14.4',
      'CELL-31',
      cell31,
      (t, r) => air(t, r, '45', 2),
      [],
      line: r'''| R14.4 | CELL-31 | C1 = 45, cell 2 | none | none |''',
    ),
    RuleRow(
      'R14.5',
      'FIELD-04',
      field04,
      (t, r) => air(t, r, '56.71', 1),
      ['warning/valueLimit/trial.C1#limits[0] @R8.C1 c1'],
      line: r'''| R14.5 | FIELD-04 | C1 = 56.71, cell 1 (CT21) | warning / valueLimit / `trial.C1#limits[0]`: no level of CT21 has a high side | `warning/valueLimit/trial.C1#limits[0] @R8.C1 c1` |''',
    ),
    RuleRow(
      'R14.6',
      'CELL-08',
      cell08,
      (t, r) => air(t, r, '40.0', 1),
      ['info/valueLimit/cell-types.LV23 @R8.C1 c1'],
      line: r'''| R14.6 | CELL-08 | C1 = 40.0, cell 1 | info / valueLimit / `cell-types.LV23`: inside the range of the column, the level of the cell type still applies | `info/valueLimit/cell-types.LV23 @R8.C1 c1` |''',
    ),
    RuleRow(
      'R14.7',
      'CELL-08',
      cell08,
      (t, r) => air(t, r, '39.0', 1),
      ['warning/valueLimit/trial.C1#limits[1] @R8.C1 c1'],
      line: r'''| R14.7 | CELL-08 | C1 = 39.0, cell 1 | warning / valueLimit / `trial.C1#limits[1]`: below the range of the column (warning) and below LV23 (info); one warning, at the highest level | `warning/valueLimit/trial.C1#limits[1] @R8.C1 c1` |''',
    ),
    RuleRow(
      'R14.8',
      'CELL-08',
      cell08,
      (t, r) => air(t, r, '37.0', 1),
      ['warning/valueLimit/trial.C1#limits[1] @R8.C1 c1'],
      line: r'''| R14.8 | CELL-08 | C1 = 37.0, cell 1 | warning / valueLimit / `trial.C1#limits[1]`: the column and LV24 both raise a warning, and the limit of the column comes first, as the checklist's limits of a value do (R3.11) | `warning/valueLimit/trial.C1#limits[1] @R8.C1 c1` |''',
    ),
    RuleRow(
      'R14.9',
      'CELL-08',
      cell08,
      (t, r) => air(t, r, '33.0', 1),
      ['critical/valueLimit/cell-types.LV25 @R8.C1 c1'],
      line: r'''| R14.9 | CELL-08 | C1 = 33.0, cell 1 | critical / valueLimit / `cell-types.LV25`; one warning, not three | `critical/valueLimit/cell-types.LV25 @R8.C1 c1` |''',
    ),
    RuleRow(
      'R14.10',
      'FIELD-04',
      field04,
      (t, r) => air(t, r, '56.7', 2, raises: const Undecided('trial.Q41')),
      ['nj trial.C1#limits[0]/trial.Q41 @R8.C1 c2'],
      line: r'''| R14.10 | FIELD-04 | limit `[0]` of C1 with `numberRaises` undecided (`trial.Q41`), the side decided; C1 = 56.7, cell 2 | not judged `trial.C1#limits[0]`, question `trial.Q41`, wouldRaise false: exactly on the number, one answer raises it and the other does not (decision D37 (d)) | `nj trial.C1#limits[0]/trial.Q41 @R8.C1 c2` |''',
    ),
    RuleRow(
      'R14.11',
      'FIELD-04',
      field04,
      (t, r) => air(t, r, '56.71', 2, raises: const Undecided('trial.Q41')),
      ['warning/valueLimit/trial.C1#limits[0] @R8.C1 c2'],
      check: (j, t, r) => expect(j.warnings.single.limit.numberRaises, isNull),
      line: r'''| R14.11 | FIELD-04 | the same; C1 = 56.71, cell 2 | warning / valueLimit / `trial.C1#limits[0]`, numberRaises null: strictly beyond the number, every answer raises it (decision D36 (1)) | `warning/valueLimit/trial.C1#limits[0] @R8.C1 c2` |''',
    ),
    RuleRow(
      'R14.12',
      'FIELD-04',
      field04,
      (t, r) => air(t, r, '56.69', 2, raises: const Undecided('trial.Q41')),
      [],
      line: r'''| R14.12 | FIELD-04 | the same; C1 = 56.69, cell 2 | none: below the number, no answer raises it | none |''',
    ),
    RuleRow(
      'R14.13',
      'FIELD-04',
      field04,
      (t, r) {
        t.changePart('WP21', _withCriticalAbove);
        air(t, r, '60.2', 2);
      },
      ['critical/valueLimit/cell-types.WP21#limits[0] @R8.C1 c2'],
      line: r'''| R14.13 | FIELD-04 | WP21 given a limit `[0]` critical when above 60.1 mV; C1 = 60.2, cell 2 | critical / valueLimit / `cell-types.WP21#limits[0]`: the limit of the part and the limit of the column both judge the reading; one warning, at the highest level, naming its own limit | `critical/valueLimit/cell-types.WP21#limits[0] @R8.C1 c2` |''',
    ),
    RuleRow(
      'R14.14',
      'FIELD-04',
      field04,
      (t, r) {
        t.changePart('WP21', _withCriticalAbove);
        air(t, r, '58.0', 2);
      },
      ['warning/valueLimit/trial.C1#limits[0] @R8.C1 c2'],
      line: r'''| R14.14 | FIELD-04 | the same; C1 = 58.0, cell 2 | warning / valueLimit / `trial.C1#limits[0]`: only the limit of the column raises it | `warning/valueLimit/trial.C1#limits[0] @R8.C1 c2` |''',
    ),
    RuleRow(
      'R14.15',
      'FIELD-04',
      field04,
      (t, r) {
        t.w1ColumnLimits['trial.C1'] = c1Limits();
        t.w1ColumnLimits['trial.C3'] = [
          bound(_warning, LimitSide.high, false, '61.3', _mV),
        ];
        r.value('R9', 'C3', '61.4', cell: 1);
      },
      ['warning/valueLimit/trial.C3#limits[0] @R9.C3 c1'],
      check: (j, t, r) => expect(j.warnings.single.limit.number, n('61.3')),
      line: r'''| R14.15 | FIELD-04 | column C3 (WP23, the reading in oxygen) given a limit `[0]` warning when above 61.3 mV, and C1 its limits; C3 = 61.4, cell 1 | warning / valueLimit / `trial.C3#limits[0]`, number 61.3: each column is judged by its own limits only, never by those of C1 | `warning/valueLimit/trial.C3#limits[0] @R9.C3 c1` |''',
    ),
    RuleRow(
      'R14.16',
      'FIELD-04',
      field04,
      (t, r) {
        air(t, r, '56.71', 2);
        t.w1ColumnLimits['trial.C1'] = [
          bound(_warning, LimitSide.high, false, '56.7', FormatUnit.percent),
        ];
      },
      ['nj trial.C1#limits[0]/unitsDiffer @R8.C1 c2'],
      line: r'''| R14.16 | FIELD-04 | the limit `[0]` of C1 in %, not in the unit of WP21 (a file that the decoder refuses, `columnLimitUnitAcross`); C1 = 56.71, cell 2 | not judged `trial.C1#limits[0]`, reason `unitsDiffer`: a limit never judges a number in another unit | `nj trial.C1#limits[0]/unitsDiffer @R8.C1 c2` |''',
    ),
    RuleRow(
      'R14.17',
      'FIELD-04',
      field04,
      (t, r) {
        t.changePart(
          'WP21',
          (b) => PartBody(
            filled: const Undecided('cell-types.Q37'),
            holds: b.holds,
          ),
        );
        air(t, r, '56.71', 2);
      },
      ['nj -/cell-types.Q37 @R8.C1 c2'],
      line: r'''| R14.17 | FIELD-04 | WP21's `filled` made undecided (`cell-types.Q37`; a file that the decoder refuses, `columnLimitNotDiverAcross`); C1 = 56.71, cell 2 | not judged, `what` null, question `cell-types.Q37`, about C1 of R8 (R8, rule 11): the limits of the column are not judged either, with no default | `nj -/cell-types.Q37 @R8.C1 c2` |''',
    ),
    RuleRow(
      'R14.18',
      'FIELD-04',
      field04,
      (t, r) {
        t.changePart('WP21', _withWarningAbove);
        air(t, r, '58.0', 2);
      },
      ['warning/valueLimit/trial.C1#limits[0] @R8.C1 c2'],
      check: (j, t, r) => expect(j.warnings.single.limit.number, n('56.7')),
      line: r'''| R14.18 | FIELD-04 | WP21 given a limit `[0]` warning when above 57.9 mV; C1 = 58.0, cell 2 | warning / valueLimit / `trial.C1#limits[0]`, number 56.7: the limit of the column and the limit of the part raise the same level on the same reading, and the column's is recorded (rule 2) | `warning/valueLimit/trial.C1#limits[0] @R8.C1 c2` |''',
    ),
    RuleRow(
      'R14.19',
      'FIELD-04',
      field04,
      (t, r) {
        t.w1ColumnLimits['trial.C1'] = c1Limits();
        r.value('R8', 'C1', '56.71', cell: 2, typeKey: 'cell-types.CT99');
      },
      [
        'warning/valueLimit/trial.C1#limits[0] @R8.C1 c2',
        'nj -/cellTypeUnknown @R8.C1 c2',
      ],
      line: r'''| R14.19 | FIELD-04 | C1 = 56.71, cell 2, whose value froze the type `cell-types.CT99`, which the file does not hold | warning / valueLimit / `trial.C1#limits[0]`, and not judged, `what` null, reason `cellTypeUnknown`: the range of the column is the only millivolt check that applies, and the levels of the type are not judged | `warning/valueLimit/trial.C1#limits[0] @R8.C1 c2`; `nj -/cellTypeUnknown @R8.C1 c2` |''',
    ),
    RuleRow(
      'R14.20',
      'FIELD-04',
      field04,
      (t, r) {
        t.w1ColumnLimits['trial.C1'] = c1Limits();
        r.typeOfCell.remove(2);
        r.value('R8', 'C1', '39.49', cell: 2);
      },
      [
        'warning/valueLimit/trial.C1#limits[1] @R8.C1 c2',
        'nj -/cellTypeUnknown @R8.C1 c2',
      ],
      line: r'''| R14.20 | FIELD-04 | C1 = 39.49, cell 2, whose value froze no type | warning / valueLimit / `trial.C1#limits[1]`, and not judged, `what` null, reason `cellTypeUnknown` | `warning/valueLimit/trial.C1#limits[1] @R8.C1 c2`; `nj -/cellTypeUnknown @R8.C1 c2` |''',
    ),
    RuleRow(
      'R14.21',
      'CELL-31',
      cell31,
      (t, r) {
        air(t, r, '39.5', 2);
      },
      [],
      line: r'''| R14.21 | CELL-31 | C1 = 39.5, cell 2 | none: "below" is not raised by the number itself | none |''',
    ),
    RuleRow(
      'R14.22',
      'FIELD-04',
      field04,
      (t, r) {
        air(t, r, '56.7', 1);
      },
      [],
      line: r'''| R14.22 | FIELD-04 | C1 = 56.7, cell 1 | none: "above" is not raised by the number itself, and no level of CT21 is raised | none |''',
    ),
    RuleRow(
      'R14.23',
      'CELL-08',
      cell08,
      (t, r) {
        air(t, r, '39.5', 1);
      },
      ['info/valueLimit/cell-types.LV23 @R8.C1 c1'],
      line: r'''| R14.23 | CELL-08 | C1 = 39.5, cell 1 | info / valueLimit / `cell-types.LV23`: the column is not raised by its number, the level of the cell type is | `info/valueLimit/cell-types.LV23 @R8.C1 c1` |''',
    ),
    RuleRow(
      'R14.24',
      'FIELD-04',
      field04,
      (t, r) {
        // Two limits, so that the index in the key of each is held
        // (review-small-round.md, "Should be corrected" 2, fault A9).
        t.w1ColumnLimits['trial.C2'] = c1Limits();
        r.value('R8', 'C1', '20.66', cell: 2);
      },
      [
        'nj trial.C2#limits[0]/partNotFilledByDiver @R8.C1 c2',
        'nj trial.C2#limits[1]/partNotFilledByDiver @R8.C1 c2',
      ],
      line: r'''| R14.24 | FIELD-04 | column C2 (WP22, filled by the application) given the two limits `[0]` and `[1]` of C1 (a file that the decoder refuses, `columnLimitNotDiverAcross`); C1 = 20.66, cell 2 | not judged `trial.C2#limits[0]` and not judged `trial.C2#limits[1]`, each reason `partNotFilledByDiver`, about C1 of R8 (rule 5): no limit is judged, nor dropped in silence, and each is named by its own index | `nj trial.C2#limits[0]/partNotFilledByDiver @R8.C1 c2`; `nj trial.C2#limits[1]/partNotFilledByDiver @R8.C1 c2` |''',
    ),
  ]);
}

/// WP21 with an invented limit `[0]` critical when above 60.1 mV.
PartBody _withCriticalAbove(PartBody b) => PartBody(
  filled: b.filled,
  holds: b.holds,
  limits: [bound(WarningLevel.critical, LimitSide.high, false, '60.1', _mV)],
);

/// WP21 with an invented limit `[0]` warning when above 57.9 mV.
PartBody _withWarningAbove(PartBody b) => PartBody(
  filled: b.filled,
  holds: b.holds,
  limits: [bound(_warning, LimitSide.high, false, '57.9', _mV)],
);

/// One test per row of a decision table.
void runTable(String title, List<RuleRow> rows) => group(title, () {
  for (final row in rows) {
    test(rowTitle(row), () => runRow(row));
  }
});
