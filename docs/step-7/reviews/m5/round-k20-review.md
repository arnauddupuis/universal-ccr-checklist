# Round K20: review

Saved by the main session on 2026-12-24 from the result of the run wf_50274096-ac6, whole. Commit read: cf2c682 (branch trip-k20). Verdict: merge.

---

ROUND K20 REVIEW: branch trip-k20, commits dfdad6b..cf2c682 (11 commits). Read in my own worktree /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_50274096-ac6-2, detached at cf2c682 (git rev-parse --short HEAD = cf2c682).

THE CODE PROVED ONE SENTENCE OF THE REPORT FALSE
Under letter (b) the report says: "the adopted channel is kept through the four ways of forgetting (a permission ask, the exact-alarm settings, a refused permission read, a failed read) ... Tested for vibrationOnly and soundOnly × swipe and force-stop × the four ways."
- The four cases in test/startup/timer_end_choice_failed_read_test.dart are different: the permission ask, the exact-alarm settings, the exact alarms refused at a read, and the notifications refused at a read.
- The fourth way in the code has no test. That is a read of the phone that throws: _read's catch, lib/startup/timer_alerts_wiring.dart:794-798, which clears _held.
- My fault M4 adds `_adoptedAt.clear()` in that catch. No test caught it: test/startup + test/ui/run + test/ui/settings gave "00:56 +966: All tests passed!".
- The behaviour itself is right. My probe ran a read that throws (RecordingNotifications.afterIsPermitted throws), then the join. In all 4 cases (vibrationOnly and soundOnly, swipe and force-stop) the alert was set again on its kept channel and rang once there.

A second claim is true in the code but no test holds it: the report says "It never touches ... the shade". In the fake phone, a key that has rung is no longer listed as pending. So the shade case of timer_alerts_closed_runs_test (slot 3) passes whether the guard is there or not. My fault M1 removes `!inShade.contains(p.key)` from the pass. Nothing caught it: test/startup + test/reminders gave "00:29 +458: All tests passed!".

VERDICT: merge.
My probes ran through the real StartedTimerAlerts over FakeNotifications, restarted and force-stopped, with a controlled clock. In them the pass never cancelled, moved or set again an alert of the run in progress. It never took a rung alert out of the shade. It touched nothing when the lookup or the opening of the data failed or hung. Letter (b) gives ONE alert on the kept channel after each of the four clears. No text a diver reads changed. Only the Shown lines of TX662 and TX686 changed on the sheet, and no Arnaud: or History: line. No earlier test was weakened.

TOOLS/CHECK.SH (run once, in my worktree, in the background with TMPDIR set to my scratch)
- git status --short before: empty.
- Unit tests: "06:51 +8696 ~1: All tests passed!".
- "test report: 280 suites, 1 skipped test(s), 1 allowed".
- "coverage: 20448 of 21051 lines = 97.14% (minimum 85%), 202 files under lib/, 8 excluded".
- Integration: "02:47 +10: All tests passed!", "PASS".
- Exit code 0.
- git status --short after: empty.
Other read-only checks:
- python3 -I tools/gate.py M6: "M6: 11 requirements, 0 not proven".
- python3 -I tools/gate.py M5: "M5: 27 requirements, 1 not proven" (CHK-32). No test line naming a requirement was removed by this diff: the only removed test lines are a helper signature in outcomes_test.dart and two stale comment lines in refusal_in_view_test.dart. So that gap is not from this round, but I did not run gate.py on dfdad6b to prove it.

MUST BE CORRECTED BEFORE THE MERGE
None.

SHOULD BE CORRECTED (LATER)
S1. Add a test for the fourth clear of letter (b), a phone read that throws.
- Code: timer_alerts_wiring.dart:794-798.
- Fix: add a fifth entry to the `clears` map of timer_end_choice_failed_read_test.dart, in which isPermitted throws (RecordingNotifications.afterIsPermitted can do it), then refresh(). It must fail on M4.
- Also correct the report and the cell-reminders.md section 7 sentence that call this way tested.
S2. Give the shade guard of the pass a test.
- Code: timer_alerts_wiring.dart, `!inShade.contains(p.key)`, about line 718.
- Fix: a test where a key is both pending and in the shade. Example: in the process before, the alert rang, then "Run again" scheduled the same key again, then the run closed and the process was killed. The pass must leave the key. Today M1 is caught by nothing.
- Note: in exactly that case the guard LEAVES the alarm of a closed run pending, and it rings later. The implementer reports this, and the "never the shade" rule of D108 (c) chose it.
S3. Settings screen after a failed read (letter (b), K19 S4): the screen now reads no channel and shows no silence line.
- Code: phone_settings_view_model.dart:154-161, readSilence returns when _timerEndNotKnown.
- In that state every NEW timer alert goes on timer-end. If Android has turned off the sound of timer-end, the screen no longer says so. Before K20 it did.
- The new widget test asserts this ("nothing is said of a channel, also one that Android silenced": settings_phone_sections_test.dart, round K20 test).
- No alert is changed, but a K19 warning is lost in this state. Recommended: still read and show the state of timer-end, the channel of every new alert, while showing no choice as chosen. This needs no new text.
- Also, the doc comment of timerEndReadFailed (timer_end_choice.dart:148-156) and cell-reminders.md section 7 say "no one of the three choices is then the one that applies to every alert". That is false when nothing was adopted on another channel: then soundAndVibration applies to every alert. Say "may apply".
S4. The pass runs its lookup inside the queue of calls.
- A scheduleEnd asked at the start can wait behind it for up to defaultRunLookupLimit (2 s) plus active() and pending().
- This adds no input or output on the alert path itself, only a wait, once per process.
- Recommended: say it in the doc comment of cancelAlertsOfClosedRuns. Or do the lookup before entering the queue, and read active and pending inside it.
S5. Still standing and not touched, as the report says:
- K19 S5 (importanceLowered for "unspecified", not sourced) and K19 S7.
- Corrections review S6: a partial RunTimersNotSaved leaves the alerts of the timers it stopped pending. This process asked for those keys, so neither the join nor the new pass cancels them. They can ring for timers that were stopped. The fix is in lib/ui/run_closing.
- The ARB description of closingNotSavedTimersStopped (corrections-2 S-c, second half).
- The re-scroll of SeenOutcomeNotice.initState when a refused box is built again, which the implementer found (lib/ui/cells/cell_parts.dart).
S6. A detail: commit 65df3cd's message still says "far above the button at 200%". The final test (23c8359) types just above the button, and that version is the one that holds F3.

WHICH KEPT POINTS STILL STOOD (lens 1)
I checked three of the "already corrected" points by planting their fault again:
- K19 S1: `_keptChannelsStay` without `_chosen == null`. Caught, 1 case of timer_end_choice_failed_read_test.
- 1c S2: the `keptStays &&` guard of the exemption removed (timer_alerts_wiring.dart:954). Caught, 2 cases.
- Corrections S1 (TX686 sticky): abort_cancel_test.dart:300 and :308 assert TX686 at the first and the second failure.
All three are corrected. The implementer's list of points still standing matches the code where I looked: run_join.dart:152-165 (S3 comment), timer_alerts_wiring.dart:29 import moved (S5), `now: clock.call` at timer_alerts_wiring_test.dart:1321 (S7), and the citations 2412/2431 to 2486 and 1382 to 1437.

MY PROBES (letter (a): a probe file over the real wiring; each case for swipe and force-stop)
- P1, run 18 in progress, its alerts 20 min and 12 s ahead: the pass wrote nothing, the pending list and the cell reminder were unchanged, nothing was logged, and each alert rang once at its moment.
- P1b, run 18 in progress, its alerts 3 s and 9 min ahead:
  - The pass wrote nothing in both cases.
  - Swipe: each alert rang once.
  - Force-stop: the 3 s alert did not ring without a join. That is the known limit of the start's 10 s margin (D111 (a), D112 (c)), not the pass. The pass made no call that writes.
- P2, a stale alert of a stopped timer of the run in progress (slot 8, timer/18): left by the pass. Covered inside P1b, where slot 8 belongs to run 18. That alert is the join's job.
- P3, closed run 17 on slot 4 and run 18 in progress on slot 5, then run 18 starts its timer on step 4 (the same key):
  - The pass cancelled only key 4.
  - The new alert of key 4 rang once and opened timer/18.
  - Slot 5 rang once, also after the force-stop, because the start sets it again.
- P5, payloads `timer/` and `timer/x`:
  - With a run in progress: nothing cancelled.
  - With no run in progress: only `timer/` cancelled. `timer/x` and the cell reminder were left.
- P7: the run lookup throws, hangs, or is slower than its limit (100 ms against 20 ms); the opening of the data throws or hangs. In every case no write, the same pending list, and a scheduleEnd asked afterwards still went through in under 3 s (the queue was not blocked).
- P8: active() or pending() throws. No write; the alert stays.
- The startApplication test of the round (timer_alerts_wiring_test.dart, "As startApplication wires them (round K20)") runs the pass on the real database through followTheForeground.

LETTER (b)
Kept vibrationOnly or soundOnly, swipe or force-stop, with each of the permission ask, the exact-alarm settings, the exact alarms refused then given back, and the notifications refused then given back (the implementer's tests, which pass), plus the read that throws (my probe):
- The next join sends "cancel K, scheduleExact K" on the kept channel.
- A further join sends nothing.
- The alert rings once, on the kept channel.
- A new alert goes on timer-end.
- A timer started again at another moment goes on the channel in force.
On the settings screen, after a failed read, no radio is selected and no silence line is shown (see S3). After a choice, that choice is selected.

FAULTS: WHICH TEST CAUGHT EACH (each planted alone in my copy, then the file restored from the checkout)
Faults of the reviews (lens 4):
- K18 F2, TimerReached(recorded: true) not kept: run_join_kept_slots_test, 2 cases fail.
- K18 F6, the stale cancel only while a timer runs: run_join_alert_left_test, 1 case.
- Corrections-2 FE: outcomes_test, the "Run again" test fails.
- Corrections-2 FC: abort_cancel_test, "the run read OPENED ... and GONE".
- K19b F3: refusal_in_view_test, 3 cases.
- Not planted again: F1 and F4b. The type of outcomeOf changed, so I trusted the implementer's runs.
My own faults (lens 6):
- M1, the shade guard of the pass removed: caught by NONE (S2).
- M2, `timer/` always cancelled: closed_runs_test, 2 cases, plus my probes.
- M3, the adopted channel used at any moment: timer_end_choice_new_process_test, 4 cases, and failed_read_test "started AGAIN".
- M4, the adopted channel lost when a phone read throws: caught by NONE of the repository's tests, only by my probe (S1).
- M5, the "no choice shown" flag never cleared by a choice: phone_settings_view_model_test, 1 case, and settings_phone_sections_test, 1 case.
- M6, a throwing cancel always unprotects the key: closed_runs_test, "a request ... that SET its alert keeps it protected".
- M7, the pass ignores the keys this process asked for: closed_runs_test, "a key that THIS process asked for".

DIFF OF THE TESTS (lens 5)
No assertion was removed or weakened. The only changes to old test lines are:
- outcomes_test _startInQueue: an optional `button` parameter whose default is the old key;
- refusal_in_view_test: two stale comment lines removed, a putBack row and `_buttonInView` added;
- phone_settings_view_model_test: a new double member and one added assertion;
- timer_alerts_wiring_test: `now: clock.call` added.
Every hunk of lib/ and docs/ belongs to a letter: (a) the wiring pass and P5b; (b) _adoptedAt, timerEndReadFailed and the view model and screen; (c) stale_timer_alerts.dart and run_join; (d) the citations, the comments, the two Shown lines, cell-reminders.md and shell-settings.md. Letter (e) is reported only.
I spot-checked the citations of (e): judge_run.dart:277, rules.md:225, abort_dialog.dart:183-186 and the line 92 quote match. The implementer cites "part_texts.dart:145"; the file is lib/ui/run/parts/part_texts.dart:145.

NOT SOURCED
- How long the data takes to open on his phone. A closed run's alarm that the start set again rings if it falls before the pass.
- Whether Android can fire the alarm between the pass's pending() and its cancel (the K18 S8 race).
- What USAGE_NOTIFICATION does to the vibration-only channel (unchanged).

FOR THE DEVICE TESTER
1. Start a timer, then complete or abort the checklist and force-stop the app before the alerts are taken off. `dumpsys alarm` shows the alarm. Reopen the app more than 10 s before the old end. The alarm of that key is gone after the start, with no touch, and nothing rings at the old end.
2. The same with a second run in progress whose timer runs: its alarm stays and rings once at its end, on its channel.
3. The same as 1 with no run in progress at all.
4. A normal start: the settings screen shows the choice selected, and the silence lines as before.
5. The K18 cases and one end of a timer on each of the three choices, again on the new package.

WHAT I DID NOT REVIEW
- The new L1 to L4 tests of refusal_in_view_test, line by line (I planted F3 only).
- The body of the S-a test beyond its fault.
- Anything on a device.
My copy and its probes are deleted. My scratch keeps only check.log.

QUESTIONS FOR ARNAUD
None.
