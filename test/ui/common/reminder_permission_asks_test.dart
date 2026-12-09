// What the diver said about the permission of the notifications during one
// run of the application (lib/ui/common/reminder_permission_asks.dart;
// decisions D59 (f), D62 (d), D78 (b)), on the reminders played by the test
// (FakeCellReminders). Its place in the frame: test/ui/units/
// reminder_permission_notice_test.dart.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/ui/common/cell_reminders.dart';
import 'package:universal_ccr_checklist/ui/common/reminder_permission_asks.dart';

import '../../support/app_fixtures.dart';

/// TEST FIXTURES: statuses of the reminders.
const ReminderStatus _waiting = ReminderStatus(
  permission: ReminderPermission.notPermitted,
  waiting: 1,
);

/// TEST FIXTURE: the status that a pass gives after a refusal, when it
/// differs from the one before (here, one more reminder waits).
const ReminderStatus _afterARefusal = ReminderStatus(
  permission: ReminderPermission.notPermitted,
  waiting: 2,
);
const ReminderStatus _permitted = ReminderStatus(
  permission: ReminderPermission.permitted,
  waiting: 0,
);

void main() {
  test('at the start nothing is said: the notice may show', () {
    final asks = ReminderPermissionAsks();
    expect(asks.notNow, isFalse);
    expect(asks.askedNotPermitted, isFalse);
    expect(asks.asking, isFalse);
    expect(asks.noticeHidden, isFalse);
  });

  test('"Not now" hides the notice and asks nothing', () {
    final asks = ReminderPermissionAsks();
    var told = 0;
    asks.addListener(() => told++);
    asks.sayNotNow();
    asks.sayNotNow();
    expect(asks.notNow, isTrue);
    expect(asks.noticeHidden, isTrue);
    expect(asks.askedNotPermitted, isFalse);
    expect(told, 1);
  });

  test('an ask runs once while it runs; after it, permitted: nothing is '
      'hidden', () async {
    final asks = ReminderPermissionAsks();
    final reminders = FakeCellReminders(initial: _waiting);
    final answer = Completer<void>();
    reminders.onAskPermission = () async {
      await answer.future;
      reminders.statusNotifier.value = _permitted;
    };
    final first = asks.ask(reminders);
    expect(asks.asking, isTrue);
    final second = asks.ask(reminders);
    answer.complete();
    await Future.wait([first, second]);
    expect(reminders.calls, ['askPermission']);
    expect(asks.asking, isFalse);
    expect(asks.askedNotPermitted, isFalse);
    expect(asks.noticeHidden, isFalse);
  });

  test('an ask that leaves the status not permitted hides the notice until '
      'the next start (a refusal, or Android showed nothing: decision '
      'D62 (d))', () async {
    final asks = ReminderPermissionAsks();
    final reminders = FakeCellReminders(initial: _waiting);
    await asks.ask(reminders);
    expect(reminders.calls, ['askPermission']);
    // No pass told anything during the call: a refusal is not known
    // (decision D80 (e)).
    expect(asks.askedNotPermitted, isFalse);
    expect(asks.noticeHidden, isTrue);
    expect(asks.notNow, isFalse);
  });

  test('decision D80 (e): "not permitted" is said only when a pass that '
      'ended during the call said it; a request that failed runs no pass and '
      'says nothing', () async {
    final asks = ReminderPermissionAsks();
    final reminders = FakeCellReminders(initial: _waiting);
    // The request fails: the wiring logs it and runs no pass, so the status
    // tells no one.
    await asks.ask(reminders);
    expect(asks.askedNotPermitted, isFalse);
    expect(asks.noticeHidden, isTrue, reason: 'decision D59 (f)');

    // A pass ends during the next call, and says "not permitted".
    reminders.onAskPermission = () async {
      reminders.statusNotifier.value = _afterARefusal;
    };
    await asks.ask(reminders);
    expect(asks.askedNotPermitted, isTrue);

    // A later request that fails: nothing new is known, what was said stays.
    reminders.onAskPermission = null;
    await asks.ask(reminders);
    expect(asks.askedNotPermitted, isTrue);

    // A pass that ends with "permitted": nothing refused any more.
    reminders.onAskPermission = () async {
      reminders.statusNotifier.value = _permitted;
    };
    await asks.ask(reminders);
    expect(asks.askedNotPermitted, isFalse);
    expect(asks.noticeHidden, isFalse);
  });

  test(
    'decision D80 (e): while a call runs, what was said before stays',
    () async {
      final asks = ReminderPermissionAsks();
      final reminders = FakeCellReminders(initial: _waiting);
      reminders.onAskPermission = () async {
        reminders.statusNotifier.value = _afterARefusal;
      };
      await asks.ask(reminders);
      expect(asks.askedNotPermitted, isTrue);
      final answer = Completer<void>();
      reminders.onAskPermission = () => answer.future;
      final second = asks.ask(reminders);
      expect(asks.asking, isTrue);
      expect(asks.askedNotPermitted, isTrue);
      answer.complete();
      await second;
    },
  );
}
