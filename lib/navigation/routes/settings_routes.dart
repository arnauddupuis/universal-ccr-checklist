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

import 'package:material_ui/material_ui.dart';

import '../../ui/about/application_about_screen.dart';
import '../../ui/levels/levels_screen.dart';
import '../../ui/settings/settings_screen.dart';
import '../app_screen.dart';
import '../route_arguments.dart';

/// The routes of the settings, of the editor of the levels and of the About
/// screen of the application: task H owns this file.
abstract final class SettingsRoutes {
  /// The settings (no arguments).
  static const String settings = '/settings';

  /// The editor of the levels of the cell types ([LevelsRoute]).
  static const String levels = '/settings/levels';

  /// The About screen of the application, opened from the last row of the
  /// settings (no arguments). Arnaud's answer to question U11: the copyright
  /// notice appears on "the About screen" and in a NOTICE file.
  static const String about = '/settings/about';

  /// The screens of these routes, by name.
  static final Map<String, AppScreen<Object?>> screens = {
    settings: AppScreen<Null>((context, _) => settingsRoute()),
    levels: AppScreen<LevelsRoute>(
      (context, route) => levelsRoute(levelId: route.levelId),
    ),
    about: AppScreen<Null>((context, _) => const ApplicationAboutScreen()),
  };

  /// Opens the editor of the levels, at the level [levelId] when it is
  /// given.
  static Future<void> openLevels(BuildContext context, {int? levelId}) =>
      Navigator.of(context)
          .pushNamed<void>(levels, arguments: LevelsRoute(levelId: levelId));

  /// Opens the About screen of the application.
  static Future<void> openAbout(BuildContext context) =>
      Navigator.of(context).pushNamed<void>(about);
}
