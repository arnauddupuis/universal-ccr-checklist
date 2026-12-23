# Answers of 2026-12-23, round 1: build:cells

Saved by the main session on 2026-12-23 from the result of the run wf_56b4d465-14e, whole. branch: answers-t2-cells. end_commit: 2167c61. final_check_exit: 0. stopped: False. arb_keys_added: ['homeCellsNotEntered', 'refusalLevelsOutOfOrder', 'levelsSetAsideOutOfOrder', 'cellSolidStateNotSupported'].

---

All three letters are built and committed in two commits. tools/check.sh exits 0 on the last commit with a clean tree. I did not call the advisor.

FIRST, A SENTENCE THE CODE DID NOT BEAR OUT
No sentence of the brief or of the map about the code turned out false. I checked each one I built on:
- Only sidewinder.json ships in assets/checklists.
- The format has no fact saying a model supports solid state sensors. Its cellTypes.kind is "galvanic" | "solidState" (docs/step-7/checklist-format.md:447).
- The neutral line is homeCellNotEntered, drawn by lib/widgets/cell_age/unit_positions.dart.
- R11 (c) is already in place: level_editor.dart refuses a count that is not whole (isNotWholeCalendarCount).
- In the shipped file only LV3, LV4 and LV5 (millivolts in air, CT1) share a reading.

Two text contradictions, reported and not resolved by me:
- The header of tools/content/tests/app_texts_keys_without_block.txt says "a later key of app_en.arb gets its block in the round that adds it, never a line here". D117 (d) and the brief say every new key goes in that file. I followed D117 and the brief, and the tie test passes. The header contradicts D117 (d).
- check-of-the-readings.md line 55 says "His (a) 'yes' (the application warns) covers both cases" (none entered and some entered). The brief and D117 say nothing changes for "some entered". I followed the brief.

FIRST tools/check.sh (before any edit, on 98d5492)
EXIT 0. Last lines: "16:34 +7990 ~1: All tests passed!" (unit and widget tests), then integration "03:03 +10: All tests passed!", "PASS".

tools/check.sh ON THE LAST COMMIT 2167c61
EXIT 0. Last lines: "07:06 +8229 ~1: All tests passed!", integration "02:08 +10: All tests passed!", "PASS". Every step ran, including the gates, content sheets, format, analysis, coverage and the Linux integration tests.

WORKTREE, BRANCH, COMMITS
- Worktree: /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_56b4d465-14e-2
- Branch: answers-t2-cells, cut from 98d5492.
- c49c068: R11 (b), the editor refuses levels of one reading strictly out of order. It also adds the four ARB keys.
- 2167c61: R9 and R10.
- git status --short: empty.

GIT_OPTIONAL_LOCKS=0 git diff --stat 98d5492 HEAD
 lib/data/repositories/diver_refusal.dart | 7 +
 lib/data/repositories/level_editor.dart | 110 ++++---
 lib/data/repositories/solid_state_support.dart | 23 ++
 lib/data/repositories/units_repository.dart | 5 +-
 lib/data/seeding/frozen_copies.dart | 147 ++++++++-
 lib/l10n/app_de.arb | 16 +
 lib/l10n/app_en.arb | 25 +-
 lib/l10n/app_es.arb | 16 +
 lib/l10n/app_fr.arb | 16 +
 lib/l10n/app_pl.arb | 16 +
 lib/ui/cells/cell_form_screen.dart | 18 +-
 lib/ui/cells/cell_form_view_model.dart | 2 +-
 lib/ui/cells/cell_screen.dart | 8 +-
 lib/ui/cells/change_cell_screen.dart | 11 +-
 lib/ui/cells/change_cell_view_model.dart | 2 +-
 lib/ui/common/refusal_texts.dart | 1 +
 lib/ui/home/home_screen.dart | 12 +-
 lib/ui/levels/levels_screen.dart | 13 +-
 lib/ui/units/unit_screen.dart | 49 ++-
 lib/widgets/cell_age/unit_cell_notices.dart | 85 +++++
 lib/widgets/cell_age/unit_positions.dart | 139 +++++++--
 test/data/repositories/level_order_test.dart | 339 ++++++++++++++++++++
 test/data/repositories/units_repository_test.dart | 112 ++++---
 test/startup/home_cells_test.dart | 49 ++-
 test/support/units_fixtures.dart | 24 ++
 test/ui/cells/cell_age_words_on_data_test.dart | 9 +
 test/ui/cells/cell_form_test.dart | 13 +-
 test/ui/cells/solid_state_warning_test.dart | 342 +++++++++++++++++++++
 test/ui/levels/levels_out_of_order_test.dart | 186 +++++++++++
 test/ui/levels/levels_shipped_test.dart | 18 +-
 test/ui/screen_cases/all_cases.dart | 2 +
 test/ui/screen_cases/cells_answers_cases.dart | 176 +++++++++++
 test/ui/units/cells_not_entered_test.dart | 238 ++++++++++++++
 test/ui/units/unit_screen_test.dart | 5 +-
 test/ui/units/units_on_data_test.dart | 8 +-
 test/widgets/cell_age/unit_positions_test.dart | 7 +-
 .../content/tests/app_texts_keys_without_block.txt | 4 +
 37 files changed, 2063 insertions(+), 190 deletions(-)
The 112 lines in units_repository_test.dart are mostly dart format re-indenting one test after its name changed. `git diff -w` shows only the name changes.

Files outside the list I was given, and why:
- lib/data/seeding/frozen_copies.dart: appliedLevels is "the one place that says which edit applies", so the rule that sets aside an out-of-order edit must live there for a run to freeze the shipped level, as D41 (d) asks.
- lib/data/repositories/diver_refusal.dart and lib/ui/common/refusal_texts.dart: one new refusal value and its sentence (D45 (e)). The switch in refusal_texts.dart has no default, so the value does not compile without its sentence.
- lib/data/repositories/units_repository.dart: one doc comment only.
- test/ui/screen_cases/all_cases.dart: one import and one spread for the new cases file.
No schema change and nothing in lib/rules.

LETTER (c), R11 (b): DONE (c49c068)
What "the levels of one reading" are:
- The decided bounds of one place (a cell type, or every type) and one quantity, compared two by two when they have the same side and the same unit.
- docs/content/cell-types.md: LV3 "info when below 10 mV", LV4 "warning when below 9.5 mV", LV5 "critical when below 9 mV" share one reading (side low in assets/checklists/cell-types.json). LV6 is alone in millivolts in oxygen.
- Ages are side high ("warning when at or above 12 months": LV1, LV2, LV7), each alone in its reading today.
- The percentage of the linearity is the limit of part WP4 ("critical when below 75 %"). The editor does not edit it, so it is in no reading.

The rule, `editsOutOfOrder` in frozen_copies.dart:
- Side low: a higher level must not stand at a higher number than a lower one. Side high: not at a lower number.
- The rank is info < warning < critical (REQUIREMENTS.md line 89).
- Equal numbers are never refused (FU4 (3)); a test says so by name.

What the editor and the screen do:
- editNumber refuses with DiverRefusal.levelsOutOfOrder.
- An edit already stored out of order is set aside: EditableLevel.outOfOrder, a new field with default false. appliedLevels then freezes the shipped level, and the row says levelsSetAsideOutOfOrder.
- An edit set aside because the sheet changed still says levelsSetAside.

Tests:
- test/data/repositories/level_order_test.dart, 12 tests on a database.
- test/ui/levels/levels_out_of_order_test.dart: the dialog refusal, the set-aside row, and the D41 row, at 100% and 200% on 360x640.
- Screen case "levels, an edit set aside out of order (R11 (b))".

Faults planted in one copy of the project, then deleted:
- Fault 4, refusal disabled (an out-of-order edit accepted): 5 tests failed in level_order_test. These were "the example of the question", "side below", "side at or above", "judged on the numbers that apply" and "an edit that the reading would set aside at once ... is refused".
- Fault 5, equal numbers refused (>= and <=): "FU4 (3) is open: two levels of one reading with the SAME number are not refused" failed.
- Extra fault, appliedLevels ignoring the order: "set aside, said out of order, frozen as shipped" and "two edits out of order with each other are both set aside" failed.

LETTER (a), R9: DONE (2167c61)
How it works:
- `modelOfficiallySupportsSolidStateSensors(UnitSummary)` in lib/data/repositories/solid_state_support.dart returns false for every model. Its comment says the fact comes into the model file when the Symbios sheet is drafted (REQUIREMENTS.md line 138).
- `solidStateSensorWarns(kind, unit)` in lib/widgets/cell_age/unit_cell_notices.dart is true only for Known(CellKind.solidState), that is Kind "solid state" on CT2 of the cell types file, never a name.
- SolidStateWarning is a NoticeBox in the warning level style, with its icon. It blocks nothing and records nothing.

Places that show it:
- The form of a cell, new or corrected, including the archived dates-only form (key cellFormSolidState).
- The change of a cell (changeSolidState).
- The screen of an installed cell (cellSolidState).
- The row of the cell on the unit screen (solidState:<id>).
- The cell's line on the home card, also read in the card's one screen-reader label.

Tests:
- test/ui/cells/solid_state_warning_test.dart, 17 tests, every place at 100% and 200% on 360x640. They cite CELL-06 with REQUIREMENTS.md line 138 and answer R9.
- Five screen cases in cells_answers_cases.dart.

Faults planted:
- Fault 1, the function returning true (a model that supports them): 21 failures. These were 15 in solid_state_warning_test, the 5 languages of CHK-19 in cell_age_words_on_data_test, and the Q2/Q4 test in home_cells_test.
- Fault 2, warning on any known kind, so also on a galvanic cell: 24 failures. Among them "a galvanic cell with nothing to say on the home screen still draws nothing" (100% and 200%), the R9 pure-rule test, unit_screen_test, home_screen_test screen-reader tests, and home_cells_test CHK-19/43/44.

LETTER (b), R10: DONE (2167c61)
How it works:
- `noCellEntered(positions)` is true when there are positions and no installed cell at any.
- On a unit that is not archived, UnitPositions draws one CellsNotEnteredWarning in place of the neutral lines: a critical NoticeBox with its icon, key cellsNotEntered.
- This shows on the home card, also in its screen-reader label, and on the unit screen.
- On the unit screen each "Enter the cell" button then shows "Enter cell N" visibly (unitEnterCellAt).
- A unit with SOME positions entered is unchanged (FU3). The code says so and the test "FU3 is open: a unit with SOME of its positions entered gets no critical warning in this round ..." asserts it.

Tests:
- test/ui/units/cells_not_entered_test.dart, 9 tests at 100% and 200%.
- Two screen cases.

Fault planted:
- Fault 3, warning when ANY position is empty, so a unit with one cell entered: 14 failures. These were the R10 pure-rule test, the FU3 tests at 100% and 200%, the unit_screen_test FU3 test, and 10 home_screen_test screen-reader tests.

EXISTING TESTS CORRECTED IN THEIR WRONG LINES
- levels_shipped_test.dart: its invented 8.75 mV put the shipped warning below the shipped critical level, which is now refused. It is now half way between the two, read from the file.
- home_cells_test.dart:
  - The test named "not decided (R10)" now asserts the one critical box.
  - The archived/removed test now expects the critical box instead of "Cell 1: not entered" once its only cell is removed.
  - The Q2/Q4 test's expected box list was empty; it now holds exactly the R9 box.
- units_on_data_test.dart: a new unit's positions are now its "Enter cell N" buttons.
- cell_age_words_on_data_test.dart: the solid state row on the unit also has the R9 box.
- unit_positions_test.dart: the new required `unit` argument.
- Test names only, which claimed R9/R10 "not decided": cell_form_test.dart, units_repository_test.dart, unit_screen_test.dart.
No assertion was weakened.

ARB KEYS ADDED
All are drafts in the five files, with the translation note in de, es and pl, and listed in app_texts_keys_without_block.txt.
- homeCellsNotEntered: "None of the cells of this unit is entered." Shown after "Critical warning:". Source: question R10 (a), questions-for-arnaud.md line 328, and his answer at line 330.
- cellSolidStateNotSupported: "A solid state sensor on this model: the only CCR model on our list that officially supports solid state sensors is the Halcyon Symbios." Shown after "Warning:". Source: REQUIREMENTS.md line 138, and answer R9 at line 326.
- refusalLevelsOutOfOrder: "With this number, the levels of this reading would be out of order." Source: answer R11 (b), line 334, to the question at line 332.
- levelsSetAsideOutOfOrder: "Your number, {value}, is set aside: with it, the levels of this reading are out of order. The shipped value applies." Source: R11 (b) and the wording pattern of levelsSetAside (D41 (d)).
I also corrected the English descriptions of homeCellNotEntered and unitEnterCellAt; their texts are unchanged.

NOT SOURCED
- The order for side high (ages): no file says it. It is the mirror of the side-low example in the question, and today no age reading has two levels, so it changes nothing that ships.
- Comparing only bounds of the same side and the same unit is my engineering choice. The shipped file has no such pair.

FOR THE DEVICE TESTER
1. Create a unit and enter no cell. The home card shows one red "Critical warning: None of the cells of this unit is entered." and no "Cell N: not entered" lines. The unit screen shows the same box and buttons "Enter cell 1/2/3".
2. Enter one cell. The red box goes and the neutral lines of the empty positions come back.
3. Enter a solid state sensor on the Sidewinder. The form shows the orange warning as soon as the type is chosen, and saving works. The box then shows under its row on the unit, on its cell screen and on the home card. Check the change-cell screen too.
4. Settings, levels: set the galvanic in-air warning below the critical number. The dialog refuses with the new sentence. Set it equal to the critical number: it is accepted.
5. On the phone that has edits from the trip build: an edit already out of order shows the "set aside ... out of order" sentence.
6. All of the above at the largest text size.

DECISIONS TAKEN
- R10:
  - Not shown on an archived unit, where no cell can be entered (D44 (w)).
  - On the unit screen the box sits under the "Cells" heading and the buttons show their position.
  - A unit whose cells were all removed counts as none entered.
- R9:
  - Shown on the forms, the cell screen (installed cells only), the unit rows and the home card.
  - On the home card a solid state cell with no age warning now shows its line plus the box.
- R11:
  - When readings are out of order, every edit in the bad pair is set aside, repeated until the reading is in order.
  - An edit set aside for order applies again once the reading is in order, as D41 (d) does for the sheet.
  - An edit is refused when, once stored, it would itself be set aside. This includes when it would bring back an older set-aside edit it conflicts with.
  - "Back to shipped" is never refused. If it puts another edit out of order, that edit is set aside and the row says so.
- No screen case for a refusal shown in a dialog: the contrast guideline reads the dimmed screen under the dialog and fails. The dialog is covered by levels_out_of_order_test at 200% on 360x640.

WHAT I DID NOT DO
- R2, R14, R4, R8, R12, F14, FU3/FU4 cases, R11 (a), the draft notice on the levels editor, and anything in lib/rules.
- Nothing recorded in a run.
- No sheets, REQUIREMENTS.md, decisions, HANDOFF or questions file.
- No TX blocks in app-texts.md; the keys are listed in the no-block file.
- docs/step-7/seeding.md ("Which read judges a value") and rules.md do not yet mention editsOutOfOrder. The main session may want a line in each.

QUESTIONS FOR ARNAUD
None.
