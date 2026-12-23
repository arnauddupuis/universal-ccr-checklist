# Answers of 2026-12-23, round 1: build:requirements

Saved by the main session on 2026-12-23 from the result of the run wf_56b4d465-14e, whole. branch: answers-t4-requirements. end_commit: e832e19. final_check_exit: 0. stopped: False. arb_keys_added: [].

---

The five REQUIREMENTS.md changes are made in one commit, 42d48cb. tools/check.sh exits 0 on it and on the last commit, e832e19. The tree is clean.

STATEMENTS OF THE BRIEF OR THE MAPS THAT THE FILES PROVED FALSE
1. Brief, (c): "the rows of W1 to W4, W8, W12, R5, R6" of requirements-findings.md. That file has no W8 and no W12. They exist only in questions-for-arnaud.md. I added notes to what the file does hold: R1 to R6 and W1 to W4.
2. Map of the sheets, F22 (and the check repeats it): "REQUIREMENTS.md lines 113 and 115 say columns 2 and 4 are (Computed by the application.)". The words are on lines 114 and 116. Entry W28 of proposed-sentences.md cites 114 and 116.
3. Map of the run family, F9: it says rules.md O6 (line 1274) should change. O6 is about hardware that is not decided, not about F9. The main session should check which line of rules.md is meant.
4. Map of the sheets, W1, list of live quotes: it misses two tests that read the old words through a pattern, `read(endOfLife, r'when the (?<who>galvanic) cells are nearing')`. They are test/cells/warning_dates_test.dart:337 and test/reminders/cell_reminders_shipped_test.dart:215. Both would have failed. Both now read `when the (?<who>cells) are nearing`. The tests still check a galvanic cell. This is a change of an assertion, so it is to be checked by the reviewer.
5. Map line numbers for checklist-format.md: the second F9 place is line 806, not 805.

FIRST tools/check.sh (98d5492, before any edit): PASS, exit=0. The last lines were "02:43... integration_test/timer_background_test.dart: (tearDownAll)", "All tests passed!", "PASS".
tools/check.sh ON 42d48cb (the REQUIREMENTS commit alone): PASS, exit=0.
tools/check.sh ON THE LAST COMMIT, e832e19, clean tree: "All tests passed!", "PASS", exit=0.

Worktree: /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_56b4d465-14e-4. Branch: answers-t4-requirements.
Commits:
- 42d48cb: REQUIREMENTS.md, five changes, plus the reading, the coverage and every quote that follows.
- 6764aca: proposed-sentences.md.
- 0bf7e9d: requirements-findings.md notes.
- e832e19: checklist-format.md, F9.
git status --short: empty.

GIT_OPTIONAL_LOCKS=0 git diff 98d5492 HEAD -- REQUIREMENTS.md. Five changed lines, none added or removed; wc -l is 257 before and after. W12's sentence is on the existing line 207, not on a line of its own. The five -/+ pairs, in the order of the diff:
- Line 171: "...(need I remind you that your life depends on it)?". When the user clicks it, we mark the checklist as completed." becomes "...depends on it)?". A first touch on it opens the final confirmation; a second touch marks the checklist as completed." The sentence is copied by script from between the backticks of W8. His words: "yes".
- Line 179: "We need to display a warning when the galvanic cells are nearing their end of life." becomes "We need to display a warning when the cells are nearing their end of life." The rest of the line is unchanged. His words (W1): "the cells are nearing their end of life". They replace exactly the words that W1 quoted.
- Line 204: "The O2ptima CM has 3 checklists in `input_data`:..." becomes "The O2ptima CM has 4 checklists in `input_data`:...". "All 3 ship with the O2ptima CM" is unchanged. Section 3, W2 of requirements-findings.md confirms that this "3" is the one asked about. His words: "change the 3 to 4..."
- Line 207: "...and the mouthpiece and mushroom valve check, among the assembly steps." is followed by the inserted " On the Sidewinder, the breathing hose positive and negative pressure test comes right after the mouthpiece and mushroom valve check.", then " The Protec assembly steps go..." as before. The sentence is copied by script from between the backticks of W12. His words: "yes".
- Line 210: "and the value validation, taken from the 2 rEvo documents of `input_data`." becomes "...taken from the 3 rEvo documents of `input_data`." Lines 211 and 256 are not touched. His words: "The correct 2 and put 3 instead..."

FILES THAT FOLLOWED A CHANGED SENTENCE, with the number of quotes changed
- docs/step-7/requirements-reading.json: 5 rows.
  - CHK-10: quote and text; status "changed".
  - CHK-19: quote and text; status "changed".
  - PRE-02: first quote only; status "reworded", because what ships did not change.
  - PRE-07d: quote and text; status "changed".
  - PRE-46: new row for W12.
  - Stamped. reading.py check: 370 rows, OK.
- tools/step5-plan/generate.py: one line in the table NEW, `new('MC', 'PRE', 46)`, with its comment.
- Regenerated: docs/step-7/requirements-reading.md and docs/step-5/requirements-coverage.md. question-map and the worksheet did not change.
- docs/content/app-texts.md: 1 quote, the REQ origin of TX4. The quote of Q24, an answered question, stays; sheet.py check 17 gives an info only. All three sheets check at exit 0. The content tool tests: 477 OK.
- docs/step-7/views/app-texts.view.md: regenerated. The views of the other two sheets were regenerated too, and nothing in them changed.
- test/completion/outcomes_test.dart: 1 quote (chk10).
- integration_test/outcomes_test.dart: 1 quote (_chk10).
- test/cells/warning_dates_test.dart: 1 quote (endOfLife) and 1 pattern.
- test/reminders/cell_reminders_shipped_test.dart: 1 pattern.
- test/startup/home_cells_test.dart: 1 quote.
- test/ui/cells/cell_age_words_on_data_test.dart: 1 quote in the reason string, and the header comment no longer cites line 179 as a source of D100 (c).
- test/widgets/cell_age/cell_age_warnings_test.dart: comment, the line 179 citation removed.
- lib/widgets/cell_age/cell_age_warnings.dart: comment, the line 179 citation removed. The sources of D100 (c) (1) are now lines 145, 147 and 151, as point 2 of the map asks.
- lib/ui/run/run_texts.dart: comment; it now cites line 145 instead of "line 179 speaks of the end of life of the galvanic cells only".
- lib/data/repositories/runs_repository.dart: comment; it quotes the new line 171.
- No text of the application and no ARB file changed.

PROPOSED-SENTENCES.MD (docs/step-7/reviews/answers-2026-12-23/proposed-sentences.md)
- W13 (line 11, R1, optional): `A build may go to the testers, or to my own phone, with a disclaimer text that I have not validated yet.`
- W14 (line 11, U9): `When the text of the disclaimer changes, it is shown again, also to a diver who ticked "Do not show anymore".`
- W15 (line 11, U13 and U14): `When Android has stopped the application, or has closed only its screen, the application starts again from its first screen when the diver comes back: the disclaimer is then shown again if "Do not show anymore" was not ticked.`
- W16 (line 34, U11): `The copyright notice appears on the "About" screen and in a NOTICE file, with the year starting at 2026. Every source file gets the Apache header.`
- W17 (line 37, R3, narrow, optional): `With the Imperial setting, the reminder "a bubble check before 3 m" is shown in feet.`
- W18 (line 39, U2): `The time of a checklist is written on 24 hours, with no seconds, in every language, English included: for example "14:05".`
- W19 (line 76, F6, optional; no place given): `The label is internal, for us to identify the field: the diver never sees it.`
- W20 (line 84, R6, narrow): `On the Sidewinder, while the millivolts in air are empty, the diver can tick the steps after them and fill the millivolts later.`
- W21 (line 90, F18, optional): `The marks of the paper forms (the ** and square brackets of the rEvo form, the *** of the O2ptima form, the bullets of the FX CCR) are not shown: the diver sees only the text without the marks.`
- W22 (line 92, R17, replaces the first sentence): `End of a timer: the application shows it, vibrates and plays a sound. In the settings the diver can turn off either the sound or the vibration; both cannot be off at the same time (both can be on).`
- W23 (line 92, R15, optional): `When a timer is left running, the application is left for a long time and "keep going" is chosen on the way back, the whole time since the start is the time held.`
- W24 (line 96, F1, narrow, optional): `On the FX CCR, the lettered sub-steps have no tick of their own: only the step has a tick, as on the form.`
- W25 (line 101, F24, optional): `Every pre-configured checklist gets both, as optional fields, also when its form prints neither.`
- W26 (Fields, F21, optional; no place given): `A step that prints a state to check and no number ("the cylinder is full", "it maintains full pressure", "stable") is only words to confirm with the tick, with no warning.`
- W27 (Fields, U3, the first sentence of his answer only; no place given): `A number typed with something around it (a space, as in " 10.2", or a unit, as in "52 mV") is refused and a message is shown.`
- W28 (lines 114 and 116, F22, optional; no place given): `Printed words that tell the diver to fill a column that the application computes itself are changed so that they no longer ask the diver to compute.`
- W29 (line 121, F19): `The other values that the application computes, for example the "/ .21" column of the worksheet, are shown the same way: 2 decimals, cut.`
- W30 (line 138, R9): `On a unit of another model than the Symbios, the solid state sensor is offered; when one is entered, the application warns: it is a warning (orange).`
- W31 (after lines 139 to 142, R11 (b)): `A diver may not set the levels of one reading out of order, for example a warning below 8 mV while the critical level is below 9 mV.`
- W32 (after W31, R11 (c)): `The age limits are counted in whole months or whole years.`
- W33 (O2 cells, R10, narrow; no place given): `When none of the cells of a unit are entered, the application warns that cells of the unit are not entered: it is a critical warning (red).` The check wrote only the start and the end of this wording, with "..." between them. The words in the middle are the map's.
- W34 (line 169, R18, top bound and "off" only): `The delay is a setting: the diver can set it up to 24 hours, and can turn the offer off altogether (it is his or her responsibility).`
- W35 (line 172, the question after Q15, second part): `The date that is compared is the one written on the paper: it has priority.`
- W36 (line 173, R16, an abort before any reading only): `A checklist aborted before any reading is typed still records the warning for the age of a cell that the screen showed.`
- W37 (line 223, F10, optional): `A version is a whole number (1, 2, 3…) that goes up by one each time a validated checklist changes, a corrected word included.`
- W38 (no line, F23, optional): `The logos and the page numbers that the forms print are left out of the application, on every unit.`
Each entry quotes his words exactly, with the label, checked by script against the "Arnaud:" lines. Each sentence was checked by script against the maps or the check; W33 was assembled as said above.

WHAT WAITS FOR A FOLLOW-UP (listed at the end of the file)
- R14: FU1. I held it back because whether "the dates" includes the installation date is FU1.
- R4: FU2.
- R10, a unit with some of its cells entered: FU3.
- R11 (a) and equal levels: FU4.
- R12, the whole sentence: FU5 asks about the air side.
- F14 (a) and (b): FU6.
- R16, an abort after some readings: FU7.
- The question after Q15, third part: FU8.
- U3, the extra decimals: FU9.

THE 33 ARB DESCRIPTIONS LEFT (they quote "the galvanic cells are nearing their end of life", line 179)
- app_en.arb, 13: cellAgeNearingInstallation, cellAgeNearingInstallationNoDate, cellAgeNearingNoLimit, cellAgeNearingLimitInstallation, cellAgeNearingLimitManufacture, cellAgeNearingLimitInstallationNoDate, cellAgeNearingLimitManufactureNoDate, cellAgeNearingLimitNoLimit, reminderChannelDescription, reminderTitle, reminderNearingInstallation, reminderPermissionText, settingsRemindersText.
- app_fr.arb, app_es.arb, app_de.arb and app_pl.arb, 5 each: cellAgeNearingLimitInstallation, cellAgeNearingLimitManufacture, cellAgeNearingLimitInstallationNoDate, cellAgeNearingLimitManufactureNoDate, cellAgeNearingLimitNoLimit.

WHAT SHOULD CHANGE IN docs/step-7/rules.md (not touched by me)
- Line 1095: the quote of line 179 ("the galvanic cells" becomes "the cells").
- The F9 point: see point 3 at the top.
- F19: O1 (line 1269), O4 (line 1272) and the "? (Q3)" row of section 8 (line 1292).
- R16 (after T3 builds it): R7 "The rule", 2.4.1 (line 215) and the rows of R7.
- R12, section 8 Sidewinder paragraph: waits for FU5.
- F14, O2 and O8: wait for FU6.
- R11 (b): R7 rule 9, the editor.

WHAT I DID NOT DO
- I touched no "Arnaud:" or "History:" line, no ARB file, and none of questions-for-arnaud.md, HANDOFF.md, decisions.md, FORMAT.md or rules.md.
- I left two stale statements because the brief allows the quote only. They are for the main session:
  - The Shown line of TX4 in app-texts.md still ends "line 171 of REQUIREMENTS.md still says that one click completes: asked in W8 of the general list".
  - Two test names still say that W8 is open: test/completion/outcomes_test.dart ("W8 (line 171 still says one click) is open" and "W8 is open (line 171 still says one click)") and integration_test/outcomes_test.dart ("present behaviour, not decided (W8), line 171 still says one click").
- checklist-format.md line 806 still lists F8 as open beside F9. D117 (a) closes F8; I changed only F9, as the brief says.
- I planted no faults. The scratch folder (one file copied for a dry run) is deleted. The content tool's own unit tests write temporary files under /tmp by design.
- The advisor was not called.

Questions for Arnaud: none.
