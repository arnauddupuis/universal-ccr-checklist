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

ToleranceLimit v4Limit(Decided<bool> distanceRaises) => ToleranceLimit(
  level: const Known(WarningLevel.critical),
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
    RuleRow('R5.1', 'FIELD-04', field04, (t, r) {
      t.v3Limits = [
        v3Limit(side: q23, numberRaises: const Undecided('trial.Q23')),
      ];
      v3(r, '6.0');
    }, ['nj trial.V3#limits[0]/trial.Q23 @R3.V3 B1']),
    RuleRow('R5.2', 'FIELD-04', field04, (t, r) {
      t.v3Limits = [
        v3Limit(side: q23, numberRaises: const Undecided('trial.Q23')),
      ];
      v3(r, '7.0');
    }, ['nj trial.V3#limits[0]/trial.Q23 @R3.V3 B1']),
    RuleRow('R5.3', 'FIELD-04', field04, (t, r) {
      t.v3Limits = [
        v3Limit(side: q23, numberRaises: const Undecided('trial.Q23')),
      ];
      v3(r, null);
    }, []),
    RuleRow('R5.4', 'FIELD-04', field04, (t, r) {
      t.v3Limits = [v3Limit(numberRaises: const Undecided('trial.Q24'))];
      v3(r, '6.0');
    }, ['nj trial.V3#limits[0]/trial.Q24 raise @R3.V3 B1']),
    RuleRow('R5.5', 'FIELD-04', field04, (t, r) {
      t.v3Limits = [v3Limit(numberRaises: const Undecided('trial.Q24'))];
      v3(r, '6.35');
    }, ['nj trial.V3#limits[0]/trial.Q24 @R3.V3 B1']),
    RuleRow('R5.6', 'FIELD-04', field04, (t, r) {
      t.v3Limits = [v3Limit(numberRaises: const Undecided('trial.Q24'))];
      v3(r, '6.4');
    }, ['nj trial.V3#limits[0]/trial.Q24 @R3.V3 B1']),
    RuleRow('R5.7', 'FIELD-04', field04, (t, r) {
      t.v3Limits = [v3Limit(level: const Undecided('trial.Q25'))];
      v3(r, '6.0');
    }, ['nj trial.V3#limits[0]/trial.Q25 raise @R3.V3 B1']),
    RuleRow('R5.8', 'FIELD-04', field04, (t, r) {
      t.v3Limits = [v3Limit(level: const Undecided('trial.Q25'))];
      v3(r, '6.4');
    }, ['nj trial.V3#limits[0]/trial.Q25 @R3.V3 B1']),
    RuleRow('R5.9', 'FIELD-04', field04, (t, r) {
      t.v3Limits = [v3Limit(number: const Undecided('trial.Q26'))];
      v3(r, '6.4');
    }, ['nj trial.V3#limits[0]/trial.Q26 @R3.V3 B1']),
    RuleRow('R5.10', 'FIELD-04', field04, (t, r) {
      t.v3Limits = [v3Limit(unit: const Undecided('trial.Q27'))];
      v3(r, '6.0');
    }, ['nj trial.V3#limits[0]/trial.Q27 @R3.V3 B1']),
    RuleRow('R5.11', 'FIELD-04', field04, (t, r) {
      t.v3Limits = [const UndecidedLimit('trial.Q28')];
      v3(r, '6.0');
    }, ['nj trial.V3#limits[0]/trial.Q28 @R3.V3 B1']),
    RuleRow('R5.12', 'FIELD-04', field04, (t, r) {
      t.v4Limits = [v4Limit(const Undecided('trial.Q29'))];
      r.value('R4', 'V4', '8.6');
    }, ['nj trial.V4#limits[0]/trial.Q29 @R4.V4']),
    RuleRow('R5.13', 'FIELD-04', field04, (t, r) {
      t.v4Limits = [v4Limit(const Undecided('trial.Q29'))];
      r.value('R4', 'V4', '8.61');
    }, ['nj trial.V4#limits[0]/trial.Q29 raise @R4.V4']),
    RuleRow('R5.14', 'FIELD-04', field04, (t, r) {
      t.r3Values = const Undecided('trial.Q30');
      v3(r, '6.0');
    }, []),
    RuleRow('R5.15', 'FIELD-04', field04, (t, r) {
      t.r7LimitsWithoutValue = [
        const UndecidedLimit('trial.Q31', printed: '(should hold)'),
      ];
    }, ['nj trial.R7#limitsWithoutValue[0]/trial.Q31 @R7']),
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
        v3(r, '6.0');
      },
      [
        'warning/valueLimit/trial.V3#limits[1] @R3.V3 B1',
        'nj trial.V3#limits[0]/trial.Q24 raise @R3.V3 B1',
      ],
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
    ),
  ]);
}

/// One test per row of a decision table.
void runTable(String title, List<RuleRow> rows) => group(title, () {
  for (final row in rows) {
    test(rowTitle(row), () => runRow(row));
  }
});
