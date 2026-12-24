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

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/log/app_log.dart';
import 'app_screen.dart';
import 'route_arguments.dart';
import 'routes/about_routes.dart';
import 'routes/history_routes.dart';
import 'routes/home_routes.dart';
import 'routes/reminder_list_routes.dart';
import 'routes/run_closing_routes.dart';
import 'routes/run_routes.dart';
import 'routes/settings_routes.dart';
import 'routes/units_routes.dart';

/// The names of the screens that the frame of the application knows. The
/// names of each area are in its own route file (`routes/`), which the
/// table of [AppNavigation.screens] merges.
abstract final class AppRoutes {
  /// The home screen, the first screen at start.
  static const String home = HomeRoutes.home;
}

/// The navigation of the application: the table of its screens.
///
/// It is given to `MaterialApp` as `onGenerateRoute`, `onUnknownRoute` and
/// `onGenerateInitialRoutes`. The disclaimer is not a concern of the routes:
/// the `DisclaimerGate` sits above the whole navigator (`MaterialApp.builder`),
/// so that no route, however it is pushed, is shown before the disclaimer is
/// accepted (REQUIREMENTS.md, line 11: an "Accept" button "blocks the
/// application until it is accepted"; decision D9). The application always
/// starts on [AppRoutes.home] alone, whatever initial route the platform
/// gives.
///
/// Each area owns one route file that this table merges: `home_routes.dart`
/// (task G), `settings_routes.dart` (task H), `units_routes.dart` (task I).
/// A route file gives the names of its routes and a map from each name to
/// its [AppScreen]; the arguments of a route are a class of
/// `route_arguments.dart`, never a string or a map. Screens open each other
/// with the helpers below, never with a name written in a screen.
///
/// Back is handled by the `Navigator` of `MaterialApp`, with `PopScope`
/// where a screen must refuse it, never `WillPopScope` (rule R8.15 of
/// `docs/step-5/research/uiux.md`).
abstract final class AppNavigation {
  /// The screens of the application, by name: the union of the route files.
  /// A name given by two files fails at the first use of the table.
  static final Map<String, AppScreen<Object?>> screens = _merge([
    HomeRoutes.screens,
    SettingsRoutes.screens,
    UnitsRoutes.screens,
    RunRoutes.screens,
    HistoryRoutes.screens,
    RunClosingRoutes.screens,
    AboutRoutes.screens,
    ReminderListRoutes.screens,
  ]);

  static Map<String, AppScreen<Object?>> _merge(
    List<Map<String, AppScreen<Object?>>> files,
  ) {
    final all = <String, AppScreen<Object?>>{};
    for (final file in files) {
      for (final MapEntry(:key, :value) in file.entries) {
        if (all.containsKey(key)) {
          throw StateError('The route $key is given twice');
        }
        all[key] = value;
      }
    }
    return Map.unmodifiable(all);
  }

  /// Builds the route of the screen named in [settings]; returns null for a
  /// name that is not in [screens], and for arguments that are not those of
  /// its screen: a screen is never built with wrong arguments, and the
  /// `Navigator` then asks [onUnknownRoute].
  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    final screen = screens[settings.name];
    if (screen == null || !screen.accepts(settings.arguments)) {
      return null;
    }
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (context) => screen.build(context, settings.arguments),
    );
  }

  /// The route of a name that is not in [screens], or of arguments that are
  /// not those of its screen: the home screen, so that a mistake of a
  /// caller is harmless in a release, with no exception at the caller and
  /// no screen built with wrong arguments. Its settings are those asked, so
  /// that a debugger sees what was asked. It logs ONE warning when it is
  /// shown: [unknownRouteWarning] and the name of the route
  /// ([loggedRouteName]), never its arguments (decision D53 (i)).
  static Route<dynamic> onUnknownRoute(RouteSettings settings) =>
      MaterialPageRoute<void>(
        settings: settings,
        builder: (context) => _UnknownRoute(name: settings.name),
      );

  /// The fixed sentence that the log gets when [onUnknownRoute] shows the
  /// home screen, followed by the name of the route.
  static const String unknownRouteWarning =
      'No screen for this route, or not with these arguments: the home '
      'screen is shown. Route:';

  /// The name of a route as the log writes it: a name of the route files is
  /// written as it is; anything else that a name holds (it can come from
  /// outside the application) is replaced by `_`, and a name longer than
  /// 80 characters is cut, so that a line of the log stays a line.
  static String loggedRouteName(String? name) {
    if (name == null) return '(none)';
    final kept = name.replaceAll(RegExp(r'[^A-Za-z0-9/_.\-]'), '_');
    return kept.length > 80 ? '${kept.substring(0, 80)}...' : kept;
  }

  /// The routes the application starts with: the home screen alone. The
  /// initial route asked by the platform is not used, so that the
  /// application always starts on the same screen.
  static List<Route<dynamic>> onGenerateInitialRoutes(String initialRoute) =>
      <Route<dynamic>>[
        onGenerateRoute(const RouteSettings(name: AppRoutes.home))!,
      ];

  /// Opens the settings.
  static Future<void> openSettings(BuildContext context) =>
      Navigator.of(context).pushNamed<void>(SettingsRoutes.settings);

  /// Opens the creation of a unit.
  static Future<void> openNewUnit(BuildContext context) =>
      Navigator.of(context).pushNamed<void>(UnitsRoutes.newUnit);

  /// Opens the screen of the unit [unitId].
  static Future<void> openUnit(BuildContext context, int unitId) =>
      Navigator.of(context)
          .pushNamed<void>(UnitsRoutes.unit, arguments: UnitRoute(unitId));
}

/// The home screen in place of a route that has none: logs its warning once,
/// when it is first built.
class _UnknownRoute extends StatefulWidget {
  const _UnknownRoute({required this.name});

  final String? name;

  @override
  State<_UnknownRoute> createState() => _UnknownRouteState();
}

class _UnknownRouteState extends State<_UnknownRoute> {
  @override
  void initState() {
    super.initState();
    context.read<AppLog>().log(
      LogLevel.warning,
      '${AppNavigation.unknownRouteWarning} '
      '${AppNavigation.loggedRouteName(widget.name)}',
    );
  }

  @override
  Widget build(BuildContext context) =>
      AppNavigation.screens[AppRoutes.home]!.build(context, null);
}

/// The navigator of the application, for the code that is not a screen and
/// has no `BuildContext` below it: wave 4 opens the unit of a cell when the
/// diver touches its notification (decisions D40 (l), D43 (ae)). It is
/// provided above `MaterialApp`, which takes its [key].
class AppNavigator {
  /// A navigator of its own: one for each start of the application.
  AppNavigator();

  /// The key of the navigator of `MaterialApp`.
  final GlobalKey<NavigatorState> key = GlobalKey<NavigatorState>();

  /// Opens the screen of the unit [unitId] ON TOP of what is shown, so that
  /// back comes back to it: a form or a dialog under the unit keeps what the
  /// diver typed and the outcome of a save that runs, since no route is
  /// removed (decisions D59 (e), D44 (z), D58 (d)). Does nothing when the
  /// route on top is already the screen of that unit. The unit is under the
  /// one disclaimer gate, like every route (decision D9): a touch while the
  /// disclaimer is shown is seen after "Accept". Returns false when there is
  /// no navigator yet: the caller tries again after the next frame; true
  /// once the unit is on top.
  ///
  /// The runner of the reminders (`CellRemindersRunner`) calls it with the
  /// unit of a touched notification (`CellReminders.unitsTouched`), after
  /// the first frame. A unit deleted meanwhile is said by the screen of the
  /// unit (decision D53 (h)).
  bool openUnitFromNotification(int unitId) {
    final navigator = key.currentState;
    if (navigator == null) return false;
    final arguments = UnitRoute(unitId);
    Route<dynamic>? top;
    // Reads the route on top: a predicate that holds at once pops nothing.
    navigator.popUntil((route) {
      top = route;
      return true;
    });
    if (top?.settings.name == UnitsRoutes.unit &&
        top?.settings.arguments == arguments) {
      return true;
    }
    unawaited(
      navigator.pushNamed<void>(UnitsRoutes.unit, arguments: arguments),
    );
    return true;
  }
}
