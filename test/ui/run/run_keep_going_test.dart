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

// The holder of the "keep going" choices of a run (RunKeepGoing, the seam of
// the parts, lib/ui/run/run_row_parts.dart): decision D61 (h), "keep going"
// lives in memory; the review of the seams after their round,
// docs/step-7/reviews/m5/wave-1-round-review-z.md, "Must" 1. The run screen
// creates ONE for the life of its screen and passes it in the context of
// every row; the timed step part reads and writes the choice of its step;
// the join hands all of them to the closing of the timers.
//
// On the REAL generated Sidewinder and cell types files, decoded as shipped:
// the timer of each shipped row that offers "keep going" (R37 and R46 today)
// is built by the model, as the runs repository builds it. The instants and
// the seconds past the end are INVENTED fixtures; each time held is computed
// from the duration the model reads in the file (TimedRow.length), never
// typed. No test here proves a requirement: test/timers/keep_going_test.dart
// proves what the model records.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/rules/timer_model.dart' show rowTimerOf;
import 'package:universal_ccr_checklist/ui/common/write_outcome.dart';
import 'package:universal_ccr_checklist/ui/run/run_row_parts.dart';

import '../../data/repositories/run_view_fixtures.dart';
import '../../timers/support/timer_fixtures.dart';

/// TEST FIXTURE, INVENTED: how long after the end the diver chooses.
const Duration _pastTheEnd = Duration(seconds: 2);

/// TEST FIXTURE, INVENTED: how long after the end the run is closed.
const Duration _closedPastTheEnd = Duration(seconds: 9);

/// TEST FIXTURE: saves that are never made.
final class _NoWrites implements RunRowWrites {
  @override
  Future<WriteOutcome<SaveOutcome>> saveTimer(
    String stepKey, {
    required DateTime startedAt,
    required Duration? held,
  }) => throw StateError('no save in this test');
}

/// TEST FIXTURE: the context of the row [row] of [view], over [keepGoing],
/// as the run screen builds it each time the row is drawn.
RunPartContext _contextOf(
  RunView view,
  RunRowView row,
  RunKeepGoing keepGoing,
) => RunPartContext(
  run: view,
  row: row,
  writes: _NoWrites(),
  numberField: (context, request) => const SizedBox.shrink(),
  readOnly: false,
  keepGoing: keepGoing,
);

void main() {
  final cellTypes = shippedCellTypes();
  final sidewinder = shippedSidewinder();
  final offered = <String, TimedRow>{
    for (final id in ['sidewinder.R35', 'sidewinder.R37', 'sidewinder.R46'])
      if (rowTimerOf(rowOf(sidewinder, id), cellTypes) case final TimedRow t
          when t.keepGoingOffered)
        id: t,
  };

  test('the shipped file still has a row that offers "keep going"', () {
    expect(offered, isNotEmpty);
  });

  for (final MapEntry(key: stepKey, value: timed) in offered.entries) {
    final started = startTimer(timed, TimerRecord.none, t0)!;
    final ended = t0.add(timed.length + _pastTheEnd);
    final choice = chooseKeepGoing(timed, started, ended)!;
    final closedAt = t0.add(timed.length + _closedPastTheEnd);
    List<TimerWrite> closing(TimerRecord record, RunKeepGoing keepGoing) =>
        stepTimersAtClosing(
          [StepTimer(stepKey: stepKey, timer: timed, record: record)],
          closedAt,
          keptGoing: keepGoing.byStep,
        );

    group('$stepKey: ', () {
      test('a new holder has no choice; a choice is read back by its step, '
          'replaced by a later one, and dropped by forget for that step '
          'only', () {
        final keepGoing = RunKeepGoing();
        expect(keepGoing.of(stepKey), isNull);
        expect(keepGoing.byStep, isEmpty);
        keepGoing
          ..choose(stepKey, choice)
          ..choose('fixture.other', choice);
        expect(keepGoing.of(stepKey), choice);
        expect(keepGoing.byStep, {stepKey: choice, 'fixture.other': choice});
        final again = startTimer(timed, started, ended, keptGoing: false)!;
        final later = chooseKeepGoing(
          timed,
          again,
          again.startedAt!.add(timed.length + _pastTheEnd),
        )!;
        keepGoing.choose(stepKey, later);
        expect(keepGoing.of(stepKey), later);
        keepGoing.forget(stepKey);
        expect(keepGoing.of(stepKey), isNull);
        expect(keepGoing.byStep, {'fixture.other': choice});
      });

      test('what byStep gives is a copy as it stood, that cannot be '
          'changed', () {
        final keepGoing = RunKeepGoing()..choose(stepKey, choice);
        final read = keepGoing.byStep;
        keepGoing.forget(stepKey);
        expect(read, {stepKey: choice});
        expect(() => read.remove(stepKey), throwsUnsupportedError);
        expect(keepGoing.byStep, isEmpty);
      });

      test('the holder of the screen outlives the context of a row: a row '
          'drawn again (scrolled away and back) finds its choice; a screen '
          'opened again (a new holder) starts with none', () {
        final view = fixtureRunView();
        final row = view.sections.single.rows.first;
        final screen = RunKeepGoing();
        _contextOf(view, row, screen).keepGoing.choose(stepKey, choice);
        expect(_contextOf(view, row, screen).keepGoing.of(stepKey), choice);
        expect(
          _contextOf(view, row, RunKeepGoing()).keepGoing.of(stepKey),
          isNull,
        );
      });

      test('the join closes the timers with byStep: kept going, the time '
          'held is the time really held; with no choice, the duration', () {
        final keepGoing = RunKeepGoing()..choose(stepKey, choice);
        expect(
          closing(started, keepGoing).single.record.held,
          timed.length + _closedPastTheEnd,
        );
        expect(
          closing(started, RunKeepGoing()).single.record.held,
          timed.length,
        );
      });

      test('a new start resets the choice of its step: forgotten at the new '
          'start, and in any case never held for another start', () {
        final restarted = startTimer(
          timed,
          started,
          ended,
          keptGoing: keptGoingFor(choice, started),
        );
        // Keep going does not let the timer be started again while it runs;
        // the diver stops it first, then starts it again.
        expect(restarted, isNull);
        final stopped = stopTimer(timed, started, ended, keptGoing: true)!;
        final again = startTimer(timed, stopped, ended)!;
        final kept = RunKeepGoing()..choose(stepKey, choice);
        // Even if the part forgot to forget, the old choice does not hold.
        expect(keptGoingFor(kept.of(stepKey), again), isFalse);
        final closedAgainAt = again.startedAt!.add(
          timed.length + _closedPastTheEnd,
        );
        List<TimerWrite> closeAgain(RunKeepGoing holder) => stepTimersAtClosing(
          [StepTimer(stepKey: stepKey, timer: timed, record: again)],
          closedAgainAt,
          keptGoing: holder.byStep,
        );
        expect(closeAgain(kept).single.record.held, timed.length);
        kept.forget(stepKey);
        expect(kept.of(stepKey), isNull);
        expect(closeAgain(kept).single.record.held, timed.length);
      });
    });
  }
}
