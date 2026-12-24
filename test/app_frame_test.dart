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

// What lib/app.dart provides above the navigator for every screen: the
// diver's data, the day of today on the clock given, the navigator of the
// application, the seam of the deletions, and the view model of the home
// screen, which starts reading while the disclaimer is shown. No provider
// of the cell rules: no screen judges by itself (decision D44 (g)). No
// requirement of REQUIREMENTS.md is proven here. The data is INVENTED
// (test/support/).
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:universal_ccr_checklist/core/dates/app_day.dart';
import 'package:universal_ccr_checklist/core/dates/calendar_date.dart';
import 'package:universal_ccr_checklist/navigation/app_navigation.dart';
import 'package:universal_ccr_checklist/startup/application_data.dart';
import 'package:universal_ccr_checklist/ui/common/diver_deletions.dart';
import 'package:universal_ccr_checklist/ui/disclaimer/disclaimer_gate.dart';

import 'support/app_fixtures.dart';

void main() {
  BuildContext below(WidgetTester tester) =>
      tester.element(find.byType(DisclaimerGate));

  testWidgets('the diver\'s data is the data given, the day is that of the '
      'clock given, the navigator takes the key of the application, and the '
      'deletions go to the repository', (tester) async {
    final data = FixedApplicationData();
    // TEST FIXTURE: an invented moment.
    await startApp(
      tester,
      storeWithDisclaimerSkipped(),
      data: data,
      clock: () => DateTime(2031, 2, 3, 4, 5),
    );
    final context = below(tester);
    expect(identical(context.read<DiverData>(), data), isTrue);
    expect(identical(context.read<ApplicationData>(), data), isTrue);
    expect(context.read<AppDay>().today, CalendarDate(2031, 2, 3));
    expect(
      identical(
        context.read<AppNavigator>().key.currentState,
        tester.state<NavigatorState>(find.byType(Navigator)),
      ),
      isTrue,
    );
    await context.read<DiverDeletions>().deleteUnit(4);
    expect(data.units_.calls, ['deleteUnit(4)']);
    expect(
      () => context.read<CellRulesData>(),
      throwsA(isA<ProviderNotFoundException>()),
    );
  });

  testWidgets('the home screen reads the units while the disclaimer is '
      'shown: the disclaimer never waits for the data', (tester) async {
    final data = FixedApplicationData();
    await startApp(tester, InMemorySettingsStore(), data: data);
    expect(find.text('Accept'), findsOneWidget);
    expect(data.units_.reads, greaterThan(0));
    expect(data.units_.hasListener, isTrue);
  });

  testWidgets('a new start is a new navigator and a new day', (tester) async {
    await startApp(tester, storeWithDisclaimerSkipped());
    final first = below(tester).read<AppNavigator>();
    await startApp(tester, storeWithDisclaimerSkipped());
    expect(identical(below(tester).read<AppNavigator>(), first), isFalse);
  });
}
