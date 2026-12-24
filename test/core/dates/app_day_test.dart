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

// The day of today for every screen (lib/core/dates/app_day.dart; decision
// D43 (k)): it notifies at local midnight, again at each midnight, and on a
// return to the foreground on another day, never on the same day; it leaves
// no timer and no observer once disposed. The times are TEST FIXTURES,
// invented; the clock is a variable of the test, moved by hand, and the
// timer runs in the fake time of the test.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/core/dates/app_day.dart';
import 'package:universal_ccr_checklist/core/dates/calendar_date.dart';

void main() {
  testWidgets('at midnight the day changes once and the listeners are told; '
      'the timer is set again, so the next midnight changes it again', (
    tester,
  ) async {
    // TEST FIXTURE: thirty seconds before midnight.
    var now = DateTime(2026, 12, 6, 23, 59, 30);
    final day = AppDay(now: () => now)..start();
    addTearDown(day.dispose);
    var told = 0;
    day.addListener(() => told++);
    expect(day.today, CalendarDate(2026, 12, 6));

    await tester.pump(const Duration(seconds: 29));
    expect(told, 0);
    now = DateTime(2026, 12, 7, 0, 0, 1);
    await tester.pump(const Duration(seconds: 2));
    expect(told, 1);
    expect(day.today, CalendarDate(2026, 12, 7));

    // The whole next day, then its midnight.
    now = DateTime(2026, 12, 8, 0, 0, 1);
    await tester.pump(const Duration(days: 1));
    expect(told, 2);
    expect(day.today, CalendarDate(2026, 12, 8));
  });

  testWidgets('a return to the foreground on another day tells the '
      'listeners; on the same day it does not', (tester) async {
    var now = DateTime(2026, 12, 6, 10);
    final day = AppDay(now: () => now)..start();
    addTearDown(day.dispose);
    var told = 0;
    day.addListener(() => told++);

    now = DateTime(2026, 12, 6, 20);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    expect(told, 0);

    // The phone slept past midnight: its timer has not fired yet.
    now = DateTime(2026, 12, 9, 7);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    expect(told, 1);
    expect(day.today, CalendarDate(2026, 12, 9));

    // A change of zone that gives the day before is a new day too.
    now = DateTime(2026, 12, 8, 23);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    expect(told, 2);
    expect(day.today, CalendarDate(2026, 12, 8));
  });

  testWidgets('once disposed, no timer is left and a return to the '
      'foreground reads nothing', (tester) async {
    var reads = 0;
    final day = AppDay(
      now: () {
        reads++;
        return DateTime(2026, 12, 6, 23, 59, 59);
      },
    )..start();
    final readsAtStart = reads;
    day.dispose();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    expect(reads, readsAtStart);
    // The test framework fails a test that ends with a pending timer.
  });

  testWidgets('started twice, it sets one timer', (tester) async {
    var reads = 0;
    final day = AppDay(
      now: () {
        reads++;
        return DateTime(2026, 12, 6, 12);
      },
    );
    addTearDown(day.dispose);
    day.start();
    final once = reads;
    day.start();
    expect(reads, once);
  });
}
