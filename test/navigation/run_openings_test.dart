// The opening of a run by a touch on the alert of a timer (decisions D62
// (e), D65 (e); task E of the trip build): ONE listener of
// TimerAlertTouches.runsTouched for the life of the application
// (lib/navigation/run_openings.dart, RunAlertTouchesRunner, placed in
// lib/app.dart), which opens each run touched through RunRoutes.openRun,
// after the first frame and once the disclaimer is accepted, and never puts
// a second screen of a run on the one already on top: the touch that
// launched the application and the opening of the run in progress at the
// start of the process give ONE screen. The touch as the phone gives it,
// through the start-up, is in test/startup/timer_alerts_wiring_test.dart.
//
// Engineering of the frame; no requirement of REQUIREMENTS.md is proven
// here. Every value is a TEST FIXTURE.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart'
    show RunHead;
import 'package:universal_ccr_checklist/navigation/route_arguments.dart';
import 'package:universal_ccr_checklist/navigation/routes/run_routes.dart';
import 'package:universal_ccr_checklist/ui/common/timer_alerts.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';
import 'package:universal_ccr_checklist/ui/run/run_screen.dart';

import '../support/app_fixtures.dart';
import '../support/home_fixtures.dart';

/// TEST FIXTURE: the touches on the alerts of the timers, played by the
/// test, as the interface says: one listener at a time, and a touch that
/// comes while nothing listens is kept for the next listener.
class _Touches implements TimerAlertTouches {
  final StreamController<RunRoute> _touched =
      StreamController<RunRoute>.broadcast();
  final List<RunRoute> _unheard = [];

  /// How many times [runsTouched] was asked.
  int asked = 0;

  /// The diver touches the alert of a timer of [route].
  void touch(RunRoute route) {
    if (_touched.hasListener) {
      _touched.add(route);
    } else {
      _unheard.add(route);
    }
  }

  @override
  Stream<RunRoute> get runsTouched {
    asked++;
    late final StreamController<RunRoute> out;
    StreamSubscription<RunRoute>? inner;
    out = StreamController<RunRoute>(
      onListen: () {
        _unheard.forEach(out.add);
        _unheard.clear();
        inner = _touched.stream.listen(out.add);
      },
      onCancel: () => inner?.cancel(),
    );
    return out.stream;
  }
}

/// TEST FIXTURE: the moment of the clock, an invented day.
DateTime _now() => DateTime(2026, 12, 7, 10);

NavigatorState _navigator(WidgetTester tester) =>
    tester.state<NavigatorState>(find.byType(Navigator).first);

RouteSettings _top(WidgetTester tester) {
  Route<dynamic>? top;
  _navigator(tester).popUntil((r) {
    top = r;
    return true;
  });
  return top!.settings;
}

int _runScreens(WidgetTester tester) =>
    find.byType(RunScreen, skipOffstage: false).evaluate().length;

Future<void> _start(
  WidgetTester tester,
  _Touches touches, {
  RunHead? running,
  InMemorySettingsStore? store,
}) => startApp(
  tester,
  store ?? storeWithDisclaimerSkipped(),
  data: fixtureHomeRunData(runs: fixtureHomeRuns(running: running)),
  clock: _now,
  timerAlertTouches: touches,
);

void main() {
  testWidgets('a touch opens its run, at the row of the alert, on top of '
      'the home screen; back comes home', (tester) async {
    final touches = _Touches();
    await _start(tester, touches);
    expect(_runScreens(tester), 0);
    touches.touch(const RunRoute(41, focusStepKey: 'fixture.R7'));
    await tester.pumpAndSettle();
    expect(_runScreens(tester), 1);
    expect(_top(tester).name, RunRoutes.run);
    expect(
      _top(tester).arguments,
      const RunRoute(41, focusStepKey: 'fixture.R7'),
    );
    _navigator(tester).pop();
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('a touch of the run already on top opens nothing more', (
    tester,
  ) async {
    final touches = _Touches();
    await _start(tester, touches);
    touches.touch(const RunRoute(41));
    await tester.pumpAndSettle();
    touches
      ..touch(const RunRoute(41))
      ..touch(const RunRoute(41, focusStepKey: 'fixture.R7'));
    await tester.pumpAndSettle();
    expect(_runScreens(tester), 1);
  });

  testWidgets('NEVER TWO SCREENS OF ONE RUN: the touch that launched the '
      'application (kept until the runner listens) and the opening of the '
      'run in progress at the start of the process give one screen', (
    tester,
  ) async {
    final running = fixtureRunning();
    final touches = _Touches()..touch(RunRoute(running.runId));
    await _start(tester, touches, running: running);
    expect(_runScreens(tester), 1);
    expect(_top(tester).arguments, RunRoute(running.runId));
  });

  testWidgets('the same when the touch comes after the opening at start', (
    tester,
  ) async {
    final running = fixtureRunning();
    final touches = _Touches();
    await _start(tester, touches, running: running);
    expect(_runScreens(tester), 1);
    touches.touch(RunRoute(running.runId));
    await tester.pumpAndSettle();
    expect(_runScreens(tester), 1);
  });

  testWidgets('never under the disclaimer: a touch that launched the '
      'application opens its run once the disclaimer is accepted', (
    tester,
  ) async {
    final touches = _Touches()..touch(const RunRoute(41));
    await _start(tester, touches, store: InMemorySettingsStore());
    expect(_runScreens(tester), 0);
    await tapAccept(tester);
    expect(_runScreens(tester), 1);
    expect(_top(tester).arguments, const RunRoute(41));
  });

  testWidgets('the touches are listened to ONCE for the life of the '
      'application, never from a build', (tester) async {
    final touches = _Touches();
    await _start(tester, touches);
    // Builds again: a change of the theme of the phone and of its text.
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await tester.pumpAndSettle();
    touches.touch(const RunRoute(41));
    await tester.pumpAndSettle();
    expect(touches.asked, 1);
    expect(_runScreens(tester), 1);
  });
}
