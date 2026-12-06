## M3 correction round: report

All findings on the list are corrected. Nothing stopped me: the table of recorded warnings can hold an empty edge without a schema change. `tools/check.sh` exits 0 and `python3 -I tools/gate.py M3` prints "M3: 45 requirements, 0 not proven".

### Checks
- **`tools/check.sh`** on the last commit 4559478: exit 0.
  - Last lines: "00:18 +3: All tests passed!" (Linux integration), then "PASS".
  - Earlier lines: "test report: 81 suites, 1 skipped test(s), 1 allowed" and "coverage: 6462 of 6615 lines = 97.69% (minimum 85%)".
  - The step "gate 2: no numeric literal…" ran.
  - Log: /tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/63c04285-a8f0-4056-97cf-34125324bddc/scratchpad/m3-corrections/check3.log
- **`python3 -I tools/gate.py M3`**: exit 0, "M3: 45 requirements, 0 not proven".
- **Schema probe before D36 (1):** `abortRun` with a bound whose side is set and whose edge flag is NULL, a tolerance whose distance flag is NULL, and a row with no limit. Read back, the file reopened, `verifyRunHash` null: passed.
  - `schema.drift`, `drift_schemas`, the hash form and the kept file are unchanged (`check.sh` compares the schema).
- **Worktree:** /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_ae789bdb-c8d-1, branch worktree-wf_ae789bdb-c8d-1. Started from 18aaf0f, ended on 4559478. `git status --short` is empty.
- **Commits** (new, on that branch only):
  - 3a5b090: D36 (1) and (2), engine findings, table sync, closing S2, S3, R1, R6.
  - ba36db0: S1.
  - 6cd9060: S4.
  - 967375f: rules.md and database.md.
  - f712356: each table file keeps its own `runTable`. `tools/test_report.py` refused a support file that declares tests; I moved the function back rather than change the check.
  - 4559478: R4.19, R11.25 and R11.26, a row for each new branch, the real-file tests, the stale sentences.
- **Faults:** each was made in my copy /tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/63c04285-a8f0-4056-97cf-34125324bddc/scratchpad/m3-corrections/copy with the script fault.py beside it. Logs are in /tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/63c04285-a8f0-4056-97cf-34125324bddc/scratchpad/m3-corrections/faults/. Each fault below made `flutter test` exit 1 on the rows named, unless the line says otherwise.

### Findings (corrected: commit, test, the fault that fails it)

**Engine review**
- **1 (undecided linearity part):** 3a5b090; rows R8.23 to R8.26.
  - `filled` dropped → R8.23 fails. Formula without fallback attachment → R8.24. `holds` read as "not a linearity" → R8.25, R8.26.
  - Later branches, 4559478: R8.28 to R8.32 (faults m01, m07, m08, m09).
- **2 (table sync):** 3a5b090; `test/rules/table_sync_test.dart`.
  - It imports and runs all 12 table files and records each row as it runs.
  - Each `RuleRow` and `DurationRow` holds a word-for-word copy of its line of rules.md. Each table has a new "Result" column, compared with the result the test expects.
  - Faults: R1.4 "warning" changed to "critical" in the prose; input 30.549 changed to 30.551; the Result cell changed; R1.2 commented out; R1.2 moved into a list that never runs. Each fails, the last two with "R1.2 of the document did not run".
  - I cross-checked all 215 rows by script, "none" and "not judged" rows included: no mismatch between the prose and what runs.
- **3 (silent age):** 3a5b090; rows R7.31, R4.17, R4.18, R7.32, R7.33, and a test of `judgeCellAge` called with an unknown type key.
  - Faults e3a, e3b, e3c and m06 each fail. A row for the `levels.isNotEmpty` guard is R7.43 (m05).
- **4 (durations), with values S3 and S4:** 3a5b090 and 4559478; rows R11.20 to R11.26, plus a test on the generated Sidewinder file.
  - On that file: R46 gives the file's 5 min, minimum, keep going `notDecided` (Q28), also when asked with a role. R37 asked for the negative check gives no duration.
  - Faults e4a, e4b, e4c and m11 each fail.
- **5 (the four surviving mutants):** 3a5b090; rows R1.15, R1.16, R7.35 (requirement M4), R7.36. Each of the four mutants (e5a to e5d) now fails its row.
- **6 (`NotJudged` could throw):** 3a5b090. A sealed `Why` (`WaitsFor` or `Because`) replaces the run-time check. No fault can be run: the check is now made by the type, at compile time.
- **7 (part outside its definition):** 3a5b090; rows R8.27, R9.18, R8.28. With the guard removed, R9.18 fails.
- **9 (undecided units of a column):** 3a5b090; row R9.19. Fault e9 fails it.
- **10 (no installation date, undecided cell type):** 3a5b090; row R7.34. Fault e10 fails it.

**Closing review**
- **S1:** ba36db0; `data_drives_warning_test`.
  - Each level and each limit of a part is now also changed into every other level, the other side and the other edge. The value exactly on the number is probed too.
  - The reviewer's constant level for the linearity fails (LV9). So do a constant side and a constant edge (LV9), a constant millivolt level (LV3 to LV6), and a constant age side and edge (LV1, LV2, LV7).
- **S2 (D36 (2)):** 3a5b090; `run_closer_test`.
  - The rules throw: the completion is refused and nothing is written. The abort is recorded with one row (`notJudgedAtClosing`, level warning, no limit), and its hash verifies, also after the file is reopened.
  - A run whose copies do not decode is aborted the same way.
  - A failure of the database still fails the abort, with nothing written.
  - Fault: catch only `FormatException` → 2 tests fail.
- **S3:** 3a5b090. The exclusion now covers only the two declaring files and `*.g.dart`. The test also asserts that no other file of `lib/data/db` names the closing methods. The reviewer's `lib/data/db/zz_finish.dart` wrapper fails it.
- **S4:** 6cd9060; `tools/lint/**` with 18 tests.
  - `check.sh` exits 1 at the lint step on `DateTime.daysPerWeek * DateTime.daysPerWeek` and on `WarningLevel.critical.index`.
  - The lint also refuses `int.parse('0x4B')`, `'\x37\x35'` and the use of `maxFormatDepth`.
  - Still passing (unlikely forms): `'aaaaaaaaaaaa'.length`, `'75%'.split('%').first`, `'K'.codeUnits.first`, and arithmetic on allowed names such as `DateTime.monthsPerYear * DateTime.monthsPerYear`.
- **R1:** 3a5b090; new `test/data/repositories/closing_record_test.dart`, FIELD-04.
  - A 4-cell run raises all 7 causes and all 5 forms, with an edited level, an undecided edge, a cell past and a cell near its age limit, and a cell without manufacture date.
  - Each recorded row is compared field by field with `judgeRun`, through a mapping written in the test, also after reopening the file.
  - Faults: `editedByUser` dropped in `newWarningOf` passes the old FIELD-04 test and fails the new one. `numberRaises` dropped and `source` dropped also fail.
- **R4:** 967375f. rules.md 2.4.4 now says the truth: a typed number keeps its scale; an edit 41.30 is frozen as 41.3, scale 1. The closing test asserts it.
- **R5:** 967375f. rules.md 2.7 now names the `Duration.microsecondsPer*` conversion and says what it is used for.
- **R6:** 3a5b090.
  - `runCellOf(CellRow)` is public and used by `judgementInputOf`. Its test is in `run_closer_test` (day dropped as fault).
  - `CellRulesData` is provided in `lib/app.dart` when the data implements it. `test/startup/cell_rules_provider_test.dart` covers it; removing the provider fails it.
  - rules.md 2.9 says what M4 calls.

**Check on real values**
- **S1 and S2:** 3a5b090 and 4559478; two tests on the generated files in `shipped_files_run_test`.
  - Failed steps whose tick is undecided record the lower of GR8 and GR9, plus "not judged" for the rest. The old behaviour as a fault fails the test.
  - The battery V14 stays "not judged" at half and at twice its number. Defaulting the side fails the test.
  - rules.md section 8 states the point for the main session and the sheet.
- **R2:** 967375f; a paragraph in R8 "For milestone M6". I recomputed it by script: 6 of 18 values of `computed_linearity_pct` differ from the cut value.
- **Open points:** O12 settled by D36. O13 settled (L179, A16 (d)). O8 decided by L151 for the shipped file. O6 and O9 decided as engineering points. Only O7, O10 (solid state), O3 and O5 stay open.
- **D36 (1) by rows:**
  - Rows changed with D36: R4.9, R5.4, R5.6, R5.13, R5.16, R6.5, R10.6, R10.7.
  - Rows added for D36: R5.18, R5.19, R6.8, R7.37 to R7.42, R9.20 to R9.23, R10.12, R10.13, R4.19.
  - The per-form table of what every answer has in common is in R5.

### Not done, and shared files
- **Engine finding 11 (not on the list):** the oracle `undecidedMet` in `shipped_files_run_test` still encodes the rule from before D36. It will fail on a correct engine once a sheet decides a side alone.
- **`docs/step-7/gates.md` (not mine):** row M3 should add `test/data/repositories/closing_record_test.dart` beside `run_closer_test.dart`, as the test of the record against the rules.

### Decisions taken (rules.md section 9, items 9.25 to 9.32)
- **D36 read by its letter:** a level that is not decided, and a side that is not decided, stay "not judged" even for a value that no answer raises (R5.8, R5.19). The general rule of D36 would give "nothing" there. For the main session.
- **Hardware and cell type of a level** are judged by the D36 principle: not raised gives nothing, raised gives "not judged".
- **A raised level whose cell type is undecided** is never recorded, also in a file of one type (R4.19). Only an edge or a tick is recorded in part.
- **Failed step with an undecided tick:** the lower level is recorded, keyed by its general rule (GR8 when the two are equal).
- **A linearity level that names its own part** with an undecided cell type adds nothing (R8.31).
- **A row whose role is undecided** keeps its one duration given without a role (R11.25). A default waits for the role (R11.26).
- **New reasons:** `cellNotInInput`, `manufactureDateNotADate`, `notInDefinition`. `cellTypeUnknown` is said once per cell.
- **`notJudgedAtClosing`** is a word of `WarningCause`, written only by `RunCloser`.
- **`RunCloser`** takes `judge` (default `judgeRun`) so that a test can make the rules throw.
- **The output order** compares `WarningCause` values, never an index written by name.

### API changes that M4, M5 and M6 must follow
- **"Not judged" results:** `NotJudged(place, what, why: Why, wouldRaise)`, with `Why` one of `WaitsFor(question)` or `Because(reason)`. `LimitUnjudged`, `RuleNotUsable`, `ComputationNotDone` and `DurationNotDecided` take a `Why`. All keep `question` and `reason` getters.
- **New words:** reasons `cellNotInInput`, `manufactureDateNotADate`, `notInDefinition`; cause `WarningCause.notJudgedAtClosing`. M5 and M7 must show the cause; its row has no limit and no answer.
- **Empty edge:** a recorded warning may have `numberRaises` or `distanceRaises` null, meaning the edge was not decided (rules.md 2.4.4).
- **A failed step with an undecided tick** now records a warning.
- **`resolveDuration`:** a role the row lacks gives `NoDuration`. `KeepGoing.notDecided` comes with `ResolvedDuration.keepGoingQuestion`. M6 timers.
- **`judgeCellAge`** with an unknown type key returns `cellTypeUnknown`.
- **M4:** `context.read<CellRulesData>()`, then `judgeCellAge(runCellOf(cell), typeKey, await (await rules.currentCellTypes()).asTheyApplyNow(), today)`.
- **`RunCloser`:** `RunCloser({database, judge})`, `warningsAtClosing(run, {judge})`, `warningsAtAbort`, `notJudgedAtClosing(runId)`. An abort is no longer stopped by the judgement.
- **A new table row** needs its line in rules.md, with its Result cell, and the same line in `line:` of its test.

### Questions for Arnaud
1. **(O7)** You wrote: "The time a test was really held is recorded." When a timed test is stopped before its minimum, for example a positive check held less than its 3 minutes, is that a warning, or only recorded?
2. **(O10, solid state sensor only)** You wrote: "the age limit and the 75% linearity limit always apply." A solid state sensor reads 0 mV in air, so its linearity cannot be computed. Is that a critical warning, as a linearity below 75%, or no warning?
3. **(O3; to ask when a sheet of a model with solid state sensors writes such a limit)** You wrote: "a millivolt range printed by the model's checklist or manual does". A millivolt limit that a checklist has but that neither its form nor its manual prints, one we added or one you edited: does it apply to a solid state sensor?
   - Meanwhile the code applies it.
4. **(O5; waits with R2)** You wrote: "When a cell has no manufacture date, the warning from the manufacture date cannot be shown: a warning tells the user that the cell is missing its manufacture date, and it stays as long as the date is empty. It is an info (blue)." Does a cell without an installation date get the same info?
   - Meanwhile: "not judged", nothing recorded.

Already written in the sheets and waiting: F2/Q17, Q14, Q27 and Q28 of the Sidewinder sheet, Q2 and Q4 of the cell types sheet.
