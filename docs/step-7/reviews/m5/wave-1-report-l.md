## Task L, part 2: the layer

Everything the task asked for is built, tested and committed. `tools/check.sh` exits 0 on the last commit, the tree is clean, and all 15 planted faults failed at least one test.

### `tools/check.sh`
- **Before any change, on `18567cd`:** exit 0. It printed `All tests passed!`, `PASS`, `EXIT 0`, and `coverage: 12196 of 12454 lines = 97.93%`. Part 1's state was sound.
- **First commit, `71d65dc`:** exit 0 (log `check1.log`).
- **Last commit, `5c5e07e`:** exit 0. Last lines:
  - `test report: 147 suites, 1 skipped test(s), 1 allowed`
  - `coverage: 12324 of 12587 lines = 97.91% (minimum 85%), 135 files under lib/, 8 excluded`
  - the Linux integration tests: `00:29 +4: All tests passed!`, then `PASS`, then `EXIT 0`
- The logs are in `/tmp/claude-1000/s/999080772659/scratchpad/trip-l/` (`check0.log`, `check1.log`, `check2.log`).
- **Other commands:** `flutter analyze` gives `No issues found!`. `flutter test test/data test/reminders test/completion test/rules` gives `+2442: All tests passed!` (run before the last test additions).

### Gate lines (`python3 -I tools/gate.py`)
- **M5:** `M5 FIELD-59: 2 test file(s): test/completion/completion_check_test.dart, test/data/repositories/run_closer_test.dart`; `M5: 27 requirements, 26 not proven`
- **M6:** `M6: 11 requirements, 11 not proven`
- **M7:** `M7: 35 requirements, 29 not proven`. The proven lines:
  - FIELD-30: `completion_check_test.dart`, `run_closer_test.dart`
  - FIELD-31: `completion_check_test.dart`, `run_closer_test.dart`
  - FIELD-36: `completion_check_test.dart`, `test/data/db/run_closing_test.dart`, `run_closer_test.dart`
  - FIELD-12: `completion_check_test.dart`, `run_closer_test.dart`
  - FIELD-46: `completion_check_test.dart`, `run_closer_test.dart`
  - CHK-14: 3 files, unchanged

### Worktree and git
- Worktree `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_7a297838-bd1-1`, branch `worktree-wf_7a297838-bd1-1`.
- Started from `18567cd`. At the start the tree was clean, `merge-base --is-ancestor main HEAD` exited 0, and no foreign commit or edit appeared while I worked.
- My commits:
  - `71d65dc`: the closing, the snapshot, the change area, the light read, and the corrected tests.
  - `5c5e07e`: the tests that the faults showed missing, and rules.md section 10.
- `git status --short` at the end: empty.

### What I built
1. **The closing (map of M7, W2), `71d65dc`.**
   - `completeRun(runId, {warnings, skipped})` runs in one transaction, in this order:
     1. check the reason;
     2. mark the run as changed (a closed run is refused before either function is called);
     3. read the run;
     4. call `skipped`;
     5. record each named step as skipped: a missing answer is created, a `not_answered` one is written over;
     6. read the run again;
     7. call `warnings` on that second reading and write the warnings;
     8. compute the hash and close.
   - These keys are refused with an `ArgumentError` named `skipped`, before any is written: an answered step, a key named twice, a key that cannot be stored. What either function throws is rethrown as it was, and any failure rolls everything back.
   - `abortRun` takes no skips.
   - `RunCloser.complete` passes `skipsAtCompletion`. That function decodes the run, runs `checkCompletion(completionInputOf(...))`, and throws `CompletionRefusedException(runId, blockers)` when the run cannot be completed. Otherwise it returns the steps to record, and `complete` returns them.
   - `RunCloser.abort` never asks the completion rules. RunCloser stays the only caller (the existing source test passes).
   - Tests: `test/data/db/run_closing_test.dart` and the new group in `run_closer_test.dart`. Each step is tested on a file database: the skips function throws; a refused key; the warnings throw; a warning that the schema refuses; a warning of another run; the clock at closing; a RunCloser-level clock fault after the skips. An abort with blockers is tested too.
2. **The snapshot (map of M5, C.1).** `runSnapshot(runId)` returns a `RunSnapshot` read in one read transaction, or null when the run does not exist.
   - `atClosing` is the same `RunAtClosing` the closing reads.
   - `cellsAtRunDate` is what `cellsInstalledAt` gives at the run's date.
   - It writes nothing and signals nothing.
   - Tests: equal to the separate reads; the cells at the run's date, not today's; every statement in one transaction with no write (a drift `QueryInterceptor` on an in-memory database).
3. **The change signal.**
   - New `DataArea.runContent`, signalled with the unit by `saveValue`, `saveStepState`, `saveStepTimer` and `saveRunText`.
   - `saveRunDateTime` signals `runs` and `runContent`.
   - Start, complete, abort, cancel and `recordWarning` still signal `runs` only.
   - Tests: each write's areas, and a counting test: 100 saves of a text wake a reader of `runs` 0 times and a reader of `runContent` 100 times.
4. **The light read (map of M7, W6, layer half).** `runSummariesOf(unitId)` returns a `RunSummary` for each run:
   - id, unit, definition id and key, status, date, time, origin;
   - `infoCount`, `warningCount` and `criticalCount`, plus `countOf(level)`.
   - Newest first; every status; one read transaction; columns chosen by name.
   - Tests: content, order and counts (one level in two runs, another unit, a cancelled run). No statement names a frozen-copy column. With non-UTF-8 bytes put into the three frozen copies behind the triggers, `runsOf` fails and `runSummariesOf` returns the same result as before.
5. **The missing items of the maps:**
   - **Built:** the completion check (part 1), the skips in the closing, the refusal, the light read, the snapshot, the change area.
   - **Not mine:** the runs repository, `DiverData.runs()`, the new `DiverRefusal` values and the run-level warnings presenter are task R's (wave 2). `application_data.dart` is J's file.
   - **Cut by D61 (k), so I did not stop on it:** cells created for a run dated in the past (R2 open). A past run with 4 cells on a unit brought back to 3 would need schema version 3, which the trip does not need.
   - **Not layer code:** the row-text placeholder splitter (format), the whole-months display for R10 (rules or core), and the storage conventions of D61 (b) and (c), which R applies.
   - From HANDOFF "Kept for later" for M5/M7, the only layer item was the light read: built.
6. **The timing.** A whole completion of the shipped Sidewinder list on a file database was printed by the test:
   - `48 rows, 11 values, 6 steps recorded as skipped`;
   - 30 to 31 ms in single runs and 52 ms inside the full `tools/check.sh` run, on this desktop.

### Where I left the plan or the map, and why
- **The new value types live in `lib/data/db/run_reads.dart`** (`RunSnapshot`, `RunSummary`, `ClosingSkips`). `local_database.dart` imports it and does not export it. The wall fixtures (`screens_reach_the_repositories_fixtures.dart`, J's file) pin every public name of `local_database.dart`. Adding the names there broke two fixtures I may not touch, and the change does not loosen the wall.
- **`runSnapshot` returns a `RunSnapshot`** (a `RunAtClosing` plus `cellsAtRunDate`), not a bare `RunAtClosing`. The brief asks for the cells at the date of the run.
- **The refusal comes from the skips function, not the warnings function** (the map's W2/item 3). The completion rules must run before anything is written.
- **`complete` returns `List<String>`** (the skipped keys), not `void`.
- **`saveRunDateTime` also signals `runs`.** A date is shown and ordered in a list of runs.

### Requirements my tests now prove
- **FIELD-30** (L84, "a checklist cannot be completed while a mandatory value is missing."), in `run_closer_test.dart`:
  - a refused run carries every blocker and nothing is written;
  - one half-typed required value is refused alone, then completes once typed;
  - on the shipped Sidewinder, a passed optional step with its required value empty is refused with that value.
- **FIELD-31** (L85): a mandatory step left unanswered is refused; an optional one left unanswered completes.
- **FIELD-36** (L86), the record part:
  - layer test: the steps are recorded as skipped in the closing transaction, and the hash matches after reopening;
  - RunCloser on trial: R7 recorded as skipped;
  - shipped Sidewinder: every optional step recorded as skipped.
- **FIELD-12 and FIELD-46** (L93), the record part: on the shipped Sidewinder, the row whose role is pre-breathe (read from the file) is left unticked, the run completes, and the row is recorded as skipped.
- **FIELD-59** (L84, "A mandatory value of an optional step is needed only when the step is ticked."): on the shipped Sidewinder, an optional step with a required value, left unanswered without the value, completes.

### Faults
15 faults, planted in one copy in my scratch folder. Each was run on `run_closing_test`, `run_closer_test`, `closing_record_test` and `units_cells_settings_test`, then restored. Every one fails at least one test. Logs: `faults1.log`, `faults2.log`.
- **F1:** the completion written although the rules refuse. 3 failures (the refusal test, and both Sidewinder tests).
- **F2:** the skips written outside the closing transaction (`saveStepState`), then a closing that fails.
  - First run: 0 failures. The existing fault test had no optional step left unanswered.
  - I added a test of a RunCloser clock fault after the skips. Second run: 1 failure, that test.
- **F3:** the warnings judged before the skips are read again. 1 failure (the layer FIELD-36 test).
- **F4:** an abort stopped by a missing value. 6 failures (every abort test).
- **F5:** the snapshot read in several transactions.
  - First run: 0 failures. The concurrency test never catches it.
  - I added the interceptor test. Second run: 1 failure.
  - I kept the concurrency test as a property test. It has not been seen failing on its own.
- **F6:** a field save that also signals the area of the units. 2 failures.
- **F7:** the light read also selecting `definition_json`. 1 failure (the "no frozen copy" test).
- **F8:** the hash computed before the skips are written. 10 failures, all with the read-back `StateError`.
- **F9:** an answered step accepted as skipped. 1 failure.
- **F10:** the skips checked but not recorded. 2 failures.
- **F11:** the history oldest first. 1 failure.
- **F12:** a date change that does not signal `runs`. 2 failures.
- **F13:** the snapshot with today's cells instead of those at the run's date. 1 failure.
- **F14:** `completionInputOf` without the value texts. 3 failures.
- **F15:** warnings counted by level across runs. 1 failure, after the test gave the same level to two runs.

The copy has been deleted.

### What I corrected of part 1
Nothing in its code: I read `completion.dart` whole and found nothing wrong that a test shows. I confirmed its claim that `tools/check.sh` exits 0 on `18567cd`.

One remark, not corrected. A row of undecided kind asks nothing, even unanswered (part 1's decision, rules.md 10, rule 2). `judgeRun` does the same: no tick key means no tick. Under D61 (g) read strictly, it could refuse instead. No shipped file has such a row; the only open markers are `sidewinder.Q9`, `cell-types.Q2` and `cell-types.Q3`. Left for the main session.

### Existing tests that my change broke, corrected
- **`test/data/db/units_cells_settings_test.dart`:** five expectations of the change signal now expect `runContent`, and the date expects `runs` plus `runContent`.
- **`test/reminders/cell_reminders_test.dart`:** one line. The exhaustive switch over `DataArea` gains `DataArea.runContent` in the `isFalse` branch: a field save must not trigger a reminder pass.
- **`test/data/immutability_test.dart`:** the pinned list of interface methods gains `runSnapshot` and `runSummariesOf`.
- **`test/data/repositories/run_closer_test.dart` (8 tests) and `closing_record_test.dart` (2 tests):** each `complete` call is now preceded by `answerWhatCompletionAsks`. That helper is in the new `test/data/db/completion_support.dart`. It passes the mandatory steps and types invented numbers inside the invented limits (`trialNumbersInsideTheLimits`). In `run_closer_test`, `_expected` and every other assertion are unchanged; the closing-record tests still compare with what `judgeRun` gives. No assertion was weakened.
- **The "rules throw" test** now reaches the judgement. Before, it would meet the completion refusal first.

### FOR THE NEXT TASKS: the API as built
Import `package:universal_ccr_checklist/data/db/local_database.dart`, and also `.../data/db/run_reads.dart` for the new types.

- **`typedef ClosingSkips = List<String> Function(RunAtClosing run)`**, in `run_reads.dart`. It is synchronous and runs inside the completing transaction.
- **`LocalDatabase.completeRun(int runId, {ClosingWarnings? warnings, ClosingSkips? skipped})`**
  - Order: mark, read, skipped, write skips, read again, warnings, hash, close.
  - Refuses:
    - `ClosedRunException` for a closed run, `StateError` for a missing run;
    - `ArgumentError(name: 'skipped')` for an answered step, a key named twice, or a key that cannot be stored;
    - `ArgumentError` for a warning of another run;
    - whatever either function throws, rethrown unchanged.
  - Nothing is written on any failure.
- **`LocalDatabase.abortRun`:** unchanged, no skips.
- **`LocalDatabase.runSnapshot(int runId) → Future<RunSnapshot?>`**
  - `RunSnapshot{atClosing: RunAtClosing, cellsAtRunDate: List<CellRow>}`; `run` is a getter for `atClosing.run`.
  - Value equality. Any status. Null when the run does not exist. It writes and signals nothing.
- **`LocalDatabase.runSummariesOf(int unitId) → Future<List<RunSummary>>`**
  - `RunSummary{id, unitId, definitionId, definitionKey, status, date, time, origin, infoCount, warningCount, criticalCount}` and `countOf(WarningLevel)`.
  - Newest first: date, then time (no time last), then id. A cancelled run is absent. There is no list title: read the definition.
- **`DataArea.runContent`:** a field saved. A reader of one run listens to `runs` and `runContent`. A reader of lists of runs listens to `runs` only.
- **`run_closer.dart`:**
  - `RunCloser.complete(int runId) → Future<List<String>>`, the keys recorded as skipped, in list order. Throws:
    - `CompletionRefusedException{runId, blockers}` (`blockers` is never empty);
    - `FrozenRunException`;
    - `ClosedRunException`;
    - whatever the rules throw.
  - `RunCloser.abort(int runId, {String? reason})`: unchanged; never asks the completion rules.
  - `List<String> skipsAtCompletion(RunAtClosing)`.
  - `CompletionInput completionInputOf(RunAtClosing run, FrozenRun frozen)`. It holds `judgementInputOf`, `unitCellCount`, and `{valueId: text}` for each value that has a text.
  - **For the live run screen (R):**
    - `final s = await db.runSnapshot(id);`
    - `final f = decodeFrozenRun(s!.run);` (cache it per run: the copies never change)
    - `judgeRun(judgementInputOf(s.atClosing, f))`
    - `checkCompletion(completionInputOf(s.atClosing, f))`
- **Test helpers** (`test/data/db/completion_support.dart`): `completionOf(db, runId)`, `answerWhatCompletionAsks(db, runId, numberOf: ...)`, `trialNumbersInsideTheLimits`.

### Decisions taken
1. The skips function is the place of the refusal, so the completion rules read the same run that is closed.
2. Skips are written before the second read, then judged and hashed.
3. A skipped key whose answer is answered, or a key named twice, is refused before anything is written.
4. The new types are in `run_reads.dart` (for the wall fixtures).
5. The date change signals `runs` and `runContent`. `recordWarning` keeps `runs`.
6. Summaries are newest first, include in-progress runs, and carry no list title.
7. `complete` returns the skipped keys.
8. The snapshot holds the cells at the run's date, as `cellsInstalledAt` gives them. The present behaviour of R2 and R8 is kept: it can give two cells at one position.

### Changes needed in files that are not mine
- **`docs/step-7/database.md`** (text to place word for word):
  - In "Closing a run with its warnings", a new bullet after "**One transaction.**":
    > - **The steps recorded as skipped** (the trip build, task L; decision D61 (g)). `completeRun(runId, {warnings, skipped})` also takes a `ClosingSkips` (`lib/data/db/run_reads.dart`), a synchronous function. In the transaction: the reason is checked; the run is marked as changed (refused for a closed run, `ClosedRunException`, or one that does not exist, `StateError`, before either function is called); the run is read (`RunAtClosing`); `skipped` is called on it; each step it names is recorded as skipped, its answer created or a `not_answered` answer written over (an `ArgumentError` named `skipped`, before any of them is written, for a step whose answer is passed, failed or skipped, a step named twice, or a key that cannot be stored); the run is read again; `warnings` is called on that second reading; the warnings are written; the hash is computed and the run closed. So the skips are judged and hashed with the run. What either function throws is thrown again as it was; any failure, at any step, rolls everything back, the skips included: the run stays in progress exactly as it was. `abortRun` takes no skips: an abort leaves a step unanswered as it is (REQUIREMENTS.md records as skipped an optional step left unanswered "when the checklist is completed"). `RunCloser.complete` gives `skipsAtCompletion`, which decodes the run and calls `checkCompletion` (rules.md, section 10) on `completionInputOf(run, frozen)`: when the run cannot be completed it throws `CompletionRefusedException(runId, blockers)` and nothing is written; otherwise it returns `skippedAtCompletion`, which `complete` returns once the run is closed. `RunCloser.abort` never calls it ("The diver can abort at any moment."). Tests: `test/data/db/run_closing_test.dart` (each step of the order, all or nothing at each) and `test/data/repositories/run_closer_test.dart` (the refusal, the record, the abort, the shipped Sidewinder list with the time of a whole completion printed).
  - A new section before "The repositories of the screens":
    > ## Reading a run in progress, and the runs of a unit
    >
    > The trip build, task L (the map of M5, C.1; the map of M7, W6; the plan, risk 5). No schema change.
    >
    > - **`runSnapshot(runId)`** gives a `RunSnapshot` (`run_reads.dart`), read in one read transaction: `atClosing`, the `RunAtClosing` that the closing reads (the run with its frozen copies, its answers, its values, the cells of its unit, removed ones included), and `cellsAtRunDate`, what `cellsInstalledAt(unit, run.date)` gives in the same transaction (the present behaviour of R2 and R8 included). Null for a run that does not exist; any status. It writes and announces nothing. The run screen judges a run in progress with `judgeRun(judgementInputOf(snapshot.atClosing, frozen))` and asks what is missing with `checkCompletion(completionInputOf(snapshot.atClosing, frozen))`, the functions the closing calls: what it shows is what the closing would record or refuse on the same state of the file. A test sees every statement of it run in one transaction, with no write.
    > - **`runSummariesOf(unitId)`** gives the runs of a unit, whatever their status (a cancelled run is deleted, so not there), newest first (by date, then time, a run with no time after those of its day that have one, then the latest started), each a `RunSummary`: its identifier, unit, definition and key of its list, status, date, time, origin, and the number of recorded warnings at each level (one grouped count). It reads no column of a frozen copy, by name, in one read transaction: a test sees its statements, and another puts bytes that are not UTF-8 in the three frozen copies of a run behind the triggers: `runsOf` fails, `runSummariesOf` gives the run as before. The title of a list is not in it: the definition or a decoded copy gives it.
    > - **The area of a field saved.** `DataArea.runContent` is announced, with the unit of the run, by `saveValue`, `saveStepState`, `saveStepTimer` and `saveRunText`; `saveRunDateTime` announces `runs` and `runContent` (a date changes what a list of the runs shows and its order); `startRun`, `completeRun`, `abortRun`, `cancelRun` and `recordWarning` announce `runs`, as before. A reader of the lists of runs (the screen of a unit, the history) listens to `runs` only, so that a keystroke does not wake it (a test: a hundred saves of a text wake a reader of `runs` zero times); a reader of what one run holds listens to both. The enum is not stored.
  - Rows for "Decisions taken" (numbered after 75; renumber as needed):
    > | 76 | Trip build, task L. `completeRun` takes a function of the steps to record as skipped (`ClosingSkips`), called in the closing transaction after the run is marked and read; the skips are written, the run read again, and only then judged and hashed. A key whose answer is answered, or named twice, is refused before any is written. `abortRun` takes none. | The map of M7, W2; REQUIREMENTS.md: "An optional step left unanswered when the checklist is completed is recorded as skipped."; decision D61 (g). What is judged and hashed is what is closed (decision B of M3). |
    > | 77 | Trip build, task L. The refusal of a completion is thrown by the function of the skips (`RunCloser`: `CompletionRefusedException` with every reason), so that the completion rules read the run as the closing transaction reads it and nothing is written. | The map of M7, W2. |
    > | 78 | Trip build, task L. `runSnapshot` in one read transaction, with the cells installed at the date of the run. | The map of M5, C.1: "Reads in separate transactions give a mixed judgement". |
    > | 79 | Trip build, task L. `DataArea.runContent` for a field saved; a date also `runs`. | The plan of the trip build, risk 5; D45 (l). |
    > | 80 | Trip build, task L. `runSummariesOf` newest first, with the counts per level, without the frozen copies and without the title of the list. | The map of M7, W6; HANDOFF, "A light read of the runs of a unit for the history"; D45 (l). |
    > | 81 | Trip build, task L. `RunSnapshot`, `RunSummary` and `ClosingSkips` live in `lib/data/db/run_reads.dart`, imported by `local_database.dart` and not exported by it; a caller imports both. | The fixtures of the wall test pin every public name of `local_database.dart`. The test of the imports in `immutability_test.dart` allows outside `lib/data/db` only `local_database.dart`, `open_local_database.dart` and `manufacture_date.dart`: the first file outside that imports `run_reads.dart` (the runs repository) adds it to that list, with its reason. |
- **For R (next wave):**
  - add `'run_reads.dart'` to `allowed` in `test/data/immutability_test.dart` when the repository first imports it (I did not add it, since no `lib/` file needs it yet);
  - if a repository exports `RunSummary` or `RunSnapshot` to the screens, the wall's `layerValueTypes` must say so (J's and R's files).
- **`test/reminders/cell_reminders_test.dart`:** I changed one line (`DataArea.runContent ||`). It is in no owner list, but J's scheduler work may meet it at merge.
- **`lib/rules/judge_run.dart`:** its private `_rowApplies` could call `rowApplies` (part 1's note, still open).

### What I did not do
- The runs repository, `DiverData.runs()`, the `DiverRefusal` values and the run-warnings presenter (task R).
- `docs/step-7/database.md` (text above).
- No schema change; the wall and the lint are untouched.
- No change to part 1's undecided-kind decision (remark above).
- The concurrency snapshot test is kept, but it does not catch F5 by itself; the interceptor test does.

### Questions for Arnaud
none
