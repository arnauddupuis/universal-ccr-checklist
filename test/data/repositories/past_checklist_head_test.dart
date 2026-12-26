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

// "A past checklist typed by hand" through the runs repository, on the REAL
// shipped files (round B of his answers of 2026-12-25). REQUIREMENTS.md,
// line 172: "They are not shown when a scanned sheet or a past checklist
// typed by hand is validated: it is a past sheet."; follow-up FU8 of
// docs/step-7/questions-for-arnaud.md, his words (line 85): "a" ("as soon as
// you change its date to an earlier day"); decision D131 (c): the origin
// follows the date, typed exactly when the date of the run is an earlier day
// than the day it was started. The head of the run carries how it was
// entered (RunHead.howEntered), which the closing screens read.
//
// TEST FIXTURES, INVENTED: what runs_repository_support.dart names so (the
// unit, its cells, the day and the time of the run), and the times below.
// The day of the start is read from the run as the phone reads it, so the
// tests hold in every time zone of the machine (the clock of the fixture is
// a moment in UTC).
import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/data/db/local_database.dart' as db;
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';

import 'runs_repository_support.dart';

/// The day [days] days after [day] (negative: before).
CalendarDate _shift(CalendarDate day, int days) =>
    CalendarDate.fromDateTime(DateTime(day.year, day.month, day.day + days));

/// The day the run [id] was started, in the local time of this machine.
Future<CalendarDate> _startDay(RunsFixture fx, int id) async =>
    CalendarDate.fromDateTime((await fx.store.run(id))!.startedAt.toLocal());

void main() {
  test('CHK-47 (the repository), REQUIREMENTS.md line 172: "They are not '
      'shown when a scanned sheet or a past checklist typed by hand is '
      'validated: it is a past sheet." A run started in the application '
      'reads as entered in the application; an earlier time of the day of '
      'its start keeps it so; its date changed to an earlier day than the '
      'day of its start (FU8, his "a"), its head says typed by hand, in the '
      'view and as the run in progress, and the layer stores the origin '
      'typed', () async {
    final fx = await RunsFixture.open();
    final id = await fx.start();
    expect((await fx.view(id)).head.howEntered, HowEntered.inApplication);
    final started = await _startDay(fx, id);

    // INVENTED: an earlier time, on the day of the start.
    expect(
      await fx.runs.saveDateTime(id, started, ClockTime(0, 5)),
      const Saved(),
    );
    expect((await fx.view(id)).head.howEntered, HowEntered.inApplication);
    expect((await fx.store.run(id))!.origin, db.RunOrigin.app);

    final earlier = _shift(started, -1);
    expect(await fx.runs.saveDateTime(id, earlier, runTime), const Saved());
    final head = (await fx.view(id)).head;
    expect(head.date, earlier);
    expect(head.howEntered, HowEntered.typedByHand);
    // The origin is part of what makes two heads equal (the review of round
    // B of his answers of 2026-12-25, S2).
    expect(
      head,
      isNot(
        RunHead(
          runId: head.runId,
          unitId: head.unitId,
          unitName: head.unitName,
          state: head.state,
          date: head.date,
          time: head.time,
          listTitle: head.listTitle,
          listLanguage: head.listLanguage,
          lastChangedAt: head.lastChangedAt,
          abortReason: head.abortReason,
        ),
      ),
    );
    expect((await fx.runs.inProgress())!.howEntered, HowEntered.typedByHand);
    expect((await fx.store.run(id))!.origin, db.RunOrigin.typed);
  });

  test('CHK-47, REQUIREMENTS.md line 172: "They are not shown when a scanned '
      'sheet or a past checklist typed by hand is validated: it is a past '
      'sheet." The origin follows the date (decision D131 (c); FU18 (a) is '
      'not answered): back to the day of the start, then to a later day, '
      'the run is entered in the application again; an earlier day once '
      'more, typed again', () async {
    final fx = await RunsFixture.open();
    final id = await fx.start();
    final started = await _startDay(fx, id);
    final earlier = _shift(started, -1);
    for (final (date, how) in [
      (earlier, HowEntered.typedByHand),
      (started, HowEntered.inApplication),
      (earlier, HowEntered.typedByHand),
      (_shift(started, 1), HowEntered.inApplication),
      (_shift(started, -30), HowEntered.typedByHand),
    ]) {
      expect(await fx.runs.saveDateTime(id, date, runTime), const Saved());
      final head = (await fx.view(id)).head;
      expect(head.date, date);
      expect(head.howEntered, how, reason: '$date');
    }
  });

  test('a change of date that the repository refuses (a day at which no cell '
      'is installed, decision D61 (a)) writes nothing: neither the date nor '
      'the origin', () async {
    final fx = await RunsFixture.open();
    final id = await fx.start();
    expect(
      await fx.runs.saveDateTime(id, _shift(installedDay, -1), null),
      isA<RefusedCellsAtDate>(),
    );
    final row = (await fx.store.run(id))!;
    expect(row.date, runDay);
    expect(row.origin, db.RunOrigin.app);
    expect((await fx.view(id)).head.howEntered, HowEntered.inApplication);
  });

  test('a refused date after an earlier day (decision D61 (a)): the date '
      'last saved decides, and it is the date the run shows when it is read '
      'again (the review 2 of round B of his answers of 2026-12-25, '
      'S-a)', () async {
    final fx = await RunsFixture.open();
    final id = await fx.start();
    final earlier = _shift(await _startDay(fx, id), -1);
    expect(await fx.runs.saveDateTime(id, earlier, runTime), const Saved());
    expect(
      await fx.runs.saveDateTime(id, _shift(installedDay, -1), runTime),
      isA<RefusedCellsAtDate>(),
    );
    await fx.reopen();
    final head = (await fx.view(id)).head;
    expect(head.date, earlier);
    expect(head.howEntered, HowEntered.typedByHand);
  });

  test('the record of a closed typed run says typed by hand, and its '
      'fingerprint matches', () async {
    final fx = await RunsFixture.open();
    final id = await fx.start();
    await fx.runs.saveDateTime(
      id,
      _shift(await _startDay(fx, id), -1),
      runTime,
    );
    expect(await fx.runs.abort(id), isA<RunAborted>());
    final read = await fx.runs.record(id);
    expect(read, isA<RecordOpened>());
    final record = (read as RecordOpened).record;
    expect(record.view.head.howEntered, HowEntered.typedByHand);
    expect(record.hash, RunHashCheck.matches);
  });

  group('RunsRepository.startAt: the date, the time and the moment of the '
      'start from ONE instant (review of round B of his answers of '
      '2026-12-25, S1)', () {
    test('CHK-47 (the repository), REQUIREMENTS.md line 172: "They are not '
        'shown when a scanned sheet or a past checklist typed by hand is '
        'validated: it is a past sheet." A run started at an instant is '
        'dated the day of that instant at its time, the instant is the '
        'moment of its start, whatever the clock of the database reads; it '
        'is entered in the application, also after a save of its time '
        'alone', () async {
      final fx = await RunsFixture.open();
      // INVENTED: 08:15 of the day after the day of the fixture, in local
      // time; the clock of the database reads another moment.
      final instant = DateTime(2026, 12, 7, 8, 15);
      final outcome = await fx.runs.startAt(
        unitId: fx.unitId,
        definitionId: fx.definitionId,
        startedAt: instant,
      );
      expect(outcome, isA<RunStarted>());
      final id = (outcome as RunStarted).runId;
      final row = (await fx.store.run(id))!;
      expect(row.date, CalendarDate(2026, 12, 7));
      expect(row.time, ClockTime(8, 15));
      expect(row.startedAt.isAtSameMomentAs(instant), isTrue);
      expect(row.origin, db.RunOrigin.app);
      expect(await _startDay(fx, id), row.date);
      expect((await fx.view(id)).head.howEntered, HowEntered.inApplication);
      // INVENTED: a later time of the same day.
      expect(
        await fx.runs.saveDateTime(id, row.date, ClockTime(9, 0)),
        const Saved(),
      );
      expect((await fx.store.run(id))!.origin, db.RunOrigin.app);
      expect((await fx.view(id)).head.howEntered, HowEntered.inApplication);
    });

    test('the cells are checked at the day of the instant: an instant '
        'before the cells of the fixture were installed is refused, nothing '
        'started', () async {
      final fx = await RunsFixture.open();
      // INVENTED: the day before the installation day of the fixture.
      final instant = DateTime(
        installedDay.year,
        installedDay.month,
        installedDay.day - 1,
        12,
      );
      expect(
        await fx.runs.startAt(
          unitId: fx.unitId,
          definitionId: fx.definitionId,
          startedAt: instant,
        ),
        isA<RefusedCellsAtDate>(),
      );
      expect(await fx.store.runInProgress(), isNull);
    });
  });
}
