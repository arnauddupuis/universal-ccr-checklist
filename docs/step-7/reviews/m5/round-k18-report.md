# Round K18: report of the implementer

Saved by the main session on 2026-12-23 from the agent's final message, whole. The brief was given in the session (no workflow script); what it asked: (a) at the join of the run screen, a pending timer alert of the run that no running timer asks for is cancelled (the K17 review, "Should be corrected" 3; decision D112 (d)); (b) one sentence of `docs/step-7/cell-reminders.md` (the K17b review, 3). Base: `36f5c67`; branch `trip-k18`; last commit `2474688`.

---

ROUND K18: report of the implementer

FIRST: the brief was right about the code, but the base did not pass. All the brief's sentences about the code held when I checked them. The thing to know first is that `tools/check.sh` on the untouched base 36f5c67 exited 1, with exactly two failing tests, both in test/ui/run/run_join_alert_left_test.dart:
- "A timer running with its alert pending..."
- "a timer started again..."

Cause: their fixture instant t0 is `DateTime.utc(2026, 12, 13, 9, 30, 15, 250)` (test/timers/support/timer_fixtures.dart:95), and that date is now in the past. In those two tests the wiring `StartedTimerAlerts` was built without `now:`, so it read the real clock and judged every end as passed (`notScheduled`).

I corrected the wrong lines only: `now: clock.now,` added to the two constructors, in commit 9962cc3. No assertion changed.

Second point: an edit of mine made that test file hang. The main session killed that run. The cause was the "process before" calls that I awaited in the body of `testWidgets` before the screen was pumped. They now run inside `tester.runAsync`, and the new process is started with `next.start` there. Since then every flutter test ran in the foreground with `timeout`.

## tools/check.sh on my last commit 2474688

Run as `timeout 3000 tools/check.sh` (the tool moved it to the background after 180 s). Its last lines:

```
06:27 +7990 ~1: All tests passed!
02:49 +10: All tests passed!   (integration tests, Linux)
PASS
exit 0
```

## Worktree

- Path: /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/agent-a7705bc8312e71813
- Branch: trip-k18, cut from 36f5c67.
- Commits: 9962cc3, 90c768c, f744141, 2474688. Last commit: 2474688.
- `git status --short`: empty.
- `GIT_OPTIONAL_LOCKS=0 git diff --stat 36f5c67 HEAD`:

```
 docs/step-7/cell-reminders.md                      |   3 +-
 lib/startup/timer_alerts_wiring.dart               |  58 ++++-
 lib/ui/run/run_join.dart                           |  59 ++++-
 .../platform/notifications/notifications_test.dart |  28 +++
 test/startup/timer_alerts_wiring_test.dart         | 180 +++++++++++++++
 test/ui/run/run_join_alert_left_test.dart          | 249 +++++++++++++++++++++
 6 files changed, 573 insertions(+), 4 deletions(-)
```

- The scratch folder trip-k18 (with its copy) is deleted.

## (a) Done: commits 9962cc3 (code), 90c768c and f744141 (tests)

Facts found:
- **How an alert is keyed.** The key is `keyBase + slot` = 2,000,100,000 + the number of its row (timer_alerts_wiring.dart, `keyBase` line 111, `keyOf` lines 224-225). The key does NOT tell the run. The run is only in `opens`, which is `timer/<run>`, or `timer/` when the lookup of the run failed (`_opens` lines 368-381, `runOpenedBy` lines 233-238). `pending()` gives key, title, body and opens, with no moment (notifications.dart lines 279-309). `active()` gives no opens (lines 325-355).
- **What the join asks.** `settle` asks `scheduleEnd` only for the timers that `settleStepTimers` lists as running (run_join.dart lines 95-104 before the round). The run screen calls it at the opening and at each return to the front (run_screen.dart lines 501-503 and 516-522; the return to the front waits for `_queue.drained` and reads the run again).
- **What the start of a process sets again.** `Notifications.start` sets again the exact entries more than `setAgainAtStartMargin` (10 s, notifications.dart line 444) ahead. The wiring adopts the timer keys among them into `_held` (`_begin`, lines 198-215).
- **What leaves the pending list.** An alert that has rung does: the receiver posts it, then removes its entry. Source: ScheduledNotificationReceiver.java of flutter_local_notifications 23.0.4, which calls showNotification then scheduleNextNotification; that one calls `removeNotificationFromCache` (FlutterLocalNotificationsPlugin.java lines 258-274). docs/step-7/cell-reminders.md section 4 says the same.
- **What a cancel does.** It also takes a posted notification out of the shade (FlutterLocalNotificationsPlugin.java lines 2013-2025). `PluginNotifications.cancel` tidies the summary of the group (plugin_notifications.dart lines 508-519).

What I built and why:
- **A new interface.** `StaleTimerAlerts`, in lib/ui/run/run_join.dart, sits beside `TimerAlerts`, the way `TimerAlertTouches` was added. The seam timer_alerts.dart is unchanged. `StartedTimerAlerts` implements it, so lib/startup now imports run_join.dart (show `StaleTimerAlerts`). Alerts that are not one (`NoTimerAlerts`, the test doubles) are asked nothing more.
- **What settle now does.** After its `scheduleEnd`s, `settle` calls `cancelStale(runId, keptSlots)`.
- **Which slots are kept** (`RunTimersJoin.keptSlots`, by `timerPhase` at the same clock as the settlement):
  - every timer that is running, has reached its end, or is keeping going;
  - every timer stopped with `held >= length`, i.e. after its end.
  - Not kept: a timer stopped before its end, a timer never started, and every other number.
- **What `cancelStale` cancels.** Each key that `pending()` lists and that meets all of these:
  - it is a timer key;
  - `runOpenedBy(opens)` is this run;
  - its slot is not kept;
  - it is not listed by `active()`;
  - THIS process did not ask for it (`_askedHere`). `_askedHere` is added at `scheduleEnd`, removed at `cancel`, cleared at `cancelAll`. It covers a timer started while the join ran on a view read before the start.
  - The summary follows through `Notifications.cancel`.
  - A failure of the phone logs `cancelFailed` once and the call does not throw.

Scope, chosen from what the keys allow:
- Another run (`timer/3`) is never touched.
- No known run (`timer/`) is never touched. This is the narrowest rule; such an alert stays.
- Cell reminders (keys 1 to 1,999,999,999) are never touched.
- Any non-timer key is never touched.
- Nothing in the shade is touched.

An alert of a timer that ENDED (not stopped):
- If it is in the shade, it stays: it is not pending, the shade guard holds, and its slot is kept anyway.
- If it is still pending late, it is also kept. The device saw such an alert after a force-stop come 10.120 s after the end, 5.1 s after the opening (trip-release-package-15.md, "Results to read first", 4). A cancel at the join would have lost it.

What reaches the phone at the join, per case (from the tests):
- **Stop saved, cancel lost, new process after a swipe** (the start set it again, more than 10 s ahead): exactly `cancel <key>`. No alarm is left, the pending summary is gone, nothing rings at the old end.
- **The same after a force-stop**: the same.
- **Two timers, one stale and one running:** only the stale key is cancelled. The running one has the same `ExactNotification`, no new posting, and rings once at its moment (on the fake, which has no Android minimum delay).
- **An ended timer in the shade, plus an ended timer still pending late after a force-stop:** no write at all.
- **A cell reminder months ahead, an alert of another run, an alert of no known run, a non-timer key, a key both in the shade and pending, a key in the shade only:** untouched; summaries untouched.

Tests:
- test/ui/run/run_join_alert_left_test.dart: the real screen and its join over the real wiring and the fake phone, with a controlled clock. 3 new tests: the stale Stop after a swipe and after a force-stop, each with two timers, a cell reminder and another run; and the ended timers.
- test/startup/timer_alerts_wiring_test.dart: 4 new tests (the new process, swipe and force-stop; the scope; asked by this process; a failing phone).
- test/platform/notifications/notifications_test.dart: 1 contract test run on the fake and on the simulated Android side: an alert that has rung is in the shade and no longer pending; the cancel of another pending alert takes its alarm off and leaves the rung one in the shade.
- The new tests prove FIELD-44 and name it, quoting REQUIREMENTS.md line 92.
- Existing tests changed: only the two `now: clock.now` lines above.

Faults planted in a copy (now deleted), each run on the four test files:
1. **The cancel removed** (never reaches the phone): 5 fail. They are the 2 join tests "A Stop saved ... swipe / force-stop" and 3 wiring tests ("A Stop saved...", "only the PENDING...", "an alert that THIS process asked for...").
2. **The cancel widened to every pending timer key:** 6 fail ("+301 -6"). Among them are both join "A Stop saved" tests, "only the PENDING..." and "an alert that THIS process...".
3. **The cancel also takes posted notifications out of the shade:** 2 fail: "only the PENDING..." (wiring) and "A timer that ENDED ...: its notification already in the shade stays there" (join).
4. **Mine: only running timers kept:** 1 fails: "A timer that ENDED..." (the late pending alert is cancelled).
5. **Mine: no `_askedHere` guard:** 1 fails: "an alert that THIS process asked for...".
6. **Mine: the run not checked:** 3 fail: "only the PENDING..." and both join "A Stop saved" tests.

## (b) Done: commit 2474688

- In docs/step-7/cell-reminders.md section 7, "about ten seconds late" becomes: the one device run measured it once: opened 5 s after the end, the alert came 10.1 s after the end, about five seconds after the opening. It quotes trip-release-package-15.md: "came 10.120 s after the end, 5.1 s after the opening". I checked those words in that file.
- A new bullet in the same section gives the rule of the join of letter (a).

## NOT SOURCED

- What Android does with an alarm cancelled during the milliseconds between a post and the removal of its entry. My rule avoids it by never cancelling a key listed in the shade.
- Whether the plugin's boot receiver sets again, after a force-stop, an entry of a timer that was stopped before the join cancels it. It is cancelled either way once the join runs.
- An alert of a stopped timer pending under `timer/` (a failed lookup) is not cancelled by this rule.

## FOR THE DEVICE TESTER

Install over e231f67 and check the version code. Then:
1. Start a timer (step 26). Stop it. Kill the process at once: swipe it away, or use `am force-stop` before the cancel lands. Practical way: stop it, then force-stop within about 100 ms. If that cannot be timed, use a build of the copy without the Stop's cancel. Open again and touch Accept. Expect in `dumpsys alarm` an `alarm_cancelled` for that id, no pending pair left, and nothing at the old end.
2. The same with a second timer running: its alarm ids are the same before and after the join, and it alerts once, on time.
3. Force-stop during a timer, open 5 s after its end, touch Accept at once: the alert still comes (late, the known limit). The join must NOT cancel it.
4. A timer that ended, notification left in the shade, then a return to the front and a reopening: the notification stays, with no `cancel` for its id.
5. A cell reminder pending: still pending after the joins.

## Decisions taken

- The new interface sits beside `TimerAlerts`, in run_join.dart, instead of a new member of the seam.
- A timer that reached its end keeps its alert. This narrows the letter's "no running timer asks for", because of the device run of package 15, point 4.
- A key listed in the shade is never cancelled, even when it is also pending.
- An alert that this process asked for and has not cancelled is never cancelled (it closes the race of a Start during the join).
- An alert of no known run (`timer/`) is left alone.
- The correction of the two tests that depended on a date now past.

## What I did not do

- The alert posted by the application itself; the margin; the race at the start (D112 (c), the K17 review point 4).
- No text a diver reads, no permission, no schema, nothing of docs/content.
- lib/platform/notifications was not changed.
- No device was started and no package was built.

## Changes needed in shared files

None.

## Questions for Arnaud

None.

I did not stop before the end.
