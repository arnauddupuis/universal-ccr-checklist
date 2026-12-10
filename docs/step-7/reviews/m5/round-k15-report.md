## Round K15 (decision D107 (b)): a timer alert that is already pending for the same moment is left alone

Letter (b) is built and tested, and `tools/check.sh` exits 0 on the last commit. Letter (c) is not built: it is reported with a recommendation. The advisor tool was not called.

### Was any sentence of the brief false in the code?
No. Every sentence I relied on matched the code:
- The join's `settle` calls `alerts.scheduleEnd` for every running timer.
- The wiring's `scheduleEnd` cancels the key and then sets a new exact alarm.
- The platform layer keeps the moment of a pending notification in its payload.

One detail to add: on a return to the front, `timed_step_part.dart` sets nothing again. It only redraws (`_follow`, lines 204-216). The alert is set again by the join alone.

### tools/check.sh
- **Before any change (c4e78d8):** exit 0. The unit and widget suite ended `06:37 +7869 ~1: All tests passed!`, the integration tests on Linux ended `02:52 +10: All tests passed!`, then `PASS`.
- **On the last commit (6c70fbd):** exit 0, last lines:
```
02:03 +10: .../integration_test/timer_background_test.dart: (tearDownAll)
02:03 +10: All tests passed!
PASS
exit=0
```
  The unit and widget suite there ended `06:31 +7881 ~1: All tests passed!`, which is 12 new tests. The `~1` (one test skipped) was already there before my change.

### Worktree, branch, commits
- **Worktree:** /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_bb2254ae-060-1
- **Branch:** worktree-wf_bb2254ae-060-1, started from c4e78d8.
- **Commits:**
  - 6cd8525: the change and its tests
  - 8752cdb: the join test reads what the join asked
  - 6c70fbd: the document
- `git status --short`: empty.
- `GIT_OPTIONAL_LOCKS=0 git diff --stat c4e78d8 HEAD`:
```
 docs/step-7/cell-reminders.md              |   1 +
 lib/startup/timer_alerts_wiring.dart       |  84 +++++++-
 test/startup/timer_alerts_wiring_test.dart | 295 +++++++++++++++++++++++++++++
 test/ui/run/run_join_alert_left_test.dart  | 221 +++++++++++++++++++++
 4 files changed, 599 insertions(+), 2 deletions(-)
```
No existing test was changed. No seam was changed, `lib/ui/run/run_join.dart` included. No text, value or content sheet was changed.

### Letter (a): the path, and why the alert is set again
**The path** (line numbers are those of c4e78d8):
1. **The screen opens:** `lib/ui/run/run_screen.dart` `_modelChanged` (lines 300-303) calls `_settle`, which calls `_join.settle` (line 503).
2. **The application comes back to the front:** `didChangeAppLifecycleState`, case `resumed when _away` (lines 642-664), calls `_settleAgain` (lines 517-530). That waits for the queue of writes, reads the run again, then calls `_join.settle(view, _alertOf)`.
3. **The join:** `lib/ui/run/run_join.dart` `settle` (lines 80-106) calls `await alerts.scheduleEnd(alert)` (line 103) for every running timer.
4. **The wiring:** `lib/startup/timer_alerts_wiring.dart` `scheduleEnd` (lines 309-340) always calls `_notifications.cancel(key)` (line 319), then `scheduleExact` (line 326).
5. **On the phone:** `PluginNotifications.cancel` (`lib/platform/notifications/plugin_notifications.dart` lines 404-415) does `_plugin.cancel`, then `_tidy(_Change.cancelled)`.
   - The cancelled child no longer counts as pending, so no child is due. `planSummary` (`notification_groups.dart` lines 337-339) then asks to cancel the summary.
   - The plugin's `cancelNotification` cancels the alarm and the stored entry (FlutterLocalNotificationsPlugin.java 23.0.4, lines 2013-2025).
   - `scheduleExact` (lines 311-357) then schedules the summary again through `_tidy(_Change.pending)` and `_apply`, and then the child (`zonedSchedule`).
   - That is the two cancels and two new alarms in the tester's record (trip-release-package-13.md, "SAID FIRST": `Reason=alarm_cancelled`, then the post 5.02 s after the cancel, with `min_futurity=+5s0ms`).
   - Even without the cancel, a `zonedSchedule` under the same id gives a new alarm: `getBroadcastPendingIntent` uses the id as request code with `FLAG_UPDATE_CURRENT` (lines 748-754). `setImplLocked` removes the earlier alarm (AlarmManagerService.java line 2271, as the review of K14b quotes it in cell-reminders.md section 8). So scheduling again was not enough; nothing may reach the phone at all.

**Why it is set again there.** No document states the reason. docs/step-7/reviews/m5/map-m6.md line 122 only says "It also returns the alarms to schedule again for running timers". From the code, it protects:
- **A new process.** The part of a row schedules only at its own Start (`timed_step_part.dart` line 455), so after a kill only the join sets the alert again. After a force-stop the plugin keeps the entry but the alarm is gone (docs/step-7/cell-reminders.md, section 4, line 125: "a force-stop removed the alarm and kept the entry").
- **A permission that changed.** The reach is updated at each schedule.
- **A content that changed.** The language (title and channel), or the run that the alert opens.

**What keeps that protection:**
- The memory is per process, so a new process always sets the alert again.
- The skip also requires that the phone still permits both the notifications and the exact alarms, and that the plugin still lists the key with the same title, text and what it opens.
- The memory is forgotten at a cancel, a show, a cancel of all alerts, a schedule that set nothing, an error, a reading that finds either permission refused, and any request to the diver (`askNotifications`, `openExactAlarmSettings`).

### Letter (b): done (6cd8525, 8752cdb, 6c70fbd)
**Where it is decided, and why there.** In `StartedTimerAlerts.scheduleEnd` (wiring lines 358-400). It uses a map `_held` of key to (content, moment) of what this process scheduled.
- The interface `Notifications` and its callers are unchanged, and the cell reminders are not affected.
- The adapter could not tell a new process from an old one. The plugin's pending list alone does not prove the alarm is still there: notifications.dart lines 274-276, and the force-stop case above.

**What happens:**
- **Left alone** when all of these hold: the same `NotificationContent` (title, text, what it opens, channel), the same `exactMomentOf(endsAt)`, notifications permitted, exact alarms permitted, and `pending()` listing the key with the same title, text and what it opens. Then no cancel and no schedule, for the child and for its summary; the reach is set to `alertsWhenLocked` and the answer is `exact`.
- **Otherwise** the code of today runs unchanged: cancel, permission check, `scheduleExact`.

**Tests:**
- In test/startup/timer_alerts_wiring_test.dart, a new group "FIELD-44: an alert already pending for the same moment is left alone (decision D107 (b))", 10 tests. They count the calls on `RecordingNotifications` and the postings and summary cancels of `FakeNotifications`.
  - 30 s, 3 s and 0.5 s before the end, each after a `refresh`: no writes to the phone, the pending alert and its summary are equal to before, no summary cancel. At the end it fires once and the summary is in the shade.
  - Set again in each of these cases:
    - a new process over `phone.restarted()`;
    - nothing pending any more;
    - "Run again" (the summary moves to the new moment, nothing at the old one);
    - the exact alarms taken away and given back, read between;
    - the exact alarms taken away and not read (as today: notScheduled, nothing pending), then given back;
    - the settings opened from the application;
    - the language changed (new title, French channel name);
    - another text, or another run opened;
    - after a cancel, a show or a cancel of all alerts.
  - With the notifications refused: as today.
- In test/ui/run/run_join_alert_left_test.dart (new), the run screen with the real join, through the real `StartedTimerAlerts` over the fake phone, on R37 of the shipped list:
  - Opening sets the alert once. Then three cycles away and back at 30 s, 3 s and 0.5 s before the end: the join asks each time and is answered `exact`, no cancel or schedule reaches the phone, and the summary is untouched. The end fires once, and nothing is shown from the screen.
  - "Run again" read at the return to the front: cancel and `scheduleExact` at the new moment.
  - `alerts.stop()` is not awaited inside the widget zone, as the existing wiring test does: when awaited, the test hung.

**Faults planted** (each put back by editing; `git diff` was empty after):
1. **Always set again (today's code):** 2 tests fail. The wiring test printed `Expected: empty / Actual: ['cancel 2000100003', 'scheduleExact 2000100003', ×3]`. The join test printed the same with key 2000100031.
2. **Never set again when the key is pending, whatever its moment:** 7 tests fail. Among them:
   - the existing "a second call for the same slot replaces the first": `Expected: DateTime:<2030-05-10 08:03:01.000Z> Actual: DateTime:<2030-05-10 08:01:01.000Z>`;
   - "Run again": `Expected: ['cancel 2000100003', 'scheduleExact 2000100003'] Actual: []`;
   - exact alarms refused: `Expected: TimerAlertScheduled.notScheduled Actual: TimerAlertScheduled.exact`;
   - the language, the text, and the join's Run again.
3. **Content not compared** (moment, permissions and the key pending only): 2 tests fail, the language one and the text/run-opened one, each with `Expected: ['cancel 2000100003', 'scheduleExact 2000100003'] Actual: []`.
4. **(my own) No per-process memory**, comparing only the plugin's pending list: 6 tests fail, among them "a new process … sets it again" and "Run again".

### Letter (c): not built
**What the code does.** A run joined after its process was killed, a few seconds before the end, with nothing pending: the memory is empty, so the wiring cancels and calls `scheduleExact` as before. On that Android the alarm is then delayed to five seconds after it was set (`min_futurity=+5s0ms`, trip-release-package-13.md). The part's `_writeEnd` (timed_step_part.dart lines 316-336) asks `showNow` only when `_alertWasSet` is false, and with the reach `alertsWhenLocked` it is true. So the alert comes late by what is missing to five seconds, while the screen shows "Time reached" on time.

**Why I built nothing.** It is not small and not safe:
- A Dart timer in the wiring that calls `show` at the end can be lost if the application leaves the front before the end. Whether a background process keeps running Dart timers is not sourced.
- It also changes `timed_step_part.dart`, which is not my file.
- The five seconds are a setting read on one device, not a constant.

**Recommendation for a later round:** in the part, when the end is seen in front and the alert was scheduled less than Android's minimum ahead, call `showNow` at the end. `PluginNotifications.show` cancels the pending entry and its alarm before it posts (plugin_notifications.dart lines 383-399), so it would not double. The device tester should first read `min_futurity` on API 34, 35 and 36.

### NOT SOURCED
- Whether Android drops the pending exact alarms of a process that is not killed when the diver takes "Alarms & reminders" away and gives it back without the application reading in between. If a reading in between sees it refused, the memory is forgotten; if both happen between two readings, the alert is left alone.
- Whether a force-stop always ends the process. It is assumed from "after am force-stop and a new start" (trip-release-package-10.md line 191).
- When the end passes during the very call, the pending alert is left to ring and the answer is `exact`; today the answer would be notScheduled. The wiring has no clock, and the join ignores the answer.

### FOR THE DEVICE TESTER
1. Repeat V6a: bring the application to the front 0.6 to 1.0 s before an end, and also 3 s and 30 s before. `dumpsys alarm` "Removal history" should show no `alarm_cancelled` for the timer key 2000100xxx or the summary key 2147483647, `whenElapsed` should be unchanged, and the post should be on time.
2. Kill the process (`am kill` from the background, and `am force-stop`), then reopen the run a few seconds before the end. The alarm should be set again; note how late it posts (that is letter (c)).
3. With a timer running: settings, revoke "Alarms & reminders", allow it again, return. Does `dumpsys alarm` still hold the timer's alarm, did the pid change, and does the end alert?
4. "Run again" and a language change while a timer runs: the alarm should move, and the words should be the new ones.

### Decisions taken
- The decision is made in the wiring with a per-process memory, not in the adapter.
- The answer when an alert is left alone is `exact` with the reach `alertsWhenLocked`, which is what today's successful schedule returns.
- The memory is also forgotten at `askNotifications` and `openExactAlarmSettings`.
- A bullet was added to docs/step-7/cell-reminders.md, section 7. No doc comment of the seams was changed: "A second call for the same slot replaces the first" stays true in meaning.

### What I did not do
- Letter (c), as explained above.
- No change to `run_join.dart`, the parts, the groups, the manifest or any text.
- No device was started and no Android build was made.
- The scratch folder was deleted.
- No changes are needed in shared files.

### Questions for Arnaud
None.
