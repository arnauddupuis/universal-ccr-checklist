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

// "Keep going" in the timer model (lib/rules/timer_model.dart): the choice
// of the diver belongs to ONE start of the timer (decision D61 (h): it lives
// in memory). A table, one row per case of the review of the timer model
// (docs/step-7/reviews/m5/wave-1-review-t.md, "Should be corrected" 3 and
// "For the next wave"): "keep going" chosen before the write of the end
// lands keeps going; a new start resets the choice.
//
// On the REAL generated Sidewinder and cell types files, decoded as shipped:
// each row runs on every shipped timed row where "keep going" is offered
// (the positive check R37 and the pre-breathe R46 today), and the negative
// check R35, a maximum, shows that no choice can be made there. The instants
// and the seconds past the end are INVENTED fixtures; each time held is
// computed from the duration the rules read in the file (TimedRow.length),
// never typed.

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/rules/timer_model.dart';

import 'support/timer_fixtures.dart';

// FIELD-45
const field45 = 'L92: "The time a test was really held is recorded."';

// FIELD-63: the sentence of his "all yes" of 2026-12-25 to W23, from his
// answer R15 (docs/step-7/reviews/answers-2026-12-23/proposed-sentences.md,
// W23), written on line 92 of REQUIREMENTS.md by round A.
const field63 =
    'L92: "When a timer is left running, the application is left for a long '
    'time and \"keep going\" is chosen on the way back, the whole time since '
    'the start is the time held."';

/// TEST FIXTURE, INVENTED: how long after the end the diver acts.
const Duration _pastTheEnd = Duration(seconds: 2);

/// TEST FIXTURE, INVENTED: how long after the end the diver stops.
const Duration _stopPastTheEnd = Duration(seconds: 7);

/// TEST FIXTURE, INVENTED: how long the application is left after the end
/// of a timer (question R15: "the application is left for a long time").
const Duration _longAbsence = Duration(hours: 3);

/// One row of the table: what the screen does with the model's functions,
/// and the time held it must record.
class _Case {
  const _Case(this.name, this.run, this.held);

  final String name;

  /// What the screen does on [timed], from no timer run: the time held
  /// recorded by a stop, and by the closing of the run at the same instant.
  final (Duration?, Duration?) Function(TimedRow timed) run;

  /// The time held both must record.
  final Duration Function(TimedRow timed) held;
}

void main() {
  final cellTypes = shippedCellTypes();
  final sidewinder = shippedSidewinder();
  TimedRow timedOf(String id) =>
      rowTimerOf(rowOf(sidewinder, id), cellTypes) as TimedRow;
  final offered = {
    for (final id in ['sidewinder.R35', 'sidewinder.R37', 'sidewinder.R46'])
      if (timedOf(id).keepGoingOffered) id: timedOf(id),
  };
  final maximum = timedOf('sidewinder.R35');

  final table = [
    _Case(
      'FIELD-45, $field45 (the part of "keep going"): chosen once the end is '
      'reached but BEFORE its write lands, "keep going" keeps going, and a '
      'later stop, or the closing, records the time really held, not the '
      'duration',
      (timed) {
        final started = startTimer(timed, TimerRecord.none, t0)!;
        final ended = t0.add(timed.length + _pastTheEnd);
        // The end is reached and not written yet.
        expect(
          timerPhase(timed, started, ended),
          const TimerReached(recorded: false, keepGoing: true),
        );
        final choice = chooseKeepGoing(timed, started, ended);
        expect(choice, isNotNull);
        final keptGoing = keptGoingFor(choice, started);
        expect(keptGoing, isTrue);
        expect(
          timerPhase(timed, started, ended, keptGoing: keptGoing),
          TimerKeepingGoing(timed.length + _pastTheEnd),
        );
        final stopAt = t0.add(timed.length + _stopPastTheEnd);
        final stopped = stopTimer(
          timed,
          started,
          stopAt,
          keptGoing: keptGoingFor(choice, started),
        );
        final closed = stepTimersAtClosing(
          [StepTimer(stepKey: 'step', timer: timed, record: started)],
          stopAt,
          keptGoing: {'step': choice!},
        );
        return (stopped?.held, closed.single.record.held);
      },
      (timed) => timed.length + _stopPastTheEnd,
    ),
    _Case(
      'FIELD-45 (the part of "keep going"): a new start ("run again") resets '
      'the choice: its end is not kept going unless the diver chooses it '
      'again, and a stop past it, or the closing, records the duration',
      (timed) {
        final first = startTimer(timed, TimerRecord.none, t0)!;
        final ended = t0.add(timed.length + _pastTheEnd);
        final choice = chooseKeepGoing(timed, first, ended)!;
        final stopped = stopTimer(
          timed,
          first,
          t0.add(timed.length + _stopPastTheEnd),
          keptGoing: keptGoingFor(choice, first),
        )!;
        expect(stopped.held, timed.length + _stopPastTheEnd);
        // The screen still holds the choice of the first start.
        final t1 = t0.add(timed.length * 3);
        final again = startTimer(
          timed,
          stopped,
          t1,
          keptGoing: keptGoingFor(choice, stopped),
        )!;
        expect(again, TimerRecord(startedAt: t1, held: null));
        expect(keptGoingFor(choice, again), isFalse);
        final past = t1.add(timed.length + _stopPastTheEnd);
        expect(
          timerPhase(
            timed,
            again,
            past,
            keptGoing: keptGoingFor(choice, again),
          ),
          const TimerReached(recorded: false, keepGoing: true),
        );
        final stoppedAgain = stopTimer(
          timed,
          again,
          past,
          keptGoing: keptGoingFor(choice, again),
        );
        final closed = stepTimersAtClosing(
          [StepTimer(stepKey: 'step', timer: timed, record: again)],
          past,
          keptGoing: {'step': choice},
        );
        return (stoppedAgain?.held, closed.single.record.held);
      },
      (timed) => timed.length,
    ),
  ];

  test('the shipped Sidewinder has rows where "keep going" is offered', () {
    expect(offered.keys, isNotEmpty);
    expect(offered.keys, isNot(contains('sidewinder.R35')));
  });

  for (final c in table) {
    for (final MapEntry(key: id, value: timed) in offered.entries) {
      test('$id: ${c.name}', () {
        quoteOf(field45);
        final (stopped, closed) = c.run(timed);
        expect(stopped, c.held(timed), reason: 'a stop');
        expect(closed, c.held(timed), reason: 'the closing');
      });
    }
  }

  test('the note of timerPhase (docs/step-7/reviews/m5/wave-2-report-p.md, '
      '"Changes needed" 2): a stop exactly at the end while keeping going '
      'records the duration, which, with the choice still held, reads as '
      'keeping going, and the closing would stop it again; once the choice '
      'is forgotten (as the holder must at a kept stop), it reads as '
      'reached and the closing writes nothing', () {
    for (final MapEntry(key: id, value: timed) in offered.entries) {
      final started = startTimer(timed, TimerRecord.none, t0)!;
      final atTheEnd = t0.add(timed.length);
      final choice = chooseKeepGoing(timed, started, atTheEnd)!;
      final stopped = stopTimer(
        timed,
        started,
        atTheEnd,
        keptGoing: keptGoingFor(choice, started),
      )!;
      expect(stopped.held, timed.length, reason: id);
      // The choice still held: the record reads as keeping going.
      expect(
        timerPhase(
          timed,
          stopped,
          atTheEnd.add(_stopPastTheEnd),
          keptGoing: keptGoingFor(choice, stopped),
        ),
        isA<TimerKeepingGoing>(),
        reason: id,
      );
      final later = atTheEnd.add(_stopPastTheEnd);
      expect(
        stepTimersAtClosing(
          [StepTimer(stepKey: 'step', timer: timed, record: stopped)],
          later,
          keptGoing: {'step': choice},
        ).single.record.held,
        timed.length + _stopPastTheEnd,
        reason: '$id: the closing stops it again',
      );
      // Forgotten: reached, and the closing writes nothing.
      expect(
        timerPhase(timed, stopped, later),
        const TimerReached(recorded: true, keepGoing: true),
        reason: id,
      );
      expect(
        stepTimersAtClosing([
          StepTimer(stepKey: 'step', timer: timed, record: stopped),
        ], later),
        isEmpty,
        reason: id,
      );
    }
  });

  // R15 of docs/step-7/questions-for-arnaud.md (line 27), his words of
  // 2026-12-23 (line 29): "Yes it is". The question: "When a timer is left
  // running, the application is left for a long time, and "keep going" is
  // chosen on the way back, the whole time since the start is recorded as
  // the time held. Is that the time a test was really held?" This test runs
  // that one case whole; it claims nothing for any other.
  test('FIELD-63 $field63; R15, FIELD-45 $field45: a timer left running, the '
      'application left for a long time (the end written while away), "keep '
      'going" chosen on the way back: a stop, and the closing, record as the '
      'time held the whole time since the start', () {
    quoteOf(field45);
    quoteOf(field63);
    for (final MapEntry(key: id, value: timed) in offered.entries) {
      final started = startTimer(timed, TimerRecord.none, t0)!;
      // The application comes back long after the end.
      final back = t0.add(timed.length + _longAbsence);
      // The end, reached while away, is written as the duration exactly.
      final written = settleTimer(timed, started, back)!;
      expect(written.held, timed.length, reason: id);
      expect(
        timerPhase(timed, written, back),
        const TimerReached(recorded: true, keepGoing: true),
        reason: id,
      );
      // "Keep going" chosen on the way back.
      final choice = chooseKeepGoing(timed, written, back);
      expect(choice, isNotNull, reason: id);
      final keptGoing = keptGoingFor(choice, written);
      expect(keptGoing, isTrue, reason: id);
      expect(
        timerPhase(timed, written, back, keptGoing: keptGoing),
        TimerKeepingGoing(back.difference(t0)),
        reason: id,
      );
      // A stop a little later records the whole time since the start.
      final stopAt = back.add(_stopPastTheEnd);
      final whole = stopAt.difference(t0);
      expect(whole, greaterThan(timed.length + _longAbsence), reason: id);
      expect(
        stopTimer(timed, written, stopAt, keptGoing: keptGoing)!.held,
        whole,
        reason: '$id: a stop',
      );
      // Not stopped: the closing at that instant records the same.
      expect(
        stepTimersAtClosing(
          [StepTimer(stepKey: 'step', timer: timed, record: written)],
          stopAt,
          keptGoing: {'step': choice!},
        ).single.record.held,
        whole,
        reason: '$id: the closing',
      );
    }
  });

  test('on a maximum, "keep going" cannot be chosen: written or not, its end '
      'gives no choice', () {
    final started = startTimer(maximum, TimerRecord.none, t0)!;
    final ended = t0.add(maximum.length + _pastTheEnd);
    expect(chooseKeepGoing(maximum, started, ended), isNull);
    final written = settleTimer(maximum, started, ended)!;
    expect(chooseKeepGoing(maximum, written, ended), isNull);
  });

  test('"keep going" cannot be chosen before the end, nor on a timer not '
      'run, nor on one stopped by the diver', () {
    for (final timed in offered.values) {
      final started = startTimer(timed, TimerRecord.none, t0)!;
      expect(chooseKeepGoing(timed, TimerRecord.none, t0), isNull);
      expect(
        chooseKeepGoing(timed, started, t0.add(timed.length - oneMicrosecond)),
        isNull,
      );
      final stopped = stopTimer(timed, started, t0.add(timed.length ~/ 2))!;
      expect(chooseKeepGoing(timed, stopped, t0.add(timed.length)), isNull);
      expect(keptGoingFor(null, started), isFalse);
    }
  });
}
