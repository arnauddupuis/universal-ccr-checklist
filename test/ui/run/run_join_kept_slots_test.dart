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

// The slots that the join of the run screen keeps (RunTimersJoin.keptSlots,
// lib/ui/run/run_join.dart; round K18): the number of the row of every
// timer whose alert may still ring, so that `cancelStale` cancels only the
// alert of a timer stopped before its end, or never started. One case per
// phase (the review of K18, S1: a fault that did not keep a timer reached
// with its end written was caught by no test; its effect: an alert of an
// ENDED timer still pending late, with its end already written, cancelled
// by a second join).
//
// The timed rows are R35, R37 and R46 of the SHIPPED Sidewinder list
// (join_fixtures.dart): every duration comes from the generated file. TEST
// FIXTURES, INVENTED: the instants of the starts and of the clock, the run.
import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/ui/run/run_join.dart';

import 'join_fixtures.dart';

/// FIELD-44. REQUIREMENTS.md, line 92, "End of a timer".
const String _field44 =
    'REQUIREMENTS.md, line 92: "The phone also alerts when the application '
    'is in the background or the phone is locked."';

void main() {
  final shipped = Shipped.read();
  // INVENTED: the instant the join reads the run at.
  final at = t0;

  /// The run of the three timed rows, R37 with [record], the two others
  /// never started.
  RunView withR37(TimerRecord record) =>
      timedRunView(shipped, records: {r37: record});

  Set<int> keptOf(RunView view) => RunTimersJoin.keptSlots(view, at);

  final r37number = shipped.numberOf(r37);
  final r37length = timerOf(shipped, r37).length;

  group('FIELD-44 $_field44 The slots the join keeps, one case per phase of '
      'the timer (the review of K18, S1)', () {
    test('never started (ready): not kept', () {
      expect(keptOf(withR37(TimerRecord.none)), isEmpty);
    });

    test('running, before its end: kept', () {
      final record = TimerRecord(
        startedAt: at.subtract(const Duration(seconds: 1)),
      );
      expect(keptOf(withR37(record)), {r37number});
    });

    test('reached, its end NOT written yet (no time held, the end passed): '
        'kept', () {
      final record = TimerRecord(
        startedAt: at.subtract(r37length + const Duration(seconds: 1)),
      );
      expect(keptOf(withR37(record)), {r37number});
    });

    test('reached, its end WRITTEN (the time held is the duration): kept '
        '(an alert still pending late is not cancelled by a second join: '
        'docs/step-7/trip-release-package-15.md, "Results to read first", '
        '4)', () {
      final record = TimerRecord(
        startedAt: at.subtract(r37length + const Duration(seconds: 1)),
        held: r37length,
      );
      expect(keptOf(withR37(record)), {r37number});
    });

    test('kept going: the join reads it without the choices of the screen, '
        'so a time held equal to the duration reads as reached (kept), and '
        'no time held past the end too (kept)', () {
      final started = at.subtract(r37length * 2);
      expect(
        keptOf(withR37(TimerRecord(startedAt: started, held: r37length))),
        {r37number},
      );
      expect(keptOf(withR37(TimerRecord(startedAt: started))), {r37number});
    });

    test('stopped BEFORE its end (a time held below the duration): not '
        'kept', () {
      final record = TimerRecord(
        startedAt: at.subtract(const Duration(seconds: 10)),
        held: r37length - const Duration(milliseconds: 1),
      );
      expect(keptOf(withR37(record)), isEmpty);
    });

    test('stopped AFTER its end (kept going, then stopped: a time held above '
        'the duration): kept', () {
      final record = TimerRecord(
        startedAt: at.subtract(r37length * 2),
        held: r37length + const Duration(seconds: 1),
      );
      expect(keptOf(withR37(record)), {r37number});
    });

    test('a row whose number is null: no slot, also while its timer runs', () {
      final running = TimerRecord(
        startedAt: at.subtract(const Duration(seconds: 1)),
      );
      final view = timedRunView(shipped, records: {r37: running});
      final numbered = view.rows.firstWhere((r) => r.key == r37);
      final unnumbered = RunRowView(
        key: numbered.key,
        kind: numbered.kind,
        text: numbered.text,
        step: numbered.step,
        timed: numbered.timed,
      );
      final rows = [for (final r in view.rows) r.key == r37 ? unnumbered : r];
      expect(keptOf(shipped.runView(rows)), isEmpty);
    });

    test('a row whose timer is not a timed row (not supported in this '
        'version): no slot', () {
      final running = TimerRecord(
        startedAt: at.subtract(const Duration(seconds: 1)),
      );
      final rows = [
        shipped.rowView(
          r37,
          timed: RunTimedView(
            timer: const TimerNotSupported(TimerUnsupported.severalRoles),
            record: running,
            judgements: const [],
          ),
        ),
      ];
      expect(keptOf(shipped.runView(rows)), isEmpty);
    });

    test('several timers: each by its own phase', () {
      final view = timedRunView(
        shipped,
        records: {
          r35: TimerRecord(startedAt: at.subtract(const Duration(seconds: 1))),
          r37: TimerRecord(
            startedAt: at.subtract(const Duration(seconds: 10)),
            held: const Duration(seconds: 1),
          ),
        },
      );
      expect(keptOf(view), {shipped.numberOf(r35)});
    });
  });
}
