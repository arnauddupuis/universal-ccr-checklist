// What the rules read outside a run reaches the widget tree beside the data
// of the application (docs/step-7/rules.md, 2.9): milestone M4 reads it on
// the home screen with context.read<CellRulesData>(). The catalogue is the
// invented one of test/support/app_fixtures.dart.

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:universal_ccr_checklist/data/repositories/current_cell_types.dart';
import 'package:universal_ccr_checklist/startup/application_data.dart';
import 'package:universal_ccr_checklist/ui/disclaimer/disclaimer_gate.dart';

import '../support/app_fixtures.dart';

/// Test fixture: the invented data of the application, which also gives
/// the rules their file outside a run. It is never asked for it here.
class _DataWithRules extends FixedApplicationData implements CellRulesData {
  @override
  Future<CurrentCellTypes> currentCellTypes() =>
      throw UnimplementedError('not read by this test');
}

void main() {
  BuildContext below(WidgetTester tester) =>
      tester.element(find.byType(DisclaimerGate));

  testWidgets('the data of the rules outside a run is provided beside the '
      'data of the application', (tester) async {
    final data = _DataWithRules();
    await startApp(tester, InMemorySettingsStore(), data: data);
    final context = below(tester);
    expect(identical(context.read<CellRulesData>(), data), isTrue);
    expect(identical(context.read<ApplicationData>(), data), isTrue);
  });

  testWidgets('data that does not give it provides nothing for it', (
    tester,
  ) async {
    await startApp(tester, InMemorySettingsStore());
    expect(
      () => below(tester).read<CellRulesData>(),
      throwsA(isA<ProviderNotFoundException>()),
    );
  });
}
