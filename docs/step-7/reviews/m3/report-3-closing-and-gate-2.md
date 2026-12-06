# M3, stage 4: closing a run with its warnings, the shipped content outside a run, and the three checks of gate 2

All four points are built and committed. `tools/check.sh` exits 0 on the last commit (18aaf0f), and `python3 -I tools/gate.py M3` prints "M3: 45 requirements, 0 not proven". No line is proposed for `tools/gate-exceptions.txt`.

## For the main session first

1. **An abort can still fail as a whole. You need to rule on this.**
   - The brief says: "An abort is never stopped by its warnings nor by its reason". Your decision C says "Never pick a default", and an empty warning list would be read for ever as "no warning".
   - **The reason is handled.** A reason the database cannot store is refused before anything is written, as `AbortReasonRefusedException`. A second call with no reason then aborts and records the warnings.
   - **What still stops an abort:**
     - a run that cannot be read from its own row (`FrozenRunException`);
     - a warning row the schema refuses;
     - a failure of SQLite.
   - In every one of these cases nothing is written and the run stays in progress.
   - The alternative I rejected: close the run anyway, with no warnings. That would record "no warning" for ever, and a run that cannot be decoded cannot be judged.
   - `RunStarter` never starts a run that does not decode. The other test runs every form of warning row through the real table. Rules.md 9.22.
2. **The layer takes a function, not a list** (database.md decision 47). This changes what M4 and M5 inherit:
   - `completeRun(runId, {ClosingWarnings? warnings})` and `abortRun(runId, {reason, warnings})` take a synchronous function.
   - In one transaction the layer reads the run (`RunAtClosing`: the run, its answers, its values, the cells of its unit), calls the function, writes the warnings, and only then computes the hash.
   - So what is judged is exactly what is closed: no save can land between the judgement and the closing. `startRun` already takes its check this way.
   - Without `warnings` nothing extra is written. That keeps the layer's tests, `integration_test/durable_saving_test.dart` and the kept-file fixture unchanged.
3. **`CellRulesData` is not wired into any screen yet.** M4 must hand it to the home screen.
4. **45 requirements, not 46.** The coverage file and `gate.py` both count 45.

## What was built

**1. Closing a run** (`lib/data/db/local_database.dart`, `drift_local_database.dart`; new `lib/data/repositories/run_closer.dart`)
- `RunCloser.complete(runId)` and `RunCloser.abort(runId, {reason})` are the one way the application closes a run, the counterpart of `RunStarter`.
- `warningsAtClosing` decodes the run from its own row (`decodeFrozenRun`) and builds the input with `judgementInputOf`:
  - the date of the run, never the clock;
  - the frozen hardware options;
  - the cells the values point to, removed ones included.
- It then calls `judgeRun`. `newWarningOf` copies each warning word for word, with the key and source convention of rules.md 2.4.3 and 2.4.5.
- What the rules could not judge is never recorded. A critical warning never stops the closing.
- `recordWarning` stays, for the database layer's own tests only:
  - The kept-file fixture and the immutability tests use it.
  - A source test refuses the names `completeRun`, `abortRun` and `recordWarning` anywhere in `lib/` outside `lib/data/db` and `run_closer.dart`. It matches the bare names, so a tear-off is caught too.
- Warnings already on a run stay; the closing adds its own.
- The kept file of schema version 1, `drift_schemas`, `schema.drift` and `run_hash.dart` are unchanged: `git diff --stat cb45bbf HEAD -- lib/data/db/schema.drift drift_schemas test/data/db/kept lib/data/db/run_hash.dart docs/content tools/content` prints nothing. The migration test, which verifies the kept file, passes.
- Tests in `test/data/repositories/run_closer_test.dart` (13):
  - **FIELD-06**, quoting L89: a run with 4 critical warnings is completed through `RunCloser` and its hash matches.
  - **FIELD-04**, quoting L87: a run with values on both sides of its limits. The recorded warnings equal the rules' output field by field, one of each form of limit (bound, tolerance, comparison, tolerance between two answers, none), read back from the reopened file, and every hash verifies.
  - An aborted run records its warnings too (L173, no requirement number named).
  - A fault of the clock after the warnings were inserted leaves no warning, and the run is unchanged, `lastChangedAt` included.
  - A warning the database refuses, last in the list, leaves none of the others.
  - A warning of another run is refused.
  - A run that does not decode is neither completed nor aborted.
  - Closing twice records nothing twice.
  - A refused reason, then the abort without a reason.
  - A run dated in the past is judged at its own date.
  - Entries not judged are not recorded and do not stop the closing.
  - Earlier warnings stay.
  - The source test.

**2. The shipped content outside a run**
- New `lib/data/repositories/current_cell_types.dart`: `CurrentCellTypes.asTheyApplyNow()` gives the decoded copy that a run started now would freeze. It goes through the same `frozenCopiesOf`, so the user's edits of levels are in it.
- Reached through a second, small interface `CellRulesData.currentCellTypes()` in `lib/startup/application_data.dart`, implemented by `DatabaseApplicationData`.
- It is a second interface so that the fakes of `ApplicationData` in screen tests I do not own stay unchanged.
- Tests:
  - With no edit, the file equals the shipped file and what a run freezes.
  - An `editLevel` moves `judgeCellAge`: the warning becomes critical with source user, and the file equals the frozen copy of a run started now.
  - A start-up test in `test/startup/application_data_test.dart`.

**3a. The lint**
- `tools/lint/no_numeric_literals.py`, 182 lines, with 12 tests in `tools/lint/tests/`.
- A step of `tools/check.sh` runs the lint on `lib/rules`, then its own tests. Neither command is negated.
- It reads the Dart code and skips comments and strings, but scans the expressions inside string interpolation.
- It refuses `75`, `7_5`, `0x4B`, `.75`, `7.5e1`, `${75}`, and a string that is only a number (`'75'`).
- Its allow-list `ALLOWED` lives in the script. Each entry gives the file, the whole line, the literal and the reason. An entry that no longer matches a line fails, and so does a folder with no Dart file.
- Literals that remain in `lib/rules`:
  - the hundred of "per cent" in `computed.dart`;
  - the comparison results `0`, `-1`, `1` in `_Order` of `judge_run.dart`;
  - the counter start `int _seq = 0`.
- I replaced the one `< 0` with `.isNegative`.
- Out of its reach: digits inside a longer string that the code cuts out (`'GR75'.substring(2)` is caught only for the `2`), and numbers built from Dart's named constants.

**3b. `test/rules/data_drives_warning_test.dart`** (21 tests)
- For every level, general rule, part limit and formula number of the decoded shipped file, it changes one value in an in-memory copy, one unit of its last decimal place up and down (a day, a month or another level where that applies).
- It asserts the judgement of values just on each side of the old and of the new number, starting with the file as shipped.
- A level or rule with no probe fails.
- GR3 is read by no rule (M7 reads it). The test checks that no file of `lib/rules` names it and that changing it changes nothing.
- LV8 is asserted as not judged, with its question from the file.

**3c. `test/rules/shipped_levels_test.dart`** (24 tests)
- Each sentence is quoted and found word for word at its line.
- Number, unit, level, side and edge are read out of the sentence at test time:
  - no pattern holds a number of its own (a digit after a letter, as in "O2", is a name);
  - an English-to-format dictionary maps the words ("below", "past", "at the limit", "critical warning", "months"...) to the format's values;
  - no expected value is typed beside a sentence or read from the sheet.
- A `requirements` source of the value must contain the whole quote.
- Every level, part and general rule is claimed by exactly one group. LV8 is asserted as undecided with Q2.
- Rules of other milestones (GR3, GR4, GR5, GR7) are checked against their sentences under titles that name no requirement.

**4.** FIELD-06 is proven in `run_closer_test.dart`. CELL-11b, CELL-13, CELL-14, CELL-15, CELL-16a, CELL-16b and CELL-18 are proven in `shipped_levels_test.dart`.

## Evidence

**`tools/check.sh`** on 18aaf0f: exit 0. Last lines:
```
00:20 +3: All tests passed!
PASS
exit=0
```
- Unit and widget tests: "00:21 +1396 ~1: All tests passed!". The one skip is the kept-file writer, which was already there.
- Coverage: "6335 of 6498 lines = 97.49% (minimum 85%)".
- The integration tests on the Linux target ran inside it.
- Log: `/tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/63c04285-a8f0-4056-97cf-34125324bddc/scratchpad/m3-closing-and-gate-2/check-final2.log`.

**`python3 -I tools/gate.py M3`**: exit 0, "M3: 45 requirements, 0 not proven".
- FIELD-06 is named in `test/data/repositories/run_closer_test.dart`.
- CELL-11b, CELL-13, CELL-14, CELL-15, CELL-16a, CELL-16b and CELL-18 are named in `test/rules/shipped_levels_test.dart`.
- Every other requirement is named in at least one test.

**Requirement numbers in the test files I added:**
- `run_closer_test.dart`: FIELD-04, FIELD-06.
- `shipped_levels_test.dart`: only M3 numbers.
- `data_drives_warning_test.dart` and `current_cell_types_test.dart`: none.
- `application_data_test.dart` names DATA-05, which was already there.

**Git**
- Worktree: `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_ae789bdb-c8d-1`, branch `worktree-wf_ae789bdb-c8d-1`.
- Started from cb45bbf, ended on 18aaf0f.
- Commits: 93459ef, 6cc052d, 4e6f97d, b7331d4, 60c39e8, 4df5049, 18aaf0f.
- `git status --short` is empty.

**Deliberate faults**, applied in a copy under the scratch folder `/tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/63c04285-a8f0-4056-97cf-34125324bddc/scratchpad/m3-closing-and-gate-2/` (in `copy/`; logs `fault-*.log`, `*-faults*.log` and `lint-fault-*.log`):
- **The lint, through `tools/check.sh`:** `75` added to `lib/rules/computed.dart`. It printed `lib/rules/computed.dart:188: 75: final ExactDecimal faultLimit = ExactDecimal.fromInt(75);` and then `FAIL: python3 -I -B tools/lint/no_numeric_literals.py lib/rules`, exit 1.
  - For the copy to run `tools/check.sh`, it carried the worktree's `.git` pointer file, so that `git show` worked, with `GIT_OPTIONAL_LOCKS=0`. The file was deleted afterwards.
- **The lint, run directly:** `7_5`, `0x4B`, `.75`, `ExactDecimal.parse('75')` and `'${75}'` were each reported. `'GR75'.substring(2)` was reported only for the `2`.
- **The sheet:** a copy of `docs/content/cell-types.md` with one line changed, generated into the copy's assets, then `shipped_levels_test.dart` run on the copy. All failed (exit 1), and the restored sheet passed again:
  - 10 → 11 mV: CELL-13 failed, "Expected: the number 10, Actual: 11".
  - "below 9" → "at or below 9": CELL-13 failed, "Expected Known[false], Actual Known[true]".
  - critical → warning on LV6: CELL-16a failed.
  - months → years on LV1: CELL-11b failed, "Expected FormatUnit.months, Actual FormatUnit.years".
  - GR6 28 → 27: CELL-23 failed.
  - GR1 maximum → minimum: FIELD-10 failed.
  - LV6's Origin replaced by another real sentence of REQUIREMENTS.md: CELL-16a failed, "Expected: true, Actual: false". Run again with the strict source check.
- **The rules keeping an old value** (against `data_drives_warning_test.dart`); all exit 1:
  - divisor hard-coded to 0.21: the divisor probe failed;
  - the day 28 hard-coded: the GR6 probe failed, "at 29, judged on 2021-07-28";
  - kind hard-coded to maximum: GR1 and GR2 failed;
  - a low bound hard-coded to 9.5: LV3 and LV4 failed;
  - the mandatory step reading GR8: GR9 failed;
  - the time before the limit hard-coded to one month: GR4 failed.
- **The closing** (against `run_closer_test.dart` and `current_cell_types_test.dart`); all exit 1:
  - warnings written after the run is closed: 6 tests failed;
  - `RunCloser` closing without warnings: FIELD-06 failed, "Expected length 4, Actual []";
  - the run judged at the clock's date: 4 tests failed;
  - the low side mapped to high: FIELD-04 failed;
  - the check of a warning of another run removed: that test failed;
  - the abort reason not turned into `AbortReasonRefusedException`: that test failed, an `ArgumentError` was thrown instead;
  - `// ... database.completeRun(1);` added to `lib/main.dart`: the source test failed, `['lib/main.dart', ...]`;
  - `CurrentCellTypes` returning the shipped file instead of the applied one: the edit test failed.

## Decisions taken

All are written down: database.md decisions 47 to 50 and rules.md 9.21 to 9.24, with sections 2.8 and 2.9.
- The layer takes a function, read and called inside the closing transaction (point 2 above).
- `recordWarning` stays, for the database layer's own tests only, held by the source test.
- A closing adds its warnings to any already on the run and withdraws none.
- A refused abort reason is reported, with nothing written.
- A run that does not decode is not closed (9.22, point 1 above).
- `CellRulesData` and `CurrentCellTypes` are the smallest interface, with one builder shared with the frozen copy of a run.
- The lint is a Python script with its own tests. Its allow-list is keyed by file and whole line, and a stale entry fails.
- The shipped-levels test requires a source to contain the whole quote.
- Both gate tests change values in memory only. Their fixtures (readings, dates, steps) are marked as invented.

## API changes that M4 and M5 must follow

- **Closing:** close a run only through `RunCloser.complete` and `RunCloser.abort`. A source test refuses any other caller of `completeRun`, `abortRun` or `recordWarning` in `lib/`.
- **Abort:** `abort` throws `AbortReasonRefusedException` for a reason that cannot be stored. The screen should offer the abort without a reason (M7).
- **On-screen judgement (M5):** judge with `judgementInputOf` plus `judgeRun` on the run's own frozen copies, so that the screen and the record agree. Never with `CurrentCellTypes`.
- **Cells outside a run (M4):** `CellRulesData.currentCellTypes()` gives a `CurrentCellTypes`; pass `asTheyApplyNow()` to `judgeCellAge` with today's date.

## Not done, and changes needed in shared files

- No screen, no device, no Android build. Nothing was changed in `docs/content`, `tools/content`, the schema or the hash.
- `docs/step-7/seeding.md`, "Which read judges a value", could name `CurrentCellTypes` (I do not own it). Rules.md 2.9 says it.
- Still open from stage 3: `CalendarDate` imports Flutter (`lib/core/dates/calendar_date.dart`), so the rules run under `flutter test` only.

## Questions for Arnaud

None new from this stage. The ones in the stage 3 report (O7, O10, Q2 and Q4 of the cell types sheet, and the readings O3, O5, O6, O8 and O9) still stand.
