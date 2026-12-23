# Answers of 2026-12-23, round 1: review:cells

Saved by the main session on 2026-12-23 from the result of the run wf_56b4d465-14e, whole. verdict: merge.

---

FIRST: A TEST NAME THAT THE CODE PROVED FALSE
- The implementer reports that no sentence turned out false. One test name claims more than its test proves: test/data/repositories/level_order_test.dart:215, "levels of two readings are never compared: another quantity, or another cell type, takes any number".
- The test only edits LV5, which is another quantity. It never edits a level of another cell type.
- I planted fault F5 in my copy: the readings key dropped the cell type (lib/data/seeding/frozen_copies.dart:221, `(value, ...)` changed to `(null, ...)`). Every test of test/data/repositories, test/data/seeding and test/ui/levels still passed ("00:31 +424: All tests passed!").
- This does not block the merge: in the shipped file no two cell types share a reading with the same unit and different levels.

VERDICT: merge. No case is built wider than his words, and each warning is at the level he named. No text gives an unsourced diving fact. Timers are untouched, no closed run's record changes, no schema or format version is opened, and no earlier test is weakened.

TOOLS/CHECK.SH
- Checkout: my worktree /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_56b4d465-14e-6, detached at 2167c61 (checked with rev-parse).
- `git status --short` was empty before the check and empty after it.
- Command: `timeout 3000 tools/check.sh`, log in /home/arnaud/.claude/jobs/1e84495a/tmp/rv-answers-t2-cells/check.log.
- I ran it as a background task of the tool, because a foreground call is capped at 10 minutes. Only one check ran at a time, and I waited for its end before anything else.
- Last lines: unit and widget tests "08:27 +8229 ~1: All tests passed!"; integration "02:53 +10: All tests passed!"; "PASS"; EXIT 0.
- `python3 -I tools/gate.py M4`: "M4: 32 requirements, 0 not proven".

MUST BE CORRECTED BEFORE THE MERGE: none.

SHOULD BE CORRECTED (LATER)
1. test/data/repositories/level_order_test.dart:215: the name says "another cell type", but the test only proves another quantity (F5 survived). Correction: add a level of the fixture's other cell type, on the same quantity and unit, at a number that would be out of order with CT1's levels, and expect it accepted.
2. The screen of a cell (lib/ui/cells/cell_screen.dart:200) shows the R9 warning for installed cells only. No test holds that. Fault F7 (the warning shown on a removed solid state sensor) passed all UI tests ("04:57 +1778: All tests passed!"). Correction: a case in solid_state_warning_test.dart with a removed solid state sensor that expects no box.
3. How "the levels of one reading" are grouped (frozen_copies.dart, editsOutOfOrder and _outOfOrder):
   - Levels are grouped by (cell type, quantity). A level of "every cell type" is never compared with a level of one type for the same quantity.
   - Two bounds with different units (months and years) are never compared.
   - Neither case is in the shipped file today. Correction: put the "all" levels into each type's reading, compare months with years after converting, or state the limit in docs/step-7/rules.md and test it.
4. Stale text:
   - lib/ui/levels/levels_view_model.dart:227 still says "the screen refuses nothing else (question R11 is open)".
   - test/ui/levels/levels_shipped_test.dart:349 is still named "present behaviour, not decided (R11)", for the part (c) he answered "yes it's enough".
   - docs/step-7/seeding.md ("Which read judges a value") and docs/step-7/rules.md do not mention editsOutOfOrder; the implementer says so himself.
5. The header of tools/content/tests/app_texts_keys_without_block.txt says a later key "gets its block in the round that adds it, never a line here". D117 (d) says the opposite: every round that adds an ARB key adds it to that file. The main session should rewrite the header.
6. The Symbios: `modelOfficiallySupportsSolidStateSensors` (lib/data/repositories/solid_state_support.dart:23) returns false for every model, and only a comment ties it to the Symbios sheet. Correction: when the Symbios sheet is drafted, add the format fact and a content test that fails while a shipped model has no answer for it.

MY PROBES
- I could not write my own probe test files: the harness refused heredocs of Dart code outside the worktree, and the permission classifier then denied a workaround. I stopped there. The cases below are worked out from the code (frozen_copies.dart, `_outOfOrder` and `editsOutOfOrder`) and from the implementer's tests. They are not runs of mine.
- The shipped reading (docs/content/cell-types.md): LV3 "info when below 10 mV", LV4 "warning when below 9.5 mV", LV5 "critical when below 9 mV", all side low, unit mV.
  - LV4 to 9 (equal to the critical level): accepted.
  - LV4 to 8.9: refused.
  - LV4 to 10 (equal to the info): accepted.
  - LV4 to 10.1: refused.
  - LV3 to 9.4: refused.
  - LV5 to 9.5: accepted.
  - LV5 to 9.6: refused.
  - LV5 to 0: accepted, as before (R11 (a) is FU4).
  - LV6, LV1, LV2 and LV7 take any number: each is alone in its reading.
- Order of edits: lower LV5 first, then LV4 can go down to it. "Back to shipped" is never refused; it sets aside an edit that it puts out of order (proven by level_order_test:303).
- The rest was read in the diff, or proven by my planted faults below:
  - R10: archived unit; none, some or all cells entered; all cells removed.
  - R9: galvanic, open or no longer shipped kind; the form, the change form, the archived dates-only form, the cell screen, the unit row and the home card.

LENS (2), LETTER BY LETTER
- R9. Question: questions-for-arnaud.md line 324. His words, line 326: "a) yes. b) a warning."
  - Every type stays offered on every unit.
  - The warning box uses the warning style and icon (lib/widgets/cell_age/unit_cell_notices.dart). It is chosen by the kind CellKind.solidState (cell-types.md CT2, "Kind: solid state"), never by a name.
  - It blocks nothing; nothing is recorded; lib/rules is untouched.
  - Every model warns, through one function that answers false.
  - Places: new and corrected cell form (also archived, dates only); change of a cell; screen of an installed cell; row on the unit; home card and its screen-reader label.
  - Not during a checklist. The brief left the places to the implementer.
- R10. Question: line 328. His words, line 330: "a) yes. b) critical."
  - A unit with no cell installed at any position shows one critical box (red, with its icon) in place of the neutral lines, on the home card and on the unit screen. It blocks nothing and records nothing.
  - FU3 (some entered): as before the round. The neutral lines stay and the button still reads "Enter the cell". Code: unit_screen.dart and unit_positions.dart. Test: cells_not_entered_test.dart:181, "FU3 is open: ...".
  - An archived unit is as before (no box; D44 (w): no cell is entered on it).
  - A unit whose cells were all removed counts as none entered. I read that as inside the question: its positions have no cell, which is the case the question describes ("the screens show the positions with no cell as empty").
- R11 (b). Question: line 332. His words, line 334: "b) no he may not."
  - The editor refuses only edits that are strictly out of order.
  - FU4 (3), equal numbers: accepted, as before (level_order_test.dart:227).
  - FU4 (1) and (2), the bounds of R11 (a): as before; LV5 can still be set to 0.
  - An edit already stored out of order is kept and set aside, the shipped level applies and is what a run freezes (appliedLevels), and the row says "levelsSetAsideOutOfOrder". This is what D41 (d) does with an edit that no longer matches the sheet.
  - R11 (c): nothing changed.
  - Not sourced: the direction for ages, the mirror of the millivolt example. No shipped age reading has two levels.
- No other follow-up (FU1, FU2, FU5 to FU9) is touched.

LENS (3), TEXTS
- The four new keys are in all five ARB files, each marked "Draft, not validated by Arnaud", and each listed in app_texts_keys_without_block.txt.
- cellSolidStateNotSupported quotes REQUIREMENTS.md line 138, first sentence, word for word after "A solid state sensor on this model:". It does not use the rEvo sentence.
- homeCellsNotEntered, refusalLevelsOutOfOrder and levelsSetAsideOutOfOrder state no diving fact.
- Two descriptions were corrected, their texts unchanged: homeCellNotEntered and unitEnterCellAt.

LENS (4), THE TEST DIFF, HUNK BY HUNK
- No test was removed and no assertion was weakened.
- units_repository_test: only names changed, plus reformatting (checked with `git diff -w`).
- home_cells_test: three expectations changed to the R10 box or the R9 box; the age expectations are kept.
- units_on_data_test: still checks every position, now through its "Enter cell N" button.
- levels_shipped_test: the invented 8.75 became the midpoint of the shipped warning and critical levels, which the new rule would otherwise refuse.
- cell_age_words_on_data_test: adds the R9 line.
- unit_positions_test: the new argument.
- Every hunk belongs to a letter. The four files outside the implementer's list are explained in his report and match the code: frozen_copies.dart, diver_refusal.dart, refusal_texts.dart, and the doc comment in units_repository.dart.

LENS (5), MY FAULTS (planted in a copy under my scratch folder, each restored; copy deleted)
- F1, the R9 box removed from the change of a cell: 2 tests fail, solid_state_warning_test "the change of a cell shows the warning ..." at 100% and at 200%.
- F2, the R10 box shown on an archived unit: 2 tests fail, cells_not_entered_test "an archived unit ... gets no such warning" at 100% and at 200%.
- F3, the R10 box in the warning colours: 4 tests fail, cells_not_entered_test home and unit screen, at 100% and at 200%.
- F4, the R9 box in the info colours: 14 tests fail, every place in solid_state_warning_test at both sizes.
- F5, readings not split by cell type: no test fails (see first point).
- F6, the set-aside row always says the D41 reason: 2 tests fail, levels_out_of_order_test "R11 (b): an edit set aside because ... out of order says so on its row" at both sizes.
- F7, R9 shown on the screen of a removed cell: no test fails.
- F8, the home card's screen-reader label without the R10 text: 2 tests fail, cells_not_entered_test home card at both sizes.

NOT SOURCED
- The order for ages (side "at or above"): the implementer's mirror of the millivolt example; no file states it.
- Comparing only bounds of the same place and the same unit: an engineering choice.
- Neither changes anything that ships.

FOR THE DEVICE TESTER (before a package carries this round)
1. A new unit with no cell: the home card shows one red "Critical warning: None of the cells of this unit is entered.", with its icon and no "Cell N: not entered" lines. The unit screen shows the same box under "Cells", and buttons "Enter cell 1/2/3".
2. Enter one cell: the box goes; the empty positions get their neutral lines back and the button reads "Enter the cell".
3. A solid state sensor on the Sidewinder:
   - The orange box appears on the form as soon as the type is chosen, and saving works.
   - The box shows under the cell's row on the unit, on the cell screen and on the home card, the card's screen-reader label included.
   - Also on the change-cell form, and on the correction form of an archived unit.
   - A galvanic cell shows nothing.
4. Settings, levels:
   - Galvanic, in air: set the warning to 8.9 → the dialog refuses with the new sentence. Set it to 9, equal to the critical level → accepted.
   - Critical to 9.6 → refused.
   - Back to shipped → never refused.
5. On his phone with the edits of the trip build: an edit stored out of order shows "Your number, ..., is set aside: with it, the levels of this reading are out of order. The shipped value applies.", and a new run uses the shipped value.
6. Everything above at the largest text size, on a phone-width screen.

QUESTIONS FOR ARNAUD: none.
