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
    RuleRow('R6.1', 'FIELD-04', field04, (t, r) {
      t.v3Limits = [withHardware(withO1)];
      r.options = {'trial.O1'};
      v3(r, '6.0');
    }, ['warning/valueLimit/trial.V3#limits[0] @R3.V3 B1']),
    RuleRow('R6.2', 'FIELD-04', field04, (t, r) {
      t.v3Limits = [withHardware(withO1)];
      v3(r, '6.0');
    }, []),
    RuleRow('R6.3', 'FIELD-04', field04, (t, r) {
      t.v3Limits = [withHardware(withoutO1)];
      r.options = {'trial.O1'};
      v3(r, '6.0');
    }, []),
    RuleRow('R6.4', 'FIELD-04', field04, (t, r) {
      t.v3Limits = [withHardware(const Undecided('trial.Q32'))];
      v3(r, '6.0');
    }, ['nj trial.V3#limits[0]/trial.Q32 @R3.V3 B1']),
    RuleRow('R6.5', 'FIELD-04', field04, (t, r) {
      t.v3Limits = [withHardware(const Undecided('trial.Q32'))];
      v3(r, '6.4');
    }, ['nj trial.V3#limits[0]/trial.Q32 @R3.V3 B1']),
    RuleRow('R6.6', 'FIELD-04', field04, (t, r) {
      t.r3Hardware = const Undecided('trial.Q36');
      v3(r, '6.0');
    }, ['warning/valueLimit/trial.V3#limits[0] @R3.V3 B1']),
    RuleRow('R6.7', 'FIELD-04', field04, (t, r) {
      t.r5Hardware = const Known(OptionHardware('trial.O1', present: true));
      r.value('R5', 'V5', '184.0');
      r.value('R6', 'V6', '183.5');
    }, []),
  ]);
}

/// One test per row of a decision table.
void runTable(String title, List<RuleRow> rows) => group(title, () {
  for (final row in rows) {
    test(rowTitle(row), () => runRow(row));
  }
});
