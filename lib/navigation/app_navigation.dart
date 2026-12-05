import 'package:material_ui/material_ui.dart';

import '../ui/disclaimer/disclaimer_gate.dart';
import '../ui/home/home_screen.dart';

/// The names of the screens of the application.
///
/// To add a screen: add its name here, add it to [AppNavigation.screens],
/// and open it with `Navigator.of(context).pushNamed(AppRoutes.name)`.
abstract final class AppRoutes {
  /// The home screen, the first and only screen at start.
  static const String home = '/';
}

/// The navigation of the application: the table of its screens, and the
/// rule that every screen is behind the disclaimer.
///
/// It is given to `MaterialApp` as `onGenerateRoute` and
/// `onGenerateInitialRoutes`. Each screen is built inside a
/// [DisclaimerGate], so that none can be reached, by a push or by a route
/// the platform asks for, before the disclaimer is accepted (REQUIREMENTS.md,
/// line 11: an "Accept" button "blocks the application until it is
/// accepted"). The application always starts on [AppRoutes.home] alone,
/// whatever initial route the platform gives.
///
/// Back is handled by the `Navigator` of `MaterialApp`, with `PopScope`
/// where a screen must refuse it, never `WillPopScope` (rule R8.15 of
/// `docs/step-5/research/uiux.md`).
abstract final class AppNavigation {
  /// The screens of the application, by name.
  static final Map<String, WidgetBuilder> screens = <String, WidgetBuilder>{
    AppRoutes.home: (context) => const HomeScreen(),
  };

  /// Builds the route of the screen named in [settings], behind the
  /// disclaimer; returns null for a name that is not in [screens], so that
  /// the `Navigator` reports it.
  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    final screen = screens[settings.name];
    if (screen == null) {
      return null;
    }
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (context) => DisclaimerGate(child: screen(context)),
    );
  }

  /// The routes the application starts with: the home screen alone. The
  /// initial route asked by the platform is not used, so that nothing is
  /// stacked under or over the disclaimer at start.
  static List<Route<dynamic>> onGenerateInitialRoutes(String initialRoute) =>
      <Route<dynamic>>[
        onGenerateRoute(const RouteSettings(name: AppRoutes.home))!,
      ];
}
