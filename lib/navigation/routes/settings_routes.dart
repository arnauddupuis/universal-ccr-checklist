import 'package:material_ui/material_ui.dart';

import '../../ui/levels/levels_screen.dart';
import '../../ui/settings/settings_screen.dart';
import '../app_screen.dart';
import '../route_arguments.dart';

/// The routes of the settings and of the editor of the levels: task H owns
/// this file.
abstract final class SettingsRoutes {
  /// The settings (no arguments).
  static const String settings = '/settings';

  /// The editor of the levels of the cell types ([LevelsRoute]).
  static const String levels = '/settings/levels';

  /// The screens of these routes, by name.
  static final Map<String, AppScreen<Object?>> screens = {
    settings: AppScreen<Null>((context, _) => settingsRoute()),
    levels: AppScreen<LevelsRoute>(
      (context, route) => levelsRoute(levelId: route.levelId),
    ),
  };

  /// Opens the editor of the levels, at the level [levelId] when it is
  /// given.
  static Future<void> openLevels(BuildContext context, {int? levelId}) =>
      Navigator.of(context)
          .pushNamed<void>(levels, arguments: LevelsRoute(levelId: levelId));
}
