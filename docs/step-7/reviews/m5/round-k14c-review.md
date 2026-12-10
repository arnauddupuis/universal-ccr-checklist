# Review of round K14c (commit ffbd3da), on top of K14 and K14b

**Verdict: merge.** S-A is closed as D105 asks. While a pending child of its group is due (its moment within 30 s of now, on either side), the layer no longer cancels the key of a summary, whether that summary is shown or only pending. I ran each operation of the layer in turn while a summary had rung and its child was still pending, on both phones: none cancelled the summary, and the child then reached the shade with it. Every fault named by the brief fails a test. No line of an existing test changed. One narrow window is still open, for reasons the code cannot see (S-1 below). It is smaller than the window S-A described, it depends on Android behaviour that no source here settles, and it goes to the device.

## 1. What I reviewed
- **Commit:** `ffbd3da99c34275fcbf9f01269cf81e1baf5970f` (branch worktree-wf_f362a5c8-b3a-1).
  - K14c is `5da7135..ffbd3da`: `a4d4d00` holds letters (a), (b) and (c); `ffbd3da` holds letter (d).
- **Checkout:** my worktree `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_9a6fbf53-ae4-2`, detached at ffbd3da.
  - `git rev-parse --show-toplevel` gave that path.
  - `git rev-parse HEAD` gave ffbd3da99c34….
- **Documents read:**
  - D105, from `docs/step-7/decisions.md` on main.
  - The review of K14b, whole (`docs/step-7/reviews/m5/round-k14b-review.md` on main).
  - Section 8 of `docs/step-7/cell-reminders.md`.
  - The whole diff, and the code around it: `planSummary`, `PluginNotifications._groupsNow` and `_apply`, and the fake's `_tidy`.
- **Plugin source on this machine:** flutter_local_notifications 23.0.4.
  - `ScheduledNotificationReceiver.java` lines 51-55 and 61-62.
  - `FlutterLocalNotificationsPlugin.java` lines 255-273 (scheduleNextNotification) and 1795-1820 (getActiveNotifications).

## 2. Checks
- **`tools/check.sh`**, run once in my checkout: **exit 0**.
  - Last lines: `06:38 +7869 ~1: All tests passed!`, then the Linux integration tests `02:51 +10: All tests passed!`, `PASS`, `EXIT 0`.
- **`git status --short`:** empty before the check and empty after it.
- **`python3 -I tools/gate.py M6`:** `M6: 11 requirements, 1 not proven`. The one is FIELD-43, which has been unproven since before K14.
- **Scratch copy:** one copy, in my scratch folder, for the probes and the planted faults. I ran `flutter pub get --offline` in it and then the notification and reminder test folders. The whole folder is deleted.
- **Not run (they need a device):** the procedure in the header of `integration_test/timer_background_test.dart`, and everything under "FOR THE DEVICE TESTER".

## 3. My lens, point by point

### (1) S-A is closed
**Code.** In `planSummary` (`notification_groups.dart` lines 332-336), after the branch for a child in the shade:
```
if (state.pendingChildren.any((child) => isDue(child, now))) {
  return SummaryPlan(schedule: pendingRight ? null : wantPending);
}
```
- This returns no cancel. The layer judges it with the clock it was given (`_apply` passes `_now()`, plugin_notifications.dart line 563).
- `_groupsNow` reads the plugin's pending list (line 507) BEFORE Android's active list (line 525). That is the favourable order: a child that the receiver has not posted yet is seen as pending.

**The plugin lines the code relies on, checked:**
- Receiver line 61 calls `showNotification`, then line 62 calls `scheduleNextNotification`.
- `FlutterLocalNotificationsPlugin.java` line 268 is the `removeNotificationFromCache` of a one-shot entry.
- So the child stays in the plugin's pending list until its receiver has posted it.

**My probes.** I added them to the contract file, so each ran on the fake and on the simulated Android. In each:
- the timer summary rang alone (`fireSummary`);
- child 31 was still pending, and another timer 32 was pending at +1 h;
- the clock stood at the moment of 31 plus 0 s, 2 s or 29 s;
- then one operation ran: a start (a new process); the cancel of another key; `scheduleExact` of another timer; a schedule of a reminder (the other group); `show` of another timer end (the same group); `show` of a reminder (the other group); `pending()` and `active()`; the cancel of 32 (a button of another timer);
- after it: `summaryCancels` empty and the summary still shown; then `fireOne(31)`: 31 in the shade with the summary, and `summaryCancels` still empty.

Results:
- **48 of 48 passed** (8 operations × 3 moments × 2 phones).
- **Probe PE, cell reminder:** the reminder summary rang, child 1 was due, then a start, the cancel of reminder 2 and its schedule again (what the pass does). No summary cancel; 1 then arrived with its summary. Passed on both phones.

**The faults of letter (a), planted by me:**

| Fault | Result |
|---|---|
| The due condition removed (`if (false && …)`) | 13 fail: the 12 contract tests and the pure test. They printed `Expected: empty  Actual: [2106495320]` (6 times), `Actual: [2106515377]` (6 times), and `Expected: SummaryPlan(cancel: false, show: false, schedule: null)  Actual: SummaryPlan(cancel: true, …)`. |
| Margin before now only (`isAfter(now)` instead of `now.add(dueMargin)`) | 1 fails, the pure test: `Expected: SummaryPlan(cancel: false, show: false, schedule: GroupMoment(2030-01-01T12:00:01.000Z, exact: true))  Actual: SummaryPlan(cancel: true, …)`. |
| Margin after now only (`isBefore(now)` instead of `now.subtract(dueMargin)`) | 13 fail, with the same output as the first fault. |

The implementer's account of these faults is right.

### (2) The margin does no harm
- **A lone summary is still removed, and at once, when no child is pending.** Probe PD: child shown, then swiped 1 s after its moment, then the next operation. It gives `summaryCancels == [timers]` and no summary shown. The margin delays nothing when nothing is pending.
- **A child scheduled far ahead does not keep a lone summary.** Probe PC: child 32 at +1 h, and the lone summary 2 s after 31's moment. The operation cancels the summary and schedules it again for 32, and both 32 and the summary are pending.
  - The pure test asserts the same for children at +31 s and +5 min.
  - My fault F4 (a future margin of 1 h) fails 4 tests, including the contract step "the next operation removes the lone summary".
- **The longest a lone summary can be kept by the margin:** until 30 s after the moment of a child that is still pending, and only while that child's alarm has not run.
- **Can a lone summary stay for ever?** Only if no operation of the layer ever runs again, as already in K14b (its probe P2b). Any start, schedule, cancel or show removes it once no child is shown or due. It is muted by its behaviour "children".

### (3) Nothing of K14b moved
- `git diff 5da7135 ffbd3da -- test` removes 0 lines. Both test files only gain lines.
- The whole check passes: 7869 tests, against 7854 on 5da7135.
- **The branch with a child in the shade is unchanged:** `planSummary` lines 320-330.
- **The new branch runs only when no child is counted in the shade.** So the layer still never cancels a summary while a child is shown.
- **The move of a pending summary is unchanged.** Under fault C below, the K14b tests for the move and for "left" fail as before.

### (4) Letters (b), (c) and (d)
- **(b), the guard of the fake.** The implementer chose the cascade: `_cancelOnPhone` is now used by `cancel()` and by `_tidy`.
  - My fault, the guard at `fake_notifications.dart` line 259 deleted: 1 test fails, the contract test "…a summary is never cancelled while a child… is in the shade", on the fake. It printed `Expected: [1]  Actual: []`.
  - `_cancelOnPhone` behaves as the code it replaced: it records `summaryCancels` and removes the children only when the summary is shown.
- **(c), "a pending summary left alone rings while a child is shown".** The test is at notifications_test.dart, about line 932.
  - My fault C: in the branch with a child shown, cancel a pending summary that no child needs. The (c) test then fails on both sides with `Expected: {2106515377: DateTime:…}  Actual: {}`, and 13 other tests fail with it (14 in all).
- **(d), section 8 of cell-reminders.md:**
  - It now has the item "never a cancel while a child is due", with the margin marked NOT SOURCED.
  - Receiver lines 61 and 62 and plugin line 268: I checked them.
  - NMS 11446-11451: this matches the review of K14b, line 59.
  - AMS line 2271 and Alarm.java lines 171-175: these match that review, lines 90-91. They are marked "as the review of K14b quotes them".
  - One sentence overstates what is closed (S-1).

### (5) Nothing else changed
Every hunk belongs to a letter:
- `notification_groups.dart`: (a).
- `plugin_notifications.dart`: (a), a comment only. Its code is unchanged.
- `fake_notifications.dart`: (a), `fireSummary`; and (b), the cascade.
- The two test files: (a) and (c).
- `cell-reminders.md`: (d).

There is no change to the groups, the keys, the details, the manifest, the permissions or the texts, and none under `input_data/`. No line of an existing test changed.

### (6) Four faults of my own

| Fault | Result |
|---|---|
| F1: `_apply` judges on the wall clock (`DateTime.now().toUtc()` instead of `_now()`) | 6 fail: the plugin side of the D105 contract group (`Expected: empty  Actual: [2106495320]` / `[2106515377]`). |
| F2: the due branch schedules without `pendingRight` (`schedule: wantPending`) | **None fails** (320 tests of `test/platform/notifications` and `test/reminders`). Its effect is a redundant `zonedSchedule` of the summary, at the moment it already has, when the pending summary is already right and the child is due after now. That costs an alarm set again; no alert is lost. See S-3. |
| F3: the due rule applies only to a shown summary | 1 fails, the pure test (the case of a pending summary that no child needs): `Expected: SummaryPlan(cancel: false…)  Actual: SummaryPlan(cancel: true…)`. |
| F4: a future margin of 1 h | 4 fail: the pure test twice (`Expected: SummaryPlan(cancel: true, … schedule: GroupMoment(…12:00:31…))  Actual: SummaryPlan(cancel: false, …)`) and the step "next operation removes the lone summary" on both phones. |

## Must be corrected before the merge
None.

## Should be corrected (later)
- **S-1. A narrower window is still open, and section 8 says it is closed.**
  - **Why the code cannot see it:** the receiver removes the child from the plugin's storage right after it posts it (lines 61, then 62 → 268). From that point until Android lists the child in `getActiveNotifications`, the child is in neither of the two lists that `_groupsNow` reads.
  - **What can happen in that window:** an operation whose pending read comes after line 62, and whose active read comes before Android lists the child, sees a lone shown summary and cancels it. By NMS 11446-11451, as the review of K14b quotes them, that cancel also takes the children Android still holds enqueued.
  - **What is not sourced:** whether such a window exists at all. It needs both:
    - Android not listing a post as soon as `notify` returns;
    - the receiver not running on the same thread as the plugin's method calls.

    Section 8 itself lists the first as unknown.
  - **The sentence to correct** (section 8, "What is not in the sources"): "if it were not, it is still listed as pending by the plugin …, so the call does not cancel the summary". It is true only until line 62.
  - **A possible fix:** the plugin's active list gives no time or payload (lines 1802-1817: id, channelId, tag, groupKey, title, body, bigText). So a closure would need the layer to know when the shown summary was posted. The device should first measure the window (device item 1).
- **S-2. A pair delivered more than 30 s late is outside the rule.** My probe PB, on both phones:
  - the summary rings alone at moment + 31 s and an operation runs: it cancels the lone summary;
  - the child, posted afterwards, is alone in the shade with no summary (`shownSummaryKeys` empty).

  No child was in the shade when the summary was cancelled, so nothing was taken out. Then the child comes without a summary. That is the "Scenario 1" path of k14-research.md, section 1, as cell-reminders.md section 8 describes it: "flagged silent AFTER its alert". The race of S-A itself stays open in this case only if the late child is being posted at the very instant of an operation. The implementer reports this and marks it NOT SOURCED. The device reads how late the alarms come.
- **S-3. No test covers F2:** a due branch that schedules the right pending summary again. Add one pure case, a pending summary already right with a child due after now, that expects `SummaryPlan.none`.
- **S-4. The contract tests try only one moment:** "2 s after the moment". The bounds and the side after now are proven only by the pure test. My probes at 0 s and 29 s pass. Optional.
- **S-E of the review of K14b** (S2 of K14) is still open, as D105 leaves it.

## FOR THE DEVICE TESTER
For every item, capture the build fingerprint, `dumpsys notification --noredact` and `dumpsys alarm`.
1. **The race (S-A, and S-1).**
   - **State:** a short timer running, the application in front.
   - **Action:** at the end, as it rings, bring the application to the front again, or press Stop on another running timer. Repeat several times, both within 1 s of the end and about 10 s after it.
   - **Sign:** the end (2000100000 + slot) is in the shade in `g:ccr-group:timer-end` with summary 2147483647, and `mSoundNotificationKey` and `mVibrateNotificationKey` name it.
   - **Then:** swipe it, wait more than 30 s, and start a timer. No lone summary is left.
2. **The order and spacing of the two alarms of one moment,** for an exact timer and an inexact cell reminder: read `posttimeElapsedMs` of the summary and of the child. Is the gap well inside 30 s?
3. **Exact alarms delivered late with the phone idle (screen off, a few minutes):** how late they come after their moment, and whether that is inside 30 s.
4. **Whether a post appears at once in the active list:** the time between the child's post and its listing in `dumpsys notification`, and whether the enqueue happens before the listing (S-1).
5. **A summary that rings alone while its child is still to come:** within 3 s of the post, does Android move the summary into `g:Aggregate_` or change it, before the child arrives? This is not in the sources read here.

## Requirements without a test; gaps of the requirements trace
- **FIELD-42**, REQUIREMENTS.md line 92: "End of a timer: the application shows it, vibrates and plays a sound; … The phone also alerts when the application is in the background or the phone is locked."
  - The new contract and pure tests name it.
  - They prove that the layer does not cancel the summary while a child is due.
  - The alert itself needs the device.
- **CHK-46**, line 179: "The notification is sent once per cell and per limit, when the month before the limit starts." The new reminder contract tests name it.
- **FIELD-43:** not proven, as before K14.
- **Trace section 4:** G11 (sound or vibration at a timer's end) and G22 (the reminders) are answered by lines 92 and 179. No open gap touches this round.

## What I did not review
- No device and no Android build.
- I did not fetch the Android source myself. NMS 11446-11451, AMS 2271 and Alarm.java 171-175 are taken as the review of K14b quotes them.
- Two points are not sourced, and I did not settle them:
  - whether the plugin's receiver and its method calls run on one thread;
  - whether NMS lists a post at once.
- The planner of the cell reminders, beyond the operations it calls on the layer.

## Questions for Arnaud
None. S-1 to S-4 are engineering points, for the device or for later.
