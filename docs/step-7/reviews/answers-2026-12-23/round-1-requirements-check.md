# Answers of 2026-12-23, round 1: check:requirements

Saved by the main session on 2026-12-23 from the result of the run wf_56b4d465-14e, whole. verdict: merge.

---

merge

The branch can merge. I found nothing that has to be fixed first. Some items should be fixed later (listed below).

WHAT I CHECKED
- Checkout: detached at e832e19 (`git rev-parse --short HEAD` = e832e19). Range: 98d5492..e832e19, four commits:
  - 42d48cb: REQUIREMENTS.md and every quote of it
  - 6764aca: proposed-sentences.md
  - 0bf7e9d: requirements-findings.md
  - e832e19: checklist-format.md
- The diff covers 20 files.
- Items checked:
  - the 5 changes of REQUIREMENTS.md
  - 19 changed quotes or comments in the other files
  - 26 proposed entries (W13 to W38) and the 9 entries of "Wait for a follow-up"
  - 21 notes in requirements-findings.md and 2 in checklist-format.md
- I checked every item; I did not sample.

MUST BE CORRECTED BEFORE MERGE: nothing.

(a) THE FIVE CHANGES OF REQUIREMENTS.md
I compared the old and new file with a script. Exactly five lines differ: 171, 179, 204, 207 and 210. Both files have 257 lines. W12 is added inside the existing line 207, not on a line of its own. There is no sixth change, not even a space.

- **W8, line 171: matches.** The sentence of W8 was copied by script from between the backticks of questions-for-arnaud.md line 265: "A first touch on it opens the final confirmation; a second touch marks the checklist as completed." It replaces "When the user clicks it, we mark the checklist as completed." That old sentence appeared once on the line. The line, rebuilt from the old line with that one replacement, is identical to the new line. His words, line 267: "yes".
- **W12, line 207: matches.** The sentence of W12 was copied by script from questions line 298: "On the Sidewinder, the breathing hose positive and negative pressure test comes right after the mouthpiece and mushroom valve check." It is inserted, with one space, right after "and the mouthpiece and mushroom valve check, among the assembly steps." (that anchor appears once), as W12 asks. The rebuilt line is identical. His words, line 304: "yes".
- **W1, line 179: matches.** "the galvanic cells are nearing their end of life" becomes "the cells are nearing their end of life". The only change is that the word "galvanic" is gone. His words, line 373: W1) "the cells are nearing their end of life". requirements-findings.md section 3, W1, quotes "We need to display a warning when the galvanic cells are nearing their end of life.", so what he replaces is not ambiguous. The line still reads as a true sentence and fits its own end ("It applies to the three age limits (installation, manufacture, solid state)").
- **W2, line 204: matches.** Only the first "3" changed: "has 3 checklists" became "has 4 checklists". "All 3 ship" is unchanged. Section 3, W2, quotes exactly "The O2ptima CM has 3 checklists in `input_data`". His words: "change the 3 to 4...".
  - The line now reads: "The O2ptima CM has 4 checklists in `input_data`: the assembly checklist, the "Survival Checklist" and the "Preflight Checklist". … All 3 ship with the O2ptima CM…".
  - So it counts four lists and names three. The fourth, the "Post Dive Checklist", is named at line 222. input_data holds three O2ptima PDFs, and the Survival/Pre-Flight PDF holds two lists, which makes four.
  - That is literally true and exactly his words. Adding the fourth name was not asked.
- **W4, line 210: matches.** "the 2 rEvo documents" became "the 3 rEvo documents". His words: "The correct 2 and put 3 instead...". Lines 211 and 256 are unchanged, as D117 (b) asks.
  - Line 211 still says "the two documents differ".
  - Line 256 says "there are now three rEvo documents in `input_data`, although this file still says two". That stays true only because of line 211.
  - input_data holds 3 rEvo files: an .html page, the v04 PDF and the v6 card jpg.

(b) THE OTHER FILES OF THE DIFF
- **Content sheets.** In docs/content only one line changed: the Origin REQ quote of TX4 in app-texts.md. It now equals the whole of line 171 minus "- " (checked by sheet.py check 0 and by script).
  - No "Arnaud:" line, "History:" line, Text, Shown line or question wording changed.
  - The Q24 quote (app-texts.md:353, the old sentence) was kept on purpose, as check 17 allows.
  - No block carries an ok, and docs/content/VALIDATIONS.md does not exist.
- **App texts.** No ARB file changed. No text the user sees changed. The lib changes are comments only, in runs_repository.dart, run_texts.dart and cell_age_warnings.dart. The run_texts.dart comment now cites line 145 instead of 179, as the W1 section of the map asks.
- **Tests: matches.** The test strings now equal REQUIREMENTS.md, checked by script:
  - chk10 in test/completion/outcomes_test.dart and _chk10 in integration_test/outcomes_test.dart equal line 171.
  - endOfLife (warning_dates_test), _endOfLife (home_cells_test) and _endOfLife (cell_age_words_on_data_test) are substrings of line 179.
  - The regexes `when the (?<who>cells) are nearing` match.
- **Reading: matches.**
  - requirements-reading.json: the quotes of CHK-10, CHK-19, PRE-02 and PRE-07d equal the new lines.
  - PRE-46 is new and quotes the W12 sentence.
  - The recorded sha256 09d9645e… equals `sha256sum REQUIREMENTS.md`.
  - requirements-reading.md, rendered again into the scratch folder, is identical to the committed file.
  - The coverage file adds PRE-46 to MC; tools/step5-plan/generate.py has a new table entry for it.

(c) PROPOSED-SENTENCES.md, ONE LINE PER ENTRY
Every quote of his words under "Your words" was checked by script: each one is a whole "Arnaud:" answer of the file. Every quoted REQUIREMENTS line was found in REQUIREMENTS.md. No entry is WIDER THAN ASKED, MISQUOTE or UNSOURCED. All corrections of check-of-the-readings.md are applied.

- W13 (R1, line 11, optional): OK. It covers a test build only, as the check reads R1.
- W14 (U9, line 11): OK.
- W15 (U13 "a" and U14 "yes", line 11): OK.
- W16 (U11, line 34): OK. "both, starting 2026, yes for the Apache header".
- W17 (R3, line 37, optional): OK. It is the check's narrow wording word for word ("that reminder only"), and gives no figure in feet.
- W18 (U2, line 39): OK.
- W19 (F6, line 76, optional): OK. "the diver never sees it" is the option of the question he chose.
- W20 (R6, line 84): OK. It is the check's narrow wording word for word (the Sidewinder millivolts in air only).
- W21 (F18, line 90, optional): OK.
- W22 (R17, line 92): OK. It is his words; there is no switch for what the screen shows.
- W23 (R15, line 92, optional): OK.
- W24 (F1, line 96, optional): OK. It is the check's narrow wording word for word (FX CCR only).
- W25 (F24, line 101, optional): OK.
- W26 (F21, Fields, optional): OK. The entry says that "with no warning" comes from the question.
- W27 (U3, Fields): OK. His first sentence only; the extra decimals are left to FU9.
- W28 (F22, lines 114 and 116, optional): OK.
- W29 (F19, line 121): OK.
- W30 (R9, line 138): OK. "(orange)" comes from line 89.
- W31 (R11 (b), lines 139 to 142): OK. Equal levels are left to FU4.
- W32 (R11 (c)): OK.
- W33 (R10, O2 cells): OK. It uses the check's narrow wording ("none of the cells"); the case of some cells is left to FU3; "(red)" comes from line 89.
- W34 (R18, line 169): OK. Top bound of 24 hours and "off" only; no smallest delay.
- W35 (the question after Q15, line 172): OK. Its second part only; the third part is left to FU8.
- W36 (R16, line 173): OK. An abort before any reading only; the rest is left to FU7.
- W37 (F10, line 223, optional): OK.
- W38 (F23, optional): OK.
- "Wait for a follow-up": OK. It lists R14/FU1, R4/FU2, R10/FU3, R11 (a)/FU4, R12/FU5, F14/FU6, R16/FU7, after-Q15/FU8 and U3/FU9. None of these is proposed as a sentence.
- Completeness: every sentence the four maps propose is in the file, or is in the wait list.
- Order: the entries follow the order of the lines of REQUIREMENTS.md.

(d) NOTES OF (c)
None of the notes rewords his answer. Each says "Answered on 2026-12-23: see questions-for-arnaud.md", sometimes with a fact about a changed line or a follow-up:
- requirements-findings.md: R1 to R6, W1 to W4, and the table rows C6, D2, D5, G2, G14 and G16.
- checklist-format.md: the two places that said F9 is open.
- check-of-the-readings line 37 confirms that R1 is among the labels answered today.

SCRIPTS
- `timeout 300 python3 -I -B tools/content/sheet.py check docs/content/app-texts.md`: exit 0. Output: 6 info lines of check 17 (Q2, Q3, Q4, Q11, Q14, Q24), no error.
- Same command on sidewinder.md: exit 0, info only (check 12, and check 17 for Q9).
- Same command on cell-types.md: exit 0, info only (check 36 for Q2/F14 and Q3/F19).
- `sheet.py view`, written into the scratch folder, for app-texts, sidewinder and cell-types: each is identical to the file in docs/step-7/views/.
- `python3 -I -B tools/requirements-reading/reading.py check docs/step-7/requirements-reading.json`: 370 rows (same 201, reworded 4, corrected 10, changed 6, new 149), "result: OK", exit 0.
- `reading.py render` into the scratch folder: identical to docs/step-7/requirements-reading.md.
- Script comparisons of the old and new REQUIREMENTS.md, the W8/W12 backtick text, the test constants and the "Your words" quotes: all as reported above.
- Not run: tools/step5-plan/generate.py, because it writes into the repository. Whether requirements-coverage.md equals what it generates is checked by eye only (the diff is consistent: 370 rows, MC 85). tools/check.sh was not run, as instructed.

SHOULD BE CORRECTED (LATER)
1. docs/content/app-texts.md TX4, Shown line (line 44): it still ends "line 171 of REQUIREMENTS.md still says that one click completes: asked in W8 of the general list". That is now false. It is a Shown text, so a content drafter must change it.
2. docs/step-7/rules.md line 1095 still quotes the old L179 ("…when the galvanic cells are nearing…"). The writer of rules.md should update it.
3. test/rules/sidewinder_places_test.dart lines 22 to 24 say "No sentence of REQUIREMENTS.md says this place yet: the test names no requirement." W12 made that stale, and no test names PRE-46 yet. The map of the sheets (W12 (e)) asks for both.
4. The 33 ARB descriptions that quote the old L179 sentence ("galvanic cells are nearing"), for the texts wave: lib/l10n/app_en.arb (13), app_fr.arb (5), app_es.arb (5), app_de.arb (5), app_pl.arb (5).
5. docs/step-7/requirements-findings.md:
   - Line 3 still says "Arnaud has not answered any of it yet".
   - The status column of row D5 still says "Open".
   - Rows G31 (R3) and G36 (R2) of section 7 have no "answered" note.
   - The note of 2026-12-23 counts W3 as "answered", but his words were "I don't understand…". The W3 item itself says correctly that D117 (a) closed it.
6. REQUIREMENTS.md lines 204, 211 and 256 still need work:
   - Line 204 counts 4 lists and names 3.
   - Lines 211 ("the two documents differ") and 256 wait for the rEvo sheet (D117 (b)).
7. proposed-sentences.md W22: the "Where" line says "End of a timer:" stays the bold title, yet the sentence itself also begins with "End of a timer:". Make clear that the title is not doubled before the entry is sent to him.

NOT CHECKED
- tools/step5-plan/generate.py: not run, see above.
- Section 4 of requirements-findings.md (S1 to S22): I did not check every row for points answered today.
- What rules.md beyond line 1095 still calls open: not searched exhaustively.

QUESTIONS FOR ARNAUD
None. The entries leave no new diving content open beyond FU1 to FU9, which he already has.

Scratch folder /home/arnaud/.claude/jobs/1e84495a/tmp/dc-answers-t4 deleted. No file of the repository was written.
