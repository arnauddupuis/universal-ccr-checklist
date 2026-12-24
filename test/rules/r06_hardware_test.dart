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

// R6 of docs/step-7/rules.md: hardware conditions. Every number and
// question is an invented fixture (test/rules/support/trial.dart).

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/format/format_values.dart';

import 'support/trial.dart';

const field04 =
    'L87: "**Out of range or failed item:** warn and record. The application '
    'does not block: ultimately the diver is responsible for diving its unit '
    'or not."';

BoundLimit withHardware(Decided<Hardware> hardware) => bound(
  WarningLevel.warning,
  LimitSide.low,
  false,
  '6.35',
  FormatUnit.volts,
  hardware: hardware,
  sources: src(SourceKind.printed),
);

void main() {
  void v3(Run r, String value) => r.value('R3', 'V3', value, battery: true);
  const withO1 = Known<Hardware>(OptionHardware('trial.O1', present: true));
  const withoutO1 = Known<Hardware>(OptionHardware('trial.O1', present: false));

  runTable('R6, hardware conditions', [
    RuleRow(
      'R6.1',
      'FIELD-04',
      field04,
      (t, r) {
        t.v3Limits = [withHardware(withO1)];
        r.options = {'trial.O1'};
        v3(r, '6.0');
      },
      ['warning/valueLimit/trial.V3#limits[0] @R3.V3 B1'],
      line: r'''| R6.1 | FIELD-04 | V3's limit with hardware `trial.O1` present; the run has `trial.O1`; V3 = 6.0 | warning / valueLimit / `trial.V3#limits[0]` | `warning/valueLimit/trial.V3#limits[0] @R3.V3 B1` |''',
    ),
    RuleRow(
      'R6.2',
      'FIELD-04',
      field04,
      (t, r) {
        t.v3Limits = [withHardware(withO1)];
        v3(r, '6.0');
      },
      [],
      line: r'''| R6.2 | FIELD-04 | the same; the run has no option | none | none |''',
    ),
    RuleRow(
      'R6.3',
      'FIELD-04',
      field04,
      (t, r) {
        t.v3Limits = [withHardware(withoutO1)];
        r.options = {'trial.O1'};
        v3(r, '6.0');
      },
      [],
      line: r'''| R6.3 | FIELD-04 | V3's limit with hardware not `trial.O1`; the run has `trial.O1`; V3 = 6.0 | none | none |''',
    ),
    RuleRow(
      'R6.4',
      'FIELD-04',
      field04,
      (t, r) {
        t.v3Limits = [withHardware(const Undecided('trial.Q32'))];
        v3(r, '6.0');
      },
      ['nj trial.V3#limits[0]/trial.Q32 @R3.V3 B1'],
      line: r'''| R6.4 | FIELD-04 | V3's limit with hardware undecided (`trial.Q32`); V3 = 6.0 | not judged `trial.V3#limits[0]`, question `trial.Q32`, wouldRaise false (where it does not apply it raises nothing) | `nj trial.V3#limits[0]/trial.Q32 @R3.V3 B1` |''',
    ),
    RuleRow(
      'R6.5',
      'FIELD-04',
      field04,
      (t, r) {
        t.v3Limits = [withHardware(const Undecided('trial.Q32'))];
        v3(r, '6.4');
      },
      [],
      line: r'''| R6.5 | FIELD-04 | the same; V3 = 6.4 | none: the limit raises nothing at 6.4, whether it applies or not (decision D36 (1)) | none |''',
    ),
    RuleRow(
      'R6.6',
      'FIELD-04',
      field04,
      (t, r) {
        t.r3Hardware = const Undecided('trial.Q36');
        v3(r, '6.0');
      },
      ['warning/valueLimit/trial.V3#limits[0] @R3.V3 B1'],
      line: r'''| R6.6 | FIELD-04 | row R3 with hardware undecided (`trial.Q36`); V3 = 6.0 | warning / valueLimit / `trial.V3#limits[0]` | `warning/valueLimit/trial.V3#limits[0] @R3.V3 B1` |''',
    ),
    RuleRow(
      'R6.7',
      'FIELD-04',
      field04,
      (t, r) {
        t.r5Hardware = const Known(OptionHardware('trial.O1', present: true));
        r.value('R5', 'V5', '184.0');
        r.value('R6', 'V6', '183.5');
      },
      [],
      line: r'''| R6.7 | FIELD-04 | row R5 with hardware `trial.O1` present, and the run has no option; V5 = 184.0, V6 = 183.5 | none: the rule of R6 compares V6 with V5, which does not apply | none |''',
    ),
    RuleRow(
      'R6.8',
      'FIELD-04',
      field04,
      (t, r) {
        t.v4Limits = [
          ToleranceLimit(
            level: const Known(WarningLevel.critical),
            centre: Known(n('8.15')),
            distance: Known(n('0.45')),
            distanceRaises: const Known(false),
            unit: const Known(FormatUnit.bar),
            hardware: const Undecided('trial.Q56'),
            sources: src(SourceKind.manual),
          ),
        ];
        r.value('R4', 'V4', '8.7');
      },
      ['nj trial.V4#limits[0]/trial.Q56 @R4.V4'],
      line: r'''| R6.8 | FIELD-04 | V4's tolerance with hardware undecided (`trial.Q56`); V4 = 8.7 | not judged `trial.V4#limits[0]`, question `trial.Q56`: raised where it applies, nothing where it does not | `nj trial.V4#limits[0]/trial.Q56 @R4.V4` |''',
    ),
    RuleRow(
      'R6.9',
      'FIELD-04',
      field04,
      (t, r) {
        t.v3Limits = [
          BoundLimit(
            level: const Undecided('trial.Q25'),
            side: const Known(LimitSide.low),
            numberRaises: const Known(false),
            number: Known(n('6.35')),
            unit: const Known(FormatUnit.volts),
            hardware: const Undecided('trial.Q32'),
            sources: src(SourceKind.printed),
          ),
        ];
        r.value('R3', 'V3', '6.0', battery: true);
      },
      ['nj trial.V3#limits[0]/trial.Q32 @R3.V3 B1'],
      line: r'''| R6.9 | FIELD-04 | V3's limit with `level` (`trial.Q25`) and hardware (`trial.Q32`) undecided; V3 = 6.0 | not judged, question `trial.Q32`: where the limit does not apply nothing is raised, and the open level only changes which level (decision D37 (d)) | `nj trial.V3#limits[0]/trial.Q32 @R3.V3 B1` |''',
    ),
    RuleRow(
      'R6.10',
      'FIELD-04',
      field04,
      (t, r) {
        t.v3Limits = [
          BoundLimit(
            level: const Undecided('trial.Q25'),
            side: const Known(LimitSide.low),
            numberRaises: const Known(false),
            number: Known(n('6.35')),
            unit: const Known(FormatUnit.volts),
            hardware: const Undecided('trial.Q32'),
            sources: src(SourceKind.printed),
          ),
        ];
        r.value('R3', 'V3', '6.4', battery: true);
      },
      [],
      line: r'''| R6.10 | FIELD-04 | the same; V3 = 6.4 | none: no answer raises anything (decision D37 (a)) | none |''',
    ),
  ]);
}

/// One test per row of a decision table.
void runTable(String title, List<RuleRow> rows) => group(title, () {
  for (final row in rows) {
    test(rowTitle(row), () => runRow(row));
  }
});
