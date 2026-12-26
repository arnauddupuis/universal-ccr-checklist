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
// words, line 85: "a". Decision D131 (c) of docs/step-7/decisions.md: THE
// ORIGIN FOLLOWS THE DATE. A run in progress is `typed` exactly when its date
// is an earlier calendar day than the day it was started (`started_at`, read
// in the local time of the phone), `app` otherwise; the layer writes it in
// the same UPDATE as the date at every save, so the last save decides. No
// schema change: the schema already holds `typed` (lib/data/db/schema.drift,
// `runs.origin`).
//
// Not settled by his words: back to the day of the start, or to a later day,
// the run is `app` again (follow-up FU18 (a) asks him; decision D131 (c)
// takes it as the safe side until he answers).
//
// Every date and time is an INVENTED TEST FIXTURE (support.dart, and the
// clocks below). The layer tests run on a clock given in LOCAL time at noon,
// so that the day of the start is the same in every time zone of the
// machine.
import 'package:drift/drift.dart'
    show ApplyInterceptor, QueryExecutor, QueryInterceptor, TransactionExecutor;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/core/dates/calendar_date.dart';
import 'package:universal_ccr_checklist/core/dates/clock_time.dart';
import 'package:universal_ccr_checklist/data/db/app_database.dart'
    show AppDriftDatabase;
import 'package:universal_ccr_checklist/data/db/drift_local_database.dart'
    show DriftLocalDatabase;
import 'package:universal_ccr_checklist/data/db/local_database.dart';

import 'support.dart';

/// The date of [startInventedRun], an INVENTED TEST FIXTURE.
final CalendarDate _started = CalendarDate(2026, 1, 2);

/// The clock of the phone when the run starts, in local time: noon of
/// [_started] (INVENTED).
DateTime _noon() => DateTime(2026, 1, 2, 12);

/// The origin of the run [runId] as the layer reads it back.
Future<RunOrigin> _origin(LocalDatabase db, int runId) async =>
    (await db.run(runId))!.origin;

/// The wall clock of a time zone [offset] from UTC at [instant]: a DateTime
/// whose fields are those the phone shows there (the function reads the day
/// of a moment in its own zone).
DateTime _wall(DateTime instant, Duration offset) =>
    instant.toUtc().add(offset);

/// Every UPDATE the connection runs, with its arguments, and whether it ran
/// in a transaction.
class _Updates extends QueryInterceptor {
  final List<(String, List<Object?>, bool)> updates = [];
  int transactions = 0;

  @override
  TransactionExecutor beginTransaction(QueryExecutor parent) {
    transactions++;
    return super.beginTransaction(parent);
  }

  @override
  Future<int> runUpdate(QueryExecutor e, String statement, List<Object?> a) {
    updates.add((statement, a, e is TransactionExecutor));
    return super.runUpdate(e, statement, a);
  }
}

void main() {
  group('RunOrigin.ofRunInProgress, the one function', () {
    final day = CalendarDate(2026, 3, 15);

    test('FU8 (his "a", questions-for-arnaud.md line 85): a date on an '
        'earlier calendar day than the day of the start is a past checklist '
        'typed by hand', () {
      for (final date in [
        CalendarDate(2026, 3, 14),
        CalendarDate(2026, 2, 28),
        CalendarDate(2025, 12, 31),
      ]) {
        for (final at in [
          DateTime(2026, 3, 15),
          DateTime(2026, 3, 15, 23, 59),
        ]) {
          expect(
            RunOrigin.ofRunInProgress(date: date, startedAt: at),
            RunOrigin.typed,
            reason: '$date $at',
          );
        }
      }
    });

    test('FU8: the day of the start (whatever the time of the start) or a '
        'later day is not an earlier day: run in the application; FU18 (a) '
        'not answered, decision D131 (c): a date brought back from an '
        'earlier day is decided the same, with no memory', () {
      for (final date in [
        day,
        CalendarDate(2026, 3, 16),
        CalendarDate(2027, 1, 1),
      ]) {
        for (final at in [
          DateTime(2026, 3, 15),
          DateTime(2026, 3, 15, 0, 1),
          DateTime(2026, 3, 15, 21),
          DateTime(2026, 3, 15, 23, 59, 59),
        ]) {
          expect(
            RunOrigin.ofRunInProgress(date: date, startedAt: at),
            RunOrigin.app,
            reason: '$date $at',
          );
        }
      }
    });

    test('THE LIMIT, a change of time zone: the day of the start is read in '
        'the zone of the phone at the save. Further EAST, a run started late '
        'in the evening reads as started the next day: its date untouched is '
        'then an earlier day (typed, no lines); further WEST, a run started '
        'early in the morning reads as started the day before: a date moved '
        'back one day reads as the day of the start (app, the lines '
        'shown)', () {
      // INVENTED: started at 23:30 in UTC+1, dated that day.
      final evening = DateTime.utc(2026, 3, 14, 22, 30);
      final eveningDay = CalendarDate(2026, 3, 14);
      expect(
        RunOrigin.ofRunInProgress(
          date: eveningDay,
          startedAt: _wall(evening, const Duration(hours: 1)),
        ),
        RunOrigin.app,
      );
      expect(
        RunOrigin.ofRunInProgress(
          date: eveningDay,
          startedAt: _wall(evening, const Duration(hours: 3)),
        ),
        RunOrigin.typed,
      );
      // INVENTED: started at 00:30 in UTC+1, dated that day, then moved one
      // day back.
      final morning = DateTime.utc(2026, 3, 14, 23, 30);
      final dayBefore = CalendarDate(2026, 3, 14);
      expect(
        RunOrigin.ofRunInProgress(
          date: dayBefore,
          startedAt: _wall(morning, const Duration(hours: 1)),
        ),
        RunOrigin.typed,
      );
      expect(
        RunOrigin.ofRunInProgress(
          date: dayBefore,
          startedAt: _wall(morning, const Duration(hours: -1)),
        ),
        RunOrigin.app,
      );
    });

    test('THE LIMIT, the clock of the phone: the function reads no clock, so '
        'a change of the clock after the start changes nothing; a clock one '
        'day ahead when the run started gave a start day one day ahead, and '
        'the date set right afterwards is an earlier day: typed', () {
      // INVENTED: the clock showed 2026-03-16 at the start, the run was
      // dated so; the diver sets the true day, 2026-03-15.
      final wrong = DateTime(2026, 3, 16, 9);
      expect(
        RunOrigin.ofRunInProgress(
          date: CalendarDate(2026, 3, 16),
          startedAt: wrong,
        ),
        RunOrigin.app,
      );
      expect(
        RunOrigin.ofRunInProgress(date: day, startedAt: wrong),
        RunOrigin.typed,
      );
    });
  });

  group('saveRunDateTime writes the origin with the date', () {
    test('CHK-47 (the layer), REQUIREMENTS.md line 172: "They are not shown '
        'when a scanned sheet or a past checklist typed by hand is '
        'validated: it is a past sheet." A run started in the application '
        'is app; an earlier time of the day of the start and a later day '
        'keep it app; an earlier day makes it typed, with the new date and '
        'time written; back to the day of the start, app again; a later day, '
        'app; an earlier day once more, typed (decision D131 (c), FU18 (a) '
        'not answered)', () async {
      final db = await openLocalDatabaseAt(testFolder(), _noon);
      addTearDown(db.close);
      final s = await seed(db);
      final runId = await startInventedRun(db, s);
      expect((await db.run(runId))!.date, _started);
      expect(await _origin(db, runId), RunOrigin.app);

      await db.saveRunDateTime(runId, _started, ClockTime(1, 0));
      expect(await _origin(db, runId), RunOrigin.app);
      await db.saveRunDateTime(runId, CalendarDate(2026, 1, 3), null);
      expect(await _origin(db, runId), RunOrigin.app);
      await db.saveRunDateTime(
        runId,
        CalendarDate(2026, 1, 1),
        ClockTime(3, 4),
      );
      expect(await _origin(db, runId), RunOrigin.typed);
      final run = (await db.run(runId))!;
      expect(run.date, CalendarDate(2026, 1, 1));
      expect(run.time, ClockTime(3, 4));
      expect(run.status, RunStatus.inProgress);

      await db.saveRunDateTime(runId, _started, ClockTime(3, 4));
      expect(await _origin(db, runId), RunOrigin.app);
      await db.saveRunDateTime(runId, CalendarDate(2026, 1, 3), null);
      expect(await _origin(db, runId), RunOrigin.app);
      await db.saveRunDateTime(runId, CalendarDate(2025, 12, 31), null);
      expect(await _origin(db, runId), RunOrigin.typed);
    });

    test('CHK-47 (the layer): a date typed digit by digit, each valid date '
        'saved, decides by its last save only (the review 1 of round B of '
        'his answers of 2026-12-25, M1): through an earlier day to the day '
        'of the start or later, app; through a later day to an earlier day, '
        'typed', () async {
      final db = await openLocalDatabaseAt(testFolder(), _noon);
      addTearDown(db.close);
      final s = await seed(db);
      final runId = await startInventedRun(db, s);
      // INVENTED: 2026-01-02 to 2026-01-03 through 2025-01-03.
      for (final date in [
        CalendarDate(2025, 1, 2),
        CalendarDate(2025, 1, 3),
        CalendarDate(2026, 1, 3),
      ]) {
        await db.saveRunDateTime(runId, date, null);
      }
      expect(await _origin(db, runId), RunOrigin.app);
      // INVENTED: back to 2026-01-02 through 2025-01-02.
      await db.saveRunDateTime(runId, CalendarDate(2025, 1, 3), null);
      await db.saveRunDateTime(runId, CalendarDate(2025, 1, 2), null);
      await db.saveRunDateTime(runId, _started, null);
      expect(await _origin(db, runId), RunOrigin.app);
      // INVENTED: to 2025-12-02 through 2026-12-02.
      await db.saveRunDateTime(runId, CalendarDate(2026, 12, 2), null);
      expect(await _origin(db, runId), RunOrigin.app);
      await db.saveRunDateTime(runId, CalendarDate(2025, 12, 2), null);
      expect(await _origin(db, runId), RunOrigin.typed);
    });

    test('CHK-47 (the layer): a run started one evening, its date untouched, '
        'its time saved the next morning and completed then, is app and '
        'closes app', () async {
      // INVENTED: 21:00 on the day of the run, then 10:00 the next day, in
      // local time.
      var now = DateTime(2026, 1, 2, 21);
      final db = await openLocalDatabaseAt(testFolder(), () => now);
      addTearDown(db.close);
      final s = await seed(db);
      final runId = await startInventedRun(db, s);
      now = DateTime(2026, 1, 3, 10);
      await db.saveRunDateTime(runId, _started, ClockTime(21, 0));
      expect(await _origin(db, runId), RunOrigin.app);
      await db.completeRun(runId);
      expect(await _origin(db, runId), RunOrigin.app);
      expect(await db.verifyRunHash(runId), isNull);
    });

    test('a typed run closes typed, its hash (which holds the origin, '
        'docs/step-7/database.md, "The hash of a closed run") verifies, also '
        'after the file is reopened; a closed run refuses a new date and '
        'keeps both its date and its origin', () async {
      final dir = testFolder();
      var db = await openLocalDatabaseAt(dir, _noon);
      final s = await seed(db);
      final runId = await startInventedRun(db, s);
      final earlier = CalendarDate(2025, 12, 31);
      await db.saveRunDateTime(runId, earlier, null);
      await db.abortRun(runId, reason: null);
      expect(await _origin(db, runId), RunOrigin.typed);
      expect(await db.verifyRunHash(runId), isNull);

      await expectLater(
        db.saveRunDateTime(runId, _started, null),
        throwsA(isA<ClosedRunException>()),
      );
      final kept = (await db.run(runId))!;
      expect(kept.date, earlier);
      expect(kept.origin, RunOrigin.typed);

      await db.close();
      db = await openLocalDatabaseAt(dir, _noon);
      addTearDown(db.close);
      expect(await _origin(db, runId), RunOrigin.typed);
      expect(await db.verifyRunHash(runId), isNull);
    });

    test('a scanned run keeps its origin whatever its date (the import of a '
        'scanned sheet is not built, milestone M9)', () async {
      final db = await openLocalDatabaseAt(testFolder(), _noon);
      addTearDown(db.close);
      final s = await seed(db);
      final runId = await db.startRun(
        NewRun(
          unitId: s.unitId,
          definitionId: s.definitionId,
          date: _started,
          origin: RunOrigin.scanned,
          cellTypesJson: inventedCellTypesJson,
          appTextsJson: inventedAppTextsJson,
        ),
      );
      for (final date in [CalendarDate(2025, 12, 31), _started]) {
        await db.saveRunDateTime(runId, date, null);
        expect(await _origin(db, runId), RunOrigin.scanned);
        expect((await db.run(runId))!.date, date);
      }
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

    test('the origin is written in the SAME UPDATE as the date, inside one '
        'transaction (the review 1 of round B of his answers of 2026-12-25, '
        'S1; review 2, S-c)', () async {
      final updates = _Updates();
      final db = DriftLocalDatabase(
        AppDriftDatabase(NativeDatabase.memory().interceptWith(updates)),
        now: _noon,
      );
      addTearDown(db.close);
      final s = await seed(db);
      final runId = await startInventedRun(db, s);
      for (final (date, origin) in [
        (CalendarDate(2026, 1, 1), 'typed'),
        (_started, 'app'),
      ]) {
        updates.updates.clear();
        updates.transactions = 0;
        await db.saveRunDateTime(runId, date, ClockTime(5, 6));
        expect(updates.transactions, 1);
        final ofRuns = [
          for (final u in updates.updates)
            if (u.$1.contains('"runs"')) u,
        ];
        expect(ofRuns, hasLength(1), reason: '${updates.updates}');
        final (statement, args, inTransaction) = ofRuns.single;
        expect(inTransaction, isTrue);
        for (final column in ['"run_date"', '"run_time"', '"origin"']) {
          expect(statement, contains(column));
        }
        expect(args, containsAll([date.format(), '05:06', origin]));
        expect(await _origin(db, runId), RunOrigin.values.byName(origin));
      }
    });
  });

  group('the origin is decided again only when the DATE written differs from '
      'the date stored (review of round B of his answers of 2026-12-25, S2)', () {
    test('CHK-47 (the layer), REQUIREMENTS.md line 172: "They are not shown '
        'when a scanned sheet or a past checklist typed by hand is '
        'validated: it is a past sheet." A move of time zone further EAST: a '
        'run whose date was never changed, whose day of the start the phone '
        'now reads one day later, stays app at a save of its time alone, and '
        'completes app', () async {
      // INVENTED: a run started late in the evening of 2026-01-02 and dated
      // so; after a move further east, the phone reads the moment of its
      // start on 2026-01-03. The process cannot change its time zone: the
      // moment written is chosen so that it reads 2026-01-03 here, while
      // the run is dated 2026-01-02 (what the move gives).
      var now = DateTime(2026, 1, 3, 1);
      final db = await openLocalDatabaseAt(testFolder(), () => now);
      addTearDown(db.close);
      final s = await seed(db);
      final runId = await startInventedRun(db, s);
      final run = (await db.run(runId))!;
      expect(run.date, _started);
      expect(
        CalendarDate.fromDateTime(run.startedAt.toLocal()),
        isNot(_started),
      );
      expect(
        RunOrigin.ofRunInProgress(
          date: _started,
          startedAt: run.startedAt.toLocal(),
        ),
        RunOrigin.typed,
        reason: 'the fixture: the date read against the day of the start now',
      );
      now = DateTime(2026, 1, 3, 9);
      await db.saveRunDateTime(runId, _started, ClockTime(23, 30));
      expect(await _origin(db, runId), RunOrigin.app);
      expect((await db.run(runId))!.time, ClockTime(23, 30));
      await db.saveRunDateTime(runId, _started, null);
      expect(await _origin(db, runId), RunOrigin.app);
      await db.completeRun(runId);
      expect(await _origin(db, runId), RunOrigin.app);
      expect(await db.verifyRunHash(runId), isNull);
    });

    test('CHK-47 (the layer): a change of the clock of the phone. A run '
        'started by the version before this round while the clock had just '
        'been set one day forward, dated from the day of the application '
        'that had not followed it, its date never changed; the clock set '
        'back: a save of its time alone keeps it app', () async {
      // INVENTED: the clock of the phone set to 2026-01-03 at 08:00 while
      // the day of the application still read 2026-01-02, the date of the
      // run; then the clock set back to 2026-01-02 at 12:00.
      var now = DateTime(2026, 1, 3, 8);
      final db = await openLocalDatabaseAt(testFolder(), () => now);
      addTearDown(db.close);
      final s = await seed(db);
      final runId = await startInventedRun(db, s);
      expect(await _origin(db, runId), RunOrigin.app);
      now = _noon();
      await db.saveRunDateTime(runId, _started, ClockTime(8, 0));
      expect(await _origin(db, runId), RunOrigin.app);
      expect((await db.run(runId))!.time, ClockTime(8, 0));
    });

    test('CHK-47 (the layer): a run whose date the diver moved to an earlier '
        'day stays a past checklist typed by hand when he then changes only '
        'its time, and the UPDATE of a save of the time alone writes no '
        'origin', () async {
      final updates = _Updates();
      final db = DriftLocalDatabase(
        AppDriftDatabase(NativeDatabase.memory().interceptWith(updates)),
        now: _noon,
      );
      addTearDown(db.close);
      final s = await seed(db);
      final runId = await startInventedRun(db, s);
      // INVENTED: the day before the day of the start.
      final earlier = CalendarDate(2026, 1, 1);
      await db.saveRunDateTime(runId, earlier, ClockTime(3, 4));
      expect(await _origin(db, runId), RunOrigin.typed);
      for (final time in [ClockTime(6, 7), null]) {
        updates.updates.clear();
        await db.saveRunDateTime(runId, earlier, time);
        expect(await _origin(db, runId), RunOrigin.typed);
        final run = (await db.run(runId))!;
        expect(run.date, earlier);
        expect(run.time, time);
        final ofRuns = [
          for (final u in updates.updates)
            if (u.$1.contains('"runs"')) u.$1,
        ];
        expect(ofRuns, hasLength(1), reason: '${updates.updates}');
        expect(ofRuns.single, contains('"run_time"'));
        expect(ofRuns.single, isNot(contains('"origin"')));
      }
    });

    test('THE LIMIT, what is left after a move of time zone further EAST: a '
        'diver who CHANGES THE DATE has it compared with the day of the start '
        'as the phone reads it now; the day of the start as he knew it, typed '
        'back after another date, makes the run typed', () async {
      // INVENTED: as in the first test of this group.
      final db = await openLocalDatabaseAt(
        testFolder(),
        () => DateTime(2026, 1, 3, 1),
      );
      addTearDown(db.close);
      final s = await seed(db);
      final runId = await startInventedRun(db, s);
      await db.saveRunDateTime(runId, CalendarDate(2026, 1, 4), null);
      expect(await _origin(db, runId), RunOrigin.app);
      await db.saveRunDateTime(runId, _started, null);
      expect(await _origin(db, runId), RunOrigin.typed);
    });
  });

  group('the moment of the start given by the caller (review of round B of '
      'his answers of 2026-12-25, S1)', () {
    test('NewRun.startedAt is written as the moment the run was started, '
        'whatever the clock of the layer reads; with none, the clock of the '
        'layer, as before', () async {
      // INVENTED: the clock of the layer at noon of 2026-01-02, the instant
      // given at 08:15 of 2026-01-05.
      final db = await openLocalDatabaseAt(testFolder(), _noon);
      addTearDown(db.close);
      final s = await seed(db);
      final instant = DateTime(2026, 1, 5, 8, 15);
      final given = await db.startRun(
        NewRun(
          unitId: s.unitId,
          definitionId: s.definitionId,
          date: CalendarDate.fromDateTime(instant),
          time: ClockTime.fromDateTime(instant),
          origin: RunOrigin.app,
          startedAt: instant,
          cellTypesJson: inventedCellTypesJson,
          appTextsJson: inventedAppTextsJson,
        ),
      );
      final run = (await db.run(given))!;
      expect(run.startedAt.isAtSameMomentAs(instant), isTrue);
      expect(run.date, CalendarDate(2026, 1, 5));
      expect(run.time, ClockTime(8, 15));
      await db.saveRunDateTime(given, run.date, ClockTime(8, 20));
      expect(await _origin(db, given), RunOrigin.app);
      await db.cancelRun(given);

      final clocked = await startInventedRun(db, s);
      expect(
        (await db.run(clocked))!.startedAt.isAtSameMomentAs(_noon()),
        isTrue,
      );
    });
  });
}
