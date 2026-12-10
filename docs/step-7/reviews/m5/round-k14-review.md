# Review of round K14 (commit 81b12d7)

**Verdict: do not merge yet.** When the adapter needs to move or drop a pending summary, it cancels the summary's key, even while children of that group are in the shade. Android 16's own source says that cancelling a group summary also cancels every child of its group. If one of those children is still sounding, its sound and vibration stop. So a timer alert or an unread cell reminder can disappear from the shade, and the alert of a timer can be cut short. No test can see this, because neither the fake nor the simulated Android cancels the children. The fix is small (see M1).

## 1. What I reviewed
- **Branch:** worktree-wf_f362a5c8-b3a-1, commit `81b12d796ab483a5a4b2839c3bf200d2949557e4` (c0a84aa, 7a78cfc, 81b12d7), cut from `a315f81`.
- **Checkout:** my worktree `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_f362a5c8-b3a-2`, detached at 81b12d7 as the brief asked. `git rev-parse --show-toplevel` gave that path; `git rev-parse HEAD` gave 81b12d7.
- **Read:** the whole diff (9 files), decisions D102 and D103, all of `docs/step-7/k14-research.md`, the implementer's report, and the code around the diff:
  - `timer_alerts_wiring.dart`, `cell_reminders.dart`, `timed_step_part.dart`, `closing_texts.dart`;
  - the Java side of flutter_local_notifications 23.0.4: cancel, cancelAll, pending, active, the alarm receiver, rescheduling, the cache.

## 2. Checks
- **`tools/check.sh` in my checkout:** EXIT 0.
  - Last lines: `06:40 +7835 ~1: All tests passed!`, then the Linux integration tests `02:51 +10: All tests passed!`, `PASS`, `EXIT 0`.
  - `git status --short` was empty before and after.
- **`python3 -I tools/gate.py M6`:** "11 requirements, 1 not proven". The one is FIELD-43, which no test named before this round either (it is absent at a315f81). FIELD-42 is now named in `notification_groups_test.dart` and `notifications_test.dart`.
- **One copy of the project** in my scratch folder, for probes and planted faults. Deleted at the end, with the whole scratch folder.
  - In that copy, `notification_icon_test` and 6 tests of `test/reminders` and `test/startup` fail at baseline, because the copy has no `android/` directory and lacks some files those tests read. I ignored those in the fault runs.
- **Android sources I read myself.** k14-research.md does not cover the cancel path or the alarm quotas. I fetched these from googlesource, branch `android16-release`, into my scratch folder (now deleted):
  - `NotificationManagerService.java` (NMS),
  - `NotificationAttentionHelper.java` (NAH),
  - `GroupHelper.java` (GH),
  - `AlarmManagerService.java` (AMS).
  - URL form: `https://android.googlesource.com/platform/frameworks/base/+/refs/heads/android16-release/<path>?format=TEXT`.
- **Not run (needs a device):** the procedure in the header of `integration_test/timer_background_test.dart`, and everything under "For the device tester".

## 3. My lens, point by point

### (1) Each letter
- **(a) Done.** There are exactly two channels: the only `NotificationChannel(` calls outside the platform layer are `timer_alerts_wiring.dart:197` and `cell_reminder_facts.dart:195`.
  - Child: `groupKey` is `ccr-group:<channel id>`, never empty; `setAsGroupSummary` false; behaviour "all".
  - Summary: the same details, plus summary true and behaviour "children"; the title is the channel name and there is no body, so no new text.
  - Summary keys: 2147483647 (timers) and 2147483646 (cell reminders). The range from 2,100,000,000 up is reserved for summaries. Timer keys go up to 2,000,199,999 (`slotMaximum` 99999) and row keys up to 1,999,999,999, so they never meet.
- **(b) Built, but with the defect in M1.** Two departures from the brief are declared and justified by the plugin source:
  - The plugin keeps one schedule per id (`saveScheduledNotification`, lines 898-910), so one summary key cannot be pending at every child's moment. The summary is pending at the earliest child's moment instead.
  - The group of a pending child is carried in the payload, because the plugin gives back only id, title, body and payload (lines 1775-1789).
- **(c) Done. Each fault the brief names fails a test** (planted in my copy):

| Fault | What fails |
|---|---|
| Child with no group key | Contract tests "show() posts the summary…", "schedule()…", "scheduleExact()…", "the cancel of the last child…" (`Expected: [2106495320] Actual: []`) |
| Child with behaviour "summary" | Pin test: `Expected: GroupAlertBehavior.all Actual: GroupAlertBehavior.summary` |
| Summary with behaviour "all" | `Expected: GroupAlertBehavior.children Actual: GroupAlertBehavior.all`; plugin test `Expected: <2> Actual: <0>` |
| `pending()` lists the summary (plugin) | `Expected: [2, 5, 9] Actual: [2, 5, 9, 2106495320]` |
| `pending()` lists the summary (fake) | `Expected: [2, 5, 9] Actual: [2106495320, 2, 5, 9]` |
| Summary left after the cancel of its last child (plugin) | `Expected: empty Actual: {2106495320: TZDateTime:2027-01-09 08:00:00.000Z}` |
| Summary left after the cancel of its last child (fake) | `Expected: empty Actual: {2106495320: DateTime:2027-01-09 17:00:00.000Z}` |

  - Fields pinned before the change: confirmed. c0a84aa adds only the door `detailsOf` and the pin test; in 7a78cfc only `groupKey` changes in that test.
- **(d) Done.** The header procedure has states A and B, the signs to read, the reading 5 s later, the swipe and the restart. Row M6 of `docs/step-7/gates.md` gained one sentence. It lacks the case that exposes M1: see "For the device tester", item 2.

### (2) The child is the notification of before, plus its group
- The pin test compares every field of `AndroidNotificationDetails` for both channels. Only `groupKey` changed; `setAsGroupSummary` false and behaviour `all` are the plugin's defaults.
- `show`, `schedule` and `scheduleExact` all pass `detailsOf(content.channel)`: the same details on every path.
- The payload handed to the plugin did change: a marker plus JSON instead of the plain "opens" string. It is decoded for `pending()`, `touches` and the launch details. A payload written before this round is read as before.
- The summary cannot sound. Its behaviour is "children", and a group key is always set, so the plugin applies that behaviour (FlutterLocalNotificationsPlugin.java lines 1015-1030).
- I confirmed in NAH (android16-release) the order of the mute checks:
  - group alert (lines 668-672);
  - then FLAG_SILENT (675-679);
  - then the rate limit (683-687);
  - then the cooldown strategy (703-713).
- So a muted summary neither uses the one-alert-per-second window nor feeds the cooldown.
- A child with an app group takes the asynchronous path: GH 251-260; NMS 9846-9871, before `buzzBeepBlinkLocked` at about line 9884.

### (3) Every path
I probed the simulated Android in my copy and recorded the platform calls each operation makes. "Summary" means the summary key, 2106495320 for the test channel.

| Probe | Situation | Calls recorded |
|---|---|---|
| P1 (cell reminders) | One reminder shown; reminders pending at +3 and +60 days; the +3 one cancelled | `cancel(2) pendingNotificationRequests getActiveNotifications cancel(summary) show(summary) zonedSchedule(summary)`. **The summary is cancelled while child 1 is in the shade.** |
| P2 (timer stopped) | Timer A's notification in the shade; timer B pending; B stopped | `cancel(12) … cancel(summary) show(summary)`. **The summary is cancelled while A is in the shade.** |
| P3 ("Run again" with another timer's notification in the shade) | C shown, A and B pending, A cancelled and rescheduled | `cancel(22) … cancel(summary) show(summary) zonedSchedule(summary) … zonedSchedule(22)` |
| P6 (start) | Earlier child and summary shown; a child rang while its summary alarm is late | `initialize … cancel(summary) show(summary)` while both children are in the shade |
| P4 (fake) | Two timers pending; the first fires | Afterwards no summary is pending for the second, and none is until the next operation of the app. In the background (no app operation) the second child rings with no summary pending (see S2). |
| P5 (fake) | "Run again" on the same key | Correct: one pending summary at the new moment. |

The other paths:
- A timer ended in front (`showNow`, only when no exact alert was set): the summary, then the child.
- In the background: the plugin's receiver posts both from their own alarms (`ScheduledNotificationReceiver.java`).
- After a reboot: `rescheduleNotifications` (lines 239-256) reschedules the summary like a child.
- At the closing of a run: `closing_texts.dart:41` calls `TimerAlerts.cancelAll`, which cancels the timer keys one by one, not `Notifications.cancelAll`. Each cancel tidies every group, the cell-age group included.
- `pending()` and `active()` never list a summary, so the reminder scheduler (`cell_reminders.dart:213`) and `TimerAlerts.cancelAll` read the same lists as before.

### (4) The keys
- No collision between summary keys and any key the application makes.
- The only test use of the maximum key is the assertion on the summary key itself (`notification_groups_test.dart:248`).
- A caller key in the summary range is refused with an `ArgumentError`.

### (5) Two notifications of one instant
- **Sourced:**
  - Summary first: it is muted at NAH 669-672, before the rate limit, so the child then alerts.
  - Child first: it alerts, and the summary is muted.
  - Neither order costs the child its alert.
- **Not sourced:** the order and spacing in which AlarmManager delivers two exact alarms of the same instant (exact alarms get `FLAG_STANDALONE`, AMS about line 2828), or two inexact ones.
  - If the child is alone for more than 3 s, it is moved into the automatic group and flagged SILENT after its alert.
  - Whether that later flag stops a sound still playing is not traced. The device must check it.

### (6) Nothing else changed
- Every hunk belongs to a letter: no manifest, no permission, no new text, nothing in `lib/` outside `lib/platform/notifications`.
- The existing tests that changed are the five lines the implementer lists, in `notifications_test.dart`:
  - the `shownKeys` doc and getter now cover children only;
  - the `getActiveNotifications` fixture now returns `groupKey`;
  - two payload asserts now decode the payload first.
  - None is weakened.
- The reminder, timer-alert and startup tests and the Linux integration tests are unchanged and pass.

### (7) My own faults
| Fault | Result |
|---|---|
| O1: `show` does not tidy the summary before the child | 6 plugin tests fail |
| O2: summary always scheduled inexact | "the summary of an exact alert is scheduled in the exact mode" fails |
| O3: both channels share one summary key | "the two channels of the application have two groups…" fails |
| O4: summary not flagged as a summary | The summary-details test and 5 plugin tests fail |
| O5: `start` does not tidy | "start() removes a summary that no child needs…" fails |
| O6: `active()` lists summaries | 4 tests fail |
| O7: the adapter cancels the summary key while children of its group are shown | **No test fails** (this is M1) |

## Must be corrected before the merge

### M1. Cancelling a summary key while children of its group are in the shade removes those children, and cuts the sound of one that is still alerting
- **Where:**
  - `plugin_notifications.dart:555`: `if (plan.cancel) await _plugin.cancel(id: key);`
  - `notification_groups.dart:262-264`: `cancel: true, show: wantShown, …` whenever a pending summary must move or go, even when shown children exist.
- **What the plugin does:** its cancel calls `NotificationManagerCompat.cancel(id)` (FlutterLocalNotificationsPlugin.java lines 2013-2025).
- **What Android 16 does (android16-release):**
  - `CancelNotificationRunnable.run`, NMS 9487-9493: `if (r.getNotification().isGroupSummary()) { cancelGroupChildrenLocked(…) }`.
  - An app's cancel uses `REASON_APP_CANCEL` (NMS 8323-8324). Only foreground-service and user-initiated-job children are spared (NMS 9466-9480).
  - `cancelGroupChildrenByListLocked` (NMS 11436-11466) removes every child of the group, posted or still enqueued.
  - `cancelNotificationLocked` ends with `mAttentionHelper.clearEffectsLocked(canceledKey)` (NMS 10924). That stops the sound and the vibration of the notification holding `mSoundNotificationKey` or `mVibrateNotificationKey` (NAH 905-947).
- **Then the adapter re-posts the summary.** It counted the children from before the cancel, so the summary is now alone and says nothing. By k14-research §1, Scenario 2, it moves into `Aggregate_` 3 s later.
- **Realistic cases:**
  - **(a) Cell reminders.** Three reminders are in the shade (the D102 (c) state) and others are pending months ahead. The diver changes one of the cells. The scheduler cancels that cell's rows; if one of them was the earliest pending, the summary is moved by cancel. The other cells' reminders leave the shade unread. The database has already recorded them as shown, so they are never posted again (probe P1).
  - **(b) Timers.** An earlier timer's notification is in the shade (D103 state A). The diver stops another running timer, or presses "Run again" on it: the earlier notification is removed (P2, P3). If that earlier timer ended a few seconds before, its sound and vibration are cut.
  - **(c) Start.** At start, a summary alarm late after its child (inexact reminders, not sourced for exact) makes the adapter remove every child in the shade (P6).
- **Recommended correction (engineering, decision D20):**
  1. Never call `cancel` on a summary key while the adapter counts a shown child of that group.
  2. To move a pending summary, call `zonedSchedule` again under the same key. The plugin replaces the stored entry by id (lines 898-910), and the alarm's PendingIntent uses the same request code with `FLAG_UPDATE_CURRENT` (lines 748-754).
  3. When a pending summary is no longer needed but the shown one must stay, leave the pending one alone. When it rings it re-posts the summary, still muted by "children", and the next tidy cleans a lone summary.
  4. Cancel a summary only when no child of its group is shown.
  5. Make `_AndroidSide` in `notifications_test.dart` and `FakeNotifications.cancel`/`_tidy` model the cascade: cancelling a summary removes the shown children of its group.
  6. Add tests:
     - a shown child plus the earliest pending child cancelled (cell reminders and timers) leaves the shown child in the shade and the summary shown;
     - `start` with a summary that rang late keeps the shown children.
- **Correct the docs too:** `docs/step-7/cell-reminders.md` §8, "cancel: the summary leaves the shade when no child … is in the shade", does not describe what the code does today (it cancels and re-posts a shown summary to move the pending one).

## Should be corrected (later)
- **S1. Reminders scheduled by the previous package stay ungrouped.**
  - They stay in the plugin's store with their old details (no group key), and `_groupsNow` skips them (`group == null`). They will be posted ungrouped until they fire, possibly months from now. When several fire on one day, they can be grouped automatically and flagged silent among themselves (D103 (a)).
  - By the source this does not affect a timer, which takes the app-group path (GH 251-260).
  - The layer cannot rebuild them, because the plugin does not return their moment. One pass of the scheduler that re-schedules rows whose pending payload lacks the marker would close this. It needs code outside `lib/platform/notifications`, so it needs the main session's decision.
- **S2. In the background, only the earliest child of a group has a summary pending (P4).**
  - With two timers pending and the app not running, the second child rings with no summary of its own pending; it relies on a summary still shown, if any.
  - By the source it still alerts at its post. If it is alone, it is moved and flagged SILENT 3 s later. Device item 4 checks this.
- **S3. Twice the alarms.** Each alert now uses two allow-while-idle alarms. AMS 752-756 and 2358-2381:
  - exact with `SCHEDULE_EXACT_ALARM`: quota 72 per hour;
  - inexact reminders take the "compat" quota of 7 per hour (AMS 2783-2786, 2820-2823).
  - A checklist (3 timers, 6 alarms) or 3 reminders plus 1 summary stays within these. Worth one line in cell-reminders.md §8.
- **S4. FIELD-43 is "NOT PROVEN" for M6.** It was already unproven at a315f81; this round did not cause it.

## For the device tester
1. **Build:** `adb shell getprop ro.build.fingerprint`, and `aflags` for `notification_force_grouping`, `notification_silent_flag`, `check_autogroup_before_post`.
2. **The cascade (M1).**
   - State: the end of timer A in the shade, untouched. Timer B of another step is running.
   - Action: press Stop on B; separately, "Run again" on B.
   - Signs to read in `dumpsys notification --noredact`:
     - whether A's record (key 2000100000 + slot) is still in the shade;
     - whether summary 2147483647 is alone, and whether it moved into `g:Aggregate_`.
   - Variant: stop B within 2 s of A's end. In `dumpsys vibrator_manager`, see whether A's ALARM vibration was cancelled early.
   - The same for reminders: three cell reminders in the shade and later reminders pending; change one cell. Do the other two reminders stay?
3. **The header procedure of `integration_test/timer_background_test.dart`**, states A and B (including B installed over the previous package):
   - SILENT absent;
   - `groupKey …|g:ccr-group:timer-end`;
   - `mSoundNotificationKey` and `mVibrateNotificationKey` name the timer;
   - an ALARM vibration entry;
   - unchanged 5 s later;
   - after the swipe and a new start, no lone summary.
4. **Two timers pending, app swiped from recents (not force-stopped).**
   - Both end.
   - For the second child, read: the flags at its post and 5 s later, its groupKey, and its sound and vibration keys.
   - Whether the summary was there when it posted (`posttimeElapsedMs` of each record).
5. **Order and spacing of the two alarms of one instant**, exact and inexact: `posttimeElapsedMs` of the summary and of the child.
6. **What Android does with a summary** when its last child is touched or swiped away.

## Requirements without a test; gaps of the requirements trace
- FIELD-42 (REQUIREMENTS.md line 92: "End of a timer: the application shows it, vibrates and plays a sound… The phone also alerts when the application is in the background or the phone is locked."):
  - unit tests prove what is handed to the plugin;
  - nothing proves that a shown alert survives another operation of the layer (M1);
  - the alert itself needs a device.
- FIELD-43: not proven (existed before).
- I did not read §4 of `docs/step-5/research/requirements-trace.md` for this round.

## What I did not review
- No device or Android build.
- Section 4 of `docs/step-5/research/requirements-trace.md`.
- The planner rules of `cell_reminder_plan.dart` beyond how they call the layer.
- The flutter_local_notifications Dart serialization beyond the fields listed in the pin test.

## Questions for Arnaud
None. M1 and S1 to S3 are engineering points, each with a recommended correction.
