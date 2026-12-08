# Task R: the runs repository

## Seams
No member of a seam changed. `runs_repository.dart`, `run_view.dart`, `run_row_parts.dart`, `timer_alerts.dart` and the run route are untouched. One additive interface member outside the seam files: `DiverData.runs()` in `lib/startup/application_data.dart`, which is my file. Adding it made one shared test fixture fail to compile, so I corrected it (listed under "Existing test lines I changed").

## tools/check.sh
- **Before any change**, on 7ea7905: exit 0. Log: `/tmp/claude-1000/s/999080772659/scratchpad/trip-r/check0.log`.
- **On my last commit 830f1e3, tree clean**: exit 0. Log: `.../trip-r/check2.log`.
  - `test report: 165 suites, 1 skipped test(s), 1 allowed`
  - `coverage: 13900 of 14321 lines = 97.06% (minimum 85%), 151 files under lib/, 8 excluded`
  - The Linux integration tests end with `durable saving: 45 saves … median 9.18 ms`, `All tests passed!`, `PASS`, `EXIT 0`.
- One intermediate run (check1.log) exited 1 at the step "format". I had edited a test while it ran. I formatted, committed, and the next run passed.

## Gates (`python3 -I tools/gate.py`)
| Gate | Before | Now |
|---|---|---|
| M5 | 27 requirements, 26 not proven | 27 requirements, 14 not proven |
| M6 | 11 requirements, 6 not proven | unchanged |
| M7 | 35 requirements, 29 not proven | 35 requirements, 20 not proven |

## Git
- Worktree `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_e836e29a-cad-1`, branch `worktree-wf_e836e29a-cad-1`, started from 7ea7905.
- Commits:
  - 81109b4: the implementation and its wiring
  - 636c877: the tests
  - 9c32ac7: the worksheet test
  - 2d1a66e: the "at least" test, and an empty abort reason counts as no reason
  - 830f1e3: test names
- `git status --short` prints nothing.

## What I built
Everything is in `lib/data/repositories/database_runs_repository.dart` (`DatabaseRunsRepository`, commit 81109b4).

- **Wiring:** `OpenedData.runs` builds it, and `DiverData.runs()` hands it to the screens.
- **The wall:** `DatabaseRunsRepository` is added to `implementationTypes` in `wall.dart`, and to the list of classes that keep the layer under a private name in `screens_reach_the_repositories_test.dart`. The wall is tightened, never loosened.
- **No file of `lib/data/db` is imported** besides `local_database.dart`, so `immutability_test.dart` did not change.

**1. Start.** It goes through `RunStarter` only, with origin `app`, the diver's name from the settings, and the date and time the caller gives.
- Refusals, each with nothing written:
  - another run in progress: `StartRefusedRunInProgress(head)`;
  - unit or list not there: `RunGone`;
  - archived unit; retired list;
  - D61 (a): every position 1..cellCount must hold exactly one cell at the date. Otherwise `RefusedCellsAtDate` with each failing position: `RunNoCellAtPosition` or `RunCellsAtPosition`.
- The exceptions of the layer map to the same outcomes when a race reaches them.

**2. The view of a run in progress.** One `runSnapshot`, then:
- **Frozen copies:** decoded once per run and cached. The cache key includes the three JSON texts, so a run id reused after a cancel is a different run.
- **Judgement:** `judgeRun(judgementInputOf(snapshot, frozen))`, with the frozen types, the date of the run and the cells it points to.
- **Completion:** `checkCompletion(completionInputOf(...))` gives `blockers`, `blocksCompletion` and `skippedAtCompletion` (empty when there are blockers).
- **Rows:** only rows that apply (`rowApplies`), with `appliesNotDecided` and the question when the sheet leaves the hardware open. Each row has its number among the step and reminder rows, counted over the whole frozen list.
- **Steps:** a tick read as the completion reads it, so a row whose kind is undecided gets an undecided tick. `maySkip` comes from the seam.
- **Values:**
  - unit by the setting, the file, none, or undecided;
  - one slot per position for a value per cell, with the cell at the run date and its target;
  - `takesNoValue` when the type's kind is undecided;
  - the battery target is `AboutBattery(value.battery)`, the file id `sidewinder.B1`.
- **Entries:**
  - a number is shown converted for depth and weight;
  - a half-typed number shows as `RunEntryTyping`;
  - text, choice;
  - R10 `RunEntryCellAge`: whole months at the run date, `judged` with frozen types at the run date, `dates` from `ageLimitDates`.
- **Timers:** `rowTimerOf(frozenRow, frozen.cellTypes)` once, a `RunTimedView` unless `NoTimer`, the stored `TimerRecord` or `TimerRecord.none`.
- **Worksheets:** from `worksheetTable` only, mapped as the round-2 report of Z says. The reason of the second column is passed through unchanged (`WaitsFor(cell-types.Q3)`). The application texts come from the frozen copy.
- **Placement of judgements:**
  - by value id, then the value's row, key and cell;
  - by answer id, then the row; a `timedTestStopped` warning goes on the timer;
  - what no drawn spot takes goes to its row's judgements, or to `unplaced`. Nothing is dropped.
- **"At least":** a `NotJudged` with `wouldRaise` pairs with the warning of the same place and the same key. Failing that, it pairs with every warning of that place. A paired entry is not drawn twice.
- **When the rules throw:** `RunUnreadable(head)`, never a view without its judgement. When the frozen copies cannot be read: `RunUnreadable` with a null title.

**3. Saves.** Each is one layer call, so one transaction.
- Outcomes:
  - gone: `RunGone`;
  - closed: `RunAlreadyClosed(state)`;
  - the layer's `ArgumentError` on an open run: `SaveRefusedNotStorable`.
- A number with a text at the same time, or a negative time held, throws `ArgumentError`.
- **Depth and weight:**
  - a depth typed in feet is stored in metres, a weight in pounds in kilograms, with exact factors;
  - shown back exactly when the quotient ends, otherwise rounded half up to 2 decimals;
  - while the setting is not chosen, a typed number is kept as its text only.
- **Date change:** refused (D61 (a)) when a position would not hold exactly one cell, or would hold another cell than one its stored values point to (`RunCellAtPosition` of the new cell). Nothing is written then.

**4. Complete, abort, cancel.** Through `RunCloser` only.
- **Complete:**
  - refused: `CompletionRefused`, with the blockers mapped (`notReadable` becomes `valueMissing`);
  - not judged: frozen copies unreadable, or a rules failure (tagged in the judge passed to `RunCloser`) gives `CompletionNotJudged`;
  - a closed run gives `RunAlreadyClosed`.
- **Abort:** a refused reason is followed by an abort without it, which gives `RunAborted(reasonKept: false)`. An empty reason counts as none.
- **Cancel:** `RunCancelled`, and the cache entry is dropped.

**5. History.**
- `summaries`: unit gone gives null. Otherwise the light `runSummariesOf`, newest first, with recorded counts per level. The layer's `RunSummary` is imported with a prefix and never handed out.
- `record`:
  - gone: `RunGone`; in progress: `RecordInProgress`;
  - unreadable copies, or rules that throw on the record: `RecordUnreadable` with the recorded rows;
  - otherwise `RecordOpened`.
- **What a record shows:**
  - The warnings are the **recorded rows**. Each is matched to a recomputed warning only to get its form, via `newWarningOf(…) == row`; otherwise it is rebuilt from the stored fields.
  - The judgement computed again on the frozen copies only marks "at least" and lists what was not judged (rules.md 2.4.4).
  - Positions come from the cell and position stored with each value. A position with no stored value falls back to the cells at the run date.
  - `RunEntryCellAge.judged` is null and there are no targets.
  - The hash check: `matches`, `differs`, or `cannotBeChecked` when no computed hash exists. `showsDraftNotice` is read from the frozen files.
- `run()` on a closed run gives `RunOpened(record.view)`.

**6. Change signal.** `changes()` is the layer's stream.
- Every field save announces `{runContent}` only; a date change announces `{runs, runContent}`; a start announces `{runs}`.
- One test makes 5 keystroke saves, each followed by a read, plus a state save and a text save. It sees exactly 7 changes, each `{runContent}`, and 1 decode of the frozen copies.

## Tests
New files, on file databases seeded from the shipped `assets/checklists`:
- `runs_repository_test.dart` (16 tests)
- `runs_repository_closing_test.dart` (9 tests)
- `runs_repository_at_least_test.dart` (1 test, on the invented trial files, row R5.7 of rules.md)
- `runs_repository_support.dart` (the fixture)

Every expected judgement is computed by `judgeRun`, `checkCompletion`, `worksheetTable`, `rowTimerOf`, `judgeCellAge` or `ageLimitDates` on the same snapshot. The inputs are named INVENTED.

Among them:
- **The judgement shown equals what the closing records:**
  - the recorded rows equal `newWarningOf` of the view's warnings, in the rules' order;
  - `judgementsOf(record)` equals `judgementsOf(view before)`;
  - the record entries equal those shown before;
  - the skipped steps listed by the view are the ones recorded.
- **The three timed rows R35, R37 and R46** run through the model, and their times held go to `judgeRun`.
- **A unit whose cell was changed before the run.**
- **A record after a cell change and a date correction:** the values stay on the stored cell, and only recorded warnings are shown.
- **The hash differs** after a change made behind the triggers.

## Requirements now named (each beside its quoted sentence, checked against REQUIREMENTS.md by `expectQuoted`)
Each proves the repository part only; the screen and wiring parts belong to S, C, E and H.

| Gate | Requirements | Test file |
|---|---|---|
| M5 | CHK-04, CHK-05, CHK-07, CHK-08, CHK-26, CHK-31, FIELD-15, FIELD-22, FIELD-32, FIELD-33, FIELD-34 | `runs_repository_test.dart` |
| M5 | FIELD-19 | `runs_repository_closing_test.dart` |
| M6 | FIELD-45 | `runs_repository_test.dart` |
| M7 | CHK-09, CHK-21 | `runs_repository_test.dart` |
| M7 | CHK-12, CHK-14, CHK-16, CHK-22, CHK-23, CHK-33, CHK-35, CHK-36, CHK-37, FIELD-30, FIELD-46 | `runs_repository_closing_test.dart` |
| outside these gates | CHK-19 (the age during the checklist), PLAT-30, PLAT-31 | `runs_repository_test.dart` |

## Faults (in a copy; script `/tmp/claude-1000/s/999080772659/scratchpad/trip-r/tools/faults.py`, logs `faults.log`, `faults2.log`, `faults3.log`)
Each fault made at least one test fail, except F20.
- **F1 positions off by one:** 25 failed; `Actual: RefusedCellsAtDate[[RunNoCellAtPosition[4]]]`.
- **F2 cell age judged at today's date:** CHK-19 test; `Expected: CellAgeJudged[[],[],[]] Actual: …cellAge…`.
- **F3 cell age judged with today's cell types:** CHK-19 test; `Expected …cellAgeNearing… Actual …cellAge…`.
- **F4 "9." saved as 9:** 2 failed; `Expected: RunEntryTyping[9.] Actual: RunEntryNumber[9]`.
- **F5 battery saved under a translated name:** `Expected … AboutBattery[sidewinder.B1] Actual … AboutBattery[Computer battery]`.
- **F6 depth stored in feet:** `Expected: 30.4800 Actual: 100`.
- **F7 a refused date change that moves values:** 2 failed; `Expected: 2026-12-06 Actual: 2026-11-01`.
- **F8 a view without its judgement:** `Expected: RunUnreadable Actual: RunOpened`.
- **F9 a record judged again:** the D63 (c) test failed on the set of warnings.
- **F10 a record placed by today's cells:** `Expected: RunCellAtPosition[1, 1] Actual: RunCellAtPosition[1, 4]`.
- **F11 a save that wakes the units** (planted in the layer's `_fieldSaved`): `Expected {runContent} Actual {runContent, units}`.
- **F12 a completion that writes before it refuses:** 3 failed (RunRow differs).
- **F13 no cache:** `Expected: <1> Actual: <6>`.
- **F14 no skipped steps listed:** failed.
- **F15 a slot never marked as stopping the completion:** 7 failed.
- **F16 the timer warning placed on the row:** failed.
- **F17 a negative time held accepted:** `Expected: throws ArgumentError`.
- **F18 an abort refused for its reason:** failed.
- **F19 the second column given as missing once typed:** `Expected ComputationNotDone[WaitsFor[cell-types.Q3]] Actual ComputationMissing`.
- **F20 survived.** I removed the check for a run in progress before the start; the layer's `RunAlreadyInProgressException` is mapped to the same refusal, so nothing observable changes. F20b, which maps that case to `RunGone`, was caught.
- **F21 start not refused for a position without a cell:** `Actual: RunStarted`.
- **F22 a closed run read with an empty view:** failed.
- **F23 an empty abort reason kept:** caught after I added an assertion (`Expected: null Actual: ''`).
- **F24 no "at least" pairing:** failed in the at-least test.

The copy is deleted.

## Where I left the plan
- **The history reads each run row.** `RunSummary` has no `lastChangedAt` and no `abortReason`, and `RunHead` requires the first, so `summaries` reads `run(id)` for each entry. The frozen copies are loaded as text and decoded once per run for the title. That goes against "no frozen copy loaded". It does not cost per keystroke, since a history list listens to `runs` only.
- **The pre-start cell check runs outside the start transaction.** `RunStarter` takes no extra check. The window is a cell written between the check and the start. Once a run is in progress, cells cannot change, so the date-change check has no such window.
- **The plan's `run_warnings.dart` is not a file.** The pairing lives inside the repository.
- **The Metric or Imperial setting is read outside the snapshot transaction.** Settings are not run content.

## New texts
None. No new key in `lib/l10n`.

## FOR THE NEXT TASKS
- **All:**
  - `DiverData.runs()`.
  - In tests, `FixedApplicationData(runs: FakeRunsRepository(...))` (defaults to an empty fake).
  - A worksheet view appears at every row that fills it, R11 and R42, with the whole table. A judgement on a worksheet value is drawn in both views.
- **S:**
  - A depth or weight field shows `RunUnitNotDecided(WaitsFor('settings.measurementSystem'))` while the setting is not chosen. It is the const `unitsSettingNotChosen`, exported by `database_runs_repository.dart`. The screen should say "choose Metric or Imperial in the settings", not "not decided yet (…)". That is the case on a fresh install.
  - V17 is required, so a run cannot complete until the setting is chosen.
  - Pass `typedIn: spec.unit` to every `saveNumber`.
  - Some judgements arrive in `row.judgements` because their spot was not drawn, for example a value about no cell.
- **C:**
  - Blockers are checked before the judgement. A run that has blockers and that the rules cannot judge gives `CompletionRefused`, not `CompletionNotJudged`.
  - `abort(reason: '')` stores no reason.
  - A second closing gives `RunAlreadyClosed`.
- **E:**
  - The start outcomes are as listed under 1. `RefusedCellsAtDate` lists only the failing positions.
  - `startableLists` is empty for an archived unit or a retired model.
- **H:**
  - `summaries(unitId)` and `record(runId)`.
  - The record view has null targets and `RunEntryCellAge.judged` null.
  - A position with no stored value shows the cells at the run date.
  - `RecordUnreadable.recorded` holds the recorded rows, as `RunWarningAt`.
- **G and P:**
  - `view.stepTimers` holds what the timers carry.
  - `timed.judgements` holds `timedTestStopped`.
  - A saved timer comes back in the view.

## FOR THE DEVICE TESTER
No integration test in this task.

## Decisions taken
1. A weight is stored in kg with the exact pound. The exact foot and pound are constants in the code. They cite NIST Handbook 44, Appendix C ("1 foot = 0.3048 meter (exactly)"; "1 avoirdupois pound = 0.453 592 37 kilogram (exactly)"). **I had no web access to open that page: the main session should check the citation.**
2. A depth or weight shown in the other unit is rounded half up to 2 decimals when the quotient does not end. No limit judges such a value.
3. While the setting is not chosen, a typed depth or weight is kept as its text and judged as missing.
4. The "at least" pairing works by same place and same key, else every warning of the place. The failed step and the timed test on one answer are not told apart by `what`; no shipped file has that case.
5. The record shows the recorded rows. The recomputation only marks "at least" and what was not judged. If it throws, the read gives `RecordUnreadable`.
6. A record position with no stored value falls back to the cells at the run date.
7. The completion blocker `notReadable` becomes `valueMissing`.
8. An empty abort reason counts as none.
9. Any stored value about a cell, even one cleared to nothing, counts for the date-change refusal.
10. The cell type rows are cached for the life of the repository. Only their key and kind are used.
11. Key validation is left to the layer. The repository does not check that a step or value key belongs to the run.

## Changes I need in files that are not mine
1. **`lib/data/db/run_reads.dart` and `drift_local_database.dart` (`runSummariesOf`):** add to `RunSummary` the fields `final DateTime lastChangedAt;` and `final String? abortReason;`, selected by name (`runs.lastChangedAt`, `runs.abortReason`). `summaries` can then drop its per-run `run(id)` read.
2. **`lib/data/repositories/run_starter.dart`:** let `start` take an optional `RunCheck? check`, run after `decodeFrozenRun`, so that the D61 (a) cell check runs inside the start transaction.

## Existing test lines I changed
- **`test/support/app_fixtures.dart`:**
  - a `FakeRunsRepository? runs` parameter;
  - a `runs_` field;
  - a `runs()` override;
  - two imports.
  - Reason: `DiverData` gained `runs()`, and the fixture would not compile without it. No assertion changed.
- **`test/data/repositories/wall.dart`:** `'DatabaseRunsRepository'` added to `implementationTypes`, plus its comment.
- **`test/data/repositories/screens_reach_the_repositories_test.dart`:** one line, `('database_runs_repository', 'DatabaseRunsRepository')`. These two only add a class.

## What I did not do
- No layer change.
- The race of the start cell check (see "Changes I need").
- No test of `RunCellAtPosition.takesNoValue`: the shipped types have decided kinds.
- No test of `RecordUnreadable` with unreadable frozen copies.
- No test of a retired list on start.

## Questions for Arnaud
None.
