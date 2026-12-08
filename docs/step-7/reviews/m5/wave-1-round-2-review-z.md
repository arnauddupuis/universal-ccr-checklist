## Second small round on the seams: review of 3bcbbb8

**What I reviewed.**
- Commit `3bcbbb8`, checked out detached in my own worktree `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_7db230d4-279-2`. `git rev-parse --show-toplevel` gives that worktree and `rev-parse HEAD` gives `3bcbbb864c55fa42e36d0c8844ccf6d680621549`.
- The round: `git diff 9632c1c 3bcbbb8`, 10 files. I also read the first review (`docs/step-7/reviews/m5/wave-1-round-review-z.md`) and the code around the round.
- I did not call the advisor.

### tools/check.sh (the seams merged with main): passes
- `git status --short` printed nothing before the run and nothing after it.
- **EXIT 0.** Last lines:
  - `test report: 162 suites, 1 skipped test(s), 1 allowed`
  - `coverage: 13225 of 13509 lines = 97.90% (minimum 85%), 150 files under lib/, 8 excluded`
  - `durable saving: 45 saves … median 9.05 ms`
  - `All tests passed!`, `PASS`
- Log: `/tmp/claude-1000/s/999080772659/scratchpad/rl-trip-z2/check.log`
- Gate: `M5: 27 requirements, 26 not proven`; `M6: 11, 6 not proven`; `M7: 35, 29 not proven`. This is the same as the implementer's report.
- No device is needed for this round.

### Point by point
**1. The keep-going holder fits without a change of the seam.**
- I wrote the three users of tomorrow as throwaway code in a copy: `/tmp/claude-1000/s/999080772659/scratchpad/rl-trip-z2/probe_keep_going_test.dart`.
  - **S:** a run screen that creates one `RunKeepGoing` in its State. It shows the rows in a lazy `ListView.builder` (`cacheExtent: 0`) and passes the same holder in every `RunPartContext`.
  - **P:** a stateful timed part. It reads `keptGoingFor(part.keepGoing.of(row.key), record)`, calls `choose` after `chooseKeepGoing`, calls `forget` at a new start, and saves through `writes.saveTimer`.
  - **G:** `beforeClosing` calls `stepTimersAtClosing(view.stepTimers, now, keptGoing: keepGoing.byStep)`.
  - The timers are built with `rowTimerOf` on the shipped R35, R37 and R46.
- **Result: it passes.**
  - The parts' States are disposed when the rows scroll away (`disposedParts > 0`).
  - After scrolling back, every row that offers "keep going" still draws `TimerKeepingGoing`.
  - The closing at the longest duration + 9 s records the time really held (5:09) for each kept-going row, and the duration for R35.
  - A new start clears the choice.
- **Control:** with `keptGoing: const {}` the probe fails: `Expected: 0:05:09 Actual: 0:03:00` (sidewinder.R37).
- **What the doc comment leaves open:**
  - (a) That the result of `keptGoingFor` must also be passed as `keptGoing:` to `startTimer` and `stopTimer`, not only to `timerPhase`. Otherwise a stop during "keep going" records the duration.
  - (b) What a read-only record passes. `keepGoing` is required, so H's read-only rows must pass a fresh holder.
  - (c) That "keep going" is offered only while `chooseKeepGoing` is not null. The brief's `chooseKeepGoing(...)!` would throw on a stale touch.

**2. The second column of the worksheet.** The comment now matches the first review's wording and W:
- the reading is typed: `ComputationNotDone(WaitsFor(Q3))` (`worksheet_table.dart:464` via WP2 `shown: undecided Q3`);
- the reading is missing: `ComputationMissing` (`worksheet_table.dart:433`).

Two remaining gaps:
- **Half typed is not named.** A reading with no number (a `RunEntryTyping`, judged as missing by D61 (b)) gives `EntryEmpty` → `ComputationMissing` (`computed.dart:103`, `worksheet_table.dart:427`). A repository written from the comment alone could read "typed" as "text present" and give `NotDone(Q3)`.
- **It departs from the letter of D61 (i).** D61 (i) says "shows a dash per cell and one line that its display is not decided". Under the contract, while no reading is typed, every cell is blank and no line is shown: `RunWorksheetColumn` has no marker that would let S show the line without a `NotDone` cell. This is presentation, so it is the main session's call (see "Should").

**3. The three small points and the export.**
- **No number, no alert:** a contract test (doc sentence on `TimerAlert.slot` and on `RunTimedView`). There is no behaviour to test until P and A exist.
- **Header value found by its key:** a new real test (`runs_repository_seams_test.dart`). `fixtureRunView(headerValues:)` puts the value on the header row.
- **Abort of an unreadable run only in progress:** a contract test on `RunUnreadable`.
  - A stale contradicting sentence remains at `lib/data/repositories/run_view.dart:180`: "`RunUnreadable` (only an abort is offered)".
- **The export, compiler check.** A `lib/ui` file that imports only `runs_repository.dart` gets `Undefined name 'rowTimerOf'`, `'settleTimers'` and `'timersAtClosing'` from `dart analyze`. `settleStepTimers`, `stepTimersAtClosing` and `chooseKeepGoing` stay reachable.
- **The export, wall check.** A `lib/ui` file that imports `../rules/timer_model.dart` directly and uses `rowTimerOf`: `screens_reach_the_repositories_test` passes (`+62: All tests passed!`). **The compiler refuses the path through the repository; the wall does not refuse the direct import.**

**4. Merged with main.**
- `git diff 9632c1c 3bcbbb8 --stat` lists only: `run_view.dart`, `runs_repository.dart`, `timer_alerts.dart`, `timed_step_part.dart`, `run_row_parts.dart`, and 5 test files.
- `timer_model.dart`, completion and reminders are untouched.
- The wall accepts every seam (inside check.sh).
- The fake still follows the contract: `fake_runs_repository_test`, `runs_repository_seams_test`, the contracts test, `test/ui/run/` and `test/timers`: `+182: All tests passed!`.

**5. "FOR THE NEXT TASKS".**
- I checked every sentence against the code. They hold: `RunHistoryEntry`, `summaries`/`RecordRead`, `checkCompletion`, `startOutcome`, `cancelAll`, `judged` (named, nullable), `DataArea.runContent` for field saves (`drift_local_database.dart:165`), runs+runContent for the date/time (`:927`).
- Every sentence of the first review's "FOR THE BRIEFS" is in it.
- Exceptions:
  - the `!` on `chooseKeepGoing`;
  - the missing `keptGoing:` on `startTimer` and `stopTimer`;
  - the missing holder for read-only (H);
  - the half-typed case for R;
  - S's fallback rule contradicts the seam's own doc: `run_row_parts.dart:18-20` still says the fallback draws "the duration in words ([RunRowView.printedDurations], or the question of a `TimerNotDecided`…)".

**6. My six faults** (in the copy; script `/tmp/claude-1000/s/999080772659/scratchpad/rl-trip-z2/faults.sh`)

| Fault | What I changed | Result |
|---|---|---|
| R1 | `of` ignores the step key | caught (keep-going test, R37 and R46) |
| R2 | `forget` clears every step | caught (same test) |
| R4 | an extra un-hidden `export '../../rules/timer_model.dart';` in `runs_repository.dart` | **survived**: the contract test reads only the directive of `run_view.dart` |
| R5 | a sentence added to `RunUnreadable`: "Any unreadable run offers an abort." | **survived**: the contract tests check only that a sentence is present |
| R6 | the holder stores the step key lowercased | caught (the join test: time held) |
| R7 | the export also hides `keptGoingFor` | caught (hide-list test) |

My R3 (`byStep` as a live `UnmodifiableMapView`) failed only to compile, so it proves nothing. It is not counted.

### Must be corrected before the merge
None. Nothing in tomorrow's tasks builds on something wrong if the brief sentences below are pasted.

### Should be corrected, can come later
These are small enough for the main session at the merge:
1. **Two stale comments that contradict the contract:**
   - `run_view.dart:180`, "(only an abort is offered)" → "(an abort is offered only for a run in progress)";
   - `run_row_parts.dart:18-20`, the fallback "duration in words ([RunRowView.printedDurations]…)" → "from [RunTimedView.timer]: for a `TimedRow` its `duration`, for a `TimerNotDecided` its question, for a `TimerNotSupported` its reason; [RunRowView.printedDurations] only as the printed text".
2. **M4 comment:** add after "typed": "(a reading with a number; one missing or half typed, `RunEntryTyping`, counts as missing)".
3. **D61 (i):** the main session records its reading in `decisions.md`: "a dash per cell once its reading is typed; blank while missing; the line is shown when at least one cell of the column waits for Q3". Alternatively, add a column marker so that the line is always shown.
4. **The wall (Thursday):** refuse any `lib/ui` import of `lib/rules/timer_model.dart`, and the names `rowTimerOf`, `settleTimers` and `timersAtClosing` in `lib/ui`. This closes the gap that R4 and my direct-import probe showed. The hide-list test is then a second line of defence.
5. Carried over: the fake tests for F5 and F8 (Thursday, as the first review said).

### FOR THE BRIEFS OF TOMORROW
**P:**
- Replace "`keepGoing.choose(row.key, chooseKeepGoing(...)!)`" with: "Offer "keep going" only while `chooseKeepGoing(timed, record, now)` is not null; on a touch, call it again and `part.keepGoing.choose(row.key, c)` only if it gives `c`, then `setState`."
- "Pass `keptGoingFor(part.keepGoing.of(row.key), record)` as `keptGoing:` to `timerPhase`, `startTimer` AND `stopTimer`: a stop without it records the duration instead of the time held."

**S:**
- "A read-only record still needs a `RunPartContext.keepGoing`: pass a new `RunKeepGoing()`; a part offers no control when `readOnly` is true."
- "The doc of `RunRowParts` (`run_row_parts.dart`, lines 18-20) is stale on the fallback: draw the duration from `timed.timer`, as this brief says."

**R:**
- "In the second column, pass W's reason as it is (`EntryNotShown(why)` → `ComputationNotDone(why)`); never build `WaitsFor(Q3)` yourself. A reading with no number (missing or half typed) gives `EntryEmpty` → `ComputationMissing`."

**H:** "Pass a new `RunKeepGoing()` in every `RunPartContext` of a record."

**All screen tasks:** "Never import `lib/rules/timer_model.dart` in `lib/ui`: take its types and functions from `runs_repository.dart`."

### What I did not review
Domain values (the round adds none), the requirements trace, and the faults of the fake beyond running its tests.

### Questions for Arnaud
None.

The copy is deleted. The scratch folder keeps `check.log`, `faults.sh` and `probe_keep_going_test.dart`.

**Verdict: merge.**
