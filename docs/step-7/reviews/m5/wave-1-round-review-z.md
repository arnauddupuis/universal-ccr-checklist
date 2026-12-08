## Review of the round D63 on the seams (task Z) and the timer model (task T): commit b3cb53b

**What I reviewed.** Commit `b3cb53b` (branch `worktree-wf_7a297838-bd1-4`), read in my own worktree `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_09981ec3-80a-4`, detached. `git rev-parse --show-toplevel` gives that worktree; `git rev-parse HEAD` gives `b3cb53bdbcb9336f307a0343b5bc83041d79a4af`. I read the whole round (`git diff b062d9e b3cb53b`, 16 files) and the code around it.

### tools/check.sh
- `git status --short`: empty before the run, empty after it.
- **Exit 0.** Last lines:
  - `test report: 155 suites, 1 skipped test(s), 1 allowed`
  - `coverage: 12647 of 12933 lines = 97.79% (minimum 85%), 144 files under lib/, 8 excluded`
  - `durable saving: 45 saves … median 9.30 ms`
  - `All tests passed!`, `PASS`
- Log: `/tmp/claude-1000/s/999080772659/scratchpad/rl-trip-z/check.log`
- `python3 -I tools/gate.py`:
  - `M5: 27 requirements, 27 not proven`
  - `M6: 11 requirements, 6 not proven`
  - `M7: 35 requirements, 34 not proven`
  - This is as the implementer reported. The new keep-going test names only FIELD-45.
- No device is needed for this round.
- **The merged tree is not checked.** Main has moved since `d79eeea`: J's wall files, and L's `completion.dart` and `run_reads.dart`. `git merge-tree d79eeea main b3cb53b` shows no file changed on both sides. But `check.sh` has never run on the merge.
- **The report says something false:** "No commit of main after d79eeea touches these files". `git diff --name-only d79eeea main` lists `lib/rules/completion.dart`, `lib/data/repositories/run_closer.dart`, `test/data/repositories/wall.dart` and others.

### Point by point
**1. The four contracts.** Each is written where its reader looks, and a test reads each one back (`run_seams_contracts_test.dart`).
- **M1, on `RunsRepository.run`:** "When the rules cannot judge a run in progress (they throw on it), [run] gives [RunUnreadable], never a [RunOpened] whose view has no judgement".
  - R must keep it. S and C may rely on it.
  - It is clear, with one gap. `RunUnreadable` says "only an abort is offered" without a condition, but a closed run can also read as `RunUnreadable`, and an abort of it gives `RunAlreadyClosed` (brief of S).
- **M2, on `RunRecord`, `RunPosition` and `RunValueSlot.position`:** "In a record, a value per cell is placed by the cell and the position STORED WITH THE VALUE when it was written, never by the cells of the unit today". R and H are bound by it. It is clear.
- **M3, on `RunEntryCellAge.judged`:** "In a record ([RunRecord]): ALWAYS null. A record shows only what was RECORDED at the closing". R and H are bound, and so is S, whose row widgets also draw read-only.
  - "never null" while the run is in progress is not enforced.
- **M4, on `RunWorksheetComputed`:** the three cases, and "The SECOND column … is always this case: `ComputationNotDone` with `WaitsFor` the question Q3". R, P and S are bound. **This sentence contradicts the mapping it also prescribes.**
  - W gives `EntryEmpty` for the second column while its reading is missing (`worksheet_table.dart:433`; test `confirmed_readings_test.dart:906`: `entryAt(t, 2, shipped.theoretical) == EntryEmpty()`).
  - The prescribed mapping turns that into `ComputationMissing`. So "always" can be read two ways.
  - `Computed` is refused by code: the test passes.
- **The "should, tonight" items of the first review:**
  - **The fake** now follows the contract by default. Of my 4 faults in the fake, 2 were caught and 2 survived (point 5).
  - **The alert slot** is `RunRowView.number`. But `number` is `int?` (null for kinds other than step and reminder), and `TimerAlert.slot` is `int`. Nothing says what to do when it is null. The shipped R35, R37 and R46 are steps, so they have a number.
  - **The placeholder** rule is written, with `RunView.valueOf`. But no test covers the case it was written for: a value at a header row (R4/V1, used by R9). My fault F3, "`valueOf` skips the headers", survived.
  - **`skippedAtCompletion`** is defined. L's `CompletionCheck.skippedAtCompletion` exists on main.

**2. The timer, end to end.**
- **Where the model is:** `lib/rules/timer_model.dart`. The lint of `lib/rules` passes (check.sh gate 2: `Ran 18 tests … OK`). `pure_rules_test` and `dart analyze` pass inside check.sh.
- **My probe** is kept at `/tmp/claude-1000/s/999080772659/scratchpad/rl-trip-z/probe_test.dart`. On the shipped R35, R37 and R46 it does what R, P and G will do:
  - R builds each `RunTimedView` with `rowTimerOf` on the frozen row and cell types;
  - P draws every second from the view alone and saves through the fake (`Saved`);
  - the alerts get slots 1, 2 and 3, ending at 10:01, 10:03 and 10:05;
  - G settles from `view.stepTimers`: at +90 s, R35 is written at exactly 1:00, and R37 and R46 are listed as still running.
  - With the keep-going choices, the closing at +5:09 records 1:00 / 5:09 / 5:09. Without them it records 1:00 / 3:00 / 5:00.
- **What did not fit:**
  - **(a) The keep-going choice has no carrier.** P is told to hold a `KeepGoingChoice` "per step in memory". G's `beforeClosing` needs those choices as a map. No member of `RunPartContext` or `RunRowParts` carries them from the part to the screen.
    - The State of a part in a lazy list is also dropped when the row scrolls away.
    - So the closing records the duration instead of the time really held (probe: 3:00 instead of 5:09; FIELD-45, L92).
  - **(b) The fake does not play back a saved timer.** A read after `saveTimer` gives `TimerRecord(startedAt: null, held: null)` for all three rows.
  - **(c) `RunningTimer` carries a step key, not a slot.** G must look up the row number in the view, and must build the title and body texts that P also builds.
  - **(d) `row.number!`** is needed (see the alert slot above).
- **Nothing is defined twice:** `RunTimedView` holds `{timer, record, judgements}` only.
- **"Keep going" chosen before the end is written** now records the time really held, and a new start resets it. I checked this with my faults F1 and F2.

**3. The eight tasks.** See "FOR THE BRIEFS". Besides (a) to (d) above:
- **S's fallback** draws `printedDurations`, which is absent on R35 and R37 (`sidewinder.json`). Under `PlainRunRowParts` the negative and positive checks would show no duration until G.
- **R's worksheet mapping** lists three of W's five entries (`EntryTyped` and `EntryPrinted` are missing). It also maps `EntryEmpty` to `ComputationMissing` without saying "in a computed column".
- **E:** the fake gives `RunGone` for an archived unit or a retired list, not `StartRefusedUnitArchived` or `StartRefusedListRetired`.

**4. The wall.** In a copy, I made `lib/rules/timer_model.dart` export `StepState` of the layer. Four tests failed:
- `pure_rules_test` ("no file of lib/rules imports anything but the pure parts it may use");
- the purity test in `row_timer_test.dart`;
- two tests of `screens_reach_the_repositories_test`.

`git diff main b3cb53b -- test/timers` shows only imports, the path in the purity test, and two new files (`keep_going_test.dart`, `step_timers_test.dart`). No assertion changed.

**5. My eight faults** (in a copy; script `/tmp/claude-1000/s/999080772659/scratchpad/rl-trip-z/faults.py`, log `faults.log`):

| Fault | What I changed | Result |
|---|---|---|
| F1 | "keep going" on a maximum, end not written | caught (gate test of R35) |
| F2 | `keptGoingFor` ignores the start | caught (2 tests of keep going) |
| F3 | `valueOf` skips the headers | **survived** |
| F4 | the fake completes an unreadable run | caught |
| F5 | the fake keeps the blockers and the skipped steps of a closed run | **survived** |
| F6 | the start is not cut to the millisecond | caught |
| F7 | `stepTimers` lists only the started timers | caught (seams test) |
| F8 | the fake: a list not offered wins over a run in progress | **survived** |

### Must be corrected before the merge
1. **A carrier for the keep-going choice, in the seam.** Add to `RunPartContext` a holder owned by the run screen: for example `RunKeepGoing keepGoing`, with `KeepGoingChoice? of(String stepKey)`, `void choose(String stepKey, KeepGoingChoice c)` and `Map<String, KeepGoingChoice> get byStep`.
   - S creates it, P reads and writes it, and G passes `byStep` to `stepTimersAtClosing`.
   - Write on it: "kept for as long as the run screen lives; a row that scrolls away keeps its choice".
   - S and P both code against `RunPartContext` tomorrow, so it must be there tonight.
2. **The M4 sentence.** Replace "is always this case" with: "once the reading it is computed from is typed: `ComputationNotDone(WaitsFor(<Q3>))`, drawn as a dash and one line; while that reading is missing: `ComputationMissing`, drawn as nothing, like every computed cell". Fix the contract test to match.
3. **Run `tools/check.sh` on the merge with main** before it lands. Main has gained J's wall and L's completion since the base.

### Should be corrected, can come later
- **Tonight, about five minutes each:**
  - On `TimerAlert.slot` (or `RunTimedView`): "a timed row whose `number` is null gets no alert".
  - A seams test of `valueOf` on a value at a header row (F3).
  - On `RunUnreadable`: "an abort is offered only when `head.state` is in progress".
- **Thursday:**
  - Tests of the fake for F5 and F8.
  - `export … timer_model.dart hide rowTimerOf, settleTimers, timersAtClosing` in `run_view.dart`, so the compiler enforces "a screen never derives a timer". R imports the model directly.
  - The stale "L may add `DataArea.runContent`" in the doc of `changes()`.

### Remarks
- `run_seams_contracts_test` only checks that the sentences exist in the doc comments: it is brittle, and it proves nothing about behaviour.
- A stop within the first millisecond of keep going records exactly the duration, and the timer then reads as keeping going again. This is negligible.
- `TimerKeepingGoing` has no alert, which is as intended.

### FOR THE BRIEFS OF TOMORROW
**R:**
- "Map each entry of `worksheetTable` as follows:
  - `EntryTyped` → `RunWorksheetTyped` with its slot;
  - `EntryPrinted` → `RunWorksheetPrinted`;
  - in a column the diver types, `EntryEmpty` → `RunWorksheetTyped` whose slot holds `RunEntryEmpty`;
  - in a computed column, `EntryEmpty` → `ComputationMissing`, `EntryComputed(shown, _)` → `ShownNumber(shown)`, and `EntryNotShown(why)` → `ComputationNotDone(why)`."
- "Build a `RunTimedView` only on a row that `rowTimerOf` does not give as `NoTimer`."
- "Test your `run()` with the model on the shipped R35, R37 and R46, and feed its time held to `judgeRun`."

**S:**
- "Draw the duration of the fallback from `timed.timer`: for a `TimedRow`, its `duration` (number, unit, kind); for a `TimerNotDecided`, its question; for a `TimerNotSupported`, its reason. Use `printedDurations` only as the printed text: R35 and R37 have none."
- "`RunUnreadable` offers an abort only when `head.state` is in progress."
- "Draw `RunEntryCellAge.judged == null` as the age and the dates with no judgement."
- "Create the run's keep-going holder and pass it in every `RunPartContext`."

**P:**
- "Hold the keep-going choice in `part.keepGoing`, never in the State of the part."
- "Schedule no alert when `part.row.number` is null."
- "The fake does not play back a saved timer: a test sets `runs[id]` to a view carrying the new `TimerRecord` and calls `emit`."
- "Until the view carries the record you saved, draw that record, so that a second touch on Start does not start the timer again."

**A:**
- "`slot` is never null at the caller: a row with no number gets no alert."

**G:**
- "`beforeClosing`: wait for the queue of writes, read the run again, then call `stepTimersAtClosing(view.stepTimers, now, keptGoing: keepGoing.byStep)` and wait for its writes."
- "For each `RunningTimer` of `settleStepTimers`, take the slot from the `number` of the row of the view whose `key` is its `stepKey`, and use the same title and body texts as P."

**E:**
- "The fake gives `RunGone` for a list it does not offer: for an archived unit or a retired list, set `startOutcome` to `StartRefusedUnitArchived` or `StartRefusedListRetired`."

**C and H:** no correction.

### What I did not review
The domain values (the round holds none beyond those read from the shipped files), the requirements trace, and the merged tree.

### Questions for Arnaud
None.

**Verdict: do not merge yet.** Items 1 and 2 of "Must" are small: about 30 minutes for one implementer. Merge once they are in and `check.sh` passes on the merge.

I deleted the copy. The scratch folder keeps `check.log`, `faults.py`, `faults.log`, `wall.py` and `probe_test.dart`.
