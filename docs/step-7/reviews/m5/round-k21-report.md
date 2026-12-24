# Round K21: report of the implementer

Saved by the main session on 2026-12-24 from the result of the run wf_6d06fc56-7f4, whole. Branch trip-k21, 34e1559..c3cf130, check exit 0.

---

ROUND K21: all four letters (a) to (d) are built, tested and committed. tools/check.sh exits 0 on the last commit, c3cf130, with a clean tree. All six planted faults were caught.

THE CODE PROVED A SENTENCE OF THE BRIEF FALSE (first, for the main session)
- The brief says, for letter (a): "the texts TX607 and TX686 exist: say which one is shown in that case and why it is true".
- Neither is shown when one save fails after others succeeded. The case is RunTimersNotSaved, and both paths show TX611 closingTimersNotSaved: "The timers could not be saved, so nothing was closed. Try again."
  - The abort dialog: lib/ui/run_closing/abort_dialog.dart, the `on RunTimersNotSaved` branch, line 184 at 34e1559.
  - The big button: lib/ui/run_closing/complete_button.dart:136-137 and 183.
- Neither TX607 nor TX686 would be true in that case:
  - TX607 says "Nothing changed", but the first timer is stopped.
  - TX686 says "The timers that were running are stopped", but the second one still runs. TX686 also says "not aborted", which has no meaning on the big button.
- So I stopped on that point. Which text is shown is unchanged (still TX611). No text was changed or added.
- What is true of TX611 in that case:
  - "so nothing was closed" is true: the run stays in progress.
  - "The timers could not be saved" is true of the timer whose save failed. It does not say that another timer was stopped.
  - Its Shown line in docs/content/app-texts.md (TX611: "...nothing is opened or written") is FALSE here: the time held of the first timer IS written. That line is a sheet line, not mine to change. The main session decides.
- One more case found and not changed: after a partial failure, a LATER touch of the same abort dialog may fail for another reason (beforeClosing throws a read error). It then says TX607 "Nothing changed", although the earlier touch stopped the first timer. `_timersStopped` is not set by a partial failure. Neither TX607 nor TX686 is true there either.

TOOLS/CHECK.SH
- First run, on 34e1559 before any edit:
  - "06:52 +8696 ~1: All tests passed!"
  - "test report: 280 suites, 1 skipped test(s), 1 allowed"
  - "coverage: 20448 of 21051 lines = 97.14% (minimum 85%), 202 files under lib/, 8 excluded"
  - integration "02:49 +10: All tests passed!", "PASS", exit 0
- Last run, on c3cf130:
  - "06:42 +8711 ~1: All tests passed!"
  - "test report: 281 suites, 1 skipped test(s), 1 allowed"
  - "coverage: 20469 of 21071 lines = 97.14% (minimum 85%), 202 files under lib/, 8 excluded"
  - integration "02:03 +10: All tests passed!", "PASS", exit 0
- Both runs started in the background with TMPDIR set to my scratch. No file was changed while they ran.
- python3 -I tools/gate.py M6: "M6: 11 requirements, 0 not proven".
- python3 -I tools/gate.py M5: "M5: 27 requirements, 1 not proven" (CHK-32). The K20 review saw the same gap; this round did not cause it.

WORKTREE, BRANCH, COMMITS
- Worktree: /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_6d06fc56-7f4-1
- Branch: trip-k21, started from 34e1559.
- Commits, in order: fd4ddd2 (a), b68cacd (b), 54ab952 (c), 0575fa4 (d), c3cf130 (a, the document).
- git status --short: empty.

GIT_OPTIONAL_LOCKS=0 git diff --stat 34e1559 HEAD
 docs/step-7/cell-reminders.md                      |   7 +-
 docs/step-7/shell-settings.md                      |   2 +-
 lib/data/settings/timer_end_choice.dart            |   9 +-
 lib/ui/cells/cell_parts.dart                       |  37 +-
 lib/ui/run/run_join.dart                           |  35 +-
 lib/ui/run_closing/abort_dialog.dart               |  14 +-
 lib/ui/run_closing/closing_texts.dart              |  27 ++
 lib/ui/run_closing/complete_button.dart            |  10 +-
 lib/ui/settings/phone_settings_view_model.dart     |  55 +--
 lib/ui/settings/settings_screen.dart               |   6 +-
 test/startup/timer_alerts_closed_runs_test.dart    |  55 +++
 .../startup/timer_end_choice_failed_read_test.dart |  12 +
 test/ui/cells/refusal_in_view_test.dart            |  57 +++
 test/ui/run/run_join_test.dart                     |   3 +
 test/ui/run_closing/closing_partial_save_test.dart | 421 +++++++++++++++++++++
 .../settings/phone_settings_view_model_test.dart   |  41 +-
 test/ui/settings/settings_phone_sections_test.dart |  13 +-
 17 files changed, 744 insertions(+), 60 deletions(-)

THE POINTS CHECKED IN THE CODE BEFORE ANY CHANGE (all still stood at 34e1559)
- Corrections review S6:
  - The abort dialog's RunTimersNotSaved branch called `_fail(texts.closingTimersNotSaved)` and cancelled nothing.
  - complete_button.dart:136-137 did the same.
  - The join leaves the key, because `_askedHere` protects it in cancelStale: timer_alerts_wiring.dart:1119.
  - The cancel dialog calls no beforeClosing (cancel_dialog.dart:94-98), so it does not share the path and is not touched.
- K20 review S3: phone_settings_view_model.dart:154-161 returned without reading when `_timerEndNotKnown`. The "no one of the three" sentence was at timer_end_choice.dart:153-155, cell-reminders.md section 7 and shell-settings.md line 39.
- K20 review S1: timer_alerts_wiring.dart:794-798, the catch of `_read`. The `clears` map of timer_end_choice_failed_read_test.dart had 4 entries and none threw.
- K20 review S2: `!inShade.contains(p.key)` at timer_alerts_wiring.dart:723. No test had a key both pending and in the shade.
- K20 report (the jump of the box): cell_parts.dart:364-377, where `_SeenOutcomeNoticeState.initState` brought the box into view at every build.

EACH LETTER
(a) Done: fd4ddd2 (code and tests), c3cf130 (cell-reminders.md section 7).
- Code:
  - `RunTimersNotSaved` (lib/ui/run/run_join.dart) gains `stoppedSlots`: the row numbers of the timers whose save succeeded. It is an optional named parameter with an empty default.
  - `beforeClosing` fills it.
  - New `cancelStoppedTimerAlerts` (closing_texts.dart) calls `TimerAlerts.cancel(slot)` for each slot, sorted. A failure is logged and the next slot is still asked. This is what the Stop of a timer does after its save (timed_step_part.dart:493).
  - The abort dialog and the big button call it in their RunTimersNotSaved branch.
- What the dialog does, and what reaches the phone, in each case:
  - Abort from the menu, R35 and R46 running, the save of R46 failing:
    1. TX18 is touched.
    2. The run is read.
    3. beforeClosing waits for the queue and saves R35 (Saved) and R46 (fails).
    4. RunTimersNotSaved([R46], stoppedSlots {number of R35}).
    5. cancelStoppedTimerAlerts sends ONE phone write: "cancel <key of R35>".
    6. TX611 is shown, the dialog stays open, nothing is aborted.
    7. "Back to the checklist": nothing more reaches the phone.
    - R35's moment comes and nothing rings. R46 rings ONCE at its moment, never before.
  - The same, touched again with the save succeeding:
    1. The read before shows R46 running.
    2. beforeClosing saves R46; `_stopped` is true.
    3. cancelAll: the wiring reads pending and active, then sends "cancel <key of R46>".
    4. The abort is written. No second cancelAll is sent (alertsOff).
    5. The screen of the unit opens.
    - The run is aborted. R35 keeps the ONE time held saved at the first touch. No alert is left and nothing rings.
  - The big button:
    1. The running-timers dialog opens; "Stop the timer and continue" is touched.
    2. beforeClosing, then the same single "cancel <key of R35>".
    3. TX611 under the button; the final confirmation does not open.
    - R46 keeps its alert and rings once.
- Tests: test/ui/run_closing/closing_partial_save_test.dart, 3 tests, FIELD-44 and FIELD-45 quoted.
  - They run on the real database seeded from the shipped files, through the real routes, with the real StartedTimerAlerts over FakeNotifications.
  - run_join_test.dart: one assertion added (stoppedSlots is empty when no save was kept).

(b) Done: b68cacd.
- While `timerEndNotKnown`, the view model reads `silenceOf(soundAndVibration)`, the channel of every new alert (`_silenceChoice`). No choice is shown as chosen, as in K20.
- The existing K19 lines are shown. No new text.
- A choice clears what was said only when the channel read changes.
- The doc comment of `timerEndReadFailed`, the comment of settings_screen.dart, cell-reminders.md section 7 and shell-settings.md now say "may apply", and that the state of timer-end is still read.
- Tests: phone_settings_view_model_test, the K20 test corrected plus one new test (a double with no choice in force: the default channel is read, never the kept one). settings_phone_sections_test, the K20 test corrected: the silenced-sound line IS shown after a failed read, and is gone once "vibration only" is chosen.

(c) Done: 54ab952.
- S1: a fifth entry in `clears`, "a read of the phone that THREW, then read again". RecordingNotifications.afterIsPermitted throws; the reach goes to notAvailable, then back to alertsWhenLocked. This gives 4 new cases (vibrationOnly and soundOnly, swipe and force-stop).
- S2: a new test in timer_alerts_closed_runs_test, for swipe and force-stop.
  - Slot 3 rang (in the shade), then was scheduled again, while the run is closed.
  - The pass cancels only key 1. Key 3 stays pending and in the shade, and rings at its moment.
  - Its comment says the review's point: in that one case the alarm of a closed checklist stays and rings later, which the rule of D108 (c) chose.
- cell-reminders.md: the K20 sentence that called the throwing read tested now names the five ways tested and says that K20 had no test for it; the shade case is described.

(d) Done: 0575fa4.
- `_SeenOutcomeNoticeState` keeps the outcomes already brought into view in a static `Expando` keyed by the identity of the outcome.
- A box built again by a scroll is not brought into view again. A new outcome, that is a new write, still is, as K19 built it. An outcome an Expando cannot hold (null, a number, a string, a boolean, a record) behaves as before.
- Test: refusal_in_view_test.dart, a new group on 412x915 at 200%, one test per screen of _repeatCases:
  1. The refusal is given and its box is in view.
  2. The list jumps to the top; the box is no longer built.
  3. The list scrolls down in steps of 20 px, two frames each. At each step the position is the one asked, the box is built again on the way, and it is whole in view at the end.
- "The removal of a cell" is too short there: the box stays built at the top. That is named as a test fixture and asserted, not skipped.
- Before the fix, the test failed on 4 screens, for example "Expected: <3160.0> Actual: <3673.0> the list jumped" on the delete screen.

FAULTS (planted one at a time in a copy at /home/arnaud/.claude/jobs/1e84495a/tmp/trip-k21/copy, each file restored after its run; the copy is now deleted; the output is in faults.out and faults2.out in the scratch folder)
- F1, the alerts of the stopped timers left after a partial failure (`stoppedSlots` always empty): exit 1. All 3 tests of closing_partial_save_test fail.
- F2, the alert of the timer still running taken off (`cancelAll` in place of `cancel(slot)`): exit 1. The same 3 tests fail.
- F3, the state of the default channel not read after a failed read (the K20 early return put back): exit 1. 3 tests fail:
  - the 2 view-model tests of K21;
  - the settings_phone_sections round K20/K21 test.
- F4, the box brought into view at every build (the Expando check removed): exit 1. 4 K21 cases fail: delete, put back, change of a cell, new cell.
- F5 (the K20 review's M4), `_adoptedAt.clear()` in the catch of `_read`: exit 1. The new THREW cases of timer_end_choice_failed_read_test fail, on "timer-end-vibration-only" and on "timer-end-sound-only".
- F6 (the K20 review's M1), `!inShade.contains(p.key)` removed from the pass: exit 1. The new shade test fails, after a swipe and after a force-stop.

EXISTING TESTS CHANGED IN THEIR LINES, WITH THE REASON
- test/ui/settings/phone_settings_view_model_test.dart, the K20 test "no one choice applies to every alert...":
  - It asserted `m.silence isNull` and `alerts.calls isEmpty` after a failed read. Letter (b) reverses exactly that behaviour, as the K20 review's S3 asked.
  - Now it asserts that the silence of soundAndVibration is read and said.
  - Its title was changed to match.
  - Its assertions after the choice are unchanged.
- test/ui/settings/settings_phone_sections_test.dart, the K20 test:
  - Its title said "nothing is said of a channel, also one that Android silenced", and `expect(_silenced, findsNothing)` became `expect(_silencedText(tester), _en.settingsTimerEndSilencedSound)`. Same reason.
  - One assertion was added after the choice.
- test/ui/run/run_join_test.dart: one assertion added, `stoppedSlots` empty.
- No assertion was weakened and no test was removed. Every other change is a new test or a new entry: the `clears` map, the new group of refusal_in_view_test, the new test of closed_runs.

NOT SOURCED
- How long the data takes to open on his phone (unchanged from K20).
- Whether Android fires an alarm between pending() and cancel (the K18 S8 race).
- What USAGE_NOTIFICATION does to the vibration-only channel.
- That a cancel of the plugin also removes a notification already shown in the shade, for a stopped timer that had already rung before the partial failure: the code relies on the same `cancel` as the Stop of a timer, and that was not read in the plugin for this round.

FOR THE DEVICE TESTER
1. A partial failure of the closing cannot be forced on a device without a fault build, so letter (a) stays on the tests. On a normal abort and on a normal completion with two timers running, `dumpsys alarm` shows no timer alarm afterwards, and nothing rings.
2. Letter (b): the case also needs a failed read, which cannot be forced. On a normal start the settings show the choice selected, with the silence lines as before. Turn off the sound of the channel "timer-end" in Android, choose "Sound and vibration", and the line that the sound is turned off shows.
3. Letter (d): on the screen of a cell at the largest text size:
   1. Touch "Delete the cell" on a cell that recorded checklists point to; the refusal is shown and brought into view.
   2. Scroll to the top, then scroll down slowly with a finger.
   3. The list must follow the finger and never jump to the box.
   Do the same on "Put the cell back", the change of a cell and the form of a new cell.
4. The K20 cases of its report are still to be run on the next package.

DECISIONS TAKEN (D20)
- (a) The closing takes the alerts off, as before (beforeClosing still cancels nothing). The slots travel in RunTimersNotSaved with an empty default, so its existing uses and meaning are unchanged.
- (a) The alerts are taken off one by one with `cancel(slot)`, never `cancelAll`, so that a timer still running keeps its alert.
- (a) The text shown is unchanged (TX611); see the first point.
- (b) While the choice is not known, the channel read is the one of the sound and the vibration, never the one kept or `timerEndInForce`. The interface documents that a new alert goes there.
- (d) The memory of the outcomes brought into view is a static Expando keyed by the outcome object. Each write gives a new outcome (`runWrite`), so K19's "the same refusal twice is brought into view again" still holds, and its tests pass.

WHAT I DID NOT DO
- No text, ARB file, content sheet or REQUIREMENTS.md was touched. The Shown line of TX611 is false in the partial case and is reported above.
- I did not make "Nothing changed" sticky after a partial failure followed by another kind of failure (first point above).
- Not done because the brief puts them outside this round:
  - the K20 review's S4, the comment on the pass waiting in the queue;
  - K19 S5 and S7;
  - the ARB description of closingNotSavedTimersStopped;
  - FU11.
- Nothing was built and nothing was run on a device.
- Changes needed in shared files: none.

QUESTIONS FOR ARNAUD
None. The point about TX611 is for the main session, which owns the sheet.
