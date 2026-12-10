## Task A of wave 1 (decision D86 (a)): sub-steps (FIELD-16) and the fourth cell (CELL-05c)

Both parts are built and tested, and `tools/check.sh` exits 0 on my last commit `fe09068` with a clean tree. Every premise of the map was true. No seam was changed.

### The premises of the map I checked (all true)
- **Indent.** At c6ec7f5, a row with a parent was set in by one fixed amount. `run_rows.dart` L194: `final indent = row.parentKey == null ? 0.0 : 24.0;`.
- **The note on every sub-step.** Every sub-step was drawn as text with the note (L209–213: `Known(value: RowKind.subStep) => _Plain(..., notes: [texts.runSubStepNotSupported])`). The step arm only took `RowKind.step || RowKind.worksheet`.
- **A ticked sub-step has a step view.** In `database_runs_repository.dart`, L1329 builds it (`step: _hasTick(r) ? RunStepView(...) : null`) and `_hasTick` (L1381–1388) accepts `RowKind.subStep`.
- **The completion counts its tick.** In `lib/rules/completion.dart`, `_hasTick` (L338–347) accepts `subStep`, and L395–396 calls `if (hasTick) _tick(row)`. So the defect was real: a mandatory sub-step tick would have blocked the completion with no way to answer it.
- **No shipped list has a sub-step.** `grep -c '"subStep"' assets/checklists/*.json` gives 0 for every file. The 3 `"parent"` rows of `sidewinder.json` (R50, R36, R51) are all notes.
- **One slot per position.** The view makes one slot for each position 1 to the unit's number of cells: `_positionsUpTo(row.unitCellCount)`, `database_runs_repository.dart` L760 (run in progress) and L785 (record).
- **The completion uses the same positions.** It takes the frozen `cellCount` (`completion.dart` L109–127). My tests confirm it: it asks for position 4 on a 4-cell unit and for nothing beyond 3 on a 3-cell unit.
- **The fourth cell needed no change.** Nothing was found missing for CELL-05c: tests only.

### Seams
None changed. `stepNumber` keeps its signature. `RunRowsContext` gains two public methods, `parentsOf` and `spokenNumberOf`. No schema change and no change to the file format.

### `tools/check.sh`
- **Before any change:** that run is not a clean baseline. It started on c6ec7f5, but I edited files in the worktree while it ran. It ended `FAIL: "$F" test --coverage ...` / `exit 1`, with one failing test: my own rewritten test in `run_screen_test.dart`, picked up mid-run. Log: `/tmp/claude-1000/s/999080772659/scratchpad/wave1-a/check-before-contaminated.log.gz`.
- **On c6d2b63:** `PASS`, `exit 0`.
- **On fe09068 (last commit):** `... integration_test/timer_background_test.dart: (tearDownAll)` / `02:01 +10: All tests passed!` / `PASS` / `exit 0`. It also runs the Linux integration tests.
- `git status --short` is empty.

### Commits (from c6ec7f5)
- `c6d2b63` — the sub-steps, the removed key, the tests, the screen cases.
- `fe09068` — a row with no box under another row starts at the text column of its level (seen on the pictures); the four pictures.

### (1) FIELD-16 — done
**What is built (`lib/ui/run/run_rows.dart`):**
- **Ticked sub-step.** It goes to the same `_StepRow` as a step: box, state, other answers (fail, and skip on an optional one), values, timer. Nothing new is drawn.
- **Sub-step with no tick.** It is drawn as text, and the note is gone.
- **Nesting.** Each level is set in 16 dp more than its parent, down to two levels. Deeper rows sit at the second level (the third-level row of the tests does).
- **Rows with no box** (a note or a text sub-step under a row) also skip the width of the box column. Their text then starts one level in from their parent's text, not under its box.
- **Numbers.** A sub-step has no number of its own, so its text is shown without one. Its controls use the number of the step it is under.

**The key `runSubStepNotSupported`** is removed from the five `.arb` files; nothing uses it any more.

**Tests** run on the INVENTED model "nest" (it allows 3 and 4 cells). Its list L1 has, in order: a step, a sub-step as text, a mandatory ticked sub-step with an optional value, an optional sub-step under that one, a text sub-step three levels down, and a last step. The application runs on a real database seeded with these files, the run is started on the real repository, and the screen is opened by its route with `settleOnData(until: runScreenRead)`. File: `test/ui/run/sub_steps_test.dart`.
- **Order and set-in:** all rows are in the file's order; boxes and texts are set in level by level, the third level at the second; ticked rows have a box and a "more" control; text rows have neither, and no note.
- **One touch:** the ticked sub-step is passed by one touch and the state is read back from the database; then failed through its other answers, passed again, cleared. The optional sub-step is passed, then skipped.
- **Screen reader:** the box of the sub-step is heard as "Step 1, Invented sub-step with a mandatory tick, Not answered: touch to mark it passed".
- **Completion:** while the ticked sub-step is not answered, the only blocker is `stepNotAnswered` on it. Once it is touched there is no blocker, the optional sub-step is in `skippedAtCompletion`, and `complete` gives `RunCompleted`.
- **Text sub-steps** take no touch: touching them saves nothing, and their semantics have no tap action.
- **Room:** at 100% and 200% on 412 x 915, every text and field has room (`expectTextsHaveRoom`, `expectFieldsHaveRoom`).

**Faults**, each planted in a scratch copy:

| Fault | What failed | What it printed |
|---|---|---|
| F1: every sub-step drawn as text again | 3 tests of `sub_steps_test.dart` | `The finder "Found 0 widgets with key [<'runBox.nest.R3'>]"` |
| F2: rows with a parent drawn before the others (in the copy's `run_screen.dart`) | the order test, plus FIELD-17 and CHK-06 of `run_screen_test.dart` | `Expected: a value greater than <570.0> Actual: <128.0>` |
| F3: a sub-step's tick not saved | 2 tests | `Expected: AnswerState.passed Actual: AnswerState.notAnswered` |
| F4: the note still shown | `run_screen_test.dart` FIELD-16 and the `sub_steps_test.dart` order test | `Found 1 widget with type "RunMessage"` |

### (2) CELL-05c — tests only; nothing was missing
List L2 of "nest" has one step with a required millivolt reading per cell.
- **Repository** (`test/data/repositories/runs_repository_four_cells_test.dart`):
  - 4-cell unit: 4 slots (positions 1–4), each a cell with a target. With readings 1–3 typed, the only blocker is `valueMissing` at position 4 and `complete` gives `CompletionRefused`. A reading saved at position 4 reads back there; then there is no blocker and `complete` gives `RunCompleted`.
  - 3-cell unit: 3 slots, and it completes with three readings.
- **Screen** (`test/ui/run/four_cells_test.dart`, real database, route):
  - 4-cell unit: four fields "Cell n, Value" and no fifth. A value typed in field 4 is stored at position 4, and position 4 blocks until it is typed.
  - 3-cell unit: no fourth field.
  - Room at 100% and 200% on 412 x 915.
- **Fault F5** (slots limited to 3, in a copy): 4 tests failed, printing `Expected: [1, 2, 3, 4] Actual: [1, 2, 3]`.

### Screen cases
New file `test/ui/screen_cases/sub_step_cases.dart`, with one line in `all_cases.dart`. It holds two cases built from the real repository's views: the sub-steps, and the four-cell unit. `test/ui/screens_room_test.dart` and `screens_test.dart` filtered on these cases: `00:12 +38: All tests passed!`.

### The gate (`python3 -I tools/gate.py M5`)
- **Before:** `FIELD-16: NOT PROVEN`, `CELL-05c: NOT PROVEN`, `M5: 27 requirements, 3 not proven`.
- **After:**
  - `M5 FIELD-16: 2 test file(s): test/ui/run/run_screen_test.dart, test/ui/run/sub_steps_test.dart`
  - `M5 CELL-05c: 2 test file(s): test/data/repositories/runs_repository_four_cells_test.dart, test/ui/run/four_cells_test.dart`
  - `M5: 27 requirements, 1 not proven` (CHK-32).

### The pictures, and what I saw
They were made on 412 x 915 with a bottom bar of 48, in the SDK's Roboto and Material icons, in all five languages at 100% and 200%. I looked at each with Read. German is the longest language (total length of its texts: de 26590, fr 26312, pl 25072, es 25013, en 22335).

Committed in `docs/step-7/trip-device-run/`:
- `wave1-a-sub-steps-100.png` (English):
  - Step 1 passed.
  - Under it, the text sub-step set in.
  - The mandatory sub-step one level in, with its box, "Not answered" and its "Value … bar" field.
  - The optional one two levels in, "Passed (optional step)".
  - The third-level text at the second level.
  - Step 2 at the left; progress "2 / 4".
- `wave1-a-sub-steps-200.png` (German, 200%): the same top. Words wrap whole, the box and the "more" control are whole and apart, and the text has about 170 px at the second level.
- `wave1-a-four-cells-100.png` (English): cells 2 and 3 typed with their boxes, the empty "Cell 4, Value … mV" field with "Required", then the free notes.
- `wave1-a-four-cells-200.png` (German, 200%): the "Zelle 4, Wert … mV" field whole, with "Erforderlich".

What I noticed but did not change (none of it is from this task):
- On the four-cell pictures, the INVENTED warnings come from the invented limits of cell types file "F".
- In German at 200%, long words in the warning boxes break inside the word ("Herstellungsdat / um").
- In Polish at 200%, the empty field's label wraps onto two lines inside the field.

I also pictured a shipped child note of the Sidewinder (R36, "(Longer is not necessary…)"). With the new set-in it starts at 104 dp, one level in from the step text at 88, and it reads well at 200%.

### Existing tests I corrected
- `test/ui/run/run_screen_test.dart`, the test "a sub-step, which the trip build cannot tick, says so": its line `expect(find.text(_en.runSubStepNotSupported), findsOneWidget)` asserted the note that FIELD-16 removes, and the key no longer exists.
  - It now asserts that the row has no `RunMessage`, which is the new required fact; fault F4 makes it fail.
  - Its name now says FIELD-16 and decision D86 (a).
  - Nothing else in it changed.

### Texts in the five languages
- **Removed:** `runSubStepNotSupported` from `app_en`, `app_de`, `app_es`, `app_fr` and `app_pl.arb`. It was the trip-build note of D61 (k), and FIELD-16 (line 96: "They are shown under their step.") replaces it.
- **No new key.** A sub-step needed no new sentence.

### FOR THE DEVICE TESTER
1. **Shipped list.** No shipped list has a sub-step or a 4-cell model, so the only change visible on the Sidewinder is where its three child notes start. Start the Predive Checklist and scroll to:
   - step 26 (R35): its note "(Longer is not necessary…)" now starts under the step's text, one level in, not under the box;
   - step 7 (R11): the note "Range of the KISS manual in air…";
   - the step R42: its note "Good sensors should be…".

   Photograph each at 100% and 200%.
2. **Sub-steps and the fourth cell.** These can only be seen with an imported list (none exists yet) or by the screen cases. The committed pictures above stand in for them.

### Decisions taken (presentation, D20)
- **Indent:** 16 dp per level, at most two levels, deeper rows at the second level. With 24 dp per level, the text of a step row two levels in at 200% on a 360 dp phone would have less than four ems of room.
- **Rows with no box** under another row (notes and text sub-steps) also skip the box column, so their text starts one level in from their parent's text. This moves the Sidewinder's child notes from 24 dp to 88 dp from the left of the list.
- **Visible text:** a sub-step is shown without a number, because the numbers count only steps and reminders.
- **Box, "more" control and fields of a sub-step** use the number of the step it is under, with the existing sentences: "Step 1, <text>, <state>: …", "Other answers for step 1", "Step 1, Value". Before, they would have said "Step -".
- **Pictures:** English at 100%, German (the longest) at 200%.

### What I did not do
- **No sentence saying "sub-step of".** The application has no such sentence for a row, so a screen reader hears a sub-step only through its step's number, as above. No new sentence was invented.
- **Same "more" label twice.** The "more" control of a sub-step has the same label as its step's ("Other answers for step 1").
- **Closing screens** (not my file): the final confirmation and the closing lines number a blocker with `stepNumber(row)` (`lib/ui/run_closing/closing_texts.dart` L78). For a ticked sub-step that blocks the completion they would print "-" as its number. **Change needed** there, in a file of the closing: name the step the sub-step is under, the way `RunRowsContext.spokenNumberOf` does.
- **Real-database tests.** A read in `runAsync` right after a write by the screen waited for ever: the write runs in the zone of the frames, and no frame is pumped during the read. My tests therefore wait until the box shows the answer, and read with a short real time between frames. This is test code only, said in the comment of `NestOnScreen.view`.
- **Device and scratch.** No device was started. The scratch copy of the project was deleted. The logs, the picture test and the pictures stay in `/tmp/claude-1000/s/999080772659/scratchpad/wave1-a`.

### Questions for Arnaud
none
