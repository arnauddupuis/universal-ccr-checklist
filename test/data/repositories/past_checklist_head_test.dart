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
// you change its date to an earlier day"). The head of the run carries how
// it was entered (RunHead.howEntered), which the closing screens read.
//
// TEST FIXTURES, INVENTED: what runs_repository_support.dart names so (the
// unit, its cells, the day and the time of the run), and the times below.
import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/data/db/local_database.dart' as db;
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';

import 'runs_repository_support.dart';

/// The day [days] days after [day] (negative: before).
CalendarDate _shift(CalendarDate day, int days) =>
    CalendarDate.fromDateTime(DateTime(day.year, day.month, day.day + days));

void main() {
  test('CHK-47 (the repository), REQUIREMENTS.md line 172: "They are not '
      'shown when a scanned sheet or a past checklist typed by hand is '
      'validated: it is a past sheet." A run started in the application '
      'reads as entered in the application; an earlier time of the same day '
      'keeps it so; its date changed to an earlier day (FU8, his "a"), its '
      'head says typed by hand, in the view and as the run in progress, and '
      'the layer stores the origin typed', () async {
    final fx = await RunsFixture.open();
    final id = await fx.start();
    expect((await fx.view(id)).head.howEntered, HowEntered.inApplication);

    // INVENTED: an earlier time of the same day.
    expect(
      await fx.runs.saveDateTime(
        id,
        runDay,
        ClockTime(6, 0),
        settledFrom: runDay,
      ),
      const Saved(),
    );
    expect((await fx.view(id)).head.howEntered, HowEntered.inApplication);
    expect((await fx.store.run(id))!.origin, db.RunOrigin.app);

    final earlier = _shift(runDay, -1);
    expect(
      await fx.runs.saveDateTime(id, earlier, runTime, settledFrom: runDay),
      const Saved(),
    );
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
      'sheet." A date saved without the date it was settled from (a date '
      'the text of the field passes through while the diver types) is '
      'saved, and leaves the run entered in the application, also an '
      'earlier day (the review of round B of his answers of 2026-12-25, '
      'M1)', () async {
    final fx = await RunsFixture.open();
    final id = await fx.start();
    final earlier = _shift(runDay, -1);
    expect(await fx.runs.saveDateTime(id, earlier, runTime), const Saved());
    expect((await fx.view(id)).head.date, earlier);
    expect((await fx.view(id)).head.howEntered, HowEntered.inApplication);
    expect((await fx.store.run(id))!.origin, db.RunOrigin.app);
    expect(
      await fx.runs.saveDateTime(id, runDay, runTime, settledFrom: runDay),
      const Saved(),
    );
    expect((await fx.view(id)).head.howEntered, HowEntered.inApplication);
  });

  test('a change of date that the repository refuses (a day at which no cell '
      'is installed, decision D61 (a)) writes nothing: neither the date nor '
      'the origin', () async {
    final fx = await RunsFixture.open();
    final id = await fx.start();
    expect(
      await fx.runs.saveDateTime(
        id,
        _shift(installedDay, -1),
        null,
        settledFrom: runDay,
      ),
      isA<RefusedCellsAtDate>(),
    );
    final row = (await fx.store.run(id))!;
    expect(row.date, runDay);
    expect(row.origin, db.RunOrigin.app);
    expect((await fx.view(id)).head.howEntered, HowEntered.inApplication);
  });

  test('a later day is not an earlier day: the run stays entered in the '
      'application; moved to an earlier day afterwards, typed; moved back, it '
      'stays typed (follow-up FU18 (a), not answered)', () async {
    final fx = await RunsFixture.open();
    final id = await fx.start(day: _shift(runDay, -2));
    expect(
      await fx.runs.saveDateTime(
        id,
        runDay,
        runTime,
        settledFrom: _shift(runDay, -2),
      ),
      const Saved(),
    );
    expect((await fx.view(id)).head.howEntered, HowEntered.inApplication);
    expect(
      await fx.runs.saveDateTime(
        id,
        _shift(runDay, -1),
        runTime,
        settledFrom: runDay,
      ),
      const Saved(),
    );
    expect((await fx.view(id)).head.howEntered, HowEntered.typedByHand);
    expect(
      await fx.runs.saveDateTime(
        id,
        runDay,
        runTime,
        settledFrom: _shift(runDay, -1),
      ),
      const Saved(),
    );
    expect((await fx.view(id)).head.howEntered, HowEntered.typedByHand);
  });

  test('the record of a closed typed run says typed by hand, and its '
      'fingerprint matches', () async {
    final fx = await RunsFixture.open();
    final id = await fx.start();
    await fx.runs.saveDateTime(
      id,
      _shift(runDay, -1),
      runTime,
      settledFrom: runDay,
    );
    expect(await fx.runs.abort(id), isA<RunAborted>());
    final read = await fx.runs.record(id);
    expect(read, isA<RecordOpened>());
    final record = (read as RecordOpened).record;
    expect(record.view.head.howEntered, HowEntered.typedByHand);
    expect(record.hash, RunHashCheck.matches);
  });
}
