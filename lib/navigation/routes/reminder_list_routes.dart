import 'package:material_ui/material_ui.dart';

import '../../ui/reminder_lists/reminder_list_screen.dart';
import '../app_screen.dart';
import '../route_arguments.dart';

/// The route of the screen of a reminder list (REQUIREMENTS.md, line 100:
/// "it can be shown at any time from the unit"; decision D90 (a)). The
/// rows of the reminder lists on the screen of a unit open it with
/// [openReminderList].
abstract final class ReminderListRoutes {
  /// The screen of a reminder list ([ReminderListRoute]).
  static const String reminderList = '/list/reminder';

  /// The screens of these routes, by name.
  static final Map<String, AppScreen<Object?>> screens = {
    reminderList: AppScreen<ReminderListRoute>(
      (context, route) => ReminderListScreen(
        definitionId: route.definitionId,
        unitId: route.unitId,
      ),
    ),
  };

  /// Opens the reminder list of the stored definition [definitionId], as
  /// the unit [unitId] sees it.
  static Future<void> openReminderList(
    BuildContext context, {
    required int definitionId,
    required int unitId,
  }) => Navigator.of(context).pushNamed<void>(
    reminderList,
    arguments: ReminderListRoute(definitionId, unitId),
  );
}
