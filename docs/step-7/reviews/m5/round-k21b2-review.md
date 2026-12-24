# Round K21b continued: review

Saved by the main session on 2026-12-24 from the result of the run wf_36e759eb-84f, whole. Commit read: 98070ae. Verdict: merge.

---

CONTINUATION OF ROUND K21b: REVIEW of 3a4dd88..98070ae (branch trip-k21b; commits 42e33cd for (a) and (b), 98070ae for (c))

What I reviewed: I made my own worktree a detached checkout of 98070ae.
- Worktree: /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_36e759eb-84f-2
- "git rev-parse --show-toplevel" gives that worktree.
- "git rev-parse --short HEAD" gives 98070ae.

FIRST: SENTENCES OF THE BRIEF OR OF THE IMPLEMENTER'S REPORT THAT THE CODE PROVED FALSE
None that changes the verdict. Two small points:
1. The report says of the cancels of the join (S2) that "the wiring logs its own". _cancelStopped (lib/ui/run/run_join.dart, after beforeClosing) skips any exception without logging it. The dialogs' cancelStoppedTimerAlerts (lib/ui/run_closing/closing_texts.dart) logs it. A failure of the phone is logged by the wiring, as the doc comment says, so no alert is lost. A failure that is not the phone's leaves no trace in the log.
2. "The timers whose time could be saved are stopped" includes a timer past its end whose end the closing wrote as its duration. That timer reads as "time reached" rather than "stopped". The first review already accepted this.

VERDICT: merge.

TOOLS/CHECK.SH (run once, first, in the background, TMPDIR in my scratch folder; log at /home/arnaud/.claude/jobs/1e84495a/tmp/rv-trip-k21b-b/check.log)
- git status --short before: empty.
- Last lines:
  - "06:57 +8725 ~1: All tests passed!"
  - "test report: 282 suites, 1 skipped test(s), 1 allowed"
  - "coverage: 20495 of 21097 lines = 97.15% (minimum 85%), 202 files under lib/, 8 excluded"
  - integration: "02:49 +10: All tests passed!", "PASS"
  - "exit 0"
- sub_steps_test did not hang.
- git status --short after: empty. It is still empty at the end of the review.
- python3 -I tools/gate.py M5 gives "M5: 27 requirements, 1 not proven". The one is CHK-32, which was already not proven before this round.
- git diff --stat 3a4dd88 98070ae on input_data, REQUIREMENTS.md, tools and assets is empty.

MUST BE CORRECTED BEFORE THE MERGE
None.
- The sheet: "git diff 3a4dd88 98070ae -- docs/content/app-texts.md" changes only two lines of the block TX687: its Text, and its Shown line ("the time held of the timer whose save failed is not changed, and that timer keeps its alert").
  - The Text equals the en ARB text. check.sh ran the tie test and it passed.
  - No "Arnaud:" or "History:" line changed: grep counts 0.
  - The reading copy changed on the TX687 row only.
- The translations: each loses exactly the clause the English lost and nothing else, and each keeps its draft description.
  - de: "und läuft noch"
  - es: "y sigue en marcha"
  - fr: "et tourne encore"
  - pl: "i nadal działa"
- The tests: I read every changed test. The assertions that this round removed ("cancelAll" before the closing) are each replaced by a narrower one: the cancel of the stopped slot, plus no cancelAll before the write, plus cancelAll after the write. The safe-side tests in abort_cancel_test now assert that the dialog itself takes off nothing; they still assert TX686 and not TX607. I found no test weakened.
- The first part: everything its review accepted still holds. TX686 and TX607 are chosen as before, and the cancel of stoppedSlots on a partial failure is unchanged. The review's probe P1, for the partial path, did not change.

SHOULD BE CORRECTED (LATER): only what could lose an alert or tell a diver something false
None found. I checked whether S2 could lose an alert or make a stopped timer ring.
- In production the join's alerts and the dialogs' alerts are the same object. RunRoutes.runScreenOf (lib/navigation/routes/run_routes.dart, about line 55) gives context.read<TimerAlerts>(). closingAlertsOf reads the same provider.
- Case by case:
  - Every save succeeds: the join cancels exactly the slots it stopped before their end.
  - The join's read is unreadable or gone: nothing is stopped, the timers still run in the database, and their alerts rightly stay.
  - The abort is written, or the run was closed or gone meanwhile: cancelAll.
  - The completion is written, or the run was closed or gone meanwhile: cancelAll (confirmation_screen.dart, about lines 214 and 243).
  - The completion fails, is refused or is not judged, or the diver goes back: the alerts of timers past their end stay, as D108 (c) requires.
- Outside this filter, for the main session: this round makes the sheet's Shown line of TX686, and the ARB description of closingNotSavedTimersStopped, say more than the code ("their alerts taken off"; "the alerts are taken off all the same"). Before the abort is written, only the alerts of timers stopped before their end now go. A diver never reads these lines, but Arnaud does. The brief kept them out of scope, and the implementer listed them.

THE TEXT TX687, SENTENCE BY SENTENCE, WITH THE PATH THAT MAKES EACH TRUE
It is shown in three places:
- complete_button.dart: the RunTimersNotSaved branch, when savedStepKeys is not empty.
- abort_dialog.dart, about line 220: the RunTimersNotSaved branch, when _partlyStopped or _timersStopped.
- abort_dialog.dart, _notSaved: when _partlyStopped and not _timersStopped. This is reached only from the generic catch of beforeClosing after an earlier partial touch. Once beforeClosing returns, _timersStopped is set and the text is TX686.

1. "The checklist is not closed."
   - Every branch above returns before runWrite(abort) or openConfirmation.
   - A failed abort after a partial touch gives TX686, not TX687.
   - The only exception is the one the first review named: a save outcome of RunAlreadyClosed or RunGone, counted as a failure (runs_repository.dart: SaveOutcome is Saved, SaveRefusedNotStorable, an unknown step, RunAlreadyClosed or RunGone). On one phone this cannot be reached in normal use.
2. "The timers whose time could be saved are stopped."
   - At the touch that shows it, these are savedStepKeys, the outcomes that are WriteDone(Saved) (run_join.dart, the throw of RunTimersNotSaved).
   - At a later touch, they are the timers saved by an earlier touch, which stay saved.
   - A timer kept going is saved with its real time held, and is stopped.
3. "At least one timer could not be saved."
   - At the touch that shows it, `failed` is not empty, since the error is thrown only when it is not.
   - At a later touch whose read fails (_notSaved), the sentence is about the attempt that failed. It is in the past tense and stays true even if the screen's queue has since written that timer's end.
   - It makes no claim about running, so it holds for UP5: R46 past its end with its end write failed. The new test proves this.
4. "Try again."
   - _fail and _say set _busy back to false. The button and the confirmation stay usable.

The Shown line, "its time held is not changed":
- No write succeeded for that timer, so its record is unchanged.
- The UP5 test asserts that R46's time held is still null.
- A timer kept going keeps the time held the screen wrote earlier (timer_model.dart, timerPhase, as the first review cited).

THE UP5 TEST (test/ui/run_closing/closing_partial_save_test.dart, the last group)
- It runs on the real database through the screens.
- R46 ends 8 s after the screen opens, and its saves fail. The test waits in real time until the row shows "Time reached" and the screen's (R46, false) write has failed. Then it aborts.
- It asserts:
  - TX687 is shown, and TX611, TX607 and TX686 are not;
  - the closing saved R35 once and R46 only failed;
  - the run is still in progress, R35 has a time held and R46's is still null;
  - the row still shows "Time reached";
  - R35's alert was cancelled, R46's was not, and R46's is still pending.
- It passed in my check.sh run.
- It depends on real time (a loop of up to about 90 s). It did not hang or fail here.

THREE FAULTS OF MY OWN (planted one at a time in a copy in my scratch folder, which is now deleted)
- F1: run_join.dart, the success path of beforeClosing returns before _cancelStopped, so a timer stopped before its end would keep its alert. Caught: 7 failures.
  - In run_join_partial_alerts_test, the new S2 test.
  - In outcomes_test, six tests, including "A timer running at an abort that fails: TX686..." and "beforeClosing is awaited before the confirmation reads the run...".
- F2: abort_dialog.dart, cancelAll after the abort is written runs only when the outcome is not WriteDone, so a written abort would leave the alerts. Caught by abort_cancel_test ("a timer ran: stopped, its alert taken off at once ... then written once, every alert taken off") and by outcomes_test ("The abort is written: one record, the time held saved once, no alert left"). Seven failures in all.
- F3: confirmation_screen.dart, the new cancelAll on RunAlreadyClosed or RunGone removed. Caught by confirmation_test ("closed or gone meanwhile: the next read says which; every alert of the timers is taken off then, and not before"): 1 failure.
- Not caught, and not planted as a fault: putting back the words "still running" in the English and on the sheet together would pass every test. No test checks what a text says, only which key is shown. That is by design: Arnaud validates the wording on the sheet.

WHAT I DID NOT REVIEW
- Nothing on a device.
- For the device tester:
  - A normal abort and a normal completion with a timer past its end (its notification in the shade). The notification stays in the shade while the confirmation is open and after going back from it. Everything is cleared once the run is completed or aborted.
  - A timer stopped before its end never rings.
- The integration tests, beyond their passing.

Questions for Arnaud: none.

Scratch: /home/arnaud/.claude/jobs/1e84495a/tmp/rv-trip-k21b-b holds only check.log; the copy of the project is deleted.
