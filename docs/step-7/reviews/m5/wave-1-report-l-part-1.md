## Task L, part 1: the completion rules

Part 1 is done and committed. `tools/check.sh` exits 0 on commit `18567cd` and the tree is clean. I left the layer to the second implementer: the snapshot, the summaries, the change area, the closing transaction with its skips and its refusal, and `RunCloser`. I did not touch `lib/data/**`, `run_closer.dart`, `test/data/**` or `docs/step-7/database.md`.

### `tools/check.sh`
- **Before any change:** the run gave `All tests passed!`, `test report: 145 suites, 1 skipped test(s), 1 allowed`, then `FAIL: python3 -I tools/coverage.py 85` and exit 1. The cause was me: I wrote `lib/rules/completion.dart` while that run was going, and the coverage step reported it as `not in the coverage report (no test loads it…)`. Nothing else failed.
- **Last run, on `18567cd`:** exit 0. Last lines:
  - `test report: 146 suites, 1 skipped test(s), 1 allowed`
  - `coverage: 12196 of 12454 lines = 97.93% (minimum 85%)`
  - the Linux integration tests: `All tests passed!`, then `PASS`
- **Other commands:**
  - `flutter test test/completion/completion_check_test.dart`: `+56: All tests passed!`
  - `flutter analyze lib/rules/completion.dart test/completion/`: `No issues found!`
  - `python3 -I tools/lint/no_numeric_literals.py lib/rules`: exit 0

### Gate lines
- **M5:** `M5 FIELD-59: 1 test file(s): test/completion/completion_check_test.dart`; `M5: 27 requirements, 26 not proven`
- **M6:** `M6: 11 requirements, 11 not proven`
- **M7:**
  - FIELD-30, FIELD-31, FIELD-36, FIELD-12 and FIELD-46: each `1 test file(s): test/completion/completion_check_test.dart`
  - CHK-14: 3 files, as before
  - `M7: 35 requirements, 29 not proven`

### Worktree and git
- Worktree `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_7a297838-bd1-1`, branch `worktree-wf_7a297838-bd1-1`.
- Started from `b1869aa`. `git rev-parse main` gives b1869aa; `merge-base --is-ancestor` exited 0.
- One commit: `18567cd` "The completion check, pure (task L, part 1; …)".
- `git status --short`: empty.

### What I built (all in `18567cd`)
1. **`lib/rules/completion.dart`, new.** Pure: it imports only `core/numbers`, `data/format`, `limits.dart` and `run_input.dart`. It has no numeric literal; positions are counted from `BigInt.one`.
   - `checkCompletion` returns every reason why a run cannot be completed, each with its place: the step, the value or column, the cell position, the cell, and the question when the sheet has not decided something.
   - It also returns the optional steps left unanswered, which the closing records as skipped.
   - One function, `rowApplies`, decides which rows apply. One rule, `valuesAskedIn`, says when values are asked: only on a passed step (D46 (a), D61 (g)). Two functions, `valuePresent` and `partValuePresent`, say when a value is present: a half-typed number is missing (D61 (b)).
   - The closing, the run screen and the final confirmation can all call these same functions.
2. **`test/completion/completion_check_test.dart`, new.**
   - A table of 45 rows (CP.1 to CP.45) on an invented model "inv". The cell types file is the invented "F" of `test/rules/support/trial.dart`.
   - A sync test checks that the rows that ran are exactly the CP lines of rules.md section 10, word for word, with their result. `test/rules/table_sync_test.dart` only matches `R\d+\.\d+` and is not my file, so I used the CP prefix and wrote my own sync.
   - Tests of the shared functions.
   - Six tests on the real shipped Sidewinder file. The ticks, the required values, the required columns and the number of cells are read from the sheet lines (`- Step:`, `- Value Vn:`, `- Filled:` and `- Holds:` of its part in cell-types.md, `- Cells by default:`), never typed in the test. The test first asserts that the file says what the sheet says. What they hold:
     - a run with every mandatory step passed, every required value and column typed, and every optional step left unanswered (R46 among them) completes, and lists exactly the optional steps;
     - each mandatory step left unanswered in turn refuses with that step only; skipped, it refuses with "mandatory step skipped";
     - each required value of a mandatory step left empty, or half typed, refuses with that value; if its step failed, nothing is asked;
     - R15 and R17, passed with their field empty or made of spaces, refuse with that value. Left unanswered without the field, they complete and are listed. Skipped or failed, they complete.
     - one missing cell at each position, in C1 at R11 and in C3 at R42, refuses with that column and position;
     - reminders and notes ask nothing.
3. **`docs/step-7/rules.md`.**
   - New section 10 "Completion": its input and output, the rules, the invented model, the table CP.1 to CP.45, the shipped tests, and decisions 10.1 to 10.8.
   - Contents entry and a change note at the top.
   - Section 8 corrected: it listed Q41 to Q46 as open. It now says what D57 decided, and that the Sidewinder file leaves only the unit of V17 open (`? (Q9)`). I checked this against the JSON: the only open markers are `sidewinder.Q9`, plus `cell-types.Q2` and `cell-types.Q3`.

### Where I left the map or the plan, and why
- **The input.** The map gives `checkCompletion(RunJudgementInput, {cellCount})`. I take a `CompletionInput(run, cellCount, texts)` instead: `RunJudgementInput` carries no text (rules.md 2.2), and the Sidewinder's required V9, V10 and V20 are text values, so presence could not be told without the text.
- **The kinds of reason.** The map lists `mandatoryUnanswered`, `mandatorySkipped`, `requiredValueMissing`, `requiredPartMissing` and `openTickUnanswered`. I use `mandatoryStepUnanswered`, `mandatoryStepSkipped`, `requiredValueMissing` (a column is told apart by its `valueKey`), `notDecided` (any open part, with its question) and `notReadable` (frozen files that the decoder refuses).
- **Failed and skipped steps.** The map has the check return them. It does not: the final confirmation can read the answers. This is in "What I did not do".

### Requirements my tests now prove (all in `test/completion/completion_check_test.dart`)
- **FIELD-30**, L84 "a checklist cannot be completed while a mandatory value is missing.": CP.9, 10, 17–23, 25, 38, 41 and three shipped tests.
- **FIELD-31**, L85 "…if and only if that step is marked optional.": CP.1–4 and CP.40, and the shipped tests "complete run" and "each mandatory step".
- **FIELD-59**, L84 "A mandatory value of an optional step is needed only when the step is ticked.": CP.13–15 and the shipped R15/R17 test.
- **FIELD-12**, L93 "The step can stay unticked when the checklist is completed": the shipped complete-run test, with R46 unanswered.
- **FIELD-36 and FIELD-46, one part only.** The test names say "part: which steps the completion lists to be recorded as skipped; the recording is the closing's". Part 2 must prove the recording itself.
- **L86 "A step that is not optional cannot be skipped." (FIELD-34, an M5 requirement) is quoted but not named.** I first wrote "FIELD-34" in a comment and the gate counted it as proven. I reworded the comment; the gate now says NOT PROVEN.

### Faults
I planted 13 faults in one copy of the project in my scratch folder; each was run on `test/completion/completion_check_test.dart` and restored. Every one failed the tests:
- **F1:** a required value asked on a skipped step. 3 failures (CP.15, valuesAskedIn, the shipped R15/R17 test).
- **F2:** values not asked on a passed step. 27 failures.
- **F3:** one cell of three enough. 14 failures (CP.18–23, 35–37, 40, 41, the shipped millivolt test).
- **F4:** a half-typed number taken as present. 4 failures (CP.10, CP.20, valuePresent, the shipped required-value test).
- **F5:** an undecided tick taken as optional. 2 failures (CP.29, CP.30).
- **F6:** a row hidden by a hardware option still asked. 1 failure (CP.26).
- **F7:** a failed mandatory step counted as unanswered. 4 failures (CP.8, 12, 24, shipped).
- **F8:** the list of skips including a mandatory step. 5 failures (CP.2, 3, 27, 40, shipped).
- **F9:** an undecided `required` taken as not required. 1 failure (CP.32).
- **F10:** a column at a tickless sub-step asked whatever its step's state. 1 failure (CP.24).
- **F11:** a header value never asked. 1 failure (CP.25).
- **F12:** a value whose own hardware does not apply still asked. 1 failure (CP.28).
- **F13:** a step with no answer taken as skipped. 10 failures.

My first F13 ("a reminder taken as a step") changed nothing observable: a reminder row has no tick, so it could not have failed anything. I replaced it with the F13 above. The copy has been deleted.

### FOR THE NEXT TASKS: the API as built (`package:universal_ccr_checklist/rules/completion.dart`)
- **`CompletionInput({required RunJudgementInput run, required int cellCount, Map<int,String> texts = const {}})`**
  - `run`: exactly what `judgementInputOf(run, frozen)` builds.
  - `cellCount`: `RunRow.unitCellCount`.
  - `texts`: `{AnswerValueRow.id: AnswerValueRow.text}` for each value that has a text. Value equality.
- **`CompletionCheck checkCompletion(CompletionInput)`** returns:
  - `blockers`: a list of `CompletionBlocker{kind, stepKey, valueKey?, position?, cellId?, question?}`, in list order (rows with headers first, then values, then fill columns, then positions);
  - `skippedAtCompletion`: the optional steps left unanswered, never a mandatory step and never one whose tick is undecided;
  - `canComplete`: true when `blockers` is empty.
  - It never throws for any decoded content. It does not read warnings: a critical warning never refuses, and an abort must not call it.
- **`enum CompletionBlockerKind`**: `mandatoryStepUnanswered`, `mandatoryStepSkipped`, `requiredValueMissing`, `notDecided` (with a `question`), `notReadable`.
- **`List<ChecklistRow> rowsOfList(ChecklistList)`** (headers first) and **`Map<String,ChecklistRow> rowsByIdOf(ChecklistList)`**.
- **`bool? rowApplies(row, rowsById, hardwareOptions)`**: false means not shown and asks nothing; null means hardware undecided, and the row is shown and asks as if it applied.
- **`bool valuesAskedIn(AnswerState)`**: true only for `passed`. A header value of field `other` is always asked.
- **`bool valuePresent(RowValue, {ExactDecimal? number, String? text})`**:
  - numeric types and hoursAndMinutes: a number;
  - text and date: a non-blank text;
  - choice: the text is the id of one of its options;
  - cellAgeFromInstallation: always present;
  - type undecided: a number or a non-blank text.
- **`bool partValuePresent(Decided<PartType>?, {number, text})`**: the same rule for worksheet columns.

For the closing (part 2): run `checkCompletion(CompletionInput(run: judgementInputOf(run, frozen), cellCount: run.run.unitCellCount, texts: {for v in run.values if v.text != null: v.id: v.text!}))` inside the transaction. Refuse when `!canComplete`; write `skippedAtCompletion` as `skipped`.

### Decisions taken
- **10.1:** the input is the rules' input plus `cellCount` and `texts`.
- **10.2:** a row whose hardware is undecided asks as if it applied (rules.md O6; map O3).
- **10.3:** a row that does not apply is not listed as skipped.
- **10.4:** an open part refuses a completion only where one of its answers would (D61 (g) read with map O3). An undecided tick on a passed or failed step asks nothing.
- **10.5:** a header value of field `other` with `required` true is always asked; so is a column at a row that no row with a tick holds.
- **10.6:** what counts as present for a choice, a date and hours-and-minutes is my proposal to M5, which stores them.
- **10.7:** frozen files that the decoder refuses give `notReadable` for a missing value.
- **10.8:** positions are counted from `BigInt.one`, not a literal.
- **Also decided:**
  - A tickless sub-step's columns follow the step that holds its tick, up its parents (FORMAT.md, "Sub-steps").
  - A row of undecided kind has no tick, so it asks nothing.
  - An open worksheet definition makes every column of that worksheet open (CP.36).
  - A text made only of spaces is missing.

### Changes needed in files that are not mine
- **`lib/rules/judge_run.dart`:** its private `_rowApplies` duplicates `rowApplies`. Its owner could call `rowApplies`, so that one function really decides for the judgement too. The behaviour is the same today.
- **`docs/step-7/database.md`:** part 1 changes nothing in the layer, so I have no text to give. Part 2 writes the closing text.

### What I did not do
- The layer half of task L (part 2's): `runSnapshot`, `DataArea.runContent`, `runSummariesOf`, `completeRun(..., skipped)`, `CompletionRefusedException`, `RunCloser`, and the tests in `test/data/**`.
- No list of failed and skipped answers in the check's output (the map's W1 had one).
- No change to `schema.drift`, the wall, the lint, or any existing test.

### Questions for Arnaud
none
