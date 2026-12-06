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

ToleranceRule w2Rule({
  bool distanceRaises = false,
  FormatUnit unit = FormatUnit.millivolts,
}) => ToleranceRule(
  level: const Known(WarningLevel.warning),
  first: const Known('trial.C6'),
  second: const Known('trial.C5'),
  distance: Known(n('1.5')),
  distanceRaises: Known(distanceRaises),
  unit: Known(unit),
  sources: src(SourceKind.printed),
);

CompareRule r6Rule({
  Decided<LimitSide> side = const Known(LimitSide.low),
  bool equalRaises = false,
  String second = 'trial.V5',
}) => CompareRule(
  level: const Known(WarningLevel.warning),
  first: const Known('trial.V6'),
  side: side,
  equalRaises: Known(equalRaises),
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
    RuleRow('R9.1', 'LIN-21', lin21, (t, r) {
      table(r, 1, '40.0', '41.5');
    }, []),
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
    ),
    RuleRow('R9.3', 'LIN-21', lin21, (t, r) {
      table(r, 1, '40.0', '38.5');
    }, []),
    RuleRow('R9.4', 'LIN-20', lin20, (t, r) {
      table(r, 1, '40.0', '38.49');
    }, ['warning/answersRule/$w2 @R9.C6 c1']),
    RuleRow('R9.5', 'LIN-20', lin20, (t, r) {
      table(r, 1, '40.0', '41.51');
      table(r, 2, '40.0', '40.2');
    }, ['warning/answersRule/$w2 @R9.C6 c1']),
    RuleRow('R9.6', 'LIN-13', lin13, (t, r) {
      t.w2Rules = [w2Rule(unit: FormatUnit.bar)];
      table(r, 1, '40.0', '41.51');
    }, ['nj $w2/unitsDiffer @R9.C6 c1']),
    RuleRow('R9.7', 'LIN-13', lin13, (t, r) {
      table(r, 1, '40.0', null);
    }, []),
    RuleRow(
      'R9.8',
      'LIN-21',
      lin21,
      (t, r) {
        t.w2Rules = [w2Rule(distanceRaises: true)];
        table(r, 1, '40.0', '41.5');
      },
      ['warning/answersRule/$w2 @R9.C6 c1'],
      check: (j, t, r) =>
          expect(j.warnings.single.limit.distanceRaises, isTrue),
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
    ),
    RuleRow('R9.10', 'MC', drop, (t, r) => leak(r, '184.0', '184'), []),
    RuleRow('R9.11', 'MC', drop, (t, r) => leak(r, '184.0', '184.5'), []),
    RuleRow(
      'R9.12',
      'MC',
      drop,
      (t, r) {
        t.r6Rules = [r6Rule(equalRaises: true)];
        leak(r, '184.0', '184');
      },
      ['warning/answersRule/$r6 @R6.V6'],
      check: (j, t, r) => expect(j.warnings.single.limit.numberRaises, isTrue),
    ),
    RuleRow('R9.13', 'MC', drop, (t, r) => leak(r, null, '183.5'), []),
    RuleRow('R9.14', 'MC', drop, (t, r) {
      t.r6Rules = [r6Rule(second: 'trial.V9')];
      r.value('R6', 'V6', '183.5');
    }, ['nj $r6/secondNotInRun @R6.V6']),
    RuleRow('R9.15', 'MC', drop, (t, r) {
      t.r6Rules = [r6Rule(side: const Undecided('trial.Q33'))];
      leak(r, '184.0', '183.5');
    }, ['nj $r6/trial.Q33 @R6.V6']),
    RuleRow('R9.16', 'MC', drop, (t, r) {
      t.v6Unit = const Known(FormatUnit.volts);
      leak(r, '184.0', '183.5');
    }, ['nj $r6/unitsDiffer @R6.V6']),
    RuleRow('R9.17', 'MC', drop, (t, r) {
      t.r6Rules = [r6Rule(second: 'trial.V1')];
      r.value('R6', 'V6', '183.5');
      r.value('R1', 'V1', '45', cell: 1);
    }, ['nj $r6/cellsDoNotPair @R6.V6']),
  ]);
}

/// One test per row of a decision table.
void runTable(String title, List<RuleRow> rows) => group(title, () {
  for (final row in rows) {
    test(rowTitle(row), () => runRow(row));
  }
});
