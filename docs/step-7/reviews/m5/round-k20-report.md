# Round K20: report of the implementer

Saved by the main session on 2026-12-24 from the result of the run wf_50274096-ac6, whole. Branch trip-k20, dfdad6b..cf2c682, check exit 0.

## Texts or blocks changed

- docs/content/app-texts.md TX686, Shown line only. Before: '... (also when the checklist could not be read just before they were stopped); said again ...'. After: '... (also when the checklist could not be read just before they were stopped, or could not be read or was no longer found just after: what was stopped is then not known, and the alerts are taken off all the same); said again ...'
- docs/content/app-texts.md TX662, Shown line only. Before: '... in the notification settings of Android for the application, given in the language the application shows; the channel of the choice ...'. After: '... in the notification settings of Android for the application, given when the channel is created, at the first alert on it, in the language the application shows then; a channel that already exists keeps the name it was created with (the plugin of the notifications creates a channel only when it does not exist; seen on a device: a French phone kept the English words, docs/step-7/trip-release-package-17.md, a36); the channel of the choice ...'
- docs/step-7/views/app-texts.view.md: regenerated with tools/content/sheet.py view (the same two rows). No Text line, no ARB string and nothing a diver reads changed; no block added.

---

Round K20 is done: every letter (a) to (d) is built and tested, and (e) is reported. tools/check.sh exits 0 on the last commit cf2c682 with a clean tree (8696 tests).

KEPT POINTS: WHICH STILL STOOD AT dfdad6b
K18 review:
- S1 (no unit test of keptSlots): still stood. No test named keptSlots. Done.
- S2 (no join test of a cancel while no timer runs): still stood. Done.
- S3 (dead branch): still stood at run_join.dart:152-157. Done by a comment.
- S4 (a wrapper loses the cancel): still stood at run_join.dart:127. Done by a startApplication test.
- S5 (the start-up imports a screen file): still stood at timer_alerts_wiring.dart:29. Done.
- S6 (stale alerts left): still stood. The closed-run case and probe P5b are fixed.
  - Still left and not touched: an alert of no known run while a run is in progress (by design), and a key both pending and in the shade.
- S7 (six tests dated against 2030): still stood. timer_alerts_wiring_test.dart:1307 had no `now:`. Done.
- S8: no change asked.
Settings review 1c:
- S1: already corrected by K19 (keptTimerEndChoice).
- S2: already corrected by K19 (the two guard tests in timer_end_choice_failed_read_test.dart).
- S3: not in this round (the 3 s case).
- S4 (comment incomplete): still stood at timer_alerts_wiring.dart:136-139 and cell-reminders.md:196. Done.
- S5: K19 decided it.
K19 review:
- S1: already corrected by K19b.
- S2: still stood (_held.clear at timer_alerts_wiring.dart:664, 668, 969, 987). Done.
- S3: not in this round.
- S4: still stood (phone_settings_view_model.dart:125). Done.
- S5 (importanceLowered for "unspecified"): still stands. It is not sourced and not touched.
- S6 (1436 should be 1437): still stood at cell-reminders.md:193. Done.
- S7 (start_up.dart tested by a regular expression): still stands and was not touched. The new startApplication test of (a) now also holds the wiring by behaviour.
K19b review:
- L1 to L4: all still stood. Done.
- L5: a device look. Not code.
- L6: still stood at plugin_notifications.dart:619, notifications.dart:250, timer_end_choice.dart:82 and cell-reminders.md:193 and :198. Done.
- L7: the stale test comment is done. The doc line over 80 columns in lib/ui/cells/cell_parts.dart is not my file and was not touched.
Corrections review:
- S1, S2, S3 and S4: already corrected by the corrections-2 round.
- S5: letter (e), below.
- S6 (a partial RunTimersNotSaved leaves the stopped timers' alerts pending): still stands. It is in lib/ui/run_closing, not my file. See "For the main session".
Corrections-2 review:
- S-a and S-b: still stood. Done.
- S-c: the TX686 Shown line is done. The ARB description of closingNotSavedTimersStopped is in lib/l10n, not my file, and was not done.
- S-d: the TX662 Shown line is done.
- S-e: points to S5 and S6 above.

A SENTENCE THE CODE PROVED FALSE
- The K19b review L4 asked for a typing test with the field "far above the button". Built that way, the review's fault F3 is caught by no test: I ran it, exit 0, 90 tests passed. The box that far below is no longer built, so it cannot scroll.
- The test that holds the fault puts the box just below the view, still built, and types in the date of manufacture just above the button. With F3 it fails 3 cases.
- While doing this I found a jump the reviews did not name. A refused box that leaves the built part of the list and is built again, by scrolling to the top and back down, is brought into view again (cell_parts.dart, SeenOutcomeNotice.initState). On 412x915 at 200%, scrolling down from the top jumped to the box. This is in lib/ui/cells, not my file, and was not touched.

TOOLS/CHECK.SH
- First run, on dfdad6b before any edit: "06:49 +8621 ~1: All tests passed!", "coverage: 20391 of 20994 lines = 97.13%", integration "02:49 +10: All tests passed!", "PASS", exit 0.
- Two intermediate runs failed and were fixed by new commits:
  - an analyze lint (curly braces), fixed by 31613ca;
  - the coverage gate: "not in the coverage report ... lib/ui/common/stale_timer_alerts.dart". It was fixed by cf2c682, which moves the join's type test into the seam as a function. tools/coverage-exclusions.txt is not edited (main session only).
- Last run, on cf2c682: "06:41 +8696 ~1: All tests passed!", "test report: 280 suites, 1 skipped test(s), 1 allowed", "coverage: 20447 of 21051 lines = 97.13% (minimum 85%), 202 files under lib/, 8 excluded", integration "02:04 +10: All tests passed!", "PASS", exit 0.
- python3 -I tools/gate.py M6: "M6: 11 requirements, 0 not proven".

WORKTREE AND COMMITS
- Worktree /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_50274096-ac6-1, branch trip-k20, started on dfdad6b.
- Commits, in order: d816333, 854e9b2, e66246a, 230f1a0, baae494, 826aa11, 65df3cd, c598c8d, 23c8359, 31613ca, cf2c682.
- git status --short: empty.

GIT_OPTIONAL_LOCKS=0 git diff --stat dfdad6b HEAD (taken on 23c8359; the last two commits change only refusal_in_view_test.dart, run_join.dart and stale_timer_alerts.dart, and the totals on cf2c682 are "22 files changed, 1541 insertions(+), 56 deletions(-)"):
 docs/content/app-texts.md | 4 +-
 docs/step-7/cell-reminders.md | 9 +-
 docs/step-7/shell-settings.md | 2 +-
 docs/step-7/views/app-texts.view.md | 4 +-
 lib/data/settings/timer_end_choice.dart | 12 +-
 lib/platform/notifications/notifications.dart | 2 +-
 lib/platform/notifications/plugin_notifications.dart | 2 +-
 lib/startup/timer_alerts_wiring.dart | 203 +++++++++-
 lib/ui/common/stale_timer_alerts.dart | 42 ++
 lib/ui/run/run_join.dart | 30 +-
 lib/ui/settings/phone_settings_view_model.dart | 25 ++
 lib/ui/settings/settings_screen.dart | 4 +-
 test/completion/outcomes_test.dart | 112 +++++-
 test/startup/timer_alerts_closed_runs_test.dart | 436 +++++++++
 test/startup/timer_alerts_wiring_test.dart | 80 ++++
 test/startup/timer_end_choice_failed_read_test.dart | 104 +++++
 test/ui/cells/refusal_in_view_test.dart | 140 ++++++-
 test/ui/run/run_join_alert_left_test.dart | 53 +++
 test/ui/run/run_join_kept_slots_test.dart | 163 ++++++++
 test/ui/run_closing/abort_cancel_test.dart | 38 ++
 test/ui/settings/phone_settings_view_model_test.dart | 47 +++
 test/ui/settings/settings_phone_sections_test.dart | 61 +++
 22 files changed, 1520 insertions(+), 53 deletions(-)

FAULTS
They were planted one at a time in a copy at /home/arnaud/.claude/jobs/1e84495a/tmp/trip-k20/copy, which is now deleted. Each was restored after its run. The output is in faults.out in the scratch folder.
- a1, the pass cancels an alert of the run in progress (`return run != null`): exit 1. timer_alerts_closed_runs_test fails 2 cases ("The run 17 closed ...", swipe and force-stop).
- a2, the pass takes posted notifications out of the shade (the shade keys added to its cancel list): exit 1. 4 cases fail ("The run 17 closed" and "No run in progress", each for a swipe and a force-stop).
- a3, the pass removed (it returns at once): exit 1. 6 cases of timer_alerts_closed_runs_test fail, and the startApplication test "As startApplication wires them (round K20)" fails.
- a4, `timer/` cancelled while a run is in progress: exit 1, 2 cases fail.
- a5, the protection of the key kept after a cancel that threw: exit 1. "The review of K18, S6, probe P5b" fails.
- b1, the adopted channel lost at a permission ask (`_adoptedAt.clear()` in askNotifications): exit 1. 4 cases of timer_end_choice_failed_read_test fail ("... the permission of the notifications asked ...", for vibrationOnly and soundOnly, swipe and force-stop).
- b2, the settings show the default after a failed read (`groupValue: model.timerEnd`): exit 1. settings_phone_sections_test "round K20 (the review of round K19, S4)" fails.
- The K18 review's F2 (TimerReached(recorded: true) not kept): exit 1. run_join_kept_slots_test fails 2 ("reached, its end WRITTEN" and "kept going").
- The K18 review's F6 (cancelStale only while a timer runs): exit 1. run_join_alert_left_test "... NO timer of the run running any more ..." fails.
- The K18 review's S4 (the route gives the run screen a wrapper of the alerts): exit 1. The startApplication test of round K20 fails.
- The corrections-2 review's FE (only a timer never started counts): exit 1. outcomes_test 'A "Run again" of a timer stopped ...' fails.
- The corrections-2 review's FA (later.failed removed): exit 1. abort_cancel_test "the run read UNREADABLE before the stop ..." fails.
- The corrections-2 review's FC (`if (now == null) return false`): exit 1. abort_cancel_test "the run read OPENED ... and GONE ..." fails.
- The K19b review's F1 (a new record on every build): exit 1. 7 of the new L1 cases fail ("refused, then ... the data changed under the screen ...").
- The K19b review's F3 (empty box scrolled to):
  - on the first version of the L4 test: exit 0, caught by none (see "A sentence the code proved false");
  - on the corrected test (23c8359): exit 1, 3 cases fail.
- The K19b review's F4b (putBack outcome null): exit 1, 9 cases fail, the new repeat cases among them.
- S7: with the fixture date moved to 2020 the six tests pass; with `now: clock.call` also removed, "+0 -6: Some tests failed".

EACH LETTER
(a) Done (e66246a). The test file is test/startup/timer_alerts_closed_runs_test.dart, plus one startApplication test in timer_alerts_wiring_test.dart.
- StartedTimerAlerts.cancelAlertsOfClosedRuns is started once by followTheForeground. It waits for the data to open outside the queue of calls, then runs in the queue.
- It cancels each pending timer alert of a run that is not the run in progress. An alert of no known run (`timer/`) is cancelled only when no run is in progress.
- Why that loses nothing a diver needs: a timer alert belongs to a timer of the run in progress, and one run is in progress at a time (TimerAlert.slot doc, timer_alerts.dart:119-126). With no run in progress, no end is to come. While a run is in progress, such an alert is left.
- It never touches an alert of the run in progress, adopted or not. It never touches the shade, a key this process asked for, or a cell reminder.
- A lookup that fails or takes too long cancels nothing, with one warning.
- The case "a key this process asked for whose cancel threw" (probe P5b): a request whose cancel throws now gives back the previous protection of the key. The join then cancels the old entry when its slot is not kept.

What reaches the phone at the start, call by call:
- A closed run's alert pending: start, setAgainAtStart, isPermitted, canScheduleExact (the first refresh), then active, pending, cancel <key>.
- No run in progress: the same reads, then a cancel for each pending timer alert, `timer/` included.
- Nothing to cancel: the same reads and no write.
- The lookup fails: start, setAgainAtStart, the refresh reads, then nothing.

(b) Done.
- 230f1a0: the adopted channel is kept through the four ways of forgetting (a permission ask, the exact-alarm settings, a refused permission read, a failed read). The next join sets the alert again (cancel, then schedule) on the channel it was kept on, never on timer-end. A timer started again, or with other words, goes on the channel in force, as before. Tested for vibrationOnly and soundOnly × swipe and force-stop × the four ways.
- baae494 (S4): after a failed read with no choice given since, the settings screen shows NO choice as chosen and reads no channel. It uses the new TimerEndChoiceFollower.timerEndReadFailed. Once he chooses, the choice is shown. No text changed.

(c) Done.
- K18 S7: d816333.
- K18 S1, S2, S3 and S5: 854e9b2 and cf2c682.
- K18 S4: e66246a.
- Corrections-2 S-a and S-b: 826aa11.
- K19b L1 to L4: 65df3cd, 23c8359 and 31613ca.

(d) Done (c598c8d). The two Shown lines (see texts_changed) and the plugin line citations (2412 to 2486, 2431 to 2486, 1382 to 1437). The 1c S4 comment and the stale test comment are corrected. cell-reminders.md section 7 and shell-settings.md now say what K20 built.

EXISTING TESTS CHANGED IN THEIR LINES, WITH THE REASON
- timer_alerts_wiring_test.dart: `now: clock.call,` added (S7).
- phone_settings_view_model_test.dart:
  - its double `_Alerts` gains `bool timerEndReadFailed = false` (a new member of the interface);
  - the test "the read of the ALERTS failed ..." gains the setup line `alerts.timerEndReadFailed = true;` and one assertion. Its existing assertions are unchanged.
- refusal_in_view_test.dart: the two stale comment lines removed (L7); a putBack row added to _repeatCases (L2); `_buttonInView` added to the repeat test (L3).
- outcomes_test.dart: `_startInQueue` gains an optional `button` parameter whose default keeps the old calls the same.
- No assertion was weakened, no test was removed, and no test of K14 to K19 was changed beyond these lines.

FOR THE MAIN SESSION (letter (e), nothing changed)
- What the diver sees: after a failed abort, beforeClosing has saved a time held below the duration for each timer that was running (run_join.dart:185-213, stepTimersAtClosing; timer_model.dart:572). The dialog says TX686 (abort_dialog.dart:183 and 201-208). Back on the checklist, the timed row shows the warning "The test was stopped before its duration." (timerStoppedEarly, part_texts.dart:145; runWarningTimedTestStopped, run_texts.dart:169), at the level the rules give. The first review's probe B saw "Critical warning:" on R35.
- The judgement is judge_run.dart:277 and 379-400 (_judgeHeld, cause timedTestStopped, level GR10, or GR11 for a positive or negative check; rules.md line 225).
- What the record holds if he then completes: the time held saved by the abort and a timedTestStopped warning row for that step, at that level, as for any timer stopped early (REQUIREMENTS.md line 92: "A timed test stopped before its duration is recorded and is a warning"; database_runs_repository.dart:1359).
- Unless he runs the test again: "Run again" overwrites the time held (timer_model.dart:415).
- It may be a question for Arnaud: a test stopped by the application during a failed abort is recorded as stopped before its duration.
- Also still open: corrections review S6. When one save of beforeClosing fails (RunTimersNotSaved), the timers whose save succeeded are stopped and the dialog takes no alert off (abort_dialog.dart:184-186). Since this process asked for those keys, the join leaves them too, so their alerts can ring for stopped timers. The fix is in lib/ui/run_closing.

NOT SOURCED
- How long the data takes to open on his phone. A closed run's alarm that the start set again more than 10 s ahead rings if the opening takes longer than that.
- Whether Android lets the receiver run between pending() and cancel (the K18 review's S8 race applies to the new pass too).
- What USAGE_NOTIFICATION does to the vibration-only channel (unchanged).

FOR THE DEVICE TESTER
1. Start a timer, complete or abort the checklist, and force-stop the app before the alerts are taken off. A dumpsys alarm should show the timer alarm still there. Reopen more than 10 s before the old end: dumpsys shows no alarm for that key after the start, before any touch, and nothing rings.
2. The same with a run in progress whose timer is running: its alarm is untouched and rings once.
3. "Vibration only" kept and a read failure cannot be forced on a device without root, so case (b) stays on the tests.
4. The settings screen with a normal start: one choice is selected, as before.

DECISIONS TAKEN (D20)
- Only pending entries are cancelled. `timer/` is cancelled only with no run in progress. The pass runs once per process, from followTheForeground.
- The adopted channel is kept as a separate memory that the four forgetting ways do not clear.
- After a failed read, the settings screen shows no choice selected rather than a new sentence: the smallest true thing.
- StaleTimerAlerts got a file of its own in lib/ui/common, with the function cancelStaleTimerAlerts. It is not in the timer_alerts.dart seam, and run_join re-exports it.
- L4 is tested with the field just above the button, so that its fault is caught.

WHAT I DID NOT DO
- The ARB description of closingNotSavedTimersStopped (lib/l10n).
- The cell_parts.dart line over 80 columns, and the re-scroll when the box is built again (lib/ui/cells).
- Corrections review S6 (lib/ui/run_closing).
- K19 S5 and S7.
- Nothing built, nothing run on a device.
- Some of my local flutter and python test runs went without TMPDIR, so their tests made temp folders under /tmp. The tests deleted them; I checked three, and they were gone.

Changes needed in shared files: none.

Questions for Arnaud: none.
