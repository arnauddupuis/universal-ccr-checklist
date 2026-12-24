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

// The timer model when the screen comes back, closes, is killed, or when
// the clock moves: settleTimers, timersAtClosing, the round trip through
// what the run stores, a clock moved back, and "run again"
// (docs/step-7/reviews/m5/map-m6.md, W-C; decision D61 (h); docs/HANDOFF.md,
// "Kept for later from M3", the lines for M5 and M6).
//
// On the REAL generated Sidewinder file and cell types file, decoded as
// shipped. The instants and the times held are INVENTED fixtures; each
// expected time is computed from the duration that the rules read in the
// file (TimedRow.length), never typed.

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/rules/timer_model.dart';

import 'support/timer_fixtures.dart';

// FIELD-45
const field45 = 'L92: "The time a test was really held is recorded."';

void main() {
  final cellTypes = shippedCellTypes();
  final sidewinder = shippedSidewinder();
  final list = listHolding(sidewinder, 'sidewinder.R35');
  TimedRow timedOf(String id) =>
      rowTimerOf(rowOf(sidewinder, id), cellTypes) as TimedRow;
  final negative = timedOf('sidewinder.R35');
  final positive = timedOf('sidewinder.R37');
  final preBreathe = timedOf('sidewinder.R46');
  // A start from no timer run.
  TimerRecord start(DateTime at) => startTimer(negative, TimerRecord.none, at)!;

  test('the three timed rows of the Sidewinder are in one list', () {
    for (final id in ['sidewinder.R37', 'sidewinder.R46']) {
      expect(listHolding(sidewinder, id), same(list));
    }
  });

  group('a kill and a restore: what the run stores is all the model needs', () {
    test('a start saved, read back at the precision the run stores, gives '
        'the same timer: the time left after a part of the duration', () {
      final started = start(t0);
      final readBack = TimerRecord(
        startedAt: storedInstant(started.startedAt!),
        held: null,
      );
      expect(readBack, started);
      expect(readBack.startedAt!.isUtc, isTrue);
      final part = negative.length ~/ 2;
      expect(
        timerPhase(negative, readBack, t0.add(part)),
        TimerRunning(
          elapsed: part,
          remaining: negative.length - part,
          endsAt: t0.add(negative.length),
          clockMovedBack: false,
        ),
      );
    });

    test('a start at an instant with microseconds is stored cut to the '
        'millisecond, so that the screen and the stored run agree', () {
      final now = t0.add(const Duration(microseconds: 999));
      final started = start(now);
      expect(started.startedAt, storedInstant(now));
      expect(started.startedAt, t0);
    });

    test('a start given in local time is the same instant, in UTC', () {
      final started = start(t0.toLocal());
      expect(started.startedAt, t0);
      expect(started.startedAt!.isUtc, isTrue);
    });

    test('FIELD-45, $field45: a time held stored and read back is the same '
        'time held, and the end still reads as ended by itself', () {
      quoteOf(field45);
      final ended = settleTimer(negative, start(t0), t0.add(negative.length))!;
      expect(storedHeld(ended.held!), negative.length);
      expect(
        timerPhase(
          negative,
          TimerRecord(startedAt: t0, held: storedHeld(ended.held!)),
          t0.add(negative.length * 3),
        ),
        const TimerReached(recorded: true, keepGoing: false),
      );
    });

    test('"keep going" lives in memory: after a kill the record keeps the '
        'duration, which is true, and the timer shows it ended (decision '
        'D61 (h))', () {
      final recorded = TimerRecord(startedAt: t0, held: preBreathe.length);
      final later = t0.add(preBreathe.length * 2);
      expect(
        timerPhase(preBreathe, recorded, later, keptGoing: true),
        TimerKeepingGoing(preBreathe.length * 2),
      );
      expect(
        timerPhase(preBreathe, recorded, later),
        const TimerReached(recorded: true, keepGoing: true),
      );
    });
  });

  group('settleTimers, when the screen opens or comes back', () {
    test('FIELD-45: a timer whose end passed while the application was away '
        'is ended AT ITS END, with the duration as its time held; one still '
        'running is listed with its end; one not run, one already stopped '
        'and a row without a timer give nothing', () {
      final now = t0.add(const Duration(hours: 2));
      final positiveStart = now.subtract(positive.length ~/ 2);
      final settlement = settleTimers(
        list: list,
        cellTypes: cellTypes,
        records: {
          'sidewinder.R35': start(t0),
          'sidewinder.R37': start(positiveStart),
          'sidewinder.R46': TimerRecord(
            startedAt: t0,
            held: preBreathe.length ~/ 3,
          ),
          'sidewinder.R42': start(t0),
          'sidewinder.R34': TimerRecord.none,
        },
        now: now,
      );
      expect(settlement.writes, [
        TimerWrite(
          'sidewinder.R35',
          TimerRecord(startedAt: t0, held: negative.length),
        ),
      ]);
      expect(settlement.running, [
        RunningTimer('sidewinder.R37', positiveStart.add(positive.length)),
      ]);
    });

    test('nothing to settle: an empty settlement', () {
      final settlement = settleTimers(
        list: list,
        cellTypes: cellTypes,
        records: const {},
        now: t0,
      );
      expect(settlement, TimerSettlement(const [], const []));
    });

    test('a timer that keeps going is not settled again: its time held is '
        'already the duration', () {
      final settlement = settleTimers(
        list: list,
        cellTypes: cellTypes,
        records: {
          'sidewinder.R46': TimerRecord(startedAt: t0, held: preBreathe.length),
        },
        now: t0.add(preBreathe.length * 4),
      );
      expect(settlement.writes, isEmpty);
      expect(settlement.running, isEmpty);
    });
  });

  group('timersAtClosing: a timer still running when the run closes '
      '(decision D61 (h))', () {
    test('FIELD-45: before its end, the time elapsed; past its end and not '
        'recorded, the duration; keeping going, the time elapsed; stopped '
        'or not run, nothing', () {
      final now = t0.add(const Duration(hours: 1));
      final negativeStart = now.subtract(negative.length ~/ 3);
      final writes = timersAtClosing(
        list: list,
        cellTypes: cellTypes,
        records: {
          'sidewinder.R35': start(negativeStart),
          'sidewinder.R37': start(t0),
          'sidewinder.R46': TimerRecord(
            startedAt: now.subtract(preBreathe.length * 2),
            held: preBreathe.length,
          ),
        },
        keptGoing: const {'sidewinder.R46'},
        now: now,
      );
      expect(writes, [
        TimerWrite(
          'sidewinder.R35',
          TimerRecord(startedAt: negativeStart, held: negative.length ~/ 3),
        ),
        TimerWrite(
          'sidewinder.R37',
          TimerRecord(startedAt: t0, held: positive.length),
        ),
        TimerWrite(
          'sidewinder.R46',
          TimerRecord(
            startedAt: now.subtract(preBreathe.length * 2),
            held: preBreathe.length * 2,
          ),
        ),
      ]);
    });

    test('without "keep going" chosen, a timer at its end gives nothing '
        'more at the closing', () {
      final writes = timersAtClosing(
        list: list,
        cellTypes: cellTypes,
        records: {
          'sidewinder.R46': TimerRecord(startedAt: t0, held: preBreathe.length),
          'sidewinder.R35': TimerRecord(
            startedAt: t0,
            held: negative.length ~/ 2,
          ),
        },
        now: t0.add(const Duration(hours: 1)),
      );
      expect(writes, isEmpty);
    });

    test('a time elapsed with microseconds is cut to the millisecond, never '
        'rounded up to reach the duration', () {
      final stopAt =
          negative.length -
          const Duration(milliseconds: 1) +
          const Duration(microseconds: 999);
      final stopped = stopTimer(negative, start(t0), t0.add(stopAt))!;
      expect(stopped.held, negative.length - const Duration(milliseconds: 1));
      expect(negative.duration.reachedBy(stopped.held!), isFalse);
    });
  });

  group('a clock that moved back never gives a negative time', () {
    final started = start(t0);
    final before = t0.subtract(const Duration(minutes: 10));

    test('running: the time elapsed is zero, the time left the whole '
        'duration, and the phase says that the clock moved back', () {
      expect(
        timerPhase(negative, started, before),
        TimerRunning(
          elapsed: Duration.zero,
          remaining: negative.length,
          endsAt: t0.add(negative.length),
          clockMovedBack: true,
        ),
      );
      expect(settleTimer(negative, started, before), isNull);
      final settlement = settleTimers(
        list: list,
        cellTypes: cellTypes,
        records: {'sidewinder.R35': started},
        now: before,
      );
      expect(settlement.writes, isEmpty);
      expect(settlement.running, [
        RunningTimer('sidewinder.R35', t0.add(negative.length)),
      ]);
    });

    test('stopped then: the time held is zero, never negative (decision of '
        'this task: what was held cannot be measured, and the shortest time '
        'is recorded, which the rules judge as stopped before its '
        'duration)', () {
      final stopped = stopTimer(negative, started, before)!;
      expect(stopped.held, Duration.zero);
      expect(stopped.held!.isNegative, isFalse);
      expect(negative.duration.reachedBy(stopped.held!), isFalse);
    });

    test('keeping going then: the time held is never below the duration '
        'already reached', () {
      final recorded = TimerRecord(startedAt: t0, held: preBreathe.length);
      expect(
        timerPhase(preBreathe, recorded, before, keptGoing: true),
        TimerKeepingGoing(preBreathe.length),
      );
      expect(
        stopTimer(preBreathe, recorded, before, keptGoing: true)!.held,
        preBreathe.length,
      );
    });

    test('a record never holds a negative time held', () {
      expect(
        () => TimerRecord(startedAt: t0, held: -oneMicrosecond),
        throwsArgumentError,
      );
    });
  });

  group('"run again" OVERWRITES the earlier time held (decision D61 (h))', () {
    test('after a stop: the new start clears the time held, and its end '
        'records the duration alone', () {
      final first = stopTimer(
        negative,
        start(t0),
        t0.add(negative.length ~/ 4),
      )!;
      expect(canStart(timerPhase(negative, first, t0)), isTrue);
      final t1 = t0.add(const Duration(minutes: 20));
      final again = startTimer(negative, first, t1)!;
      expect(again, TimerRecord(startedAt: t1, held: null));
      expect(
        timerPhase(negative, again, t1.add(negative.length ~/ 2)),
        isA<TimerRunning>(),
      );
      expect(
        settleTimer(negative, again, t1.add(negative.length))!.held,
        negative.length,
      );
      final stoppedAgain = stopTimer(
        negative,
        again,
        t1.add(negative.length ~/ 2),
      )!;
      expect(stoppedAgain.held, negative.length ~/ 2);
    });

    test('after an end: the new start runs from its own instant', () {
      final ended = TimerRecord(startedAt: t0, held: positive.length);
      expect(
        canStart(timerPhase(positive, ended, t0.add(positive.length))),
        isTrue,
      );
      final t1 = t0.add(positive.length * 2);
      final again = startTimer(positive, ended, t1)!;
      final stopAt = positive.length ~/ 5;
      expect(stopTimer(positive, again, t1.add(stopAt))!.held, stopAt);
    });

    test('a timer that runs or keeps going cannot be started again', () {
      final running = start(t0);
      expect(canStart(timerPhase(negative, running, t0)), isFalse);
      expect(
        startTimer(negative, running, t0.add(negative.length ~/ 2)),
        isNull,
      );
      final keepingGoing = TimerRecord(startedAt: t0, held: preBreathe.length);
      final later = t0.add(preBreathe.length);
      expect(
        canStart(timerPhase(preBreathe, keepingGoing, later, keptGoing: true)),
        isFalse,
      );
      expect(
        startTimer(preBreathe, keepingGoing, later, keptGoing: true),
        isNull,
      );
      expect(
        startTimer(preBreathe, keepingGoing, later),
        TimerRecord(startedAt: later, held: null),
        reason: 'ended, without "keep going": it can run again',
      );
    });
  });
}
