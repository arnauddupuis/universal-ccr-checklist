# Texts wave, the assembly: domain:measured

Saved by the main session on 2026-12-24 from the result of the run wf_d5db4eeb-38a, whole. serious: 5. blocks_read: 431.

---

I checked 431 blocks (TX141 to TX571), read whole. Five texts claim something that REQUIREMENTS.md or one of Arnaud's answers contradicts, two Shown/Placeholder lines are false, and no text states a diving fact without a source.

Scope: commit 4f6e962, detached in my worktree (`git rev-parse --short HEAD` gives 4f6e962). The 431 blocks are fragments 05 to 12 of docs/content/app-texts.md, lines 1123 to 4487.
- Fragments: 05 TX141-202, 06 TX203-257, 07 TX258-337, 08 TX338-368, 09 TX369-394, 10 TX395-509, 11 TX510-550, 12 TX551-571.
- No `Arnaud:` line in the range holds words and there are no `History:` lines. The sheet is not sealed (docs/content/VALIDATIONS.md does not exist).
- 112 blocks have a REQ origin, 4 an ANSWER GENERAL origin (R9 on TX337, R11 on TX202, TX387, TX389), and there are 203 Placeholder lines.
- Sources read: REQUIREMENTS.md whole; decisions D115, D117, D122 and D61 (k); FORMAT.md, "The application texts sheet" and lines 48-58; docs/content/cell-types.md (CT1-2, LV1-9, WP1-4, GR1-13); sidewinder.md R10 and R22; questions-for-arnaud.md R2, R4, R9, R10, R11, R14, R18, U3 and FU1-FU9; the code at each call site named below.
- Scratch folder created, unused, deleted. `git status --short` is empty.

Script: `timeout 300 python3 -I -B tools/content/sheet.py check docs/content/app-texts.md` → exit 0. It printed six info lines of check 17 (Q2, Q3, Q4, Q11, Q14, Q24 quote sentences no longer in REQUIREMENTS.md), all on old blocks, none in my range. As instructed, I did not run tools/check.sh or the tie test.

1. TEXTS THAT REQUIREMENTS.md OR AN ANSWER OF ARNAUD CONTRADICTS (serious = 5)
The code does what these texts say. Each rests on a main-session decision, against the requirement or his answer.
- TX466 runCellNone: "...This version of the application cannot record a value for it."
  - REQUIREMENTS.md line 170: "If no cell is recorded for that date, the value is recorded and the cells are created on demand".
  - His R14 answer: "Type the info with pre-filled data from the installed cells."
  - Source of the text: D61 (k), a cut of the trip build made by the main session ("cells created for a run dated in the past"). True of the build; the requirement is not built yet.
- TX567 worksheetNoCell: "...this version cannot record a value without one." Same point; shown at lib/ui/run/parts/worksheet_part.dart:932.
- TX502 runDateRefused: "The date was not changed: on {date}, the cells of the unit at positions {positions} are not exactly one cell each..." Its REQ origin (line 170, first sentence) holds. Its refusal goes against the second sentence of the same line and against R14. Source: D61 (a)/(k).
- TX505 runTooManyDecimals: "Too many decimals: ... Kept as typed, and counted as missing."
  - His U3 answer, questions-for-arnaud.md line 141: "The exception is the correclty formatted number with 2 decimal, we should just silently drop the extra decimal and accept the value."
  - The text follows D21 and D61 (b). His confirmation, FU9, is still unanswered.
- TX195 levelsNumberTooManyDecimals: "At most {count} decimals." The level dialog refuses the number (lib/ui/levels/level_dialog.dart:140, levelTypedDecimals = 2 at line 41). Same answer U3 and same open FU9.

Also noted, not counted:
- TX401 runUnreadableInProgress says "...it cannot be completed". REQUIREMENTS.md lines 87 and 174 say the application never blocks, but they speak of warnings. This refusal is an engineering decision (D63 (c), D65 (b)), not a diving claim.

2. ORIGINS THAT DO NOT HOLD
None. Every REQ quote is found by the checker, and each gives the text or asks for it. Origins that hold only loosely:
- TX141, TX145, TX179: line 139 "They are a configuration option that the user can edit" asks for an editor, not these words.
- TX217, TX218, TX224: line 137 is about the O2ptima CM's 3 or 4 cells; it still asks for a choice of cell count.
- TX298: line 123 (order of the dive computer) asks for positions only.
- TX433 to TX436: line 127 is about printed limits; the same sentences also judge cell-type levels, consistently.
- The ANSWER origins hold:
  - R11 (b) "no he may not" on TX389 and TX202. The Shown line of TX389 says equal numbers are not refused, which follows D117 (FU4 open).
  - R11 (c) "yes it's enough" on TX387.
  - R9 (b) "a warning" on TX337: the warning level is in lib/widgets/cell_age/unit_cell_notices.dart, and lib/data/repositories/solid_state_support.dart returns false for every model (only the Sidewinder ships).

3. SHOWN AND PLACEHOLDER LINES THAT ARE FALSE
- TX547 redoOffer, Shown and Placeholder {delay}: both say the delay is "the general rule GR3 read from the cell types file frozen with the checklist". In the code (lib/data/repositories/database_runs_repository.dart:1160-1184, lib/rules/redo_offer.dart:189 withDiversDelay):
  - it is the diver's setting in whole hours when set (R18, D117 T1), else GR3;
  - when the diver turns the offer off, it never appears.
  The Shown line says neither.
- TX550 redoHours, Placeholder {number}: says "in the offer ... the number of hours of the general rule GR3". It is also the diver's whole hours when set (same code). The Settings part of the line is right (lib/ui/settings/settings_screen.dart:996).
- Incomplete but not false: TX559 and TX560 say "with all its decimals, never rounded". The number shown is the value the rules already cut to 2 decimals (cell-types.md WP2 and WP4 "Shown: 2 decimals, cut"; lib/rules/worksheet_table.dart:459-492; part_texts.dart:112). The line could say so.

4. THE DRAFTERS' ITEMS ON MY BLOCKS
T2:
- TX145: stands. It states application rules from D40 (h)(i) and D23. No diving fact.
- TX155-166: stand. Matches boundCondition in lib/ui/levels/level_texts.dart; the numbers and units come from the files (cell-types LV1-LV7).
- TX167, TX168: stand. No level in cell-types.md is a tolerance.
- TX169, TX170, TX186, TX187, TX189-192: stand. The units match the level units in cell-types.md.
- TX175: stands. Q1 of cell-types.md and FU6 are open.
- TX195: the constant is right (level_dialog.dart:41), but see list 1 (U3).

T3:
- TX380: stands in principle. The not-editable branch (level_dialog.dart:260) uses this text for every level that is not editable. The Levels screen only opens the dialog for editable levels (levels_screen.dart:288), so a level that is no longer shipped practically never reaches it.
- TX203: stands. The block cites the current line 179.
- TX218: stands. The count comes from the model or the unit (unit_screen.dart:192, new_unit_screen.dart:192/208).
- TX242/TX373 and TX228/TX385: wording only, no claim.

T4:
- TX337: stands. REQUIREMENTS.md line 138 is word for word, R9 gives the level. "on our list" is his wording.
- TX269: stands as PROPOSED. CT2 of cell-types.md has the same name, not yet validated.
- TX312, TX320: no diving value.
- TX306: stands. cell_parts.dart:144-152 uses cellDateHint as the form line and in what a screen reader reads.
- TX298/TX299: no conflict with line 133. It corrects a mistyped position, and TX371 refuses it once values of recorded checklists point to the cell.

T5:
- TX343-348, TX352, TX367: all stand. Checked against lib/widgets/cell_age/cell_age_warnings.dart:
  - the "end of life" words appear only for a galvanic cell and its installation limit (line 225, from REQUIREMENTS.md line 145);
  - every other limit gets "an age limit";
  - TX367 appears only in CellAgeMode.cell (cell_screen.dart:231, run_rows.dart:1239), never on home.

T6:
- TX396, TX452: stand. run_rows.dart:229-234 puts the whole sentence after the number.
- TX425, TX426, TX432, TX452, TX490: stand. whyText in run_texts.dart:107 puts a reason inside "(question ...)".
- TX466: see list 1.
- TX395: stands (run_screen.dart:812).
- TX441: stands. REQUIREMENTS.md line 151 and GR13 (critical).
- TX446-451, TX473-476: units as REQUIREMENTS.md line 37 and the files give them.
- TX481, TX497-499: clock ranges only.
- TX473, TX474, TX483-493, TX495: stand. RunTimerFallback is drawn only when no part draws the timer (run_rows.dart:366-368). M6RunRowParts always gives one (lib/ui/run/parts/m6_run_row_parts.dart; run_routes.dart:64; record_screen.dart:106).

T7:
- TX567: see list 1.
- TX562: stands. part_texts.dart:106 passes `why.question ?? ''`.
- TX523: stands. Shown when duration.generalRule != null (timed_step_part.dart:584); the defaults are GR1 (60 s, maximum) and GR2 (3 min, minimum), from REQUIREMENTS.md line 91.
- TX519, TX520, TX550, TX559, TX560: the numbers come from the files (part_texts.dart:40-50, redo_offer_box.dart:68-86) or from the diver's setting (TX550, see list 3).
- TX537: stands. Its level comes from GR10 (warning) and GR11 (critical for the positive and negative checks), REQUIREMENTS.md line 92.

5. HOW MUCH I VERIFIED
- All 431 blocks read whole, and every REQ and ANSWER origin read against its source.
- About 160 Shown lines checked in the code. That covers every block with a number, unit, level, age or duration, plus others on the same screens:
  - Levels: TX146, TX155-195 (level_texts.dart, level_dialog.dart, levels_screen.dart);
  - Units: TX215, TX218, TX236, TX252, TX253;
  - Cells: TX273-285, TX306, TX307, TX337;
  - Cell age lines: TX338-367;
  - Refusals: TX380;
  - Run: TX395, TX396, TX429-452, TX466-474, TX483-495, TX507;
  - Timers: TX510-546 (timed_step_part.dart, timer_model.dart), TX547, TX550;
  - Worksheet: TX552, TX559-570.
- All Shown and Placeholder lines not named in list 3 were true where I checked them.

6. THE EXISTING BLOCKS
- TX10 and TX11, the worksheet texts, are named correctly by TX563.
- TX146 matches LV9 "Cell type: all".
- The ages and levels in the cell age lines match LV1, LV2 and LV7 and GR4, GR5, GR7 and GR12.
- No block in my range repeats or contradicts TX1 to TX19.

Not checked: the remaining two thirds or so of Shown lines that carry no number or level (plain buttons, titles, read failures); the translations; the tie test, which I did not run.

Questions for Arnaud: none. The U3 point is already asked as FU9, and R14/FU1 cover line 170.

## Questions for Arnaud (as returned)


