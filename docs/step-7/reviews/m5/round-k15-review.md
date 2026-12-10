## Review of round K15 (decision D107 (b)): a timer alert already pending for the same moment is left alone

**Verdict: merge.** Before the package goes to Arnaud, the device tester should run point 3 of the list below (exact alarms taken away and given back while the app is away). It is the only open point, and it depends on Android behaviour that no allowed source describes.

### 1. What I reviewed
- **Commit:** 6c70fbd (branch worktree-wf_bb2254ae-060-1, cut from main at c4e78d8). The round is `git diff c4e78d8 6c70fbd`, three commits: 6cd8525, 8752cdb, 6c70fbd.
- **Files:** 4 changed, 599 lines added, 2 removed:
  - `lib/startup/timer_alerts_wiring.dart` (+82/−2)
  - `test/startup/timer_alerts_wiring_test.dart` (+295/−0)
  - `test/ui/run/run_join_alert_left_test.dart` (new, 221 lines)
  - `docs/step-7/cell-reminders.md` (+1)
- **Checkout:** my own worktree `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_bb2254ae-060-2`, detached at 6c70fbd. `git rev-parse --show-toplevel` gave that path and `git rev-parse HEAD` gave 6c70fbdbe4e9d92d780580cf6b2c279947a9cbef.
- I did not call the advisor tool.

### 2. Checks
- **`tools/check.sh`** in my checkout: **exit 0**.
  - The unit and widget suite ended `06:43 +7881 ~1: All tests passed!`.
  - Format: `Formatted 507 files (0 changed)`.
  - Coverage: `19524 of 20098 lines = 97.14%`.
  - The last lines were:
    ```
    02:52 +10: .../integration_test/timer_background_test.dart: (tearDownAll)
    02:52 +10: All tests passed!
    PASS
    exit=0
    ```
- **`git status --short`:** empty before and after the check, and empty at the end.
- **`python3 -I tools/gate.py M6`:**
  - FIELD-44 is proven by 3 test files: integration_test/timer_background_test.dart, test/startup/timer_alerts_wiring_test.dart and test/ui/run/run_join_alert_left_test.dart.
  - The tool also prints `M6 FIELD-43: NOT PROVEN`. That is not from this round: the round removed no test line (`git diff c4e78d8 6c70fbd -- test | grep -c '^-[^-]'` gives 0) and touched nothing that names FIELD-43.
- **Probes and faults:** I ran them in one copy of the checkout in my scratch folder, then deleted the whole scratch folder.
- **Not run, needs a device:** everything under "For the device tester".

### 3. My lens, point by point

**(1) The path (letter (a)): confirmed, and there is no other path.**
- **Screen opens:** `lib/ui/run/run_screen.dart` lines 300-303 call `_settle` (line 503), which calls `_join.settle`.
- **Back to the front:** lines 642-664 (`resumed when _away`) call `_settleAgain` (lines 517-530). It waits for the queue of writes, reads the run again, then calls `_join.settle`.
- **The join:** `lib/ui/run/run_join.dart` line 103 calls `alerts.scheduleEnd` for every timer still running. `settleStepTimers` (`lib/rules/timer_model.dart` lines 538-549) lists only timers whose elapsed time is below their length, so a timer at or past its end is never asked again.
- **The wiring before the round:** it always cancelled and then called `scheduleExact`.
- **The plugin:** `cancelNotification` (FlutterLocalNotificationsPlugin.java 23.0.4, lines 2013-2024) cancels the alarm, removes the notification from the shade and removes the stored entry.
- **No other path cancels and sets again a running timer's alert:**
  - The timed part schedules only at Start (`timed_step_part.dart` line 455) and cancels only at Stop (line 479). At a return to the front it only redraws (lines 204-216). It calls `showNow` only when no alert was set (lines 323-328).
  - The wiring's `AppLifecycleListener` calls `refresh` (line 255), which only reads.
  - The adapter's `start` runs once per process (`plugin_notifications.dart` line 125).
  - `cancelAll` is called only by the closing (`closing_texts.dart` line 41).
- **Cell reminders:** the reminder pass schedules its rows again (`cell_reminder_plan.dart` line 449, `ScheduleAgain`). Those are inexact reminders set days ahead, so this round does not touch them and does not need to.
- **Why the join sets the alert again:** the implementer's reasons hold. A new process has no alarm after a force-stop, while the plugin keeps the entry (cell-reminders.md section 4). The permissions may have changed. The content may have changed (language, run).

**(2) Every case, with my own probes.** I wrote 9 probes on the real `StartedTimerAlerts` over `FakeNotifications` through `RecordingNotifications`, with a controlled clock. All passed. What they printed:

| Probe | Case | Calls that reached the phone | Result |
|---|---|---|---|
| P1 | Two timers, both asked again after a `refresh`, 30 s, 3 s and 0.5 s before the end | `[]` | Summary unchanged; one alert at each end (`[2000100003]`, then `[2000100003, 2000100005]`) |
| P2 | "Run again" 10 s later, then a join 0.5 s before the new end | `[]` at the join | Nothing shown at the old end; pending and summary both at the new moment (08:02:11Z); one alert at the new end |
| P2-equiv | "Run again" read at a return to the front (implementer's join test) | cancel, then `scheduleExact` | The old moment is replaced |
| P3 | Stop, then a Start for the same moment | cancel, then `scheduleExact` | After the stop, nothing pending and no summary; after the start, pending again |
| P4 | Closing (`cancelAll`), then a new run with the same slot and moment | cancel, then `scheduleExact` | The alert opens `timer/18` |
| P5 | Exact alarms refused at the first schedule, then allowed, then a join | cancel, then `scheduleExact` | First answer `notScheduled`; after the join, pending |
| P5b | Exact alarms taken away and given back between two readings (the fake keeps the alarm) | `[]` | Left alone, answer `exact`; see "For the device tester" 3 |
| P6 | Asked 1.5 s after its end, before the alarm rang | `[]` | Answer `exact`; it then rang once. Before the round, the code cancelled and got `momentPassed`, so this alert was lost. The round is better here. |
| P7 | A new process on a phone that lost the alarm | cancel, then `scheduleExact` | Set again |
| P8 | The run lookup answers otherwise at the join | cancel, then `scheduleExact` | Opens `timer/`; set again, not lost |

The implementer's tests also cover: the language changed (new title, French channel name), another text, the notifications refused, and the settings opened from the application.

**The question that decides.** Can an alert now stay pending for a moment that is no longer the end? No. The moment is compared after `exactMomentOf` rounding, and the content is compared field by field (`NotificationContent ==` includes the channel: notifications.dart lines 222-229).

Can an alert be missing when it should be there? Only if Android removes an exact alarm when the permission is taken away and given back, without killing the process, between two readings of the app (P5b). No allowed source settles this. k14-research.md line 158 says only that "Both the user and the system can revoke" the permission. The implementer marked it as not sourced in the code comment and in cell-reminders.md line 189. It belongs to the device tester.

**(3) Letter (c): nothing was built, which is right.** With nothing pending, the memory is empty, so the code cancels and schedules as before; the alert can come up to about 5 s late. That is unchanged from today, so nothing new can be lost or doubled. Neither the late alert nor the recommended correction can lose or double an alert in this commit, since nothing was built.

**(4) K14 to K14c are untouched.** No file under `lib/platform/` changed, and no existing test line was removed or edited. The whole suite passes: 7881 tests, which is the 7869 before plus 12 new. In the left-alone cases the summary is never cancelled or moved: `summaryCancels` is empty in the implementer's test and in P1.

**(5) Nothing else changed.**
- Every hunk of `lib/` belongs to letter (b): the memory `_held`, `_stillHeld`, and forgetting the memory in `_read`, `showNow`, `cancel`, `cancelAll`, `askNotifications` and `openExactAlarmSettings`.
- One line moved: `_known.add(key)` now comes before the new check. That is harmless, because it was already added on every path.
- The interface `Notifications`, the callers, `run_join.dart`, the parts, the manifest and the texts are unchanged.
- The doc line is the single bullet in cell-reminders.md.
- Nothing under `input_data/` changed.

**(6) My own faults, planted in the copy.** I ran the two test files of the round after each fault. The file was put back between faults.

| # | Fault | Tests that failed | What the first failure printed |
|---|---|---|---|
| 1 | A reading that sees a permission refused does not forget the memory (line 303 deleted) | 1: "taken away then given back, read between" | `Expected: ['cancel 2000100003', 'scheduleExact 2000100003'] Actual: []` |
| 2 | Trust the memory only, without asking the phone (`_stillHeld` replaced by `true`) | 3: "nothing pending any more", "taken away…", "notifications refused now" | `Expected: ['cancel 2000100003', 'scheduleExact 2000100003'] Actual: []` |
| 3 | `canScheduleExact` not checked (line 346) | 1 | `Expected: …notScheduled Actual: …exact` |
| 4 | `isPermitted` not checked (line 345) | 1 | `Expected: …notScheduled Actual: …exact` |
| 5 | The memory not put back after a left-alone answer (line 378) | 2: the wiring test and the join test | `Expected: empty Actual: ['cancel 2000100003', 'scheduleExact 2000100003']` |
| 6 | `openExactAlarmSettings` does not forget the memory (line 488) | 1: "the settings opened from the application" | `Actual: []` |
| 7 | `cancel(slot)` does not forget the memory (line 437) | **none** (+46, all passed) | See "Should be corrected" 1 |
| 8 | The moment compared without `exactMomentOf` | 2: the 30 s / 3 s / 0.5 s tests | `Expected: empty Actual: [...]` |

I also re-ran the brief's faults:
- **Always set again** (the record of a successful schedule removed): 2 tests fail, printing `Expected: empty Actual: [...]`.
- **The moment not compared:** 3 tests fail, among them the existing "a second call for the same slot replaces the first" (`Expected: DateTime:<2030-05-10 08:03:01.000Z> Actual: DateTime:<2030-05-10 08:01:01.000Z>`), "Run again", and the join's "Run again".

### Must be corrected before the merge
None.

### Should be corrected (later)
1. **Forgetting the memory at a cancel, a show or a cancel of all alerts is not proven by any test** (fault 7 passes everything). In the fake, those calls also remove the pending entry, so `_stillHeld` already returns false. Recommended: a test where the phone keeps the entry, for example a `cancel` that throws in `RecordingNotifications`, and then the same alert is asked again.
2. **A slow run lookup brings the late alert back.** When the lookup takes longer than `defaultRunLookupLimit` (2 s) at a join, `opens` becomes `timer/`. The content then differs, so the alert is cancelled and set again (P8). It is not lost, but it can come late again near the end, and it then opens no run. Recommended: on the left-alone check, compare with the remembered `opens` when the lookup fails, rather than with the fallback.
3. **Letter (c), for the next round.** The implementer's recommendation is to call `showNow` at the end seen in front when the alarm was set less than Android's minimum ahead. It must not post a second time if the alarm already rang. `PluginNotifications.show` would post again under the same id, and whether that sounds again is not sourced. Have the tester read `min_futurity` on API 34, 35 and 36 first.
4. **Before this round, not caused by it.** A join whose queued `scheduleEnd` runs after the alarm has rung and the entry is gone still cancels, and the plugin's `cancelNotification` (lines 2013-2024) removes the notification just posted from the shade. The round makes this rarer (P6), but does not remove it.

### For the device tester
1. Repeat V6a on Android 16: bring the app to the front 0.6 to 1.0 s, 3 s and 30 s before an end.
   - Expected: no `alarm_cancelled` for 2000100xxx or 2147483647 in "Removal history", `whenElapsed` unchanged, and the post on time.
2. Kill the process (`am kill` from the background, and `am force-stop`), then reopen the run a few seconds before the end. The alarm should be set again; note how late it posts (letter (c)).
3. **Do this before handing over the package.** With a timer running, leave the app, revoke "Alarms & reminders" in the system settings, allow it again, then return.
   - Is the timer's alarm still in `dumpsys alarm`? Did the pid change? Does the end alert?
   - If the alarm is gone and the pid did not change, this round loses that alert: the wiring must then forget its memory at every return to the front where the permission could have changed.
4. "Run again" and a language change while a timer runs: the alarm should move, and the words should be the new ones.

### Questions for Arnaud
None.
