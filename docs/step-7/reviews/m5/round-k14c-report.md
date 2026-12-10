## Round K14c: the end of a timer can no longer be taken out of the shade by the race of its two alarms (decision D105)

`tools/check.sh` exits 0 on `ffbd3da`, my last commit, with a clean tree. All four letters (a) to (d) are done and committed. Every fault the brief names makes a test fail.

### A sentence of the brief that the code proved incomplete
The brief says: "with no child counted in the shade, planSummary cancels a shown summary". That is true, but it is not the only cancel that can hit this race.
- **The other case:** the same branch also cancels a pending summary that no child needs (`!pendingRight && wantPending == null`).
- **Why it matters:** the plugin's receiver posts first (`ScheduledNotificationReceiver.java` 23.0.4, line 61) and only then removes the entry from its storage (line 62 → `scheduleNextNotification`, `FlutterLocalNotificationsPlugin.java` line 268). So a summary that is being posted can still be listed as pending only, and its cancel hits the same race.
- **What I built:** while a child is due, the key of the summary is not cancelled at all, whether the summary is shown or pending. That covers what the letter asks and this case too.

The other sentence I relied on also holds in the plugin source: "the plugin's list of pending entries still holds it until its receiver has run" (lines 61, 62 and 268 above).

### Checks
- **`tools/check.sh` on `ffbd3da`:** exit 0. Last lines: `06:31 +7869 ~1: All tests passed!`, then the Linux integration tests `02:04 +10: All tests passed!`, `PASS`.
- **Commits** (branch `worktree-wf_f362a5c8-b3a-1`, worktree `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_f362a5c8-b3a-1`, started from `5da7135`):
  - `a4d4d00`: letters (a), (b), (c), code and tests
  - `ffbd3da`: letter (d), the document
- **`git status --short`:** empty.
- **The opening checks:** the top level, the branch, HEAD `5da7135` and the clean tree were as the brief says. `git merge-base --is-ancestor main HEAD` exits 1, as the brief expects: main moved on with documents only.
- **`python3 -I tools/gate.py M6`:** `M6: 11 requirements, 1 not proven`. That is FIELD-43, unproven since before K14.
- **`GIT_OPTIONAL_LOCKS=0 git diff --stat 5da7135 HEAD`:**
```
 docs/step-7/cell-reminders.md                      |  13 +-
 lib/platform/notifications/fake_notifications.dart |  72 ++++++++---
 .../notifications/notification_groups.dart         |  65 ++++++++--
 .../notifications/plugin_notifications.dart        |  13 +-
 .../notifications/notification_groups_test.dart    |  61 ++++++++++
 .../platform/notifications/notifications_test.dart | 135 +++++++++++++++++++++
 6 files changed, 321 insertions(+), 38 deletions(-)
```
- **No line of an existing test was changed.** Both test files only gained lines.

### (a) No cancel of a summary key while a child of its group is due (`a4d4d00`)
**What the code does now** (`lib/platform/notifications/notification_groups.dart`):
- A new constant `dueMargin = Duration(seconds: 30)` and a function `isDue(moment, now)`. A child is due when its moment is neither more than the margin before now nor more than the margin after it; the two bounds count as due.
- In `planSummary`, when no child is shown and a pending child is due, the plan is `SummaryPlan(schedule: pendingRight ? null : wantPending)`. It never cancels in that case.
- A pending summary is still moved under its key when a child needs it.
- A summary left alone is removed by the next tidy once no child is due nor shown.
- The clock is the `now` the layer is given.

**The margin, and why 30 seconds:**
- None of the facts that set it is in the research, the reviews or the plugin source:
  - how far apart Android delivers the two alarms of one moment;
  - how late an exact alarm may come;
  - how long the receiver takes when it must start the process first;
  - how far the two clocks differ.
- So I chose it wide: well above the "milliseconds" the review of K14b gives for the race, on both sides of now.
  - **After now:** a child whose alarm is about to ring.
  - **Before now:** one whose alarm rings a little late.
- **What a wide margin costs:** a muted summary (behaviour "children") stays alone in the shade until the next tidy after the margin.
- **Why it has a limit before now:** a child entry left pending long after its moment (an alarm that never rang) must not keep a lone summary in the shade for ever.
- The device reads the real spacing (item 7 of the review's device list).

**Tests:**
- **Contract tests** in `test/platform/notifications/notifications_test.dart`, run on the fake and on the simulated Android side: 3 operations × (timer, cell reminder) = 12 tests.
  - **The operations:** a start; the cancel of another key; a schedule of another timer or reminder.
  - **Each test:**
    - the summary rings alone (`fireSummary`, new on both sides) while its child is pending at 2 s past its moment;
    - the operation runs: `summaryCancels` is empty and the summary is still shown;
    - the child rings: it is in the shade with its summary;
    - the child is swiped and the clock moves 1 min on: the next operation removes the lone summary (`summaryCancels == [summary]`).
- **The pure test** in `notification_groups_test.dart` covers:
  - inside the margin before now and at now, both bounds included: no plan, whether the summary is shown or only pending;
  - inside the margin after now: a schedule and no cancel;
  - outside the margin on each side: a cancel, as before;
  - `isDue` at the bounds.
- Each new test names FIELD-42 (line 92) and/or CHK-46 (line 179) beside its quote.

**Faults** (planted in a scratch copy, then the two test files run):

| Fault | Tests that failed | What they printed |
|---|---|---|
| The due condition removed | 13: all 12 contract tests and the pure test | `Expected: empty  Actual: [2106495320]` (fake) and `[2106515377]` (plugin); the pure test `Expected: SummaryPlan(cancel: false, show: false, schedule: null)  Actual: SummaryPlan(cancel: true, show: false, schedule: null)` |
| The margin on the past side only (no margin after now) | 1: the pure test | `Expected: SummaryPlan(cancel: false, show: false, schedule: GroupMoment(2030-01-01T12:00:01.000Z, exact: true))  Actual: SummaryPlan(cancel: true, ...)` |
| The margin on the future side only (no margin before now) | 13 | the same output as the first fault |
| The past side without a limit | 1: the pure test | `Expected: SummaryPlan(cancel: true, show: false, schedule: null)  Actual: SummaryPlan(cancel: false, ...)` |

### (b) The guard of the fake (S-B), done (`a4d4d00`)
I chose the cascade. The fake now has one place, `_cancelOnPhone`, for every cancel, and both `cancel()` and `_tidy` use it. For a summary key it records the key in `summaryCancels` and, when the summary is shown, takes every child of its group out of the shade, as the simulated Android does.
- **Fault:** the guard `if (NotificationGroup.isSummaryKey(key)) return;` removed from the fake's `cancel()`.
- **Result:** the contract test "cancel() of a key kept for the summaries cancels nothing…" fails on the fake: `Expected: [1]  Actual: []`.

### (c) A left pending summary rings while a child is shown (S-C), done (`a4d4d00`)
A new contract test, run on both sides:
- the end of timer 11 is in the shade;
- timer 12 is scheduled, then stopped;
- the clock passes its old end and `fire()` runs;
- nothing is pending; 11 and the summary are shown; `summaryCancels` is empty.

I planted no fault for it: it asserts behaviour that is already right.

### (d) `docs/step-7/cell-reminders.md`, section 8, done (`ffbd3da`)
- A new item, "never a cancel while a child is due". It gives the rule, the margin with "NOT SOURCED", the receiver's lines 61, 62 and 268, and NMS 11446-11451 "as that review quotes them".
- "cancelled" now reads "nor due".
- The paragraph on the fakes now mentions `fireSummary` and the cascade.
- The sentence on an alarm set again with the same PendingIntent now cites AMS `android16-release` line 2271 and `Alarm.java` lines 171-175, marked "as the review of K14b quotes them (section 3), not checked again here". I did not fetch the Android source.
- The sentence on `getActiveNotifications` now says what K14c does.

### Every place in the layer that can still call the plugin's cancel on a summary key
- **`PluginNotifications._apply`:** `if (plan.cancel) await _plugin.cancel(id: key)`. `planSummary` gives `cancel` only when all of these hold:
  - no child of the group is counted in the shade (Android's list plus the call's own change);
  - no pending child of the group is due (within 30 s of now);
  - the summary is shown, or a pending summary that no child needs is left over.
- **`PluginNotifications.cancelAll`:** `_plugin.cancelAll()` removes everything. It is unchanged, and no timer or reminder path calls it (review of K14b, Q3).
- **Never a summary key:** `show()`'s `_plugin.cancel(id: content.key.value)` (`_mustBeAChild` refuses a summary key first) and `cancel()` (its guard returns first).

### NOT SOURCED
- **The size of the margin:** the spacing of the two alarms of one moment, how late an exact alarm can be, how long the receiver takes to post, and clock skew.
- **Late alarms are not covered:** a summary and child that come together more than 30 s after their moment (an inexact cell reminder delayed, or an exact alarm deferred while the phone is idle) are outside the rule, so the race stays open for them. How late such alarms come is not sourced.
- **The order of the two posts:** whether Android posts the child of one moment before or after its summary, and whether `getActiveNotifications` lists a post at once.
- **`PendingIntent` equality:** that `PendingIntent.getBroadcast` with the same request code and component gives an equal `PendingIntent`. It is Android documentation, not fetched.

### FOR THE DEVICE TESTER
1. **The race itself:**
   - **Set-up:** start a short timer and keep the application in front.
   - **Action:** at its end, as it rings, bring the application to the front or press a button of another timer.
   - **Read (`dumpsys notification --noredact`):** the end (2000100000 + slot) is in the shade in `g:ccr-group:timer-end` with summary 2147483647, and `mSoundNotificationKey` / `mVibrateNotificationKey` name it.
   - **Read again** about 1 min later, after a swipe and a new start: no lone summary is left.
2. **The spacing of the two alarms** (item 7 of the review of K14b): `posttimeElapsedMs` of the summary and of the child, exact and inexact. Is the gap well inside 30 s?
3. **Exact alarms delivered late while the phone is idle:** how late. Is it inside 30 s?

### Decisions taken
- The margin is 30 s and counts on both sides of now; the two bounds count as due.
- The rule covers the summary key whether the summary is shown or only pending (see the first section).
- For (b) I made the fake cascade rather than adding a fake-only test, so the existing contract test now holds the guard.
- I added `fireSummary(NotificationGroup)` to `FakeNotifications` and to the `Phone` interface of the test.

### What I did not do
- No device run and no Android build.
- No change to the groups, the keys, the details or the manifest. No change to when a pending summary is moved or left, except that it is no longer cancelled while a child is due.
- I did not fetch the AMS and `Alarm.java` lines; they are cited as the review quotes them.
- S-E (S2 of K14: in the background only the earliest child has its summary pending) is left for the device, as D105 says.
- The scratch folder is deleted.

### Questions for Arnaud
None.
