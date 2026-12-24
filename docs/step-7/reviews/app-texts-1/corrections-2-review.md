# Texts wave, the corrections continued: review

Saved by the main session on 2026-12-24 from the result of the run wf_27468a54-1cd, whole. Verdict: merge.

---

STATEMENTS OF THE BRIEF OR THE IMPLEMENTER'S REPORT THAT THE CODE PROVED FALSE
None. I checked each statement for letters (a) to (d) against the code, and ran two probes on the real database (below). One point is fair to know: the report lists "either read failed" as its own condition of _stopped. A failed read after beforeClosing is in fact caught twice: by `later.failed`, and by the branch `now == null -> earlier.records != null`. With `later.failed` removed (my fault FA), every test still passes, and the behaviour is still the safe one. So the statement is true, but that condition alone is not what the test proves (see S-b).

VERDICT: merge.
- On every path I probed, the abort confirmation takes off the alert of each timer it stopped. No end of a timer is lost or rings twice.
- After a failed abort, the dialog says TX686 whenever a timer was stopped, and TX607 only when nothing was stopped.
- The sheet changes by exactly the one line of TX9.
- test/data/format/kept/app-texts.json is byte for byte what it was at c6f94c6: `git diff --stat c6f94c6 3fc50a6 -- test/data/format/kept input_data` is empty.
- No test was weakened.

WHAT I REVIEWED
- Commits 532eaf1..3fc50a6 (a3ef1af, 69a82e0, 3fc50a6) of texts-wave-corrections.
- Checkout: a detached checkout at 3fc50a6 in my worktree /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_27468a54-1cd-2. `git rev-parse --show-toplevel` gives that path, and `git rev-parse --short HEAD` gives 3fc50a6.
- I read the first review (main:docs/step-7/reviews/app-texts-1/corrections-review.md) whole.

TOOLS/CHECK.SH (run once, in my worktree, `TMPDIR=<scratch>/tmp timeout 3000 tools/check.sh`)
- `git status --short` before: empty.
- Python suites: "Ran 21 tests OK", "Ran 485 tests OK", "Ran 18 tests OK", "Ran 9 tests OK".
- Flutter: "06:50 +8621 ~1: All tests passed!".
- Linux integration: "02:49 +10: All tests passed!", then "PASS".
- Exit code 0.
- `git status --short` after: empty.
- Not run:
  - tools/gate.py: the brief names no milestone.
  - Anything on a device.
  - An Android build.

HUNK BY HUNK (git diff 532eaf1 3fc50a6)
- lib/ui/run_closing/abort_dialog.dart, letter (a).
  - The class doc now names the two reads.
  - A new class _Timers.
  - `earlier = await _timers()` before `before()`, then `_stopped(earlier, await _timers())` after it.
  - When the result is true: `_timersStopped = true`, cancelAll before the abort, and `alertsOff`.
  - `_timersRun` is replaced by `_timers`, and the log line is reworded.
  - The new function `_stopped`.
  - TimerRecord is a FormatValue (lib/rules/timer_model.dart:61; format_values.dart:38), so its `!=` compares values. The comparison is therefore not by identity.
- test/completion/outcomes_test.dart, letter (a): the group "a timer started but not yet saved at the abort", with three tests on the real database:
  - probe A with the abort failing;
  - probe A with the abort written;
  - two timers, one saved and one in the queue.
  - The "no timer" test, unchanged, still passes.
- test/ui/run_closing/abort_cancel_test.dart:
  - Letter (b): the fake beforeClosing of "a timer ran" now writes R35 stopped. The test now also asserts TX686 at the second failure and no second cancelAll. Only assertions were added.
  - Letter (a): two new tests, "started but not yet saved" and "cannot be read once beforeClosing returned".
- lib/ui/common/timer_alerts.dart, letter (c): only the comment of TimerAlertReach.notAvailable.
- lib/l10n/app_en.arb, letter (c): only the "description" of @timerAlertChannelName.
  - The four other ARB files hold only "Draft … translation of the English text" for that key. I checked that this is true for fr, es, de and pl.
  - No text a diver reads changed in this continuation.
- docs/content/app-texts.md, letter (d): one line, line 92 of the file. Its new text is the old line, unchanged, followed by exactly "; also on the disclaimer, above its text, in Spanish, German and Polish, with no button (decision D122 (e) of the main session)". I checked this by a line-by-line comparison in Python: 5595 lines on each side, one line differs, and it is a strict prefix extension.
  - Text, Origin, History and Arnaud lines of TX9: unchanged.
  - Nothing else of TX1 to TX19 changed.
- docs/step-7/views/app-texts.view.md, letter (d): only the TX9 row, regenerated. The sheet check of check.sh passed.

MUST BE CORRECTED BEFORE THE MERGE
None.

SHOULD BE CORRECTED (LATER)
S-a. No test covers a "Run again" still in the queue at the abort.
- The code handles it: see my probe P2.
- My fault FE changes `was[timer.key] != timer.value` to `was[timer.key]?.startedAt == null`, so that only a timer never started before counts. With FE, every committed test passes.
- What FE does, shown by P2: after a failed abort the dialog says TX607 "Nothing changed", R35 is stopped with 1.6 s held, and its scheduleEnd is never cancelled. That is the M1 hazard, back through "Run again".
- Correction: add P2 as a test in outcomes_test.dart, group "a timer started but not yet saved at the abort". The steps:
  - seed R35 stopped (an INVENTED held of 2 s);
  - hold the start of "timerRunAgain" in the queue, then confirm the abort with it failing;
  - expect TX686, cancelAll after scheduleEnd before the abort, and one held save.
  - The helper _startInQueue needs a parameter for the key of the button.
- One more step of P2 is worth keeping in that test: after a failed retry, "Back to the checklist" shows R35 stopped with "Run again" and no alert asked again.
S-b. Two conditions of `_stopped` can be removed without any test failing:
- `later.failed` (fault FA);
- the branch `now == null -> earlier.records != null` (fault FC). With it removed, the path "run read before, unreadable or gone after" is untested.
- Each condition hides the other in the one test that has a failed later read, so each is only tested together with the other.
- Correction: two fake tests, each isolating one condition:
  - an earlier read RunUnreadable and a later read failing;
  - an earlier read opened and a later read RunGone, with the abort failing.
  - Each expects TX686 and cancelAll.
S-c. Two descriptions do not say that a read failing after the stop also leads to TX686. Both are still true in the cases they name. The implementer reported both, and they are out of this round:
- the Shown line of TX686 on the sheet ("also when the checklist could not be read just before they were stopped");
- the ARB description of closingNotSavedTimersStopped.
S-d. The Shown line of TX662 (timerAlertChannelName) on the sheet still says "given in the language the application shows". The ARB description now gives the exception of a channel that already exists (a36); the sheet does not. The sheet block is for the main session. The implementer reported it.
S-e. S5 and S6 of the first review are still open. They are kept by the main session; the most serious is S6, a partial RunTimersNotSaved whose stopped timers keep their alerts.

MY PROBES (in a copy of the project in my scratch folder, real database, the outcomes_test harness, run on the code of 3fc50a6)
- The first review's probe A: the committed tests are that probe, and they pass. Under the faults F1 and F2 of the implementer's report they would fail; I re-ran FB, which makes the same tests fail.
- P1, a timer start in the queue whose save then FAILS, and the abort fails. Result: "said607=1 said686=0 state=inProgress record=TimerRecord(startedAt: null, held: null) heldSaves=[] atAbort=[[]] calls=[]".
  - The part never asks for an alert, because a failed save makes it return before scheduleEnd (timed_step_part.dart, _start).
  - Nothing is stopped, nothing is cancelled, and "Nothing changed" is true. OK.
- P2, a "Run again" of a stopped R35 in the queue, the abort fails, the dialog is touched again (fails again), then "Back to the checklist". Result:
  - first failure: "said686=1, record held 1.945 s, heldSaves=[(R35, 1.945 s)], atAbort=[[scheduleEnd(26,…), cancelAll]]";
  - the retry: TX686 again, no second save, no second cancelAll;
  - back on the checklist: R35 shows "Run again" and no Stop, the run is in progress with the same record, and the calls are still [scheduleEnd, cancelAll]. No alert is asked again.
  - OK: the phone will not alert, and the screen shows the timer stopped.
- A timer stopped by the diver while the dialog is open: the dialog is modal, so this cannot happen from that screen.
  - A Stop still in the queue: the earlier read sees the timer running (`earlier.running`), so it counts. TX686 is then true, because the timer is stopped and saved.
  - I proved this by reading the code, not by a probe.
- The abort retried twice: P2 and abort_cancel "a timer ran …", which now asserts TX686 again and no second cancelAll.
- The order of the alerts in production:
  - the part calls scheduleEnd in the microtask chain right after its save resolves (timed_step_part.dart, _start);
  - the dialog's cancelAll comes only after beforeClosing's read and saves and a second read of the database;
  - StartedTimerAlerts runs both through `_serial` (timer_alerts_wiring.dart:759 and :904).
  - So the cancel follows the schedule. The real-database tests assert this order.

MY FAULTS AND WHAT CAUGHT THEM (abort_cancel_test.dart and outcomes_test.dart, file restored afterwards and checked with cmp)
- FA, `later.failed` removed from `_stopped`: NOT CAUGHT, and the behaviour is unchanged (masked by the records branch). See S-b.
- FB, `was[key] != value` changed to `was[key] == null`: CAUGHT by three tests:
  - abort_cancel "a timer started but not yet saved …";
  - outcomes probe A, abort fails;
  - outcomes probe A, abort written.
- FC, `if (now == null) return false`: NOT CAUGHT. See S-b.
- FD, `earlier.running` removed: NOT CAUGHT, and harmless, because the later record of a timer that ran always differs.
- FE, only a timer never started counts: NOT CAUGHT by the committed tests. My probe P2 showed TX607 and the alert left pending. See S-a.

FOR THE DEVICE TESTER
1. On a phone, start a timer (for example R35), then at once open the menu, choose Abort and confirm.
   - Expected: the unit screen with its notice.
   - Then lock the phone and wait past the duration of the timer: no alert must ring.
   - Repeat with "Run again" on a timer that was stopped.
2. The same with the application put in the background just after the abort.
3. What a device cannot show:
   - an abort whose write fails;
   - a start held in the write queue (both need a fault in the repository; they are covered by the tests on the real database above).
   - So TX686 and the "Back to the checklist" path after a failure cannot be seen on a device.
4. The items of the first review's device list still apply:
   - the disclaimer in es, de and pl at 100% and at the largest text size;
   - the TX663 channel description on a new install;
   - TX541 when the run screen opens.

REQUIREMENTS
- The requirement in play is FIELD-45, REQUIREMENTS.md line 92: "The time a test was really held is recorded."
- The same line says "The phone also alerts when the application is in the background or the phone is locked." Its counterpart is that a timer that is stopped must not alert.
- The new real-database tests name FIELD-45 and prove it: one held save of the time held.
- The "Run again" variant has no test (S-a).

WHAT I DID NOT REVIEW
- The view file beyond its TX9 row: check.sh passed.
- An Android build.
- gate.py.

The scratch folder /home/arnaud/.claude/jobs/1e84495a/tmp/rv-texts-corr-b, with the copy of the project, is deleted.

QUESTIONS FOR ARNAUD: none.
