# Round K21b: report of the implementer

Saved by the main session on 2026-12-24 from the result of the run wf_12c4e50a-f50, whole. Branch trip-k21b, 62e20de..3a4dd88, check exit 0. New text: TX687, key closingTimersPartlySaved: "The checklist is not closed. The timers whose time could be saved are stopped. At least one timer could not be saved and is still running. Try again."

---

ROUND K21b: letters (a), (b) and (c) are built, tested and committed. tools/check.sh exits 0 on the last commit, 3a4dd88, and the tree is clean.

ONE SENTENCE OF THE BRIEF IS FALSE, AND ONE CHECK RUN HUNG
1. Letter (a) asks for "three timers ... and the save of a fourth failing". The shipped Sidewinder list has only THREE timed rows: R35, R37 and R46 (join_fixtures.dart: "the three timed rows"; assets/checklists/sidewinder.json has three timers).
   - So the phases are covered by two tests of three timers each, on the real database.
   - Test 1: R35 stopped before its end, R37 just past its end with its end not yet written, R46 failing.
   - Test 2: one timer stopped before its end, one kept going, one failing.
   - The kept-going timer is the first row whose file says keepGoing true. In sidewinder.json, R35 has keepGoing false (line 720), and R37 and R46 have true (lines 893 and 962). So in test 2, R37 is kept going, R35 is stopped before its end and R46 fails.
2. The first tools/check.sh on 62e20de, before any edit, HUNG in test/ui/run/sub_steps_test.dart:
   - "TimeoutException after 0:10:00", then "Reentrant call to runAsync() denied" in settleOnData. Each later test of that file also waited 10 minutes.
   - I stopped that run (log: check-first-hung.log). The same file run alone passed: "00:19 +8: All tests passed!".
   - I ran check.sh again on 62e20de with the tree unchanged. That run is the first run reported below, with exit 0.
   - It is a flaky hang that was already there. I did not touch it.

TOOLS/CHECK.SH
- First run, on 62e20de, the second try: "06:44 +8711 ~1: All tests passed!", "test report: 281 suites, 1 skipped test(s), 1 allowed", "coverage: 20469 of 21071 lines = 97.14%", integration "02:49 +10: All tests passed!", PASS, exit 0.
- Last run, on 3a4dd88: "06:48 +8723 ~1: All tests passed!", "test report: 282 suites, 1 skipped test(s), 1 allowed", "coverage: 20490 of 21092 lines = 97.15% (minimum 85%), 202 files under lib/, 8 excluded", integration "02:06 +10: All tests passed!", PASS, exit 0.
- gate.py: "M5: 27 requirements, 1 not proven" (the CHK-32 gap, there before this round) and "M6: 11 requirements, 0 not proven".

WORKTREE AND COMMITS
- Worktree /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_12c4e50a-f50-1, branch trip-k21b, started from 62e20de.
- Commits: 7e763f1 (a), fe53d62 (b), 3a4dd88 (c).
- git status --short: empty.

GIT_OPTIONAL_LOCKS=0 git diff --stat 62e20de HEAD
 docs/content/app-texts.md                          |  11 +-
 docs/step-7/cell-reminders.md                      |   2 +-
 docs/step-7/views/app-texts.view.md                |   3 +-
 lib/l10n/app_de.arb                                |   4 +
 lib/l10n/app_en.arb                                |   4 +
 lib/l10n/app_es.arb                                |   4 +
 lib/l10n/app_fr.arb                                |   4 +
 lib/l10n/app_pl.arb                                |   4 +
 lib/ui/run/run_join.dart                           |  71 +++-
 lib/ui/run_closing/abort_dialog.dart               |  71 +++-
 lib/ui/run_closing/closing_texts.dart              |  17 +-
 lib/ui/run_closing/complete_button.dart            |  26 +-
 test/ui/cells/refusal_in_view_test.dart            |  77 ++++
 test/ui/run/run_join_partial_alerts_test.dart      | 400 +++++++++++++++++++++
 test/ui/run_closing/closing_partial_save_test.dart | 247 ++++++++++++-
 15 files changed, 881 insertions(+), 64 deletions(-)

THE REVIEW'S POINTS, CHECKED IN THE CODE AT 62e20de: ALL STOOD
- S1: run_join.dart lines 222-229 put every slot whose save succeeded into stoppedSlots. A timer past its end gets held = duration, and a timer kept going gets held = time elapsed, from stopTimer (timer_model.dart lines 438-457). keptSlots and _mayStillRing (run_join.dart lines 150-171) keep both.
- S2: both paths showed TX611: abort_dialog.dart line 195, and complete_button.dart lines 143 and 189.
- S3: _timersStopped was never set in the RunTimersNotSaved branch (abort_dialog.dart lines 189-196), so _notSaved (lines 317-319) said TX607.
- S4: SeenOutcomeNotice.initState (cell_parts.dart lines 376-379) had no test.

EACH LETTER
(a) Done, commit 7e763f1.
- beforeClosing puts into stoppedSlots only a timer whose saved held is below the length of its TimedRow (_stoppedBeforeItsEnd, run_join.dart line 247). This is the opposite of _mayStillRing.
- RunTimersNotSaved gains savedStepKeys, an optional parameter with an empty default.
- New file test/ui/run/run_join_partial_alerts_test.dart. It runs the real database, the real StartedTimerAlerts over FakeNotifications, the screen's RunWriteQueue and RunKeepGoing, and a clock the test moves. It calls cancelStoppedTimerAlerts, as both closing paths do. FIELD-44 and FIELD-45 are quoted.
- Test 1:
  - stoppedSlots is {R35};
  - the phone gets exactly ['cancel <R35>'];
  - R37 stays in the shade, and R46 stays pending;
  - R37 is written with held = its duration;
  - the join run again sends nothing;
  - at the later end, the shade holds R37 and R46 once each, and nothing is pending.
- Test 2: the timer kept going is saved with held above its duration and keeps its notification; one cancel, for the timer stopped before its end only.

(b) Done, commit fe53d62.
- New key, new TX687 block, and "Last numbers: TX687 Q27".
- The Shown line of TX611 is rewritten to be true.
- The reading copy is regenerated.
- cell-reminders.md section 7 says what K21b does.
- Tests in closing_partial_save_test.dart: the 3 existing tests corrected, plus 6 new ones:
  - no save succeeded, the abort: TX611, never TX687;
  - no save succeeded, the big button: TX611;
  - after a partial failure, a touch whose read fails: TX687, never TX607;
  - after a partial failure, a touch where the save fails again and none succeeds: TX687, never TX611;
  - after a partial failure, R46's end written, the abort then fails: TX686, never TX607, and nothing more saved or cancelled;
  - the big button touched again with the save succeeding: the confirmation opens and nothing is pending.

(c) Done, commit 3a4dd88. A new group in refusal_in_view_test.dart, on a phone of 412x915 at 200%, for 4 screens:
- the write is held, and the list jumps to its top, where the box is not built;
- the write is answered there, and the list does not move;
- scrolling down in steps of 20 px, the list jumps exactly once, when the box is first built, and the box is then in view;
- scrolled away and back down, it never jumps again.

EXISTING TESTS CHANGED IN THEIR WRONG LINES
In closing_partial_save_test.dart, the 3 K21 tests waited for and asserted TX611 in the partial case. Letter (b) changes that text to TX687.
- The TX611 waits and asserts became TX687.
- One assertion was added to each: TX611 is not shown.
- Their titles say TX687.
- The _Failing fixture gained alsoFailing, failReads and failAbort.
- No assertion was weakened, and no test was removed.

FAULTS (planted one at a time in a copy; the copy is deleted; logs in /home/arnaud/.claude/jobs/1e84495a/tmp/trip-k21b/fault_*.log)
- F1, the alert of a timer past its end taken off (`held <= timed.length`): exit 1. Test 1 of run_join_partial_alerts_test failed: "Expected: Set:[26] Actual: Set:[26, 31]".
- F2, the alert of a timer stopped before its end left: exit 1. 11 tests failed ("Expected: Set:[26] Actual: []"):
  - both join tests;
  - all 9 tests of closing_partial_save_test.
- F3, "Nothing changed" after an earlier stop (the K21 code put back): exit 1. Two new tests failed:
  - the touch whose read fails: "Found 0 widgets with text "The checklist is not closed...";
  - the abort that fails after R46 ended: "Found 0 widgets with text "Could not be saved: the checklist is not...".
- F4a, TX687 in the dialog when no save succeeded: exit 1. abort_cancel_test "timers not saved" and the new "NO save succeeding" abort test failed: "Found 0 widgets with text "The timers could not be saved...".
- F4b, the same on the big button: exit 1. complete_button_test (D65 (c)) and the new big-button test failed.
- G4, the initState bring-into-view removed: exit 1. The 4 new S4 tests failed: "Expected: <1> Actual: <0> brought into view once, as it was built".

THE NEW TEXT
- Key closingTimersPartlySaved, TX687.
- English: "The checklist is not closed. The timers whose time could be saved are stopped. At least one timer could not be saved and is still running. Try again."
- What the code does for each sentence:
  1. "not closed": both branches return before any abort or confirmation (abort_dialog.dart lines 213-220; complete_button.dart lines 147-153).
  2. "the timers whose time could be saved are stopped": savedStepKeys holds the steps whose save ended as Saved (run_join.dart lines 219-235).
  3. "at least one could not be saved and is still running": stepKeys holds the failed steps. Their record keeps no time held, and their alert is not cancelled (only stoppedSlots are).
  4. "Try again": the button stays enabled, and a touch runs beforeClosing again.
- Translations:
  - fr: "La checklist n'est pas close. Les minuteurs dont le temps a pu être enregistré sont arrêtés. Au moins un minuteur n'a pas pu être enregistré et tourne encore. Réessayez."
  - de: "Die Checkliste ist nicht abgeschlossen. Die Timer, deren Zeit gespeichert werden konnte, sind angehalten. Mindestens ein Timer konnte nicht gespeichert werden und läuft noch. Versuchen Sie es erneut."
  - es: "La lista de comprobación no está cerrada. Los temporizadores cuyo tiempo se pudo guardar están detenidos. Al menos un temporizador no se pudo guardar y sigue en marcha. Inténtelo de nuevo."
  - pl: "Lista kontrolna nie jest zamknięta. Minutniki, których czas udało się zapisać, są zatrzymane. Co najmniej jeden minutnik nie został zapisany i nadal działa. Spróbuj ponownie."
  - The key goes after closingNotSavedTimersStopped. Draft marks are in all five files; de, es and pl carry "to be reviewed by independent agents".
- Block: "### Text TX687 / - Key: closingTimersPartlySaved / - Text: "<the English>" / - Origin: PROPOSED / - Shown: Closing: a line in neutral colours, in place, when, before a closing, the time held of at least one timer still running was saved and the save of another failed: under the big button of the run screen (TX4), after that touch; in the confirmation of an abort opened from the menu of the bar of the run screen, after that touch and after each later touch of the same confirmation that fails while a timer may still run (the save of a timer failed again, or the checklist could not be read before the timers were stopped); nothing is completed or aborted; the timers whose time held was saved are stopped, and the alerts of those stopped before their end are taken off; the timer whose save failed has no time held and keeps its alert; nothing is tried again by itself / - Arnaud:"
- No REQ sentence asks for it, so its only origin is PROPOSED, like TX611.

WHICH TEXT IS SHOWN IN EACH CASE
- No save succeeded:
  - dialog: TX611, true here, as nothing was stopped and nothing written;
  - big button: TX611.
- Some saves succeeded: TX687 on both.
- A later failure, in the dialog:
  - another failed save, or a read error before the stop: TX687, because a timer may still run;
  - beforeClosing returned (no timer runs) and the abort write failed: TX686, because no timer runs and the stopped ones have their time saved. The new text would be false there ("still running").
  - Never TX607.
- A later failure, on the big button: per touch, TX611, TX687 or closingReadFailed. None of them says "Nothing changed".
- A retry that succeeds:
  - dialog: aborted, the unit screen;
  - big button: the final confirmation opens. In both cases cancelAll runs.

FOR THE DEVICE TESTER
- The partial failure cannot be forced without a fault build.
- On a normal abort and a normal completion with two timers running: afterwards nothing rings, and `dumpsys alarm` shows no timer alarm.
- On the screens of a cell at the largest text size, the K21 cases still apply: refusal, scroll away, scroll back.

DECISIONS TAKEN (D20)
- "Stopped before its end" means held < the length of the TimedRow, the same rule as _mayStillRing.
- savedStepKeys is a separate field, because stoppedSlots now leaves out the timers that ended.
- The big button keeps no memory between touches, and says what is true of each touch. The abort dialog remembers _partlyStopped for as long as it is open.
- After a partial failure, a touch whose beforeClosing returns sets _timersStopped, so TX686 is said. Nothing is cancelled for a timer that ended by itself.
- "The checklist is not closed" serves both the abort and the completion.

WHAT I DID NOT DO
- These still say less than the code now does; I left them, because the brief allowed only the new block and the Shown line of TX611:
  - the Shown lines of TX607 and TX686 (TX686's "alerts taken off" does not hold for a timer that ended by itself);
  - the ARB descriptions of closingTimersNotSaved and closingNotSavedTimersStopped.
- The cancelAll that runs when beforeClosing fully succeeds, before the abort, was already there. When that abort then fails, it has also taken off the alert of a timer that ended.
- Edge cases where a sentence of the new text could be false:
  - a failed save whose outcome is RunGone or RunAlreadyClosed: "still running" is then false;
  - a read error after a timer that still ran has ended by itself.
- Nothing about FU11, REQUIREMENTS.md, or a device.

Questions for Arnaud: none.
