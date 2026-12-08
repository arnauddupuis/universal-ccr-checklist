## Review of task Z (the seams of the trip build)

**Reviewed:** commit 469fd7d, diff b1869aa..469fd7d (15 files, +3539). I read it in my own worktree `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_7a297838-bd1-8`, detached at 469fd7d (`git rev-parse HEAD` = 469fd7d648c8…, `--show-toplevel` = that worktree).

### tools/check.sh
- `git status --short` was empty before the run and empty after it.
- **Exit 0.** The last lines were `coverage: 12296 of 12569 lines = 97.83% (minimum 85%), 142 files under lib/, 8 excluded`, then the Linux integration tests: `All tests passed!` and `PASS`.
- Log: `/tmp/claude-1000/s/999080772659/scratchpad/rv-trip-z/check.log`.
- `python3 -I tools/gate.py` gives `M5: 27 requirements, 27 not proven`, `M6: 11 requirements, 11 not proven`, `M7: 35 requirements, 34 not proven`. That is as expected: the seams prove no requirement, and none of their tests names one.
- Not run: nothing here needs a device.

### Faults I planted (15, in a scratch copy; seam tests and fake tests)
**Caught (10):**
- Z1: `hasCriticalWarning` counts a warning-level warning as critical.
- Z2: `unplaced` is not searched.
- Z3: skip is offered on any step that is not mandatory, so on an undecided tick too.
- Z4: `rows` gives the sections before the headers.
- Z9: the fake's `run` ignores its map.
- Z10: the fake's `record` ignores `readFailure`.
- Z11: `NoTimerAlerts.showNow` returns true.
- Z13: the fake's default abort says the reason was not kept.
- Z14: the timer judgements are dropped from the critical search.
- Z15: an "at least" with no reason is accepted.

**Survived (5):**
- Z5: `RunValueSlot` equality ignores `blocksCompletion`.
- Z6: `RunBlocker` equality ignores `position`.
- Z7: `RunWarningAtLeast` equality ignores `mayBeHigher`.
- Z8: `CompletionRefused` does not copy its list.
- Z12: `TimerAlert` equality ignores `body`.

Why they survived: the "compared by what it holds" test only checks that a value equals itself; it never changes one field. Low impact, because `ReadingViewModel` does not drop reads that compare equal (`reading_view_model.dart:229`).

### Lens point by point
**(4) The wall holds.**
- I added a probe screen in `lib/ui/run/` that uses `RunsRepository`, `RunRoute`, `TimerAlerts`, `Now`, both closing stubs and `PlainRunRowParts`. `dart analyze` found no issues and `screens_reach_the_repositories_test.dart` passed (62 tests).
- I then made `run_view.dart` import and export `StepState` from `lib/data/db`. The wall test failed: "no file that a screen may import hands out a declaration of the layer… [E] Expected: empty".

**(7) The parts slot holds, with one gap.**
- With `PlainRunRowParts` the screen is whole: the view carries `timed`, `printedDurations`, the worksheet `lines` and `filledHere`, so it can draw its own fallback.
- `run_row_parts.dart` imports no part.
- Gap: nothing stops a file of `lib/ui/run/` from importing `parts/` directly. I added such an import to the probe and the wall test and run_seams test still passed.

**(3) The outcomes are complete.**
- Each call has its own sealed family and no diver-caused case is an exception.
- `CompletionRefused` carries every blocker with `stepKey`, `valueKey` and `position`.
- Its comment says "never empty", but nothing enforces it, while `RunWarningAtLeast` does enforce its own rule.

**(2) Walking the shipped Sidewinder file:** almost every row kind has a member. These are missing or loose:
- **R9 `{sidewinder.V1}`.** R9's text holds the placeholder but R9 has no values: the value belongs to R4 (`assets/checklists/sidewinder.json:267-276`). No member says where a placeholder's value lives, so S, and H in read-only mode, must each search `rows` for it. Nothing tells them that the number is already converted to the shown unit and that an empty one shows a blank.
- **WP2, the "/ .21" column.** `RunWorksheetComputed(Computation)` also allows `Computed`, an exact fraction that the screen would then have to format itself. D61 (i) asks for a dash and one line.
- **The battery.** The view has no name for battery B1, which is acceptable since the row text names it.
- **The worksheet line** carries a cell id but no cell name. Map M6 W-F asks for "the sensor name".
- **The rest is served:** headers by setting and in bar; the unit not decided (V17); ticks with `maySkip`; required values as `Decided<bool>`; one cell, no cell or two cells at a position; the cell age (R10); notes and child notes (`parentKey`); reminders with no tick; timers through `DurationResolution`; free notes; the three levels, "at least" and "not judged" with its reason.

**(1) Needs that no member serves:**
- **C:** the final confirmation lists "skipped, including optional left unanswered" (map M7 E.2, P12). No member gives that list, so C must compute the completion rule itself. A judgement that failed before `complete` is also undefined (see M1 below).
- **P and A:** `TimerAlert.slot` is "the place of its row in the frozen list… from 0". The view drops the rows whose hardware does not apply and gives no frozen index, so P cannot compute that number from what it holds.
- **G and E:** served (`RunTimedView`; `inProgress`, `startableLists`, `start` and its refusals).
- **H:** served, apart from the two record points M2 and M3 below.
- **No member is unused.**

**(5) Comments that two implementers can read two ways:**
- `run()`: "the judgement of the rules as it stands NOW", against `RunView`: "for a closed run it is what the closing recorded".
- `RunEntryNumber`: "A whole number typed" reads as "an integer".
- `RunWorksheetTyped.atThisRow` repeats `RunWorksheetColumn.filledHere`, so there are two sources of truth.
- `RunValueSlot.target`: "null when nothing can be saved" does not mention the cell age (R10).
- `RunRowWrites` lists only `Saved`, `RunAlreadyClosed` and `RunGone`, but `SaveOutcome` has five cases. Every save site must also handle `RefusedCellsAtDate`, which only `saveDateTime` can return.

**(6) The fake is kinder than the contract** (`test/support/fake_runs_repository.dart`):
- `start` returns `RunStarted` while `running` is set; the contract says `StartRefusedRunInProgress`.
- A started run is added to neither `running` nor `runs`, so a run started through the fake then reads as `RunGone`.
- Saves give `Saved` on a run that is gone or closed.
- `complete` gives `RunCompleted` even when the view's `blockers` are not empty.
- `saveTimer` accepts a negative `held` instead of throwing.

All of these can be set by hand, but a test that forgets to set them passes against behaviour the real repository will not have.

### Must be corrected before the merge (comment sentences only, about 30 min, no signature changes)
- **M1. A judgement that fails on a run in progress is undefined.**
  - No `RunRead` case says it. If R reads that as `RunOpened` with no judgements, the diver sees no warning and `hasCriticalWarning` is false.
  - Write: "When the rules cannot judge the run, `run()` gives `RunUnreadable` (only an abort is offered), never a view without its judgement."
- **M2. The record of a closed run** (`RunRecord` and `RunPosition` comments).
  - Write: "In a record, a value per cell is placed by the cell and position stored with the value when it was written, never by the cells of the unit today."
  - Why: `answer_values.cell_position` says "the past record must not change with" a cell correction (`lib/data/db/schema.drift:322-325`). The current comment, "at the date of the run", leads R to recompute from today's cells table, so a cell corrected in M4 would move or hide values in the history.
- **M3. The cell age in a record.**
  - `RunEntryCellAge.judged` is a fresh judgement. In a record it can show a cell-age warning that the closing never recorded: `judgeRun` judges a cell's age only through a value stored about that cell (`lib/rules/judge_run.dart:1196-1210`). That breaks `RunRecord`'s own rule, "never shown".
  - Write that in a record, `judged` holds only what was recorded, or nothing.
- **M4. The computed worksheet cells.**
  - Write: "R gives `ShownNumber`, `ComputationMissing` or `ComputationNotDone`, never `Computed`. WP2 gives `ComputationNotDone(WaitsFor(<Q3>))` and the screen draws a dash and one line (D61 (i))."

### Should be corrected, can come later
- **Tonight or in the wave 2 briefs:**
  - Make the fake follow the contract by default: refuse a start while `running` is set; record a started run; return `RunGone` or `RunAlreadyClosed` from its state; refuse `complete` with the view's blockers; throw on a negative `held`.
  - Define `TimerAlert.slot` as `RunRowView.number`.
  - Put the R9 placeholder rule in the comment, ideally with a getter `RunView.valueOf(valueKey)`.
  - Add `RunView.skippedAtCompletion`, filled by R from L's `checkCompletion`.
- **In R's brief:** decide whether a "not judged" entry with `wouldRaise` stays beside its `RunWarningAtLeast`, and which row's `shows` holds TX11 (only where C4 is shown, map M6 O7).
- **Thursday's correction round:**
  - Equality tests that change one field at a time (Z5 to Z8, Z12).
  - Enforce "never empty" in `CompletionRefused` and `RefusedCellsAtDate`.
  - A wall rule: only the route file imports `lib/ui/run/parts/`.
  - The comment fixes listed in (5).
- **After the trip:** a cell name in `RunWorksheetLine`, and a narrower save outcome type for the saves that cannot meet `RefusedCellsAtDate`.

### Remarks
- I checked the implementer's departures from the plan against the code and they are right:
  - the wall forbids `StepState`, `RunStatus` and `MeasurementSystem` in a seam (proven above);
  - D61 (d) asks for one repository.
- An abort keeps going when its reason cannot be stored (`reasonKept: false`). C must then say so on screen.

### FOR THE NEXT WAVE
- **R:**
  - Implements M1 to M3 as written above.
  - `RunWarningAtLeast` throws on an empty `mayBeHigher`, so build it only from `NotJudged.wouldRaise` pairs.
  - Must add `DatabaseRunsRepository` to `wall.dart` after J.
- **S:**
  - Every write returns `WriteOutcome<SaveOutcome>`, so handle all five cases.
  - The fake announces a change only when the test calls `emit`.
- **P:** gets `Now` and `TimerAlerts` through its constructor, not through `RunPartContext`.
- **C:** must call `beforeClosing` before the confirmation opens and before an abort, and `TimerAlerts.cancelAll` after the closing.

### Not reviewed
- The domain values: the seams hold none.
- `docs/step-5/requirements-coverage.md` and the requirements trace, since no requirement is proven at this milestone step.

### Questions for Arnaud
None.

**Verdict: do not merge yet.** M1 to M4 are comment sentences only, about 30 minutes; merge once they are in.
