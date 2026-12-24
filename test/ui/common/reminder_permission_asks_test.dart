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
/// differs from the one before (here, one more reminder waits): the rare
/// case where a refusal is told.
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
    expect(asks.askedNotPermitted, isTrue);
    expect(asks.noticeHidden, isTrue);
    expect(asks.notNow, isFalse);
  });

  test('decision D81 (which changes D80 (e)): after ANY ask that left the '
      'status not permitted, "not permitted" is said, the same flag that '
      'hides the notice: a refusal that tells no status, a request that '
      'failed, a refusal that tells one; "permitted" clears it', () async {
    final asks = ReminderPermissionAsks();
    final reminders = FakeCellReminders(initial: _waiting);
    // A refusal: the pass ends with the same status as before, which tells
    // no one (the usual case on a phone).
    var told = 0;
    reminders.statusNotifier.addListener(() => told++);
    reminders.onAskPermission = () async {
      reminders.statusNotifier.value = const ReminderStatus(
        permission: ReminderPermission.notPermitted,
        waiting: 1,
      );
    };
    await asks.ask(reminders);
    expect(told, 0, reason: 'no status told during the call');
    expect(asks.askedNotPermitted, isTrue);
    expect(asks.noticeHidden, isTrue, reason: 'decision D59 (f)');

    // A request that fails: the wiring logs it and runs no pass.
    final second = ReminderPermissionAsks();
    reminders.onAskPermission = null;
    await second.ask(reminders);
    expect(second.askedNotPermitted, isTrue);
    expect(second.noticeHidden, isTrue);

    // A pass that ends during the call with a status that differs, and
    // says "not permitted".
    reminders.onAskPermission = () async {
      reminders.statusNotifier.value = _afterARefusal;
    };
    await asks.ask(reminders);
    expect(asks.askedNotPermitted, isTrue);

    // A pass that ends with "permitted": nothing to say any more.
    reminders.onAskPermission = () async {
      reminders.statusNotifier.value = _permitted;
    };
    await asks.ask(reminders);
    expect(asks.askedNotPermitted, isFalse);
    expect(asks.noticeHidden, isFalse);

    // A new start: a new object says nothing.
    final third = ReminderPermissionAsks();
    expect(third.askedNotPermitted, isFalse);
    expect(third.noticeHidden, isFalse);
  });

  test('decision D81: while a call runs, what was said before stays, also '
      'when the earlier call told no status', () async {
    final asks = ReminderPermissionAsks();
    final reminders = FakeCellReminders(initial: _waiting);
    await asks.ask(reminders);
    expect(asks.askedNotPermitted, isTrue);
    final answer = Completer<void>();
    reminders.onAskPermission = () => answer.future;
    final second = asks.ask(reminders);
    expect(asks.asking, isTrue);
    expect(asks.askedNotPermitted, isTrue);
    expect(asks.noticeHidden, isTrue);
    answer.complete();
    await second;
    expect(asks.asking, isFalse);
    expect(asks.askedNotPermitted, isTrue);
  });
}
