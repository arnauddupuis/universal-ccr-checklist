import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/settings/settings_store.dart';
import 'package:universal_ccr_checklist/navigation/app_navigation.dart';
import 'package:universal_ccr_checklist/ui/disclaimer/disclaimer_gate.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';

import '../support/app_fixtures.dart';

void main() {
  test('the home screen is the only screen of the shell', () {
    expect(AppNavigation.screens.keys, [AppRoutes.home]);
  });

  test('a name that is not a screen gives no route', () {
    // Test fixture: a name no screen has.
    expect(
      AppNavigation.onGenerateRoute(const RouteSettings(name: '/fixture')),
      isNull,
    );
  });

  test('the application starts on the home screen alone, whatever the '
      'platform asks', () {
    // Test fixture: a route a platform could ask for.
    final routes = AppNavigation.onGenerateInitialRoutes('/fixture/deep/link');
    expect(routes, hasLength(1));
    expect(routes.single.settings.name, AppRoutes.home);
  });

  testWidgets('every screen is built behind the disclaimer', (tester) async {
    await startApp(
      tester,
      InMemorySettingsStore({SettingKey.disclaimerDoNotShowAgain: true}),
    );
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(
      find.ancestor(
        of: find.byType(HomeScreen),
        matching: find.byType(DisclaimerGate),
      ),
      findsOneWidget,
    );
    // A screen opened by name is behind its own gate too.
    tester
        .state<NavigatorState>(find.byType(Navigator))
        .pushNamed(AppRoutes.home);
    await tester.pumpAndSettle();
    expect(find.byType(DisclaimerGate, skipOffstage: false), findsNWidgets(2));
  });

  testWidgets('back on the home screen leaves the application to the system', (
    tester,
  ) async {
    await startApp(
      tester,
      InMemorySettingsStore({SettingKey.disclaimerDoNotShowAgain: true}),
    );
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    expect(navigator.canPop(), isFalse);
  });
}
