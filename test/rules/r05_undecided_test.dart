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

// R5 of docs/step-7/rules.md: what the file has not decided is never judged
// with a default (decision C of milestone M3). Every number and question is
// an invented fixture (test/rules/support/trial.dart).

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/format/format_values.dart';

import 'support/trial.dart';

const field04 =
    'L87: "**Out of range or failed item:** warn and record. The application '
    'does not block: ultimately the diver is responsible for diving its unit '
    'or not."';

/// V3's limit, with the parts given as undecided.
BoundLimit v3Limit({
  Decided<WarningLevel> level = const Known(WarningLevel.warning),
  Decided<LimitSide> side = const Known(LimitSide.low),
  Decided<bool> numberRaises = const Known(false),
  Decided<String>? number,
  Decided<FormatUnit> unit = const Known(FormatUnit.volts),
}) => BoundLimit(
  level: level,
  side: side,
  numberRaises: numberRaises,
  number: number is Undecided<String>
      ? Undecided(number.question)
      : Known(n('6.35')),
  unit: unit,
  sources: src(SourceKind.printed),
);

ToleranceLimit v4Limit(
  Decided<bool> distanceRaises, {
  Decided<WarningLevel> level = const Known(WarningLevel.critical),
}) => ToleranceLimit(
  level: level,
  centre: Known(n('8.15')),
  distance: Known(n('0.45')),
  distanceRaises: distanceRaises,
  unit: const Known(FormatUnit.bar),
  sources: src(SourceKind.manual),
);

void main() {
  void v3(Run r, String? value) => r.value('R3', 'V3', value, battery: true);
  const q23 = Undecided<LimitSide>('trial.Q23');

  runTable('R5, what the file has not decided', [
    RuleRow(
      'R5.1',
      'FIELD-04',
      field04,
      (t, r) {
        t.v3Limits = [
          v3Limit(side: q23, numberRaises: const Undecided('trial.Q23')),
        ];
        v3(r, '6.0');
      },
      ['nj trial.V3#limits[0]/trial.Q23 @R3.V3 B1'],
      line: r'''| R5.1 | FIELD-04 | V3's limit with `side` and `numberRaises` undecided (`trial.Q23`, as "warning when ? (Q23) 6.35 V"); V3 = 6.0 | not judged `trial.V3#limits[0]`, question `trial.Q23`, wouldRaise false (a high side raises nothing) | `nj trial.V3#limits[0]/trial.Q23 @R3.V3 B1` |''',
    ),
    RuleRow(
      'R5.2',
      'FIELD-04',
      field04,
      (t, r) {
        t.v3Limits = [
          v3Limit(side: q23, numberRaises: const Undecided('trial.Q23')),
        ];
        v3(r, '7.0');
      },
      ['nj trial.V3#limits[0]/trial.Q23 @R3.V3 B1'],
      line: r'''| R5.2 | FIELD-04 | the same; V3 = 7.0 | not judged `trial.V3#limits[0]`, question `trial.Q23`, wouldRaise false | `nj trial.V3#limits[0]/trial.Q23 @R3.V3 B1` |''',
    ),
    RuleRow(
      'R5.3',
      'FIELD-04',
      field04,
      (t, r) {
        t.v3Limits = [
          v3Limit(side: q23, numberRaises: const Undecided('trial.Q23')),
        ];
        v3(r, null);
      },
      [],
      line: r'''| R5.3 | FIELD-04 | the same; V3 empty | none | none |''',
    ),
    RuleRow(
      'R5.4',
      'FIELD-04',
      field04,
      (t, r) {
        t.v3Limits = [v3Limit(numberRaises: const Undecided('trial.Q24'))];
        v3(r, '6.0');
      },
      ['warning/valueLimit/trial.V3#limits[0] @R3.V3 B1'],
      check: (j, t, r) {
        final limit = j.warnings.single.limit;
        expect(limit.side, LimitSide.low);
        expect(limit.numberRaises, isNull, reason: 'the edge is not decided');
      },
      line: r'''| R5.4 | FIELD-04 | V3's limit with only `numberRaises` undecided (`trial.Q24`), side low; V3 = 6.0 | warning / valueLimit / `trial.V3#limits[0]`, bound low 6.35 V, numberRaises null (the edge is not decided; strictly below the number, every answer raises it: decision D36 (1)) | `warning/valueLimit/trial.V3#limits[0] @R3.V3 B1` |''',
    ),
    RuleRow(
      'R5.5',
      'FIELD-04',
      field04,
      (t, r) {
        t.v3Limits = [v3Limit(numberRaises: const Undecided('trial.Q24'))];
        v3(r, '6.35');
      },
      ['nj trial.V3#limits[0]/trial.Q24 @R3.V3 B1'],
      line: r'''| R5.5 | FIELD-04 | the same; V3 = 6.35 | not judged, question `trial.Q24`, wouldRaise false | `nj trial.V3#limits[0]/trial.Q24 @R3.V3 B1` |''',
    ),
    RuleRow(
      'R5.6',
      'FIELD-04',
      field04,
      (t, r) {
        t.v3Limits = [v3Limit(numberRaises: const Undecided('trial.Q24'))];
        v3(r, '6.4');
      },
      [],
      line: r'''| R5.6 | FIELD-04 | the same; V3 = 6.4 | none: above the number, no answer raises it | none |''',
    ),
    RuleRow(
      'R5.7',
      'FIELD-04',
      field04,
      (t, r) {
        t.v3Limits = [v3Limit(level: const Undecided('trial.Q25'))];
        v3(r, '6.0');
      },
      [
        'info/valueLimit/trial.V3#limits[0] @R3.V3 B1',
        'nj trial.V3#limits[0]/trial.Q25 raise @R3.V3 B1',
      ],
      check: (j, t, r) {
        final w = j.warnings.single;
        expect(w.level, WarningLevel.info);
        expect(w.limit.side, LimitSide.low);
        expect(w.limit.number, n('6.35'));
      },
      line: r'''| R5.7 | FIELD-04 | V3's limit with `level` undecided (`trial.Q25`); V3 = 6.0 | info / valueLimit / `trial.V3#limits[0]`, bound low 6.35 V: every answer raises a level, and info is the lowest (decision D37 (c)); and not judged, question `trial.Q25`, wouldRaise true: whether it is higher | `info/valueLimit/trial.V3#limits[0] @R3.V3 B1`; `nj trial.V3#limits[0]/trial.Q25 raise @R3.V3 B1` |''',
    ),
    RuleRow(
      'R5.8',
      'FIELD-04',
      field04,
      (t, r) {
        t.v3Limits = [v3Limit(level: const Undecided('trial.Q25'))];
        v3(r, '6.4');
      },
      [],
      line: r'''| R5.8 | FIELD-04 | the same; V3 = 6.4 | none: no answer raises anything at 6.4 (decision D37 (a)) | none |''',
    ),
    RuleRow(
      'R5.9',
      'FIELD-04',
      field04,
      (t, r) {
        t.v3Limits = [v3Limit(number: const Undecided('trial.Q26'))];
        v3(r, '6.4');
      },
      ['nj trial.V3#limits[0]/trial.Q26 @R3.V3 B1'],
      line: r'''| R5.9 | FIELD-04 | V3's limit with `number` undecided (`trial.Q26`); V3 = 6.4 | not judged, question `trial.Q26`, wouldRaise false | `nj trial.V3#limits[0]/trial.Q26 @R3.V3 B1` |''',
    ),
    RuleRow(
      'R5.10',
      'FIELD-04',
      field04,
      (t, r) {
        t.v3Limits = [v3Limit(unit: const Undecided('trial.Q27'))];
        v3(r, '6.0');
      },
      ['nj trial.V3#limits[0]/trial.Q27 @R3.V3 B1'],
      line: r'''| R5.10 | FIELD-04 | V3's limit with `unit` undecided (`trial.Q27`); V3 = 6.0 | not judged, question `trial.Q27`, wouldRaise false | `nj trial.V3#limits[0]/trial.Q27 @R3.V3 B1` |''',
    ),
    RuleRow(
      'R5.11',
      'FIELD-04',
      field04,
      (t, r) {
        t.v3Limits = [const UndecidedLimit('trial.Q28')];
        v3(r, '6.0');
      },
      ['nj trial.V3#limits[0]/trial.Q28 @R3.V3 B1'],
      line: r'''| R5.11 | FIELD-04 | V3's limit a whole `UndecidedLimit` (`trial.Q28`); V3 = 6.0 | not judged, question `trial.Q28`, wouldRaise false | `nj trial.V3#limits[0]/trial.Q28 @R3.V3 B1` |''',
    ),
    RuleRow(
      'R5.12',
      'FIELD-04',
      field04,
      (t, r) {
        t.v4Limits = [v4Limit(const Undecided('trial.Q29'))];
        r.value('R4', 'V4', '8.6');
      },
      ['nj trial.V4#limits[0]/trial.Q29 @R4.V4'],
      line: r'''| R5.12 | FIELD-04 | V4's tolerance with `distanceRaises` undecided (`trial.Q29`); V4 = 8.6 | not judged `trial.V4#limits[0]`, question `trial.Q29`, wouldRaise false | `nj trial.V4#limits[0]/trial.Q29 @R4.V4` |''',
    ),
    RuleRow(
      'R5.13',
      'FIELD-04',
      field04,
      (t, r) {
        t.v4Limits = [v4Limit(const Undecided('trial.Q29'))];
        r.value('R4', 'V4', '8.61');
      },
      ['critical/valueLimit/trial.V4#limits[0] @R4.V4'],
      check: (j, t, r) {
        final limit = j.warnings.single.limit;
        expect(limit.distance, n('0.45'));
        expect(limit.distanceRaises, isNull, reason: 'not decided');
      },
      line: r'''| R5.13 | FIELD-04 | the same; V4 = 8.61 | critical / valueLimit / `trial.V4#limits[0]`, tolerance centre 8.15, distance 0.45, distanceRaises null (more than the distance away, every answer raises it) | `critical/valueLimit/trial.V4#limits[0] @R4.V4` |''',
    ),
    RuleRow(
      'R5.14',
      'FIELD-04',
      field04,
      (t, r) {
        t.r3Values = const Undecided('trial.Q30');
        v3(r, '6.0');
      },
      [],
      line: r'''| R5.14 | FIELD-04 | row R3 with `values` undecided (`trial.Q30`) | none (there is no value) | none |''',
    ),
    RuleRow(
      'R5.15',
      'FIELD-04',
      field04,
      (t, r) {
        t.r7LimitsWithoutValue = [
          const UndecidedLimit('trial.Q31', printed: '(should hold)'),
        ];
      },
      ['nj trial.R7#limitsWithoutValue[0]/trial.Q31 @R7'],
      line: r'''| R5.15 | FIELD-04 | a `limitsWithoutValue` undecided (`trial.Q31`, printed "(should hold)") on R7 | not judged `trial.R7#limitsWithoutValue[0]`, question `trial.Q31`, wouldRaise false, about the answer of R7 | `nj trial.R7#limitsWithoutValue[0]/trial.Q31 @R7` |''',
    ),
    RuleRow(
      'R5.16',
      'FIELD-04',
      field04,
      (t, r) {
        t.v3Limits = [
          v3Limit(numberRaises: const Undecided('trial.Q24')),
          bound(
            WarningLevel.warning,
            LimitSide.low,
            false,
            '6.55',
            FormatUnit.volts,
          ),
        ];
        v3(r, '6.35');
      },
      [
        'warning/valueLimit/trial.V3#limits[1] @R3.V3 B1',
        'nj trial.V3#limits[0]/trial.Q24 @R3.V3 B1',
      ],
      line: r'''| R5.16 | FIELD-04 | V3's limit with `numberRaises` undecided (`trial.Q24`), and a second limit `[1]` warning when below 6.55 V decided; V3 = 6.35 | warning / valueLimit / `trial.V3#limits[1]`, and not judged `trial.V3#limits[0]`, question `trial.Q24`, wouldRaise false | `warning/valueLimit/trial.V3#limits[1] @R3.V3 B1`; `nj trial.V3#limits[0]/trial.Q24 @R3.V3 B1` |''',
    ),
    RuleRow(
      'R5.17',
      'FIELD-04',
      field04,
      (t, r) {
        t.v3Type = const Undecided('trial.Q38');
        v3(r, '6.0');
      },
      [
        'warning/valueLimit/trial.V3#limits[0] @R3.V3 B1',
        'nj -/trial.Q38 @R3.V3 B1',
      ],
      line: r'''| R5.17 | FIELD-04 | V3's type made undecided (`trial.Q38`); V3 = 6.0 | warning / valueLimit / `trial.V3#limits[0]` (the limits of the checklist still judge it), and not judged, `what` null, question `trial.Q38`, about the value | `warning/valueLimit/trial.V3#limits[0] @R3.V3 B1`; `nj -/trial.Q38 @R3.V3 B1` |''',
    ),
    RuleRow(
      'R5.18',
      'FIELD-04',
      field04,
      (t, r) {
        t.v4Limits = [v4Limit(const Undecided('trial.Q29'))];
        r.value('R4', 'V4', '8.5');
      },
      [],
      line: r'''| R5.18 | FIELD-04 | V4's tolerance with `distanceRaises` undecided (`trial.Q29`); V4 = 8.5 | none: less than the distance away, no answer raises it | none |''',
    ),
    RuleRow(
      'R5.19',
      'FIELD-04',
      field04,
      (t, r) {
        t.v3Limits = [
          v3Limit(side: q23, numberRaises: const Undecided('trial.Q23')),
        ];
        v3(r, '6.35');
      },
      ['nj trial.V3#limits[0]/trial.Q23 @R3.V3 B1'],
      line: r'''| R5.19 | FIELD-04 | V3's limit with `side` and `numberRaises` undecided (`trial.Q23`); V3 = 6.35 | not judged `trial.V3#limits[0]`, question `trial.Q23`: the side and the edge are open together, so the answers differ also exactly on the number, where the edge decides (decision D37 (d)) | `nj trial.V3#limits[0]/trial.Q23 @R3.V3 B1` |''',
    ),
    RuleRow(
      'R5.20',
      'FIELD-04',
      field04,
      (t, r) {
        t.v3Limits = [
          v3Limit(
            side: const Undecided('trial.Q62'),
            numberRaises: const Known(true),
          ),
        ];
        v3(r, '6.35');
      },
      ['warning/valueLimit/trial.V3#limits[0] @R3.V3 B1'],
      check: (j, t, r) {
        final limit = j.warnings.single.limit;
        expect(limit.side, isNull, reason: 'the side is not decided');
        expect(limit.number, n('6.35'));
        expect(limit.numberRaises, isTrue);
      },
      line: r'''| R5.20 | FIELD-04 | V3's limit with `side` alone undecided (`trial.Q62`), `numberRaises` true; V3 = 6.35 | warning / valueLimit / `trial.V3#limits[0]`, side null, number 6.35, numberRaises true: exactly on the number, both sides raise it (decision D37 (b)) | `warning/valueLimit/trial.V3#limits[0] @R3.V3 B1` |''',
    ),
    RuleRow(
      'R5.21',
      'FIELD-04',
      field04,
      (t, r) {
        t.v3Limits = [
          v3Limit(
            side: const Undecided('trial.Q62'),
            numberRaises: const Known(true),
          ),
        ];
        v3(r, '6.0');
      },
      ['nj trial.V3#limits[0]/trial.Q62 @R3.V3 B1'],
      line: r'''| R5.21 | FIELD-04 | the same; V3 = 6.0 | not judged, question `trial.Q62`, wouldRaise false: a low side raises it, a high side does not (decision D37 (d)) | `nj trial.V3#limits[0]/trial.Q62 @R3.V3 B1` |''',
    ),
    RuleRow(
      'R5.22',
      'FIELD-04',
      field04,
      (t, r) {
        t.v3Limits = [
          v3Limit(
            level: const Undecided('trial.Q25'),
            numberRaises: const Undecided('trial.Q24'),
          ),
        ];
        v3(r, '6.35');
      },
      ['nj trial.V3#limits[0]/trial.Q24 @R3.V3 B1'],
      line: r'''| R5.22 | FIELD-04 | V3's limit with `level` (`trial.Q25`) and `numberRaises` (`trial.Q24`) undecided; V3 = 6.35 | not judged, question `trial.Q24`: the part that decides whether anything is raised is named, not the level, which only changes which (decision D37 (d)) | `nj trial.V3#limits[0]/trial.Q24 @R3.V3 B1` |''',
    ),
    RuleRow(
      'R5.23',
      'FIELD-04',
      field04,
      (t, r) {
        t.v3Limits = [
          v3Limit(
            level: const Undecided('trial.Q25'),
            numberRaises: const Undecided('trial.Q24'),
          ),
        ];
        v3(r, '6.0');
      },
      [
        'info/valueLimit/trial.V3#limits[0] @R3.V3 B1',
        'nj trial.V3#limits[0]/trial.Q25 raise @R3.V3 B1',
      ],
      check: (j, t, r) {
        expect(j.warnings.single.limit.numberRaises, isNull);
      },
      line: r'''| R5.23 | FIELD-04 | the same; V3 = 6.0 | info / valueLimit / `trial.V3#limits[0]`, numberRaises null: strictly below, every answer raises a level, and info is the lowest; and not judged, question `trial.Q25`, wouldRaise true (decision D37 (c)) | `info/valueLimit/trial.V3#limits[0] @R3.V3 B1`; `nj trial.V3#limits[0]/trial.Q25 raise @R3.V3 B1` |''',
    ),
    RuleRow(
      'R5.24',
      'FIELD-04',
      field04,
      (t, r) {
        t.v4Limits = [
          v4Limit(const Known(false), level: const Undecided('trial.Q64')),
        ];
        r.value('R4', 'V4', '8.61');
      },
      [
        'info/valueLimit/trial.V4#limits[0] @R4.V4',
        'nj trial.V4#limits[0]/trial.Q64 raise @R4.V4',
      ],
      check: (j, t, r) {
        final limit = j.warnings.single.limit;
        expect(limit.number, n('8.15'));
        expect(limit.distance, n('0.45'));
        expect(limit.distanceRaises, isFalse);
      },
      line: r'''| R5.24 | FIELD-04 | V4's tolerance with `level` undecided (`trial.Q64`); V4 = 8.61 | info / valueLimit / `trial.V4#limits[0]`, tolerance centre 8.15, distance 0.45, distanceRaises false; and not judged, question `trial.Q64`, wouldRaise true (decision D37 (c)) | `info/valueLimit/trial.V4#limits[0] @R4.V4`; `nj trial.V4#limits[0]/trial.Q64 raise @R4.V4` |''',
    ),
    RuleRow(
      'R5.25',
      'FIELD-04',
      field04,
      (t, r) {
        t.v3Limits = [
          v3Limit(
            level: const Undecided('trial.Q25'),
            number: const Undecided('trial.Q26'),
          ),
        ];
        v3(r, '6.0');
      },
      ['nj trial.V3#limits[0]/trial.Q25 @R3.V3 B1'],
      line: r'''| R5.25 | FIELD-04 | V3's limit with `level` (`trial.Q25`) and `number` (`trial.Q26`) undecided; V3 = 6.0 | not judged, question `trial.Q25` (the first question of the limit), wouldRaise false: an open number has no list of answers, so the limit is not judged whatever the value | `nj trial.V3#limits[0]/trial.Q25 @R3.V3 B1` |''',
    ),
    RuleRow(
      'R5.26',
      'FIELD-04',
      field04,
      (t, r) {
        t.v3Limits = [
          v3Limit(
            level: const Undecided('trial.Q25'),
            unit: const Known(FormatUnit.millivolts),
          ),
        ];
        v3(r, '6.0');
      },
      ['nj trial.V3#limits[0]/unitsDiffer @R3.V3 B1'],
      line: r'''| R5.26 | FIELD-04 | V3's limit with `level` undecided (`trial.Q25`) and its unit made mV, not the unit of V3; V3 = 6.0 | not judged, reason `unitsDiffer`: no answer of the level can judge a value in another unit, so the units are compared first (decision 9.39) | `nj trial.V3#limits[0]/unitsDiffer @R3.V3 B1` |''',
    ),
  ]);
}

/// One test per row of a decision table.
void runTable(String title, List<RuleRow> rows) => group(title, () {
  for (final row in rows) {
    test(rowTitle(row), () => runRow(row));
  }
});
