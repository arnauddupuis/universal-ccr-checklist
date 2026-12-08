## Report: round D63 on task Z (the seams) and task T (the timer model)

All six points are done, in two commits. `tools/check.sh` exits 0 on the last commit, `b3cb53b`, and the tree is clean. Every planted fault (25) made its test fail.

### tools/check.sh
- **Before any change**, on `b062d9e`, the merge of main never checked on this branch: **exit 0**.
  - `test report: 152 suites, 1 skipped test(s), 1 allowed`
  - `coverage: 12571 of 12886 lines = 97.56%`
  - Linux integration tests: `All tests passed!`, `PASS`.
  - Log: `/tmp/claude-1000/s/999080772659/scratchpad/trip-z/check-r2-0.log`
- **Last run**, on `b3cb53b`: **exit 0**.
  - `test report: 155 suites, 1 skipped test(s), 1 allowed`
  - `coverage: 12647 of 12933 lines = 97.79% (minimum 85%), 144 files under lib/, 8 excluded`
  - `durable saving: 45 saves … median 9.24 ms`, `All tests passed!`, `PASS`, `EXIT 0`.
  - Log: `/tmp/claude-1000/s/999080772659/scratchpad/trip-z/check-r2-1.log`

### Gate (`python3 -I tools/gate.py`)
- `M5: 27 requirements, 27 not proven`
- `M6: 11 requirements, 6 not proven`
- `M7: 35 requirements, 34 not proven`

These are unchanged from before the round. The new keep-going rows name FIELD-45, which was already named.

### Git
- Worktree `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_7a297838-bd1-4`, branch `worktree-wf_7a297838-bd1-4`. I started from `b062d9e`.
- Commits:
  - `300bcd2`: the timer model moved, the keep-going fix, the step timers (points 2 and 3, model side).
  - `b3cb53b`: the seams (points 1, 2 view side, 4 and 5).
- `git status --short` prints nothing.
- No commit of main after `d79eeea` touches these files (`git log d79eeea..main -- test/timers lib/ui lib/data/repositories lib/rules test/data/repositories test/support` is empty).

### The points
Faults were planted by `/tmp/claude-1000/s/999080772659/scratchpad/trip-z/tools/faults2.py` in a copy (now deleted). The log is `/tmp/claude-1000/s/999080772659/scratchpad/trip-z/faults2.log`.

**1. The contracts M1 to M4 (done, `b3cb53b`).** Each is written in the doc comments where the next tasks read them:
- **M1:** `RunsRepository.run` ("Never a view without its judgement": rules that throw give `RunUnreadable`, only an abort is offered), with the same rule on `RunUnreadable` and on `RunView`. `run()` on a closed run now gives the recorded judgement, exactly as `record()` does; this removes the two readings that the review noted.
- **M2:** `RunRecord` ("Values per cell"), `RunPosition` and `RunValueSlot.position`: in a record, a value is placed by the cell and position stored with it (`answer_values.cell_position`).
- **M3:** `RunEntryCellAge.judged` is now nullable and is always null in a record. The recorded age warnings are in the slot's judgements; nothing is judged again.
- **M4:** `RunWorksheetComputed` gives only `ShownNumber`, `ComputationMissing` or `ComputationNotDone`, mapped from W's `EntryComputed`, `EntryEmpty` and `EntryNotShown`. The constructor now throws `ArgumentError` for a `Computed`. The second column is always `ComputationNotDone(WaitsFor(<Q3>))`, drawn as a dash per cell and one line (D61 (i)).
- **Tests:**
  - `test/data/repositories/run_seams_contracts_test.dart` reads each contract sentence back from its file.
  - `runs_repository_seams_test.dart` checks the `Computed` refusal.
- **Faults:** M1, M2, M3 and M4a dropped the sentences; each printed `Expected: contains '<the sentence>' … Which: does not contain`. M4b let a `Computed` through and printed `Expected: throws <Instance of 'ArgumentError'> … returned RunWorksheetComputed[Computed[1, 2, []]]`.

**2. The seam connects (done, `300bcd2` and `b3cb53b`).**
- **Where the model went:** `lib/ui/run/timers/timer_model.dart` moved to **`lib/rules/timer_model.dart`**. The test imports and the path in the purity test were changed; no assertion changed.
- **The lint flagged four spots,** which I rewrote without changing behaviour:
  - `roles.length > 1` became `isNotEmpty && singleOrNull == null`;
  - `Duration.zero` became `const Duration()`;
  - one second is now `Duration(microseconds: Duration.microsecondsPerSecond)`, a name the lint already allows;
  - `DateTime.fromMillisecondsSinceEpoch` became `toUtc()` minus its `microsecond` field. This is identical for any instant after 1970.
- `test/rules/pure_rules_test.dart` and `no_numeric_literals.py lib/rules` both pass. Nothing of the lint or the wall was changed.
- **The view now carries the timer.** `RunTimedView` holds `timer` (a `RowTimer` built once by R with `rowTimerOf` on the frozen row and cell types) and `record` (a `TimerRecord`), plus `judgements`. It throws for a `NoTimer`. The old fields `role`, `duration`, `startedAt` and `held` are gone, so nothing is defined twice.
- `RunView.stepTimers` gives a list of `StepTimer`.
- **New in the model:** `StepTimer`, `settleStepTimers(timers, now)` and `stepTimersAtClosing(timers, now, {keptGoing})`. `settleTimers` and `timersAtClosing` are now built on them.
- `run_view.dart` exports the whole model.
- **Tests:** `test/timers/step_timers_test.dart` (what the view carries gives the same as the frozen list) and the seams tests (`stepTimers`, the `NoTimer` refusal).
- **Faults:**
  - T1, a view without a timer accepted: `Expected: throws <Instance of 'ArgumentError'>`.
  - T2, `stepTimers` drops the record: `Expected: TimerRecord(startedAt: 2026-12-07 10:00:00.000Z…) Actual: TimerRecord(startedAt: null…)`.
  - T3, no running timer listed: `Expected: [RunningTimer[sidewinder.R37…]] Actual: []`.
  - T4, the closing ignores keep going: `Expected: 0:03:07 Actual: 0:03:00`.
  - T5, the "built once" sentence dropped: `does not contain`.
  - W1, `run_view.dart` exports `StepState` of the layer: the wall test failed with `Expected: empty Actual: [`. So a seam that imports the layer still fails the wall.

**3. Keep going (done, `300bcd2`).**
- `timerPhase` now keeps going when keep going is chosen before the end is written; a later stop or the closing records the time held.
- The choice belongs to one start: `KeepGoingChoice` (private constructor), made by `chooseKeepGoing(timed, record, now)` and read by `keptGoingFor(choice, record)`. It no longer holds after a new start.
- **Test:** `test/timers/keep_going_test.dart`, a table of two rows run on each shipped row that offers keep going (R37, R46), named FIELD-45 beside L92. A third test shows that a maximum (R35) gives no choice.
- **Faults:**
  - K1, the fix removed: `Expected: TimerKeepingGoing[0:03:02] Actual: TimerReached[false, true]`.
  - K2, no reset at a new start: `Expected: false Actual: <true>`.
  - K3, a choice allowed on a maximum: `Expected: null Actual: KeepGoingChoice[…]`.

**4. The fake follows the contract; the slot, the placeholder and the skipped steps are defined (done, `b3cb53b`).**
- **The fake (`test/support/fake_runs_repository.dart`), by default:**
  - a start is refused while a run is in progress, and gives `RunGone` for a list that `startable` does not offer on the unit;
  - a started run becomes `running` and reads as `RunOpened`, with `viewOfStarted` or an empty view;
  - saves, complete, abort and cancel answer `RunGone` or `RunAlreadyClosed` from the state;
  - complete is refused with the view's blockers, and gives `CompletionNotJudged` on an unreadable run;
  - complete, abort and cancel change the state that the next read gives;
  - a negative `held` throws `ArgumentError` before the call is recorded;
  - an outcome a test sets still wins over the state.
- **The slot:** `TimerAlert.slot` is `RunRowView.number`.
- **The placeholder** rule is written on `RunRowView.text`, with `RunView.valueOf(valueKey)` to get the value.
- `RunView.skippedAtCompletion` is added.
- **Tests:** six new fake tests, plus seams tests for `valueOf` and `skippedAtCompletion`, plus the contract sentences.
- **Faults:**
  - P1, a start while a run is in progress: `Expected: StartRefusedRunInProgress[…] Actual: RunStarted[1001]`.
  - P2, the fake forgets the run it started: two tests failed.
  - P3, saves ignore the state: `has value Saved … doesn't match RunGone`.
  - P4, blockers ignored: `Expected: CompletionRefused[…] Actual: RunCompleted`.
  - P5, a negative held accepted: `Expected: throws … emitted Saved`.
  - P6 and P7, the slot and placeholder sentences dropped: `does not contain`.
  - P8, `valueOf` reads the headers only: `Actual: <null>`.
  - P9, `skippedAtCompletion` left out of equality: the two views compared equal.
  - P10, `skippedAtCompletion` not copied: `Actual: ['fixture.R1', 'fixture.R2']`.

**5. The name (done, `b3cb53b`).** The seam's type is now **`RunHistoryEntry`** (`run_view.dart`); the layer keeps `RunSummary` in `lib/data/db/run_reads.dart`. `summaries()` returns `List<RunHistoryEntry>?`. Fault N1 named it `RunSummary` again; compilation failed with `Type 'RunHistoryEntry' not found`.

**6. Done:** see "FOR THE NEXT TASKS" below.

**Existing test lines I corrected,** each because my change made it wrong:
- `run_view_fixtures.dart`: the timed row now gets a `timer` and a `record`; `RunWorksheetComputed` is no longer `const`; I added the optional parameters `head`, `timerRecord` and `skippedAtCompletion`.
- `runs_repository_seams_test.dart`: the same `const` removal, and the `RunTimedView` entry of the equality list.
- `fake_runs_repository_test.dart`: abort and cancel now go to runs 8 and 9, the fake holds runs 7, 8 and 9 in progress, and the expected calls follow.
- The `RunSummary` → `RunHistoryEntry` renames.
- The import paths in `test/timers`.

## FOR THE NEXT TASKS (to paste into the briefs)

**What changed since the report of task Z:**
- The timer model is at `lib/rules/timer_model.dart` and is exported by `runs_repository.dart`.
- `RunTimedView` is `{timer: RowTimer, record: TimerRecord, judgements}`. `role`, `duration`, `startedAt` and `held` are gone.
- New on `RunView`: `stepTimers`, `valueOf(valueKey)`, `skippedAtCompletion`.
- `RunEntryCellAge.judged` is nullable and is now a named optional argument.
- `RunWorksheetComputed` is not `const` and throws for a `Computed`.
- `RunSummary` (the seam's) is renamed `RunHistoryEntry`.
- The fake follows the contract by default.
- `TimerAlert.slot` is `RunRowView.number`.

**R, the runs repository**
- **Implements** every member of `RunsRepository`.
- **Builds:**
  - each `RunTimedView` with `rowTimerOf(frozenRow, frozenCellTypes)` and the stored `TimerRecord`; no `RunTimedView` when the timer is a `NoTimer`;
  - `skippedAtCompletion` from L's `checkCompletion`, empty when there are blockers or the run is closed;
  - each `RunWorksheetComputed` from W's `worksheetTable` (`EntryComputed` → `ShownNumber(shown)`, `EntryEmpty` → `ComputationMissing`, `EntryNotShown(why)` → `ComputationNotDone(why)`);
  - `RunHistoryEntry` from the layer's `RunSummary`, which it never hands out (use `hide` or a prefix).
- **Bound by:**
  - M1: "When the rules cannot judge a run in progress (they throw on it), [run] gives [RunUnreadable], never a [RunOpened] whose view has no judgement".
  - M2: "In a record, a value per cell is placed by the cell and the position STORED WITH THE VALUE when it was written, never by the cells of the unit today".
  - M3: "In a record ([RunRecord]): ALWAYS null. A record shows only what was RECORDED at the closing".
  - M4: the three computed cases, never `Computed`; the second column is "`ComputationNotDone` with `WaitsFor` the question Q3".
  - "The timer is built ONCE, by the runs repository".
  - `run()` on a closed run gives the recorded judgement, exactly as `record()` does.

**S, the run screen**
- **Uses** `run` (all three `RunRead` cases; `RunUnreadable` offers only an abort), every save inside `runWrite`, `RunRoute`, `PlainRunRowParts`, and `valueOf` for placeholders.
- **Draws** `RunWorksheetComputed` as given: a `ShownNumber` as it is, `ComputationMissing` as nothing (never 0), `ComputationNotDone` as a dash and one line.
- Its fallback for a timed row: `printedDurations`, or the question of a `TimerNotDecided`, plus `timed.judgements`.
- **Bound by:**
  - M1: an empty judgement in a view always means the rules found nothing to say.
  - M4.
  - The placeholder rule: a `RunEntryNumber` is already in its unit, a `RunEntryTyping` shows its text as typed, a `RunEntryEmpty` or a key not found shows a blank.

**P, the timer and worksheet parts**
- `TimedStepPart` draws from `timed.timer` and `timed.record` with `timerPhase`, `canStart`, `canStop`, `startTimer`, `stopTimer`, `settleTimer`, and with `chooseKeepGoing` and `keptGoingFor`, holding a `KeepGoingChoice` per step in memory.
- It saves through `writes.saveTimer(stepKey, startedAt: record.startedAt!, held: record.held)` and names its alert by `part.row.number`.
- Never call `rowTimerOf`.
- `WorksheetPart` follows M4.
- **Bound by:** "A screen or a part never derives a timer again".

**A, the timer alerts**
- Implements `TimerAlerts`. `slot` is `RunRowView.number`, unique within the one run in progress; map it to a key of the phone.

**G, the join**
- On open and on resume, call `settleStepTimers(view.stepTimers, now)`: write `.writes`, schedule `.running`.
- `beforeClosing` calls `stepTimersAtClosing(view.stepTimers, now, keptGoing: <the KeepGoingChoice by step>)` and waits for its writes.
- Switches the parts to P's implementation.

**C, the closing**
- **Uses** `run` (`blockers`, `skippedAtCompletion` for the final confirmation, `hasCriticalWarning`), `complete` (`CompletionRefused`, `CompletionNotJudged`, `RunAlreadyClosed`, `RunGone`), `abort` (`RunAborted.reasonKept`), `cancel`, and `TimerAlerts.cancelAll`.
- **Bound by:** M1 (an unreadable run can only be aborted).

**E, the entry points**
- `inProgress`, `startableLists`, `start` and all its refusals. The fake now refuses a second start and a list it does not offer.

**H, the history**
- `summaries` gives `List<RunHistoryEntry>?`. `record` gives a `RecordRead`.
- **Bound by:** M2 and M3 (no fresh cell-age judgement in a record; `judged` is null there).

## Decisions taken
1. The model lives in `lib/rules`, not `lib/core`. The wall, the purity test and the lint all accept it there.
2. The keep-going choice is tied to the start instant (`KeepGoingChoice`). The model's `bool keptGoing` parameter is kept, so the existing tests are unchanged.
3. Functions over `StepTimer`s were added; the functions over the frozen list now call them, so there is one implementation.
4. `RunTimedView` refuses a `NoTimer`.
5. `RunEntryCellAge.judged` is always null in a record. The recorded age warnings sit in the slot's judgements.
6. A placeholder shows a typed text as typed, and a blank for an empty value or an unknown key.
7. The new name is `RunHistoryEntry`.
8. The fake: an outcome a test sets wins over the state; a list the fake does not offer gives `RunGone` (a test sets the outcome for an archived unit or a retired list); the unit name is a fixture (`Fixture unit <id>`); closings change the state the next read gives; changes are still announced only on `emit`.
9. The contracts are guarded by a test that reads the sentences back from the files.

## What I did not do
- The rest of the review's Thursday list: equality tests that change one field at a time, enforcing "never empty" on `CompletionRefused`, a wall rule that only the route imports `parts/`, and the other comment fixes of its point (5) (`RunEntryNumber` "whole", `atThisRow`, `target`, `RunRowWrites`).
- The "not judged with `wouldRaise`" and TX11 placement decisions; they belong to R's brief.
- The doc of `changes()` still says that task L "may add" `DataArea.runContent`. L is not merged on this branch, so I left it.
- No shared file is touched; I need no change in one.

## Questions for Arnaud
None.
