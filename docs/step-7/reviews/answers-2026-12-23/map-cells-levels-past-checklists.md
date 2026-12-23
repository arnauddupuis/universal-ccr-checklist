<!-- Saved by the main session on 2026-12-23 from the result of a read-only mapper of the run wf_d48481fa-6e6, whole. It is a map, not a decision: the check of its readings is check-of-the-readings.md, and decision D117 says what is built from it. -->

# Map: cells, levels, past checklists (R2, R14, after Q15, R4, R8, R9, R10, R11, R12, F14)

Read-only. No file changed, no scratch folder created, no flutter command, no advisor call. Every answer was read in `docs/step-7/questions-for-arnaud.md` at HEAD (`4c36313`) and checked against `git diff ac7e9c8 3043f2b`. Line numbers of REQUIREMENTS.md are written "L n". The rules of `docs/step-7/rules.md` have their own numbers (rule R7, rule R13): they are not the question labels.

Summary: of the ten labels, three settle as asked (R14, R9, R12), four settle in part (after Q15, R10, R11, F14), two do not settle (R2, R8), and R4 answers its example with a yes that is the opposite of what the code does today. CHK-32 and CHK-47 are still not proven (`python3 -I tools/gate.py M5`, `M7`).

---

## R2. Cells created for a past checklist

1. **The question** (`questions-for-arnaud.md` L268): "Your Sidewinder has cells installed on 2026-10-01 in the application. You type a paper checklist dated 2026-03-15. The application creates cells for that date. Which installation date do they get: the date of the checklist, no date, or a date you type?"
2. **His words** (L270): "The date in the application is a mistake (my unit was built by kiss in June 2025, my cells are in since then)"
3. **Verdict: DOES NOT SETTLE.** His words correct the date of the example; none of the three options is chosen.
   - Narrowest true reading: the installation date 2026-10-01 of his cells in the application is a mistake; his unit was built by KISS in June 2025 and his cells have been in since then.
   - Not covered: which installation date a created cell gets. Nothing may be built on "the date of the checklist" or "no date".
   - His answer to R14 may cover it (see R14): R14 asks "do you type the type and the dates", and he says the info is typed. R14's title names only "the type and the manufacture date", so "the dates" including the installation date is a reading, not his word.
4. **What stands today.**
   - REQUIREMENTS.md L170: "If no cell is recorded for that date, the value is recorded and the cells are created on demand (obviously the unit had cells at that time)." This is CHK-32, NOT PROVEN in M5 (`docs/step-7/gates.md` L47).
   - Decisions: D41 (a) (cells on demand are M5, "code and no schema version"); D41 (c) and D42 (b) (a cell without installation date counts as installed at every date before its removal: "present behaviour, not decided", tied to R2); D61 (a) (a checklist starts, and its date changes, only when each position holds exactly one cell at the date); D86 (g); D115 (b) ("R2, with which R14 goes, is not answered yet"). His answer neither agrees with nor overrules any of them.
   - Code: `lib/data/repositories/database_runs_repository.dart` L262-270 (start) and L329-338 (`saveDateTime`) return `RefusedCellsAtDate`; texts `runStartRefusedCells` (`lib/l10n/app_en.arb` L177), `worksheetNoCell` (L2156), `runCellNone` (L3030) say "this version cannot record a value".
   - Tests: `test/data/db/units_cells_settings_test.dart` L741 and L762, "present behaviour, not decided (R2)".
   - `docs/step-7/database.md` L421 and decision 65 (L517): "Milestone M5 settles it before it maps the positions of a past checklist to cells."
5. **What changes.**
   - (a) REQUIREMENTS.md: nothing from R2's own line. His fact (unit built June 2025) is not a requirement.
   - (b) Sheets: none.
   - (c) Documents: a note of the main session under R2 in `questions-for-arnaud.md` (not read as an answer; the fact kept).
   - (d) Code: none from this line alone.
   - His words also show that in his real case the "missing" cell is the installed cell with a wrong date. The remedy there is `correctCell` on the installation date, which the layer already allows (`database.md` L129), not a second cell.
6. **Size:** none by itself; it is the first half of the CHK-32 task (large, see R14). **Same files:** R14, R8, R4.

## R14. With R2: the type and the manufacture date of a cell created for a past checklist

1. **The question** (L19): "REQUIREMENTS.md says of a checklist dated in the past: "If no cell is recorded for that date, the value is recorded and the cells are created on demand (obviously the unit had cells at that time)." R2 asks which installation date such a cell gets. It also needs a cell type (the levels of its type judge the millivolts of that checklist) and it has no manufacture date: do you type the type and the dates, or does it take those of the cell installed now at that position?"
2. **His words** (L21): "Type the info with pre-filled data from the installed cells."
3. **Verdict: SETTLES** (for R14 as asked).
   - Narrowest true reading: the diver types the info of such a cell (the type and the dates the question names), in a form pre-filled with the data of the installed cells.
   - Not covered: whether the installation date is one of "the dates" (R2); the removal date of the created cell; what is pre-filled when no cell is installed today at that position.
   - A pre-filled installation date taken from the installed cell is after the date of the checklist in the case of R2, so it cannot be kept as is.
4. **What stands today.** As R2. The cell form exists (`lib/ui/cells/cell_form_screen.dart`, installation date optional, L35) and is reached only outside a run. The layer refuses adding a cell while a run is in progress (D41 (a), D40 (f)). His answer agrees with no earlier decision; none had chosen.
5. **What changes.**
   - (a) REQUIREMENTS.md L170, proposed sentence to add, for his yes (question plus his words only): "The diver types the type and the dates of such a cell, in a form pre-filled with the data of the installed cells." If the main session writes "its type, its installation date and its manufacture date" when it asks his yes, that yes also closes R2.
   - (b) Sheets: the new texts of the form and of the offer go on `docs/content/app-texts.md` as new TX blocks for him to validate (his answer to F7).
   - (c) Documents: `rules.md` (R7 rule 7; open point O5 already settled); `database.md` decisions 59, 61, 65; `reviews/m5/after-trip-map.md` L47-58 is still the right cut.
   - (d) Code:
     - `lib/data/db/local_database.dart` and `drift_local_database.dart`: one transaction that creates the cells and starts the run, or changes its date; D41 (a) opened for it.
     - `lib/data/repositories/runs_repository.dart`, `database_runs_repository.dart`, `test/support/fake_runs_repository.dart`.
     - The refusal becomes an offer (start and date change): `lib/ui/run/run_fields.dart`, `lib/ui/run/parts/worksheet_part.dart`, `lib/ui/cells/cell_form_*`.
     - The three texts above and the five `.arb` files.
   - (e) Tests: the two proofs that `gates.md` L47 asks (the layer; the run screen maps each position to the cell of that date); the tests named R2 are renamed or replaced.
   - (f) Proves CHK-32, the last requirement of the gate of M5.
6. **Size: large.** **Same files:** R2, R8 (`cellsInstalledAt`), R4 and after Q15 (`database_runs_repository.dart`), R9 (`lib/ui/cells`).

## After Q15 of the sheet of the application's texts

1. **The question** (L23): "(the two closing lines are shown for "a scanned paper list" dated "the same day as the scan"): for a picture picked from the gallery, which day is the day of the scan; which date is compared, the one written on the paper or the date field after the review; and how a past checklist typed by hand is told from a run whose date was edited."
2. **His words** (L25): "the one written on paper has priority."
3. **Verdict: PARTLY.**
   - Answered: the second thing (which date is compared): the one written on the paper.
   - Not answered: the first (the day of the scan for a gallery picture) and the third (how a past checklist typed by hand is told from a run whose date was edited).
   - Narrowest true reading: when the date of a scanned paper list is compared with the day of the scan, the date written on the paper has priority.
   - Not covered: anything about a checklist typed by hand, which is all that CHK-47 needs.
4. **What stands today.**
   - REQUIREMENTS.md L172: "They are not shown when a scanned sheet or a past checklist typed by hand is validated: it is a past sheet. The exception is a scanned paper list dated the same day as the scan."
   - L167: "The date needs to be changeable by hand (it is a pre-filled editable field) in case the diver wants to add its past checklist manually."
   - `docs/content/app-texts.md` Q11 (L242-246) and Q15 (L269-274: "a) the same day as the scan. b) a scanned paper list.").
   - Code: every run is written with `origin: db.RunOrigin.app` (`database_runs_repository.dart` L278); `RunOrigin.typed` exists (`lib/data/db/local_database.dart` L125-133) and nothing writes it; `lib/ui/run_closing/completed_screen.dart` L108-113 shows `ClosingLines` for every completed run.
   - CHK-47 NOT PROVEN (M7); CHK-48 and CHK-49 are M9. Decisions D86 (g), D115 (b): nothing decided on the third point.
5. **What changes.**
   - (a) REQUIREMENTS.md L172, proposed sentence for his yes, needed at M9 only: "The date that is compared is the one written on the paper: it has priority."
   - (b) Sheets: nothing now; TX5 and TX6 keep their `Shown` lines.
   - (c) Documents: a note under the question (second part answered; first and third open); `after-trip-map.md` L156-166 is still right.
   - (d) Code for CHK-47, once the third point is decided (see "For the main session to decide", 2): the origin, or a "past, typed" fact, on `RunHead` (`lib/data/repositories/run_view.dart`, `database_runs_repository.dart`, the fake); the condition in `completed_screen.dart`.
   - (e) Tests: `test/completion/outcomes_test.dart`, a screen test of the closing.
   - (f) Proves CHK-47, the last of M7.
6. **Size: medium.** **Same files:** R2/R14 and R4 (`database_runs_repository.dart`).

## R4. The age of a cell in a past checklist

1. **The question** (L276): "A cell was installed on 2025-06-01. You type a paper checklist dated 2026-03-15: on that day the cell was 9 months old; today it is 18 months old. Does that checklist show an age warning?"
2. **His words** (L278): "yes it does"
3. **Verdict: SETTLES the yes/no that was asked; it OVERRULES what the code does today for that example.**
   - Narrowest true reading: in the example asked, the checklist dated 2026-03-15 shows an age warning.
   - Why it overrules: with the shipped levels (`docs/content/cell-types.md` LV1, 12 months; GR4, 1 month) and rule R13 of `rules.md`, that cell's time before starts on 2026-05-01 and its limit is 2026-06-01. Judged at the date of the checklist it raises nothing; judged on the day it is typed it is past its limit (a warning, L146).
   - Two readings of his yes:
     - **Reading 1:** the age is counted on the day the checklist is typed. This is the only reading under which the example gives a warning with the levels of REQUIREMENTS.md.
     - **Reading 2:** he meant "a past checklist shows age warnings like any other", without the arithmetic. The example then shows none, and his yes contradicts the 12 months of L146.
   - Not covered, and not to be built on: whether the warning is recorded in the kept record of the past checklist or only shown while typing; which age the record shows (9 or 18 months); a cell of that checklist that has since been removed; a checklist started one evening and completed the next day.
4. **What stands today.**
   - `rules.md` rule R7: "For each cell that a value of the run is about, at the date of the run (`judgeCellAge`)". Rule R13 reads no clock; it does not change under either reading.
   - Code: `lib/rules/judge_run.dart` L1240-1244 passes `input.date`; `lib/rules/run_input.dart` L217 ("The date of the run, never the clock"); `lib/data/repositories/run_closer.dart` L224.
   - Tests: `test/cells/warning_dates_test.dart` L693 ("present behaviour, not decided (R4): a run is judged at its own date, not at the date it is typed: a run dated before the month before the limit of its cell records no age warning, though the same cell is past its limit on the day the run is typed") and L714. The first is the exact opposite of his yes.
   - Decisions: D40 (p) (built on an open question); D100 (e) (the "run in the past" part of the MET gate of M4 rests on this); D68 (c) (the age line of a record is computed at the date of the run).
   - `requirements-findings.md` L87-95 holds the question behind R4 ("judged at the date of the checklist, or at today's date?"), which was not put to him in those words.
5. **What changes.**
   - (a) REQUIREMENTS.md L170, proposed sentence, only after his one-line confirmation: "A checklist dated in the past shows the age warning that the cell has on the day the checklist is typed." Not to be written from "yes it does" alone.
   - (b) Sheets: none.
   - (c) Documents: `rules.md` R7 (rule and table header), section 1; `gates.md` L27 (M4, "for a run in the past"); `requirements-findings.md` R4; D68 (c).
   - (d) Code under reading 1: a second date in `RunInput` (the day of typing) used for the age only; `judge_run.dart`, `run_closer.dart`, the age line of the run screen and of the record (`database_runs_repository.dart`).
   - (e) Tests: the two R4 tests of `warning_dates_test.dart` rewritten; `test/rules/r07_cell_age_test.dart` for a run whose two dates differ.
   - (f) Keeps the gate of M4 true (CHK-43 to CHK-46, CELL-10, CELL-11a); M4 is in `tools/gates-done.txt`, so its proof must not be lost.
6. **Size: medium**, after the confirmation. **Same files:** F14 (`warning_dates_test.dart`, `rules.md`), R2/R14 and after Q15 (`database_runs_repository.dart`).

## R8. A checklist dated on the day a cell was changed

1. **The question** (L280): "The cell at position 1 of your unit was changed on 2026-03-15: one cell was taken out and another put in that day. You type a paper checklist dated 2026-03-15. Which cell do its millivolts at position 1 belong to?"
2. **His words** (L282): "I'm not sure, I think it's the new one."
3. **Verdict: DOES NOT SETTLE** ("I'm not sure": the header of the file keeps the point open).
   - Narrowest true reading: he is not sure; he thinks it is the new cell.
   - Not to be built on: no sentence for REQUIREMENTS.md.
4. **What stands today.** D41 (c): "the code gives the new cell, and its test is named present behaviour, not decided". `lib/data/db/local_database.dart` L2321-2323; `drift_local_database.dart` L2704-2722; test `test/data/db/units_cells_settings_test.dart` L715. His leaning agrees with the code.
5. **NOTHING CHANGES.** The application already gives the new cell (file and test above). The test keeps its name; the main session adds a note with his words. CHK-31 stays proven by `test/data/repositories/runs_repository_test.dart`.
6. **Size: none.** **Same files:** R2/R14.

## R9. A solid state sensor on a unit that is not a Symbios

1. **The question** (L284): "(a) On a unit of another model than the Symbios, is the solid state sensor offered at all? (b) If it is offered, does the application warn when one is entered, and at which level: info, warning or critical? Today the application offers every cell type on every unit and warns nothing."
2. **His words** (L286): "a) yes. b) a warning."
3. **Verdict: SETTLES.**
   - Narrowest true reading: on a unit of another model than the Symbios the solid state sensor is offered, and the application warns when one is entered, with a warning.
   - The level word: "a warning" names one of the three levels offered in the question and of L89 ("info … warning (in orange) … critical warning"); the proposed sentence writes "(orange)" so his yes confirms it.
   - Not covered: where else the warning shows (home screen, during a checklist, in a record); a model created by the user; the words of the warning.
4. **What stands today.**
   - L138: "The only CCR model on our list that officially supports solid state sensors is the Halcyon Symbios. Mixing them on a rEvo (2 solid state sensors and 3 galvanic) is an unsupported modification of the rEvo." (CELL-06, M4).
   - D43, "Not decided here" (R9 filed; every type offered, nothing warned).
   - Code: `lib/data/repositories/units_repository.dart` L413-418 (`cellTypesOffered`), `lib/ui/cells/cell_form_view_model.dart` L28, `change_cell_view_model.dart` L20.
   - Tests: `test/data/repositories/units_repository_test.dart` L690, `test/ui/cells/cell_form_test.dart` L258. (a) agrees with the code; (b) overrules "warns nothing".
5. **What changes.**
   - (a) REQUIREMENTS.md after L138, proposed sentence for his yes: "On a unit of another model than the Symbios, the solid state sensor is offered; when one is entered, the application warns: it is a warning (orange)."
   - (b) Sheets: a new TX block on `app-texts.md` for the words of the warning.
   - (c) Documents: `requirements-reading.md` (a new CELL row, main session).
   - (d) Code: the cell form and the change-cell screen show the warning when a solid state type is chosen on a model that is not the Symbios; a fact "officially supports solid state sensors" per model (see "For the main session to decide", 5).
   - (e) Tests: the two R9 tests keep their first half ((a) is now decided) and gain the warning.
   - (f) CELL-06 (M4) stays proven and gains the decided half.
6. **Size: small** (medium if the format grows). **Same files:** R10 (`units_repository.dart`, `.arb`), R2/R14 (`lib/ui/cells`).

## R10. A unit whose cells are not entered

1. **The question** (L288): "You create a unit and enter none of its cells, or two of its three. The home screen then has no age warning for the cells that are missing, and the unit looks like a unit whose cells are fine. (a) Does the application warn that cells of the unit are not entered? (b) If yes, at which level, and is it the same for a unit with only some of its positions entered? Today the application warns nothing; the screens show the positions with no cell as empty."
2. **His words** (L290): "a) yes. b) critical."
3. **Verdict: PARTLY.**
   - Answered: (a) yes; (b) first half, critical.
   - Not answered: (b) second half ("is it the same for a unit with only some of its positions entered?"); no word of his speaks of it.
   - Narrowest true reading: the application warns that cells of the unit are not entered, and that warning is critical.
   - Not covered: the level for a unit with some positions entered; a notification; anything during a checklist.
4. **What stands today.**
   - No sentence of REQUIREMENTS.md. D43 "Not decided here" (R10 filed). D61 (a) already refuses a start on such a unit.
   - Code: `lib/widgets/cell_age/unit_positions.dart`, `lib/ui/home/home_screen.dart`, `lib/ui/units/unit_screen.dart` L60 and L424; text `homeCellNotEntered` (`app_en.arb` L279, "Cell {position}: not entered", a neutral line).
   - Tests: `test/startup/home_cells_test.dart` L612, `test/ui/units/unit_screen_test.dart` L199, `test/data/repositories/units_repository_test.dart` L277. His answer overrules "warns nothing".
5. **What changes.**
   - (a) REQUIREMENTS.md, "O2 cells", proposed sentence for his yes: "When cells of a unit are not entered, the application warns that cells of the unit are not entered: it is a critical warning (red)."
   - (b) Sheets: the text of the warning as a TX block on `app-texts.md`.
   - (c) Documents: `requirements-reading.md` (a new row).
   - (d) Code: the neutral line becomes a critical warning on the home screen and the unit screen (`unit_positions.dart`, `home_view_model.dart`, `units_repository.dart` for the read).
   - (e) Tests: the three tests above are rewritten.
   - (f) No requirement of a gate today; a new row, to file under M4.
6. **Size: small.** **Same files:** R9.

## R11. The numbers a diver may type for a level

1. **The question** (L292): "(a) Does the application refuse some numbers, or warn when they are typed: 0 mV, 0 months, 1000 months, 100 years? (b) May a diver set the levels of one reading out of order, for example a warning below 8 mV while the critical level is below 9 mV? (c) The age limits are counted in whole months or whole years, as on the sheet ("12 months", "18 months", "5 years"); four and a half years cannot be typed. Is that enough? Today the application refuses only what it cannot store or count: a minus sign, more digits than it can keep, and decimals for months or years."
2. **His words** (L294): "a) yes. b) no he may not. c) yes it's enough (the real tests are the millivolts and the speed at wich the increase during the positive check)"
3. **Verdict: PARTLY.**
   - (a) "yes" to "refuse some numbers, or warn": it says neither which of the two, nor which numbers, nor any bound. Open.
   - (b) settled: a diver may not set the levels of one reading out of order.
   - (c) settled: whole months and whole years are enough.
   - Narrowest true reading: the application does something about some of those numbers (what is unknown); out-of-order levels of one reading are not allowed; whole months and years are enough.
   - His parenthesis is a fact he gave; nothing is built on it.
   - Not covered: every bound of (a); whether two equal numbers are "out of order"; what happens to an out-of-order edit already stored.
4. **What stands today.**
   - L139 ("a configuration option that the user can edit"), L146 ("a configurable setting"); CELL-07b and CELL-11c (M4).
   - D44 (m): whole numbers for months and years; no bound "that would be a value of the domain (… question R11 asks Arnaud for the bounds)".
   - Code: `lib/data/repositories/level_editor.dart` L295-309; `lib/ui/levels/levels_view_model.dart` L227.
   - Tests: `test/ui/levels/levels_screen_test.dart` L514, `test/ui/levels/levels_shipped_test.dart` L335.
   - (c) agrees with D44 (m). (b) adds a refusal. (a) leaves D44 (m) as it is.
5. **What changes.**
   - (a) REQUIREMENTS.md after L139-142, proposed for his yes: "A diver may not set the levels of one reading out of order, for example a warning below 8 mV while the critical level is below 9 mV. The age limits are counted in whole months or whole years." Nothing for (a) before his bounds.
   - (b) Sheets: the text of the new refusal as a TX block.
   - (c) Documents: `rules.md` (R7 rule 9 cites the editor).
   - (d) Code for (b): `level_editor.dart` refuses an edit that puts a level of the same cell type and quantity out of order (in the shipped file only the millivolts in air of CT1 have several: LV3, LV4, LV5); a new `DiverRefusal`; the dialog `lib/ui/levels/level_dialog.dart`; the `.arb` files.
   - For (c): **NOTHING CHANGES, the application already does this**: `level_editor.dart` L308-309, test `levels_shipped_test.dart` L335 (to rename: no longer "not decided").
   - (e) Tests: `test/data/repositories/level_editor_test.dart`, `levels_screen_test.dart`.
   - (f) CELL-07b, CELL-11c (M4) stay proven.
6. **Size: small** for (b); (a) waits. **Same files:** F14 (a) (`level_editor.dart`, `lib/ui/levels`).

## R12. A solid state sensor on a Sidewinder, below the ranges of the KISS manual

1. **The question** (L360): "For a solid state sensor on a Sidewinder that reads below 9 mV in air, or below 35 mV in oxygen: which level?"
2. **His words** (L362): "warning"
3. **Verdict: SETTLES.**
   - Narrowest true reading: a solid state sensor on a Sidewinder that reads below 9 mV in air, or below 35 mV in oxygen, raises the level warning (the middle level of L89).
   - It agrees with L143 ("A value outside the range printed by a checklist is a warning") and L151 ("a millivolt range printed by the model's checklist or manual does").
   - One conflict to show him, for the air side only: L207 gives red above 13 mV in air because "the manual says "DO NOT DIVE" outside that range" (his "b" to Q45 of the Sidewinder sheet, quote M8), and below 9 mV is outside that same range. R12 did not quote that sentence to him.
   - Not covered: a reading of exactly 9 or 35 mV. L207 ("9 to 13", "35 to 60") with L127 ("x to y" keeps the number inside) already gives it: nothing raised.
4. **What stands today.**
   - D47 ("until it is answered the sheet writes the high ends only"); D60 (R12 stays open).
   - `docs/content/sidewinder.md` C1 (L116-130, "Limit: critical when above 13 mV") and C3 (L141-153, "Limit: warning when above 60 mV"); both `Arnaud:` lines empty.
   - `rules.md` rule R4, rule 6 (a limit of the checklist applies to every cell) and rule R14.
   - Tests: `test/rules/shipped_files_run_test.dart` (PRE-40 to PRE-43, CELL-31).
5. **What changes.**
   - (a) REQUIREMENTS.md L207, proposed sentence for his yes: "For a solid state sensor on a Sidewinder, a reading below 9 mV in air, or below 35 mV in oxygen, is a warning (orange)."
   - (b) `sidewinder.md`: C1 gains "Limit: warning when below 9 mV" (origins MANUAL M6, ANSWER GENERAL R12) and C3 "Limit: warning when below 35 mV" (MANUAL M7, ANSWER GENERAL R12). FORMAT.md L75 lets `ANSWER GENERAL R12` pass: the file has the line `**R12.` and a filled `- Arnaud:` line. A content-drafter writes them; no `Arnaud:` line is touched.
   - For a galvanic cell nothing visible moves: its type levels (LV5, LV6, critical) are higher and win (rule R3).
   - (c) Documents: `rules.md` section 8 (the Sidewinder paragraph).
   - (d) Code: none; the generated Sidewinder file is built again by `tools/content`.
   - (e) Tests: `shipped_files_run_test.dart` (a solid state sensor below each low end: one warning; a galvanic cell: its critical level only; exactly 9 and 35: nothing).
   - (f) CELL-31 on the real file; PRE-40 to PRE-43 (MC).
6. **Size: small.** **Same files:** none of the others (REQUIREMENTS.md and `rules.md` only, as every label).

## F14. The 75% and the 18 months

1. **The question** (L318): "(a) Is the 75% of the linearity one value for the whole application, or a level that each cell type carries and the user can edit? (b) Does the warning at 18 months from the manufacture date also apply to a solid state sensor?"
2. **His words** (L320): "a) a level that each cell carries and can be edited by the ser. b) no (it shoud be 5 years to remain consistent)"
3. **Verdict: PARTLY.**
   - (a) settled as a choice between the two options asked: not one value for the whole application, but a level that is carried and that the user can edit.
   - He typed "each cell"; the question said "each cell type".
     - Read as the option offered (per cell type): two linearity levels (galvanic, solid state), editable on the levels screen, no schema change. This is what L139 says ("The rules live in the **cell type**").
     - Read word for word (per single cell): a number on each cell, a schema version 3, the cell form, the copy frozen at each run. No sentence of REQUIREMENTS.md carries that.
   - (b) "no" settles what was asked: the warning at 18 months from the manufacture date does not apply to a solid state sensor.
   - The parenthesis says something that was not asked and can be read two ways:
     - (i) a solid state sensor gets a warning at 5 years from its manufacture date;
     - (ii) its only limit is the 5 years from installation of L151.
     - L179 counts "the three age limits (installation, manufacture, solid state)", one for the solid state sensor; reading (i) makes four.
   - Not covered, not to be built on: any level from the manufacture date for a solid state sensor; whether the info of a missing manufacture date still shows for it (Q4 of the sheet).
4. **What stands today.**
   - L124, L139-142, L147 ("It is one general setting for all models"), L150, L151 ("the age limit and the 75% linearity limit always apply"), L179.
   - D40 (i): "The linearity limit (75%) is not editable while question F14 (a) is open": (a) lifts that condition. D41 (o) and D40 (p) for Q2 and Q4.
   - `rules.md`: open points O2 and O8; section 8 (L1287-1296); rule R7, rule 6; rule R8, rule 6.
   - `docs/content/cell-types.md`: LV8 "Limit: ? (Q2)" (L90-94); LV9 "Cell type: all … Limit: WP4 … Questions: Q1" (L96-101); GR7 "Questions: Q4"; Q1 and Q2 "Waits for: F14"; Q3 "Waits for: F19"; Q4 with its own empty `Arnaud:` line.
   - Code: `lib/data/repositories/level_editor.dart` L128-132 and L217-220 (the linearity shown, never edited).
   - Tests: `test/ui/levels/levels_shipped_test.dart` L180-200 and L372; `test/cells/warning_dates_test.dart` L399, L570, L590; `test/rules/r13_age_dates_test.dart` L739; `test/reminders/cell_reminders_shipped_test.dart` L266; `test/reminders/cell_reminders_open_parts_test.dart` L249; `test/startup/home_cells_test.dart` L633; `test/ui/cells/cells_dates_on_data_test.dart` L301.
5. **What changes.**
   - (a) REQUIREMENTS.md, proposed for his yes:
     - at L124 or L150: "The 75% of the linearity is a level that each cell type carries and that the user can edit." (the word "type" is the question's; his yes confirms it);
     - at L147: "The warning at 18 months from the manufacture date does not apply to a solid state sensor."
     - Nothing about 5 years before his answer.
   - (b) What each question of the cell types sheet can now be given (FORMAT.md L69-75: a question that waits for an answered general question counts as answered with an empty `Arnaud:` line, and the row is written with the origin `ANSWER GENERAL <label>`):
     - **Q1** (waits for F14): answered by F14 (a). LV9 loses "Questions: Q1" and is written per cell type (LV9 for CT1, a new LV10 for CT2, each "Limit: WP4": FORMAT.md L759-761 keeps the number once, in WP4), origin `ANSWER GENERAL F14`. A content-drafter does it; LV9's `Arnaud:` line is empty.
     - **Q2** (waits for F14): only its "18 months" half is answered. LV8 keeps "? (Q2)" until the 5 years are read. F14's line is filled, so `check` will print that F14 is answered while "? (Q2)" stands: the main session points Q2 at a new label for the open half.
     - **Q3** (waits for F19): F19 (L322-324) asked "for example the "/ .21" column of the worksheet" and he wrote "same => 2 decimals cut". WP2 gets "Shown: 2 decimals, cut", origin `ANSWER GENERAL F19`. This closes the point the handoff still lists as unanswered.
     - **Q4** (its own line, empty): it depends on the 5 years. Under reading (i) it falls away (the info of GR7 stays for every cell, as today). Under reading (ii) it is asked with it.
   - (c) Documents: `rules.md` O1 (the theoretical value is now cut: reading 1 stays the one that warns at least as much), O2, O8, section 8; `cell-reminders.md` once LV8 is decided; `decisions.md` D40 (i).
   - (d) Code for (a): the linearity level becomes editable per cell type (`level_editor.dart`, `lib/ui/levels/*`); the judgement of the linearity reads the number of the level of the type of the cell where the diver edited it (`lib/rules`: today the limit of the part applies to every cell, `rules.md` R8 rule 6); the generator of `tools/content`. For Q3: the worksheet shows the "/ .21" column cut at 2 decimals (`lib/ui/run/parts/worksheet_part.dart`).
   - (e) Tests: the `levels_shipped_test.dart` tests named F14 (a); `test/rules/r08_linearity_test.dart`, `test/rules/shipped_levels_test.dart`; `test/worksheet/confirmed_readings_test.dart` L895 for Q3; the tests named Q2 and Q4 wait.
   - (f) CELL-07b and CELL-07c complete (the third limiting factor editable), CELL-17, CELL-32; CHK-45 once LV8 is decided.
6. **Size: medium** for (a) with Q1 and Q3; **small** for (b) once answered. **Same files:** R11 (`level_editor.dart`, `lib/ui/levels`), R4 (`warning_dates_test.dart`, `rules.md`).

---

## For the main session to decide (presentation or engineering; each with a recommendation)

1. **CHK-32, the shape of "created on demand"** (R2, R14). Recommended: where the start or the change of date is refused today, offer two things per position that has no cell at the date:
   - "the cell installed today was already there: correct its installation date" (his own case, by his R2 words; `correctCell` exists);
   - "another cell: enter it", the cell form pre-filled from the installed cell (his R14 words).
   - The created cell's removal date is pre-filled with the installation date of the next cell at that position (D41 (b): the day of a change belongs to both).
   - The dates follow the rules of any cell (an empty date gives the info of L135).
   - The cells and the date are written in one transaction, D41 (a) opened for it.
2. **CHK-47, how a checklist typed by hand is told.** L167 says how a past checklist is added by hand: by changing the date. Recommended: a run is "a past checklist typed by hand" when the diver changed its date by hand to a day before the day the run was started; a run left overnight with its pre-filled date is not one (L97: preparing the night before is common). Record it as a decision he can overrule; no question to him. The first point of the question (the day of the scan of a gallery picture) is asked with the import (M9).
3. **R8.** Keep the new cell (the code today, and what he thinks); keep the test name "present behaviour, not decided (R8)"; ask nothing.
4. **F14 (a), "each cell".** Build it per cell type: it is the option the question offered and what L139 says. The blocks LV9 and LV10 that he validates on the sheet will each name their cell type, so his `ok` there confirms it.
5. **R9, how the application knows "another model than the Symbios".** Only the Sidewinder ships today. Recommended: a fact of the model in the format ("officially supports solid state sensors", origin L138), written when the Symbios sheet is drafted; until then every shipped model warns. Where the warning shows beyond the cell form (the screen of the cell, the unit) is presentation.
6. **R10.** Where the critical warning shows (the home card and the unit screen, in place of the neutral line) and its words. Build the level for "none entered" now and the partial case after his one word, or both at once after it.
7. **R11 (b).** Whether two equal numbers count as out of order (recommended: allowed, the higher level simply hides the lower); what to do with an out-of-order edit already stored on a phone (recommended: set aside as D41 (d) does, and say so).
8. **R12.** Write the low ends as plain limits of the columns (they apply to every cell by rule R4, rule 6; the galvanic levels stay higher). No format growth.
9. **R4.** Hold the code until his one line. If he confirms reading 1: the age of a removed cell in a past checklist, and what a record shows, are then decided with D68 (c).
10. **The cut into rounds.**
    - Needs nothing more from him: R12 (sheet only); R9; R10 (none entered); R11 (b); F14 (a) with Q1 and Q3.
    - Waits for one line from him: R2/R14 (CHK-32), R4, R10 partial, R11 (a), F14 (b) with Q2 and Q4, R12 air side.
    - Never together in one round: R11 with F14 (a); R9 with R10; R2/R14 with R4 and CHK-47.
    - REQUIREMENTS.md, `rules.md`, the `.arb` files and `questions-for-arnaud.md` are touched by nearly all: the main session writes them, one label at a time.
11. **The proposed sentences** (R14, R9, R10, R11 (b)/(c), R12, F14) can go to him in one message with the questions below; REQUIREMENTS.md is not edited before each yes.

## Questions for Arnaud

Six, each one line; none repeats a question he answered.

1. **R2.** Your answer corrected the date of my example (noted: your cells are in since June 2025). The case I meant: the application has no cell for the date of an old paper checklist and must create one. You said for R14 that you type its info, pre-filled from the installed cell. Is its installation date typed by you too? Yes or no.
2. **R4.** You answered "yes it does": the paper checklist dated 2026-03-15 shows an age warning for a cell that was 9 months old that day and is 18 months old today. So the application counts the age of the cell on the day you type the checklist, not on the date written on it, and the kept record of that checklist says the cell is past its limit: yes or no?
3. **R10.** A unit with only two of its three cells entered: critical too, or a lower level?
4. **R11 (a).** You answered "yes". For a level typed by the diver: (1) is a bad number refused, or accepted with a warning? (2) which numbers: is 0 refused (0 mV, 0 months)? and is there a largest age you accept, in months for a galvanic cell and in years for a solid state sensor?
5. **R12.** You answered "warning" for a solid state sensor on a Sidewinder below 9 mV in air. The page of the KISS manual that gives 9 to 13 mV says "DO NOT DIVE" outside that range, and you chose red above 13 mV for that reason (Q45). Below 9 mV in air: a) orange, as you answered; b) red.
6. **F14 (b).** You wrote "no (it shoud be 5 years to remain consistent)". For a solid state sensor: a) a second warning at 5 years from its manufacture date, beside the 5 years from installation; b) no warning from the manufacture date at all. If b: is the blue info "manufacture date missing" still shown for it?

### Critical Files for Implementation
- /home/arnaud/Code/universal-ccr-checklist/lib/data/repositories/database_runs_repository.dart
- /home/arnaud/Code/universal-ccr-checklist/lib/data/db/drift_local_database.dart
- /home/arnaud/Code/universal-ccr-checklist/lib/data/repositories/level_editor.dart
- /home/arnaud/Code/universal-ccr-checklist/lib/rules/judge_run.dart
- /home/arnaud/Code/universal-ccr-checklist/docs/content/cell-types.md
