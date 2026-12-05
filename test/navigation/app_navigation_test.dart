import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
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

  testWidgets('the whole navigator is behind the one disclaimer gate', (
    tester,
  ) async {
    await startApp(tester, storeWithDisclaimerSkipped());
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(
      find.ancestor(
        of: find.byType(Navigator),
        matching: find.byType(DisclaimerGate),
      ),
      findsOneWidget,
    );
    // A screen opened by name, or a route pushed directly, is under the
    // same gate, with no gate of its own.
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    unawaited(navigator.pushNamed(AppRoutes.home));
    unawaited(
      navigator.push(
        MaterialPageRoute<void>(builder: (context) => const HomeScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen, skipOffstage: false), findsNWidgets(3));
    expect(find.byType(DisclaimerGate, skipOffstage: false), findsOneWidget);
  });

  testWidgets('back on the home screen leaves the application to the system', (
    tester,
  ) async {
    await startApp(tester, storeWithDisclaimerSkipped());
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    expect(navigator.canPop(), isFalse);
  });
}
