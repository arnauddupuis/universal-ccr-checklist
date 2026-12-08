import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/time/clock.dart';
import '../../data/settings/settings_repository.dart';
import '../../startup/application_data.dart';
import '../../ui/common/timer_alerts.dart';
import '../../ui/run/parts/m6_run_row_parts.dart';
import '../../ui/run/run_places.dart';
import '../../ui/run/run_screen.dart';
import '../app_screen.dart';
import '../route_arguments.dart';

/// The routes of a run (task S of the trip build; joined by task G).
///
/// The screens open each other with the helpers below, never with a name
/// written in a screen. The screen of a run reads it again on each change
/// and keeps no number across a cancel (decision D48 (d)).
abstract final class RunRoutes {
  /// The screen of a run ([RunRoute]).
  static const String run = '/run';

  /// The screens of these routes, by name.
  static final Map<String, AppScreen<Object?>> screens = {
    run: AppScreen<RunRoute>(runScreenOf),
  };

  /// The screen of the run of [route]: the runs repository of the diver's
  /// data, the alerts of the frame, the places where a run was left kept in
  /// the settings of the phone (decision D65 (k): found again after the
  /// application was stopped), and the parts of milestone M6 (the timer
  /// of a timed step and the table of a worksheet) on the same alerts and
  /// the same clock [now] (the clock of the phone; a test gives its own).
  static Widget runScreenOf(
    BuildContext context,
    RunRoute route, {
    Now now = systemNow,
  }) {
    final alerts = context.read<TimerAlerts>();
    return RunScreen(
      runId: route.runId,
      focusStepKey: route.focusStepKey,
      runs: context.read<DiverData>().runs,
      places: SettingsRunPlaces(context.read<SettingsRepository>()),
      alerts: alerts,
      now: now,
      parts: M6RunRowParts(now: now, alerts: alerts),
    );
  }

  /// Opens the screen of the run [runId], at the row [focusStepKey] when it
  /// is given: the way every screen opens a run (the blockers of the final
  /// confirmation, "Continue" on the home screen, the touch of a timer
  /// alert), never a route pushed by hand.
  ///
  /// ONE screen per run (decision D65 (d)): when a screen of that run is
  /// already in the navigator, every route above it is removed and that
  /// SAME screen, with its state, its queue of writes and its holder of the
  /// "keep going" choices, is on top again, with the row asked brought into
  /// view; otherwise the screen is pushed. The future ends when the screen
  /// pushed is closed, or at once when the screen was brought back.
  static Future<void> openRun(
    BuildContext context,
    int runId, {
    String? focusStepKey,
  }) {
    final navigator = Navigator.of(context);
    if (ShownRunScreens.bringBack(
      navigator,
      runId,
      focusStepKey: focusStepKey,
    )) {
      return Future<void>.value();
    }
    return navigator.pushNamed<void>(
      run,
      arguments: RunRoute(runId, focusStepKey: focusStepKey),
    );
  }
}
