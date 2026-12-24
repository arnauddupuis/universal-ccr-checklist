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

// The big button at the end of a run (task C of the trip build; map of M7,
// E.1; the doc of CompleteButton): its first touch asks first when a timer
// still runs (decision D66 (a)), then waits for what the run screen does
// before a closing (beforeClosing), takes off the alerts of the timers, then
// opens the final confirmation; while that runs a second touch does
// nothing; a beforeClosing that fails opens nothing, writes nothing and says
// so in place. On the whole application, the fake runs repository and the
// INVENTED views of test/ui/run/run_fixtures.dart; the timer of the step is
// the SHIPPED R35 as the model builds it (test/ui/run/parts/support).
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/ui/run/run_join.dart';
import 'package:universal_ccr_checklist/ui/run/run_screen.dart';
import 'package:universal_ccr_checklist/ui/run_closing/complete_button.dart';
import 'package:universal_ccr_checklist/ui/run_closing/confirmation_screen.dart';
import 'package:universal_ccr_checklist/ui/run_closing/running_timers_dialog.dart';

import '../../support/fake_runs_repository.dart';
import '../run/parts/support/parts_fixtures.dart' show Shipped;
import 'closing_fixtures.dart';

/// Puts a page with the big button of the run [fixtureRunId] above the home
/// screen, with [beforeClosing] as what the run screen does before a
/// closing.
Future<void> _pumpButton(
  WidgetTester tester,
  BeforeClosing beforeClosing,
) async {
  unawaited(
    Navigator.of(homeOf(tester)).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          body: ListView(
            children: [
              CompleteButton(runId: fixtureRunId, beforeClosing: beforeClosing),
            ],
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// TEST FIXTURE: the view with the SHIPPED timer of R35 at step 12 of the
/// INVENTED view, started [ago] before now and still running (no time
/// held).
RunView _withRunningTimer(Duration ago) => sidewinderShapedView(
  r35Timer: Shipped.read().timedView(
    'sidewinder.R35',
    TimerRecord(startedAt: DateTime.now().toUtc().subtract(ago), held: null),
  ),
);

void main() {
  testWidgets('the big button is the last element of the list of a run in '
      'progress, full width, with TX4 written on it, at least the height of '
      'the final button (rule R1.3)', (tester) async {
    await startOnRun(tester, fakeRunsWith(sidewinderShapedView()));
    final button = find.byKey(const Key('closingComplete'));
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: button, matching: find.text(en.closingQuestion)),
      findsOneWidget,
    );
    final size = tester.getSize(button);
    expect(size.height, greaterThanOrEqualTo(120));
    final list = tester.getRect(find.byKey(const Key('runList')));
    expect(size.width, greaterThan(list.width - 2 * 16 - 1));
    // The last element of the list.
    final column = tester.widget<Column>(
      find
          .descendant(
            of: find.byKey(const Key('runList')),
            matching: find.byType(Column),
          )
          .first,
    );
    expect(column.children.last, isA<CompleteButton>());
  });

  testWidgets('its first touch waits for beforeClosing, then opens the final '
      'confirmation, which reads the run only then, and takes off no alert '
      'itself (beforeClosing takes off those of the timers it stopped before '
      'their end; every alert goes once the completion is written: the '
      'review of round K21b, S2); while that runs the button says so and a '
      'second touch does nothing', (tester) async {
    final runs = fakeRunsWith(completableView());
    final alerts = await startClosing(tester, runs);
    final held = Completer<void>();
    var asked = 0;
    await _pumpButton(tester, () {
      asked++;
      return held.future;
    });
    await touchBigButton(tester, settle: false);
    await tester.pump();
    expect(asked, 1);
    expect(find.text(en.closingWorking), findsOneWidget);
    // A second touch while it runs: nothing more.
    await tester.tap(find.byKey(const Key('closingComplete')));
    await tester.pump();
    expect(asked, 1);
    expect(alerts.calls, isNot(contains('cancelAll')));
    expect(find.byType(RunConfirmationScreen), findsNothing);
    final readsBefore = runs.reads;
    held.complete();
    await tester.pumpAndSettle();
    expect(alerts.calls, isNot(contains('cancelAll')));
    expect(alerts.calls.where((c) => c.startsWith('cancel')), isEmpty);
    expect(find.byType(RunConfirmationScreen), findsOneWidget);
    expect(runs.reads, greaterThan(readsBefore));
    expect(closings(runs), isEmpty);
  });

  testWidgets('decision D65 (c): when beforeClosing completes with '
      'RunTimersNotSaved, nothing opens, nothing is written, no alert is '
      'taken off, and the button says in place that the timers could not be '
      'saved, in the neutral style; a new touch tries again', (tester) async {
    final runs = fakeRunsWith(completableView());
    final alerts = await startClosing(tester, runs);
    var fail = true;
    var asked = 0;
    await _pumpButton(tester, () async {
      asked++;
      if (fail) throw RunTimersNotSaved(const ['fixture.R35']);
    });
    await touchBigButton(tester);
    expect(find.byType(RunConfirmationScreen), findsNothing);
    expect(find.text(en.closingTimersNotSaved), findsOneWidget);
    expect(alerts.calls, isEmpty);
    expect(runs.calls, isEmpty);
    fail = false;
    await touchBigButton(tester);
    expect(asked, 2);
    expect(find.byType(RunConfirmationScreen), findsOneWidget);
  });

  testWidgets('a run that cannot be read at the first touch: nothing is '
      'called and the button says so in place', (tester) async {
    final runs = fakeRunsWith(completableView());
    await startClosing(tester, runs);
    var asked = 0;
    await _pumpButton(tester, () async => asked++);
    runs.readFailure = StateError('INVENTED failure');
    await touchBigButton(tester);
    expect(asked, 0);
    expect(find.text(en.closingReadFailed), findsOneWidget);
    expect(find.byType(RunConfirmationScreen), findsNothing);
  });

  group('decision D66 (a): a completion asked while a timer still runs asks '
      'first', () {
    testWidgets('the first touch calls nothing yet: it names the step whose '
        'timer runs, says that a test stopped before its duration is '
        'recorded as stopped, and offers two choices on separate rows; '
        '"Back to the checklist" calls nothing', (tester) async {
      final runs = fakeRunsWith(_withRunningTimer(const Duration(seconds: 5)));
      final alerts = await startClosing(tester, runs);
      var asked = 0;
      await _pumpButton(tester, () async => asked++);
      await touchBigButton(tester);
      expect(find.byType(RunningTimersDialog), findsOneWidget);
      expect(
        find.text(en.closingStepLine('12', 'Fixture timed step')),
        findsOneWidget,
      );
      expect(find.text(en.closingTimersRunningLine), findsOneWidget);
      final stop = tester.getRect(find.byKey(const Key('closingTimersStop')));
      final back = tester.getRect(find.byKey(const Key('closingTimersBack')));
      expect(back.top - stop.bottom, greaterThanOrEqualTo(24));
      await touch(tester, const Key('closingTimersBack'));
      expect(asked, 0);
      expect(alerts.calls, isEmpty);
      expect(find.byType(RunConfirmationScreen), findsNothing);
      expect(find.byType(RunningTimersDialog), findsNothing);
    });

    testWidgets('"Stop the timer and continue" calls beforeClosing, then '
        'opens the confirmation', (tester) async {
      final runs = fakeRunsWith(_withRunningTimer(const Duration(seconds: 5)));
      await startClosing(tester, runs);
      var asked = 0;
      await _pumpButton(tester, () async => asked++);
      await touchBigButton(tester);
      await touch(tester, const Key('closingTimersStop'));
      expect(asked, 1);
      expect(find.byType(RunConfirmationScreen), findsOneWidget);
    });

    testWidgets('with no timer running, the first touch asks nothing', (
      tester,
    ) async {
      final runs = fakeRunsWith(
        sidewinderShapedView(
          r35Timer: Shipped.read().timedView(
            'sidewinder.R35',
            TimerRecord.none,
          ),
        ),
      );
      await startClosing(tester, runs);
      var asked = 0;
      await _pumpButton(tester, () async => asked++);
      await touchBigButton(tester);
      expect(find.byType(RunningTimersDialog), findsNothing);
      expect(asked, 1);
    });

    // TEST FIXTURES, INVENTED: a time held short of any duration, and one
    // far beyond it (a timer that reached its end and was kept going: its
    // end is written, D66 (a)).
    for (final held in const [Duration(seconds: 3), Duration(hours: 2)]) {
      testWidgets('a timer whose time held is written ($held: stopped, or '
          'its end reached and kept going): the first touch asks nothing '
          '(review of task C, outcomes, "Should" 3, R11)', (tester) async {
        final runs = fakeRunsWith(
          sidewinderShapedView(
            r35Timer: Shipped.read().timedView(
              'sidewinder.R35',
              TimerRecord(
                startedAt: DateTime.now().toUtc().subtract(held),
                held: held,
              ),
            ),
          ),
        );
        await startClosing(tester, runs);
        var asked = 0;
        await _pumpButton(tester, () async => asked++);
        await touchBigButton(tester);
        expect(find.byType(RunningTimersDialog), findsNothing);
        expect(asked, 1);
        expect(find.byType(RunConfirmationScreen), findsOneWidget);
      });
    }
  });

  testWidgets('on the run screen the big button is given the beforeClosing '
      'of the screen: the confirmation opens above the SAME run screen, '
      'and back returns to it with nothing recorded', (tester) async {
    final runs = fakeRunsWith(completableView());
    await startOnRun(tester, runs);
    final state = tester.state(find.byType(RunScreen));
    await touchBigButton(tester);
    expect(find.byType(RunConfirmationScreen), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(RunConfirmationScreen), findsNothing);
    expect(tester.state(find.byType(RunScreen)), same(state));
    expect(closings(runs), isEmpty);
    expect(runs.runs[fixtureRunId], isA<RunOpened>());
    // The button is ready again.
    await touchBigButton(tester);
    expect(find.byType(RunConfirmationScreen), findsOneWidget);
  });

  test('FakeRunsRepository is the fixture of these tests', () {
    expect(FakeRunsRepository(), isA<RunsRepository>());
  });
}
