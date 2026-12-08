## Review of task R (the runs repository) from the angle of the judgement the view carries

**Verdict: merge.**

**What I read:** commit 830f1e3 (branch worktree-wf_e836e29a-cad-1, cut from 7ea7905). My checkout is `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_e836e29a-cad-6`, detached at that commit. `git rev-parse HEAD` gives 830f1e3ac82fda48ab6c956b6e16d5894cd6223c.

### tools/check.sh
- **Exit 0.** Last lines: `durable saving: 45 saves … median 9.95 ms`, `All tests passed!`, `PASS`, `EXIT 0`.
- Test report: `165 suites, 1 skipped test(s), 1 allowed`.
- Coverage: `13895 of 14321 lines = 97.03%`.
- `git status --short` printed nothing before the run, after it, and at the end.
- Full log: `/tmp/claude-1000/s/999080772659/scratchpad/rv-trip-r-judgement/check.log`.
- `python3 -I tools/gate.py` agrees with the implementer's figures: M5 has 14 requirements not proven out of 27, M6 6 of 11, M7 20 of 35.

### The seams
- No seam file changed: `runs_repository.dart`, `run_view.dart`, `run_row_parts.dart`, `timer_alerts.dart` and the route are absent from the diff.
- One interface member was added: `DiverData.runs()`, which is abstract. Its only implementers are `DatabaseApplicationData` and the test fixture `FixedApplicationData` (`test/support/app_fixtures.dart`), which R updated. It breaks none of S, P, A, G, C, E or H.
- Merge risk: S may also add a `runs` parameter to `FixedApplicationData`, which would conflict in `app_fixtures.dart`. Merge R first.

### My lens, point by point
My own probes ran on a real database seeded from the shipped files. The probe output was `/tmp/claude-1000/s/999080772659/scratchpad/rv-trip-r-judgement/probe.log` (the second probe run overwrote the first) and the probe sources are in `.../rv-trip-r-judgement/probes/`. After every answer they compared the view with `judgeRun` on the same snapshot: the warnings as a multiset, the not-judged entries, the "at least" form, the place of each warning and `hasCriticalWarning`. After completing, they compared what was shown with the recorded rows, the record's judgements and the skipped steps.

**1. The screen and the record agree: holds.**
- 0 differences across 17 runs (about 300 compared views): a clean run; the reading in air just under and exactly on LV3, LV4 and LV5, and exactly on and just over the C1 limit; the reading in oxygen just under and exactly on LV6, exactly on and just over the C3 limit; linearity exactly on 75 % and just under; a failed mandatory step (R35) and a failed optional step (R15); R35, R37 and R46 held 10 s; the battery under, on and 1 V under its limit; optional steps left unanswered.
- Each probe's limit values were read from the frozen copies, never typed by me.
- In every case the rows recorded at the closing equal `newWarningOf` of the warnings shown, the record shows the same judgements at the same places, and the skips listed before the completion equal the steps recorded as skipped.
- No shipped scenario produces any "not judged" entry, so the "at least" path never ran on the Sidewinder list.

**2. Frozen cell types and the date of the run: holds.**
- I edited all 7 editable levels after the start (age levels to 1, the others to 1000). The view is unchanged, and a new repository built after the edits gives the same view.
- The repository never reads the clock: there is no `DateTime.now`, clock or "today" in `database_runs_repository.dart`.
- The home screen half of this point is not R's code and I did not review it.

**3. Placement: holds.**
- Each warning sits on its value slot, its row, or its timer (`timedTestStopped`).
- Age warnings and the missing-manufacture-date warning sit on the first value about the cell, as `judgeRun` places them. The probe at limit −40, −10, −1, 0, +1 and +400 days showed the age judged at R10 identical, for every cell, to what the rules give on the values.
- Nothing is dropped.
- One thing is shown twice: every judgement on a worksheet cell is carried both at R11 and at R42 (12 drawn for 6 warnings). This follows the seam (the whole table at each row, each typed slot with "its judgement"), but it breaks "nothing placed twice". See "Should" 1.

**4. "At least" and "not judged": holds, and only the trial-file test covers it.**
- Code reading against rules.md 2.4.4 (rows R4.20, R4.31, R5.7): pairing by the same place, then the same key, else every warning of the place, matches those rows.
- An entry that would raise is never shown as nothing: it is either folded into the warning's `mayBeHigher` or drawn as "not judged".

**5. When the rules cannot judge: holds.**
- With the cell types copy overwritten behind the triggers:
  - `run()` gives `RunUnreadable` (with a null title);
  - `complete` gives `CompletionNotJudged`;
  - `abort` gives `RunAborted(true)` and records one `notJudgedAtClosing` row;
  - `record` gives `RecordUnreadable` with that row.
- When the rules throw, `run()` gives `RunUnreadable`.

**6. One computation each: holds, with copies of logic.**
- The timer is built once per row by `rowTimerOf` on the frozen row and cell types.
- The worksheet comes only from `worksheetTable`.
- Blockers and skips come only from `checkCompletion`.
- But `_hasTick`/`_tickOf` copy the private versions in `lib/rules/completion.dart` (identical today), and `_columnSpec.required` derives the requirement of a column itself (`?? const Known(true)`). See "Should" 6.

**7. Units: hold.**
- 14 depths typed in feet, from 0 to 12345.678 ft, are stored as exactly ft × 0.3048 and shown back as typed.
- 10 weights in pounds are stored as exactly lb × 0.45359237 and shown back as typed.
- 10 depths typed in metres, read under Imperial and then under Metric again, come back exact.
- A pressure of 200 typed under Imperial is stored and shown as 200 bar.
- Values survive closing and reopening the file.

### Faults I planted
Script: `.../rv-trip-r-judgement/faults.py`. Results: `.../rv-trip-r-judgement/faults.log`. I ran the three repository test files after each fault.

**Caught (6 of 15):**
- F4: a value's judgement placed on its row. The judgement test failed (`Expected: length 1, Actual: []`) and so did the at-least test.
- F7: the record without the recomputed "not judged" entries. The at-least test failed.
- F10: depths shown in the other unit with 1 decimal. The PLAT-31 test failed.
- F12: a default unit when the setting is not chosen. The PLAT-31 test failed.
- F13: no timer before the step has an answer. 3 tests failed.
- F14: skips listed despite blockers. The judgement test failed.

**Survived (9 of 15).** For each, the code is right but no test fails:
- F1: the same-key preference of the pairing removed (rules.md R4.31 case).
- F2: every judgement also added to its row, so drawn twice.
- F3: judgements with no place dropped (the record's `notJudgedAtClosing`).
- F9: a record warning always rebuilt from its stored fields (harmless).
- F11: a weight converted with the foot factor.
- F15: `blocksCompletion` ignoring the position, so every cell of a value is marked missing.
- F19: the cache of frozen copies not keyed by their text (`cancel` clears it anyway).
- F22: "not judged" entries with `wouldRaise` false also folded into an "at least".
- F23: a slot at a position with two cells given a target on the first cell (a guessed cell).

### Must be corrected before the merge
None.

### Should be corrected, can come later
1. **Correction round of Thursday — worksheet judgements counted twice.** Either the seam says that only the slot where `atThisRow` is true carries judgements, or wave 3 must count and list warnings only there. The test helper `warningsOf` uses a Set, which hides the duplicate.
2. **Thursday, R's tests — kill the surviving faults.** Add:
   - a count test: the warnings of `judgeRun` equal, one for one, the warnings placed with `atThisRow`, and no view holds a judgement twice (F2);
   - the record of an abort whose `notJudgedAtClosing` row lands in `unplaced` (F3);
   - the weight stored in kg from pounds (F11);
   - `blocksCompletion` per position (F15);
   - no target at a position with two cells (F23);
   - a same-key "at least" case and a `wouldRaise` false case on the trial files, rows R4.31 and R4.27 (F1, F22).
3. **Thursday — the record falls back to today's cells.** `_positionsOfRecord` (database_runs_repository.dart:771-795) uses the cells at the run date read again for a position with no stored value. The seam forbids this: run_view.dart:1330 says "nor by the cells at the date of the run read again". In the same way, R10 in a record takes the installation date and age from today's cell row. No value moves, but a cell corrected later changes what the record shows. Either align the seam text or show what was stored.
4. **Main session, rules or seam level, not R — an early abort records no age warning.** The age of a cell is judged only through a stored value. If the diver aborts before typing any reading, R10 showed the age warning but the record holds none. The seam's doc of `RunEntryCellAge` says as much. Decide whether that is acceptable.
5. **Next wave (E or S) — the unit setting before the first start.** Ask for Metric or Imperial before the first start. Otherwise the R24 weight typed meanwhile stays as text, is judged missing, and is not converted when the setting is chosen later: the diver must type it again.
6. **After the trip — one place for the tick logic.** Export `_hasTick`/`_tickOf` from completion.dart, and the requirement of a column from the rules, so the repository does not copy them.
7. **After the trip — failed step and short timer on one answer.** Pairing does not tell the failed-step entries (GR8/GR9) from the timed-test entries (GR10/GR11) by `what`, as rules.md 2.4.4 asks. It marks too many warnings "at least", never too few, and no shipped file has the case.

### Remarks
- An age warning shows both at R10 (through `judged`) and on the first value of the cell. Before any value is typed, only R10 shows it. This is consistent with D61 (f).
- A depth shown in the other unit keeps its trailing zero (`40.50`) and is cut to 2 decimals. Saving that shown number again drifts (32.81 ft gives 10.000488 m). No limit judges a depth.
- The NIST citation for 0.3048 and 0.45359237 still needs checking by the main session, as the implementer said.

### FOR THE NEXT WAVE
- The worksheet view is repeated at R11 and R42 with the same judgements. To count, list or summarise warnings (the final confirmation of C, the history of H), read only the slots where `atThisRow` is true, or count from `RecordUnreadable.recorded` and the recorded rows. Never walk the whole view.
- `hasCriticalWarning` is safe: it only asks whether a critical warning exists.
- A cell-age or missing-manufacture-date warning moves as values are typed. It sits on the first value about the cell in list order: R11 C1 once that is typed, on R42 C3 while only C3 is typed.
- The broken-copy `RunUnreadable` has a null `listTitle`.

### What I did not review
- The writes and the change signal (the other reviewer's lens).
- The history list.
- The home screen half of point 2.
- The domain correctness of `judgeRun` itself: I compared the view with it, not with REQUIREMENTS.md. A domain-checker is needed for that.
- No device part was involved.

### Questions for Arnaud
None.

The project copy is deleted. Kept in `/tmp/claude-1000/s/999080772659/scratchpad/rv-trip-r-judgement/`: `check.log`, `faults.log`, `faults.py`, `probe.log` and `probes/`.

**Verdict: merge.**
