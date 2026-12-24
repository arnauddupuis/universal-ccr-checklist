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

// R9 of docs/step-7/rules.md: a rule between two answers, and a tolerance
// between two columns. Every number is an invented fixture
// (test/rules/support/trial.dart). The rows whose requirement column says
// MC are the shape of a rule that a content sheet writes; they name no
// requirement.

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/format/format_values.dart';
import 'package:universal_ccr_checklist/rules/judgement.dart';

import 'support/trial.dart';

const lin13 =
    'L127: "The FX CCR tables add a PO2 table, a tolerance (+/- 2 mV, +/- '
    '0.05) instead of a percentage, and a row after calibration."';
const lin20 =
    'L127: "On the FX CCR tables, a reading outside the printed tolerance is '
    'a warning"';
const lin21 = 'L127: "a value exactly on the tolerance is inside it."';
const drop = 'L216: "any drop is a warning."';
const units =
    'L37: "the Imperial setting only changes depths to feet and weights to '
    'pounds (lb)."';

/// Rows R12 and R13 added to the list, holding [v12] and [v13], and R12 the
/// rule `[0]` warning when V12 below V13, or [rule] (decision D50 (b); R9.28
/// to R9.36).
void twoValues(Trial t, RowValue v12, RowValue v13, {AnswerRule? rule}) {
  t.extraRows = [
    Trial.row(
      'R12',
      values: [v12],
      rules: [
        rule ??
            CompareRule(
              level: const Known(WarningLevel.warning),
              first: const Known('trial.V12'),
              side: const Known(LimitSide.low),
              equalRaises: const Known(false),
              second: const Known('trial.V13'),
              sources: src(SourceKind.requirements),
            ),
      ],
    ),
    Trial.row('R13', values: [v13]),
  ];
}

ToleranceRule w2Rule({
  Decided<WarningLevel> level = const Known(WarningLevel.warning),
  Decided<bool> distanceRaises = const Known(false),
  FormatUnit unit = FormatUnit.millivolts,
  String first = 'trial.C6',
  String second = 'trial.C5',
}) => ToleranceRule(
  level: level,
  first: Known(first),
  second: Known(second),
  distance: Known(n('1.5')),
  distanceRaises: distanceRaises,
  unit: Known(unit),
  sources: src(SourceKind.printed),
);

CompareRule r6Rule({
  Decided<WarningLevel> level = const Known(WarningLevel.warning),
  Decided<LimitSide> side = const Known(LimitSide.low),
  Decided<bool> equalRaises = const Known(false),
  String second = 'trial.V5',
}) => CompareRule(
  level: level,
  first: const Known('trial.V6'),
  side: side,
  equalRaises: equalRaises,
  second: Known(second),
  sources: src(SourceKind.requirements),
);

void main() {
  void table(Run r, int cell, String c5, String? c6) {
    r.value('R9', 'C5', c5, cell: cell);
    r.value('R9', 'C6', c6, cell: cell);
  }

  void leak(Run r, String? v5, String v6) {
    r.value('R5', 'V5', v5);
    r.value('R6', 'V6', v6);
  }

  const w2 = 'trial.W2#rules[0]';
  const r6 = 'trial.R6#rules[0]';

  runTable('R9, a rule between two answers', [
    RuleRow(
      'R9.1',
      'LIN-21',
      lin21,
      (t, r) {
        table(r, 1, '40.0', '41.5');
      },
      [],
      line: r'''| R9.1 | LIN-21 | W2, cell 1: C5 = 40.0, C6 = 41.5 | none: exactly 1.5 from C5 | none |''',
    ),
    RuleRow(
      'R9.2',
      'LIN-20',
      lin20,
      (t, r) => table(r, 1, '40.0', '41.51'),
      ['warning/answersRule/$w2 @R9.C6 c1'],
      check: (j, t, r) {
        final l = j.warnings.single.limit;
        expect(l.form, LimitForm.answerTolerance);
        expect(l.number, n('40.0'));
        expect(l.number!.scale, 1);
        expect(l.distance, n('1.5'));
        expect(l.distanceRaises, isFalse);
        expect(l.unit, FormatUnit.millivolts);
        expect(l.side, isNull);
        expect(l.numberRaises, isNull);
      },
      line: r'''| R9.2 | LIN-20 | cell 1: C5 = 40.0, C6 = 41.51 | warning / answersRule / `trial.W2#rules[0]`, answerTolerance, centre 40.0 (scale 1), distance 1.5, distanceRaises false, unit mV, attached to C6 of R9 for cell 1 | `warning/answersRule/trial.W2#rules[0] @R9.C6 c1` |''',
    ),
    RuleRow(
      'R9.3',
      'LIN-21',
      lin21,
      (t, r) {
        table(r, 1, '40.0', '38.5');
      },
      [],
      line:
          r'''| R9.3 | LIN-21 | cell 1: C5 = 40.0, C6 = 38.5 | none | none |''',
    ),
    RuleRow(
      'R9.4',
      'LIN-20',
      lin20,
      (t, r) {
        table(r, 1, '40.0', '38.49');
      },
      ['warning/answersRule/$w2 @R9.C6 c1'],
      line: r'''| R9.4 | LIN-20 | cell 1: C5 = 40.0, C6 = 38.49 | warning / answersRule / `trial.W2#rules[0]` | `warning/answersRule/trial.W2#rules[0] @R9.C6 c1` |''',
    ),
    RuleRow(
      'R9.5',
      'LIN-20',
      lin20,
      (t, r) {
        table(r, 1, '40.0', '41.51');
        table(r, 2, '40.0', '40.2');
      },
      ['warning/answersRule/$w2 @R9.C6 c1'],
      line: r'''| R9.5 | LIN-20 | cell 1: C5 = 40.0, C6 = 41.51; cell 2: C5 = 40.0, C6 = 40.2 | one warning, about cell 1 | `warning/answersRule/trial.W2#rules[0] @R9.C6 c1` |''',
    ),
    RuleRow(
      'R9.6',
      'LIN-13',
      lin13,
      (t, r) {
        t.w2Rules = [w2Rule(unit: FormatUnit.bar)];
        table(r, 1, '40.0', '41.51');
      },
      ['nj $w2/unitsDiffer @R9.C6 c1'],
      line: r'''| R9.6 | LIN-13 | the rule's unit made `bar`; cell 1: C5 = 40.0, C6 = 41.51 | not judged `trial.W2#rules[0]`, reason `unitsDiffer`, about cell 1 | `nj trial.W2#rules[0]/unitsDiffer @R9.C6 c1` |''',
    ),
    RuleRow(
      'R9.7',
      'LIN-13',
      lin13,
      (t, r) {
        table(r, 1, '40.0', null);
      },
      [],
      line: r'''| R9.7 | LIN-13 | C6 empty for cell 1 | none | none |''',
    ),
    RuleRow(
      'R9.8',
      'LIN-21',
      lin21,
      (t, r) {
        t.w2Rules = [w2Rule(distanceRaises: const Known(true))];
        table(r, 1, '40.0', '41.5');
      },
      ['warning/answersRule/$w2 @R9.C6 c1'],
      check: (j, t, r) =>
          expect(j.warnings.single.limit.distanceRaises, isTrue),
      line: r'''| R9.8 | LIN-21 | `distanceRaises` made true; C5 = 40.0, C6 = 41.5 | warning / answersRule / `trial.W2#rules[0]`, distanceRaises true | `warning/answersRule/trial.W2#rules[0] @R9.C6 c1` |''',
    ),
    RuleRow(
      'R9.9',
      'MC',
      drop,
      (t, r) => leak(r, '184.0', '183.5'),
      ['warning/answersRule/$r6 @R6.V6'],
      check: (j, t, r) {
        final l = j.warnings.single.limit;
        expect(l.form, LimitForm.comparison);
        expect(l.side, LimitSide.low);
        expect(l.number!.unscaled, BigInt.from(1840));
        expect(l.number!.scale, 1);
        expect(l.numberRaises, isFalse);
        expect(l.unit, FormatUnit.bar);
      },
      line: r'''| R9.9 | MC | rule R6 `[0]`: V5 = 184.0, V6 = 183.5 | warning / answersRule / `trial.R6#rules[0]`, comparison, side low, number 184.0 (unscaled 1840, scale 1), numberRaises false, unit bar, attached to V6 | `warning/answersRule/trial.R6#rules[0] @R6.V6` |''',
    ),
    RuleRow(
      'R9.10',
      'MC',
      drop,
      (t, r) => leak(r, '184.0', '184'),
      [],
      line: r'''| R9.10 | MC | V5 = 184.0, V6 = 184 | none | none |''',
    ),
    RuleRow(
      'R9.11',
      'MC',
      drop,
      (t, r) => leak(r, '184.0', '184.5'),
      [],
      line: r'''| R9.11 | MC | V5 = 184.0, V6 = 184.5 | none | none |''',
    ),
    RuleRow(
      'R9.12',
      'MC',
      drop,
      (t, r) {
        t.r6Rules = [r6Rule(equalRaises: const Known(true))];
        leak(r, '184.0', '184');
      },
      ['warning/answersRule/$r6 @R6.V6'],
      check: (j, t, r) => expect(j.warnings.single.limit.numberRaises, isTrue),
      line: r'''| R9.12 | MC | `equalRaises` made true; V5 = 184.0, V6 = 184 | warning / answersRule / `trial.R6#rules[0]`, numberRaises true | `warning/answersRule/trial.R6#rules[0] @R6.V6` |''',
    ),
    RuleRow(
      'R9.13',
      'MC',
      drop,
      (t, r) => leak(r, null, '183.5'),
      [],
      line: r'''| R9.13 | MC | V5 empty, V6 = 183.5 | none | none |''',
    ),
    RuleRow(
      'R9.14',
      'MC',
      drop,
      (t, r) {
        t.r6Rules = [r6Rule(second: 'trial.V9')];
        r.value('R6', 'V6', '183.5');
      },
      ['nj $r6/secondNotInRun @R6.V6'],
      line: r'''| R9.14 | MC | the rule's `second` made a value `trial.V9` of another list `trial.L2` of the file; V6 = 183.5 | not judged `trial.R6#rules[0]`, reason `secondNotInRun`, about V6 | `nj trial.R6#rules[0]/secondNotInRun @R6.V6` |''',
    ),
    RuleRow(
      'R9.15',
      'MC',
      drop,
      (t, r) {
        t.r6Rules = [r6Rule(side: const Undecided('trial.Q33'))];
        leak(r, '184.0', '183.5');
      },
      ['nj $r6/trial.Q33 @R6.V6'],
      line: r'''| R9.15 | MC | the rule's `side` undecided (`trial.Q33`); V5 = 184.0, V6 = 183.5 | not judged `trial.R6#rules[0]`, question `trial.Q33`, wouldRaise false | `nj trial.R6#rules[0]/trial.Q33 @R6.V6` |''',
    ),
    RuleRow(
      'R9.16',
      'MC',
      drop,
      (t, r) {
        t.v6Unit = const Known(FormatUnit.volts);
        leak(r, '184.0', '183.5');
      },
      ['nj $r6/unitsDiffer @R6.V6'],
      line: r'''| R9.16 | MC | V6's unit made `V`; V5 = 184.0, V6 = 183.5 | not judged `trial.R6#rules[0]`, reason `unitsDiffer`, about V6 | `nj trial.R6#rules[0]/unitsDiffer @R6.V6` |''',
    ),
    RuleRow(
      'R9.17',
      'MC',
      drop,
      (t, r) {
        t.r6Rules = [r6Rule(second: 'trial.V1')];
        r.value('R6', 'V6', '183.5');
        r.value('R1', 'V1', '45', cell: 1);
      },
      ['nj $r6/cellsDoNotPair @R6.V6'],
      line: r'''| R9.17 | MC | the rule's `second` made `trial.V1`, a value per cell; V6 = 183.5, and V1 = 45 about cell 1 | not judged `trial.R6#rules[0]`, reason `cellsDoNotPair`, about V6 | `nj trial.R6#rules[0]/cellsDoNotPair @R6.V6` |''',
    ),
    RuleRow(
      'R9.18',
      'LIN-13',
      lin13,
      (t, r) {
        t.w1Rules = [w2Rule(first: 'trial.C3', second: 'trial.C1')];
        t.w1Columns['trial.C1'] = const Known('cell-types.WP99');
        r.value('R8', 'C1', '20.66', cell: 2);
        r.value('R9', 'C3', '34.34', cell: 2);
      },
      [
        'nj -/notInDefinition @R8.C1 c2',
        'nj trial.W1#rules[0]/notInDefinition @R9.C3 c2',
      ],
      line: r'''| R9.18 | LIN-13 | W1 given a rule `[0]` warning when C3 more than 1.5 mV from C1, and the part of C1 made `cell-types.WP99`; C1 = 20.66, C3 = 34.34, cell 2 | not judged, `what` null, reason `notInDefinition`, about C1 of R8; and not judged `trial.W1#rules[0]`, reason `notInDefinition`, about C3 of R9 | `nj -/notInDefinition @R8.C1 c2`; `nj trial.W1#rules[0]/notInDefinition @R9.C3 c2` |''',
    ),
    RuleRow(
      'R9.19',
      'LIN-13',
      lin13,
      (t, r) {
        t.c5Holds = const Undecided('trial.Q47');
        table(r, 1, '40.0', '41.51');
      },
      ['nj -/trial.Q47 @R9.C5 c1', 'nj $w2/trial.Q47 @R9.C6 c1'],
      line: r'''| R9.19 | LIN-13 | what C5 holds made undecided (`trial.Q47`); cell 1: C5 = 40.0, C6 = 41.51 | not judged, `what` null, question `trial.Q47`, about C5; and not judged `trial.W2#rules[0]`, question `trial.Q47`, about C6 (not `unitsDiffer`) | `nj -/trial.Q47 @R9.C5 c1`; `nj trial.W2#rules[0]/trial.Q47 @R9.C6 c1` |''',
    ),
    RuleRow(
      'R9.20',
      'MC',
      drop,
      (t, r) {
        t.r6Rules = [r6Rule(equalRaises: const Undecided('trial.Q51'))];
        leak(r, '184.0', '183.5');
      },
      ['warning/answersRule/$r6 @R6.V6'],
      check: (j, t, r) => expect(j.warnings.single.limit.numberRaises, isNull),
      line: r'''| R9.20 | MC | the rule's `equalRaises` undecided (`trial.Q51`); V5 = 184.0, V6 = 183.5 | warning / answersRule / `trial.R6#rules[0]`, numberRaises null: below, every answer raises it (decision D36 (1)) | `warning/answersRule/trial.R6#rules[0] @R6.V6` |''',
    ),
    RuleRow(
      'R9.21',
      'MC',
      drop,
      (t, r) {
        t.r6Rules = [r6Rule(equalRaises: const Undecided('trial.Q51'))];
        leak(r, '184.0', '184');
      },
      ['nj $r6/trial.Q51 @R6.V6'],
      line: r'''| R9.21 | MC | the same; V5 = 184.0, V6 = 184 | not judged `trial.R6#rules[0]`, question `trial.Q51`: two equal answers raise it under one answer only | `nj trial.R6#rules[0]/trial.Q51 @R6.V6` |''',
    ),
    RuleRow(
      'R9.22',
      'LIN-20',
      lin20,
      (t, r) {
        t.w2Rules = [w2Rule(distanceRaises: const Undecided('trial.Q52'))];
        table(r, 1, '40.0', '41.51');
      },
      ['warning/answersRule/$w2 @R9.C6 c1'],
      check: (j, t, r) =>
          expect(j.warnings.single.limit.distanceRaises, isNull),
      line: r'''| R9.22 | LIN-20 | W2's `distanceRaises` undecided (`trial.Q52`); cell 1: C5 = 40.0, C6 = 41.51 | warning / answersRule / `trial.W2#rules[0]`, distanceRaises null | `warning/answersRule/trial.W2#rules[0] @R9.C6 c1` |''',
    ),
    RuleRow(
      'R9.23',
      'LIN-21',
      lin21,
      (t, r) {
        t.w2Rules = [w2Rule(distanceRaises: const Undecided('trial.Q52'))];
        table(r, 1, '40.0', '41.5');
      },
      ['nj $w2/trial.Q52 @R9.C6 c1'],
      line: r'''| R9.23 | LIN-21 | the same; C5 = 40.0, C6 = 41.5 | not judged `trial.W2#rules[0]`, question `trial.Q52`: exactly on the tolerance, the answers differ | `nj trial.W2#rules[0]/trial.Q52 @R9.C6 c1` |''',
    ),
    RuleRow(
      'R9.24',
      'MC',
      drop,
      (t, r) {
        t.r6Rules = [
          r6Rule(
            side: const Undecided('trial.Q68'),
            equalRaises: const Known(true),
          ),
        ];
        leak(r, '184.0', '184');
      },
      ['warning/answersRule/trial.R6#rules[0] @R6.V6'],
      check: (j, t, r) {
        final limit = j.warnings.single.limit;
        expect(limit.side, isNull);
        expect(limit.number, n('184.0'));
        expect(limit.numberRaises, isTrue);
      },
      line: r'''| R9.24 | MC | the rule's `side` undecided (`trial.Q68`), `equalRaises` true; V5 = 184.0, V6 = 184 | warning / answersRule / `trial.R6#rules[0]`, comparison, side null, number 184.0, numberRaises true: two equal answers raise it on both sides (decision D37 (b)) | `warning/answersRule/trial.R6#rules[0] @R6.V6` |''',
    ),
    RuleRow(
      'R9.25',
      'MC',
      drop,
      (t, r) {
        t.r6Rules = [r6Rule(level: const Undecided('trial.Q69'))];
        leak(r, '184.0', '183.5');
      },
      [
        'info/answersRule/trial.R6#rules[0] @R6.V6',
        'nj trial.R6#rules[0]/trial.Q69 raise @R6.V6',
      ],
      line: r'''| R9.25 | MC | the rule's `level` undecided (`trial.Q69`); V5 = 184.0, V6 = 183.5 | info / answersRule / `trial.R6#rules[0]`, and not judged, question `trial.Q69`, wouldRaise true (decision D37 (c)) | `info/answersRule/trial.R6#rules[0] @R6.V6`; `nj trial.R6#rules[0]/trial.Q69 raise @R6.V6` |''',
    ),
    RuleRow(
      'R9.26',
      'LIN-20',
      lin20,
      (t, r) {
        t.w2Rules = [w2Rule(level: const Undecided('trial.Q70'))];
        table(r, 1, '40.0', '41.51');
      },
      [
        'info/answersRule/trial.W2#rules[0] @R9.C6 c1',
        'nj trial.W2#rules[0]/trial.Q70 raise @R9.C6 c1',
      ],
      line: r'''| R9.26 | LIN-20 | W2's `level` undecided (`trial.Q70`); cell 1: C5 = 40.0, C6 = 41.51 | info / answersRule / `trial.W2#rules[0]`, and not judged, question `trial.Q70`, wouldRaise true (decision D37 (c)) | `info/answersRule/trial.W2#rules[0] @R9.C6 c1`; `nj trial.W2#rules[0]/trial.Q70 raise @R9.C6 c1` |''',
    ),
    RuleRow(
      'R9.27',
      'LIN-21',
      lin21,
      (t, r) {
        t.w2Rules = [w2Rule(level: const Undecided('trial.Q70'))];
        table(r, 1, '40.0', '41.5');
      },
      [],
      line: r'''| R9.27 | LIN-21 | the same; C5 = 40.0, C6 = 41.5 | none: exactly on the tolerance, no answer raises it (decision D37 (a)) | none |''',
    ),
    RuleRow(
      'R9.28',
      'MC',
      units,
      (t, r) {
        twoValues(
          t,
          Trial.value('V12', ValueType.number, const Known(null)),
          Trial.value('V13', ValueType.number, const Known(null)),
        );
        r.value('R12', 'V12', '4');
        r.value('R13', 'V13', '5');
      },
      ['warning/answersRule/trial.R12#rules[0] @R12.V12'],
      line: r'''| R9.28 | MC | R12 given V12 and R13 given V13, both `number` with no unit and no unit by the setting, and R12 the rule `[0]` warning when V12 below V13; V12 = 4, V13 = 5 | warning / answersRule / `trial.R12#rules[0]`, comparison, unit null: two values without unit that follow no setting are compared as before (decision D50 (b)) | `warning/answersRule/trial.R12#rules[0] @R12.V12` |''',
    ),
    RuleRow(
      'R9.29',
      'MC',
      units,
      (t, r) {
        twoValues(
          t,
          Trial.value(
            'V12',
            ValueType.number,
            const Known(null),
            unitBySetting: UnitBySetting.depth,
          ),
          Trial.value(
            'V13',
            ValueType.number,
            const Known(null),
            unitBySetting: UnitBySetting.depth,
          ),
        );
        r.value('R12', 'V12', '4');
        r.value('R13', 'V13', '5');
      },
      ['warning/answersRule/trial.R12#rules[0] @R12.V12'],
      line: r'''| R9.29 | MC | the same, V12 and V13 both in `m or ft` (`unitBySetting` depth); V12 = 4, V13 = 5 | warning / answersRule / `trial.R12#rules[0]`: two depths follow the same unit of the setting | `warning/answersRule/trial.R12#rules[0] @R12.V12` |''',
    ),
    RuleRow(
      'R9.30',
      'MC',
      units,
      (t, r) {
        twoValues(
          t,
          Trial.value(
            'V12',
            ValueType.number,
            const Known(null),
            unitBySetting: UnitBySetting.depth,
          ),
          Trial.value(
            'V13',
            ValueType.number,
            const Known(null),
            unitBySetting: UnitBySetting.weight,
          ),
        );
        r.value('R12', 'V12', '4');
        r.value('R13', 'V13', '5');
      },
      ['nj trial.R12#rules[0]/unitsDiffer @R12.V12'],
      line: r'''| R9.30 | MC | the same, V12 a depth and V13 a weight (`unitBySetting` weight); V12 = 4, V13 = 5 | not judged `trial.R12#rules[0]`, reason `unitsDiffer`, about V12 (decision D50 (b)) | `nj trial.R12#rules[0]/unitsDiffer @R12.V12` |''',
    ),
    RuleRow(
      'R9.31',
      'MC',
      units,
      (t, r) {
        twoValues(
          t,
          Trial.value(
            'V12',
            ValueType.number,
            const Known(null),
            unitBySetting: UnitBySetting.depth,
          ),
          Trial.value('V13', ValueType.number, const Known(null)),
        );
        r.value('R12', 'V12', '4');
        r.value('R13', 'V13', '5');
      },
      ['nj trial.R12#rules[0]/unitsDiffer @R12.V12'],
      line: r'''| R9.31 | MC | the same, V12 a depth and V13 a `number` with no unit and no unit by the setting; V12 = 4, V13 = 5 | not judged `trial.R12#rules[0]`, reason `unitsDiffer`: one follows the setting and the other does not | `nj trial.R12#rules[0]/unitsDiffer @R12.V12` |''',
    ),
    RuleRow(
      'R9.32',
      'MC',
      units,
      (t, r) {
        twoValues(
          t,
          Trial.value(
            'V12',
            ValueType.hoursAndMinutes,
            const Known(null),
            required: false,
          ),
          Trial.value('V13', ValueType.number, const Known(null)),
        );
        r.value('R12', 'V12', '4');
        r.value('R13', 'V13', '5');
      },
      ['nj trial.R12#rules[0]/unitsDiffer @R12.V12'],
      line: r'''| R9.32 | MC | the same, V12 of type `hoursAndMinutes` (no unit) and V13 a `number` with no unit; V12 = 4, V13 = 5 | not judged `trial.R12#rules[0]`, reason `unitsDiffer`: a duration in hours and minutes is no number of another value | `nj trial.R12#rules[0]/unitsDiffer @R12.V12` |''',
    ),
    RuleRow(
      'R9.33',
      'MC',
      units,
      (t, r) {
        twoValues(
          t,
          Trial.value(
            'V12',
            ValueType.cellAgeFromInstallation,
            const Known(FormatUnit.months),
            required: false,
            perCell: true,
          ),
          Trial.value(
            'V13',
            ValueType.number,
            const Known(FormatUnit.months),
            perCell: true,
          ),
        );
        r.value('R12', 'V12', '4', cell: 1);
        r.value('R13', 'V13', '5', cell: 1);
      },
      ['nj trial.R12#rules[0]/unitsDiffer @R12.V12 c1'],
      line: r'''| R9.33 | MC | the same, V12 of type `cellAgeFromInstallation` in months, per cell, and V13 a `number` in months, per cell; V12 = 4 and V13 = 5 about cell 1 | not judged `trial.R12#rules[0]`, reason `unitsDiffer`, about cell 1: the age of a cell is judged by the age levels only, never compared as a number | `nj trial.R12#rules[0]/unitsDiffer @R12.V12 c1` |''',
    ),
    RuleRow(
      'R9.34',
      'MC',
      units,
      (t, r) {
        twoValues(
          t,
          Trial.value(
            'V12',
            ValueType.cellAgeFromInstallation,
            const Known(FormatUnit.months),
            required: false,
            perCell: true,
          ),
          Trial.value(
            'V13',
            ValueType.number,
            const Known(FormatUnit.months),
            perCell: true,
          ),
          rule: ToleranceRule(
            level: const Known(WarningLevel.warning),
            first: const Known('trial.V12'),
            second: const Known('trial.V13'),
            distance: Known(n('1')),
            distanceRaises: const Known(false),
            unit: const Known(FormatUnit.months),
            sources: src(SourceKind.requirements),
          ),
        );
        r.value('R12', 'V12', '4', cell: 1);
        r.value('R13', 'V13', '5', cell: 1);
      },
      ['nj trial.R12#rules[0]/unitsDiffer @R12.V12 c1'],
      line: r'''| R9.34 | MC | the same, the rule of R12 made a tolerance `[0]` warning when V12 more than 1 months from V13 | not judged `trial.R12#rules[0]`, reason `unitsDiffer`, about cell 1: a tolerance in the unit of both answers does not compare the age of a cell either | `nj trial.R12#rules[0]/unitsDiffer @R12.V12 c1` |''',
    ),
    // R9.35 and R9.36: the value that measures something else on the SECOND
    // side (review-small-round.md, "Should be corrected" 1): the setting is
    // compared also when the first value follows none, and the type of the
    // second value is looked at.
    RuleRow(
      'R9.35',
      'MC',
      units,
      (t, r) {
        twoValues(
          t,
          Trial.value('V12', ValueType.number, const Known(null)),
          Trial.value(
            'V13',
            ValueType.number,
            const Known(null),
            unitBySetting: UnitBySetting.depth,
          ),
        );
        r.value('R12', 'V12', '4');
        r.value('R13', 'V13', '5');
      },
      ['nj trial.R12#rules[0]/unitsDiffer @R12.V12'],
      line: r'''| R9.35 | MC | the same, V12 a `number` with no unit and no unit by the setting and V13 a depth; V12 = 4, V13 = 5 | not judged `trial.R12#rules[0]`, reason `unitsDiffer`: the second follows the setting and the first does not | `nj trial.R12#rules[0]/unitsDiffer @R12.V12` |''',
    ),
    RuleRow(
      'R9.36',
      'MC',
      units,
      (t, r) {
        twoValues(
          t,
          Trial.value('V12', ValueType.number, const Known(null)),
          Trial.value(
            'V13',
            ValueType.hoursAndMinutes,
            const Known(null),
            required: false,
          ),
        );
        r.value('R12', 'V12', '4');
        r.value('R13', 'V13', '5');
      },
      ['nj trial.R12#rules[0]/unitsDiffer @R12.V12'],
      line: r'''| R9.36 | MC | the same, V12 a `number` with no unit and V13 of type `hoursAndMinutes` (no unit); V12 = 4, V13 = 5 | not judged `trial.R12#rules[0]`, reason `unitsDiffer`: the type of the second value is looked at as that of the first | `nj trial.R12#rules[0]/unitsDiffer @R12.V12` |''',
    ),
  ]);
}

/// One test per row of a decision table.
void runTable(String title, List<RuleRow> rows) => group(title, () {
  for (final row in rows) {
    test(rowTitle(row), () => runRow(row));
  }
});
