# Review of round K14 with its correction K14b (commit 5da7135)

**Verdict: merge.** M1 is closed. While the layer counts a child of a group in the shade, it never cancels that group's summary key, and I found no path that does. A pending summary is now moved by scheduling it again under the same key. That replacement is confirmed in the plugin source, and now also in AlarmManagerService. The fakes now model the cascade: putting the cancel back in the move fails 18 tests. The pass at start schedules the old reminders again, and a test proves it.

One narrow race is left (Should be corrected, S-A). The same race exists in K14; before K14 there were no summaries, so there was none.
- **The race:** when an app operation reads the shade in the milliseconds between the summary's alarm and its child's alarm of one moment, it can cancel the summary. That cancel also takes the child that is just being posted.
- **Why it does not block the merge:** no code path starts such an operation at the end of a timer. A timer record write does not start a reminders pass (`concernsCellReminders` covers units, cells, levels and catalogue only).

## 1. What I reviewed
- **Commit:** 5da7135 (branch worktree-wf_f362a5c8-b3a-1).
  - K14b is 81b12d7..5da7135: 8181dea, f0436ce, 2b1be61, 46496e6, 5da7135.
  - I also read the whole round, a315f81..5da7135, around it.
- **Checkout:** my worktree `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_6bd43bf0-091-2`, detached at 5da7135.
  - `git rev-parse --show-toplevel` gave that path.
  - `git rev-parse HEAD` gave `5da713584e40f9909b01057090d1a1056f069adc`.
- **Documents read:**
  - D104, read whole from `docs/step-7/decisions.md` at 4eb7168 on main. The review of K14 is also on main, not on this branch, and I read it whole the same way (`docs/step-7/reviews/m5/round-k14-review.md` at 4eb7168).
  - `docs/step-7/k14-research.md`, whole.
- **Android sources I fetched myself**, branch `android16-release` on android.googlesource.com, into my scratch folder (now deleted):
  - `AlarmManagerService.java`
  - `Alarm.java`
  - `NotificationManagerService.java`

## 2. Checks
- **`tools/check.sh` in my checkout, run once:** exit 0.
  - Last lines: `06:40 +7854 ~1: All tests passed!`, then the Linux integration tests `02:51 +10: All tests passed!`, `PASS`, `EXIT 0`.
- **`git status --short`:** empty before, and empty after.
- **`python3 -I tools/gate.py M6`:** `M6: 11 requirements, 1 not proven`.
  - The one is `FIELD-43: NOT PROVEN`, which was already unproven before K14 (review of K14, S4).
  - FIELD-42 is named by `notification_groups_test.dart`, `notifications_test.dart` and `timed_step_part_test.dart`.
- **One scratch copy** for probes and planted faults. I deleted it at the end, with the whole scratch folder.
- **Not run (they need a device):** the header procedure of `integration_test/timer_background_test.dart`, and everything under "FOR THE DEVICE TESTER".

## 3. My lens, point by point

### (1) M1 is closed
These are all the calls of the plugin's `cancel` and `cancelAll` in `lib/platform/notifications`:
- **`PluginNotifications.show`, `_plugin.cancel(id: content.key.value)`.** `_mustBeAChild` refuses a summary key before it, so it is always a child key.
- **`PluginNotifications.cancel`, `_plugin.cancel(id: key.value)`.** The new guard `if (NotificationGroup.isSummaryKey(key)) return;` comes before it, so a summary key never reaches the plugin.
- **`PluginNotifications._apply`, `if (plan.cancel) await _plugin.cancel(id: key)`.** It runs only when `planSummary` asks for a cancel.
  - The branch `if (wantShown)` returns a plan with `cancel` false. `wantShown` is `shownChildren > 0`, and that count includes the call's own change (`_Change.shown` adds a child).
  - So a cancel runs only with no child counted in the shade, and only when either the summary is shown, or the pending summary is not the right one and no child needs a summary pending.
- **`PluginNotifications.cancelAll`, `_plugin.cancelAll()`.** Unchanged. The only caller of `Notifications.cancelAll` is outside the timer and reminder paths: the closing of a run uses `TimerAlerts.cancelAll`, which cancels key by key.

**The probes of the review of K14, run again** on the simulated Android. These are the platform calls of the operation, with reads left out:

| Probe | Calls now | Shade after |
|---|---|---|
| P1: reminder 1 shown, pending at +3 and +60 days, the +3 one cancelled | `cancel(2), zonedSchedule(summary)` | 1 and the summary shown, summary pending at +60. No cancel of the summary. |
| P2: timer 11 shown, 12 pending, 12 stopped | `cancel(12)` | 11 and the summary shown, summary left pending. When it rings: no call, and 11 and the summary are still shown. |
| P3: 23 shown, 21 and 22 pending, "Run again" on 21 | `cancel(21), zonedSchedule(summary), zonedSchedule(21)` | 23 and the summary shown. No cancel of the summary. |
| P6: a start with a late summary, children 1 and 2 shown | `initialize, getNotificationAppLaunchDetails` | 1, 2 and the summary shown; the summary pending is left. |

**The fakes model the cascade:**
- In `FakeNotifications._tidy`, a cancel of a shown summary runs `_shown.removeWhere(ofGroup)` and is recorded in `summaryCancels`.
- In `_AndroidSide` of `notifications_test.dart`, `cancel` of a record with `setAsGroupSummary` removes every shade entry with the same `groupKey`.
- Both cite NMS 9487-9493 and 11436-11466. I checked these lines in the `android16-release` source myself:
  - 9487-9493: `if (r.getNotification().isGroupSummary()) { cancelGroupChildrenLocked(...)`.
  - 11446-11451: `cancelGroupChildrenByListLocked` on `mNotificationList` and on `mEnqueuedNotifications`.

### (2) Every path, by my own probes on both fakes
The fake and the simulated Android gave the same results in every case.

| Probe | Result |
|---|---|
| Q1: a timer ends in front (`show`) while another is pending | `cancel(32)` (the child's own key), `show(summary)`, `show(32)`; summary pending for 31. |
| Q2: two timers end one after the other, with no app operation between | After the first: 41 and the summary shown, and no summary pending for 42 (S2 of K14, unchanged). After the second: 41, 42 and the summary shown. |
| Q2: a third timer started | `zonedSchedule(summary), zonedSchedule(43)`. No cancel. |
| Q2: the closing of the run (`TimerAlerts.cancelAll`, key by key) | `cancel(41)` (42 still shown, so the summary stays), then `cancel(42), cancel(summary), zonedSchedule(summary)` (no child left), then `cancel(43), cancel(summary)`. The shade loses the timers' notifications, as it did before K14 (the closing cancels every timer key). The cell-reminder group is untouched. |
| Q3: `Notifications.cancelAll` | Removes everything, summaries included. Unchanged, and no caller in the timer or reminder paths. |
| Q5: a cell changed, with three reminders shown and two pending | Calls: `cancel(1), cancel(4), zonedSchedule(summary)` (moved to the later child), `zonedSchedule(summary)` (moved to the new earlier one), `zonedSchedule(6)`. Reminders 2 and 3 and the summary stay. No cancel of the summary. |
| Q4: a reminder rings 3 months later after its summary was moved, its shown sibling swiped, then a start | The start cancels the lone shown summary (no child shown, so no cascade) and schedules it again at +90 days. At +90 days, child 3 and the summary are shown. |
| Q6: a start with a timer child shown and another pending | Nothing but `initialize`; the child stays. |
| P2b: the left summary rings after the shown child was swiped (no app operation between) | The summary is alone in the shade (muted: behaviour "children") until the next operation. The next start gives `cancel(summary)` with no child, so nothing is lost. |
| Q7: the same, then a new timer started | The start tidies first (`cancel(summary)`, no child), then schedules. At its end, child 73 and the summary are shown. |

**Can the summary that rings alone make a sound, stay long, or take a child?**
- **A sound:** not by the source while it is still a summary. Its behaviour is "children", which mutes it at NAH 669-672 (k14-research.md §2).
- **Stay long:** it can stay alone until the next operation of the application (P2b). Any operation, or the next process start, removes it. For a timer, starting the next timer always tidies first (Q7).
- **Take a child:** only when it is cancelled, and that happens only with no child counted.

### (3) A move by scheduling again: the source
Plugin, flutter_local_notifications 23.0.4 on this machine:
- **Lines 898-910:** `saveScheduledNotification` skips the stored entry with the same id (`if (scheduledNotification.id.equals(notificationDetails.id)) continue;`), then adds the new one.
- **Lines 748-754:** `getBroadcastPendingIntent(context, id, intent)` uses `PendingIntent.getBroadcast(context, id, intent, FLAG_UPDATE_CURRENT | FLAG_IMMUTABLE)`.
- **Line 676:** `zonedScheduleNotification` calls it with `notificationDetails.id`. The intent's component is always `ScheduledNotificationReceiver`.
- **Lines 1849-1862:** `zonedSchedule` cancels nothing.

**AlarmManager, android16-release, which I fetched:**
- `setImplLocked` (AMS 2257-2274) calls `removeLocked(operation, directReceiver, REMOVE_REASON_UNDEFINED)` (line 2271) before `setImplLocked(a)`.
- `Alarm.matches` (Alarm.java 171-175) is `operation.equals(pi)`.
- So an alarm set again with the same PendingIntent replaces the earlier one, **whatever the mode**:
  - the exact path (`setExactAndAllowWhileIdle`) and the inexact path (`setAndAllowWhileIdle`) both pass through `setupAlarm` (plugin 815-855) with the same PendingIntent;
  - a change of mode between the two schedules is therefore also a replacement.
- **Still unsourced:** that `getBroadcast` with the same request code and the same component returns an equal PendingIntent (equality of intents ignores extras) is Android documentation; I did not fetch it.

### (4) Letter (b)
- **The pass schedules again what is already pending:**
  - `cell_reminder_plan.dart` turns a row still to come, alone for its level and on the same day, into `ScheduleAgain(sameDay.single.id!, facts)` (about line 447). Its doc cites D40 (l): "Everything is scheduled again at each start".
  - `cell_reminders.dart` `_take`: `ScheduleAgain` calls `_notifications.schedule` under the row's key.
  - The pass runs at each start, on a change of language, and on a return to the foreground (`CellRemindersRunner`).
- **The test holds it:** `test/reminders/cell_reminders_old_package_test.dart`.
  - It takes an old-form entry (plain payload, no `groupKey`) and runs one pass over `PluginNotifications`.
  - It checks: `scheduled: 1`; the same key in `rememberedIds`; a marked payload; `groupKey` `ccr-group:cell-age`; the same date and time; summary 2147483646 pending at the same instant; no summary-key cancel.
  - My fault F6 (`ScheduleAgain` no longer calls `schedule`) fails it: `Expected: Set:[1, 2147483646] Actual: Set:[1]`.
- **Old-form reminders already in the shade** stay without a group. Timers are not touched: a timer has an app group and takes the else-branch (GH 251-260, k14-research.md §1 and §3).

### (5) The child is unchanged; the summary cannot sound
- K14b leaves `detailsOf`, `summaryDetailsOf` and `_details` unchanged. In `plugin_notifications.dart` the diff touches only the class doc and the guard.
- The pin test and its file are unchanged.
- The summary keeps the behaviour "children" and a group key.

### (6) Nothing else changed
- **Every hunk belongs to a letter:**
  - (a): fake, `notification_groups.dart`, `plugin_notifications.dart`, and the two notification test files;
  - (b): the new test under `test/reminders`;
  - (c): `cell-reminders.md` §8 and the header of `timer_background_test.dart`.
- No manifest, permission, text or detail changed.
- **Existing test lines that changed, each because D104 (a) forbids what it asserted:**
  - `notification_groups_test.dart`: `SummaryPlan(cancel: true, schedule: at(10))` became `SummaryPlan(schedule: at(10))`.
  - `notification_groups_test.dart`: `SummaryPlan(cancel: true, show: true, schedule: at(10))` became `SummaryPlan(schedule: at(10))`, with the test renamed.
  - `notifications_test.dart`: `expect(phone.pendingMoments, isEmpty)` became `{summary: at}`.
  - None of them is weakened: each asserts an exact value.
- **The S3 quota lines are correct** in AMS android16-release:
  - 752-753: `DEFAULT_ALLOW_WHILE_IDLE_COMPAT_QUOTA = 7` and `DEFAULT_ALLOW_WHILE_IDLE_QUOTA = 72`;
  - 2364-2371: which quota applies;
  - 2783 and 2820-2823: `lowerQuota` and `FLAG_ALLOW_WHILE_IDLE_COMPAT`.

### (7) My own faults
Each was planted in the scratch copy, then I ran the two notification test files and the (b) test.

| Fault | Result |
|---|---|
| F1: the cancel put back in the move (`cancel: !pendingRight, show: …` when a child is shown) | 18 fail. Both contract groups of D104 fail on both fakes, and so do the planSummary tests and the sweep. Output: `Expected: [21] Actual: []`, `Expected: [1] Actual: []`, `Expected: [1, 2] Actual: [2]`. |
| F2: a lone shown summary is never cancelled | 12 fail. Output: `Expected: empty Actual: [2106495320]`; "a start with a summary alone in the shade … removes it" fails. |
| F3: no move while a child is shown (`schedule: null`) | 15 fail. Output: `Expected: DateTime:<…> Actual: <null>`. |
| F4: both fakes without the cascade, with F1 planted | 18 fail. They fail on `summaryCancels` (`Expected: empty Actual: [2106515377, 2106515377]`), so they cannot pass for the wrong reason. |
| F5: the guard of `cancel()` removed, in the adapter and in the fake | 1 fails (plugin side, `Expected: [1] Actual: []`). The fake's version passes: its summaries live outside `_pending` and `_shown`. Minor. |
| F6: `ScheduleAgain` does not reach the layer | 1 fails (the (b) test, quoted above). |

## Must be corrected before the merge
None.

## Should be corrected (later)
- **S-A. The race between two alarms of one moment and an app operation. This is the one residual way the application can take a timer end out of the shade.**
  - `planSummary` cancels a shown summary when no child is counted.
  - Android cancels the children that are posted *and the ones still enqueued*: NMS 11446-11451 runs `cancelGroupChildrenByListLocked` on `mEnqueuedNotifications`.
  - The plugin's receiver runs `notify` on the main thread of the app (ScheduledNotificationReceiver.onReceive, which calls `showNotification`).
  - So the race needs all of these:
    - an operation of the layer (a button on a timer, a resume pass) is between its `getActiveNotifications` and its `cancel(summary)`;
    - the summary's alarm has already posted the summary;
    - the child's alarm posts the child in that window.
  - Then the child is removed, and its sound is cut (`clearEffectsLocked`, NMS 10924 per the review).
  - It is narrow (milliseconds), and no code starts an operation at a timer end. It is the same in K14, and the implementer reports it as not sourced.
  - **Correction (engineering):** in `planSummary`, with no child shown, do not cancel a shown summary while a pending child of the group has a moment that is not after `now`. That child is due, or its alarm is ringing. Leave the summary; the next tidy removes it.
- **S-B. The fake's `cancel()` guard is not proven by any fake test** (F5). Add to the fake a test that fails without the guard, or make the fake's cancel of a summary key cascade, as the simulated Android does.
- **S-C. The brief's test "a pending summary left alone rings while a child is shown" exists only as my probe.** The contract tests fire the late "right" summary, not a "left" one. Add P2 as a test: stop, then `fire()`, then the child and the summary are still shown and there are no `summaryCancels`.
- **S-D. `cell-reminders.md` §8 says** "Whether Android, at a second alarm set with the same PendingIntent, removes the first … not in the files read here". It can now cite AMS android16-release 2271 and Alarm.java 171-175. The device still confirms.
- **S-E. S2 of K14 is still open**, as D104 left it: in the background, only the earliest child has its summary pending (Q2).

## FOR THE DEVICE TESTER
For every item, capture the build fingerprint, `aflags` (`notification_force_grouping`, `notification_silent_flag`, `check_autogroup_before_post`, `polite_notifications`, `polite_notifications_attn_update`), `dumpsys notification --noredact`, `dumpsys vibrator_manager` and `dumpsys alarm`.

1. **The cascade (M1, now corrected).**
   - **Timers:**
     - State: the end of timer A is in the shade, untouched, and timer B of another step is running.
     - Action: Stop on B; separately, "Run again" on B.
     - Read: A's record (2000100000 + slot) is still in the shade, in `g:ccr-group:timer-end`, with summary 2147483647.
   - **Variant:** the same action within 2 s of A's end. A's ALARM vibration and its sound end with their pattern, not at the moment of the stop.
   - **Reminders:**
     - State: three cell reminders are in the shade and later ones are pending.
     - Action: change one cell.
     - Read: the reminders of the other two cells stay in the shade.
2. **The left summary.**
   - **With A still in the shade:**
     - State: after "Stop on B", A is still in the shade.
     - Action: wait past B's old end, when the left summary rings.
     - Read: nothing sounds or vibrates a second time, and A stays.
   - **With A swiped away first:**
     - State: after "Stop on B", A was swiped away.
     - Action: wait past B's old end.
     - Read: the summary is alone. 3 s later, did it move into `g:Aggregate_` and lose its summary flag (NMS `convertSummaryToNotificationLocked`, 7699-7709)? Then start the next timer: the lone summary is gone before that timer ends, and that end alerts (SILENT absent, the sound and vibration keys name the timer).
3. **The moved summary.** After "Run again", `dumpsys alarm` lists one alarm for 2147483647, at the new end. When it rings, there is one post.
4. **The old package (letter b).** Install over the package before, while a reminder of that package is pending. After the first start, `dumpsys alarm` and the plugin store show the reminder with the new details. When it rings, it is in `g:ccr-group:cell-age`.
5. **States A and B of the header procedure** (kept from the review of K14):
   - SILENT absent;
   - `groupKey …|g:ccr-group:timer-end`;
   - `mSoundNotificationKey` and `mVibrateNotificationKey` name the timer;
   - an ALARM vibration entry;
   - the same 5 s later;
   - after a swipe and a new start, no lone summary.
6. **Two timers pending, app swiped from recents (not force-stopped)** (S2). For the second child: its flags at its post and 5 s later, its group, the sound and vibration keys, and whether its summary was present (`posttimeElapsedMs`).
7. **The order and spacing of the two alarms of one moment**, exact and inexact: `posttimeElapsedMs` of the summary and of the child. This also sizes the S-A window.
8. **What Android does with a summary** when its last child is touched or swiped away.

## Requirements without a test; gaps of the requirements trace
- **FIELD-42** (REQUIREMENTS.md line 92: "End of a timer: the application shows it, vibrates and plays a sound… The phone also alerts when the application is in the background or the phone is locked.").
  - Unit tests now prove that the layer never takes a shown timer end out of the shade through a summary cancel.
  - The alert itself needs the device.
- **CHK-46** (line 179: "The notification is sent once per cell and per limit, when the month before the limit starts.") is named by the new tests.
- **FIELD-43:** not proven, as before K14.
- **Not read for this round:** §4 of `docs/step-5/research/requirements-trace.md`.

## What I did not review
- No device and no Android build.
- The planner rules of `cell_reminder_plan.dart`, beyond how `ScheduleAgain` reaches the layer.
- Whether Android's `getActiveNotifications` lists a post at once (S-A; device item 7).
- §4 of the requirements trace.

## Questions for Arnaud
None. S-A to S-E are engineering points, each with its correction.
