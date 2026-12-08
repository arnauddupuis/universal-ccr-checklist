import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/settings/shell_settings.dart';
import '../ui/common/timer_alerts.dart';
import '../ui/disclaimer/disclaimer_view_model.dart';
import 'app_navigation.dart';
import 'route_arguments.dart';
import 'routes/run_routes.dart';

/// How the entry points of the application open a run and the history of a
/// unit (task E of the trip build): the opening of a run that never puts a
/// second screen of a run on the one already on top, the runner of the
/// touches on the alerts of the timers, and the route of the history of a
/// unit.
///
/// Every run is opened through `RunRoutes.openRun` (decision D65 (d)), which
/// task G changes so that a screen of that run already in the navigator
/// comes back on top. Until then `openRun` pushes: [openRunUnlessOnTop] never
/// calls it for a run whose screen is already the route on top, so that the
/// opening at the start of the process and the touch that launched the
/// application give ONE screen of the run.

/// Whether the application is shown: the disclaimer accepted and the theme
/// and the language read, as the `DisclaimerGate` decides (REQUIREMENTS.md,
/// line 11: an "Accept" button "blocks the application until it is
/// accepted"). A run is opened at start only then, never under the
/// disclaimer.
bool applicationShown(DisclaimerViewModel disclaimer, ShellSettings shell) =>
    disclaimer.status == DisclaimerStatus.accepted && shell.loaded;

/// Opens the screen of the run of [route] on [navigator], through
/// `RunRoutes.openRun`, unless the route on top is already the screen of
/// that run: then nothing is opened. True when it was opened.
bool openRunUnlessOnTop(NavigatorState navigator, RunRoute route) {
  Route<dynamic>? top;
  // Reads the route on top: a predicate that holds at once pops nothing.
  navigator.popUntil((r) {
    top = r;
    return true;
  });
  final shown = top?.settings;
  if (shown != null &&
      shown.name == RunRoutes.run &&
      shown.arguments is RunRoute &&
      (shown.arguments! as RunRoute).runId == route.runId) {
    return false;
  }
  unawaited(
    RunRoutes.openRun(
      navigator.context,
      route.runId,
      focusStepKey: route.focusStepKey,
    ),
  );
  return true;
}

/// The routes that the entry points open and that no other route file of
/// `main` gives yet.
abstract final class EntryRoutes {
  /// The history of a unit ([UnitRoute]): the route that task H registers
  /// in `history_routes.dart` (map of M7, W6 and E.6). Until it is there,
  /// the navigator gives the home screen in its place, with a warning in
  /// the log (`AppNavigation.onUnknownRoute`).
  static const String unitHistory = '/unit/history';

  /// Opens the past checklists of the unit [unitId] (REQUIREMENTS.md, line
  /// 178: "List past checklists").
  static Future<void> openUnitHistory(BuildContext context, int unitId) =>
      Navigator.of(context)
          .pushNamed<void>(unitHistory, arguments: UnitRoute(unitId));
}

/// Opens the run of each touch on the alert of a timer
/// ([TimerAlertTouches.runsTouched]; decisions D62 (e), D65 (e)): ONE
/// listener for the life of the application, in the manner of the runner of
/// the cell reminders (`CellRemindersRunner`). It listens from its start, so
/// that the touch that launched the application is received (the
/// implementation keeps it for the first listener), and opens each run
/// touched, in order, through [openRunUnlessOnTop], after the first frame
/// and once the application is shown ([applicationShown]): never under the
/// disclaimer, and never a second screen of the run already on top.
///
/// It sits in the `builder` of `MaterialApp`, ABOVE the gate of the
/// disclaimer, like the runner of the cell reminders; what it opens goes in
/// the navigator, under the gate.
class RunAlertTouchesRunner extends StatefulWidget {
  /// The runner above [child].
  const RunAlertTouchesRunner({super.key, required this.child});

  /// What it shows: the gate of the disclaimer and the navigator.
  final Widget child;

  @override
  State<RunAlertTouchesRunner> createState() => _RunAlertTouchesRunnerState();
}

class _RunAlertTouchesRunnerState extends State<RunAlertTouchesRunner> {
  /// The runs touched that are not open yet, in the order of the touches.
  final List<RunRoute> _touched = [];

  StreamSubscription<RunRoute>? _touches;
  late final DisclaimerViewModel _disclaimer;
  late final ShellSettings _shell;

  /// Whether the first frame of the runner has been drawn.
  bool _framed = false;

  /// Whether a frame is asked to open the runs of [_touched].
  bool _asked = false;

  @override
  void initState() {
    super.initState();
    _disclaimer = context.read<DisclaimerViewModel>()..addListener(_later);
    _shell = context.read<ShellSettings>()..addListener(_later);
    // Listened to ONCE, for the life of the runner: never from a build
    // (the review of task A, "FOR THE NEXT WAVE").
    _touches = context.read<TimerAlertTouches>().runsTouched.listen((route) {
      _touched.add(route);
      _later();
    });
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _framed = true;
      _open();
    });
  }

  @override
  void dispose() {
    _disclaimer.removeListener(_later);
    _shell.removeListener(_later);
    // Not awaited: nothing waits for the end of the listening.
    unawaited(_touches?.cancel());
    super.dispose();
  }

  /// Opens the runs touched after the next frame, never in the middle of a
  /// build or of a change of the settings.
  void _later() {
    if (!_framed || _asked || !mounted) return;
    _asked = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _asked = false;
      _open();
    });
    SchedulerBinding.instance.scheduleFrame();
  }

  void _open() {
    if (!mounted || _touched.isEmpty) return;
    if (!applicationShown(_disclaimer, _shell)) return;
    final navigator = context.read<AppNavigator>().key.currentState;
    if (navigator == null) {
      _later();
      return;
    }
    while (_touched.isNotEmpty) {
      openRunUnlessOnTop(navigator, _touched.removeAt(0));
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
