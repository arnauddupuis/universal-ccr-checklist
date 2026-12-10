# Review of round K13, commit fa69b8d

The round can be merged. Each of the letters (a) to (g) is built as asked, and every fault named in the brief fails a test. One part differs from the brief: the run screen does not say "end of life", and the reason is given below. Two points should be corrected later. Neither makes a diver see or record something wrong.

## 1. What I reviewed
- **Commit:** `fa69b8d` (branch `worktree-wf_ffb5687d-b50-1`). The round is `git diff a800901 fa69b8d`: 27 files, +1285 / −134.
- **Checkout:** `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_ffb5687d-b50-2`, detached at that commit (`git rev-parse HEAD` = `fa69b8d9e82848a6950ac341f9512312783d931e`).
- **Faults and probes:** planted in one scratch copy, `/tmp/claude-1000/s/999080772659/scratchpad/rv-trip-k13/copy`. That copy is now deleted; only the logs remain in the scratch folder.

**The four quotes, checked with `grep -F`:** all four are word for word in REQUIREMENTS.md.
- line 145: "The date of installation drives the end of life"
- line 179: "We need to display a warning when the galvanic cells are nearing their end of life."
- line 147: "purely argumentative"
- line 151: "a 5 year limit"

## 2. Checks
- **`git status --short` before `tools/check.sh`:** empty.
- **`tools/check.sh`:** exit 0. The unit tests ended with `06:36 +7783 ~1: All tests passed!`, the integration tests on Linux with `02:51 +10: All tests passed!`, then `PASS`, `EXIT 0`.
- **The line "This database has already been closed":** printed 0 times in the whole log.
- **`git status --short` after:** empty. `tools/check.sh` changed no committed file.
- **`python3 -I tools/gate.py M4`:** `M4: 32 requirements, 0 not proven`.
- **Not run:** anything that needs a device (see "For the device tester").

## 3. My lens, point by point

### (1) Each letter, (a) to (g)

**(a) The words of a cell that nears an age limit: done.**
- `CellAgeWarnings` gained an optional `kind`. The test `_endOfLife` is true only for a galvanic kind and a limit counted from the installation (`lib/widgets/cell_age/cell_age_warnings.dart` about line 210).
- The home screen, the unit screen and the cell screen each hand it `cell.kind` (`unit_positions.dart`, `unit_screen.dart`, `cell_screen.dart`).
- Faults I planted in the copy:
  - **The kind ignored** (a solid state sensor says "end of life"): 10 tests fail, in `cell_age_warnings_test`, in `cell_age_words_on_data_test` for the five languages, and in `home_cells_test` CHK-45. It printed `Expected: '…Nearing an age limit: on 2031-04-09 it reaches 7 months from its installation.' Actual: '…Nearing its end of life: …'`.
  - **The origin of the limit ignored** (the manufacture limit says "end of life"): 11 tests fail.
  - **The neutral words for a galvanic cell from its installation:** 16 tests fail, among them the four themes of `home_cells_test`. It printed `Expected: 'Info: Nearing its end of life: … from its installation.' Actual: 'Info: Nearing an age limit: …'`.

**(b) The draft notice on two screens (PLAT-21): done.**
- Fault 7a, the notice removed from `change_cell_screen.dart`: the test fails with `Found 0 widgets with key 'changeDraftNotice' … draft true`.
- My own fault, the notice shown on a sealed unit in `cell_form_screen.dart`: both form tests (new cell, cell corrected) fail with `Expected: no matching candidates … cellFormDraftNotice`.

**(c) CELL-06: done.**
- Both tests now name CELL-06 and quote line 138.
- Each says it does not prove the rest of that sentence, which waits for question R9.
- The bodies of the two tests are unchanged; only the titles and the formatting moved.

**(d) A level edited after a run is closed: done, with one reservation.**
- The new test in `test/history/history_real_test.dart` edits every editable level (ten times its number) after the closing. It then reads the record again and checks it is unchanged: `afterLevels == after`, same warnings, same placed values.
- I did not plant its fault myself. `record()` reads only the frozen copies of the run (`database_runs_repository.dart` around lines 637–690), so no small change can make it judge with today's levels.
- The implementer's quoted failure is therefore not checked by me. The test works as a guard against a future change.

**(e) PLAT-30: done.**
- My fault, a bar value given no unit under Imperial in `_unitOf`: both the new repository test and the existing PLAT-31 test fail (`Expected: RunUnitOfFile[FormatUnit.bar] Actual: RunNoUnit[]`).
- My fault, the unit "psi" shown beside a bar field (`run_texts.dart` `unitText`): the widget test fails (`Found 0 widgets with text "bar"`).
- A first fault I put in `part_texts.dart` passed. That function draws only the units of a worksheet, and no pressure is in a worksheet, so this is not a defect of the test.

**(f) The length of the wait of a timer button: done.**
- A wait of half a second: R35, R37 and R46 fail (`timer_no_press_test`, the D97 (b) tests).
- My own fault, a wait of 1.2 s: 15 tests fail, among them the new step "at exactly the second".

**(g) Small things: done.**
- **The comment:** it is now true. `integration_test/cell_notification_test.dart` exists, and the `timer/` prefix is in `timer_alerts_wiring.dart`.
- **The About test:** I set the lower margin of the draft notice to 4. The test fails with `Expected: <16> Actual: <12.0> … under the visible box of the draft notice`. Only the new assertion catches it.
- **The "already closed" lines:** 0 in my whole run. The cause given (the run screen's last read in a transaction, `_forgetPlaceIfClosed`) is a fault of the tests' teardowns, not of `lib/`. The teardowns now wait for a read of their own before they close the database.

### (2) Every place a diver reads that a cell nears a limit

I probed on a real database seeded with the shipped files, in five languages, at 100% and 200%. The probe was a modified copy of the new test: the galvanic cell near its installation limit is also near its manufacture limit, so it shows both lines at once.

**Home screen, unit screen and cell screen (en):**
- galvanic, installation: "Info: Nearing its end of life: on 2026-12-21 it reaches 12 months from its installation."
- galvanic, manufacture: "Info: Nearing an age limit: on 2026-12-21 it reaches 18 months from its manufacture."
- solid state sensor: "Info: Nearing an age limit: on 2026-12-21 it reaches 5 years from its installation.", then "Not decided yet (question cell-types.Q2)." on the cell screen.
- a cell near both limits: the installation line first, then the manufacture line. The order and the level word are unchanged.
- fr, de, es and pl follow the same rule. For example, fr says "Approche de sa fin de vie : …" for the galvanic installation limit and "Approche d'une limite d'âge : …" for the others.

**At 200%:** the same texts, and no overflow exception was raised.

**A checklist in progress (row R10):** every cell says "Nearing an age limit…", including the galvanic cell from its installation. This is the one departure from the brief, see "Should be corrected" 1.

**The record of a closed run:** the recorded warning is worded by `warningSentence`. It is now "Nearing an age limit." where it was "Nearing its end of life.".

**Unchanged:** "(edited)", the day of the limit, the colours, and the two lines of a reached limit. What a screen reader hears comes from the same widget (`lines()`, `unit_positions.dart:48`). The notification texts are not in the diff. The only keys that changed in the five language files are the "nearing" keys.

### (3) No domain value in the code
- The choice reads `CellKind` and `Quantity`, two values of the file format. It names no cell type and no limit number.
- Gate 2 (no number in the rules folder) and the analysis pass in `tools/check.sh`.
- **A third kind of cell:** the format has no third kind. A kind its sheet leaves open (`Undecided`) and a kind not given both take the neutral words; there is a test of each.
- **A galvanic type with another limit:** the choice does not read the number. The unit tests use invented limits of 7 months and pass.

### (4) A record of a run closed before this round
- **Frozen:** the warning recorded at the closing (its level, its cause `cellAgeNearing`, the limit applied).
- **Drawn with today's texts:** its sentence. So an old record now reads "Nearing an age limit." in place of "Nearing its end of life.".
- That is right: a record keeps no text, and the sentence follows the phone's language. The new words are also true for every limit, while the old words were not true for a manufacture limit or a solid state sensor.

### (5) Nothing else changed
- Every hunk belongs to a letter.
- No seam changed: `run_view.dart`, `runs_repository.dart` and the rules are not in the diff, and nothing under `input_data/`, `assets/` or `docs/content/` changed.
- **Existing tests that changed, and why:**
  - `home_cells_test` CHK-45 now carries the expected text of each case: letter (a).
  - In `cell_age_warnings_test`, the old expectations were moved to the new keys and given the kind: letter (a).
  - `timer_no_press_test`: `advance(_wait)` became two presses: letter (f).
  - Two teardowns: letter (g).
  - The fixture helpers gained an optional `draft` parameter.
- No existing test was weakened.

### (6) My six faults of my own
1. The kind ignored: fails (10 tests).
2. The origin of the limit ignored: fails (11 tests).
3. The unit screen not given the kind: fails in five languages. It fails because no widget is found, not because of the words; see "Should be corrected" 3.
4. The cell screen not given the kind: fails in five languages (`en, cell, galvanic, installation: [Info: Nearing an age limit: …]`).
5. The home screen not given the kind: fails in `home_cells_test` (four themes and CHK-45), `unit_positions_test` and the new test.
6. **`warningSentence` put back to "Nearing its end of life.": NO TEST FAILS** (`flutter test test/ui test/history test/widgets`: `+4218: All tests passed!`). See "Should be corrected" 2.

## The pictures
They were made by a widget test at 412 x 915, with the debug ribbon in the top right corner; they were not taken on a device.
- **`docs/step-7/trip-device-run/k13-home-100.png`:** the card "Sidewinder of the trip", then the orange draft notice. Below it, three blue Info boxes:
  - cell 1, galvanic: "Nearing its end of life: on 2026-12-21 it reaches 12 months from its installation."
  - cell 2, galvanic: "Nearing an age limit: … 18 months from its manufacture."
  - cell 3, solid state sensor: "Nearing an age limit: … 5 years from its installation."
  
  All are readable and nothing is cut. The "Start Predive Checklist" and "Add a unit" buttons are below.
- **`k13-home-200.png`:** at 200%, the card, the draft notice wrapped over three lines, and cell 1's box wrapped over six lines. Nothing is cut; the rest of the card is below the fold.
- **`k13-home-200-scrolled.png`:** cells 1 and 2 whole, and the start of cell 3's box. Nothing is squeezed.

## Must be corrected before the merge
None.

## Should be corrected (later)
1. **The run screen and a run's warnings never say "end of life", even for a galvanic cell from its installation.**
   - D100 (c) and the brief keep "end of life" for that case "in a checklist" too. The implementer says why first in his report: `RunEntryCellAge` (`lib/data/repositories/run_view.dart:928`) carries no kind, and a `JudgedWarning` carries none either.
   - The neutral words are true, so nothing is wrong for the diver.
   - Recommendation, for the main session to decide: add the kind to `RunEntryCellAge`, taken from the run's frozen cell types file (not from today's), and pass it to `CellAgeWarnings` in `run_rows.dart:1222`. Otherwise, record in a decision that a checklist always uses the neutral words.
2. **No test holds the words of a run's warning `cellAgeNearing`** (`lib/ui/run/run_texts.dart:162`, the change this round made to what a checklist and a record show). My fault 6 passed every test. `test/history/record_test.dart` computes its expected text with `warningSentence` itself. Recommendation: one test that `warningSentence` for `WarningCause.cellAgeNearing` equals `cellAgeNearingLimitNoLimit` in each of the five languages, and does not contain the "end of life" words.
3. **The unit screen part of `test/ui/cells/cell_age_words_on_data_test.dart` finds its boxes through the `kind` of the widget itself** (`w is CellAgeWarnings && w.kind?.valueOrNull == cell.kind`). A missing kind fails because no widget is found, not because the words are wrong. Recommendation: find the boxes by the key of the cell's position on the unit screen.
4. **(d) is a guard, not a fault that was proven.** The record reads only frozen copies, so the test cannot fail today. Keep it, and record that its fault was not planted independently.

## For the device tester
On the Pixel 8a, with this package and the shipped levels (not edited), today 2026-12-10. Put three cells on one unit, each reaching its limit on 2026-12-24:

| Cell | Dates to type | Expected line |
|---|---|---|
| Galvanic, limit from installation | installation 2025-12-24, manufacture 2025-12 | "Info: Nearing its end of life: on 2026-12-24 it reaches 12 months from its installation." |
| Galvanic, limit from manufacture | manufacture 2025-06-24 with its day, installation 2026-11-10 | "Info: Nearing an age limit: on 2026-12-24 it reaches 18 months from its manufacture." |
| Solid state sensor | installation 2021-12-24 | "Info: Nearing an age limit: on 2026-12-24 it reaches 5 years from its installation." |

1. Check each line on the home screen, the unit screen and the cell screen, at 100% and at 200% text size, in English and in French.
2. Start a checklist on that unit. Row R10 should show "Nearing an age limit…" for all three cells, including cell 1. This is expected; see "Should be corrected" 1.
3. Check the warning shown next to the first millivolt value of each cell. It should be "Nearing an age limit.".
4. Close the run and open its record: the recorded warning should read "Nearing an age limit.".
5. Check that the notification of the reminder (title "nears an age limit") is unchanged.
6. On the screen of a cell change and on the form of a cell (new and corrected), check that the draft notice is shown for the draft Sidewinder.
7. Under the Imperial setting, check that the pressures of the checklist read in bar.

## Questions for Arnaud
None. The new texts are marked as drafts that he has not validated in all five languages.

## Verdict
merge
