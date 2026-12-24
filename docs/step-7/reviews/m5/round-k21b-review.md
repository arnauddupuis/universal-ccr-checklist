# Round K21b: review

Saved by the main session on 2026-12-24 from the result of the run wf_12c4e50a-f50, whole. Commit read: 3a4dd88 (branch trip-k21b). Verdict: do not merge yet.

---

ROUND K21b REVIEW: commit 3a4dd88 (branch trip-k21b, 62e20de..3a4dd88; the commits are 7e763f1 (a), fe53d62 (b) and 3a4dd88 (c)). I read it in my own detached checkout, /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_12c4e50a-f50-2. "git rev-parse --short HEAD" gives 3a4dd88.

FIRST: SENTENCES THAT THE CODE PROVED FALSE
1. Two texts say the timer whose save failed "still runs". Neither the code nor the screen agrees:
   - the brief, letter (b): "at least one timer could not be saved and still runs";
   - the implementer's report, sentence 3 of TX687: "at least one could not be saved and is still running: stepKeys holds the failed steps".
   - TX687 is shown whenever one save succeeded and another failed (abort_dialog.dart lines 214-219; complete_button.dart lines 146-150). But the failed save may be the write of the END of a timer past its end. beforeClosing writes "the duration for one past its end that nobody stopped" (run_join.dart lines 177-180, stepTimersAtClosing, then stopTimer case TimerReached(recorded: false), timer_model.dart).
   - When a row's saves fail, the screen's own write of that end failed before the closing. The row then shows "Time reached: {time}." with "Run again" (timed_step_part.dart lines 766-807).
   - My probe UP5 is on the real database, through the screens. R35 was running and R46 reached its end while its saves failed. Before the abort, the screen showed "Time reached" on R46. At the abort, R35 was saved and R46's end write failed. The dialog then showed TX687, "...At least one timer could not be saved and is still running. Try again.", while R46 still showed "Time reached" (log probe5.log).
   - The same false "still running" is shown in two other places (from the code; no probe):
     - in the same dialog, at a later touch whose read fails or whose save fails again, after the failed timer has reached its end;
     - in the de, es, fr and pl texts ("läuft noch", "sigue en marcha", "tourne encore", "nadal działa").
2. The brief's "three timers ... and the save of a fourth failing" cannot be built, as the implementer reported: the shipped list has three timed rows (assets/checklists/sidewinder.json, keepGoing at lines 720, 893 and 962). I verified it.

VERDICT: do not merge yet. One cause only: the new text TX687 says something false in the case "some saves succeeded" (point 1). Every alert path I probed is right.

TOOLS/CHECK.SH (run once, first, in the background, TMPDIR set to my scratch folder; log at /home/arnaud/.claude/jobs/1e84495a/tmp/rv-trip-k21b/check.log)
- Last lines:
  - "06:55 +8723 ~1: All tests passed!"
  - "test report: 282 suites, 1 skipped test(s), 1 allowed"
  - "coverage: 20490 of 21092 lines = 97.15% (minimum 85%), 202 files under lib/, 8 excluded"
  - integration "02:48 +10: All tests passed!", "PASS"
  - exit 0
- git status --short: empty before, empty after, and empty at the end of the review.
- python3 -I tools/gate.py M5 gives "M5: 27 requirements, 1 not proven" (CHK-32 NOT PROVEN, there before this round). M6 gives "M6: 11 requirements, 0 not proven".
- No change under input_data/, REQUIREMENTS.md or tools/ (git diff --stat 62e20de 3a4dd88 on those paths is empty).

MUST BE CORRECTED BEFORE THE MERGE
M1. TX687 says more than the code knows.
- Where: lib/l10n/app_en.arb line 3789 and the same key in app_de/es/fr/pl.arb; docs/content/app-texts.md, block TX687 (Text and Shown); the reading copy.
- Fix: drop "and is still running", so that the sentence says less. For example: "The checklist is not closed. The timers whose time could be saved are stopped. At least one timer could not be saved. Try again."
  - The same cut goes in the four translations, with their draft marks kept.
  - The block's Text changes in the same commit as the ARB files (the tie test).
- The Shown line of TX687 is also false in one case: "the timer whose save failed has no time held". A timer kept going whose closing save fails keeps the time held of its end, which the screen wrote before "keep going" (timerPhase, timer_model.dart lines 346-348; the record is unchanged when the save fails). Say instead that "its time held is not changed".
- Add a test for the case of probe UP5: one row's saves fail, that timer passes its end before the closing, another timer is saved. Assert the text shown, and that the row still shows its end.

SHOULD BE CORRECTED (LATER) (only what could lose an alert or tell a diver something false)
S1. After a partial failure, a retry that saves nothing gives two different texts for the same state of the run:
- the same abort dialog says TX687;
- the big button says TX611, "The timers could not be saved, so nothing was closed. Try again." (probe UP4);
- an abort dialog opened again after "Back to the checklist" also says TX611 (probe UP3).
- The implementer's own test title calls TX611 wrong in that state ("touched again when the save fails AGAIN and none succeeds: TX687 ..., never TX611").
- TX611 is true of what that touch did, but "The timers could not be saved" can be read as "the time of R35 was lost".
- Fix: say TX611 only when no timer of the run has a time held that a closing wrote, or keep it as is and reword TX611 to say less ("The timer could not be saved, so nothing was closed. Try again.").
S2. Older than K21 (the implementer reported it). When beforeClosing fully succeeds, the abort dialog and the big button call cancelAll before the abort or the confirmation (abort_dialog.dart lines 235-241; complete_button.dart line 157). cancelAll also cancels keys in the shade and late-pending alerts of timers that reached their end (StartedTimerAlerts.cancelAll, timer_alerts_wiring.dart lines 1075-1100).
- When the abort write then fails, or the diver backs out of the final confirmation, the checklist stays in progress. A rung notification has then left the shade, or a late alert is lost, against D108 (c).
- After a partial failure this path is reached at the next touch: probe UP1 shows "cancel <R46>" before the failing abort.
- Fix: cancel through stoppedSlots-like logic (only the timers stopped before their end) until the closing is written, and cancelAll only after it.
S3. Sheet lines that say more than the code, not seen by the diver:
- TX686's Shown line ("their alerts taken off") is not true when a timer ended by itself after a partial failure;
- the ARB descriptions of closingTimersNotSaved and closingNotSavedTimersStopped (the implementer listed them).

MY PROBES (in a copy in my scratch folder, now deleted; logs kept)
- P1, the join on the real database (probe1.log; exit 0, 384 cases pass).
  - Setup: the real StartedTimerAlerts over FakeNotifications, the screen's RunWriteQueue and RunKeepGoing, and a clock the test moves.
  - The failing save is put on each of R35, R37 and R46. The failing timer is either running before its end, or past its end and not yet rung.
  - Each other timer takes one of six phases:
    - B: before its end;
    - E: past its end, rung (in the shade), end not written;
    - L: past its end, alarm late (still pending);
    - X: EXACTLY at its end at the closing;
    - K: kept going;
    - W: ended, its end written by the screen.
  - Each case runs once with no retry, and once with the closing retried and failing again.
  - Asserted in every case:
    - the phone gets exactly one cancel per B timer, and nothing else;
    - the shade is unchanged;
    - pending holds L, X and the failing timer;
    - a second join ("Back to the checklist") sends nothing;
    - a retry that saves nothing sends nothing;
    - later, every non-B timer rings exactly once and a B timer never.
- UP1 (probe2.log): abort; partial failure; touched again, R46 is saved, then the abort write fails.
  - The dialog says TX686, never TX607 or TX687.
  - One cancel, for R46.
  - A third touch aborts the run.
- UP2: the big button; partial failure; touched again with the read failing. It says "The checklist could not be read." and never "Nothing changed"; nothing more is cancelled.
- UP3: abort; partial failure; "Back to the checklist"; the abort opened again and R46 fails again.
  - The new dialog says TX611 (see S1).
  - No further cancel; R46 stays pending.
- UP4: the big button; partial failure; touched again and R46 fails again. It says TX611 (S1), with no further cancel; R46 rings once and R35 never.
- UP5 (probe5.log): see FIRST 1. TX687 is shown beside "Time reached" on R46.

FOUR FAULTS OF MY OWN (planted one at a time in the copy, each restored)
- R1: every saved timer put into stoppedSlots (the K21 code). Exit 1: 338 failures, from my probe P1 and run_join_partial_alerts_test.
- R2: held <= timed.length (a timer exactly at its end, or past it, loses its alert). Exit 1: 300 cases of P1 failed, plus test 1 of run_join_partial_alerts_test.
- R3: the line "if (_partlyStopped) _timersStopped = true;" removed. Exit 1: caught by the implementer's test "R46 then reaches its end ... the ABORT fails: TX686" ("Found 0 widgets with text 'Could not be saved: the checklist is not...'").
- R4: the description of the new German key stripped of both "made by the implementing agent" and "to be reviewed by independent agents". Caught by NOTHING: test/l10n/translation_drafts_test.dart only checks the descriptions that contain "made by the implementing agent". This gap is older than this round and the round did not weaken that test.
- R5 (an extra one): the Text of TX687 changed on the sheet only. Caught by tools/content/tests/test_app_texts_tie.py: 2 failures, and OK once restored.

THE NEW TEXT (TX687, closingTimersPartlySaved), sentence by sentence
1. "The checklist is not closed." True: both branches return before any abort or confirmation. The only exception is a failed save whose outcome is RunGone or RunAlreadyClosed, an edge not reachable on one phone in normal use.
2. "The timers whose time could be saved are stopped." True: savedStepKeys. A timer whose end the closing wrote reads as ended; acceptable.
3. "At least one timer could not be saved and is still running." FALSE when the failed write was the end of a timer past its end (UP5), or when the failed timer ended before a later touch. See M1.
4. "Try again." True: the button stays enabled.

Translations:
- fr, de and es say the same as the English.
- pl says "nie został zapisany" ("was not saved"), slightly less than "could not be saved", which is acceptable.
- All four carry the same false "still running".

The sheet:
- Only "Last numbers", the Shown line of TX611 and the new block TX687 changed.
- TX687 is the next number, at the end of "## Interface texts", with origin PROPOSED and an empty "Arnaud:" line.
- No "Arnaud:" or "History:" line was touched, and the reading copy matches.
- The new Shown line of TX611 matches the code.

THE REVIEW'S POINTS
- S1 (alerts): fixed; the probes above found no wrong cancel and no double ring.
- S2 and S3 (texts): built as asked, except M1. "Nothing changed" (TX607) is no longer said after a stop in the same dialog (UP1, UP2, and the implementer's tests).
- S4: the new group in refusal_in_view_test.dart fails without the initState bring-into-view (the implementer's G4; I read the test and agree it asserts one jump).
- No earlier test was weakened. The three K21 tests changed TX611 to TX687 and each gained one assertion that TX611 is absent.

FOR THE DEVICE TESTER (nothing was run on a device)
1. Normal abort and normal completion with two timers running: afterwards nothing rings, and `dumpsys alarm` shows no timer alarm.
2. The partial failure, and the case of UP5, cannot be forced without a fault build.
3. On the screens of a cell, at the largest text size, the K21 cases still apply: give the refusal, scroll to the top, scroll down slowly. The list jumps once to the box as it is first built, and never again.

WHAT I DID NOT REVIEW
- Nothing on a device.
- The integration tests beyond their pass.
- The implementer's faults F1 to F4 were not re-run, except through my R1 to R3.

Questions for Arnaud: none.

Scratch: /home/arnaud/.claude/jobs/1e84495a/tmp/rv-trip-k21b holds check.log, probe1.log, probe2.log, probe5.log, fault_R1.log to fault_R4.log and probes/. The copy is deleted.
