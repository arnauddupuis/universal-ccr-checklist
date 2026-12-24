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

// R1 of docs/step-7/rules.md: a value against a bound. Every number is an
// invented fixture (test/rules/support/trial.dart); each row names its
// requirement beside the sentence of REQUIREMENTS.md it quotes.

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/core/numbers/exact_decimal.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/rules/judgement.dart';
import 'package:universal_ccr_checklist/rules/limits.dart';

import 'support/trial.dart';

const field04 =
    'L87: "**Out of range or failed item:** warn and record. The application '
    'does not block: ultimately the diver is responsible for diving its unit '
    'or not."';
const field39 =
    'L88: "a value outside a range printed by a checklist is a warning also '
    'for battery voltages, intermediate pressures and PO2."';
const field40 =
    'L88: "If the manufacturer\'s manual says that diving is "prohibited" '
    'outside the limit, it is a critical warning (red)."';
const cell09 =
    'L143: "A value outside the range printed by a checklist is a warning."';

void main() {
  runTable('R1, a value against a bound', [
    RuleRow(
      'R1.1',
      'CELL-09',
      cell09,
      (t, r) {
        r.value('R1', 'V1', '30.56', cell: 2);
      },
      [],
      line: r'''| R1.1 | CELL-09 | V1 = 30.56, cell 2 (CT22: no millivolt level) | none | none |''',
    ),
    RuleRow(
      'R1.2',
      'CELL-09',
      cell09,
      (t, r) {
        r.value('R1', 'V1', '30.55', cell: 2);
      },
      [],
      line: r'''| R1.2 | CELL-09 | V1 = 30.55, cell 2 | none: "below" is not raised by the number itself | none |''',
    ),
    RuleRow(
      'R1.3',
      'CELL-09',
      cell09,
      (t, r) {
        r.value('R1', 'V1', '30.550', cell: 2);
      },
      [],
      line: r'''| R1.3 | CELL-09 | V1 = 30.550 (scale 3), cell 2 | none | none |''',
    ),
    RuleRow(
      'R1.4',
      'CELL-09',
      cell09,
      (t, r) => r.value('R1', 'V1', '30.549', cell: 2),
      ['warning/valueLimit/trial.V1#limits[0] @R1.V1 c2'],
      check: (j, t, r) {
        final l = j.warnings.single.limit;
        expect(l.form, LimitForm.bound);
        expect(l.side, LimitSide.low);
        expect(l.number, n('30.55'));
        expect(l.numberRaises, isFalse);
        expect(l.unit, FormatUnit.millivolts);
      },
      line: r'''| R1.4 | CELL-09 | V1 = 30.549, cell 2 | warning / valueLimit / `trial.V1#limits[0]`, bound low 30.55 mV, numberRaises false | `warning/valueLimit/trial.V1#limits[0] @R1.V1 c2` |''',
    ),
    RuleRow(
      'R1.5',
      'CELL-09',
      cell09,
      (t, r) {
        r.value('R1', 'V1', '30.5', cell: 2);
      },
      ['warning/valueLimit/trial.V1#limits[0] @R1.V1 c2'],
      line: r'''| R1.5 | CELL-09 | V1 = 30.5, cell 2 | warning / valueLimit / `trial.V1#limits[0]` | `warning/valueLimit/trial.V1#limits[0] @R1.V1 c2` |''',
    ),
    RuleRow(
      'R1.6',
      'CELL-09',
      cell09,
      (t, r) {
        r.value('R1', 'V1', '52.60', cell: 2);
      },
      [],
      line: r'''| R1.6 | CELL-09 | V1 = 52.60, cell 2 | none | none |''',
    ),
    RuleRow(
      'R1.7',
      'CELL-09',
      cell09,
      (t, r) => r.value('R1', 'V1', '52.61', cell: 2),
      ['warning/valueLimit/trial.V1#limits[1] @R1.V1 c2'],
      check: (j, t, r) {
        expect(j.warnings.single.limit.side, LimitSide.high);
        expect(j.warnings.single.limit.number, n('52.6'));
      },
      line: r'''| R1.7 | CELL-09 | V1 = 52.61, cell 2 | warning / valueLimit / `trial.V1#limits[1]`, bound high 52.6 mV | `warning/valueLimit/trial.V1#limits[1] @R1.V1 c2` |''',
    ),
    RuleRow(
      'R1.8',
      'CELL-09',
      cell09,
      (t, r) {
        r.value('R1', 'V1', null, cell: 2);
      },
      [],
      line: r'''| R1.8 | CELL-09 | V1 empty (no number), cell 2 | none | none |''',
    ),
    RuleRow(
      'R1.9',
      'CELL-09',
      cell09,
      (t, r) {
        t.v1Limits = [
          bound(
            WarningLevel.warning,
            LimitSide.low,
            true,
            '30.55',
            FormatUnit.millivolts,
          ),
          t.v1Limits[1],
        ];
        r.value('R1', 'V1', '30.55', cell: 2);
      },
      ['warning/valueLimit/trial.V1#limits[0] @R1.V1 c2'],
      check: (j, t, r) => expect(j.warnings.single.limit.numberRaises, isTrue),
      line: r'''| R1.9 | CELL-09 | limit `[0]` made "at or below 30.55"; V1 = 30.55, cell 2 | warning / valueLimit / `trial.V1#limits[0]`, numberRaises true | `warning/valueLimit/trial.V1#limits[0] @R1.V1 c2` |''',
    ),
    RuleRow(
      'R1.10',
      'FIELD-39',
      field39,
      (t, r) => r.value('R3', 'V3', '6.34', battery: true),
      ['warning/valueLimit/trial.V3#limits[0] @R3.V3 B1'],
      check: (j, t, r) =>
          expect(j.warnings.single.limit.source, SourceKind.printed),
      line: r'''| R1.10 | FIELD-39 | V3 (battery) = 6.34 | warning / valueLimit / `trial.V3#limits[0]`, source `printed`, about battery `trial.B1` | `warning/valueLimit/trial.V3#limits[0] @R3.V3 B1` |''',
    ),
    RuleRow(
      'R1.11',
      'FIELD-39',
      field39,
      (t, r) {
        r.value('R3', 'V3', '6.35', battery: true);
      },
      [],
      line: r'''| R1.11 | FIELD-39 | V3 = 6.35 | none | none |''',
    ),
    RuleRow(
      'R1.12',
      'FIELD-40',
      field40,
      (t, r) {
        t.v3Limits = [
          bound(
            WarningLevel.critical,
            LimitSide.low,
            false,
            '6.35',
            FormatUnit.volts,
          ),
        ];
        r.value('R3', 'V3', '6.34', battery: true);
      },
      ['critical/valueLimit/trial.V3#limits[0] @R3.V3 B1'],
      line: r'''| R1.12 | FIELD-40 | V3's limit made critical; V3 = 6.34 | critical / valueLimit / `trial.V3#limits[0]` | `critical/valueLimit/trial.V3#limits[0] @R3.V3 B1` |''',
    ),
    RuleRow(
      'R1.13',
      'FIELD-04',
      field04,
      (t, r) => r.value('R3', 'V3', '6.34', battery: true),
      ['warning/valueLimit/trial.V3#limits[0] @R3.V3 B1'],
      check: (j, t, r) {
        final w = j.warnings.single;
        expect(w.level, WarningLevel.warning);
        expect(w.cause, WarningCause.valueLimit);
        expect(w.cause.wire, 'valueLimit');
        expect(
          w.place,
          RunPlace(
            answerId: r.values.single.answerId,
            valueId: r.values.single.valueId,
            stepKey: 'trial.R3',
            valueKey: 'trial.V3',
            batteryName: 'trial.B1',
          ),
        );
        expect(
          w.limit,
          AppliedLimitSpec(
            key: 'trial.V3#limits[0]',
            form: LimitForm.bound,
            side: LimitSide.low,
            number: n('6.35'),
            numberRaises: false,
            unit: FormatUnit.volts,
            source: SourceKind.printed,
          ),
        );
        expect(w.limit.number!.unscaled, BigInt.from(635));
        expect(w.limit.number!.scale, 2);
        expect(w.limit.editedByUser, isFalse);
        expect(w.limit.distance, isNull);
      },
      line: r'''| R1.13 | FIELD-04 | V3 = 6.34; every field of the warning | level warning, cause `valueLimit`, about the answer and the value of V3 and battery `trial.B1`, no cell; limit key `trial.V3#limits[0]`, form `bound`, side low, number 6.35 (unscaled 635, scale 2), numberRaises false, no distance, unit `V`, source `printed`, editedByUser false. (That the adapter turns it into a `NewWarning` that `recordWarning` accepts is a test of the adapter, 2.1.) | `warning/valueLimit/trial.V3#limits[0] @R3.V3 B1` |''',
    ),
    RuleRow(
      'R1.14',
      'FIELD-04',
      field04,
      (t, r) {
        r.value('R1', 'V1', '-1.5', cell: 2);
      },
      ['warning/valueLimit/trial.V1#limits[0] @R1.V1 c2'],
      line: r'''| R1.14 | FIELD-04 | V1 = -1.5 (a sign), cell 2 | warning / valueLimit / `trial.V1#limits[0]` | `warning/valueLimit/trial.V1#limits[0] @R1.V1 c2` |''',
    ),
    RuleRow(
      'R1.15',
      'CELL-09',
      cell09,
      (t, r) {
        t.v1Limits = [
          t.v1Limits.first,
          bound(
            WarningLevel.warning,
            LimitSide.high,
            true,
            '52.6',
            FormatUnit.millivolts,
          ),
        ];
        r.value('R1', 'V1', '52.6', cell: 2);
      },
      ['warning/valueLimit/trial.V1#limits[1] @R1.V1 c2'],
      line: r'''| R1.15 | CELL-09 | V1's limit `[1]` made "at or above 52.6"; V1 = 52.6, cell 2 | warning / valueLimit / `trial.V1#limits[1]`, numberRaises true (a high bound raised by its number) | `warning/valueLimit/trial.V1#limits[1] @R1.V1 c2` |''',
    ),
    RuleRow(
      'R1.16',
      'FIELD-04',
      field04,
      (t, r) {
        t.v3Limits = [
          bound(
            WarningLevel.warning,
            LimitSide.low,
            false,
            '6.35',
            FormatUnit.volts,
            sources: [...src(SourceKind.printed), ...src(SourceKind.user)],
          ),
        ];
        r.value('R3', 'V3', '6.34', battery: true);
      },
      ['warning/valueLimit/trial.V3#limits[0] @R3.V3 B1'],
      check: (j, t, r) {
        expect(j.warnings.single.limit.source, SourceKind.user);
        expect(j.warnings.single.limit.editedByUser, isTrue);
      },
      line: r'''| R1.16 | FIELD-04 | V3's limit with two sources, `printed` and `user`; V3 = 6.34 | warning / valueLimit / `trial.V3#limits[0]`, source `user` (first in the order of 2.4.5), editedByUser true | `warning/valueLimit/trial.V3#limits[0] @R3.V3 B1` |''',
    ),
  ]);

  group('the comparisons of a bound', () {
    test('are exact whatever the scales, and never rounded', () {
      expect(
        boundRaises(n('30.549'), LimitSide.low, n('30.55'), false),
        isTrue,
      );
      expect(
        boundRaises(n('30.5500'), LimitSide.low, n('30.55'), false),
        isFalse,
      );
      expect(boundRaises(n('30.55'), LimitSide.low, n('30.55'), true), isTrue);
      expect(
        boundRaises(n('52.601'), LimitSide.high, n('52.6'), false),
        isTrue,
      );
      expect(
        boundRaises(ExactDecimal.zero, LimitSide.high, n('0.0'), false),
        isFalse,
      );
    });
  });
}

/// One test per row of a decision table.
void runTable(String title, List<RuleRow> rows) => group(title, () {
  for (final row in rows) {
    test(rowTitle(row), () => runRow(row));
  }
});
