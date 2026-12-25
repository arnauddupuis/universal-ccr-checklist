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

// "A past checklist typed by hand", in the layer (round B of his answers of
// 2026-12-25). REQUIREMENTS.md, line 172: "They are not shown when a
// scanned sheet or a past checklist typed by hand is validated: it is a past
// sheet." Follow-up FU8 of docs/step-7/questions-for-arnaud.md (line 83):
// "When is a checklist "a past checklist typed by hand": a) as soon as you
// change its date to an earlier day; b) something else, in your words."; his
// words, line 85: "a". The layer writes the origin `typed` that the schema
// already holds (lib/data/db/schema.drift, `runs.origin`) in the transaction
// that writes the date; no schema change.
//
// Not settled by his words, and held here as it is built: a date changed
// back, or to a later day, keeps the run typed (follow-up FU18 (a) asks
// him); only `RunOrigin.afterDateChange` changes if he answers otherwise.
//
// Every date and time is an INVENTED TEST FIXTURE (support.dart).
import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/core/dates/calendar_date.dart';
import 'package:universal_ccr_checklist/core/dates/clock_time.dart';
import 'package:universal_ccr_checklist/data/db/local_database.dart';

import 'support.dart';

/// The date of [startInventedRun], an INVENTED TEST FIXTURE.
final CalendarDate _started = CalendarDate(2026, 1, 2);

/// The origin of the run [runId] as the layer reads it back.
Future<RunOrigin> _origin(LocalDatabase db, int runId) async =>
    (await db.run(runId))!.origin;

void main() {
  group('RunOrigin.afterDateChange, the one function', () {
    final day = CalendarDate(2026, 3, 15);
    final earlier = CalendarDate(2026, 3, 14);
    final later = CalendarDate(2026, 3, 16);

    test('FU8 (his "a", questions-for-arnaud.md line 85): a run made in the '
        'application whose date moves to an earlier day becomes typed', () {
      expect(
        RunOrigin.app.afterDateChange(before: day, after: earlier),
        RunOrigin.typed,
      );
      // An earlier year, an earlier month: an earlier day too.
      expect(
        RunOrigin.app.afterDateChange(
          before: day,
          after: CalendarDate(2025, 12, 31),
        ),
        RunOrigin.typed,
      );
    });

    test('FU8: the same day (whatever the time) or a later day is not an '
        'earlier day: a run made in the application stays so', () {
      for (final after in [day, later, CalendarDate(2027, 1, 1)]) {
        expect(
          RunOrigin.app.afterDateChange(before: day, after: after),
          RunOrigin.app,
          reason: '$after',
        );
      }
    });

    test('NOT SETTLED, FU18 (a) asks him: a run already typed stays typed '
        'whatever its date becomes (back, later, the same); a scanned run '
        'stays scanned (the import is not built)', () {
      for (final origin in [RunOrigin.typed, RunOrigin.scanned]) {
        for (final after in [earlier, day, later]) {
          expect(
            origin.afterDateChange(before: day, after: after),
            origin,
            reason: '$origin $after',
          );
        }
      }
    });
  });

  group('saveRunDateTime writes the origin with the date', () {
    test('CHK-47 (the layer), REQUIREMENTS.md line 172: "They are not shown '
        'when a scanned sheet or a past checklist typed by hand is '
        'validated: it is a past sheet." A run started in the application '
        'is app; an earlier time of the same day and a later day keep it '
        'app; an earlier day makes it typed, with the new date and time '
        'written; changed back to the day it started, or to a later day, it '
        'stays typed (FU18 (a), not settled)', () async {
      final db = await openIn(testFolder());
      addTearDown(db.close);
      final s = await seed(db);
      final runId = await startInventedRun(db, s);
      expect((await db.run(runId))!.date, _started);
      expect(await _origin(db, runId), RunOrigin.app);

      // An earlier time of the same day.
      await db.saveRunDateTime(runId, _started, ClockTime(1, 0));
      expect(await _origin(db, runId), RunOrigin.app);
      // A later day.
      final later = CalendarDate(2026, 1, 3);
      await db.saveRunDateTime(runId, later, null);
      expect(await _origin(db, runId), RunOrigin.app);
      // Back to the day it started: earlier than the day it had (the 3rd).
      await db.saveRunDateTime(runId, _started, ClockTime(3, 4));
      expect(await _origin(db, runId), RunOrigin.typed);

      final run = (await db.run(runId))!;
      expect(run.date, _started);
      expect(run.time, ClockTime(3, 4));
      expect(run.status, RunStatus.inProgress);

      // FU18 (a), not answered: it stays typed.
      await db.saveRunDateTime(runId, later, null);
      expect(await _origin(db, runId), RunOrigin.typed);
      await db.saveRunDateTime(runId, CalendarDate(2026, 1, 1), null);
      expect(await _origin(db, runId), RunOrigin.typed);
    });

    test('CHK-47 (the layer): a run whose date is never moved to an earlier '
        'day stays app, and closes app', () async {
      final db = await openIn(testFolder());
      addTearDown(db.close);
      final s = await seed(db);
      final runId = await startInventedRun(db, s);
      await db.saveRunDateTime(runId, _started, ClockTime(21, 0));
      await db.completeRun(runId);
      expect(await _origin(db, runId), RunOrigin.app);
      expect(await db.verifyRunHash(runId), isNull);
    });

    test('a typed run closes typed, its hash (which holds the origin, '
        'docs/step-7/database.md, "The hash of a closed run") verifies, also '
        'after the file is reopened; a closed run refuses a new date and '
        'keeps both its date and its origin', () async {
      final dir = testFolder();
      var db = await openIn(dir);
      final s = await seed(db);
      final runId = await startInventedRun(db, s);
      final earlier = CalendarDate(2025, 12, 31);
      await db.saveRunDateTime(runId, earlier, null);
      await db.abortRun(runId, reason: null);
      expect(await _origin(db, runId), RunOrigin.typed);
      expect(await db.verifyRunHash(runId), isNull);

      await expectLater(
        db.saveRunDateTime(runId, CalendarDate(2025, 12, 1), null),
        throwsA(isA<ClosedRunException>()),
      );
      final kept = (await db.run(runId))!;
      expect(kept.date, earlier);
      expect(kept.origin, RunOrigin.typed);

      await db.close();
      db = await openIn(dir);
      addTearDown(db.close);
      expect(await _origin(db, runId), RunOrigin.typed);
      expect(await db.verifyRunHash(runId), isNull);
    });

    test('no run: a StateError, as before', () async {
      final db = await openIn(testFolder());
      addTearDown(db.close);
      await seed(db);
      await expectLater(
        db.saveRunDateTime(999, _started, null),
        throwsStateError,
      );
    });
  });
}
