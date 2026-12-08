## Review of task C, wave 3 (the closing screens), with the lens "the outcomes are right, and nothing is written that should not be"

I did not call the advisor.

**What I reviewed.** Commit 3995aa3 (branch worktree-wf_d2f0e282-efc-1, cut from 57640f6). I read it in a detached checkout of my own worktree, /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_d2f0e282-efc-2: `rev-parse --show-toplevel` is that path and `rev-parse HEAD` is 3995aa3d1919….

### 1. Seams
No signature changed. `CompleteButton` and `RunClosingMenu` keep their constructors and the type `BeforeClosing`. The doc of `BeforeClosing` adds what D65 (c) says. One public addition: `enum RunClosingChoice`. No other task breaks on this.

Shared files: every line in the five arb files is an addition after `@runNotesLabel`. app_navigation.dart and screens_test.dart each get 2 lines (an import and a registration).

Merging with today's main (`merge-tree`, which does not touch the worktree but does write git objects to the repository) gives these results:
- **Conflicts** in lib/navigation/app_navigation.dart, test/navigation/app_navigation_test.dart and test/ui/screens_test.dart. They are only registration lines, against the merges of E and H.
- **The arb files merge cleanly.**
- **TX7 is now held twice:** main has `historyOutcomeAborted` (H) and this branch has `closingAbortedOutcome`. Both say "Aborted / Do not dive".

### 2. tools/check.sh
- `git status --short` before: empty.
- Run: in my worktree, on 3995aa3. The end of its output:
  - `09:43 +4995 ~1: All tests passed!`
  - `test report: 191 suites, 1 skipped test(s), 1 allowed`
  - `coverage: 16693 of 17280 lines = 96.60%`
  - the integration tests: `01:49 +6: All tests passed!`
  - `PASS`, exit 0.
- `git status --short` after: empty.
- The full log is /tmp/claude-1000/s/999080772659/scratchpad/rv-trip-c-outcomes/check.log.gz.
- `python3 -I tools/gate.py M7`: "35 requirements, 12 not proven", the same list as the implementer's report.

### 3. My lens, point by point
I wrote probes on the real repository over a database file seeded from the shipped files, and on the fake. They ran in a copy, since deleted.

**(1) The outcomes.**
- **P1, a refused completion (R13 failed, V8 empty).** `complete` gives `CompletionRefused` with exactly the 28 blockers of `view.blockers`, in the same order. The R13/V8 `valueMissing` blocker is among them (D63 (a)). The run row is unchanged (`RunRow ==`, same `lastChangedAt`) and `warningsOf` is empty. Holds.
- **P3, warnings shown against warnings recorded.** On a full Sidewinder run, with nothing failed, R8 failed, and R8 and R10 failed:
  - `placedJudgements` gave 3, 4 and 5; there were 0 "not judged" in any of them;
  - `warningsOf` after the completion gave 3, 4 and 5;
  - `verifyRunHash` is null, also after closing and reopening the file;
  - `skippedAtCompletion` = R15, R16, R17, R22, R23, R46, with 0 blockers.
  - So an optional step left unticked with its value empty does not block and is recorded as skipped (D60 (e), FIELD-36). The gate test also checks this.
- **What the screen shows** (code and tests): completed goes to `/run/completed` above home; an abort goes to `/unit`; a cancel goes home. Holds.

**(2) The critical variant.**
- TX7 comes first exactly when `view.hasCriticalWarning`. A failed R8 on the real data: TX7 first.
- An "at least" below critical (invented views): TX4 first.
- The completion is still possible with a critical warning (the gate test completes it).
- Holds.

**(3) Double touches.**
- U1: two fast touches on TX18 while the write is held give one abort.
- U2: the same on the cancel gives one cancel, and `cancelAll` only after it.
- U3: a second touch on the big button while the read and `beforeClosing` are held opens one confirmation.
- The double second touch on the confirmation completes once (tested on the fake and on the real repository).
- A run closed elsewhere gives `RunAlreadyClosed`, which is said (tested).
- **U5, an alert-style `openRun` while the completion write is held:** the run is completed once and the run screen shows it, but the closing lines are never shown. See the Should list, item 2.

**(4) A kill.**
- P4: timers saved (what `beforeClosing` does), then the database closed and reopened: the run is still in progress, the row is unchanged, the timer is held, and nothing is recorded.
- The completion is one transaction (lib/data/repositories/run_closer.dart: run and warnings closed together, the hash computed over them). After a reopen it is completed with a valid hash.
- I could not kill the process in the middle of that transaction: not run.

**(5) The timers.**
- The order is: the read, the D66 (a) question, `await beforeClosing`, `cancelAll`, then the confirmation. The abort from the bar does `beforeClosing`, then `cancelAll`, then the abort.
- A `beforeClosing` that fails opens nothing and takes nothing off.
- My faults R5 and R9 below were caught.
- U6: when the abort write fails after `beforeClosing`, the run stays in progress, `cancelAll` has already run, and "Could not be saved" is said. This is the design of D66 (a); see FOR WAVE 4.

**(6) The abort.**
- P6: `abort(reason: '')` stores no reason, and the steps left unanswered stay unanswered.
- A reason the database refuses (U+FEFF, in the gate test, on the real data): the run is aborted and the dialog says both.
- The closing lines are never shown after an abort: the abort never routes to `/run/completed`.

**(7) The cancel.**
- P5: the run is gone; `record` is not opened; `warningsOf` and `summaries` are empty.
- The next start takes the SAME identifier (1 and 1) and starts clean.

**(8) An unreadable run.**
- The menu offers the abort and the cancel only while the run is in progress, and nothing for a closed or gone run.
- The confirmation offers no TX4 for an unreadable run.
- Fault R13 below was caught; R12 survived (see section 4).

**(9) The gate test.**
- "One touch completes" (G1) and "TX7 second when critical" (G3) fail the gate test.
- "The lines after an abort" (G2, a guard removed) survived. See section 4.

### 4. Faults I planted (20, beside the implementer's 22)
17 were caught by the tests of the repository. 3 survived:

| Fault | Result |
|---|---|
| G1 one touch completes | caught (outcomes_test: no RunConfirmationScreen) |
| G2 /run/completed shows the lines for any closed state | **survived** |
| G3 TX7 second when critical | caught (outcomes_test CHK-13: `less than <1476.0>` got `1620.0`) |
| R1 a refused list ignored | caught (confirmation_test) |
| R2 unplaced judgements dropped | caught (confirmation_test) |
| R3 steps skipped by the diver not listed | caught (confirmation_test) |
| R4 reason trimmed | caught (outcomes_test CHK-35) |
| R5 `cancelAll` before `beforeClosing` (abort) | caught (abort_cancel_test, 2 tests) |
| R6 `cancelAll` before the cancel write | caught |
| R7 a failed cancel goes home | caught |
| R8 TX4 offered after "not judged" | caught |
| R9 timers not saved, still opens | caught |
| R10 gone run: menu still offered | caught |
| R11 a timer with its end written also asked about (D66 (a)) | **survived** |
| R12 unreadable run: the TX7 button on the confirmation completes instead of aborting | **survived** |
| R13 unreadable run in progress: menu offers nothing | caught |
| R14 no `cancelAll` after the completion | caught |
| R15 `/run/completed` keeps the run under it | caught |
| R16 "reason not kept" never said | caught (2 files) |
| R17 worksheet judgements counted where `atThisRow` is false | caught (outcomes_test: `Expected <3> Actual <6>`) |

None of the three survivors records anything wrong:
- **G2:** the abort never pushes `/run/completed`.
- **R12:** the repository answers `CompletionNotJudged` for an unreadable run.
- **R11:** it only asks one question too many.

### Must be corrected before the merge
None.

### Should be corrected, can come later (Thursday's correction round)
1. **A refused completion stays on screen.** confirmation_screen.dart line 369 (`blockers = refused ?? view.blockers`) keeps the refused list for the life of the page. Probe U4: once the view no longer has a blocker, TX4 does not come back, and blockers already answered stay listed. Recommendation: clear `_refused` and `_notJudged` on each new read.
2. **The lines can be lost.** When the confirmation is removed while the completion write runs (`openRun`), the completion lands but TX5 and TX6 (line 172) are never shown (probe U5; confirmation_screen.dart lines 183-187 return when unmounted). D66 (b) accepted this for the trip. Recommendation: show the completed screen through the navigator when the state is gone.
3. **Three tests are missing:**
   - `/run/completed` with an ABORTED run shows no line (G2);
   - TX7 of an unreadable run on the confirmation opens the abort dialog (R12);
   - the first touch with a timer that is held or kept going asks nothing (R11).
4. **The real-data warning check counts only.** The gate test compares the NUMBER of warnings shown with the rows of `warningsOf`, not which warnings they are. Recommendation: compare (row, warning) pairs.
5. **Merge and texts.** Resolve the three registration conflicts at the merge. Decide which key holds TX7 (`closingAbortedOutcome` here, `historyOutcomeAborted` from H), with the content-drafter.

### Remarks
- The cancel does not drain the write queue of the run screen. A write in flight lands on a run that is gone. I found no path where it reaches the next run, which reuses the identifier (D65 (d)), at human speed. Not probed further.
- The two touches follow Arnaud's "Yes." to Q24. W8 (line 171 says one click) is still open and the tests say so.

### FOR WAVE 4
- **Device tester:**
  - The first touch of the big button stops the timers before the confirmation opens. If the diver then goes back, the timers stay stopped (D66 (a) asks first only for a timer that runs).
  - After a failed abort write, the timers are stopped and their alerts taken off; the run is still in progress.
  - Check on the phone that a timer alert touched during a completion does not leave the diver without TX5 and TX6 (Should, item 2).
- **Domain-checker of a whole run:** on the shipped list with invented readings, the confirmation shows 3, 4 and 5 warnings (nothing failed, R8 failed, R8 and R10 failed). The skipped steps are R15, R16, R17, R22, R23 and R46. The order of the blockers is the view's (R33 is listed before R30, R37 after R42): compare it with the sheet.

### Not reviewed
- The design of the confirmations and their accessibility (another reviewer).
- The texts and translations (the domain-checker).
- A real process kill in the middle of the transaction (not run).
- Anything on a device (not run).

### Questions for Arnaud
None.

Scratch: /tmp/claude-1000/s/999080772659/scratchpad/rv-trip-c-outcomes (faults.py, faults.json, faults.log, check.log.gz; the copy of the project is deleted).

**Verdict: merge**
