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

// The opening of a run by a touch on the alert of a timer (decisions D62
// (e), D65 (e); task E of the trip build): ONE listener of
// TimerAlertTouches.runsTouched for the life of the application
// (lib/navigation/run_openings.dart, RunAlertTouchesRunner, placed in
// lib/app.dart), which opens each run touched through RunRoutes.openRun,
// after the first frame and once the disclaimer is accepted. openRun keeps
// ONE screen per run (decision D65 (d)): the touch that launched the
// application and the opening of the run in progress at the start of the
// process give ONE screen, also when both come before the first screen is
// built; a touch of a run whose screen is under a dialog or a date picker
// takes them off and brings back that SAME screen. The touch as the phone
// gives it, through the start-up, on a real database, is in
// test/startup/timer_alerts_wiring_test.dart.
//
// Engineering of the frame; no requirement of REQUIREMENTS.md is proven
// here. Every value is a TEST FIXTURE.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart'
    show RunHead, RunUnreadable;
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
  RunHead? shown,
  InMemorySettingsStore? store,
}) => startApp(
  tester,
  store ?? storeWithDisclaimerSkipped(),
  data: fixtureHomeRunData(
    runs: fixtureHomeRuns(running: running)
      ..runs.addAll({if (shown != null) shown.runId: RunUnreadable(shown)}),
  ),
  clock: _now,
  timerAlertTouches: touches,
);

/// TEST FIXTURE: the run 41, there in the runs of the fake (a run that is
/// not there is gone, and the screen of a run gone never stands for it
/// again: decision D65 (d)), and not the run in progress that the home
/// screen opens at the start of the process.
RunHead _run41() => fixtureRunning(runId: 41);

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

  testWidgets('a touch for run B while run A is on top opens B, on top of '
      'A (review of task E, "Should" 3, F10)', (tester) async {
    final touches = _Touches();
    await startApp(
      tester,
      storeWithDisclaimerSkipped(),
      data: fixtureHomeRunData(
        runs: fixtureHomeRuns()
          ..runs.addAll({
            41: RunUnreadable(_run41()),
            42: RunUnreadable(fixtureRunning(runId: 42)),
          }),
      ),
      clock: _now,
      timerAlertTouches: touches,
    );
    touches.touch(const RunRoute(41));
    await tester.pumpAndSettle();
    expect(_top(tester).arguments, const RunRoute(41));
    touches.touch(const RunRoute(42));
    await tester.pumpAndSettle();
    expect(_top(tester).arguments, const RunRoute(42));
    expect(_runScreens(tester), 2);
  });

  testWidgets('a touch of the run already on top opens nothing more', (
    tester,
  ) async {
    final touches = _Touches();
    await _start(tester, touches, shown: _run41());
    touches.touch(const RunRoute(41));
    await tester.pumpAndSettle();
    final state = tester.state(find.byType(RunScreen));
    touches
      ..touch(const RunRoute(41))
      ..touch(const RunRoute(41, focusStepKey: 'fixture.R7'));
    await tester.pumpAndSettle();
    expect(_runScreens(tester), 1);
    expect(tester.state(find.byType(RunScreen)), same(state));
  });

  for (final (name, cover) in <(String, void Function(BuildContext))>[
    (
      'a dialog',
      (context) => unawaited(
        showDialog<void>(
          context: context,
          builder: (_) => const AlertDialog(content: Text('INVENTED')),
        ),
      ),
    ),
    (
      'a date picker',
      (context) => unawaited(
        showDatePicker(
          context: context,
          firstDate: DateTime(2026),
          lastDate: DateTime(2027),
        ),
      ),
    ),
  ]) {
    testWidgets('a touch of the run whose screen is under $name takes '
        '$name off and brings back the SAME screen: one screen of the run', (
      tester,
    ) async {
      final touches = _Touches();
      await _start(tester, touches, shown: _run41());
      touches.touch(const RunRoute(41));
      await tester.pumpAndSettle();
      final state = tester.state(find.byType(RunScreen));
      cover(tester.element(find.byType(RunScreen)));
      await tester.pumpAndSettle();
      expect(
        ModalRoute.of(tester.element(find.byType(RunScreen)))!.isCurrent,
        isFalse,
      );
      touches.touch(const RunRoute(41));
      await tester.pumpAndSettle();
      expect(_runScreens(tester), 1);
      expect(tester.state(find.byType(RunScreen)), same(state));
      expect(
        ModalRoute.of(tester.element(find.byType(RunScreen)))!.isCurrent,
        isTrue,
      );
      expect(_top(tester).name, RunRoutes.run);
    });

    testWidgets('the run in progress opened at the start of the process, '
        'then $name over it: the touch of that run gives still one screen', (
      tester,
    ) async {
      final running = fixtureRunning();
      final touches = _Touches();
      await _start(tester, touches, running: running);
      expect(_runScreens(tester), 1);
      final state = tester.state(find.byType(RunScreen));
      cover(tester.element(find.byType(RunScreen)));
      await tester.pumpAndSettle();
      touches.touch(RunRoute(running.runId));
      await tester.pumpAndSettle();
      expect(_runScreens(tester), 1);
      expect(tester.state(find.byType(RunScreen)), same(state));
      expect(_top(tester).arguments, RunRoute(running.runId));
    });
  }

  testWidgets('two openings of one run in the same frame, before its screen '
      'is built, give one screen (RunRoutes.openRun)', (tester) async {
    final touches = _Touches();
    await _start(tester, touches, shown: _run41());
    final home = tester.element(find.byType(HomeScreen));
    unawaited(RunRoutes.openRun(home, 41));
    unawaited(RunRoutes.openRun(home, 41, focusStepKey: 'fixture.R7'));
    await tester.pumpAndSettle();
    expect(_runScreens(tester), 1);
    // Once that screen is built, a later opening brings it back.
    unawaited(RunRoutes.openRun(home, 41));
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
