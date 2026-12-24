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

// Which timer a row has (rowTimerOf): the row's own decided role only,
// never the duration of another role (docs/HANDOFF.md, "Kept for later from
// M3", M6: "a timer asks a row only for its own decided role"); a duration
// not decided; a duration that this version cannot time; and the time
// shown, rounded so that the diver never reads zero while time remains.
//
// The rows here are INVENTED fixtures (identifiers "invented."), with
// invented numbers and questions, judged with the REAL generated cell types
// file, decoded as shipped. An expected duration of a general rule is read
// from that file through the rules, never typed.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/core/numbers/exact_decimal.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/format/format_values.dart';
import 'package:universal_ccr_checklist/rules/durations.dart';
import 'package:universal_ccr_checklist/rules/judgement.dart';
import 'package:universal_ccr_checklist/rules/timer_model.dart';

import 'support/timer_fixtures.dart';

/// TEST FIXTURE, INVENTED: a duration of the row, [number] [unit].
TimedDuration invented(
  String number,
  DurationUnit unit, {
  DurationKind kind = DurationKind.minimum,
  Decided<bool> keepGoing = const Known(true),
  StepRole? forRole,
}) => TimedDuration(
  number: Known(ExactDecimal.parse(number)),
  unit: Known(unit),
  kind: Known(kind),
  keepGoing: keepGoing,
  forRole: forRole,
);

void main() {
  final cellTypes = shippedCellTypes();
  Duration defaultOf(StepRole role) => (resolveDuration(
    inventedRow('D', roles: [Known(role)]),
    role,
    cellTypes,
  ) as ResolvedDuration).asDuration!;

  group('the role asked is the row\'s own decided role, or none', () {
    // The expected value: a Duration for a timed row of that length, or the
    // RowTimer itself.
    final cases = <(String, ChecklistRow, Object)>[
      (
        'a row with no role and its own duration: that duration',
        inventedRow('R1', durations: [invented('13', DurationUnit.seconds)]),
        const Duration(seconds: 13),
      ),
      (
        'a pre-breathe with no duration: no timer, never the default of a '
            'check (rules.md, R11, rule 1)',
        inventedRow('R2', roles: const [Known(StepRole.preBreathe)]),
        const NoTimer(),
      ),
      (
        'a pre-breathe whose duration is "default": no timer, as the time '
            'held gives it none (rules.md, R11.65)',
        inventedRow(
          'R3',
          roles: const [Known(StepRole.preBreathe)],
          durations: [DefaultDuration(keepGoing: const Known(true))],
        ),
        const NoTimer(),
      ),
      (
        'a row with no role and no duration: no timer',
        inventedRow('R4'),
        const NoTimer(),
      ),
      (
        'a row with no role and a duration for a role it does not have: no '
            'timer',
        inventedRow(
          'R5',
          durations: [
            invented(
              '13',
              DurationUnit.seconds,
              forRole: StepRole.positiveCheck,
            ),
          ],
        ),
        const NoTimer(),
      ),
    ];
    for (final (name, row, expected) in cases) {
      test(name, () {
        final got = rowTimerOf(row, cellTypes);
        if (expected is Duration) {
          expect(got, isA<TimedRow>());
          expect((got as TimedRow).length, expected);
        } else {
          expect(got, expected);
        }
      });
    }

    test('the positive check with no duration takes the default of the '
        'positive check, never that of the negative one', () {
      final got = rowTimerOf(
        inventedRow('R6', roles: const [Known(StepRole.positiveCheck)]),
        cellTypes,
      ) as TimedRow;
      expect(got.length, defaultOf(StepRole.positiveCheck));
      expect(got.duration.keepGoing, KeepGoing.notGiven);
      expect(got.keepGoingOffered, isFalse);
      expect(
        got.duration.generalRule,
        cellTypes.generalRules
            .singleWhere((g) => g.defaultFor == StepRole.positiveCheck)
            .id,
      );
    });
  });

  group('a row whose one role is not decided', () {
    test('its one duration given without a role is its duration whatever '
        'the answer (rules.md, R11, rule 1; the pre-breathe of the draft '
        'Sidewinder before Q27)', () {
      final row = inventedRow(
        'R7',
        roles: const [Undecided('invented.Q1')],
        durations: [invented('7', DurationUnit.minutes)],
      );
      final got = rowTimerOf(row, cellTypes) as TimedRow;
      expect(got.length, const Duration(minutes: 7));
      expect(got.duration.generalRule, isNull);
    });

    test('"default" waits for the question of the role: never the default '
        'of a role it may not have', () {
      final row = inventedRow(
        'R8',
        roles: const [Undecided('invented.Q1')],
        durations: [DefaultDuration(keepGoing: const Known(true))],
      );
      expect(
        rowTimerOf(row, cellTypes),
        const TimerNotDecided(WaitsFor('invented.Q1')),
      );
    });

    test('no duration waits for the question of the role: a check would '
        'have a default, a pre-breathe none', () {
      final row = inventedRow('R9', roles: const [Undecided('invented.Q1')]);
      expect(
        rowTimerOf(row, cellTypes),
        const TimerNotDecided(WaitsFor('invented.Q1')),
      );
    });

    test('an undecided duration without a role keeps its own question', () {
      final row = inventedRow(
        'R10',
        roles: const [Undecided('invented.Q1')],
        durations: const [UndecidedDuration('invented.Q2')],
      );
      expect(
        rowTimerOf(row, cellTypes),
        const TimerNotDecided(WaitsFor('invented.Q2')),
      );
    });
  });

  group('not decided, not supported', () {
    test('a duration not decided offers no timer, with its question', () {
      final row = inventedRow(
        'R11',
        durations: const [UndecidedDuration('invented.Q3')],
      );
      expect(
        rowTimerOf(row, cellTypes),
        const TimerNotDecided(WaitsFor('invented.Q3')),
      );
    });

    test('a row with several roles has no timer in this version (map of M6, '
        'open point O8): the run stores one timer per step', () {
      final row = inventedRow(
        'R12',
        roles: const [
          Known(StepRole.negativeCheck),
          Known(StepRole.positiveCheck),
        ],
      );
      expect(
        rowTimerOf(row, cellTypes),
        const TimerNotSupported(TimerUnsupported.severalRoles),
      );
    });

    test('a duration that is not a whole number of milliseconds cannot be '
        'timed: the run stores milliseconds, and the end would record less '
        'than the duration', () {
      final row = inventedRow(
        'R13',
        durations: [invented('0.0005', DurationUnit.seconds)],
      );
      expect(
        rowTimerOf(row, cellTypes),
        const TimerNotSupported(TimerUnsupported.notWholeMilliseconds),
      );
    });

    test('a duration below the microsecond cannot be timed either', () {
      final row = inventedRow(
        'R14',
        durations: [invented('0.0000005', DurationUnit.seconds)],
      );
      expect(
        rowTimerOf(row, cellTypes),
        const TimerNotSupported(TimerUnsupported.notWholeMilliseconds),
      );
    });

    test('a duration that no Duration holds cannot be timed', () {
      final row = inventedRow(
        'R15',
        durations: [invented('9000000000000000000', DurationUnit.minutes)],
      );
      expect(
        rowTimerOf(row, cellTypes),
        const TimerNotSupported(TimerUnsupported.tooLong),
      );
    });

    test('"keep going" not decided: the timer runs, and "keep going" is not '
        'offered at its end, also when the screen asks for it', () {
      final row = inventedRow(
        'R16',
        durations: [
          invented(
            '13',
            DurationUnit.seconds,
            keepGoing: const Undecided('invented.Q4'),
          ),
        ],
      );
      final timed = rowTimerOf(row, cellTypes) as TimedRow;
      expect(timed.duration.keepGoing, KeepGoing.notDecided);
      expect(timed.duration.keepGoingQuestion, 'invented.Q4');
      final recorded = TimerRecord(startedAt: t0, held: timed.length);
      final later = t0.add(timed.length * 2);
      expect(
        timerPhase(timed, recorded, later, keptGoing: true),
        const TimerReached(recorded: true, keepGoing: false),
      );
      expect(stopTimer(timed, recorded, later, keptGoing: true), isNull);
    });
  });

  group('the time shown: the time left rounded UP, the time elapsed rounded '
      'down', () {
    final timed = rowTimerOf(
      inventedRow(
        'R17',
        durations: [
          invented('13', DurationUnit.seconds, kind: DurationKind.maximum),
        ],
      ),
      cellTypes,
    ) as TimedRow;
    final started = startTimer(timed, TimerRecord.none, t0)!;
    const second = Duration(seconds: 1);
    final cases = <(Duration, Duration, Duration)>[
      // (time since the start, time left shown, time elapsed shown)
      (Duration.zero, timed.length, Duration.zero),
      (oneMicrosecond, timed.length, Duration.zero),
      (second - oneMicrosecond, timed.length, Duration.zero),
      (second, timed.length - second, second),
      (second + oneMicrosecond, timed.length - second, second),
      (
        timed.length - second - oneMicrosecond,
        second * 2,
        timed.length - second * 2,
      ),
      (timed.length - second, second, timed.length - second),
      (timed.length - oneMicrosecond, second, timed.length - second),
    ];
    for (final (since, left, elapsed) in cases) {
      test('$since after the start: $left left, $elapsed elapsed', () {
        final phase = timerPhase(timed, started, t0.add(since)) as TimerRunning;
        expect(phase.shownRemaining, left);
        expect(phase.shownElapsed, elapsed);
        expect(phase.shownRemaining, greaterThan(Duration.zero));
      });
    }

    test('keeping going shows the time elapsed rounded down', () {
      final preBreathe = rowTimerOf(
        inventedRow(
          'R18',
          roles: const [Known(StepRole.preBreathe)],
          durations: [invented('2', DurationUnit.minutes)],
        ),
        cellTypes,
      ) as TimedRow;
      final phase = timerPhase(
        preBreathe,
        TimerRecord(startedAt: t0, held: preBreathe.length),
        t0.add(preBreathe.length + second - oneMicrosecond),
        keptGoing: true,
      ) as TimerKeepingGoing;
      expect(phase.shownElapsed, preBreathe.length);
    });
  });

  group('a record of a time held without a start', () {
    final timed = rowTimerOf(
      inventedRow('R19', durations: [invented('13', DurationUnit.seconds)]),
      cellTypes,
    ) as TimedRow;
    test('shows what it holds, and keeps going nowhere', () {
      expect(
        timerPhase(timed, TimerRecord(held: timed.length), t0, keptGoing: true),
        const TimerReached(recorded: true, keepGoing: true),
      );
      expect(
        timerPhase(timed, TimerRecord(held: timed.length * 2), t0),
        TimerStopped(held: timed.length * 2, reached: true),
      );
    });
  });

  test('the model is pure: no Flutter, no clock of its own, no file of the '
      'layer, the start or the platform', () {
    final source = File('lib/rules/timer_model.dart').readAsStringSync();
    for (final forbidden in [
      'package:flutter',
      'dart:io',
      'dart:async',
      'data/db/',
      'startup/',
      'platform/',
      'DateTime.now',
      'Stopwatch',
      'clock.dart',
    ]) {
      expect(source, isNot(contains(forbidden)), reason: forbidden);
    }
    for (final call in ['Timer(', 'Timer.']) {
      expect(
        source,
        isNot(contains(RegExp('(?<![A-Za-z])${RegExp.escape(call)}'))),
        reason: call,
      );
    }
  });
}
