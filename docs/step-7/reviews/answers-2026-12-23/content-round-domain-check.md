# Answers of 2026-12-23, the content round (F19, F22): domain-check

Saved by the main session on 2026-12-23 from the result of the run wf_255bd5cb-f34, whole. verdict: merge.

---

merge

The change can be merged. Nothing needs correcting before the merge. The sheets take F19 (on Q3 / WP2) and F22 (on R11 and R42). Nothing is wider than those two answers, none of Arnaud's lines changed, and nothing of F14 was taken. The new texts of R11 and R42 are marked PROPOSED and wait for his ok through Q48 and Q49, so they are not validated yet.

WHAT I CHECKED
- Commit fbac605 (branch answers-content-round), against e8d0577. The range holds 97dd0b1, 527da40, bdc5dd3 and fbac605.
- I did NOT run "git checkout --detach". My rules forbid git commands that write, and the isolation of my worktree refused a compound git command. So my worktree stayed at 61e4043.
- Instead I exported both commits with "git archive" into the scratch folder /home/arnaud/.claude/jobs/1e84495a/tmp/answers-content-dc (tree = fbac605, old = e8d0577). I read and checked those copies. The scratch folder is deleted and git status is empty.
- 12 files changed: docs/content/cell-types.md, docs/content/sidewinder.md, the two views, two lib doc comments and six test files. REQUIREMENTS.md, tools/ and every other docs file are byte-identical (diff -rq).
- 9 items checked, one by one:
  - (1) WP2 Shown and its origin;
  - (2) the text of R11;
  - (3) the text of R42;
  - (4) the Why and origins of R11 and R42;
  - (5) Fills and Questions of R11 and R42;
  - (6) Q48;
  - (7) Q49;
  - (8) Last numbers;
  - (9) the generated files, made in scratch.
- I also read the whole diff of the tests and the lib comments.

TOTALS
- 6 match an answer of Arnaud recorded in the files:
  - WP2 Shown: his F19;
  - the R11 Why and the R42 Why: his F22;
  - the generated WP2: his F19, through the sheet;
  - the Q48 and Q49 quotes of his words: F22, and his answers in the Protec transcription.
- 2 are PROPOSED (new words, no source gives them) and wait for his ok: the texts of R11 and R42. They are marked PROPOSED as FORMAT.md asks, and Q48 and Q49 ask for his ok.
- differs: 0. no source: 0.
- None of the items is "matches (validated sheet)": the cell types and Sidewinder sheets have no ## Validation part.

WHICH COLUMNS THE DIVER TYPES AND WHICH THE APPLICATION COMPUTES
- Column C1 "MV" is part WP1 (sidewinder.md "### Column C1", "Part: WP1"). WP1 is "Filled: by the diver" (cell-types.md, Part WP1). REQUIREMENTS.md line 113: "Note the millivolts of the O2 sensor in the air."
- Column C2 "/ .21" is part WP2. WP2 is "Filled: by the application". REQUIREMENTS.md line 114: "Divide that number by 0.21. ... (Computed by the application.)"
- Column C3 "Actual" is part WP3, "Filled: by the diver". REQUIREMENTS.md line 115: "When doing the O2 flush, note the millivolts."
- Column C4 "%" is part WP4, "Filled: by the application". REQUIREMENTS.md line 116: "(Computed by the application.)"
- His answer in docs/step-1/templates/sidewinder.md, line 245, agrees: "Column 1 / 0.21 (result goes in column 2), Column 3 / Column 2 (result goes in column 4). Column 1 and 3 are milliVolts read on the dive computer."
- So R11 ("1 and 2") and R42 ("3 and 4") each asked for a computed column. Both rows had to change.

ONE STATUS LINE PER CHANGED VALUE AND SENTENCE
1. cell-types.md, Part WP2: "- Shown: ? (Q3)" became "- Shown: 2 decimals, cut", with "  - Origin: ANSWER GENERAL F19".
   - The question, questions-for-arnaud.md line 370: "...are the other values that the application computes shown, for example the "/ .21" column of the worksheet?"
   - His words, line 372: "same => 2 decimals cut".
   - Q3 asked the same thing for WP2: "With how many decimals, cut or rounded, is the theoretical value in O2 shown?", with "Waits for: F19".
   - The wording is the same as WP4's "Shown: 2 decimals, cut". This is the form FORMAT.md lines 69 to 75 give.
   - Only this line and its origin changed: the cell-types diff is 3 lines.
   - Status: matches his answer F19.
2. sidewinder.md R11, Text: "Turn on computer, note millivolts and fill in column 1 of Linearity Worksheet".
   - Printed, PROTEC S1.1 (docs/step-1/templates/sidewinder.md line 29): "Turn on computer, note millivolts and fill in coloumn 1 and 2 of Linearity Worksheet".
   - Checked by script: the new text equals the printed text with "coloumn" corrected and " and 2" removed, nothing else.
   - What the diver must do is all still there: turn on the computer, note the millivolts, fill column 1 (which he types).
   - Nothing about diving is lost or added.
   - Status: PROPOSED (new words, not validated), asked through Q48.
3. sidewinder.md R42, Text: "Open mouthpiece slightly, flush with oxygen. Monitor cells for smooth, even increases. Calibrate if necessary. Fill column 3 of Linearity worksheet".
   - Printed, PROTEC S1.12 (templates line 139): the same with "Fill coloumn 3 and 4".
   - Checked by script: "coloumn" corrected and " and 4" removed, nothing else.
   - Every instruction is kept: open, flush, monitor, calibrate, fill column 3.
   - Status: PROPOSED, asked through Q49.
4. The Why of R11 and R42.
   - Each gains one sentence: column 2 ("/ .21") or column 4 ("%") is computed, so the words are left out; proposed words, Q48 or Q49.
   - Each gains the origins "ANSWER GENERAL F22" and "PROPOSED". The other origins and the Printed lines are unchanged.
   - Every claim in these sentences has a source in the files (lines above).
   - Status: matches his answer F22 (questions-for-arnaud.md line 214, "Arnaud: change so that they no longer ask the diver to compute").
5. R11 "Fills: W1 C1, C2" and R42 "Fills: W1 C3, C4" are unchanged. These name the columns shown at the step, not the words. Questions became "Q31, Q48" and "Q31, Q24, Q49". This is bookkeeping only.
6. Q48 (about R11).
   - It quotes his F22 words exactly.
   - It shows the proposed words exactly, and the printed words in "Quote: PRINTED PROTEC S1.1" exactly.
   - ANSWER PROTEC "Column 1 / 0.21 (result goes in column 2)" is in the transcription, line 245.
   - The REQ quote is REQUIREMENTS.md line 114.
   - "Arnaud:" is empty. It is a true picture of what changed.
7. Q49 (about R42): the same form and the same checks. The ANSWER PROTEC quote is on line 245 and the REQ quote on line 116. "Arnaud:" is empty.
   - Note: F22's question named only the Protec R11 example and the FX CCR example. R42 is in the same class but was not one of its examples (map-sheets-and-requirements-sentences.md, F22, point 3). It is rightly left to his ok on Q49.
8. Last numbers went from Q47 to Q49. Q48 and Q49 were not in Removed. Consistent.
9. Generated files, made with "generate.py folder" into scratch (exit 0). assets/checklists is absent from the checkout, as expected.
   - cell-types.json: WP2 "shown": {"decimals": 2, "rounding": "cut"}, the same as WP4.
   - sidewinder.json: carries the two new texts exactly.

NOTHING ELSE CHANGED
- Every "- Arnaud:" and "- History:" line of cell-types.md and app-texts.md is identical (diff exit 0).
- sidewinder.md only adds two empty "- Arnaud:" lines, for Q48 and Q49.
- Q1, Q2 and Q4, LV8 "? (Q2)" and every level and general rule of cell-types.md are unchanged.
- Q3 itself is unchanged; it counts as answered through F19.
- Neither sheet has a ## Validation part. There is no docs/content/VALIDATIONS.md.
- The Arnaud: lines of R11 and R42 were empty, so no History line and no "ok" was broken.

TESTS AND CODE
- lib/: doc comments only (run_view.dart, worksheet_table.dart).
- No test was weakened. Every changed assertion moves from "undecided Q3" to "2 decimals, cut".
- shipped_levels_test.dart (LIN-03): the 2 and the cut are read from REQUIREMENTS.md lines 121 and 124. It also checks that WP2's shown equals the linearity's shown (his word "same").
- worksheet_part_test.dart:
  - It checks scale 2, and value*divisor <= air < (value+0.01)*divisor, which is a real cut.
  - It requires one fixture where a cut and a rounding would differ.
  - It requires no dash and no "not decided" line.
  - LIN-07 keeps its assertions. Only its test window was widened to 1200x600.
- confirmed_readings_test.dart: a test oracle compares the value with the exact BigInt cut, for 10.4 and for an invented 12.1 (cut 57.61, rounded 57.62).
- runs_repository_test.dart: ComputationNotDone became ShownNumber.
- run_no_question_ids_test.dart: the line must now be absent.
- run_seams_contracts_test.dart: it follows the new comment, and keeps the rule for an undecided column as its own contract.
- The quoted line numbers are right: questions-for-arnaud.md has F19 on line 370 and his words on line 372.
- I did not run tools/check.sh or flutter, as the task asked. The implementer reports check.sh PASS on fbac605.

F14: nothing was taken. Q1, Q2, Q4 and LV8 are unchanged. The checker's info line for Q2 ("F14 is answered...") is left alone, as the task asked.

SCRIPTS (run in the scratch export of fbac605)
- "timeout 300 python3 -I -B tools/content/sheet.py check docs/content/cell-types.md": exit 0. One info line: "cell-types.md:266: info: check 36 [Q2]: F14 is answered: write its answer in place of "? (Q2)"...". The Q3 info line is gone.
- "sheet.py check docs/content/sidewinder.md": exit 0. Info lines: check 12 for M1 to M10, and check 17 for Q9 at line 1101, the same as before.
- "sheet.py check docs/content/app-texts.md": exit 0. Six check 17 info lines (Q2, Q3, Q4, Q11, Q14, Q24).
- "sheet.py view" for cell-types and sidewinder, run from the root: exit 0. The output is byte-identical (cmp) to the committed docs/step-7/views/cell-types.view.md and sidewinder.view.md.
- "generate.py folder docs/content <scratch>/gen": exit 0.
- A python -I -c script compared the printed and the new texts of R11 and R42: True on all four checks for both rows.

LINES ONLY THE MAIN SESSION WRITES (none needs writing now)
- When he answers Q48: his words on "- Arnaud:" of Q48 (sidewinder.md), and "- Arnaud: ok (chat, <date>)" on R11 if he accepts it.
- When he answers Q49: his words on "- Arnaud:" of Q49, and his ok on R42.
- Q3 of cell-types.md needs no Arnaud: line.

Should be corrected (later)
- docs/step-7/rules.md still holds the "? (Q3)" row of section 8 and the open points O1 and O4. decisions.md does not yet close D61 (i). Both are for the main session (map-run-timers-record.md, F19, 5(c)).
- check-of-the-readings.md, the F22 line, cites REQUIREMENTS.md "lines 113 and 115" for the computed columns. The "(Computed by the application.)" sentences are on lines 114 and 116. This is a wrong line reference in a review document, not in this diff.
- The LIN-07 widget test needed a 1200x600 window: in French at the default width, the table is drawn cell by cell and the "%" value loses its unit (decision D76 (c)). This is how the screen looks, not a domain value. Worth looking at on a device of phone width now that column 2 shows values.
- Invented fixtures still use the old words ('Invented: fill in column 1 and 2', test/data/format/real_cases_test.dart lines 123 and 261), and test/data/format/kept/sidewinder.json still has the old texts. Both are allowed (invented fixtures, kept files).
- D117 (c) also names "the 24 hours as a general rule" for the content round. It was not in this task and is not on the sheets. Not checked.

NOT CHECKED
- I did not run tools/check.sh or the flutter tests.
- I did not look at the device screens.
- The committed assets/checklists is absent: I generated the files in scratch only.

Questions for Arnaud: none beyond Q48 and Q49, which are already on the Sidewinder sheet.
