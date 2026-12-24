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

// R2 of docs/step-7/rules.md: a value against a tolerance. Every number is
// an invented fixture (test/rules/support/trial.dart).

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/format/format_values.dart';
import 'package:universal_ccr_checklist/rules/judgement.dart';
import 'package:universal_ccr_checklist/rules/limits.dart';

import 'support/trial.dart';

const field39 =
    'L88: "a value outside a range printed by a checklist is a warning also '
    'for battery voltages, intermediate pressures and PO2."';
const field40 =
    'L88: "If the manufacturer\'s manual says that diving is "prohibited" '
    'outside the limit, it is a critical warning (red)."';

void main() {
  runTable('R2, a value against a tolerance', [
    RuleRow(
      'R2.1',
      'FIELD-40',
      field40,
      (t, r) {
        r.value('R4', 'V4', '8.6');
      },
      [],
      line: r'''| R2.1 | FIELD-40 | V4 = 8.6 | none: exactly 0.45 from 8.15, and `distanceRaises` false | none |''',
    ),
    RuleRow(
      'R2.2',
      'FIELD-40',
      field40,
      (t, r) => r.value('R4', 'V4', '8.61'),
      ['critical/valueLimit/trial.V4#limits[0] @R4.V4'],
      check: (j, t, r) {
        final l = j.warnings.single.limit;
        expect(l.form, LimitForm.tolerance);
        expect(l.number, n('8.15'));
        expect(l.distance, n('0.45'));
        expect(l.distanceRaises, isFalse);
        expect(l.side, isNull);
        expect(l.numberRaises, isNull);
        expect(l.unit, FormatUnit.bar);
        expect(l.source, SourceKind.manual);
      },
      line: r'''| R2.2 | FIELD-40 | V4 = 8.61 | critical / valueLimit / `trial.V4#limits[0]`, tolerance centre 8.15, distance 0.45, distanceRaises false, unit bar, source `manual` | `critical/valueLimit/trial.V4#limits[0] @R4.V4` |''',
    ),
    RuleRow(
      'R2.3',
      'FIELD-40',
      field40,
      (t, r) {
        r.value('R4', 'V4', '7.7');
      },
      [],
      line: r'''| R2.3 | FIELD-40 | V4 = 7.7 | none | none |''',
    ),
    RuleRow(
      'R2.4',
      'FIELD-40',
      field40,
      (t, r) {
        r.value('R4', 'V4', '7.69');
      },
      ['critical/valueLimit/trial.V4#limits[0] @R4.V4'],
      line: r'''| R2.4 | FIELD-40 | V4 = 7.69 | critical / valueLimit / `trial.V4#limits[0]` | `critical/valueLimit/trial.V4#limits[0] @R4.V4` |''',
    ),
    RuleRow(
      'R2.5',
      'FIELD-39',
      field39,
      (t, r) {
        r.value('R4', 'V4', '8.15');
      },
      [],
      line: r'''| R2.5 | FIELD-39 | V4 = 8.15 | none | none |''',
    ),
    RuleRow(
      'R2.6',
      'FIELD-39',
      field39,
      (t, r) {
        t.v4Limits = [
          ToleranceLimit(
            level: const Known(WarningLevel.critical),
            centre: Known(n('8.15')),
            distance: Known(n('0.45')),
            distanceRaises: const Known(true),
            unit: const Known(FormatUnit.bar),
            sources: src(SourceKind.manual),
          ),
        ];
        r.value('R4', 'V4', '8.6');
      },
      ['critical/valueLimit/trial.V4#limits[0] @R4.V4'],
      check: (j, t, r) =>
          expect(j.warnings.single.limit.distanceRaises, isTrue),
      line: r'''| R2.6 | FIELD-39 | `distanceRaises` made true; V4 = 8.6 | critical / valueLimit / `trial.V4#limits[0]`, distanceRaises true | `critical/valueLimit/trial.V4#limits[0] @R4.V4` |''',
    ),
    RuleRow(
      'R2.7',
      'FIELD-39',
      field39,
      (t, r) {
        r.value('R4', 'V4', '8.600');
      },
      [],
      line: r'''| R2.7 | FIELD-39 | V4 = 8.600 (scale 3) | none | none |''',
    ),
  ]);

  test('a tolerance is exact on both sides of its centre', () {
    expect(toleranceRaises(n('7.70'), n('8.15'), n('0.45'), false), isFalse);
    expect(toleranceRaises(n('7.699'), n('8.15'), n('0.45'), false), isTrue);
    expect(toleranceRaises(n('8.6'), n('8.15'), n('0.45'), true), isTrue);
  });
}

/// One test per row of a decision table.
void runTable(String title, List<RuleRow> rows) => group(title, () {
  for (final row in rows) {
    test(rowTitle(row), () => runRow(row));
  }
});
