## Second small round on task Z (the seams): report

All six points are done in one commit, `3bcbbb8`. `tools/check.sh` exits 0 on it and the tree is clean. Each of the 11 faults I planted made its test fail.

### tools/check.sh
- **Before any change**, on `9632c1c` (the merge with main, never checked until now): **exit 0**. Nothing failed.
  - `test report: 161 suites, 1 skipped test(s), 1 allowed`
  - `coverage: 13219 of 13503 lines = 97.90%`
  - The Linux integration tests end with `All tests passed!` and `PASS`.
  - Log: `/tmp/claude-1000/s/999080772659/scratchpad/trip-z/check0.log`
- **Last run**, on `3bcbbb8`: **EXIT 0**.
  - `test report: 162 suites, 1 skipped test(s), 1 allowed`
  - `coverage: 13224 of 13509 lines = 97.89% (minimum 85%), 150 files under lib/, 8 excluded`
  - `durable saving: 45 saves … median 9.12 ms`, then `All tests passed!` and `PASS`.
  - Log: `/tmp/claude-1000/s/999080772659/scratchpad/trip-z/check3.log`
- **Gate:** `M5: 27 requirements, 26 not proven`; `M6: 11 requirements, 6 not proven`; `M7: 35 requirements, 29 not proven`.
  - These differ from the last report because of main (L and J). My new tests name no requirement.

### Git
- Worktree: `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_7a297838-bd1-4`, branch `worktree-wf_7a297838-bd1-4`.
- Started from `9632c1c`. One commit: `3bcbbb8`.
- `git status --short` prints nothing.
- No edit or commit that was not mine appeared while I worked.

### The points
**1. check.sh on the merge (done).** Exit 0 before any change, so there was nothing to correct.

**2. The keep-going holder (done, `3bcbbb8`).**
- **What it is:** `RunKeepGoing` in `lib/ui/run/run_row_parts.dart`, with:
  - `KeepGoingChoice? of(String stepKey)`
  - `void choose(String stepKey, KeepGoingChoice choice)`, which replaces an earlier choice of that step
  - `void forget(String stepKey)`
  - `Map<String, KeepGoingChoice> get byStep`: an unmodifiable copy, as it stands when read
- **Where it sits:** `RunPartContext` gains `required RunKeepGoing keepGoing`.
- **Its doc says:**
  - who creates it: the run screen, one for the life of the screen of a run;
  - who reads and writes it: the timed step part, by step key, never in its own State;
  - who reads all of it: the join, before a closing, with `keptGoing: keepGoing.byStep`;
  - how long it lives: a row that scrolls away keeps its choice; a screen left and found again starts with none (D61 (h));
  - that a new start resets the choice: the part calls `forget`, and `keptGoingFor` never lets a choice hold for another start.
- `TimedStepPart`'s doc follows.
- **Tests:**
  - The fake context of `test/ui/run/run_seams_test.dart` now has a holder. The plain slot, `TimedStepPart` and `WorksheetPart` compile and run with it, and the holder stays empty.
  - New file `test/ui/run/run_keep_going_test.dart`, on the shipped R37 and R46 timers built by the model. It covers: read, replace and forget; `byStep` is a copy that cannot be changed; the holder outlives the context of a row and a new holder has none; the closing with `byStep` records the time really held, and without a choice the duration; a new start resets the choice.
- **Faults:**
  - K1, `byStep` gives the live map: `Expected: {'sidewinder.R37': …} Actual: {}`.
  - K2, `forget` does nothing: `Expected: null Actual: KeepGoingChoice…`.
  - K3, `choose` keeps the first choice: `Expected: …09:33:17.250Z Actual: …09:30:15.250Z`.
  - K4, the field removed from the context: compilation failed, `No named parameter with the name 'keepGoing'`.

**3. The second column of the worksheet (done, `3bcbbb8`).**
- The sentence "is always this case" is gone from `RunWorksheetComputed` (`run_view.dart`). The contract now reads:
  - "once the reading it is computed from is typed, the repository gives a computation not done, which waits for the question (`ComputationNotDone` with `WaitsFor` the question Q3), drawn as a dash and ONE line under the table that its display is not decided";
  - "while that reading is missing, it gives a computation that waits for a reading ([ComputationMissing]), drawn as nothing, like every computed cell."
- The contract test reads both sentences back: `test/data/repositories/run_seams_contracts_test.dart`.
- **Faults:** M4 and M4b each printed `does not contain '<the sentence>'`.

**4. The three "should, tonight" items (done, `3bcbbb8`).**
- **No number, no alert.** `TimerAlert.slot` now says "A timed row whose number is null gets no alert: the caller makes no [TimerAlert] for it, schedules and shows nothing, and never invents a slot". The same rule is on `RunTimedView` and on `TimedStepPart`. Contract test; fault A: `does not contain`.
- **A value on a header row.** `fixtureRunView(headerValues:)` is a new optional parameter. The new test in `runs_repository_seams_test.dart` is "a value on a HEADER row is found by its key too". Fault F3 (`valueOf` skips the headers) is now caught: `Actual: <null>`.
- **The abort of an unreadable run.** `RunUnreadable` says "An abort is offered only when [RunHead.state] of [head] is [RunState.inProgress]", and that a closed unreadable run offers no control (an abort of it gives `RunAlreadyClosed`). The doc of `run()` points to it. Contract test; fault U: `does not contain`.

**5. The export without the timer-building functions (done, one line, `3bcbbb8`).**
- `run_view.dart` now has `export '../../rules/timer_model.dart' hide rowTimerOf, settleTimers, timersAtClosing;`. The analyzer and the wall test accept it, and the repository can import the model directly.
- **Probe in a copy:** a `lib/ui` file that imports only `runs_repository.dart` gets `Undefined name 'rowTimerOf'`, `'settleTimers'` and `'timersAtClosing'`. `settleStepTimers`, `stepTimersAtClosing` and `chooseKeepGoing` stay reachable.
- **Test:** the contract test reads the hide list of the export. Faults X (no hide) and X2 (one name less) failed it: `Actual: <null>` and `does not contain 'timersAtClosing'`.
- **The doc of `changes()`** no longer says "L may add". It now names `DataArea.runs` (start, complete, abort, cancel, date or time) and `DataArea.runContent` (every field save, and the date or time), checked against `drift_local_database.dart` (`_fieldSaved`, `saveRunDateTime`).

**6.** See "FOR THE NEXT TASKS" below.

**Existing test lines I corrected:** the context in `run_seams_test.dart` gains `keepGoing: RunKeepGoing()` (the field is required), and the M4 contract row is replaced. No assertion was weakened.

The fault script is `/tmp/claude-1000/s/999080772659/scratchpad/trip-z/tools/faults3.py` and its log `/tmp/claude-1000/s/999080772659/scratchpad/trip-z/faults3.log`. The copy is deleted.

## FOR THE NEXT TASKS (replaces the earlier section)

**What changed since the report of task Z:**
- **The timer model** is at `lib/rules/timer_model.dart`.
  - `runs_repository.dart` and `run_view.dart` export it WITHOUT `rowTimerOf`, `settleTimers` and `timersAtClosing`. A screen cannot reach them through the repository.
  - The runs repository imports the model directly.
- **`RunTimedView`** is `{timer: RowTimer, record: TimerRecord, judgements}`. `role`, `duration`, `startedAt` and `held` are gone.
- **New on `RunView`:** `stepTimers`, `valueOf(valueKey)` (headers included) and `skippedAtCompletion`.
- **`RunEntryCellAge.judged`** is nullable and is a named optional argument.
- **`RunWorksheetComputed`** is not `const` and throws for a `Computed`.
- **The seam's `RunSummary`** is renamed `RunHistoryEntry`.
- **The fake** follows the contract by default. It does NOT play back a saved timer.
- **`TimerAlert.slot`** is `RunRowView.number`. A timed row whose number is null gets no alert.
- **NEW: `RunPartContext.keepGoing`**, a `RunKeepGoing` (`of`, `choose`, `forget`, `byStep`): one holder per screen of a run.
- **`changes()`:** a screen of a run listens to `DataArea.runs`, `DataArea.runContent` and `DataArea.settings`. A list of runs listens to `runs` and `settings`.

**R, the runs repository**
- **Implements** every member of `RunsRepository`, and imports `lib/rules/timer_model.dart` directly for `rowTimerOf`.
- **Maps each entry of `worksheetTable`:**
  - `EntryTyped` → `RunWorksheetTyped` with its slot;
  - `EntryPrinted` → `RunWorksheetPrinted`;
  - in a column the diver types, `EntryEmpty` → `RunWorksheetTyped` whose slot holds `RunEntryEmpty`;
  - in a computed column, `EntryEmpty` → `ComputationMissing`, `EntryComputed(shown, _)` → `ShownNumber(shown)`, and `EntryNotShown(why)` → `ComputationNotDone(why)`.
- **Builds:**
  - a `RunTimedView` only on a row that `rowTimerOf(frozenRow, frozenCellTypes)` does not give as `NoTimer`, with the stored `TimerRecord`;
  - `skippedAtCompletion` from L's `checkCompletion`, empty when there are blockers or the run is closed;
  - `RunHistoryEntry` from the layer's `RunSummary`, which it never hands out (use `hide` or a prefix).
- **Tests** its `run()` with the model on the shipped R35, R37 and R46, and feeds the time held to `judgeRun`.
- **Bound by:**
  - M1: "When the rules cannot judge a run in progress (they throw on it), [run] gives [RunUnreadable], never a [RunOpened] whose view has no judgement".
  - M2: "In a record, a value per cell is placed by the cell and the position STORED WITH THE VALUE when it was written, never by the cells of the unit today".
  - M3: "In a record ([RunRecord]): ALWAYS null. A record shows only what was RECORDED at the closing".
  - M4: never a `Computed`. The second column gives `ComputationNotDone(WaitsFor(<Q3>))` once the reading it is computed from is typed, and `ComputationMissing` while that reading is missing.
  - "The timer is built ONCE, by the runs repository".
  - `run()` on a closed run gives the recorded judgement, exactly as `record()` does.

**S, the run screen**
- **Uses:**
  - `run` in all three `RunRead` cases. A `RunUnreadable` offers an abort ONLY when `head.state` is `RunState.inProgress`, and nothing else; a closed unreadable run offers no control.
  - Every save inside `runWrite`, `RunRoute`, `PlainRunRowParts`, and `valueOf` for placeholders (headers included).
- **Creates ONE `RunKeepGoing`** for the life of the screen of a run (in the State of the screen, never in a row) and passes that same holder in every `RunPartContext`. A screen left and found again starts with a new one.
- **Draws:**
  - a `RunWorksheetComputed` as given: a `ShownNumber` as it is; a `ComputationMissing` as nothing, never 0; a `ComputationNotDone` as a dash, with ONE line under the table for the second column;
  - `RunEntryCellAge.judged == null` as the age and the dates with no judgement.
- **The fallback of a timed row** is drawn from `timed.timer`:
  - for a `TimedRow`, its `duration` (number, unit, kind);
  - for a `TimerNotDecided`, its question;
  - for a `TimerNotSupported`, its reason;
  - plus `timed.judgements`.
  - `printedDurations` is used only as the printed text: R35 and R37 have none.
- **Bound by:**
  - M1: an empty judgement in a view always means the rules found nothing to say.
  - M4.
  - The placeholder rule: a `RunEntryNumber` is already in its unit, a `RunEntryTyping` shows its text as typed, and a `RunEntryEmpty` or a key not found shows a blank.

**P, the timer and worksheet parts**
- **`TimedStepPart` draws** from `timed.timer` and `timed.record` with `timerPhase`, `canStart`, `canStop`, `startTimer`, `stopTimer` and `settleTimer`.
- **Keep going:**
  - Hold the choice in `part.keepGoing`, never in the State of the part: `keepGoing.choose(row.key, chooseKeepGoing(...)!)`, then read it with `keptGoingFor(part.keepGoing.of(row.key), record)`.
  - Call `part.keepGoing.forget(row.key)` when you save a new start.
- **Saves** through `writes.saveTimer(stepKey, startedAt: record.startedAt!, held: record.held)`.
- **Alerts:** name the alert by `part.row.number`, and schedule no alert when it is null.
- **The fake does not play back a saved timer.** A test sets `runs[id]` to a view that carries the new `TimerRecord`, then calls `emit`.
- **Until the view carries the record you saved,** draw that record, so that a second touch on Start does not start the timer again.
- **Never call `rowTimerOf`** (it is not exported to you).
- `WorksheetPart` follows M4.
- **Bound by:** "A screen or a part never derives a timer again".

**A, the timer alerts**
- Implements `TimerAlerts`. `slot` is `RunRowView.number`, unique within the one run in progress; map it to a key of the phone.
- `slot` is never null at the caller: a row with no number gets no alert.
- D63 (f) holds (an exact mode, the permission for exact alarms, saying on the timer when the phone will not alert).

**G, the join**
- **On open and on resume:** call `settleStepTimers(view.stepTimers, now)`, write `.writes` and schedule `.running`.
  - For each `RunningTimer`, take the slot from the `number` of the row of the view whose `key` is its `stepKey` (no alert when that number is null).
  - Use the same title and body texts as P.
- **`beforeClosing`:** wait for the queue of writes, read the run again, then call `stepTimersAtClosing(view.stepTimers, now, keptGoing: keepGoing.byStep)` with the screen's `RunKeepGoing`, and wait for its writes.
- Switches the parts to P's implementation.

**C, the closing**
- **Uses:**
  - `run`: `blockers`, `skippedAtCompletion` for the final confirmation, `hasCriticalWarning`;
  - `complete`: `CompletionRefused`, `CompletionNotJudged`, `RunAlreadyClosed`, `RunGone`;
  - `abort` (`RunAborted.reasonKept`), `cancel`, and `TimerAlerts.cancelAll`.
- **Bound by:** M1. An unreadable run can only be aborted, and only while `head.state` is in progress.

**E, the entry points**
- `inProgress`, `startableLists`, `start` and all its refusals.
- The fake refuses a second start, and gives `RunGone` for a list it does not offer. For an archived unit or a retired list, a test sets `startOutcome` to `StartRefusedUnitArchived` or `StartRefusedListRetired`.

**H, the history**
- `summaries` gives `List<RunHistoryEntry>?`. `record` gives a `RecordRead`.
- **Bound by:** M2 and M3. There is no fresh cell-age judgement in a record; `judged` is null there.

## Decisions taken
1. The holder is a plain mutable class, not a ChangeNotifier. The part calls `setState` after it chooses, and nothing else listens.
2. `forget` is added to the review's three members so that a new start resets the choice explicitly. `keptGoingFor` already ignores a stale choice, and the tests prove both.
3. `byStep` returns an unmodifiable copy, so the join reads the choices as they stood at that moment.
4. The holder tests use the shipped R37 and R46 timers (built by the model), in a file of their own. The seams test stays with invented values.
5. The export hides `rowTimerOf`, `settleTimers` and `timersAtClosing`. A test reads the hide list from the source.

## What I did not do
- **The rest of the Thursday list:** fake tests for F5 and F8, and the other comment fixes of the first review.
- **The hide is not a wall.** A screen can still import `lib/rules/timer_model.dart` directly: the wall test does not forbid `lib/rules`, and I did not touch the wall.
- I touched no shared file and need no change in one.

## Questions for Arnaud
None.
