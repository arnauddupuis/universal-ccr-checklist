import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../startup/application_data.dart';
import '../../ui/run/run_access.dart';
import '../../ui/run/run_screen.dart';
import '../app_screen.dart';
import '../route_arguments.dart';

/// The routes of a run (task S of the trip build).
///
/// The screens open each other with the helpers below, never with a name
/// written in a screen. The screen of a run reads it again on each change
/// and keeps no number across a cancel (decision D48 (d)).
abstract final class RunRoutes {
  /// The screen of a run ([RunRoute]).
  static const String run = '/run';

  /// The screens of these routes, by name. The parts of the timers and of
  /// the worksheets are the plain ones until task G changes this line.
  static final Map<String, AppScreen<Object?>> screens = {
    run: AppScreen<RunRoute>(
      (context, route) => RunScreen(
        runId: route.runId,
        focusStepKey: route.focusStepKey,
        runs: runsSourceOf(context.read<DiverData>()),
      ),
    ),
  };

  /// Opens the screen of the run [runId], at the row [focusStepKey] when it
  /// is given.
  static Future<void> openRun(
    BuildContext context,
    int runId, {
    String? focusStepKey,
  }) => Navigator.of(context).pushNamed<void>(
    run,
    arguments: RunRoute(runId, focusStepKey: focusStepKey),
  );
}
