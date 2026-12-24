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

// Section 4 of docs/step-7/rules.md: the requirements of M3 that no row of
// a decision table names, each proven here as far as lib/rules can prove
// it. Every number is an invented fixture (test/rules/support/trial.dart).

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/core/numbers/exact_decimal.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/format/format_values.dart';
import 'package:universal_ccr_checklist/rules/computed.dart';
import 'package:universal_ccr_checklist/rules/judge_run.dart';

import 'support/trial.dart';

const plat12 =
    'L37: "PO2 is always in bar, even for people using imperial units."';
const lin09 =
    'L123: "The cells are entered in the order of the dive computer."';
const lin14 =
    'L127: "the application does not ask for the oxygen purity and does not '
    'adjust, the diver needs to know that."';

void main() {
  test('PLAT-12 $plat12 A PO2 in bar is judged against a bound in bar, '
      'with no setting of units anywhere, and never converted', () {
    expectQuoted(plat12);
    ChecklistRow po2(FormatUnit limitUnit) => Trial.row(
      'R12',
      values: [
        Trial.value(
          'V11',
          ValueType.number,
          const Known(FormatUnit.bar),
          limits: [
            bound(
              WarningLevel.warning,
              LimitSide.high,
              false,
              '1.43',
              limitUnit,
            ),
          ],
        ),
      ],
    );
    final t = Trial()..extraRows = [po2(FormatUnit.bar)];
    final r = Run()..value('R12', 'V11', '1.44');
    expect(summarise(judgeRun(r.input(t))), [
      'warning/valueLimit/trial.V11#limits[0] @R12.V11',
    ]);
    t.extraRows = [po2(FormatUnit.millivolts)];
    expect(summarise(judgeRun(r.input(t))), [
      'nj trial.V11#limits[0]/unitsDiffer @R12.V11',
    ]);
    // The input of the rules has no field for a measurement system.
    final input = File('lib/rules/run_input.dart').readAsStringSync();
    expect(
      input,
      isNot(matches(RegExp('imperial|metric', caseSensitive: false))),
    );
  });

  test('LIN-09 $lin09 The readings are paired by cell, never by position or '
      'by the order they were typed, and the output follows the positions', () {
    expectQuoted(lin09);
    final t = Trial();
    final r = Run();
    // Cell 2 sits at position 1 and cell 1 at position 2; the readings are
    // typed in the reverse order of the positions.
    r.cells = {1: Run.cell(1, 2), 2: Run.cell(2, 1)};
    r.typeOfCell = {1: 'cell-types.CT22', 2: 'cell-types.CT22'};
    r.value('R9', 'C3', '34.34', cell: 1);
    r.value('R9', 'C3', '34.45', cell: 2);
    r.value('R8', 'C1', '20.72', cell: 2);
    r.value('R8', 'C1', '20.66', cell: 1);
    r.value('R1', 'V1', '30.0', cell: 1);
    r.value('R1', 'V1', '30.1', cell: 2);
    expect(summarise(judgeRun(r.input(t))), [
      'warning/valueLimit/trial.V1#limits[0] @R1.V1 c2',
      'warning/valueLimit/trial.V1#limits[0] @R1.V1 c1',
      'critical/computedLimit/cell-types.WP24#limits[0] @R9.C3 c1',
    ]);
  });

  test('LIN-14 $lin14 The linearity uses only the two readings and the '
      'numbers of the file, exactly', () {
    expectQuoted(lin14);
    final t = Trial();
    // The invented formula: oxygen / (air / 0.37), shown at 3 decimals,
    // cut, computed here with integers only.
    BigInt cut(String air, String oxygen) {
      final a = ExactDecimal.parse(air);
      final o = ExactDecimal.parse(oxygen);
      // o * 37 / 100 / a * 100 * 1000 = o * 37 * 1000 / a.
      return (o.unscaled * BigInt.from(37000) * BigInt.from(10).pow(a.scale)) ~/
          (a.unscaled * BigInt.from(10).pow(o.scale));
    }

    for (final (air, oxygen) in [
      ('20.66', '34.34'),
      ('9.87', '45.6'),
      ('13', '61'),
      ('20.72', '34.44'),
    ]) {
      final r = Run()
        ..value('R8', 'C1', air, cell: 2)
        ..value('R9', 'C3', oxygen, cell: 2);
      final expected = ExactDecimal.fromBigInt(cut(air, oxygen), 3);
      final computed = computePart('cell-types.WP24', t.parts, {
        'cell-types.WP21': r.values[0],
        'cell-types.WP23': r.values[1],
      });
      final shown = shownForLimits(
        computed as Computed,
        t.parts['cell-types.WP24']!,
      );
      expect((shown as ShownNumber).value, expected, reason: '$air $oxygen');
      expect(shown.value.toString(), expected.toString());
      final judged = judgeRun(r.input(t));
      final raised = expected < ExactDecimal.parse('61.5');
      expect(judged.warnings.length, raised ? 1 : 0, reason: '$air $oxygen');
    }
    // The input of the rules has no oxygen purity.
    final input = File('lib/rules/run_input.dart').readAsStringSync();
    expect(input, isNot(contains('purity')));
  });
}
