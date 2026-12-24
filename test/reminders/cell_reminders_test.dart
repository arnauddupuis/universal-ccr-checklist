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

// The scheduler of the cell reminders over a real database in a temporary
// folder, the fake phone and the invented file "F" (test/rules/support/
// trial.dart). TEST FIXTURES, INVENTED: the cells, dates, moments, keys and
// texts. With F, a cell installed 2024-06-01 has the reminder of LV21 on
// 2024-11-01 and reaches the limit 2025-01-01 (R13 of docs/step-7/rules.md);
// a cell with no manufacture date has no reminder of LV22.

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/data/db/local_database.dart';
import 'package:universal_ccr_checklist/data/db/manufacture_date.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart'
    show SourceKind;
import 'package:universal_ccr_checklist/platform/notifications/fake_notifications.dart';
import 'package:universal_ccr_checklist/platform/notifications/notifications.dart';
import 'package:universal_ccr_checklist/reminders/cell_reminders.dart';

import '../rules/support/trial.dart';
import 'support.dart';

const notification =
    'L179: "The notification is sent once per cell and per limit, when the '
    'month before the limit starts."';

/// What the tests on the invented file "F" prove of the sentence of CHK-46
/// (decision D45 (q)): its part "once per cell and per limit", with the
/// first day of the time before of F. "When the month before the limit
/// starts" is proven on the shipped file (cell_reminders_shipped_test.dart).
const onceEach =
    'CHK-46 (the part "once per cell and per limit"; the month is proven by '
    'the shipped test)';
const missingManufacture =
    'L135: "When a cell has no manufacture date, the warning from the '
    'manufacture date cannot be shown"';

void main() {
  final day = d('2024-11-01');
  final before = at(d('2024-09-20'), 12, 0);

  /// Waits until every pass asked of [b] so far has ended: the deletion of
  /// a cell that does not exist, by a deletion that does nothing, waits for
  /// them, and changes nothing.
  Future<void> drain(Bench b) async {
    await pumpEventQueue();
    await b.scheduler.deleteCell(-1, () async {});
    await pumpEventQueue();
  }

  final inside = at(d('2024-11-20'), 12, 0);

  group('one reminder per installed cell and per limit, on its day', () {
    test(
      '$onceEach $notification: scheduled on the first day of the time '
      'before, at the time of decision D40 (l), on the channel of D43 (ae) '
      'with the default importance (D41 (j)); a touch opens the unit',
      () async {
        expectQuoted(notification);
        final b = await Bench.open(before);
        final cell = await b.addCell();
        final report = await b.scheduler.run();
        expect(report.scheduled, 1);
        expect(report.wantsPermission, isFalse);
        final id = (await b.rememberedIds()).single;
        expect(await b.remembered(), ['c$cell LV21 $day scheduled']);
        expect(b.pendingOnPhone(), ['$id $day 09:00']);
        final content = b.phone.scheduled.single.content;
        expect(content.channel.id, 'cell-age');
        expect(
          content.channel.importance,
          NotificationImportance.defaultImportance,
        );
        expect(content.channel.name, 'Fixture channel A');
        expect(content.title, 'Fixture title A c$cell LV21');
        expect(unitOpenedBy(content.opens), b.unitId);
      },
    );

    test('$onceEach $notification: a second pass, the same day or the next, '
        'sends nothing more and keeps the same key', () async {
      final b = await Bench.open(before);
      await b.addCell();
      await b.scheduler.run();
      final ids = await b.rememberedIds();
      await b.scheduler.run();
      b.now = before.add(const Duration(days: 1));
      final report = await b.scheduler.run();
      expect(report.shownAtOnce, 0);
      expect(await b.rememberedIds(), ids);
      expect(b.pendingOnPhone(), ['${ids.single} $day 09:00']);
      expect(b.shade(), isEmpty);
    });

    test('$onceEach $notification: the phone lost its scheduled notifications '
        '(a new phone object, as after its storage was cleared): the next '
        'pass schedules the same reminder again under the same key '
        '(D41 (g))', () async {
      final b = await Bench.open(before);
      await b.addCell();
      await b.scheduler.run();
      final ids = await b.rememberedIds();
      final phone = FakeNotifications(now: () => b.now, permitted: true);
      await b.newScheduler(notifications: phone).run();
      expect(await b.rememberedIds(), ids);
      expect([for (final n in phone.scheduled) n.content.key.value], ids);
    });

    test('$onceEach $notification: the alarm fires on its day; the next pass '
        'records it as shown (D43 (x)), and no later pass, on any phone, '
        'sends it again', () async {
      final b = await Bench.open(before);
      final cell = await b.addCell();
      await b.scheduler.run();
      b.now = at(day, 9, 30);
      b.phone.fire();
      expect(b.shade(), hasLength(1));
      final report = await b.scheduler.run();
      expect(report.markedShown, 1);
      expect(report.shownAtOnce, 0);
      expect(await b.remembered(), ['c$cell LV21 $day shown']);
      b.now = inside;
      final phone = FakeNotifications(now: () => b.now, permitted: true);
      await b.newScheduler(notifications: phone).run();
      expect(phone.shown, isEmpty);
      expect(phone.scheduled, isEmpty);
    });

    test('$onceEach $notification: a cell entered inside its time before is '
        'notified at once (D40 (l)), once', () async {
      final b = await Bench.open(inside);
      final cell = await b.addCell();
      final report = await b.scheduler.run();
      expect(report.shownAtOnce, 1);
      expect(await b.remembered(), ['c$cell LV21 $day shown']);
      expect(b.shade(), await b.rememberedIds());
      await b.phone.cancelAll();
      await b.scheduler.run();
      expect(b.shade(), isEmpty);
    });

    test(
      '$onceEach $notification: one reminder for each installed cell of each '
      'unit that is not archived',
      () async {
        final b = await Bench.open(before);
        final one = await b.addCell(position: 1);
        final two = await b.addCell(position: 2, installed: '2024-07-15');
        await b.scheduler.run();
        expect(await b.remembered(), [
          'c$one LV21 2024-11-01 scheduled',
          'c$two LV21 2024-12-15 scheduled',
        ]);
        expect(b.phone.scheduled, hasLength(2));
      },
    );

    test('past the limit, nothing is sent (D40 (l))', () async {
      final b = await Bench.open(at(d('2025-01-01'), 12, 0));
      await b.addCell();
      final report = await b.scheduler.run();
      expect(report, isA<CellReminderReport>());
      expect(await b.remembered(), isEmpty);
      expect(b.phone.scheduled, isEmpty);
      expect(b.shade(), isEmpty);
    });

    test('CELL-24 $missingManufacture: no reminder of the age from '
        'manufacture while the date is missing; once it is typed, the '
        'reminder of that limit is scheduled', () async {
      expectQuoted(missingManufacture);
      final b = await Bench.open(before);
      final cell = await b.addCell();
      await b.scheduler.run();
      expect(await b.remembered(), ['c$cell LV21 $day scheduled']);
      await b.db.correctCell(
        cell,
        cellTypeId: b.ct21,
        position: 1,
        manufactureDate: ManufactureDate.day(d('2024-05-10')),
        installationDate: d('2024-06-01'),
      );
      await b.scheduler.run();
      // LV22 of F: 23 months from 2024-05-10, its time before 2 months
      // earlier (R13 of rules.md).
      expect(await b.remembered(), [
        'c$cell LV21 $day scheduled',
        'c$cell LV22 2026-02-10 scheduled',
      ]);
    });
  });

  group('the texts are those of the moment of each pass (D40 (l))', () {
    test('a pass with texts A, then texts B: the pending notification is '
        'written in B, under the same key', () async {
      final b = await Bench.open(before);
      await b.addCell();
      await b.scheduler.run();
      final ids = await b.rememberedIds();
      b.texts = FixtureTexts('B');
      await b.scheduler.run();
      final content = b.phone.scheduled.single.content;
      expect(content.key.value, ids.single);
      expect(content.title, startsWith('Fixture title B'));
      expect(content.channel.name, 'Fixture channel B');
    });

    test('the texts are asked once per pass, however many reminders it '
        'writes, and not at all by a pass that writes none', () async {
      final b = await Bench.open(before);
      await b.addCell(position: 1);
      await b.addCell(position: 2, installed: '2024-07-15');
      var asked = 0;
      final scheduler = CellReminderScheduler(
        database: b.db,
        cellTypes: b.types,
        notifications: b.phone,
        texts: () {
          asked++;
          return FixtureTexts('$asked');
        },
        now: () => b.now,
      );
      final report = await scheduler.run();
      expect(report.scheduled, 2);
      expect(asked, 1);
      expect([
        for (final n in b.phone.scheduled) n.content.title,
      ], everyElement(startsWith('Fixture title 1 ')));
      await scheduler.run();
      expect(asked, 2);
      b.now = at(d('2025-03-01'), 12, 0);
      await scheduler.run();
      expect(b.phone.scheduled, isEmpty);
      await scheduler.run();
      expect(asked, 2);
    });

    test('the facts given to the texts are those of the rules', () async {
      final b = await Bench.open(before);
      final cell = await b.addCell();
      final texts = FixtureTexts();
      b.texts = texts;
      await b.scheduler.run();
      final facts = texts.written.single;
      expect(facts.cellId, cell);
      expect(facts.unitId, b.unitId);
      expect(facts.unitName, 'Fixture unit');
      expect(facts.day, day);
      expect(facts.limitDate, d('2025-01-01'));
    });
  });

  group('the permission (D40 (l), D41 (l), D43 (w))', () {
    test('not permitted: no alarm, nothing remembered, and the report says '
        'that reminders wait for it', () async {
      final b = await Bench.open(before, permitted: false);
      await b.addCell();
      final report = await b.scheduler.run();
      expect(report.permitted, isFalse);
      expect(report.waitingForPermission, 1);
      expect(report.wantsPermission, isTrue);
      expect(b.phone.scheduled, isEmpty);
      expect(await b.remembered(), isEmpty);
    });

    test('nothing waits: the report does not ask for it', () async {
      final b = await Bench.open(before, permitted: false);
      final report = await b.scheduler.run();
      expect(report.wantsPermission, isFalse);
    });

    test('asked and granted: scheduled', () async {
      final b = await Bench.open(before, permitted: false);
      b.phone.grantsWhenAsked = true;
      await b.addCell();
      final report = await b.scheduler.askPermissionAndRun();
      expect(b.phone.timesAsked, 1);
      expect(report.scheduled, 1);
      expect(b.phone.scheduled, hasLength(1));
    });

    test('asked and refused: nothing, still waiting', () async {
      final b = await Bench.open(before, permitted: false);
      await b.addCell();
      final report = await b.scheduler.askPermissionAndRun();
      expect(report.wantsPermission, isTrue);
      expect(b.phone.scheduled, isEmpty);
    });

    test('inside the time before, not allowed: nothing shown and nothing '
        'recorded; once granted, shown (D41 (l))', () async {
      final b = await Bench.open(inside, permitted: false);
      final cell = await b.addCell();
      await b.scheduler.run();
      expect(await b.remembered(), isEmpty);
      b.phone.grantsWhenAsked = true;
      final report = await b.scheduler.askPermissionAndRun();
      expect(report.shownAtOnce, 1);
      expect(await b.remembered(), ['c$cell LV21 $day shown']);
    });

    test('the permission taken away during a pass: the show is refused, '
        '"shown" is never recorded, and nothing scheduled is left '
        '(D41 (l))', () async {
      final b = await Bench.open(inside);
      await b.addCell();
      final phone = RecordingNotifications(b.phone)
        ..afterIsPermitted = () => b.phone.permitted = false;
      final report = await b.newScheduler(notifications: phone).run();
      expect(phone.calls.where((c) => c.startsWith('show')), hasLength(1));
      expect(report.shownAtOnce, 0);
      expect(await b.remembered(), isEmpty);
      expect(b.shade(), isEmpty);
    });

    test('the permission taken away after a reminder was scheduled: it is '
        'cancelled and forgotten (D43 (w))', () async {
      final b = await Bench.open(before);
      await b.addCell();
      await b.scheduler.run();
      b.phone.permitted = false;
      final report = await b.scheduler.run();
      expect(report.cancelled, 1);
      expect(report.wantsPermission, isTrue);
      expect(b.phone.scheduled, isEmpty);
      expect(await b.remembered(), isEmpty);
    });
  });

  group('the moment of a reminder passes (D40 (l), D45 (m))', () {
    test('still listed by the phone: shown at once by the pass, under the '
        'same key, and its alarm cancelled first, so that the phone cannot '
        'show it a second time; once recorded, never shown again', () async {
      final b = await Bench.open(before);
      final cell = await b.addCell();
      await b.scheduler.run();
      final id = (await b.rememberedIds()).single;
      b.now = at(day, 12, 0);
      final report = await b.scheduler.run();
      expect(report.shownAtOnce, 1);
      expect(report.markedShown, 0);
      expect(b.shade(), [id]);
      expect(b.phone.scheduled, isEmpty);
      expect(await b.remembered(), ['c$cell LV21 $day shown']);
      expect(await b.rememberedIds(), [id]);
      b.phone.fire();
      final after = await b.scheduler.run();
      expect(after.shownAtOnce, 0);
      expect(after.markedShown, 0);
      expect(b.shade(), [id]);
    });

    test('still listed by the phone that holds no alarm for it (an alarm '
        'that nothing set again): shown at once all the same (review M1, '
        'mode deadAlarm)', () async {
      final b = await Bench.open(before);
      await b.addCell();
      await b.scheduler.run();
      // The phone never rings: fire() is not called.
      b.now = inside;
      final report = await b.scheduler.run();
      expect(report.shownAtOnce, 1);
      expect(b.shade(), hasLength(1));
    });

    test('the alarm fired before the pass: recorded as shown and not shown '
        'again (D43 (x))', () async {
      final b = await Bench.open(before);
      final cell = await b.addCell();
      await b.scheduler.run();
      b.now = at(day, 12, 0);
      b.phone.fire();
      final after = await b.scheduler.run();
      expect(after.markedShown, 1);
      expect(after.shownAtOnce, 0);
      expect(b.shade(), hasLength(1));
      expect(await b.remembered(), ['c$cell LV21 $day shown']);
    });

    test('the clock passes the time during the pass: a new reminder is '
        'shown at once, as when the pass sees it passed (D40 (l))', () async {
      final b = await Bench.open(at(day, 8, 59));
      final cell = await b.addCell();
      final phone = FakeNotifications(
        now: () => b.now.add(const Duration(minutes: 2)),
        permitted: true,
      );
      final report = await b.newScheduler(notifications: phone).run();
      expect(report.shownAtOnce, 1);
      expect(report.scheduled, 0);
      expect(phone.shown, hasLength(1));
      expect(await b.remembered(), ['c$cell LV21 $day shown']);
    });

    test('the same, with a reminder shown for this cell and limit on '
        'another day: not shown, and nothing is left remembered for the '
        'new day (D43 (y))', () async {
      final b = await Bench.open(at(day, 8, 59));
      final cell = await b.addCell();
      await b.db.rememberCellNotification(
        CellNotification(
          cellId: cell,
          levelKey: 'cell-types.LV21',
          nearingStart: d('2024-10-01'),
          state: NotificationState.shown,
        ),
      );
      final phone = FakeNotifications(
        now: () => b.now.add(const Duration(minutes: 2)),
        permitted: true,
      );
      final report = await b.newScheduler(notifications: phone).run();
      expect(report.shownAtOnce, 0);
      expect(phone.shown, isEmpty);
      expect(phone.scheduled, isEmpty);
      expect(await b.remembered(), ['c$cell LV21 2024-10-01 shown']);
    });

    test('the same, for a reminder already scheduled and still listed: '
        'shown at once under its key, its alarm cancelled first (D40 (l), '
        'D45 (m))', () async {
      final b = await Bench.open(before);
      var skew = Duration.zero;
      final phone = FakeNotifications(
        now: () => b.now.add(skew),
        permitted: true,
      );
      final scheduler = b.newScheduler(notifications: phone);
      final cell = await b.addCell();
      await scheduler.run();
      final id = (await b.rememberedIds()).single;
      b.now = at(day, 8, 59);
      skew = const Duration(minutes: 2);
      final report = await scheduler.run();
      expect(report.shownAtOnce, 1);
      expect(report.scheduled, 0);
      expect(phone.scheduled, isEmpty);
      expect([for (final n in phone.shown) n.key.value], [id]);
      expect(await b.remembered(), ['c$cell LV21 $day shown']);
    });

    test('the same, for a reminder scheduled and not listed (its alarm '
        'lost): shown at once under its key, never recorded as fired '
        'without a display', () async {
      final b = await Bench.open(before);
      final cell = await b.addCell();
      await b.scheduler.run();
      final id = (await b.rememberedIds()).single;
      var skew = Duration.zero;
      final phone = FakeNotifications(
        now: () => b.now.add(skew),
        permitted: true,
      );
      b.now = at(day, 8, 59);
      skew = const Duration(minutes: 2);
      final report = await b.newScheduler(notifications: phone).run();
      expect(report.shownAtOnce, 1);
      expect([for (final n in phone.shown) n.key.value], [id]);
      expect(await b.remembered(), ['c$cell LV21 $day shown']);
    });
  });

  group('the phone fails after a reminder was remembered (D45 (n))', () {
    /// The fake phone whose call starting with [what] throws [times] times.
    (RecordingNotifications, List<Object>) failing(
      Bench b,
      String what, {
      int times = 1,
    }) {
      final thrown = <Object>[];
      var left = times;
      final phone = RecordingNotifications(b.phone)
        ..beforeCall = (call) async {
          if (call.startsWith(what) && left > 0) {
            left--;
            final error = StateError('fixture: $what failed');
            thrown.add(error);
            throw error;
          }
        };
      return (phone, thrown);
    }

    test('show() throws: the row is forgotten, the error goes on as it is, '
        'and the next pass shows the reminder (probe F1)', () async {
      final b = await Bench.open(inside);
      await b.addCell();
      final (phone, thrown) = failing(b, 'show');
      final scheduler = b.newScheduler(notifications: phone);
      await expectLater(
        scheduler.run(),
        throwsA(predicate((e) => identical(e, thrown.single))),
      );
      expect(await b.remembered(), isEmpty);
      final report = await scheduler.run();
      expect(report.markedShown, 0);
      expect(report.shownAtOnce, 1);
      expect(b.shade(), hasLength(1));
    });

    test('schedule() throws before the time: the row is forgotten; the next '
        'pass, after the time, shows the reminder (probe F2)', () async {
      final b = await Bench.open(at(day, 8, 0));
      final cell = await b.addCell();
      final (phone, thrown) = failing(b, 'schedule');
      final scheduler = b.newScheduler(notifications: phone);
      await expectLater(
        scheduler.run(),
        throwsA(predicate((e) => identical(e, thrown.single))),
      );
      expect(await b.remembered(), isEmpty);
      b.now = at(day, 12, 0);
      final report = await scheduler.run();
      expect(report.markedShown, 0);
      expect(report.shownAtOnce, 1);
      expect(await b.remembered(), ['c$cell LV21 $day shown']);
    });

    test('schedule() throws when a remembered reminder is scheduled again: '
        'its row is forgotten too, and the next pass after the time shows '
        'it', () async {
      final b = await Bench.open(before);
      await b.addCell();
      await b.scheduler.run();
      // A new phone object, which lost the alarm, then fails.
      final fresh = FakeNotifications(now: () => b.now, permitted: true);
      final thrown = <Object>[];
      var left = 1;
      final phone = RecordingNotifications(fresh)
        ..beforeCall = (call) async {
          if (call.startsWith('schedule') && left-- > 0) {
            final error = StateError('fixture: schedule failed');
            thrown.add(error);
            throw error;
          }
        };
      final scheduler = b.newScheduler(notifications: phone);
      await expectLater(scheduler.run(), throwsStateError);
      expect(await b.remembered(), isEmpty);
      b.now = at(day, 12, 0);
      final report = await scheduler.run();
      expect(report.markedShown, 0);
      expect(report.shownAtOnce, 1);
      expect(fresh.shown, hasLength(1));
    });

    /// A bench at [start] whose phone counts the displays; its clock is the
    /// bench's plus [skew] (the clock of the phone passes 09:00 during a
    /// pass when it is set).
    Future<(Bench, CountingNotifications, CellReminderScheduler)> counting(
      DateTime start, {
      Duration Function()? skew,
    }) async {
      final b = await Bench.open(start);
      DateTime phoneNow() => b.now.add(skew?.call() ?? Duration.zero);
      final phone = CountingNotifications(
        FakeNotifications(now: phoneNow, permitted: true),
        now: phoneNow,
      );
      return (b, phone, b.newScheduler(notifications: phone));
    }

    /// The error made by the fixture phone for [call].
    StateError fixtureError(String call) => StateError('fixture: $call failed');

    /// After the failing pass: no row, nothing pending; at 12:00 of the day
    /// the old alarm, if any, rings, then two passes: the reminder of [cell]
    /// is displayed once, and recorded as shown (decision D48 (f)).
    Future<void> thenOnce(
      Bench b,
      CountingNotifications phone,
      CellReminderScheduler scheduler,
      int cell,
    ) async {
      expect(await b.remembered(), isEmpty);
      expect(phone.inner.scheduled, isEmpty);
      phone.failWith = null;
      b.now = at(day, 12, 0);
      phone.fire();
      await scheduler.run();
      phone.fire();
      await scheduler.run();
      expect(phone.total, 1, reason: 'displays ${phone.displays}');
      expect(await b.remembered(), ['c$cell LV21 $day shown']);
    }

    test('schedule() throws when a remembered reminder is scheduled again, '
        'its alarm still set by the earlier pass: the number is cancelled on '
        'the phone before the row is forgotten, so that the old alarm cannot '
        'ring; the reminder is displayed once (D48 (f), review S2)', () async {
      final (b, phone, scheduler) = await counting(before);
      final cell = await b.addCell();
      await scheduler.run();
      final id = (await b.rememberedIds()).single;
      final error = fixtureError('schedule');
      phone.failWith = (call) => call == 'schedule $id' ? error : null;
      await expectLater(
        scheduler.run(),
        throwsA(predicate((e) => identical(e, error))),
      );
      expect(phone.calls.sublist(phone.calls.length - 2), [
        'schedule $id',
        'cancel $id',
      ]);
      await thenOnce(b, phone, scheduler, cell);
    });

    test('show() throws for a remembered reminder whose moment passed '
        'during the pass (ScheduleAgain): its number is cancelled, the row '
        'forgotten; the reminder is displayed once (D48 (f), review '
        'S2)', () async {
      var skew = Duration.zero;
      final (b, phone, scheduler) = await counting(before, skew: () => skew);
      final cell = await b.addCell();
      await scheduler.run();
      final id = (await b.rememberedIds()).single;
      b.now = at(day, 8, 59);
      skew = const Duration(minutes: 2);
      final error = fixtureError('show');
      phone.failWith = (call) => call == 'show $id' ? error : null;
      await expectLater(
        scheduler.run(),
        throwsA(predicate((e) => identical(e, error))),
      );
      skew = Duration.zero;
      await thenOnce(b, phone, scheduler, cell);
    });

    test('show() throws for a reminder still listed whose moment has passed '
        '(ShowNow): its number is cancelled, the row forgotten; the reminder '
        'is displayed once (D48 (f))', () async {
      final (b, phone, scheduler) = await counting(before);
      final cell = await b.addCell();
      await scheduler.run();
      final id = (await b.rememberedIds()).single;
      b.now = at(day, 9, 5);
      final error = fixtureError('show');
      phone.failWith = (call) => call == 'show $id' ? error : null;
      await expectLater(
        scheduler.run(),
        throwsA(predicate((e) => identical(e, error))),
      );
      await thenOnce(b, phone, scheduler, cell);
    });

    test('schedule() throws for a new reminder (ScheduleNew): its number is '
        'cancelled, the row forgotten; the reminder is displayed once '
        '(D48 (f))', () async {
      final (b, phone, scheduler) = await counting(at(day, 8, 0));
      final cell = await b.addCell();
      final error = fixtureError('schedule');
      phone.failWith = (call) => call.startsWith('schedule') ? error : null;
      await expectLater(
        scheduler.run(),
        throwsA(predicate((e) => identical(e, error))),
      );
      final id = int.parse(phone.calls.first.split(' ').last);
      expect(phone.calls, ['schedule $id', 'cancel $id']);
      await thenOnce(b, phone, scheduler, cell);
    });

    test('the order: the number is cancelled on the phone FIRST, while its '
        'row is still remembered, and the row is forgotten after (D49 (b)): '
        'a row is never forgotten while its alarm may still be set', () async {
      for (final (start, failingCall) in [
        // ScheduleNew, before the time.
        (at(day, 8, 0), 'schedule'),
        // ScheduleAgain of a remembered reminder.
        (before, 'schedule'),
      ]) {
        final b = await Bench.open(start);
        final cell = await b.addCell();
        if (start == before) await b.scheduler.run();
        final atCancel = <List<String>>[];
        final error = fixtureError(failingCall);
        final phone = RecordingNotifications(b.phone)
          ..beforeCall = (call) async {
            if (call.startsWith(failingCall)) throw error;
            if (call.startsWith('cancel ')) atCancel.add(await b.remembered());
          };
        final scheduler = b.newScheduler(notifications: phone);
        await expectLater(
          scheduler.run(),
          throwsA(predicate((e) => identical(e, error))),
        );
        expect(phone.calls.where((c) => c.startsWith('cancel ')), hasLength(1));
        expect(atCancel, [
          ['c$cell LV21 $day scheduled'],
        ], reason: 'the row while the number is cancelled, from $start');
        expect(await b.remembered(), isEmpty);
      }
    });

    test('the cancel after the error throws too: the row is forgotten all '
        'the same, and the FIRST error goes on (D48 (f))', () async {
      final (b, phone, scheduler) = await counting(before);
      await b.addCell();
      await scheduler.run();
      final id = (await b.rememberedIds()).single;
      final first = fixtureError('schedule');
      final second = fixtureError('cancel');
      phone.failWith = (call) => switch (call) {
        _ when call == 'schedule $id' => first,
        _ when call == 'cancel $id' => second,
        _ => null,
      };
      await expectLater(
        scheduler.run(),
        throwsA(predicate((e) => identical(e, first))),
      );
      expect(phone.calls.sublist(phone.calls.length - 2), [
        'schedule $id',
        'cancel $id',
      ]);
      expect(await b.remembered(), isEmpty);
    });

    test('two levels of one cell: an error on one level forgets the row of '
        'that level only; the other stays remembered and on the phone '
        '(D48 (f), review R1)', () async {
      final (b, phone, scheduler) = await counting(before);
      final cell = await b.addCell(
        manufactured: ManufactureDate.day(d('2024-05-10')),
      );
      await scheduler.run();
      // LV22 of F: 23 months from 2024-05-10, its time before 2 months
      // earlier (R13 of rules.md), as in the test of CELL-24 above.
      expect(await b.remembered(), [
        'c$cell LV21 $day scheduled',
        'c$cell LV22 2026-02-10 scheduled',
      ]);
      final rows = await b.db.cellNotificationsOf(cell);
      final lv21 = rows.singleWhere((r) => short(r.levelKey) == 'LV21').id!;
      final lv22 = rows.singleWhere((r) => short(r.levelKey) == 'LV22').id!;
      final error = fixtureError('schedule');
      phone.failWith = (call) => call == 'schedule $lv21' ? error : null;
      await expectLater(
        scheduler.run(),
        throwsA(predicate((e) => identical(e, error))),
      );
      expect(await b.remembered(), ['c$cell LV22 2026-02-10 scheduled']);
      expect([
        for (final n in phone.inner.scheduled) n.content.key.value,
      ], contains(lv22));
    });

    test('present behaviour, accepted for M4 (decision D48 (g)): a day moved '
        'by a correction, a reminder already shown for that limit on its '
        'first day, then an error of the phone: the row is forgotten and '
        'the reminder of the moved day is not sent (D43 (y) reads the '
        'forgotten row as never scheduled; review S1)', () async {
      final b = await Bench.open(at(d('2024-10-20'), 12, 0));
      final cell = await b.addCell();
      await b.scheduler.run();
      b.now = at(d('2024-11-02'), 12, 0);
      b.phone.fire();
      await b.scheduler.run();
      expect(await b.remembered(), ['c$cell LV21 $day shown']);
      await b.db.correctCell(
        cell,
        cellTypeId: b.ct21,
        position: 1,
        manufactureDate: null,
        installationDate: d('2024-06-10'),
      );
      await b.scheduler.run();
      final moved = d('2024-11-10');
      expect(await b.remembered(), [
        'c$cell LV21 $day shown',
        'c$cell LV21 $moved scheduled',
      ]);
      // A phone that lost its storage, and whose schedule() then fails.
      final fresh = FakeNotifications(now: () => b.now, permitted: true);
      final error = fixtureError('schedule');
      final phone = CountingNotifications(fresh, now: () => b.now)
        ..failWith = (call) => call.startsWith('schedule') ? error : null;
      final scheduler = b.newScheduler(notifications: phone);
      b.now = at(d('2024-11-05'), 12, 0);
      await expectLater(
        scheduler.run(),
        throwsA(predicate((e) => identical(e, error))),
      );
      expect(await b.remembered(), ['c$cell LV21 $day shown']);
      phone.failWith = null;
      b.now = at(moved, 12, 0);
      phone.fire();
      final report = await scheduler.run();
      expect(report.shownAtOnce, 0);
      expect(report.markedShown, 0);
      expect(phone.total, 0);
      expect(await b.remembered(), ['c$cell LV21 $day shown']);
    });
  });

  test('a report is a value', () async {
    final b = await Bench.open(before);
    await b.addCell();
    final report = await b.scheduler.run();
    const expected = CellReminderReport(
      permitted: true,
      scheduled: 1,
      shownAtOnce: 0,
      markedShown: 0,
      cancelled: 0,
      waitingForPermission: 0,
    );
    expect(report, expected);
    expect(report.hashCode, expected.hashCode);
    expect(
      report,
      isNot(
        const CellReminderReport(
          permitted: true,
          scheduled: 1,
          shownAtOnce: 0,
          markedShown: 0,
          cancelled: 0,
          waitingForPermission: 1,
        ),
      ),
    );
    expect(report.toString(), contains('scheduled: 1'));
  });

  group('the keys of the phone (D41 (f), (g))', () {
    test('a pending notification of the range of the rows that no row '
        'holds is cancelled; one of the other range is left', () async {
      final b = await Bench.open(before);
      await b.phone.start();
      ScheduledNotification fixture(int key) => ScheduledNotification(
        content: NotificationContent(
          key: NotificationKey(key),
          title: 'Fixture',
          body: 'Fixture',
          opens: 'fixture/unit/1',
          channel: const NotificationChannel(
            id: 'fixture',
            name: 'Fixture',
            description: 'Fixture',
            importance: NotificationImportance.low,
          ),
        ),
        day: day,
        time: cellReminderTime,
      );
      await b.phone.schedule(fixture(77));
      await b.phone.schedule(fixture(NotificationKey.othersMinimum + 1));
      final report = await b.scheduler.run();
      expect(report.cancelled, 1);
      expect(
        [for (final n in b.phone.scheduled) n.content.key.value],
        [NotificationKey.othersMinimum + 1],
      );
    });
  });

  group('the changes of the data', () {
    test('a cell changed (D40 (e)): the old cell loses its pending reminder '
        '(D40 (l)), a reminder shown for it leaves the shade and stays '
        'recorded (D43 (ab)); the new cell gets its own', () async {
      final b = await Bench.open(before);
      final old = await b.addCell(installed: '2024-05-01');
      final other = await b.addCell(position: 2);
      await b.scheduler.run();
      // The old cell's reminder is 2024-10-01: fired and shown.
      b.now = at(d('2024-10-02'), 12, 0);
      b.phone.fire();
      await b.scheduler.run();
      expect(b.shade(), hasLength(1));
      final changed = await b.db.changeCell(
        b.unitId,
        1,
        cellTypeId: b.ct21,
        date: d('2024-10-02'),
      );
      await b.scheduler.run();
      expect(b.shade(), isEmpty);
      expect(await b.remembered(), [
        'c$old LV21 2024-10-01 shown',
        'c$other LV21 2024-11-01 scheduled',
        'c$changed LV21 2025-03-02 scheduled',
      ]);
      expect(b.phone.scheduled, hasLength(2));
    });

    test('a removal date: its scheduled reminder is cancelled and '
        'forgotten; put back, it is scheduled again', () async {
      final b = await Bench.open(before);
      final cell = await b.addCell();
      await b.scheduler.run();
      await b.db.setCellRemovalDate(cell, d('2024-09-01'));
      await b.scheduler.run();
      expect(b.phone.scheduled, isEmpty);
      expect(await b.remembered(), isEmpty);
      await b.db.clearCellRemovalDate(cell);
      await b.scheduler.run();
      expect(await b.remembered(), ['c$cell LV21 $day scheduled']);
    });

    test('a corrected installation date moves the day: the old one is '
        'cancelled, the new one scheduled under a new key (D40 (l), '
        'D41 (i))', () async {
      final b = await Bench.open(before);
      final cell = await b.addCell();
      await b.scheduler.run();
      final old = (await b.rememberedIds()).single;
      await b.db.correctCell(
        cell,
        cellTypeId: b.ct21,
        position: 1,
        manufactureDate: null,
        installationDate: d('2024-07-01'),
      );
      await b.scheduler.run();
      final now = (await b.rememberedIds()).single;
      expect(now, isNot(old));
      expect(await b.remembered(), ['c$cell LV21 2024-12-01 scheduled']);
      expect(b.pendingOnPhone(), ['$now 2024-12-01 09:00']);
    });

    test('a corrected type: the reminder of the old level is cancelled and '
        'forgotten, the level of the new type scheduled', () async {
      final b = await Bench.open(before);
      final cell = await b.addCell();
      await b.scheduler.run();
      await b.db.correctCell(
        cell,
        cellTypeId: b.ct22,
        position: 1,
        manufactureDate: null,
        installationDate: d('2024-06-01'),
      );
      await b.scheduler.run();
      // LV27 of F: 3 years from 2024-06-01, its time before 2 months
      // earlier.
      expect(await b.remembered(), ['c$cell LV27 2027-04-01 scheduled']);
      expect(b.phone.scheduled, hasLength(1));
    });

    test('a corrected position: scheduled again under the same key with '
        'the new facts', () async {
      final b = await Bench.open(before);
      final cell = await b.addCell();
      await b.scheduler.run();
      final ids = await b.rememberedIds();
      await b.db.correctCell(
        cell,
        cellTypeId: b.ct21,
        position: 3,
        manufactureDate: null,
        installationDate: d('2024-06-01'),
      );
      await b.scheduler.run();
      expect(await b.rememberedIds(), ids);
      expect(b.phone.scheduled.single.content.body, endsWith('position 3'));
    });

    test('an edited level (the cell types as they apply now) moves the day '
        '(D40 (l))', () async {
      final b = await Bench.open(before);
      final cell = await b.addCell();
      await b.scheduler.run();
      b.types.file =
          (Trial()..levelLimit('LV21', lv21('9', source: SourceKind.user)))
              .cellTypes();
      await b.scheduler.run();
      expect(await b.remembered(), ['c$cell LV21 2025-01-01 scheduled']);
      expect(b.phone.scheduled.single.day, d('2025-01-01'));
    });

    test('a unit archived: its reminders are cancelled, and a shown one '
        'leaves the shade; brought back, what was shown is not repeated '
        'and what is to come is scheduled again (D43 (z), (ab))', () async {
      final b = await Bench.open(before);
      final early = await b.addCell(installed: '2024-05-01');
      final late = await b.addCell(position: 2);
      await b.scheduler.run();
      b.now = at(d('2024-10-02'), 12, 0);
      b.phone.fire();
      await b.scheduler.run();
      await b.db.archiveUnit(b.unitId, d('2024-10-02'));
      await b.scheduler.run();
      expect(b.phone.scheduled, isEmpty);
      expect(b.shade(), isEmpty);
      expect(await b.remembered(), ['c$early LV21 2024-10-01 shown']);
      await b.db.unarchiveUnit(b.unitId);
      final report = await b.scheduler.run();
      expect(report.shownAtOnce, 0);
      expect(await b.remembered(), [
        'c$early LV21 2024-10-01 shown',
        'c$late LV21 2024-11-01 scheduled',
      ]);
    });

    test('a unit deleted outside the scheduler (as after a crash between the '
        'deletion kept and the cancelling): its pending numbers are swept by '
        'the next pass (D41 (g))', () async {
      final b = await Bench.open(before);
      await b.addCell();
      await b.scheduler.run();
      await b.db.deleteUnit(b.unitId);
      expect(b.phone.scheduled, hasLength(1));
      final report = await b.scheduler.run();
      expect(report.cancelled, 1);
      expect(b.phone.scheduled, isEmpty);
    });

    /// A unit with a reminder shown (in the shade) and one pending.
    Future<Bench> shownAndPending() async {
      final b = await Bench.open(before);
      await b.addCell(installed: '2024-05-01');
      await b.addCell(position: 2);
      await b.scheduler.run();
      b.now = at(d('2024-10-02'), 12, 0);
      b.phone.fire();
      await b.scheduler.run();
      expect(b.shade(), hasLength(1));
      expect(b.phone.scheduled, hasLength(1));
      return b;
    }

    test(
      'deleteUnit, the deletion kept: the pending and the shown reminders '
      'of its cells are cancelled after it (D41 (g), D43 (ab), D45 (o))',
      () async {
        final b = await shownAndPending();
        final phone = RecordingNotifications(b.phone);
        final scheduler = b.newScheduler(notifications: phone);
        final cancelsAtDeletion = <String>[];
        await scheduler.deleteUnit(b.unitId, () async {
          cancelsAtDeletion.addAll(
            phone.calls.where((c) => c.startsWith('cancel')),
          );
          await b.db.deleteUnit(b.unitId);
        });
        expect(cancelsAtDeletion, isEmpty);
        expect(b.shade(), isEmpty);
        expect(b.phone.scheduled, isEmpty);
        expect(await b.remembered(), isEmpty);
        expect(phone.calls.where((c) => c.startsWith('cancel')), hasLength(2));
      },
    );

    test('deleteUnit, the deletion refused: nothing is cancelled, no row '
        'changes, and the refusal goes on as it is; the reminder then fires '
        'and is recorded as shown, truly (probe F3)', () async {
      final b = await shownAndPending();
      final rows = await b.remembered();
      final refusal = RefusalException(Refusal.recordedRuns, 'fixture');
      await expectLater(
        b.scheduler.deleteUnit(b.unitId, () async => throw refusal),
        throwsA(same(refusal)),
      );
      expect(b.shade(), hasLength(1));
      expect(b.phone.scheduled, hasLength(1));
      expect(await b.remembered(), rows);
      b.now = at(day, 9, 5);
      b.phone.fire();
      final report = await b.scheduler.run();
      expect(report.markedShown, 1);
      expect(b.shade(), hasLength(2));
    });

    test('deleteCell, the deletion kept: its pending and shown reminders are '
        'cancelled after it, those of the other cells stay (D43 (ab), '
        'D45 (o))', () async {
      final b = await Bench.open(before);
      final early = await b.addCell(installed: '2024-05-01');
      final late = await b.addCell(position: 2);
      await b.scheduler.run();
      b.now = at(d('2024-10-02'), 12, 0);
      b.phone.fire();
      await b.scheduler.run();
      // A third reminder of the first cell, pending: its LV22 once a
      // manufacture date is typed.
      await b.db.correctCell(
        early,
        cellTypeId: b.ct21,
        position: 1,
        manufactureDate: ManufactureDate.day(d('2024-05-10')),
        installationDate: d('2024-05-01'),
      );
      await b.scheduler.run();
      expect(b.shade(), hasLength(1));
      expect(b.phone.scheduled, hasLength(2));
      final lateKey = [
        for (final r in await b.db.cellNotificationsOf(late)) r.id!,
      ].single;
      var deleted = false;
      final phone = RecordingNotifications(b.phone)
        ..beforeCall = (call) async {
          if (call.startsWith('cancel')) expect(deleted, isTrue);
        };
      // The deletion given: the layer of this branch has no deletion of a
      // cell (task E adds it), so a deletion that is kept is played here by
      // a function that returns.
      await b
          .newScheduler(notifications: phone)
          .deleteCell(early, () async => deleted = true);
      expect(phone.calls.where((c) => c.startsWith('cancel')), hasLength(2));
      expect(b.shade(), isEmpty);
      expect(
        [for (final n in b.phone.scheduled) n.content.key.value],
        [lateKey],
      );
    });

    test('deleteCell, the deletion refused: nothing is cancelled, no row '
        'changes, and the refusal goes on as it is', () async {
      final b = await shownAndPending();
      final rows = await b.remembered();
      final cell = (await b.db.cellsOf(b.unitId)).first.id;
      final refusal = RefusalException(Refusal.runInProgress, 'fixture');
      await expectLater(
        b.scheduler.deleteCell(cell, () async => throw refusal),
        throwsA(same(refusal)),
      );
      expect(b.shade(), hasLength(1));
      expect(b.phone.scheduled, hasLength(1));
      expect(await b.remembered(), rows);
    });

    test('a deletion waits for the pass in progress, and a pass asked '
        'during it waits for the deletion', () async {
      final b = await Bench.open(before);
      await b.addCell();
      final entered = Completer<void>();
      final gate = Completer<void>();
      final order = <String>[];
      b.types.onRead = () async {
        order.add('pass ${b.types.reads}');
        if (b.types.reads == 1) {
          entered.complete();
          await gate.future;
        }
        order.add('end of pass ${b.types.reads}');
      };
      final first = b.scheduler.run();
      await entered.future;
      final deletion = b.scheduler.deleteUnit(b.unitId, () async {
        order.add('delete');
        await b.db.deleteUnit(b.unitId);
      });
      final second = b.scheduler.run();
      await pumpEventQueue();
      expect(order, ['pass 1']);
      gate.complete();
      await Future.wait([first, deletion, second]);
      expect(order, [
        'pass 1',
        'end of pass 1',
        'delete',
        'pass 2',
        'end of pass 2',
      ]);
      expect(b.phone.scheduled, isEmpty);
    });

    test('a reminder already shown is never scheduled again: the layer\'s '
        'refusal is read as "shown", never thrown out of a pass', () async {
      final b = await Bench.open(inside);
      final cell = await b.addCell();
      // The row is written as shown after the pass read the rows and
      // before it takes its steps (the cell types are read in between).
      b.types.onRead = () => b.db.rememberCellNotification(
        CellNotification(
          cellId: cell,
          levelKey: 'cell-types.LV21',
          nearingStart: day,
          state: NotificationState.shown,
        ),
      );
      final report = await b.scheduler.run();
      expect(report.shownAtOnce, 0);
      expect(b.shade(), isEmpty);
      expect(await b.remembered(), ['c$cell LV21 $day shown']);
    });
  });

  group('the order of a pass', () {
    test('cancelled before forgotten, remembered before scheduled', () async {
      final b = await Bench.open(before);
      final cell = await b.addCell();
      final phone = RecordingNotifications(b.phone);
      final rowsAtCall = <String, List<int>>{};
      phone.beforeCall = (call) async =>
          rowsAtCall[call] = await b.rememberedIds();
      final scheduler = b.newScheduler(notifications: phone);
      await scheduler.run();
      final first = (await b.rememberedIds()).single;
      expect(phone.calls, [
        'start',
        'isPermitted',
        'pending',
        'schedule $first',
      ]);
      expect(rowsAtCall['schedule $first'], [first]);
      await b.db.correctCell(
        cell,
        cellTypeId: b.ct21,
        position: 1,
        manufactureDate: null,
        installationDate: d('2024-07-01'),
      );
      phone.calls.clear();
      await scheduler.run();
      final second = (await b.rememberedIds()).single;
      expect(phone.calls, [
        'start',
        'isPermitted',
        'pending',
        'cancel $first',
        'schedule $second',
      ]);
      expect(rowsAtCall['cancel $first'], [first]);
      expect(rowsAtCall['schedule $second'], [second]);
    });

    test(
      'shown at once: remembered before shown, recorded shown after',
      () async {
        final b = await Bench.open(inside);
        await b.addCell();
        final phone = RecordingNotifications(b.phone);
        final statesAtShow = <String>[];
        phone.beforeCall = (call) async {
          if (call.startsWith('show')) {
            statesAtShow.addAll(await b.remembered());
          }
        };
        await b.newScheduler(notifications: phone).run();
        expect(statesAtShow, [endsWith('scheduled')]);
        expect(await b.remembered(), [endsWith('shown')]);
      },
    );
  });

  group('the cell types file cannot be built', () {
    test('the pass throws, after sweeping what needs no day; the next pass '
        'with a good file repairs', () async {
      final b = await Bench.open(before);
      await b.addCell();
      await b.phone.start();
      await b.phone.schedule(
        ScheduledNotification(
          content: NotificationContent(
            key: NotificationKey(77),
            title: 'Fixture',
            body: 'Fixture',
            opens: '',
            channel: cellAgeChannel(FixtureTexts()),
          ),
          day: day,
          time: cellReminderTime,
        ),
      );
      b.types.failure = StateError('fixture: the file cannot be built');
      await expectLater(b.scheduler.run(), throwsStateError);
      expect(b.phone.scheduled, isEmpty);
      expect(await b.remembered(), isEmpty);
      b.types.failure = null;
      final report = await b.scheduler.run();
      expect(report.scheduled, 1);
    });
  });

  group('when it runs', () {
    test('which changes call for a pass: units, cells, levels and the '
        'catalogue; never its own writes, the runs or the settings', () {
      for (final area in DataArea.values) {
        expect(concernsCellReminders(DataChange({area})), switch (area) {
          DataArea.units ||
          DataArea.cells ||
          DataArea.levels ||
          DataArea.catalogue => isTrue,
          DataArea.settings ||
          DataArea.runs ||
          DataArea.runContent ||
          DataArea.cellNotifications => isFalse,
        }, reason: area.name);
      }
      expect(
        concernsCellReminders(
          DataChange({DataArea.cellNotifications, DataArea.units}),
        ),
        isTrue,
      );
    });

    test('a burst of changes during one pass gives one following pass, and '
        'the passes never overlap', () async {
      final b = await Bench.open(before);
      await b.addCell();
      final entered = Completer<void>();
      final gate = Completer<void>();
      var running = 0;
      var most = 0;
      b.types.onRead = () async {
        running++;
        most = most > running ? most : running;
        if (b.types.reads == 1) {
          entered.complete();
          await gate.future;
        }
        running--;
      };
      final changes = StreamController<DataChange>();
      final errors = <Object>[];
      final subscription = b.scheduler.followChanges(
        changes.stream,
        onError: (e, _) => errors.add(e),
      );
      changes.add(DataChange({DataArea.cells}));
      await entered.future;
      for (var i = 0; i < 5; i++) {
        changes.add(DataChange({DataArea.units}));
      }
      changes.add(DataChange({DataArea.cellNotifications}));
      await pumpEventQueue();
      gate.complete();
      await drain(b);
      expect(b.types.reads, 2);
      expect(most, 1);
      expect(errors, isEmpty);
      await subscription.cancel();
      await changes.close();
    });

    test('following the layer itself: its own writes call for no pass, so '
        'it does not loop', () async {
      final b = await Bench.open(before);
      final errors = <Object>[];
      final subscription = b.scheduler.followChanges(
        b.db.changes(),
        onError: (e, _) => errors.add(e),
      );
      await b.addCell();
      for (var i = 0; i < 4; i++) {
        await drain(b);
      }
      expect(b.types.reads, 1);
      expect(b.phone.scheduled, hasLength(1));
      expect(errors, isEmpty);
      await subscription.cancel();
    });

    test('the failure of a followed pass goes to onError', () async {
      final b = await Bench.open(before);
      b.types.failure = StateError('fixture');
      final errors = <Object>[];
      final changes = StreamController<DataChange>();
      final subscription = b.scheduler.followChanges(
        changes.stream,
        onError: (e, _) => errors.add(e),
      );
      changes.add(DataChange({DataArea.levels}));
      await drain(b);
      expect(errors, [isA<StateError>()]);
      await subscription.cancel();
      await changes.close();
    });

    test(
      'calls of run() during a pass share the one pass that follows',
      () async {
        final b = await Bench.open(before);
        final entered = Completer<void>();
        final gate = Completer<void>();
        b.types.onRead = () async {
          if (b.types.reads == 1) {
            entered.complete();
            await gate.future;
          }
        };
        final first = b.scheduler.run();
        await entered.future;
        final second = b.scheduler.run();
        final third = b.scheduler.run();
        expect(identical(second, third), isTrue);
        gate.complete();
        await Future.wait([first, second, third]);
        expect(b.types.reads, 2);
      },
    );
  });

  group('what a touch opens (D40 (l), D43 (ae))', () {
    test('unit/<id>, read back; anything else names no unit', () {
      expect(opensUnit(7), 'unit/7');
      expect(unitOpenedBy(opensUnit(7)), 7);
      expect(unitOpenedBy(opensUnit(123456789)), 123456789);
      for (final other in [
        '',
        'fixture/unit/1',
        'unit/',
        'unit/x',
        'unit/0',
        'unit/07',
        'unit/7/',
        ' unit/7',
        'unit/12345678901234567890',
      ]) {
        expect(unitOpenedBy(other), isNull, reason: other);
      }
      expect(() => opensUnit(0), throwsArgumentError);
    });
  });

  test('the fixed choices of decision D40 (l) and D43 (ae), D41 (j)', () {
    expect(cellAgeChannelId, 'cell-age');
    expect(cellAgeImportance, NotificationImportance.defaultImportance);
    expect((cellReminderTime.hour, cellReminderTime.minute), (9, 0));
    expect(reminderMoment(day), DateTime(2024, 11, 1, 9));
  });
}
