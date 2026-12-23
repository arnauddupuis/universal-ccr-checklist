<!-- Saved by the main session on 2026-12-23 from the result of a read-only mapper of the run wf_d48481fa-6e6, whole. It is a map, not a decision: the check of its readings is check-of-the-readings.md, and decision D117 says what is built from it. -->

# Map of Arnaud's answers of 2026-12-23: the content sheets and the sentences of REQUIREMENTS.md

Read-only map; no file was changed, no scratch folder was created. All paths are under `/home/arnaud/Code/universal-ccr-checklist/`. "Q file" is `docs/step-7/questions-for-arnaud.md`, unchanged since `3043f2b`. The advisor tool was not called (`docs/HANDOFF.md` lines 37 and 146).

**Short answer for this family:** nothing here holds M5, M6, M7 or the wave of the texts.
- Five sentences of REQUIREMENTS.md can be written from his words: W8, W12, W1, W2 and the line 210 half of W4.
- Ten general answers (F1, F6, F10, F11, F12, F18, F21, F22, F23, F24) need no code change. F22 changes two rows of the Sidewinder sheet.
- W3 does not settle by its letter, but nothing waits for it.
- F16, F17 and the note R32 are still empty; they hold only the sheets of the other units and the acceptance of the Sidewinder list.

The gates were read with `python3 -I tools/gate.py`. M0, M2, M3 and M4 have 0 not proven. M5 lacks CHK-32, M6 lacks FIELD-43, M7 lacks CHK-47; none of the three belongs to a label of this map.

---

## F1. Sub-steps

1. **Question** (Q file line 146): "The FX CCR form prints lettered sub-steps under a step ("A. Change to .19 Setpoint" under step 3), and only the step has a tick box on paper. In the application, does each sub-step get its own tick, or do you tick only the step?"
2. **His words** (line 148): `let's follow the FX form and put a tick only on the step`
3. **Verdict: SETTLES.**
   - Narrowest reading: a printed sub-step gets no tick of its own; the tick is on its step, as the FX CCR form prints it.
   - Not covered: whether the letters "A.", "B." stay in the text, and how the two bullets nested under sub-item D of FX CCR S1.11 are shown (`docs/step-1/templates/fx-ccr.md` lines 201, 485). Both belong to the FX CCR sheet.
   - Not covered: a sub-step of a list a diver creates himself (M8).
4. **What stands today.**
   - REQUIREMENTS.md line 96: "They are shown under their step." Line 98 ("Every step is a tick") speaks of steps.
   - `docs/content/FORMAT.md` line 678 still says "Whether a sub-step has its own tick is not decided" and carries both outcomes (`Step: none`, or `mandatory`/`optional`); line 62 gives it as an example of a general question.
   - No decision pre-decided it. D86 (a) built both outcomes in the run screen.
   - `docs/step-7/rules.md` section 10 has a sub-step with tick `none` (line 1428).
   - Code: `lib/ui/run/run_rows.dart`, `lib/rules/completion.dart`. Tests: `test/ui/run/sub_steps_test.dart` (FIELD-16; line 526 holds "a sub-step without a tick of its own").
   - The Sidewinder sheet has no sub-step row.
   - Real sub-items exist only in the FX CCR (13 items), rEvo v04 S3.15 (a reminder list) and the Symbios "If not diving now:" (a note by line 97).
5. **What changes.**
   - (a) REQUIREMENTS.md: nothing is required. Proposed sentence, if the main session wants the rule there, after line 96's last sentence: `Only the step has a tick: a sub-step does not get its own tick, as on the FX CCR form.`
   - (b) Sheets: none today. On the FX CCR sheet every lettered sub-step is `Kind: sub-step`, `Step: none`, origin `ANSWER GENERAL F1`, with no question.
   - (c) FORMAT.md lines 62 and 678: say it is decided by F1.
   - (d) Code: NOTHING CHANGES.
   - (e) Tests: none.
   - (f) FIELD-16 (M5) is already proven.
6. **Size:** small. **Same files:** FORMAT.md is also touched by F6, F18, F21, F22, F23, F24.

## F6. The label of a field

1. **Question** (line 134): "REQUIREMENTS.md says every field has "a label to identify it". Is the label a text that the diver reads, for example "Ext." beside a voltage or the name of a battery on a chart, which you then validate on the sheet? Or an internal name that the diver never sees?"
2. **His words** (line 136): `the label is internal (for us to idenitfy the field)`
3. **Verdict: SETTLES.**
   - Narrowest reading: the "label to identify it" of REQUIREMENTS.md line 76 is an internal name, for us; it is not a text he validates.
   - Not covered: whether a text printed beside a blank ("Ext.") is shown to the diver. That is a printed text of its form, written on its row and validated there.
   - Not covered: the name a battery shows on a chart. That is the `Name` of a Battery block, with its own `Arnaud:` line (`docs/content/sidewinder.md`, "Battery B1").
4. **What stands today.**
   - REQUIREMENTS.md lines 74 to 78; requirement FIELD-01 (M2, proven).
   - The internal name already exists: the permanent identifier (`sidewinder.V14`; FORMAT.md line 187).
   - FORMAT.md line 577 uses the word `Label` for another thing: "the text the diver reads beside the field".
   - Sidewinder sheet: Q18 (line 1164, `Waits for: F6`) was answered "none". Every `Label V<n>` is `none` except V20 "Mixtures" (line 461, PROPOSED) and the four printed column titles.
   - Test: `test/data/format/format_decoder_test.dart` line 183 proves FIELD-01 partly through `value.label`, the displayed text.
5. **What changes.**
   - (a) REQUIREMENTS.md: nothing required. Proposed sentence, placed so that no line number moves (the W7 precedent): `The label is internal, for us to identify the field: the diver never sees it.`
   - (b) Sheets: nothing. Q18 now counts as answered through its general question too.
   - (c) FORMAT.md line 577: one sentence saying that the `Label` key is a displayed text, not the label of line 76.
   - (d) Code: NOTHING CHANGES.
   - (e) Optional: the FIELD-01 test asserts the identifier as what identifies the field and says so in its comment.
   - (f) FIELD-01 stays proven.
6. **Size:** small. **Same files:** FORMAT.md (F1, F18, F21 to F24).

## F10. Our version of a checklist

1. **Question** (line 178): "Proposed: a whole number (1, 2, 3…) that goes up by one each time a validated checklist changes, a corrected word included. Do you agree?"
2. **His words** (line 180): `agreed`
3. **Verdict: SETTLES.**
   - Narrowest reading: he agrees to exactly the proposal.
   - Not covered: where the version is shown (line 223 already says the "About" or "Info" tab); the version of the two sheets without lists.
4. **What stands today.**
   - REQUIREMENTS.md line 223 (PRE-22a in MC; PRE-22b in M7, proven by `test/ui/about/about_screen_test.dart`).
   - FORMAT.md lines 368 and 898 already say it. `tools/content/sheet.py` check 43 refuses a lowered version and an unchanged version on a changed sealed sheet.
   - `docs/content/sidewinder.md` line 169: `Version: 1`.
   - His answer AGREES with what was built (D87 (c): the version is a whole number).
5. **What changes.** NOTHING CHANGES: the tools already do this (FORMAT.md 368 and 898; sheet.py check 43). Optional proposed sentence for line 223: `A version is a whole number (1, 2, 3…) that goes up by one each time a validated checklist changes, a corrected word included.`
6. **Size:** none. **Same files:** none.

## F11. The general values

1. **Question** (line 182): "REQUIREMENTS.md gives values that belong to no unit: "60 seconds for the negative check, as a maximum, and 3 minutes for the positive check", "after 6 hours by default", "1 month before the limit", "the 28 of that month". Proposed: they are listed in one part of the cell types sheet and you validate them there, line by line, like the rest. Do you agree?"
2. **His words** (line 184): `agreed`
3. **Verdict: SETTLES.**
   - Narrowest reading: he agrees to where and how he validates them.
   - Not covered: the values themselves. Every General rule block still has an empty `Arnaud:` line.
4. **What stands today.** REQUIREMENTS.md lines 91, 169, 179 and 135. `docs/content/cell-types.md`, "General rules", lines 149 to 243: GR1 (60 s, maximum), GR2 (3 min), GR3 (6 h), GR4 (1 month), GR6 (28) and the levels GR5, GR7 to GR13, each with a REQ origin. `test/rules/shipped_levels_test.dart` asserts the shipped values (M3).
5. **What changes.** NOTHING CHANGES: the sheet already has that part. What R18 changes for GR3 belongs to another map.
6. **Size:** none. **Same files:** `cell-types.md` is written by the cell family (F14, F19, its Q1 to Q4).

## F12. An "ok" in the chat

1. **Question** (line 130): "When you write in the chat "R1 to R20 ok" about a content sheet, may the main session record it on those rows as your validation, with the date? Or does only an "ok" that you type in the file count?"
2. **His words** (line 132): `yes !`
3. **Verdict: SETTLES** (the first of two alternatives).
   - Narrowest reading: an "ok" he writes in the chat for rows he names, a range included, may be recorded by the main session on those rows, with the date.
   - Not covered: an "ok" that names no block.
   - Not covered: a block that still holds a `? (Qn)` (FORMAT.md line 196 refuses it).
   - Not covered: the validation of a whole sheet, which "is said, never inferred" (FORMAT.md line 850).
   - Not covered: any "ok" he gave before today. The answer makes nothing valid backwards.
4. **What stands today.** FORMAT.md lines 193 and 197 already give the form `- Arnaud: ok (chat, 2026-12-08)`, copied by the main session only. sheet.py line 2112 reads it. No block of any sheet is accepted today (0 `ok` lines in the three sheets; no `docs/content/VALIDATIONS.md`). D115 (c) (6) plans that he validates the texts by ranges in the chat: his answer AGREES.
5. **What changes.** NOTHING CHANGES in tools or code. It allows the texts wave and the row validation of the sheets to proceed by chat.
6. **Size:** none. **Same files:** none.

## F18. The marks of the paper forms

1. **Question** (line 158): "The rEvo form marks some items with `**` and square brackets, the O2ptima form prints `***` around a line, the FX CCR prints bullets. Does the diver see these marks in the application, or only the text without them?"
2. **His words** (line 160): `only the text without the marks`
3. **Verdict: SETTLES.**
   - Narrowest reading: the `**`, the square brackets, the `***` and the bullets are not shown; the words stay.
   - Not covered: how the diver is told that an item depends on hardware. That is the `Hardware` line and its presentation; line 90 says "We need to be able to represent them".
   - Not covered: the letters of the FX CCR sub-steps, and the italics of the rEvo form (`docs/step-1/templates/revo-v04.md` line 698).
4. **What stands today.** REQUIREMENTS.md line 90 and Glossary line 246 give the meaning of the rEvo marks. FORMAT.md "Hardware" (lines 656 to 668) carries that meaning; "Text and source" (line 459) writes a changed text as `changed` with `Printed` and `Why`. The Sidewinder forms have none of these marks. No decision, no code.
5. **What changes.**
   - (a) REQUIREMENTS.md: nothing required. Proposed: ``The marks of the paper forms (the `**` and square brackets of the rEvo form, the `***` of the O2ptima form, the bullets of the FX CCR) are not shown: the diver sees only the text without the marks.``
   - (b) Sheets: none today. On the rEvo, O2ptima and FX CCR sheets such a row is `Source: changed`, with its `Printed` line and a `Why` whose origin is `ANSWER GENERAL F18`.
   - (c) FORMAT.md: one sentence under "Text and source".
   - (d), (e) Code and tests: none.
   - (f) FIELD-36 and the MC rows of those units, when drafted.
6. **Size:** small. **Same files:** FORMAT.md.

## F21. A printed state with no number

1. **Question** (line 162): "Some forms print a state to check and no number: "the cylinder is full", "it maintains full pressure", "stable". Is such a step only words to confirm with the tick, with no warning? Or do you give a limit for some of them, sheet by sheet? (On the Sidewinder sheet this is Q34.)"
2. **His words** (line 164): `confirm with a tick`
3. **Verdict: SETTLES** (the first alternative).
   - Narrowest reading: such a step is words to confirm with the tick; he gives no limit for it.
   - His three words do not repeat "with no warning". It follows only from the alternative he did not take.
   - Not covered: a step marked failed still raises its level (line 86).
   - Not covered: a printed limit with a number and no blank (line 208 adds a field).
4. **What stands today.** Sidewinder Q34 (line 1289) was answered "a". Rows R35, R37, R40, R41, R45 have `Limit: none`; rules.md line 1301 says "printed limits kept as texts to confirm". FORMAT.md line 621 has the form (`Limit: none` with its origin). His answer AGREES with the sheet.
5. **What changes.**
   - (a) REQUIREMENTS.md: nothing required. Proposed: `A step that prints a state to check and no number ("the cylinder is full", "it maintains full pressure", "stable") is only words to confirm with the tick, with no warning.` The last three words are the question's; his yes to the sentence would close them.
   - (b) Sidewinder: nothing. Other units: `Limit: none`, origin `ANSWER GENERAL F21`, no question.
   - (c) FORMAT.md line 621: name the origin.
   - (d), (e) Code and tests: NOTHING CHANGES. The rules judge nothing where the file has no limit (rules.md R1); `test/rules/shipped_files_run_test.dart` holds it on the real file.
6. **Size:** small. **Same files:** FORMAT.md.

## F22. Printed words that tell the diver to compute

1. **Question** (line 166): "Some forms tell the diver to fill a column that the application computes itself: Protec "fill in column 1 and 2 of Linearity Worksheet" (column 2 is computed), FX CCR "Expected in O2 (divide measured air values by .21)". Are these words kept as printed, or changed so that they no longer ask the diver to compute?"
2. **His words** (line 168): `change so that they no longer ask the diver to compute`
3. **Verdict: SETTLES** the rule; he gave no new words.
   - Narrowest reading: printed words that tell the diver to fill a column the application computes are changed so that they no longer ask him to compute.
   - Not covered: the new words. They are a proposal he accepts row by row.
   - R42 of the Sidewinder ("Fill column 3 and 4": column 4 is computed, REQUIREMENTS.md line 115) is in the class the question describes, but is not one of its two examples. It is changed only through his `ok` on that row.
4. **What stands today.** THIS ANSWER CHANGES THE SIDEWINDER SHEET; it did not match it.
   - `docs/content/sidewinder.md` R11 (line 334): "Turn on computer, note millivolts and fill in column 1 and 2 of Linearity Worksheet".
   - R42 (line 847): "… Calibrate if necessary. Fill column 3 and 4 of Linearity worksheet".
   - Both keep the printed words with the spelling corrected, under the REQ origin "The style is that of Protec, and when both documents have the same step the Protec words are kept." (line 207).
   - REQUIREMENTS.md lines 113 and 115 say columns 2 and 4 are "(Computed by the application.)".
   - The package on his phone shows the printed words. No decision.
5. **What changes.**
   - (a) REQUIREMENTS.md: nothing required. Proposed: `Printed words that tell the diver to fill a column that the application computes itself are changed so that they no longer ask the diver to compute.`
   - (b) `sidewinder.md` R11 and R42: a content-drafter proposes the words. `Text` changes, `Why` gains the origins `ANSWER GENERAL F22` and `PROPOSED`, the `Printed` lines stay. Their `Arnaud:` lines are empty, so nothing moves to `History`. He accepts on R11 and R42.
   - (c) FORMAT.md: one sentence under "Text and source". `docs/step-7/views/sidewinder.view.md` is regenerated.
   - (d) No code in `lib/`. `assets/checklists/sidewinder.json` is regenerated by `tools/content/generate.py`. `test/data/format/kept/sidewinder.json` never changes (`kept_files_test.dart`).
   - (e) The whole check, for the tests that read the shipped file (`test/rules/sidewinder_places_test.dart` finds rows by their words).
   - (f) PRE-32 and the MC rows of the Sidewinder.
6. **Size:** small, one content round with a domain check. **Same files:** `sidewinder.md` is also touched by W12 (origin on R34) and by any other answer that changes a Sidewinder row. One writer at a time.

## F23. Logos and page numbers

1. **Question** (line 170): "The forms print a logo ("PROTEC DIVE CENTERS") and page numbers ("53", "54"). Are they left out of the application, on every unit? (On the Sidewinder sheet this is Q39.)"
2. **His words** (line 172): `yes: left out of the application on every unit`
3. **Verdict: SETTLES.**
   - Narrowest reading: logos and page numbers are left out, on every unit.
   - Not covered: any other printed thing that is not a step (footers, titles, the KISS "INITIALS" column, warnings). Each stays a block of its sheet with its own question.
4. **What stands today.** Sidewinder Q39 (line 1325) was answered "Yes"; N4, N5, N6 are `Kept: no` with origin `ANSWER Q39` (lines 1016 to 1033). FORMAT.md line 708: "a drafter never drops a source item on its own". AGREES.
5. **What changes.**
   - (a) REQUIREMENTS.md: nothing required. Proposed: `The logos and the page numbers that the forms print are left out of the application, on every unit.`
   - (b) Sidewinder: nothing. Other units: the N block of a logo or a page number is `Kept: no`, origin `ANSWER GENERAL F23`, with no question.
   - (c) FORMAT.md, "Source items that are not a row".
   - (d), (e) Code and tests: none.
6. **Size:** small. **Same files:** FORMAT.md.

## F24. "Dive Location" and "Dive Buddy"

1. **Question** (line 174): "REQUIREMENTS.md says that they "are optional fields that any checklist can have." Does every pre-configured checklist get both fields, also when its form prints neither? (On the Sidewinder sheet this is Q5.)"
2. **His words** (line 176): `yes (as optional fields)`
3. **Verdict: SETTLES.**
   - Narrowest reading: every pre-configured checklist gets both fields, as optional fields, also when its form prints neither.
   - Not covered: their place in each header. The Sidewinder asked it as Q40.
   - Not covered: reminder lists (line 100: text only).
   - Not covered: checklists created by a diver.
4. **What stands today.** REQUIREMENTS.md line 101 (FIELD-22, M5, proven by `test/ui/run/run_screen_test.dart` and `test/data/repositories/runs_repository_test.dart`). Sidewinder: R3 "Dive Location:" (line 196) and R7 "Dive Buddy:" (line 257, `Source: new`, origin `ANSWER Q5`). FORMAT.md line 450 has `Field: location` and `Field: buddy`. AGREES.
5. **What changes.**
   - (a) REQUIREMENTS.md: nothing required. Proposed, after the sentence of line 101: `Every pre-configured checklist gets both, as optional fields, also when its form prints neither.`
   - (b) Sidewinder: nothing. Every list of kind `checklist` of the other units gets the two header rows, origin `ANSWER GENERAL F24`, `Source: new` where the form prints none.
   - (c) FORMAT.md line 450.
   - (d) Code: NOTHING CHANGES.
   - (e) Optional: a check in `tools/content/sheet.py` that a `checklist` list has both header rows.
6. **Size:** small. **Same files:** FORMAT.md; `tools/content/sheet.py` if the check is added (Task 0 of the texts wave writes that tool now).

---

## W1 to W4. Four sentences of REQUIREMENTS.md

1. **Question** (lines 326 to 331): "They are stale or unclear; requirements-findings.md, section 3, quotes each with the reason. They are your text: say for each whether you change it."
   - "W1: "the galvanic cells are nearing their end of life", while the warning applies to the three age limits, solid state included."
   - "W2: "The O2ptima CM has 3 checklists in `input_data`", while a fourth one, the Post Dive Checklist, is named further down."
   - "W3: "A value outside the range printed by a checklist is a warning." You confirmed that printed upper limits apply; no sentence names the upper side."
   - "W4: "the 2 rEvo documents" and "the two documents differ", while there are three. This one waits for the rEvo sheet."
2. **His words** (line 333, one line for the four): `W1) "the cells are nearing their end of life". W2) change the 3 to 4... W3) I don't understand: outside the upper limit is still outside the range, is it not? W4) The correct 2 and put 3 instead...`

### W1

3. **Verdict: SETTLES.** He gave the words.
   - Narrowest reading: in line 179, "the galvanic cells are nearing their end of life" becomes "the cells are nearing their end of life".
   - Not covered: the words the APPLICATION shows for each of the three limits.
4. **What stands today.**
   - REQUIREMENTS.md line 179 (CHK-19, M4, a gate that is met and re-checked by `tools/check.sh`).
   - D100 (c) (1) (`docs/step-7/decisions.md` line 108) used the word "galvanic" of this line as one of four sources to say "end of life" only of a galvanic cell from its installation date, and "Nearing an age limit" otherwise (round K13).
   - The same four sources are in `lib/widgets/cell_age/cell_age_warnings.dart` lines 196 to 210.
   - His answer does not overrule D100 (c), which is about the application's words, but it removes one of its four sources. The other three stand (lines 145, 147, 151).
5. **What changes.**
   - (a) Line 179. The sentence to write, his words in place of the quoted ones: `We need to display a warning when the cells are nearing their end of life.`
   - Live files that quote the old sentence character for character:
     - `docs/step-7/requirements-reading.json` lines 2131 and 2133 (CHK-19), with the generated `docs/step-7/requirements-reading.md` line 326 and `docs/step-5/requirements-coverage.md` line 166;
     - `docs/step-7/rules.md` line 1095;
     - `test/cells/warning_dates_test.dart` line 43 (form `L179: "…"`, checked by `expectQuoted` in `test/rules/support/trial.dart` line 840: it fails at once);
     - `test/startup/home_cells_test.dart` line 41;
     - `test/ui/cells/cell_age_words_on_data_test.dart` lines 14 and 60;
     - `test/widgets/cell_age/cell_age_warnings_test.dart` line 336;
     - `lib/widgets/cell_age/cell_age_warnings.dart` lines 200 and 201 (a comment);
     - the `description` fields of `lib/l10n/app_en.arb` (13 lines) and of the fr, es, de and pl files (5 lines each), and the generated `lib/l10n/app_localizations.dart` (2).
   - No content sheet quotes it (0 hits in `docs/content/`).
   - Historic and not to change: `docs/step-5/research/requirements-trace.md` lines 227 and 401, `docs/step-7/reviews/…`, `tools/workflows/…`, `requirements-findings.md` line 135 (it gets a note "answered").
   - (d) Code: comments only. The comments that give line 179 as a source of the split must stop citing it.
   - (e) The four tests: the quote.
   - (f) CHK-19 stays proven only if the tests change in the same commit.
6. **Size:** small, inside the one REQUIREMENTS round. **Same files:** the ARB files (every round that adds a key writes them), REQUIREMENTS.md and the reading (W2, W4, W8, W12).

### W2

3. **Verdict: SETTLES**, with a consequence to tell him.
   - The sentence W2 quotes holds one "3": "The O2ptima CM has 3 checklists in `input_data`" becomes "… has 4 checklists in `input_data`".
   - Which number in which sentence is unambiguous.
   - Not covered, and to be guarded in the brief: the second "3" of the same line, "All 3 ship with the O2ptima CM", MUST NOT change. `requirements-findings.md` line 146 says "The three lists that ship are right", and line 222 says post-dive checklists are not in the first version.
   - The list after the colon will name three of the four; he did not say to add the fourth name.
4. **What stands today.** Line 204 (PRE-02 and PRE-25, MC). `input_data/checklists_templates/` holds three O2ptima PDF files, and `O2ptima-Survival-Pre-Flight-Checklist.pdf` holds two lists (`requirements-findings.md` line 145): four lists. No decision.
5. **What changes.**
   - (a) Line 204, first sentence, the literal result of his words: ``The O2ptima CM has 4 checklists in `input_data`: the assembly checklist, the "Survival Checklist" and the "Preflight Checklist".`` The rest of the line is unchanged.
   - Quoters: `requirements-reading.json` line 2620 (first quote of PRE-02; line 2621 quotes "All 3 ship" and stays). No sheet, no test, no code.
   - (c) `requirements-findings.md` W2: a note.
   - (d), (e) None.
6. **Size:** small. **Same files:** REQUIREMENTS.md and the reading.

### W3

3. **Verdict: DOES NOT SETTLE** by its letter: "I don't understand", then a question back.
   - His words kept as a fact he gave: "outside the upper limit is still outside the range".
   - Nothing is built on more than that.
4. **What stands today.** NOTHING WAITS for it.
   - The reason W3 was raised (`requirements-findings.md` line 154: "A test of M3 must cite a sentence") is gone: the gate of M3 is met.
   - CELL-09 ("A value outside the range printed by a checklist is a warning.", line 143) is proven on the high side by `test/rules/r01_bound_test.dart` line 104 (row R1.7: a value above a high bound is a warning) and `test/rules/r03_levels_test.dart` line 102 (R3.10: "above the printed range").
   - rules.md R1 (line 447 and after) judges a high side like a low side. No open point O1 to O15 names it.
   - Since W3 was written, line 127 (his yes to W11, after his "Rule a" to F25; FORMAT.md line 77) says how a printed limit is read, and line 207 names high sides for the Sidewinder.
5. **What changes.** NOTHING CHANGES: the application already warns above a printed upper limit, which is what his words say. No sentence is proposed.
6. **Size:** none. To be told to him, not asked (see "For the main session to decide", 3).

### W4

3. **Verdict: PARTLY.**
   - Answered: line 210, "the 2 rEvo documents" becomes "the 3 rEvo documents" (the only digit 2 that W4 quotes).
   - Not answered: line 211, "the two documents differ (">1.25V/3.30V" and "INT > 1.4V or 3.4V")". His words name the digit, not the word "two".
   - "The three documents differ" would also be a new domain claim that no source supports yet: the v0.6 card has no transcription (`requirements-findings.md` line 308), and `docs/step-3/evidence/revo.md` says of it "the figures 1.25V and 3.30V are no longer on that line" (quoted at `requirements-findings.md` line 326).
   - Not covered: line 256 ("there are now three rEvo documents in `input_data`, although this file still says two"); which of the three documents are sources; whether 1.4 V and 3.4 V stand (S18 of the rEvo sheet, `requirements-findings.md` line 323).
4. **What stands today.** Lines 210, 211, 256 (PRE-07d, PRE-08, OPEN-07, all MC). The question itself says "This one waits for the rEvo sheet." No decision.
5. **What changes.**
   - (a) Line 210 only: ``and the value validation, taken from the 3 rEvo documents of `input_data`.``
   - Quoters: `requirements-reading.json` lines 2700 and 2702 (PRE-07d: its text says "(open: … see OPEN-07)" and is reworded), the generated `requirements-reading.md` line 391 and `requirements-coverage.md` line 401. No sheet, no test, no code.
   - Lines 211 and 256 are NOT touched. Line 256 stays true while line 211 says "two".
   - (c) `requirements-findings.md` W4 and S18: a note.
6. **Size:** small. **Same files:** REQUIREMENTS.md and the reading.

---

## W8. Line 171 and the two touches

1. **Question** (line 225): "Line 171 says of the big button: "When the user clicks it, we mark the checklist as completed." Your yes to Q24 of the sheet of the application's texts gives two touches: the first opens the final confirmation, the second completes. Proposed, in place of that sentence: `A first touch on it opens the final confirmation; a second touch marks the checklist as completed.` Yes, or your words?"
2. **His words** (line 227): `yes`
3. **Verdict: SETTLES.**
   - He said yes to an exact sentence.
   - Not covered: anything else about the final confirmation (the points "After Q24" of Part 3 stay open).
4. **What stands today.**
   - REQUIREMENTS.md line 171 still holds the old sentence (CHK-10, M7).
   - The application already has the two touches: `lib/ui/run_closing/complete_button.dart`, `lib/ui/run_closing/confirmation_screen.dart` lines 30 and 182.
   - Tests: `test/completion/outcomes_test.dart` lines 460 and 508, `test/ui/run_closing/complete_button_test.dart`, `integration_test/outcomes_test.dart` lines 1072 and 1386.
   - `docs/content/app-texts.md` TX4 (line 42) ends with "line 171 of REQUIREMENTS.md still says that one click completes: asked in W8".
   - HANDOFF line 225: "TX4 for W8".
5. **What changes.**
   - (a) Line 171: the sentence "When the user clicks it, we mark the checklist as completed." is replaced by `A first touch on it opens the final confirmation; a second touch marks the checklist as completed.`
   - Everything that quotes the old sentence character for character:
     - `docs/content/app-texts.md` line 40 (origin REQ of TX4, which quotes the whole line: `check` fails until it follows);
     - `app-texts.md` line 337 (a `Quote` of the answered question Q24: it stays; sheet.py lines 1538 to 1543 only print a note for an answered question);
     - `docs/step-7/views/app-texts.view.md` line 12 (generated);
     - `docs/step-7/requirements-reading.json` line 2052 (CHK-10; its text "when the user clicks it, the checklist is marked completed" is reworded), with the generated `requirements-reading.md` line 304 and `requirements-coverage.md` line 245;
     - `test/completion/outcomes_test.dart` lines 64 to 69 (`chk10`, used at 426 and 460);
     - `integration_test/outcomes_test.dart` lines 99 to 104 (`_chk10`, read against the file at line 1355);
     - `lib/data/repositories/runs_repository.dart` lines 250 and 251 (a comment).
   - Historic, not to change: `docs/step-5/plan.md` line 479, `docs/step-5/research/requirements-trace.md` line 218, `docs/step-7/reviews/m5/map-m7.md` line 31, Q file lines 199 and 225.
   - `tools/gate.py` quotes nothing: it reads the coverage table.
   - (b) `app-texts.md` TX4: the REQ origin (line 40) and the end of the `Shown` line (line 42). Its `Arnaud:` line is empty.
   - (d) No behaviour. (e) The two quotes.
   - (f) CHK-10 (M7) stays proven; TX4 no longer waits.
6. **Size:** small. **Same files:** `app-texts.md` (Task 0 on the branch `app-texts-task-0`, then the assembly of the texts wave), REQUIREMENTS.md and the reading (W1, W2, W4, W12).

## W12. The place of the breathing hose test

1. **Question** (lines 256 to 262): "On 2026-12-09, testing the first build, you wrote: "in the sidewinder checklist, step 25 should actually be just after step 22 (mushroom valve check verify gas circulation and breathing hose negative check verify that they are air tight)". The sheet follows (row R34 right after row R33). REQUIREMENTS.md, line 207, says that the KISS order leads and names the steps that are at another place. Proposed, added right after "and the mouthpiece and mushroom valve check, among the assembly steps.": `On the Sidewinder, the breathing hose positive and negative pressure test comes right after the mouthpiece and mushroom valve check.` … Yes, or your words?"
   - The question also carries a note, "Reworded on 2026-12-09 after the domain check of the change…": the remark on what each check verifies was left out, and "If you want that remark in REQUIREMENTS.md, say it in your words."
2. **His words** (line 264): `yes`
3. **Verdict: SETTLES.**
   - Yes to the exact sentence.
   - Not covered: his remark on what each check verifies. He did not put it in his words, so it does not enter REQUIREMENTS.md.
   - Not covered: the note R32 (below).
4. **What stands today.**
   - Line 207 does not have the sentence yet.
   - D75 (b) (decisions.md line 83): "Until his yes, the place of R34 rests on his answer Q47 alone". AGREES.
   - Sheet: R34 (line 688) is right after R33, `Place: moved`, origin `ANSWER Q47`.
   - `test/rules/sidewinder_places_test.dart` line 170 holds the place and "names no requirement" (lines 22 to 24).
5. **What changes.**
   - (a) Line 207: `On the Sidewinder, the breathing hose positive and negative pressure test comes right after the mouthpiece and mushroom valve check.` is inserted right after "…among the assembly steps." No line is added.
   - No live quote spans that place (only REQUIREMENTS.md and a historic review hold "among the assembly steps. The Protec"). So no existing quote breaks: PRE-44 at `sidewinder_places_test.dart` line 15 and the REQ origins of the sheet still match.
   - The reading: one new row, the next number of its family after PRE-45, in MC like PRE-44, with its line in the table `NEW` of `tools/step5-plan/generate.py`.
   - (b) Optional: R34 gains the REQ origin on its `Place` line.
   - (e) `sidewinder_places_test.dart`: the test of line 170 names the new requirement and quotes the sentence; the comment of lines 22 to 24 is rewritten.
   - (f) The new MC row is proven at once.
6. **Size:** small. **Same files:** REQUIREMENTS.md and the reading (W1, W2, W4, W8); `sidewinder.md` (F22).

---

## Still EMPTY

### F16. A printed blank with no rule (line 150, `Arnaud:` at 152 empty)

- **Question:** "A form prints a blank to fill, for example a cylinder pressure or a gas content, and no sentence of yours says whether it must be filled. Is writing the value required to complete the checklist, or optional? One rule for all such blanks, or row by row? (Decided already: sensor millivolts are required; a value beside a limit to confirm is optional.)"
- **What waits:** only the general rule for the units not drafted (item S1 of `requirements-findings.md` line 201).
- **Sidewinder:** decided row by row by his answers on the sheet: Q10 (line 1103, `Waits for: F16`): "Optional: R4, R5, R6, R16, R22, R23. The others are mandatory."; then Q41 to Q44.
- **Is anything held?** Nothing of M5, M6, M7 or the texts.
- **Without it:** each new sheet writes `? (Qn)` on such a value with `Waits for: F16` (FORMAT.md lines 64 to 67); the row can be answered on its sheet; the sheet cannot be sealed while a `? (Qn)` is left.

### F17. "Keep going" on a printed minimum (line 154, `Arnaud:` at 156 empty)

- **Question:** "A form prints a minimum, for example "for at least 5 minutes" or "(30 seconds min)". When the timer reaches it, may the diver let it run on? (Decided already: on a maximum, no.)"
- **What waits:** the general rule for the other units (item S4, `requirements-findings.md` line 219).
- **Sidewinder:** decided. Q28 (line 1246, `Waits for: F17`) "Yes", so R46 is `5 min, minimum, keep going yes` (line 951). R37 is `default, keep going yes` by default P30 of the plan (line 897). R35 is `60 s, maximum, keep going no` (line 759).
- **Is anything held?** Nothing of M5 to M7. An open "keep going" is already handled by the rules (rules.md line 1300).
- **Limit of his Q28 answer:** it covers that row only.

### The note R32 (line 47, `Arnaud:` at 49 empty)

- **Question:** "the note R32 of the Sidewinder sheet (the sentence of the KISS checklist "This pre-dive check should be done after your unit has been assembled…") kept its place when the breathing hose test moved, and so now comes after that test. Do you want it moved too?"
- **What waits:** the place of one note (sheet line 729; today after R31 and before R35).
- **Is anything held?** No milestone, and not the seal: it is not a question block of the sheet. It is decided at the latest when he accepts the order of the list L1; the `Arnaud:` line of a list accepts "the order of its rows" (FORMAT.md line 209).

---

## Table

| Label | Verdict | Code | REQUIREMENTS.md | Size | Files |
|---|---|---|---|---|---|
| F1 | SETTLES | no | no (optional sentence) | small | FORMAT.md 62, 678; later the FX CCR sheet |
| F6 | SETTLES | no | no (optional sentence) | small | FORMAT.md 577; optional `format_decoder_test.dart` 183 |
| F10 | SETTLES | no | no (optional sentence) | none | none |
| F11 | SETTLES | no | no | none | none |
| F12 | SETTLES | no | no | none | none |
| F18 | SETTLES | no | no (optional sentence) | small | FORMAT.md; later the rEvo, O2ptima, FX CCR sheets |
| F21 | SETTLES | no | no (optional sentence) | small | FORMAT.md 621 |
| F22 | SETTLES (rule; words to propose) | no (shipped file regenerated) | no (optional sentence) | small | `sidewinder.md` R11, R42; `assets/checklists/sidewinder.json`; the view |
| F23 | SETTLES | no | no (optional sentence) | small | FORMAT.md |
| F24 | SETTLES | no | no (optional sentence) | small | FORMAT.md 450; optional `tools/content/sheet.py` |
| W1 | SETTLES | comments and quotes only | yes, line 179 | small | REQUIREMENTS.md; the reading; rules.md 1095; 4 tests; `cell_age_warnings.dart`; ARB descriptions |
| W2 | SETTLES | no | yes, line 204 (first "3" only) | small | REQUIREMENTS.md; the reading |
| W3 | DOES NOT SETTLE (nothing waits) | no | no | none | none |
| W4 | PARTLY | no | yes, line 210; 211 and 256 wait | small | REQUIREMENTS.md; the reading |
| W8 | SETTLES | comment and quotes only | yes, line 171 | small | REQUIREMENTS.md; the reading; `app-texts.md` 40, 42 and its view; 2 tests; `runs_repository.dart` 250 |
| W12 | SETTLES | test only | yes, line 207 | small | REQUIREMENTS.md; the reading; `generate.py` NEW; `sidewinder_places_test.dart`; optional `sidewinder.md` R34 |
| F16 | EMPTY | no | no | none | none |
| F17 | EMPTY | no | no | none | none |
| R32 | EMPTY | no | no | none | none |

## For the main session to decide

1. **One REQUIREMENTS round for W8, W12, W1, W2 and line 210 of W4.**
   - One worktree, ONE commit with the whole check, after Task 0 is merged and with no other worktree cut meanwhile (HANDOFF line 283: "put all of it in ONE commit… because `main` fails its check until it is whole").
   - The pattern is `tools/workflows/w11-requirements.js` (a documenter, then a domain-checker).
   - The brief must say: the two sentences of W8 and W12 are copied by script from between the backticks of the Q file; on line 204 only the first "3" changes and "All 3 ship" stays; lines 211 and 256 are not touched; `wc -l REQUIREMENTS.md` is the same before and after.
   - Recommended: yes, as one round.
2. **W1 and decision D100 (c) (1).**
   - Recommended: keep the words of K13 in this round (no text of the application changes inside a round on wording), and rewrite the comments and test reasons so that they cite lines 145, 147 and 151 only.
   - Put in the map of the texts wave that line 179 now says "the cells", with "the three age limits", so he sees the cell-age texts with that in mind when he validates them.
   - Not a question for him: he validates those texts on the sheet.
3. **W3.** Recommended: close it without asking. Tell him in one line that nothing changes: the application already warns above a printed upper limit, as he says.
4. **W2.** Recommended: write it, and show him the resulting line in the closing message (told, not asked): it now counts four and names three.
5. **W4.** Recommended: line 210 now; lines 211 and 256 with the rEvo sheet (S18), after the v0.6 card is transcribed.
6. **The ARB descriptions that quote line 179** (33 lines in five files). No test checks them. Change them in the REQUIREMENTS round only if no other branch writes the ARB files then; otherwise leave them to the texts wave, which rewrites those blocks.
7. **The eight general answers as sentences of REQUIREMENTS.md** (F1, F6, F10, F18, F21, F22, F23, F24; each proposed above).
   - None is needed to continue: a sheet cites `ANSWER GENERAL F<n>` (FORMAT.md lines 72 to 75).
   - Recommended: one batch, one yes, sent with the first sheet of another unit, as W9 and W10 were. Not now.
8. **FORMAT.md**, one documenter, one commit: lines 62 and 678 (F1), 577 (F6), 621 (F21), 450 (F24), "Text and source" (F18, F22), "Source items that are not a row" (F23). Also check that `docs/step-7/checklist-format.md` says nothing that became stale.
9. **F22 on the Sidewinder:** one content round on R11 and R42 (content-drafter, domain-checker), his `ok` on the two rows. A new package is not needed for it alone.
10. **F12:** a range in the chat is recorded only for blocks without a `? (Qn)`; an "ok" that names no block is not recorded.
11. **HANDOFF names a decision D117 that `docs/step-7/decisions.md` does not hold** (its last row is D116).

## Questions for Arnaud

His answers in this family leave no new diving question. Three points he was already asked are still empty. They are listed as they stand, not reworded; none holds M5 to M7.

- **F16:** on the units other than the Sidewinder, must a printed blank that no rule covers (a cylinder pressure, a gas content) be filled to complete the checklist? One rule for all, or row by row? Needed when the next unit sheet is drafted.
- **F17:** on the units other than the Sidewinder, when a timer reaches a printed minimum ("for at least 5 minutes"), may the diver let it run on? Needed when the next unit sheet is drafted.
- **The note R32** of the Sidewinder ("This pre-dive check should be done after your unit has been assembled…") now comes after the breathing hose test: move it too? Decided at the latest when he accepts the order of the list.

Not asked again: **W3** (the application already does what his words say; nothing waits). The second half of **W4** is S18 of the rEvo sheet, already listed there.

### Critical Files for Implementation

- /home/arnaud/Code/universal-ccr-checklist/REQUIREMENTS.md (lines 171, 179, 204, 207, 210)
- /home/arnaud/Code/universal-ccr-checklist/docs/step-7/requirements-reading.json (CHK-10, CHK-19, PRE-02, PRE-07d, one new PRE row; then the generated files)
- /home/arnaud/Code/universal-ccr-checklist/docs/content/FORMAT.md (lines 62, 450, 577, 621, 678)
- /home/arnaud/Code/universal-ccr-checklist/docs/content/sidewinder.md (R11, R42, R34)
- /home/arnaud/Code/universal-ccr-checklist/docs/content/app-texts.md (TX4, lines 40 and 42)
