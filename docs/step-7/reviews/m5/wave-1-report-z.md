I built the seams for task Z. `tools/check.sh` exits 0 on my last commit `469fd7d` with a clean tree, every planted fault was caught, and no test of mine proves a requirement yet.

## tools/check.sh and the gate tool
- **Final run on `469fd7d`:** exit 0. Last lines: `coverage: 12266 of 12569 lines = 97.59% (minimum 85%), 142 files under lib/, 8 excluded`, then `== integration tests on the Linux target` … `All tests passed!`, `PASS`. The Linux integration tests are run by the script itself. Log: `/tmp/claude-1000/s/999080772659/scratchpad/trip-z/check1.log`.
- **First run, before any change:** exit 1, but not a fault of `main`. My first file, `run_view.dart`, appeared while that run was going. The coverage step then failed with `not in the coverage report (no test loads it…): lib/data/repositories/run_view.dart`. Everything before that step passed. Log: `/tmp/claude-1000/s/999080772659/scratchpad/trip-z/check0.log`.
- **`python3 -I tools/gate.py`:**
  - `M5: 27 requirements, 27 not proven`
  - `M6: 11 requirements, 11 not proven`
  - `M7: 35 requirements, 34 not proven`
  - No test of mine names a requirement: these files build seams and prove none.

## Worktree and git
- Worktree: `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_7a297838-bd1-4`, branch `worktree-wf_7a297838-bd1-4`, started from `b1869aa`. `git merge-base --is-ancestor b1869aa HEAD` exited 0.
- Commits:
  - `8ed0d30`: the interface, the view types, the slot of the M6 parts, the stubs, the timer alerts, the clock, `RunRoute`.
  - `469fd7d`: the fake, the fixtures and the tests.
- `git status --short` is empty.
- I deleted the scratch copy of the project after the fault runs. The logs and the fault script stay in `/tmp/claude-1000/s/999080772659/scratchpad/trip-z/`.

## What I built, file by file
1. **`lib/data/repositories/runs_repository.dart`** (`8ed0d30`): the one interface `RunsRepository` (D61 (d)). Each kind of call has its own sealed outcome type, and four outcome classes are shared between types. It also holds `RunText`, `StartableList`, and the exports a screen needs.
2. **`lib/data/repositories/run_view.dart`**: the view types. They import nothing of `lib/data/db`, and the wall test passes with them.
3. **`lib/ui/run/run_row_parts.dart`**: the slot of the M6 parts. It holds `RunRowParts`, `PlainRunRowParts` (gives null), `RunPartContext`, `RunRowWrites`, `RunNumberFieldBuilder` and `RunNumberFieldRequest`.
4. **`lib/ui/run/parts/timed_step_part.dart`** and **`worksheet_part.dart`**: constructors only; they draw nothing.
5. **`lib/ui/run_closing/complete_button.dart`** and **`run_closing_menu.dart`**: stubs that draw nothing, plus the `BeforeClosing` type.
6. **`lib/ui/common/timer_alerts.dart`**: the interface `TimerAlerts`, the enums `TimerAlertReach` and `TimerAlertScheduled`, the value `TimerAlert`, and `NoTimerAlerts`, which does nothing.
7. **`lib/core/time/clock.dart`**: `typedef Now = DateTime Function()` and `systemNow()`.
8. **`lib/navigation/route_arguments.dart`**: `RunRoute(runId, {focusStepKey})` added, nothing else changed.
9. **Tests** (`469fd7d`):
   - `test/support/fake_runs_repository.dart`: the fake.
   - `test/data/repositories/run_view_fixtures.dart`: invented views, named as fixtures.
   - `test/data/repositories/runs_repository_seams_test.dart`: 9 tests. Every sealed family goes through a switch with no default, plus the critical-warning check, the skip rule, the "at least" guard, row order, list copies and equality.
   - `test/data/repositories/fake_runs_repository_test.dart`: 9 tests of the fake.
   - `test/ui/run/run_seams_test.dart`: 7 tests. The plain parts give null; the parts and stubs draw nothing (size zero, no text, no gesture, no semantics); `NoTimerAlerts`; `TimerAlert` equality; the clock; `RunRoute`.

I broke no existing test.

## Faults planted in the copy, and what each test printed
All 18 were caught; the full output is in `/tmp/claude-1000/s/999080772659/scratchpad/trip-z/faults.log`.

| # | Fault planted | What the test printed |
|---|---|---|
| F1 | `hasCriticalWarning` ignores "at least" | `Expected: true Actual: <false>` |
| F2 | it skips the worksheets | `Expected: true Actual: <false>` |
| F3 | it skips the timers | `Expected: true Actual: <false>` |
| F4 | a skip offered on an undecided tick | `Expected: false Actual: <true>` |
| F5 | an "at least" with no reason is accepted | `Expected: throws <Instance of 'ArgumentError'>` |
| F6 | a new save outcome with no handling | `Error: The type 'SaveOutcome' is not exhaustively matched by the switch cases since it doesn't match 'SavedTwice()'` |
| F7 | a new judgement view with no handling | the same error for `RunJudgementView`, in both the test and `run_view.dart` |
| F8 | `rows` without the headers | `Expected: ['fixture.H1', …] Actual: ['fixture.R1', 'fixture.R2']` |
| F9 | the positions of a refusal not copied | `Which: has length of <2>` |
| F10 | the plain parts give a timer part | `Expected: null Actual: SizedBox:<SizedBox.shrink>` |
| F11 | the timer part draws a text | `Expected: Size(0.0, 0.0) Actual: Size(70.0, 14.0)` |
| F12 | the complete button draws a target | `Actual: Size(10.0, 10.0)` |
| F13 | `NoTimerAlerts` claims to alert when locked | `Expected: TimerAlertReach.notAvailable Actual: TimerAlertReach.alertsWhenLocked` |
| F14 | a `TimerAlert` compared with `DateTime ==` | the alerts in UTC and local time compared unequal |
| F15 | `RunRoute` compared without its row | `Expected: not RunRoute(7, null) Actual: RunRoute(7, fixture.R1)` |
| F16 | the fake records a held write only when let go | `Expected: ['saveStepState(7, fixture.R1, failed)'] Actual: []` |
| F17 | the fake announces a change on a write | `Expected: empty Actual: [DataChange(runs)]` |
| F18 | the fake fails one kind of write on every write | the "one kind only" test failed |

## How the seams cover the five needs
1. **One repository:**
   - `start` refuses with `StartRefusedRunInProgress`, `RefusedCellsAtDate` (D61 (a)), `StartRefusedUnitArchived`, `StartRefusedListRetired` or `RunGone`.
   - Reads: `inProgress`, `startableLists`, and `run` (fresh judgement, read again on `changes()`).
   - Saves: `saveRunText`, `saveDateTime`, `saveStepState`, `saveNumber` (number or the text as typed, D61 (b)), `saveText`, `saveChoice`, `saveTimer`.
   - Closing: `complete` can be refused with every blocker and its place; `abort` is never refused for its reason; `cancel`.
   - History: `summaries` and `record` (with the result of the fingerprint check).
   - The diver-caused cases are typed outcomes. Only failures nobody causes (the database, the data, a programming error) throw, and `runWrite` turns them into `WriteFailed`.
2. **The view types:**
   - The view holds the rows in order with their kind, number, state, and `maySkip`.
   - Each value has what was typed (`RunEntry*`), its unit as shown (`RunUnit*`, including the Metric or Imperial setting and "not decided"), and its requirement as a `Decided<bool>`.
   - A value per cell has one slot per position, each saying one cell, none, or two (`RunPosition`).
   - Judgements read three ways: `RunWarningAt`, `RunWarningAtLeast`, `RunNotJudged`.
   - It also holds the blockers, the summary and the record.
   - Hardware filtering and warning placement are done before the screen sees the view.
3. **The M6 slot:** `RunRowParts` plus `PlainRunRowParts`; parts get the one number field (`RunPartContext.numberField`) and `RunRowWrites.saveTimer`.
4. **Stubs, alerts and clock:** the two closing stubs, the alerts interface with `NoTimerAlerts`, and `Now`.
5. **The fake:** holds reads and writes, fails each kind of write, sets each outcome, and announces changes only on `emit`.

## Where I left the plan or the maps
- **Save names:** `saveHeaderText` became `saveRunText(runId, RunText, text)`, which also covers the free notes. `saveState` became `saveStepState`, using the rules' `AnswerState`.
- **`saveNumber`:** it takes a `RunValueTarget` and `typedIn: RunUnit`, so a depth is converted from the unit the field actually showed (D61 (c)). I also added `saveChoice`, which the task asked for.
- **Outcomes:**
  - The plan's `ReasonRefused` is dropped. The task text says "never refused for its reason", so an abort with a reason that cannot be stored still aborts and returns `RunAborted(reasonKept: false)`.
  - The plan's `Failed` is the frame's `WriteFailed` (a throw caught by `runWrite`).
  - I added `CompletionNotJudged` (D36 (2)), `SaveRefusedNotStorable`, `StartRefusedUnitArchived` and `StartRefusedListRetired`.
- **Judgements:** the plan's `ShownRunWarning` with an `atLeast` flag became a sealed type with three cases, so a screen cannot forget "at least".
- **Parts signature:** the plan's `timer(RunRowView, RunView, RunRowWrites, {readOnly})` became `timer(RunPartContext, RunTimedView)` and `worksheet(RunPartContext, RunWorksheetView)`. The alerts and the clock go to the constructor of P's implementation, not to each call.
- **Closing stubs:** `CompleteButton` and `RunClosingMenu` each take a required `beforeClosing` hook as well as `runId`. This lets running timers record their time before a closing (map M7 O8, D61 (h)).
- **Where the code made the maps wrong:**
  - The wall refuses a repository file that hands out names of `lib/data/db` outside its allowed list. So the view cannot use `StepState`, `RunStatus`, `RunTextField` or `MeasurementSystem`. I used the rules' `AnswerState` and own enums `RunState`, `RunText` and `RunSystem`.
  - Map M6's `RunRowContext`, which would give screens the frozen list and cell types, conflicts with the wall and with "the screen computes nothing". The view is pre-digested instead: R fills `RunWorksheetComputed` with W's pure function.
  - Map M7's two repositories became one (D61 (d)); its `summary(runId)` became `RunView.blockers` plus `hasCriticalWarning`.
  - Map M5 D.3's `barActions` and `endOfList` are replaced by the concrete stubs (plan verdict 9).
  - The parts live in `lib/ui/run/parts/`, as the plan says, not in `lib/ui/run/` as map M6 says.

## FOR THE NEXT TASKS
- **R:**
  - Implements every member of `RunsRepository`. `DatabaseRunsRepository` goes in the same file, and R adds it to `implementationTypes` of `wall.dart`.
  - Adds `DiverData.runs()`.
  - Fills `RunView` with: row `number`; hardware filtering; `RunPosition` per position; the cell ages at the run date with the frozen cell types (`RunEntryCellAge`); judgements placed on row, timer, slot or `unplaced`; `blocksCompletion` and `blockers` from L's check; `RunWorksheetComputed` from W's function; the depth conversion.
  - Must not add outcomes or view fields without the main session.
- **S:**
  - Uses `run`, all saves (through its write queue) and `RunRoute`. It implements `RunRowWrites` and `RunNumberFieldBuilder`, and holds `PlainRunRowParts`.
  - Places `CompleteButton` and `RunClosingMenu`, with `beforeClosing` as a do-nothing function until G.
  - Draws `row.judgements`, `slot.judgements`, `unplaced`, and `timed.judgements` when the parts give null.
  - Adds `RunRoute` to `_sampleArguments`.
  - Must not compute presence, levels or positions itself.
- **P:**
  - Fills `TimedStepPart` and `WorksheetPart`, and writes an implementation of `RunRowParts` in a new file of `parts/`, built with `Now` and `TimerAlerts`.
  - Uses `RunPartContext.numberField` and `writes.saveTimer`. It draws `timed.judgements`.
  - Must not add members to `RunRowParts` or `RunRowWrites`.
- **A:** implements `TimerAlerts` in the start-up and maps `slot` to a notification key (the plan recommends `othersMinimum+100000+slot`; D61 does not decide it). It must not change the interface.
- **G:** switches the parts implementation and gives `beforeClosing` (stop the running timers and save their time held). It feeds T's settle function from `RunTimedView` (`role`, `duration`, `startedAt`, `held`) with `row.key`.
- **C:** fills the two stubs. It uses `run` (`blockers`, `hasCriticalWarning`), `complete`, `abort`, `cancel`, and `TimerAlerts.cancelAll`.
- **E:** uses `inProgress`, `startableLists`, `start` and all its refusals.
- **H:** uses `summaries` and `record` (`RecordOpened`, `RecordInProgress`, `RecordUnreadable`), and the row widgets in read-only mode. It adds `RunRecordRoute`.
- **What T's timer model is assumed to take:** plain values only: the `DurationResolution` (or a `ResolvedDuration`), `startedAt` (UTC, nullable), `held` (nullable), `now`, and a kept-going flag held in memory. Its settle function takes, per step, `(stepKey, duration, startedAt, held)`.

## The API in brief
- **Reads:**
  - `changes() → Stream<DataChange>`
  - `inProgress() → RunHead?`
  - `startableLists(unitId) → List<StartableList>`
  - `run(runId) → RunOpened | RunUnreadable | RunGone`
  - `summaries(unitId) → List<RunSummary>?`
  - `record(runId) → RecordOpened | RecordInProgress | RecordUnreadable | RunGone`
- **Start:** `start({unitId, definitionId, date, time})` gives `RunStarted`, `StartRefusedRunInProgress`, `RefusedCellsAtDate`, `StartRefusedUnitArchived`, `StartRefusedListRetired` or `RunGone`.
- **Saves:** each gives `Saved`, `SaveRefusedNotStorable`, `RunAlreadyClosed` or `RunGone`; `saveDateTime` can also give `RefusedCellsAtDate`. The saves are `saveRunText`, `saveDateTime`, `saveStepState`, `saveNumber({number, typedText, typedIn})`, `saveText`, `saveChoice` and `saveTimer({startedAt, held})`.
- **Closing:**
  - `complete` gives `RunCompleted`, `CompletionRefused(blockers)`, `CompletionNotJudged`, `RunAlreadyClosed` or `RunGone`.
  - `abort({reason})` gives `RunAborted(reasonKept)`, `RunAlreadyClosed` or `RunGone`.
  - `cancel` gives `RunCancelled`, `RunAlreadyClosed` or `RunGone`.

Each type has a doc comment written as the contract the next implementers code against.

## Decisions taken
1. Diver-caused cases are typed outcomes; everything else throws and becomes `WriteFailed`. This keeps the frame's `runWrite` and its logging.
2. An abort keeps going when its reason cannot be stored (`reasonKept: false`).
3. Step numbers live in the view, counted over step and reminder rows, with rows that do not apply counted too, so a step has the same number on the run screen and in the record (uiux R5.15).
4. `hasCriticalWarning` counts only critical warnings that would be recorded, "at least" included (D61 (g)).
5. `NoTimerAlerts` reports `notAvailable`, so the screen tells the diver the phone will not alert. Claiming more would be false.
6. Shared outcome classes implement several sealed types, which keeps the types few.
7. A value of a worksheet column carries its own target, which may name another row (for example the column 1 value, filled at R11, is shown read-only at R42).

## Changes I need in files that are not mine
- **For `docs/step-7/database.md`**, to place word for word: "**The runs repository (seams of the trip build, task Z).** Screens reach the runs only through `RunsRepository` (lib/data/repositories/runs_repository.dart) and its view types (run_view.dart), which import nothing of lib/data/db. A case a diver can cause comes back as a sealed outcome; a call throws only for what no diver causes, and a screen calls every write inside `runWrite`. A number field saves a number with no text, or the text as typed with no number while it is not a number yet (judged as missing; D61 (b)); `saveNumber` names the unit the field showed, and a depth is stored in metres (D61 (c)). A run starts, and its date changes, only when each position 1 to the number of cells holds exactly one cell at the date of the run (D61 (a)). A view is one read: the live judgement of a run in progress uses its frozen cell types, its date and its cells at that date; the record of a closed run shows the warnings recorded, with "at least" from the judgement computed again, never a warning that was not recorded."
- **`wall.dart`** (R, after J merges): add `'DatabaseRunsRepository'` to `implementationTypes`.
- **`application_data.dart`**: `Future<RunsRepository> runs()` (R).
- **`test/ui/screens_test.dart`**: add `RunRoute` to `_sampleArguments` (S).
- **`lib/app.dart`**: the `TimerAlerts` parameter and its provider (A).
- **The documentation comment of `typed_decimal_parser.dart`**: correct it per D61 (b) and plan verdict 6 (S or L).

## What I did not do
- No implementation of the repository, no `DiverData.runs()`.
- No signatures in `timer_model.dart` (T's file).
- No `.arb` keys.
- No file of J or K, and no schema change.
- No requirement proven.

## Questions for Arnaud
None.
