// R4 of docs/step-7/rules.md: which levels apply to a cell, and the solid
// state sensor. Every number is an invented fixture
// (test/rules/support/trial.dart).

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/format/format_values.dart';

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

void main() {
  runTable('R4, which levels apply to a cell', [
    RuleRow('R4.1', 'CELL-07a', cell07a, (t, r) {
      r.value('R1', 'V1', '37.69', cell: 1);
    }, ['warning/valueLimit/cell-types.LV24 @R1.V1 c1']),
    RuleRow('R4.2', 'CELL-30', cell30, (t, r) {
      r.value('R1', 'V1', '37.69', cell: 2);
    }, []),
    RuleRow('R4.3', 'CELL-31', cell31, (t, r) {
      r.value('R1', 'V1', '30.0', cell: 2);
    }, ['warning/valueLimit/trial.V1#limits[0] @R1.V1 c2']),
    RuleRow('R4.4', 'CELL-07a', cell07a, (t, r) {
      r.value('R2', 'V2', '52.25', cell: 1);
    }, ['warning/valueLimit/cell-types.LV26 @R2.V2 c1']),
    RuleRow('R4.5', 'CELL-30', cell30, (t, r) {
      r.value('R2', 'V2', '52.25', cell: 2);
    }, []),
    RuleRow('R4.6', 'CELL-07a', cell07a, (t, r) {
      t.levelType('LV24', const Known(null));
      r.value('R1', 'V1', '37.69', cell: 2);
    }, ['warning/valueLimit/cell-types.LV24 @R1.V1 c2']),
    RuleRow('R4.7', 'CELL-07a', cell07a, (t, r) {
      t.kinds['cell-types.CT21'] = CellKind.solidState;
      r.value('R1', 'V1', '37.69', cell: 1);
    }, ['warning/valueLimit/cell-types.LV24 @R1.V1 c1']),
    RuleRow('R4.8', 'CELL-07c', cell07c, (t, r) {
      t.levelType('LV24', const Undecided('cell-types.Q24'));
      r.value('R1', 'V1', '37.69', cell: 2);
    }, ['nj cell-types.LV24/cell-types.Q24 @R1.V1 c2']),
    RuleRow('R4.9', 'CELL-07c', cell07c, (t, r) {
      t.levelType('LV24', const Undecided('cell-types.Q24'));
      r.value('R1', 'V1', '45', cell: 2);
    }, ['nj cell-types.LV24/cell-types.Q24 @R1.V1 c2']),
    RuleRow('R4.10', 'CELL-07a', cell07a, (t, r) {
      r.value('R1', 'V1', '37.69');
    }, ['nj -/noCell @R1.V1']),
    RuleRow('R4.11', 'CELL-07a', cell07a, (t, r) {
      r.cells[3] = Run.cell(3, 3);
      r.value('R1', 'V1', '37.69', cell: 3, typeKey: 'cell-types.CT99');
    }, ['nj -/cellTypeUnknown @R1.V1 c3']),
    RuleRow('R4.12', 'CELL-07c', cell07c, (t, r) {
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
    }, []),
    RuleRow('R4.13', 'CELL-07a', cell07a, (t, r) {
      r.value('R8', 'C1', '37.69', cell: 1);
    }, ['warning/valueLimit/cell-types.LV24 @R8.C1 c1']),
    RuleRow('R4.14', 'CELL-28', cell28, (t, r) {
      r.value('R8', 'C1', '20.66', cell: 2);
      r.value('R9', 'C3', '34.34', cell: 2);
    }, ['critical/computedLimit/cell-types.WP24#limits[0] @R9.C3 c2']),
    RuleRow('R4.15', 'CELL-32', cell32, (t, r) {
      r.dates(2, installed: '2021-06-15');
      r.value('R1', 'V1', '45', cell: 2);
    }, ['critical/cellAge/cell-types.LV27 @R1.V1 c2']),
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
    ),
  ]);
}

/// One test per row of a decision table.
void runTable(String title, List<RuleRow> rows) => group(title, () {
  for (final row in rows) {
    test(rowTitle(row), () => runRow(row));
  }
});
