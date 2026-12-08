## Domain check of task S, the run screen (trip build, wave 2). Verdict: merge

### What I checked
- **Worktree:** /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_e836e29a-cad-2
- **Commit:** HEAD is `3d1bb4b`. The diff is `7ea7905..3d1bb4b`: 30 files. `git status` was clean before and after my work.
- **Read:** REQUIREMENTS.md in full; docs/step-7/views/sidewinder.view.md; D60 to D64 in docs/step-7/decisions.md; "FOR THE NEXT TASKS" in wave-1-round-2-report-z.md (the S, P and G parts); section 5 of trip-build-plan.md; E.5 of map-m5.md; TX8 and Q7 in docs/content/app-texts.md; docs/step-7/chat-2026-12-05-app-texts.md; W9 in questions-for-arnaud.md; lib/ui/run/run_rows.dart, run_fields.dart and run_texts.dart; the tests that name requirements.
- **Items checked, 101 + 48 + 3 + 22 + 1:**
  - (1) all 101 "run*" keys, in 5 languages;
  - (2) all 48 rows of the shipped Sidewinder list;
  - (3) 3 fallbacks;
  - (4) 22 requirement quotes in test titles;
  - (5) 1 draft-notice point.
- **Status of the sheet:** docs/content/sidewinder.md is a DRAFT. docs/content/VALIDATIONS.md does not exist, and every "Arnaud" cell of the view is empty. So "matches the sheet" below means the draft sheet, not a validated source. The trip build runs on drafts by D60 (d).

### Scripts and probes (each command run from the worktree folder above)
1. `python3 -I -B tools/content/sheet.py check docs/content/sidewinder.md`: **exit 0**. Output is info lines only: check 12 found M1 to M10 in the claims; check 17 says one sentence quoted in answered Q9 is not in REQUIREMENTS.md.
2. **Screen probe, my own test, not in the worktree:** /tmp/claude-1000/s/999080772659/scratchpad/dc-trip-s/probe_test.dart
   - Command: `flutter test <that file>`. **Exit 0.** Log: /tmp/claude-1000/s/999080772659/scratchpad/dc-trip-s/probe.log
   - It pumps the run screen on `shippedSidewinderView()`, which is built from the generated assets/checklists/sidewinder.json. It dumps every Text and Semantics label row by row.
   - Limit: that view is built by the test fixture, not by the runs repository (wave 3), and it has no worksheets and no application texts.
3. `python3 -I -B /tmp/claude-1000/s/999080772659/scratchpad/dc-trip-s/cmp.py docs/step-7/views/sidewinder.view.md …/probe.log`
   - Output: `order sheet == screen: True 48 48`, `differences: 0`.
   - Each row's first text, with the number and "Reminder:" stripped, equals the sheet text with `{Vn}` replaced by `____`.
4. `python3 -I -B /tmp/claude-1000/s/999080772659/scratchpad/dc-trip-s/quotes.py`: finds each test quote in REQUIREMENTS.md and each ID in requirements-reading.md (results under item 4).
5. Inline Python over the five .arb files:
   - no key missing;
   - placeholders: 0 differences;
   - numbers: 0 differences;
   - every fr/es/de/pl description starts "Draft, not validated by Arnaud".

### Totals
- **Confirmed:**
  - 101 keys (1);
  - 48 rows (2), with the limits listed under item 2;
  - 2 fallbacks (3);
  - 21 quotes (4);
  - point (5) for a run in progress.
- **Differs:**
  - runCellNone against REQ L170;
  - CHK-27 claimed as proven against REQ L169;
  - the FIELD-32 quote (capital letter);
  - point (5) for a closed run.
- **Not sourced (no diving claim; new wording, drafts):** the label "Value" on values whose label is "none", and the line "As printed: for at least 5 minutes" at R46.

### (1) The keys "run*" of lib/l10n/app_en.arb
- **All 101 are drafts**, "Draft, not validated by Arnaud: new wording. Kind (a|b)", in en, and with the translation-draft marks in fr, es, de and pl. **Confirmed.**
- **No key states a diving, cell or limit fact without a source.** Checked:
  - runWarningSolidStateZero: REQ L151, "When a solid state sensor reads 0 mV in air, it is a critical warning"
  - runWarningTimedTestStopped: REQ L92
  - runWarningFailedStep, runAnswerFailed, runAnswerSkipped, runState*: REQ L86
  - runReminder*: REQ L100
  - runRequired, runMissing: REQ L84
  - runOptional: REQ L101
  - runCellAgeNoDate: REQ L135
  - runTimerKeepGoingNotOffered: REQ L91, "Where a duration is a maximum, the possibility to keep going is not offered."
  - runClosedCompleted: L175; runClosedAborted: L173
  - runUnit m/ft/kg/lb: REQ L37 (W9 (a) answered yes, questions-for-arnaud.md L195)
  - runNotANumber: D61 (b)
  - runDateRefused, runCellSeveral: D61 (a)
  - runUnreadableInProgress: D63 (c)
  - runWarningAtLeast: D37 (c)
  - runWarningNotJudgedAtClosing: D36 (2)
  - runSubStepNotSupported, runCannotBeTyped: D61 (k)
  - runTimerYourself: plan §5, cut 6
  - runWarningAbove / AtOrAbove / Below / AtOrBelow: REQ L127 (">" or "<" leaves the number itself outside the limit)
- **One exception, runCellNone:** "Cell {position}: no cell is installed at this position on the date of the checklist, so nothing can be entered for it." **Differs.** REQ L170: "If no cell is recorded for that date, the value is recorded and the cells are created on demand". D61 (k) cuts "cells created for a run dated in the past" and asks that the cut be "said on the screen where it would be". The sentence gives "no cell installed" as the reason nothing can be entered, instead of saying that this version cannot do it.
- **Translations:**
  - Placeholders and numbers are equal in all 101 × 4 strings (by script).
  - By eye for fr, es and de: same meaning, nothing added.
  - Polish uses "Cela" for a cell in 9 keys: runCellValue, runCellNone, runCellSeveral, runCellTakesNoValue, runCellAge, runCellAgeNotCounted, runCellAgeNoDate, runReasonNoCell, runDateRefused. Every earlier Polish key uses "Ogniwo" (homeCellLine "Ogniwo {position} · {type}", reminderTitle, and others). Remarks below; I cannot judge the Polish beyond that.

### (2) What the screen shows for each row of the shipped list (probe; by script for the texts, by eye for the rest)
- **Order and count:** 48 rows, in the sheet's order, including R33 before R30, R37 after R51, and R32 at its place. Progress reads "0 / 34", which is the 34 steps of the sheet. **Confirmed against the draft sheet.**
- **Step texts:** all as the sheet prints them, with "____" for an empty placeholder. No row text is typed in lib/: grep found no KISS, Sidewinder, 1.25, mV or bar literal outside comments. **Confirmed.**
- **Ticks:** a box on each of the 34 steps; none on R47, R48 (reminders) or on the notes R32, R36, R49, R50, R51. "(optional step)" on exactly R15, R16, R17, R22, R23 and R46, as the sheet says. R46 optional also matches REQ L93. **Confirmed.**
- **Notes under their step:** R50 under R11, R36 under R35, R51 under R42, each indented 24 dp. **Confirmed.**
  - R50 matches REQ L207 ("9 to 13 mV in air").
  - R51 matches REQ L207 ("35 to 60 mV in oxygen").
  - R36 matches REQ L219 ("the application shows that sentence").
- **Reminders:** "35. Reminder: Double check…" and "36. Reminder: Once in the water…", with no box. Matches REQ L100. The numbers 35 and 36 come from the fixture builder, not from the repository.
- **Units and "required":**
  - R4 m, Optional: REQ L37 and sheet
  - R5 bar, Optional: REQ L37 ("PO2 is always in bar")
  - R6 no unit, Optional: sheet
  - R13 % Required
  - R14 Required
  - R15 Required
  - R16 Optional
  - R17 "Mixtures", Required
  - R18 h, Optional
  - R20 V, Optional: REQ L102 and L205 ("recording the measured voltage is optional")
  - R23 %, Optional
  - R24 kg, Required: REQ L37
  - R40 bar, Required: REQ L37
  - R41 bar, Required: REQ L37
  - All match the draft sheet.
  - A placeholder unit printed by the text itself ("{V18} bar", "{V8}% O2", "{V12} hours") is not doubled. R9 shows the depth "12 m" (run_fields_test.dart L341). **Confirmed.**
- **Timers:**
  - R35: "Duration of the test: at most 60 s." and "The test does not go on after this duration." Matches REQ L219.
  - R37: "at least 3 min" and "may go on after". The 3 minutes match REQ L219. "At least" agrees with REQ L92 ("if the time defined by the checklist is not reached, it is a critical warning"). "May keep going" comes from the draft sheet only.
  - R46: "As printed: for at least 5 minutes", then "at least 5 min" and "may go on". The 5 min matches REQ L93; the rest comes from the draft sheet.
- **R20 limit:** "At or below 1.25 V." Matches REQ L127 and the sheet ("warning when at or below 1.25 V").
- **R10 cell ages:** one line per cell (the probe showed only the no-date case). Matches the sheet R10 and D61 (f).
- **Not shown by any shipped-list test:**
  - the worksheet at R11 and R42: columns MV, / .21, Actual and %, and the limits "critical when above 13 mV" and "warning when above 60 mV";
  - the application texts of a row.
  - Only INVENTED fixtures test the worksheet fallback (run_fields_test.dart L593): a dash per cell, ONE line "{column}: Not decided yet (question …)", nothing for a missing reading, a ShownNumber as given. That agrees with D64 (a) and the contract of S.
  - **Not checked against the sheet.**
- **The shipped-list test itself** (run_screen_test.dart L806) asserts only: the number of rows, a box exactly on the steps, and that a blank placeholder exists. It does not assert the texts, the notes, the units or "required". My probe covers those.

### (3) Where the build cannot do something
- **Sub-step:** "This version of the application cannot tick a sub-step: it is shown as text." True per D61 (k). REQ L96 ("shown under their step") holds, since a child is indented. The Sidewinder has no sub-step. **Confirmed.**
- **R22:** "Value", then "This value cannot be entered in this version of the application: the free notes can hold it." Matches D61 (k) and plan §5 ("R22 V15 hours and minutes … the diver can use the free notes"). There is no question to name. **Confirmed.**
- **A unit not decided:** "Unit not decided yet (question {question})", under the field. It names the question (D61 (c)). The shipped R24 now follows the setting, since W9 (a) was answered. **Confirmed.**
- **Timer fallback:** "No timer is shown here in this version: time the test yourself." Plan §5, cut 6 says: "no time held recorded. The rules then raise nothing (D39 (1)). Say this on the row." **Differs, in part:** the row does not say that no time held is recorded, nor that a stopped test raises nothing (REQ L92).

### (4) Requirements named by tests (quotes found by script; IDs as in requirements-reading.md)
Each quote below is found word for word, except FIELD-32:
- PLAT-08 and PLAT-09: L36 (run_screen_guidelines_test L127, L171)
- PLAT-10: L36 (run_screen_test L701, L716, L731)
- CHK-07: L167, "the part of the screen" (run_fields_test L74)
- FIELD-19: L99, "the part" (L276)
- FIELD-14: L94, "the part" (L300)
- CHK-19: L179, "the part during the checklist" (L570)
- FIELD-37: L86 (run_screen_test L39)
- FIELD-38: L86 (L106)
- FIELD-33: L86 (L138)
- FIELD-34: L86 (L170)
- FIELD-18: L98 (L199)
- FIELD-17: L97 (L256)
- FIELD-55: L100 (L279)
- FIELD-22: L101 (L343)
- FIELD-15: L95 (L363)
- CHK-08: L167 (L381)
- CHK-06: L167 (L437)
- CHK-26: L169 (L672)

Two items differ:
- **FIELD-32** (run_screen_test L125): **differs, by one letter.** The test quotes "A step that failed…", while L86 reads "a step that failed gets a "failed" mark, which is recorded." It is correctly limited to "the part of the screen".
- **CHK-27** (L617), "it reopens where it was left", found at L169. **Differs on the part proven.** The test uses `MemoryRunPlaces`, which is process memory. After a kill, which a "long pause" on a phone can be, the screen opens at the first step not answered (the implementer's report, point 2). The title does not say "within the process", and gate.py counts CHK-27 as proven.

### (5) The draft notice
- **His words:** "Q7. … b) no. c) yes. d) yes." (chat-2026-12-05-app-texts.md L51). TX8 in docs/content/app-texts.md L75: "not at the top of a checklist of that unit while it runs (Q7)".
- **Run in progress:** no `DraftNotice` on the run screen (run_screen_test L495 asserts it), and the probe shows none. **Confirmed.**
- **Closed run on this same screen:** **differs, or is open.** The same TX8 line says it is shown "on its past checklists (Q7), also when one past checklist is opened (Q22)". TX7 (app-texts.md L66) is shown "also when one aborted checklist is opened (Q22)". The run screen draws a closed run read-only with no DraftNotice. For an aborted run it shows "This checklist was aborted: it can no longer be changed." instead of TX7 "Aborted / Do not dive".

### Must be corrected
None.

### Should be corrected
1. **runCellNone, in all five languages.** Say that this version cannot record a value for a position with no cell at that date (D61 (k); REQ L170 says the value is recorded and the cells are created on demand). Do not give "no cell is installed" as the reason.
2. **CHK-27.**
   - Rename the test to "the part of the screen, within the life of the process".
   - Do not count CHK-27 as proven in gate.py until the settings key the implementer asks for (`run.lastChangedRow`) is in.
3. **The timer fallback.** Add the line plan §5, cut 6 asks for: no time held is recorded and the timer raises no warning in this version. Otherwise the diver may think REQ L92 is applied. Needed only if P's part does not ship.
4. **The closed state of the run screen.**
   - Either show TX8 on a unit not validated, and TX7 on an aborted run (Q7 d, Q22 a and b),
   - or make sure, in task C, that a closed run is never shown on this screen as "a past checklist opened".
   - This is a choice of position for the main session (Q7: "I'll leave the decision to you").
5. **Polish:** "Cela" becomes "Ogniwo" in the 9 keys listed under item 1, as in every earlier Polish key.
6. **The FIELD-32 quote:** "A step" becomes "a step", word for word with L86.

### Remarks
- **"Value" labels.** A value whose sheet label is "none" is labelled "Value" (new wording). On the headers R4, R5 and R6, a screen reader hears "Value, m, Optional" without "Planned Depth:".
- **"Required" on an optional step.** R15, an optional step, says "Required" under V10. REQ L84 needs it only when the step is ticked. The arb description says so, but the screen does not.
- **R46 repeats itself.** The line "As printed: for at least 5 minutes" repeats the step's own text (that is the contract's use of `printedDurations`).
- **Question names in the worksheet line.** The line under the worksheet names "question Q3" (the cell types sheet), and the Sidewinder sheet has a Q3 of its own. Wave 3 should check how R writes the name of that question.
- **Translation details:**
  - fr: "Sauté" (answer) and "Sautée" (state) differ in gender.
  - de: runWarningSolidStateZero says "an Luft"; a native reader would expect "an der Luft".
  - pl: "Zaliczony" and "Niezaliczony" for passed and failed. I cannot judge these.
- **Untested on the shipped list:** the worksheet and the application texts are not drawn on the shipped list by any test. Wave 3 (the real repository) and the wave-4 domain-checker must check R11 and R42 against W1 of the sheet.

### Not checked
- The real runs repository's view of the Sidewinder (absent until wave 3).
- The worksheet drawn on the shipped data.
- The application texts (`shows`) on the run screen.
- Whether the generated json is fresh against the sheet. My comparison of texts went through the json and the view.md, and both agree.
- The integration test on a device.
- tools/check.sh, as the brief says.

### Questions for Arnaud
none

### Verdict
merge
