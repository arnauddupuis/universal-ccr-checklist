# Round K21: review

Saved by the main session on 2026-12-24 from the result of the run wf_6d06fc56-7f4, whole. Commit read: c3cf130 (branch trip-k21). Verdict: merge.

---

FIRST: SENTENCES THAT THE CODE PROVED FALSE
1. From the brief, letter (a): "the texts TX607 and TX686 ... say which one is shown in that case and why it is true". Neither text is shown. When one save fails after others succeeded, both closing paths show TX611 closingTimersNotSaved, "The timers could not be saved, so nothing was closed. Try again.":
   - the abort dialog: lib/ui/run_closing/abort_dialog.dart, the `on RunTimersNotSaved` branch, about line 189;
   - the big button: lib/ui/run_closing/complete_button.dart, about lines 138-142.
   Neither TX607 nor TX686 would be true here: TX607 says "Nothing changed", and TX686 says "The timers that were running are stopped". The implementer stopped on this point as the brief asked, and changed no text. I confirmed this in the code.
2. The Shown line of TX611 in docs/content/app-texts.md ("nothing is opened or written") is false in this case. The time held of each timer whose save succeeded IS written: my probes saw it in the database.
3. The first part of TX611, "The timers could not be saved", is only partly true here. It is true of the timer whose save failed; the others were saved and stopped. The main session owns the sheet and should decide this. It is not a new defect: before K21 the same text was shown in the same case.

VERDICT: merge.

TOOLS/CHECK.SH
- Run once, first, in my own detached checkout /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_6d06fc56-7f4-2 at c3cf130. It ran in the background with TMPDIR set to my scratch folder.
- Last lines:
  - "06:53 +8711 ~1: All tests passed!"
  - "test report: 281 suites, 1 skipped test(s), 1 allowed"
  - "coverage: 20469 of 21071 lines = 97.14% (minimum 85%), 202 files under lib/, 8 excluded"
  - integration: "02:48 +10: All tests passed!", "PASS"
  - exit 0.
- git status --short: empty before, and empty after.
- python3 -I tools/gate.py M6: "M6: 11 requirements, 0 not proven".
- python3 -I tools/gate.py M5: "M5: 27 requirements, 1 not proven" (CHK-32). The same gap was there before this round; this round did not cause it.
- The diff touches nothing under input_data/, docs/content/, lib/l10n/ or REQUIREMENTS.md.

MUST BE CORRECTED BEFORE THE MERGE
None.

SHOULD BE CORRECTED (LATER)
S1. stoppedSlots counts every timer whose save succeeded, including one that had passed its end.
- Where: lib/ui/run/run_join.dart, beforeClosing, lines 214-229.
- What it includes: `stepTimersAtClosing` (lib/rules/timer_model.dart, lines 599-632) also writes a timer past its end whose end is not yet recorded (held = its duration) and a timer kept going (held above its duration). keptSlots and D108 (c) keep the alert of such a timer ("a timer that ENDED keeps its alert ... a cancel would lose it", cell-reminders.md section 7). K21 cancels it through cancelStoppedTimerAlerts. That can take a notification that has rung out of the shade, or cancel an alert that is late, while the checklist stays in progress.
- How often it can happen: my probe P5 shows that the run screen writes the end at once (_writeEnd), and beforeClosing waits for the queue first. So the window is under one tick for a timer that is not kept going. For a timer kept going, the Stop does the same cancel (timed_step_part.dart, line 493).
- Fix: put into stoppedSlots only the timers stopped before their end (the written held is below the duration of the TimedRow), the opposite of `_mayStillRing`. Add a test in which a timer kept going, or one just past its end, is saved and another save fails.
S2. TX611 in the partial case: see "FIRST" above. The Shown line is false and the first part of the text is only partly true. The main session decides; this needs a change to the sheet.
S3. After a partial failure, a later touch of the same abort dialog can fail for another reason (beforeClosing throws a read error, or the abort write fails before beforeClosing has stopped anything). The dialog then says TX607, "Nothing changed", but the earlier touch stopped and saved timers. `_timersStopped` is never set in the RunTimersNotSaved branch (abort_dialog.dart, about line 189). The implementer reported this; it was already so before K21.
- Fix: set `_timersStopped` when error.stoppedSlots is not empty. TX686 would then be said, but TX686 is not true either while a timer still runs, so this also needs a decision on the sheet.
S4. No test covers the path in SeenOutcomeNotice.initState, a box built for the first time with an outcome that has not yet been brought into view. My fault G4 removed it, and all of test/ui/cells still passes. This gap is older than K21, but K21 changed that path.
- Fix: a test in which the write ends while the box is not built (the list scrolled away), then the box is built: it is brought into view once.
S5. Still open, as the brief says: the K20 review's S4 (the doc comment of the pass that waits in the queue), K19 S5 and S7, the ARB description of closingNotSavedTimersStopped, FU11.

LENS (1): THE POINTS CHECKED IN THE CODE
Every point the implementer said still stood at 34e1559 matches the diff:
- the RunTimersNotSaved branches cancelled nothing;
- readSilence returned early;
- the `clears` map had 4 entries;
- the shade guard at timer_alerts_wiring.dart:723 had no test;
- the initState of the box brought it into view every time it was built.
The cancel dialog calls no beforeClosing (cancel_dialog.dart: cancelTimerAlerts at line 105 only), so it has no partial path.

MY PROBES (the real database seeded from the shipped files, the real StartedTimerAlerts over FakeNotifications, a controlled clock for the phone; each probe built on closing_partial_save_test.dart). All passed (exit 0):
- P1, abort with three timers (R35, R37, R46), one probe for each failing set {R35}, {R37}, {R46}, {R35, R46} and {all three}. For each:
  - only the saved timers get "cancel <key>", in slot order, and nothing for the others;
  - the run stays in progress;
  - each saved timer has its time held, written once;
  - after "Back to the checklist" and a return to the front (the join runs again), nothing more reaches the phone and pending is unchanged;
  - each failing timer rings exactly once at its end, and each saved one never;
  - with all three failing, nothing is cancelled.
- P2, abort with R37 failing, then touched again with success:
  - aborted;
  - R35 and R46 keep the records from the first touch;
  - one more cancel, for R37 only;
  - nothing pending, and nothing rings.
- P3, the big button with R35 failing:
  - the first try sends a cancel for R37 and R46 only, and R35 stays pending;
  - the retry opens the final confirmation, with nothing pending and nothing ringing.
- P4, letter (b): the settings after a failed read, for each state of timer-end. Vibration off, both off, importance lowered, and sound off with importance low each show exactly the K19 lines. An unchanged channel and a channel not created show nothing. A silenced vibration-only channel is never what is said. Choosing "sound and vibration" keeps the line.
- P5, R35 past its end (it rang, and is in the shade) and R46's save failing: the screen had already written R35's end, so the closing did not write it again. Only R37 was cancelled, and R35 stayed in the shade. So S1 is a narrow window, not a common path.

LENS (5): THE DIFF HUNK BY HUNK
Every hunk belongs to a letter:
- (a): run_join.dart, abort_dialog.dart, closing_texts.dart, complete_button.dart, closing_partial_save_test.dart, run_join_test.dart (one assertion added), cell-reminders.md (the partial-closing paragraph).
- (b): phone_settings_view_model.dart, settings_screen.dart (a comment), timer_end_choice.dart (a comment), both settings tests, shell-settings.md, the cell-reminders.md "settings screen" paragraph.
- (c): timer_alerts_closed_runs_test.dart (new test), timer_end_choice_failed_read_test.dart (a fifth `clears` entry), the cell-reminders.md sentences.
- (d): cell_parts.dart, refusal_in_view_test.dart (a new group).
Only two existing tests changed their assertions: the K20 settings tests. They are reversed exactly as S3 of the K20 review asked, and the assertions after the choice are kept or added. No test was removed and no assertion was weakened. The K19 and K20 refusal tests are unchanged.

LENS (6): FAULTS I PLANTED (one at a time, in my copy, each restored after its run)
- G1, the cancelStoppedTimerAlerts call removed from the big button: caught by the big-button test of closing_partial_save_test.
- G2, every write's slot put into stoppedSlots, the failed ones included: caught by 3 run_join_test cases and all 3 closing_partial_save tests.
- G3, the wrong default channel read after a failed read (soundOnly): caught by the 2 K21 view-model tests and the K20/K21 widget test.
- G4, the bring-into-view removed from initState: caught by NONE (S4).
- G5, the implementer's F6 planted again, the shade guard removed: caught by the new shade test, after a swipe and after a force-stop.
- G6, the implementer's F5 planted again, `_adoptedAt.clear()` in the catch of `_read`: caught by the 4 new THREW cases.
- G7, the implementer's F4 planted again, the Expando check removed: caught by 4 cases of the new 412x915 group (delete, put back, change, new cell).

NOT SOURCED
- Whether the plugin's cancel removes a notification already in the shade on Android 16. The code relies on the same cancel as the Stop of a timer.
- How long the data takes to open on his phone.
- The K18 S8 race, an alarm firing between pending() and cancel.

FOR THE DEVICE TESTER
1. With two timers running, abort normally and complete normally: afterwards `dumpsys alarm` shows no timer alarm, and nothing rings. The partial failure itself cannot be forced without a fault build.
2. Settings:
   - Normal start: the choice is selected, with the K19 lines.
   - Turn off the sound of the channel "timer-end" in Android, then choose "Sound and vibration": the sound-off line shows.
   - The state after a failed read cannot be forced on a device.
3. The screens of a cell, at the largest text size, on "Delete the cell", "Put the cell back", the change of a cell and the form of a new cell: give the refusal, scroll to the top, then scroll down slowly with a finger. The list follows the finger and never jumps to the box. A new refusal is still brought into view.
4. The K20 cases still to be run with the next package.

WHAT I DID NOT REVIEW
- Nothing was run on a device.
- I did not re-run all of the implementer's faults: I re-ran F4, F5 and F6.
- I did not read the integration tests beyond their pass.

Questions for Arnaud: none.

My scratch copy is deleted. The logs stay in /home/arnaud/.claude/jobs/1e84495a/tmp/rv-trip-k21 (check.log, probe1.log, probe2.log, fault_G1.log to fault_G7.log).
