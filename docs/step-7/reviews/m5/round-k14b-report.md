## Round K14b: report of the implementer

Round K14b is done. The fakes now remove a group's children when its summary is cancelled, as Android does. With that, 10 new tests failed on the K14 code; the corrected layer passes them all. `tools/check.sh` exits 0 on my last commit, 5da7135, with a clean tree.

## First: what the code or the source showed about the brief and the review

The brief's statements about the code are true:
- K14 cancels the summary key to move or drop a pending summary (`plugin_notifications.dart:555` and `notification_groups.dart:262-264` at 81b12d7).
- The plugin lines the brief cites hold, in `~/.pub-cache/hosted/pub.dev/flutter_local_notifications-23.0.4/android/.../FlutterLocalNotificationsPlugin.java`:
  - **Lines 898-910:** `saveScheduledNotification` drops the stored entry with the same id, then adds the new one.
  - **Lines 748-754:** `getBroadcastPendingIntent` builds `PendingIntent.getBroadcast(context, id, intent, FLAG_UPDATE_CURRENT | FLAG_IMMUTABLE)`.
  - **Line 676:** `zonedScheduleNotification` calls it with `notificationDetails.id` as the request code.
  - **Lines 2013-2025:** `cancelNotification` cancels the alarm, then `notificationManager.cancel(id)`, then `removeNotificationFromCache`.
  - `zonedSchedule` (lines 1849-1862) never cancels the notification already shown.

Three things the brief does not say:
1. **What a pass does with the old reminders (letter b):** the pass of the scheduler does schedule again what is already pending under the same key. Details under (b).
2. **The main branch:** `git merge-base --is-ancestor main HEAD` exits 1. As the brief says, main moved on from a315f81 with documents only; the four checks of the brief all held (path, branch, 81b12d7, clean tree).
3. **A gap I closed:** `cancel()` did not refuse a key of the summary range, so a caller could have cancelled a summary key. No caller does today, but I added a guard (commit 46496e6, below).

## tools/check.sh
- **On 2b1be61:** EXIT 0.
- **On my last commit 5da7135, clean tree:**
  - `06:31 +7854 ~1: All tests passed!`
  - Linux integration tests: `02:03 +10: All tests passed!`
  - `PASS`, `EXIT 0`.
- **`python3 -I tools/gate.py M6`:** `M6: 11 requirements, 1 not proven`. The one is FIELD-43, which was already unproven before K14 (review, S4).

## Worktree, branch, commits
- **Worktree:** /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_f362a5c8-b3a-1
- **Branch:** worktree-wf_f362a5c8-b3a-1, started from 81b12d7.
- **Commits:**
  - 8181dea: (a)
  - f0436ce: (b)
  - 2b1be61: (c)
  - 46496e6: (a), the guard on `cancel()`
  - 5da7135: (c), one line about that guard
- **`git status --short`:** empty.
- **`GIT_OPTIONAL_LOCKS=0 git diff --stat 81b12d7 HEAD`:**
```
 docs/step-7/cell-reminders.md                      |  17 +-
 integration_test/timer_background_test.dart        |  30 +++
 lib/platform/notifications/fake_notifications.dart |  43 +++-
 .../notifications/notification_groups.dart         |  51 +++--
 .../notifications/plugin_notifications.dart        |  12 +-
 .../notifications/notification_groups_test.dart    |  83 +++++++-
 .../platform/notifications/notifications_test.dart | 230 ++++++++++++++++++++-
 .../reminders/cell_reminders_old_package_test.dart | 193 +++++++++++++++++
 8 files changed, 629 insertions(+), 30 deletions(-)
```
- **Scratch:** the scratch folder `trip-k14b`, with its one copy of the project, is deleted.

## (a) Done: commits 8181dea and 46496e6

### The rule, in `planSummary` (`lib/platform/notifications/notification_groups.dart`)
- **A child is in the shade:**
  - the summary is never cancelled;
  - it is shown if it is not in the shade;
  - a pending summary that a pending child needs at another moment is scheduled again under its key;
  - otherwise the pending summary is left to ring.
- **No child is in the shade:** the summary is cancelled only if it is in the shade, or if no pending child needs the pending one. It is then scheduled again at the earliest moment of the children still pending. Otherwise it is moved by a schedule, without a cancel.
- `cancelAll` is unchanged.
- **New guard:** `cancel()` of a key of the summary range now does nothing and never reaches the plugin, in both the adapter and the fake.

### The fakes now remove the children
- **`FakeNotifications`:** cancelling a summary that is in the shade removes the shown children of its group. A new `summaryCancels` list records every cancel of a summary. `fireOne(key)` rings one child alone, to play a summary alarm that comes late.
- **`_AndroidSide` in `notifications_test.dart`:** cancelling a summary record that is in the shade removes every shade entry with the same `groupKey`. Its `summaryCancels` are read from the `cancel` calls made to the plugin.

### The tests failed on the K14 code before the correction
I ran them with the fakes already removing children and `planSummary` still as K14 left it:
- 10 failures: the 5 scenarios below, each on the fake and on the simulated Android.
- The messages were `Expected: [21] Actual: []` for the two timer tests, `Expected: [1] Actual: []` for the two reminder tests, and `Expected: [1, 2] Actual: []` for the late summary.
- The failing scenarios:
  - timers: a second timer stopped;
  - timers: "Run again";
  - reminders: the pending one cancelled;
  - reminders: the earliest pending one cancelled;
  - a late summary at start.

### Tests added
All are in the contract of `notifications_test.dart`, run on both the fake and the simulated Android. The group title names FIELD-42 (line 92) and CHK-46 (line 179).

| Situation | What the test holds |
|---|---|
| Timers: a first timer's end in the shade, a second timer stopped | The first is still in the shade, the summary is shown, `summaryCancels` is empty, the pending summary is left |
| Timers: "Run again" (cancel, then `scheduleExact` of the same key, as `scheduleEnd` does) | The same, and the summary is pending at the new end |
| Reminders: one in the shade, the pending one cancelled | The one in the shade stays, the summary stays, the pending summary is left |
| Reminders: one in the shade, the earliest pending cancelled, a later one still pending | The summary is pending at the later moment, the shown one is untouched |
| A start with a shown child, its summary shown, no child pending | Nothing is cancelled |
| A start with a summary alone in the shade | It is removed (`summaryCancels == [summary]`) |
| A late summary alarm while children are shown | The start leaves it; `fire()` puts the summary back in the shade and both children stay |
| `cancel()` of a summary-range key | Nothing changes |

`notification_groups_test.dart` gains two tests:
- the "left" and "moved" plans;
- a sweep over 3 × 2 × 4 × 4 states: no plan cancels while a child is in the shade, and a cancel with no child shown happens only for the two allowed cases.

### Existing test lines changed, each with its reason
In every case the line asserted the K14 behaviour that D104 (a) forbids.
- **`notification_groups_test.dart`**, test "children pending: the summary at the earliest moment…":
  - Was: `SummaryPlan(cancel: true, schedule: at(10))`.
  - Now: `SummaryPlan(schedule: at(10))`.
  - Reason: D104 (a)(2), a summary is moved by a schedule under its key, not by a cancel.
- **`notification_groups_test.dart`**, the test "a child shown and the summary pending wrong: removed, shown and scheduled again":
  - Its name now reads "…moved by a schedule under its key, never cancelled (decision D104 (a))".
  - Its expectation went from `SummaryPlan(cancel: true, show: true, schedule: at(10))` to `SummaryPlan(schedule: at(10))`.
  - Reason: D104 (a)(1).
- **`notifications_test.dart`**, test "a child shown and one pending… the cancel of the pending one keeps it in the shade":
  - Was: `expect(phone.pendingMoments, isEmpty)`.
  - Now: `expect(phone.pendingMoments, {summary: at})`, with the line `final at = phone.pendingMoments[2];` added before the cancel.
  - Reason: D104 (a)(3), the summary is left to ring.
- **`notifications_test.dart`**, header comment: one sentence added saying the simulated side removes the children. No assertion was loosened.

### Faults
Each was planted in a scratch copy and run against the two notification test files.

| Fault | Tests failed | What it printed |
|---|---|---|
| The cancel of the summary key put back in the move (child shown, pending summary not right) | 14 | `Expected: [21] Actual: []`, `Expected: [1] Actual: []`, `Expected: [1, 2] Actual: [2]`; the planSummary tests printed `Expected: SummaryPlan(cancel: false, …) Actual: SummaryPlan(cancel: true, show: true, …)`; the sweep printed `Expected: false Actual: <true>` |
| A shown summary cancelled while a child is shown | 12 | `Expected: [21] Actual: []`, `Expected: [1, 2] Actual: []`, `Expected: {2106495320: …} Actual: {}`, `Expected: SummaryPlan(cancel: false, show: false, schedule: null) Actual: SummaryPlan(cancel: true, show: true, schedule: null)` |
| Both fakes no longer remove the children, with the first fault planted | 13 | The tests still cannot pass for the wrong reason: each also checks `summaryCancels`, which printed `Expected: empty Actual: [2106495320]` and `Actual: [2106515377, 2106515377]`; the planSummary tests fail as before |
| Both fakes no longer remove the children, on the corrected code | 0 | `+159: All tests passed!`, as expected |
| The guard of `cancel()` taken out | 1 (plugin side) | `Expected: [1] Actual: []`. The fake has no summary to lose in that test, so it passes. |

### Every place of the layer that can still call the plugin's cancel
1. **`PluginNotifications.show`:** `_plugin.cancel(id: content.key.value)`. Always a child key, because `_mustBeAChild` refuses summary keys first.
2. **`PluginNotifications.cancel`:** `_plugin.cancel(id: key.value)`. Only for a key below 2,100,000,000; a summary key returns before any call.
3. **`PluginNotifications._apply`:** `if (plan.cancel) _plugin.cancel(id: summaryKey)`. Only when `planSummary` asks for it, which needs both:
   - no child of the group counted in the shade (what `getActiveNotifications` lists with our group key, plus the change the call itself makes);
   - and either the summary is in the shade, or a pending summary that no future child needs (and that is not the late one, kept with a child of the same moment).
4. **`PluginNotifications.cancelAll`:** `_plugin.cancelAll()`, unchanged; it removes everything.

## (b) Done: commit f0436ce. The pass DOES schedule again

What I found in the code:
- **`lib/reminders/cell_reminder_plan.dart:447-449`:** a remembered row still to come, alone for its level and on the same day, becomes `ScheduleAgain(row.id, facts)`. Its doc (lines 157-164) quotes D40 (l): "Everything is scheduled again at each start".
- **`lib/reminders/cell_reminders.dart:391-392`:** `ScheduleAgain` calls `_notifications.schedule` under the row's key.
- The other cases (another day, several rows) cancel the old key, which is a child key, and schedule a new one. Both go through `schedule`, so both write the new form.
- **When the pass runs:** `CellRemindersRunner` (`lib/ui/common/cell_reminders_runner.dart`, lines 11-21) runs it once the settings are loaded, again when the language changes, and again on a return to the foreground. `StartedCellReminders._pass` calls `scheduler.run()` (`lib/startup/cell_reminders_wiring.dart:264`).
- **The test:** `test/reminders/cell_reminders_old_package_test.dart` (names CHK-46 with the line 179 quote).
  - It runs a real database, the real scheduler, and `PluginNotifications` over a small simulated plugin side modelled on the cited Java lines.
  - Setup: an old-form entry under the row's key (plain payload, no `groupKey`).
  - One pass, then the test holds:
    - `scheduled: 1`;
    - the entry is replaced by the new form (marked payload, channel `cell-age`, `groupKey` `ccr-group:cell-age`, the same moment);
    - the summary 2147483646 is pending at the same instant;
    - no summary key was cancelled.

## (c) Done: commits 2b1be61 and 5da7135
- **`docs/step-7/cell-reminders.md`, section 8:**
  - when a summary is cancelled, moved, left, and the guard;
  - the line on the two alarms of each alert and their quotas, as the review quotes them (S3);
  - the old reminders taking their group at the first pass;
  - the new points that are not sourced.
- **The header of `integration_test/timer_background_test.dart`:** a new block, "THE CASCADE OF A CANCELLED SUMMARY", for the device to read:
  - a first timer's notification left in the shade, a second timer stopped, then "Run again": the first is still in its group;
  - the same within two seconds of the first end: its ALARM vibration and its sound are not cut;
  - the summary that was left pending rings later: no second alert, never two alarms for 2147483647;
  - one cell changed while three reminders are shown: the others stay;
  - a reminder of the old package, once it rings, is in `g:ccr-group:cell-age`.

## NOT SOURCED (the device must check)
- **Moving a summary:** that Android's AlarmManager removes the first alarm when a second is set with the same `PendingIntent`, so a moved summary rings once, at its new moment. The plugin side is sourced (same request code, `FLAG_UPDATE_CURRENT`); AlarmManager is not, in the files read. Device: `adb shell dumpsys alarm` shows at most one alarm for 2147483647.
- **A summary posted again by its own alarm:** that this update leaves the children in the shade, while children are there. Device: the "left to ring" case in the header.
- **Timing of `getActiveNotifications`:** whether it lists a post at once.
  - A child posted by an alarm an instant before a call of the application is counted only if Android already lists it.
  - If it were not listed, that call could see no child and cancel the summary, which would remove the child.
  - Device: the "within two seconds" case.
- **Still open from K14:** the order and spacing of two alarms of one moment; what Android does with a summary when its last child is touched or swiped; which build his Pixel runs.

## FOR THE DEVICE TESTER
Follow the header of `integration_test/timer_background_test.dart`: states A and B, then the new block "THE CASCADE OF A CANCELLED SUMMARY". For each, copy the dumps of `dumpsys notification --noredact`, `dumpsys vibrator_manager` and `dumpsys alarm`, and the build fingerprint.

## Decisions taken
- With no child in the shade, a pending summary at the wrong moment is also moved by a schedule rather than cancelled. Cancelling would be safe there, but a schedule is one call fewer.
- `cancel()` of a summary-range key does nothing (it does not throw), in the adapter and in the fake. The interface says "Nothing happens if there is none", and no caller holds such a key.
- Fake test doors: `summaryCancels` and `fireOne`.
- The (b) test lives in `test/reminders` with its own small simulated plugin side. `_AndroidSide` is private to `notifications_test.dart`, and I did not move it.

## What I did not do
- No device and no Android build.
- No change to the groups, the keys, the details of a child or a summary, the manifest, the permissions or the texts.
- Nothing outside my files.
- S2 of the review (in the background, only the earliest child has its summary pending) is not touched.

## Questions for Arnaud
None.
