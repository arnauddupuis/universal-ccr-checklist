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

// How a run is opened (task G of the trip build): RunRoutes.openRun, the
// one way every screen opens a run (the blockers of the final confirmation,
// "Continue" on the home screen, the touch of a timer alert), keeps ONE
// screen per run (decision D65 (d)); and the route builds the run screen on
// the diver's data, with the parts of M6 in its slot and the alerts of the
// frame. On the whole application, with the fake runs repository and the
// INVENTED view of run_fixtures.dart.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/navigation/routes/run_routes.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';
import 'package:universal_ccr_checklist/ui/run/parts/timed_step_part.dart';
import 'package:universal_ccr_checklist/ui/run/parts/worksheet_part.dart';
import 'package:universal_ccr_checklist/ui/run/run_rows.dart';
import 'package:universal_ccr_checklist/ui/run/run_screen.dart';

import '../../support/app_fixtures.dart';
import '../../support/fake_runs_repository.dart';
import 'join_fixtures.dart';
import 'run_fixtures.dart' show fakeRunsWith, sidewinderShapedView;

/// Starts the application on [runs] and returns the context of its home
/// screen.
Future<void> _start(
  WidgetTester tester,
  FakeRunsRepository runs, {
  FakeTimerAlerts? alerts,
}) => startApp(
  tester,
  storeWithDisclaimerSkipped(),
  data: FixedApplicationData(runs: runs),
  clock: () => DateTime(2026, 12, 7, 10),
  timerAlerts: alerts,
);

BuildContext _home(WidgetTester tester) =>
    tester.element(find.byType(HomeScreen, skipOffstage: false));

Future<void> _open(
  WidgetTester tester,
  BuildContext context, {
  String? focusStepKey,
}) async {
  unawaited(
    RunRoutes.openRun(context, fixtureRunId, focusStepKey: focusStepKey),
  );
  await tester.pumpAndSettle();
}

/// The run screen is on top, and once it is taken off the home screen is:
/// nothing else is between them.
Future<void> _onlyHomeUnder(WidgetTester tester) async {
  final run = ModalRoute.of(tester.element(find.byType(RunScreen)))!;
  expect(run.isCurrent, isTrue);
  tester.state<NavigatorState>(find.byType(Navigator)).pop();
  await tester.pumpAndSettle();
  expect(ModalRoute.of(_home(tester))!.isCurrent, isTrue);
}

void main() {
  group('ONE screen per run (decision D65 (d))', () {
    testWidgets('with no screen of the run, openRun pushes one', (
      tester,
    ) async {
      final runs = fakeRunsWith(sidewinderShapedView());
      await _start(tester, runs);
      await _open(tester, _home(tester));
      expect(find.byType(RunScreen), findsOneWidget);
      expect(find.byType(RunRow), findsWidgets);
    });

    testWidgets('from a page put on top of the run screen, openRun takes the '
        'page off and brings back the SAME screen (its state, its writes, '
        'its holder of the keep-going choices), with the row asked in view', (
      tester,
    ) async {
      final runs = fakeRunsWith(sidewinderShapedView());
      await _start(tester, runs);
      await _open(tester, _home(tester));
      final state = tester.state(find.byType(RunScreen));
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      unawaited(
        navigator.push<void>(
          MaterialPageRoute<void>(
            builder: (_) =>
                const Scaffold(body: Text('INVENTED page on top of the run')),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await _open(
        tester,
        tester.element(find.text('INVENTED page on top of the run')),
        focusStepKey: 'fixture.R46',
      );
      expect(find.text('INVENTED page on top of the run'), findsNothing);
      expect(find.byType(RunScreen), findsOneWidget);
      expect(tester.state(find.byType(RunScreen)), same(state));
      final list = tester.getRect(find.byKey(const Key('runList')));
      expect(
        list.contains(
          tester.getCenter(find.byKey(const ValueKey('runBox.fixture.R46'))),
        ),
        isTrue,
      );
      // The home screen is under it, and nothing else.
      await _onlyHomeUnder(tester);
    });

    testWidgets('from a dialog over the run screen, openRun takes the dialog '
        'off and keeps the same screen', (tester) async {
      final runs = fakeRunsWith(sidewinderShapedView());
      await _start(tester, runs);
      await _open(tester, _home(tester));
      final state = tester.state(find.byType(RunScreen));
      unawaited(
        showDialog<void>(
          context: tester.element(find.byType(RunScreen)),
          builder: (_) => const AlertDialog(content: Text('INVENTED dialog')),
        ),
      );
      await tester.pumpAndSettle();
      await _open(tester, tester.element(find.text('INVENTED dialog')));
      expect(find.text('INVENTED dialog'), findsNothing);
      expect(find.byType(RunScreen), findsOneWidget);
      expect(tester.state(find.byType(RunScreen)), same(state));
      await _onlyHomeUnder(tester);
    });

    testWidgets('from a page over a dialog over the run screen, openRun '
        'takes both off and keeps the same screen on top (docs/step-7/reviews/'
        'm5/wave-3-review-g.md, "Should" 3, fault F7)', (tester) async {
      final runs = fakeRunsWith(sidewinderShapedView());
      await _start(tester, runs);
      await _open(tester, _home(tester));
      final state = tester.state(find.byType(RunScreen));
      unawaited(
        showDialog<void>(
          context: tester.element(find.byType(RunScreen)),
          builder: (_) => const AlertDialog(content: Text('INVENTED dialog')),
        ),
      );
      await tester.pumpAndSettle();
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      unawaited(
        navigator.push<void>(
          MaterialPageRoute<void>(
            builder: (_) =>
                const Scaffold(body: Text('INVENTED page over the dialog')),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await _open(
        tester,
        tester.element(find.text('INVENTED page over the dialog')),
      );
      expect(
        find.text('INVENTED page over the dialog', skipOffstage: false),
        findsNothing,
      );
      expect(find.text('INVENTED dialog', skipOffstage: false), findsNothing);
      expect(find.byType(RunScreen), findsOneWidget);
      expect(tester.state(find.byType(RunScreen)), same(state));
      await _onlyHomeUnder(tester);
    });

    testWidgets('two openings of one run in the same frame, the second asking '
        'a row: ONE screen, and that row in view (docs/step-7/reviews/m5/'
        'wave-3-round-review-e.md, "Should" 1)', (tester) async {
      final runs = fakeRunsWith(sidewinderShapedView());
      await _start(tester, runs);
      final home = _home(tester);
      unawaited(RunRoutes.openRun(home, fixtureRunId));
      unawaited(
        RunRoutes.openRun(home, fixtureRunId, focusStepKey: 'fixture.R46'),
      );
      await tester.pumpAndSettle();
      expect(find.byType(RunScreen, skipOffstage: false), findsOneWidget);
      final list = tester.getRect(find.byKey(const Key('runList')));
      expect(
        list.contains(
          tester.getCenter(find.byKey(const ValueKey('runBox.fixture.R46'))),
        ),
        isTrue,
      );
      await _onlyHomeUnder(tester);
    });

    testWidgets('as above, with the read of the run slow: the row asked by the '
        'second opening is where the screen opens once the run is read', (
      tester,
    ) async {
      final runs = fakeRunsWith(sidewinderShapedView());
      await _start(tester, runs);
      final hold = runs.holdReads = Completer<void>();
      final home = _home(tester);
      unawaited(RunRoutes.openRun(home, fixtureRunId));
      unawaited(
        RunRoutes.openRun(home, fixtureRunId, focusStepKey: 'fixture.R46'),
      );
      await tester.pump();
      await tester.pump();
      runs.holdReads = null;
      hold.complete();
      await tester.pumpAndSettle();
      expect(find.byType(RunScreen, skipOffstage: false), findsOneWidget);
      final list = tester.getRect(find.byKey(const Key('runList')));
      expect(
        list.contains(
          tester.getCenter(find.byKey(const ValueKey('runBox.fixture.R46'))),
        ),
        isTrue,
      );
    });

    testWidgets('a touch that asks for the run while its screen is on top '
        'changes nothing', (tester) async {
      final runs = fakeRunsWith(sidewinderShapedView());
      await _start(tester, runs);
      await _open(tester, _home(tester));
      final state = tester.state(find.byType(RunScreen));
      final reads = runs.reads;
      await _open(tester, tester.element(find.byType(RunScreen)));
      expect(find.byType(RunScreen), findsOneWidget);
      expect(tester.state(find.byType(RunScreen)), same(state));
      expect(runs.reads, reads);
      expect(runs.calls, isEmpty);
      await _onlyHomeUnder(tester);
    });

    testWidgets('the screen of a run that is gone never stands for the next '
        'run that takes its identifier (decision D65 (d)): a new screen is '
        'pushed', (tester) async {
      final runs = fakeRunsWith(sidewinderShapedView());
      await _start(tester, runs);
      await _open(tester, _home(tester));
      final old = tester.state(find.byType(RunScreen));
      runs.runs.remove(fixtureRunId);
      runs.emit(DataChange(const {DataArea.runs}));
      await tester.pumpAndSettle();
      // A new run takes the identifier.
      runs.runs[fixtureRunId] = RunOpened(sidewinderShapedView());
      await _open(tester, tester.element(find.byType(RunScreen)));
      final screens = find.byType(RunScreen, skipOffstage: false);
      expect(screens, findsNWidgets(2));
      expect(tester.state(screens.last), isNot(same(old)));
      expect(find.byType(RunRow), findsWidgets);
    });
  });

  group('the route', () {
    testWidgets('the run screen of the route reads the runs of the diver\'s '
        'data, and its slot holds the parts of M6: the timer part of a timed '
        'row and the table of a worksheet, never the fallback', (tester) async {
      final runs = fakeRunsWith(sidewinderShapedView());
      await _start(tester, runs);
      await _open(tester, _home(tester));
      expect(runs.reads, greaterThan(0));
      expect(find.byType(TimedStepPart, skipOffstage: false), findsWidgets);
      expect(find.byType(WorksheetPart, skipOffstage: false), findsWidgets);
      expect(find.byType(RunWorksheetFallback), findsNothing);
    });

    testWidgets('the route gives the run screen the alerts of the frame: a '
        'timer running when the screen opens has its alert asked there', (
      tester,
    ) async {
      final shipped = Shipped.read();
      // INVENTED: R46 started a second ago (the route's clock is the
      // phone's).
      final start = DateTime.now().subtract(const Duration(seconds: 1));
      final record = startTimer(
        timerOf(shipped, r46),
        TimerRecord.none,
        start,
      )!;
      final runs = fakeRunsWith(timedRunView(shipped, records: {r46: record}));
      final alerts = FakeTimerAlerts();
      await _start(tester, runs, alerts: alerts);
      unawaited(RunRoutes.openRun(_home(tester), fixtureRunId));
      await frameFor(tester, frames: 10);
      expect(alerts.scheduled.map((a) => a.slot), [shipped.numberOf(r46)]);
      // The screen goes, so that the timer of the part stops.
      await tester.pumpWidget(const SizedBox.shrink());
    });
  });
}
