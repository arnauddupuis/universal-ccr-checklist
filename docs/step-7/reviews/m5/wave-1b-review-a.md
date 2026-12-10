# Review of wave 1, task A: sub-steps (FIELD-16) and the fourth cell (CELL-05c)

**Verdict: merge.** None of the problems below makes a diver see or record something wrong, lose what he typed, or be unable to use a screen in the package for the trip. Both requirements the task claims are proven by tests that fail when the feature is removed. The open points go under "Should be corrected".

## 1. What I reviewed
- **Commit:** `fe09068`, branch `worktree-wf_b311784e-061-1`, cut from main at `c6ec7f5`. It has two commits: `c6d2b63` and `fe09068`.
- **Checkout:** `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_b311784e-061-7`, detached.
  - `git rev-parse --show-toplevel` gives that path.
  - `git rev-parse HEAD` gives `fe090683f246f899beb40e46bb5e559a86bd84be`.
- **Diff:** `GIT_OPTIONAL_LOCKS=0 git diff c6ec7f5 fe09068`, 16 files, +1133 / −39.

## 2. Checks
- **`tools/check.sh`**, run once, first, in my checkout. Log: `/tmp/claude-1000/s/999080772659/scratchpad/rv-wave1-a/check.log`. It ended:
  ```
  02:48 +10: .../integration_test/timer_background_test.dart: (tearDownAll)
  02:48 +10: All tests passed!
  PASS
  exit 0
  ```
- **`git status --short`:** empty before the check, empty after it, and empty at the end of my review.
- **`python3 -I tools/gate.py M5`:**
  - **After (fe09068):**
    - `M5 FIELD-16: 2 test file(s): test/ui/run/run_screen_test.dart, test/ui/run/sub_steps_test.dart`
    - `M5 CELL-05c: 2 test file(s): test/data/repositories/runs_repository_four_cells_test.dart, test/ui/run/four_cells_test.dart`
    - `M5 CHK-32: NOT PROVEN`
    - `M5: 27 requirements, 1 not proven`
  - **Before (c6ec7f5):** I did not run `gate.py` on the old tree. Instead, `git grep -l -e FIELD-16 -e CELL-05c c6ec7f5 -- test integration_test` finds no file, so neither requirement was named by any test. This matches the implementer's "3 not proven".
- **Probe and faults:** one scratch copy of the checked tree, used for a probe test and nine faults, then deleted. The logs are kept in the scratch folder.
- **Not run:**
  - anything on a device;
  - a pixel-by-pixel comparison of the Sidewinder trees of the two commits (I proved point 2 by reading the code instead).

## 3. The lens, point by point

### (1) The defect the map found
- **The premise is true at c6ec7f5.**
  - `run_rows.dart` sent every `RowKind.subStep` to `_Plain` with the note `runSubStepNotSupported`.
  - The view builds a step view for a ticked sub-step: `database_runs_repository.dart` L1385, `_hasTick` accepts `subStep`.
  - The completion counts its tick: `completion.dart` L343 and L395.
  - So a mandatory ticked sub-step would have blocked the completion with no way to answer it.
- **The correction.** At fe09068 the step arm reads `Known(value: RowKind.step || RowKind.worksheet || RowKind.subStep) when row.step != null => _StepRow(...)` (run_rows.dart L255). A ticked sub-step therefore uses the same `_StepRow`: the same `_answer` and `rows.save`, so the same `saveStepState` write as a step.
- **Saves on the real repository.** In `sub_steps_test.dart`:
  - one touch on `runBox.nest.R3` saves the answer, and it reads back as `passed` from the database;
  - "failed" through the other answers reads back as `failed`;
  - a touch passes it again, and a second touch clears it;
  - the optional sub-sub-step is passed, then skipped.
- **Saves on the fake.** `FakeRunsRepository.saveStepState` records any key without regard to the kind (test/support/fake_runs_repository.dart L367). Nothing there treats a sub-step differently.
- **The completion.** Before the touch, `blockers == [stepNotAnswered nest.R3]`. After the touch on the screen there is no blocker, `skippedAtCompletion` contains the optional `nest.R4`, and `complete` gives `RunCompleted`. The completion is called on the repository, not through the closing screen.
- **Removing the feature.** My R7 (the box of a sub-step does nothing) makes 2 tests fail: `Expected: AnswerState.passed Actual: AnswerState.notAnswered` and `Expected: empty Actual: [ ...blocker`.

### (2) Nothing of a step changed
I proved this by reading the code, without pumping both commits.
- **Rows without a parent.** `level = 0`, so the indent is `0 + 0`, the same 0.0 as before.
  - `_number` gives `spokenNumberOf(row)`, which returns `row.number` when it is not null. For a step this is the same string as `stepNumber(row)`.
  - The visible text keeps `runNumbered(number, text)` whenever `row.number != null`.
  - `RunValue` and `RunWorksheetFallback` give the same spoken number for every row that is not a sub-step: own number or null.
  - So every step, reminder, header and worksheet row of the Sidewinder is drawn and heard as before.
- **What did change on the Sidewinder.** Its three rows with a parent are all notes: R50 under R11, R36 under R35, R51 under R42 (read from `assets/checklists/sidewinder.json`). Their start moves from 24 dp to 16 + 64 + 8 = 88 dp: `runNestingIndent` plus `runScreenTouchTarget` 64 plus `touchTargetSpacing` 8, from `lib/theme/field_sizes.dart` L28 and L30.
  - This is a presentation decision (D20) taken by the implementer and said in the report.
  - The room tests of the Sidewinder screen cases pass in `check.sh`.
  - No test holds the new place of a note: my R8, which keeps the notes without the extra start, fails no test. It goes to the device tester.

### (3) The order and the nesting
- **The invented list L1, in order:** R1 step; R2 text sub-step; R3 mandatory ticked sub-step; R4 optional sub-step of R3; R5 text sub-step under R4 (third level); R6 step.
- **The order test** checks that the six rows sit one below the other, in this order, at 412 x 915.
- **The levels.** `level = parentsOf(row).length.clamp(1, runNestingLevels)`, with `runNestingLevels = 2` and 16 dp per level. A third level is drawn at the second.
  - My R1 (one level only) fails the order test: `Expected: <48.0> Actual: <32.0>`.
  - My R4 (the start of a text sub-step without the box column) fails it too: `Expected: <104.0> Actual: <32.0>`.
- **The deepest level at 200%.** I probed it on 360 x 640 dp at 200% in de, pl and fr, with `expectTextsHaveRoom` and `expectFieldsHaveRoom` on every row, and nothing failed.
  - The second-level ticked sub-step R4 has its text at left 120 with 136 dp of width, about 4.25 ems.
  - The third-level text R5 is at left 120 with 224 dp.
  - The level-1 ticked sub-step is at left 104 with 152 dp.
- **`parentsOf`** stops at a loop and at a parent missing from the view.

### (4) CELL-05c
- **The model is invented and the tests say so.** The model "nest" allows `[3, 4]` cells. Its list L2 has one step with a per-cell `cellMillivoltsInAir` value, required. Every test file starts with "TEST FIXTURES, INVENTED".
- **The slots limited to 3** in the view (`_positionsUpTo` capped at 3; my R9) make 4 tests fail: `Expected: [1, 2, 3, 4] Actual: [1, 2, 3]`.
- **The completion's positions limited to 3** (`completion.dart` `_positions`; my R5) make 2 tests fail: the repository test and the screen test that expect a `valueMissing` blocker at position 4.
- **"The fourth field saves for position 4 and nothing else"** is only half proven. The screen test types 10.45 in field 4 and reads `RunEntryNumber(10.45)` at slot 4. But no test reads slots 1 to 3 back after that typing, so a fault that also wrote position 3 would pass. This goes under "Should be corrected".

### Each requirement, quoted from REQUIREMENTS.md
- **FIELD-16, line 96:** "**Sub-steps:** some checklists print sub-steps under a step (the FX CCR does). They are shown under their step."
  - "shown under their step" is proven by the order and set-in test of `sub_steps_test.dart` (my R1, R3 and R4 fail it), and by the changed FIELD-16 test of `run_screen_test.dart` (no note).
  - That a ticked sub-step can be answered, and that this answer is what the completion checks, is the defect correction. It is proven by the touch test and the completion test (R7 fails them).
  - What a screen reader hears is proven by the touch test (R2 fails it).
- **CELL-05c, line 137:** "The user chooses 3 or 4 cells when creating the unit, and with 4 the checklist shows a fourth millivolt blank."
  - "a fourth millivolt blank" is proven by `four_cells_test.dart`: four fields "Cell n, Value", no fifth, and none with 3 cells.
  - The positions in the view and in the completion are proven by `runs_repository_four_cells_test.dart`.
  - R5 and R9 fail them.
  - "The user chooses 3 or 4 when creating the unit" is not proven in the UI by this task: the tests call `addUnit(cellCount:)`. Unit creation is M4, and the map scopes CELL-05c to the run.

### Every hunk, the seams, the changed tests
- **Every hunk is in the files the brief allows:** `run_rows.dart`, the five `.arb` files (one key removed), the three new test files, `sub_step_cases.dart` with its one line in `all_cases.dart`, `run_screen_test.dart`, and the four pictures.
- **Seams.** No change to `run_view.dart`, to the repositories, to the fake or to `run_screen.dart`. `RunRowsContext` gains two public methods, which is an addition only.
- **The changed existing test** is in `run_screen_test.dart` L341–370.
  - Its assertion `find.text(_en.runSubStepNotSupported), findsOneWidget` asserted the note that FIELD-16 removes, and the key is gone.
  - It is replaced by "no `RunMessage` in the row".
  - `_box('fixture.R91') findsNothing` is kept.
  - This is not weakened: the new fact is the one the requirement asks for.

### Texts
- **No new sentence.** One key is removed, `runSubStepNotSupported`, from all five languages.
- **No reference is left in `lib` or `test`.** It is still named in old review documents and in the brief, which is history and fine.

### What a screen reader hears
Semantics tree printed at 412 x 915:
- `"Step 1, Invented step with sub-steps, Not answered: touch…"`
- `"Invented sub-step shown as text"`, with no tap action (also asserted by a test).
- `"Step 1, Invented sub-step with a mandatory tick, Not answered…"`
- `"Step 1, Value, bar, Optional"`
- `"Step 1, Invented optional sub-step of a sub-step, Not answered…"`
- `"Invented sub-step three levels down"`
- `"Step 2, Invented last step…"`
- The three "more" controls all have the tooltip `"Other answers for step 1"`.

### The pictures (I looked at each)
- **`wave1-a-sub-steps-100.png`** (English):
  - step 1 checked, "Passed";
  - the text sub-step set in at about 104;
  - the mandatory sub-step with an empty box at about 52, "Not answered", a "Value … bar" field and "Optional" under it;
  - the optional sub-sub-step checked at about 68, "Passed (optional step)";
  - "Invented sub-step three levels down" at the same x as its parent's text;
  - step 2 at the left; "2 / 4" at the top right.
  - It is readable. The third level is indistinguishable from the second, as designed.
- **`wave1-a-sub-steps-200.png`** (German states, English invented texts, 200%):
  - the title wraps over three lines;
  - step 1 "Bestanden";
  - the text sub-step;
  - the mandatory sub-step with its box and "more", words whole, "Nicht beantwortet" cut at the bottom of the picture.
  - The second level is not in the picture. My probe covered it, see point (3).
- **`wave1-a-four-cells-100.png`:**
  - cells 2 and 3 typed (10.4, 10.5), each with a red "Critical warning: Below 33.1 mV." and an orange missing-manufacture-date warning;
  - "Cell 4, Value … mV" empty with "Required";
  - "0 / 1".
  - The limits come from the invented file F, as the implementer says.
- **`wave1-a-four-cells-200.png`** (German):
  - a warning box whose words break inside the word ("Herstellungsdat / um", "Herstellung / sdatum"): not from this task;
  - "Zelle 4, Wert" with "mV", whole;
  - "Erforderlich".

### My own faults (all on fe09068, in the scratch copy)
Tests run each time: `sub_steps_test.dart`, `four_cells_test.dart`, `runs_repository_four_cells_test.dart`, `run_screen_test.dart`.

| Fault | What I changed | Tests that failed |
|---|---|---|
| R1 | One nesting level only | 1 (order test: `Expected <48.0> Actual <32.0>`) |
| R2 | `spokenNumberOf` ignores the parent | 1 (`'Step -, Invented sub-step…'`) |
| R3 | Sub-step text drawn with a number | 4 |
| R4 | No box-column start for rows with no box | 1 (`Expected <104.0> Actual <32.0>`) |
| R5 | Completion positions capped at 3 | 2 |
| R6 | A sub-step's value field heard without "Step 1" (`RunValue` uses `row.number`) | **none** |
| R7 | The box of a sub-step does nothing | 2 |
| R8 | The Sidewinder child notes no longer skip the box column | **none** (presentation only) |
| R9 | View slots capped at 3 | 4 |

### One claim of the implementer that is wrong (and harmless)
The report says the closing screens would print "-" for a sub-step blocker. They do not: `closing_texts.dart` L77 is `if (row.number == null) return text;`, so a sub-step blocker is named by its text alone. That is acceptable, and no change is needed.

## Must be corrected before the merge
None.

## Should be corrected (later; before the M5 and M6 gates)
1. **A timed sub-step gets no end-of-timer alert from the phone.**
   - The rows whose number is null are skipped:
     - `lib/ui/run/parts/timed_step_part.dart` L320–321 (`if (number == null) return null;` in `_alertOf`);
     - `lib/ui/run/run_screen.dart` L334–335;
     - `lib/ui/run/run_join.dart` L99 (`row.number == null … continue`).
   - FORMAT.md L684 and check 31 allow a ticked sub-step with a `Duration` ("A sub-step with its own tick is written like a step"). The brief asked for "its timer if it has one".
   - With this commit such a timer is drawn, but REQUIREMENTS.md line 93 ("The phone also alerts when the application is in the background or the phone is locked") would fail for it.
   - It cannot be reached in the trip package: no shipped list has a sub-step and nothing can import one.
   - Fix: take the number of the alert and its words from `RunRowsContext.spokenNumberOf`. The slot is a number, so watch for a collision with the parent step's slot: use a slot keyed on the row, or the parent's number when only one timer runs. Add a test on the invented list with a timed sub-step.
   - These files belong to tasks B and M6, so this is a follow-up, not a change to make in this branch.
2. **The sheet of the other answers of a sub-step is titled "Other answers for step 1"** (`runOtherAnswersTitle(_number)`, run_rows.dart L487 and L510), and its tooltip is the same as the parent step's. A diver who fails a sub-step reads a title that names step 1. The answer is saved on the right row, so nothing is recorded wrong.
   - Fix: give the sheet the row's text under its title, or name the sub-step in the title and tooltip with the existing `runBoxPass` pattern (number of the step plus the row's text). Add a test.
3. **`"Step 1, Value"` is also what the value of a sub-step is heard as.** It cannot be told apart from a value of step 1 itself, and no test holds it (R6 passes).
   - Fix: add the sub-step's text to the spoken label of its fields, and add a semantics test.
4. **CELL-05c, "saves for position 4 and nothing else."** After typing in field 4, assert the four entries `[10.35, 10.4, 10.5, 10.45]` at positions 1 to 4, not only slot 4.
5. **The new start of the Sidewinder's three child notes (24 to 88 dp) is held by no test** (R8 passes).
   - Fix: one assertion in a Sidewinder run test that a child note's text starts at its parent step's text plus `runNestingIndent`.
6. **A ticked sub-step whose parent does not apply to the unit** (hardware not fitted, so the parent is not in the view) finds no parent in `parentsOf`. It is then drawn at level 1 and heard as "Step -, …".
   - This is an edge of content: FORMAT.md does not forbid a sub-step whose parent has other hardware.
   - Fix: keep walking through the frozen list rather than the view, or add a check of the format that a sub-step's hardware is within its parent's.
7. **The completion test calls `runs.complete` directly**, not through the closing screen. A test that touches "complete" on the screen for the invented list would cover the closing with a sub-step blocker (the line named by its text alone).

## FOR THE DEVICE TESTER
1. **On the Sidewinder** (the shipped list), at 100% and 200%, photograph the three child notes and check that each starts one level in from its step's text, not under the box, and that no step row moved:
   - R50, under step R11, "Range of the KISS manual in air…";
   - R36, under R35, "(Longer is not necessary…)";
   - R51, under R42, "Good sensors should be…".
2. **Sub-steps and the fourth cell** cannot be reached in the package: no shipped list has a sub-step and no shipped model has 4 cells. The committed pictures and the screen cases stand in for them. Nothing to test on the device.
3. **Install over the existing package** (D86 (e)) and check that a run in progress of the Sidewinder opens unchanged.

## What I did not review
- the device;
- the record screen drawing a ticked sub-step in read-only (same `RunRow`, not tested by this task);
- the merge with tasks B and D. The shared files are the five `.arb` files (A only removes one key) and `all_cases.dart` (A adds one line).

## Questions for Arnaud
none

Scratch: `/tmp/claude-1000/s/999080772659/scratchpad/rv-wave1-a/` holds `check.log`, `probe.log`, `fault.py` and `fault-R1.log` to `fault-R9.log`. The project copy is deleted. In my checkout, `build/` and `.dart_tool/` from `check.sh` stay; git ignores them.
