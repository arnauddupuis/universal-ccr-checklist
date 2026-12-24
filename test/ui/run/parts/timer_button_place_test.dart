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

// The button of a timer keeps its place (decision D93 (4)): on the device,
// "Run again" became "Stop" 39 px lower, with and without the box of the
// offer, because the time left is taller than the line "Time reached" that
// it replaces: a second touch at the same place landed on the edge of "Stop"
// (decision D88 (d)). The part of a timed step now draws its buttons above
// the lines that change with the timer.
//
// On the run screen of the REAL shipped Sidewinder list as the real runs
// repository gives it (test/ui/run/real_sidewinder_reads.dart), opened by
// its route with a clock that the test moves, on Arnaud's phone (412 x 915,
// decision D86), at 100% and 200% text: for each timed step (R35, the
// negative check; R37, the positive check; R46, the pre-breathe), the first
// button of its timer is at the same place (top and left, to the pixel)
// before the start, while it runs, after its end, after "Run again", and
// after a stop. Nothing of what a timer records changes: the saves are those
// of the part, in order.
//
// TEST FIXTURES, INVENTED: the instants of the clock, the time past a start
// before the stop (a third of the duration of the timer), and what
// real_sidewinder_reads.dart names as invented. Every duration is the
// timer's of the view.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/navigation/route_arguments.dart';
import 'package:universal_ccr_checklist/navigation/routes/run_routes.dart';
import 'package:universal_ccr_checklist/ui/run/parts/timed_step_part.dart';
import 'package:universal_ccr_checklist/ui/run/run_rows.dart' show RunRow;
import 'package:universal_ccr_checklist/ui/run/run_screen.dart';

import '../../../data/repositories/runs_repository_support.dart'
    show r35, r37, r46, rowOf;
import '../../../support/fake_runs_repository.dart';
import '../../run_closing/closing_fixtures.dart';
import '../../screen_cases/screen_case.dart' show screenCaseNow;
import '../real_sidewinder_reads.dart';

/// TEST FIXTURE: Arnaud's phone, 412 x 915 dp, with a navigation bar of 48.
const Size _phone = Size(412, 915);
const double _bar = 48;

/// The part of the timer of the row [key].
Finder _part(String key) =>
    find.byWidgetPredicate((w) => w is TimedStepPart && w.part.row.key == key);

/// The widget [widgetKey] in the timer of the row [key].
Finder _inPart(String key, String widgetKey) =>
    find.descendant(of: _part(key), matching: find.byKey(Key(widgetKey)));

/// The first button of the timer of the row [key]: the first of its row of
/// buttons, whatever it is.
Finder _firstButton(String key) => find
    .descendant(
      of: _part(key),
      matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
    )
    .first;

/// [actual] has the top and the left of [expected], to the pixel.
void _samePlace(Rect actual, Rect expected, String what) {
  expect(
    actual.top,
    moreOrLessEquals(expected.top, epsilon: 0.01),
    reason: '$what: $actual, was $expected',
  );
  expect(
    actual.left,
    moreOrLessEquals(expected.left, epsilon: 0.01),
    reason: '$what: $actual, was $expected',
  );
}

void main() {
  for (final scale in const [1.0, 2.0]) {
    final pct = (scale * 100).round();
    for (final key in [r35, r37, r46]) {
      testWidgets('decision D93 (4), text at $pct%, the timer of $key on the '
          'real shipped list: its first button keeps its place to the pixel '
          'before the start ("Start timer"), while it runs ("Stop"), after '
          'its end (the first button of the end), after "Run again" '
          '("Stop"), and after a stop ("Run again"); the saves are those of '
          'the timer, in order', (tester) async {
        tester.view.physicalSize = _phone;
        tester.view.devicePixelRatio = 1;
        tester.view.padding = const FakeViewPadding(bottom: _bar);
        tester.view.viewPadding = const FakeViewPadding(bottom: _bar);
        addTearDown(tester.view.reset);
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        var clock = screenCaseNow();
        final reads = await realSidewinderReads(tester);
        final view = changedAt(reads[RealRunState.ready]!, clock);
        final timer = rowOf(view, key).timed!.timer as TimedRow;
        final runs = FakeRunsRepository()..runs[fixtureRunId] = RunOpened(view);
        await startClosing(tester, runs);
        unawaited(
          Navigator.of(homeOf(tester)).push<void>(
            MaterialPageRoute<void>(
              builder: (context) => RunRoutes.runScreenOf(
                context,
                const RunRoute(fixtureRunId),
                now: () => clock,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(RunScreen), findsOneWidget);
        // The row in view, its button well inside the list.
        final start = _inPart(key, 'timerStart');
        await tester.scrollUntilVisible(
          start,
          200,
          scrollable: find
              .descendant(
                of: find.byKey(const Key('runList')),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        await tester.pumpAndSettle();
        final row = find.byWidgetPredicate(
          (w) => w is RunRow && w.row.key == key,
        );
        final rowTop = tester.getRect(row).top;
        final place = tester.getRect(start);
        expect(_firstButton(key), findsOneWidget);
        _samePlace(tester.getRect(_firstButton(key)), place, 'the first');

        Future<void> frames() async {
          for (var i = 0; i < 4; i++) {
            await tester.pump(TimedStepPart.redrawEvery);
          }
        }

        Rect at(String widgetKey) {
          final f = _inPart(key, widgetKey);
          expect(f, findsOneWidget, reason: widgetKey);
          return tester.getRect(f);
        }

        // Started: "Stop" where "Start timer" was.
        await tester.tap(start);
        await frames();
        _samePlace(at('timerStop'), place, 'Stop, while it runs');
        _samePlace(tester.getRect(_firstButton(key)), place, 'the first');
        expect(
          find.descendant(
            of: _part(key),
            matching: find.byKey(const Key('timerBar')),
          ),
          findsOneWidget,
        );
        // Its end: the first button of the end where "Stop" was.
        clock = clock.add(timer.length + const Duration(seconds: 1));
        await frames();
        expect(at('timerRunAgain'), isNotNull);
        _samePlace(tester.getRect(_firstButton(key)), place, 'after its end');
        if (!timer.keepGoingOffered) {
          // No "keep going": "Run again" is that first button.
          _samePlace(at('timerRunAgain'), place, 'Run again, after its end');
        }
        // "Run again", past the wait after the first button changed at the
        // end (decision D95 (a)): "Stop" at the same place.
        clock = clock.add(TimedStepPart.noPressAfterChange);
        await frames();
        await tester.tap(_inPart(key, 'timerRunAgain'));
        await frames();
        _samePlace(at('timerStop'), place, 'Stop, run again');
        // A stop part of the way: "Run again" at the same place.
        clock = clock.add(timer.length ~/ 3);
        await frames();
        await tester.tap(_inPart(key, 'timerStop'));
        await frames();
        _samePlace(at('timerRunAgain'), place, 'Run again, after a stop');
        // Nothing above the button moved: the row is where it was.
        expect(
          tester.getRect(row).top,
          moreOrLessEquals(rowTop, epsilon: 0.01),
        );
        // What was written: the start, the end, the start again, the stop.
        final saves = [
          for (final call in runs.calls)
            if (call.startsWith('saveTimer(')) call,
        ];
        expect(saves, hasLength(4), reason: '$saves');
        expect(saves.every((c) => c.contains(key)), isTrue, reason: '$saves');
        expect(saves[0], endsWith(', null)'), reason: 'the start: $saves');
        expect(saves[1], isNot(endsWith(', null)')), reason: 'the end');
        expect(saves[2], endsWith(', null)'), reason: 'run again: $saves');
        expect(saves[3], isNot(endsWith(', null)')), reason: 'the stop');
      });
    }
  }
}
