import 'package:material_ui/material_ui.dart';

import '../../ui/about/about_screen.dart';
import '../app_screen.dart';
import '../route_arguments.dart';

/// The route of the "About" tab of a list (REQUIREMENTS.md, line 223: "The
/// version is only shown in an "About" or "Info" tab of the checklist. That
/// tab also names the manufacturer's document and revision the checklist was
/// made from."; decision D86 (c)). The row of a list on the home screen
/// opens it with [openAbout].
abstract final class AboutRoutes {
  /// The "About" tab of a list ([AboutRoute]).
  static const String about = '/list/about';

  /// The screens of these routes, by name.
  static final Map<String, AppScreen<Object?>> screens = {
    about: AppScreen<AboutRoute>(
      (context, route) => AboutScreen(definitionId: route.definitionId),
    ),
  };

  /// Opens the "About" tab of the list of the stored definition
  /// [definitionId].
  static Future<void> openAbout(BuildContext context, int definitionId) =>
      Navigator.of(context)
          .pushNamed<void>(about, arguments: AboutRoute(definitionId));
}
