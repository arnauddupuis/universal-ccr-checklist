# His answers of 2026-12-25 (FU1 to FU11, "all yes" to W13 to W38): the check of the readings

2026-12-25. One `domain-checker`, started by the main session with the Agent tool, reading the main checkout at `63275db`. It changed no file. The rule applied is decision D117 (a): an answer covers exactly the question that was asked, with his words as typed, and nothing wider. The report as the agent gave it. "Q-file" means `docs/step-7/questions-for-arnaud.md`; "REQ" means `REQUIREMENTS.md`.

Script run: `python3 -I -B tools/content/sheet.py check docs/content/cell-types.md`: exit 0, one line: `cell-types.md:272: info: check 36 [Q2]: F14 is answered: write its answer in place of "? (Q2)" with the origin "ANSWER GENERAL F14"`. That info line is misleading. F14 (b), "no (it shoud be 5 years to remain consistent)", is what FU6 was asked to settle, so the answer to use is FU6. See FU6 below.

## FU1

1. Asked: Q-file line 55. It follows R2 (line 324; answer at 326: "The date in the application is a mistake (my unit was built by kiss in June 2025, my cells are in since then)") and R14 (line 19; answer at 21: "Type the info with pre-filled data from the installed cells.").
2. His words, line 57: "yes"
3. Settled: a cell that the application creates for a past checklist typed by hand gets the installation date that the diver types. This closes R2 with its third option, "a date you type".
4. Not settled:
   - May that date be left empty? If so, the info of a missing installation date applies (REQ line 135).
   - Must it be on or before the date of the checklist? REQ line 170 says the millivolts belong to "the cells that were installed at that date".
   - Which date is pre-filled? R14 says "pre-filled data from the installed cells", but the installed cell's installation date is normally later than the checklist.
   - R8 (a cell changed on that very day; answer "I'm not sure") stays open.
5. REQ line 170: "If no cell is recorded for that date, the value is recorded and the cells are created on demand (obviously the unit had cells at that time)." FU1 refines it; it contradicts nothing. Line 179 (an approximate date for the last change) is related but not touched.
6. No sheet value. Texts TX466, TX502 and TX567 are kept as deferrals "cells are not yet created for a past checklist: FU1" (D123 (c)). The "wait" item 1 of proposed-sentences.md now has his answer.

## FU2

1. Asked: line 59. It follows R4 (line 332; answer at 334: "yes it does").
2. His words, line 61: "a"
3. Settled: for a paper checklist typed today and dated 2026-03-15, the age of a cell is judged on the date written on the checklist, not on the day it is typed.
4. Not settled: a scanned checklist (the question named a checklist that you type). Nothing needed now, because the import is not built.
5. No sentence of REQ says which day is used; line 170 ties a past checklist to "the cells that were installed at that date". docs/step-7/rules.md line 719 already judges "at the date of the run", so FU2 confirms today's rule. D118 (c) keeps: "no test pins that the age is judged at the date of the run".
6. No sheet value. LV1, LV2 and LV7 apply at that date.

## FU3

1. Asked: line 63. It follows R10 (line 344; answer at 346: "a) yes. b) critical."). R10 asked about "none of its cells, or two of its three". The check of 2026-12-23 read "critical" narrowly, for NONE entered only (check-of-the-readings.md line 55). That reading was built (D118 (b)) and proposed as W33.
2. His words, line 65: "warning"
3. Settled: a unit with two of its three cells entered shows a warning (the level "warning", orange by REQ line 89), not a critical warning.
4. Not settled: the question named only "two of its three". Other counts are not covered: one of three; one to four of five (rEvo); one to three of four (O2ptima CM). One of three is reachable today on the Sidewinder.
5. REQ says nothing on cells not entered. FU3 completes W33 (proposed-sentences.md line 178) and contradicts nothing.
6. The texts sheet docs/content/app-texts.md line 545 ("Shown: … not on a unit with only some of its cells entered (follow-up FU3)") must change when this is built, with a new text for the partial case. Its origin would be FU3; see the checker problem under FU6.

## FU4

1. Asked: line 67. It follows R11 (line 348; answer at 350: "a) yes. b) no he may not. c) yes it's enough (the real tests are the millivolts and the speed at wich the increase during the positive check)").
2. His words, line 69: "1) Accepted with a warning. 2) 0 is bad (0 mV is a completely dead cell), no largest age (age for cells is more an indicator than a definitive value, the mV range and speed of increase are the real important data). 3) No, a critical level must be lesser than the warning level (worst case if warning is set to 9 mV, critical has to be set to 8.9 mV)."
3. Settled:
   - (1) A bad number is accepted, and a warning is given. The least his words give: when the number is accepted, the diver is told it is bad, and the level applies as typed.
   - (2) 0 is a bad number. The question named "0 mV, 0 months", and his "0 is bad" answers that question; the parenthesis is only his reason for mV. There is no largest age, in months or in years, so 1000 months and 100 years are not bad.
   - (3) Two levels of one reading may not have the same number. A critical level must be below the warning level; his example is the pair judged "below" a bound.
4. Not settled:
   - (a) "Accepted with a warning": at which level (his word could be the orange level or the plain word), where, and for how long (only in the editor, or also on the cell type, the cells, the home screen)?
   - (b) Is 0 years bad for a solid state sensor? Not named in the question.
   - (c) Are numbers of a linearity level (0 %, above 100 %) bad? Is there a largest number in mV? Not asked.
   - (d) Is a pair that breaks (3) refused, or accepted with a warning as in (1)? Today strictly out of order is refused (R11 (b), D117 (b)). His "may not" in R11 (b), his yes to W31 today, and "No" here all point to refusal, but (1) does not say it is limited to the numbers of (2).
   - (e) Does "lesser" also hold for info against warning (info below 10, warning below 9.5) and info against critical? His sentence names only critical against warning.
   - (f) For levels judged ABOVE a bound, must the critical be above the warning? His words cover "below" only.
   - (g) Is "worst case … 8.9 mV" the smallest gap allowed (0.1 mV steps), or only an example, so that 8.95 is allowed?
5. REQ lines 139 to 142 make the levels editable. No sentence of REQ on bad numbers or on order exists; W31 and W32 are his yes of today. FU4 contradicts nothing in REQ.
6. The levels shipped in docs/content/cell-types.md:
   - CT1 millivolts in air: LV3 info below 10 mV (line 51), LV4 warning below 9.5 mV (line 59), LV5 critical below 9 mV (line 67), all on the "below" side. THIS IS THE ONLY READING WITH BOTH A WARNING AND A CRITICAL LEVEL. Rule (3) applies only to LV4 against LV5.
   - CT1 oxygen: LV6 critical below 35 mV only (line 75).
   - Ages: LV1 warning at or above 12 months (line 32), LV2 warning at or above 18 months from manufacture (line 42), LV7 warning at or above 5 years for CT2 (line 82). Each has a warning only; there is no critical on any age.
   - Linearity: LV9/WP4 critical below 75 % only (line 142).
   - No cell-type level is on the "above" side. The above limits of the Sidewinder sheet are limits of a checklist, not levels: C1 critical above 13 mV (sidewinder.md line 124), C3 warning above 60 mV (line 153).

## FU5

1. Asked: line 71. It follows R12 (line 416; answer at 418: "warning") and Q45 of the Sidewinder sheet (docs/content/sidewinder.md line 1374; answer at 1381: "b (I understand why they say that, it's the safe way of doing it)").
2. His words, line 73: "b (that point is moot because the Sidewinder does not support solid state cells and any such modifications is not supported by the app)"
3. Settled: a solid state sensor on a Sidewinder that reads below 9 mV in air is a critical warning (red). His remark is kept: the Sidewinder does not support solid state cells, and such a modification "is not supported by the app".
4. Not settled:
   - The oxygen side was not asked again, so it stays at R12, "warning": below 35 mV in oxygen is orange.
   - THE REMARK DIFFERS FROM THE APPLICATION AND FROM HIS R9:
     - R9 asked at line 340, answered at 342: "a) yes. b) a warning." (the solid state sensor is offered on a unit that is not a Symbios).
     - lib/data/repositories/units_repository.dart lines 427 to 432: "Every type is offered on every model (Arnaud's answer R9 (a)…)".
     - lib/data/repositories/solid_state_support.dart line 37: modelOfficiallySupportsSolidStateSensors returns false for every model.
     - So a Sidewinder unit CAN hold a solid state sensor in the application today, with an orange warning.
     - The Sidewinder sheet has no key that restricts cell types: its Model part, lines 91 to 101, gives "Cells allowed: 3" only, and FORMAT.md has no such key.
     - "Not supported by the app" can mean refused, or allowed with no guarantee. It is a question, not a change.
5. REQ line 138: "The only CCR model on our list that officially supports solid state sensors is the Halcyon Symbios." The remark repeats it. REQ line 151 ("a millivolt range printed by the model's checklist or manual does" apply to a solid state sensor) supports the row limit. REQ line 207 gives the range and "DO NOT DIVE" for the upper side only; FU5 adds the lower side for the solid state sensor.
6. The Sidewinder sheet:
   - C1 (line 117) would get "critical when below 9 mV". It applies to every cell, but for a galvanic cell LV5 is already critical below 9. Exactly 9 is inside by REQ line 127 ("between").
   - C3 (line 143) would get "warning when below 35 mV", by R12.
   - Q45 is answered already. "Wait" item 5 of proposed-sentences.md (line 233) is now wrong for the air side.

## FU6

1. Asked: line 75. It follows F14 (line 374; answer at 376: "a) a level that each cell carries and can be edited by the ser. b) no (it shoud be 5 years to remain consistent)").
2. His words, line 77: "(a) each cell type (my mistake sorry). (b) b"
3. Settled:
   - (a) The 75 % is a level of each cell type (one for galvanic cells, one for solid state sensors). F14 (a) adds that the user can edit it.
   - (b) A solid state sensor has no warning from its manufacture date. The 18 months do not apply to it (F14 (b) "no"), and no 5 years from manufacture apply either.
4. Not settled:
   - Q4 of the sheet: is the info for a MISSING manufacture date still shown for a solid state sensor? FU6 does not answer it.
   - The shipped value for CT2 is not given by FU6, but REQ line 151 gives it: "the 75% linearity limit always apply".
5. REQ:
   - Lines 139 to 142 ("The rules live in the cell type") and line 150: FU6 (a) refines them.
   - Line 147, "Age from the date of manufacture: a second warning at 18 months", is written under "Galvanic cells": FU6 (b) repeats it.
   - Line 179, "It applies to the three age limits (installation, manufacture, solid state)": consistent.
6. docs/content/cell-types.md:
   - Q1 (line 254, "Waits for: F14"): CLOSED WHOLLY by F14 (a) plus FU6 (a). LV9 "Cell type: all" (line 97) becomes one level per cell type, with origins REQ line 150 for CT1 and REQ line 151 for CT2.
   - Q2 (line 265): CLOSED by FU6 (b). LV8 (line 90, "? (Q2)") is to be REMOVED, not given a value.
   - Q4 (line 283; it has no "Waits for" line): STILL OPEN.
   - THE CHECKER: tools/content/sheet.py line 82 has `LABEL = r'[A-Z]\d+(?:\.\d+)?'`, which is one capital letter; FORMAT.md line 1046 says the same. read_general (line 678) needs a line that starts with `**<LABEL>.`, but the file writes "**FU6 (after F14)." (no point after the label).
   - I tried a copy of the sheet named cell-types.md in the scratch folder, with one line `  - Origin: ANSWER GENERAL FU6` added under WP4 "Limit". The output: `cell-types.md:148: check 4.origin-grammar [WP4]: "Origin" is not an origin of the format: ANSWER GENERAL FU6`, exit 1. The same copy with `ANSWER GENERAL F14` gave exit 0.
   - So NO FU label can be cited as an origin or a "Waits for" today: FU3 on app-texts, FU5 on the Sidewinder, FU6 on cell types. Either the format and the checker change, or another citation is chosen; that is the main session's call. Citing F14 instead would cite words that FU6 corrects ("each cell").

## FU7

1. Asked: line 79. It follows R16 (line 31; answer at 33: "Yes it should carry it"). R16 covered only an abort before any reading, and only the age warning that the screen showed (check-of-the-readings.md line 40; D118 (c)).
2. His words, line 81: "yes"
3. Settled: the record of a checklist aborted after some readings also carries the age warning of the cells that have no reading yet.
4. Not settled:
   - The infos for a missing installation or manufacture date of those cells (the check of 2026-12-23 asked this with R16, Q3 of its list; FU7 did not).
   - Whether the info of the month before a limit counts as "the age warning". D118 (c) and rules.md line 353 say that this is the main session's choice and he can overrule it.
   - A position with two cells at that date (R8).
5. REQ line 173 says nothing on warnings of an abort. The documents on cells WITH a reading: rules.md line 215 ("the rules judge only the cells that a value of the run points to") and line 719 (each such cell is judged at the date of the run, judgeCellAge). Line 353 says that after a reading, cells with no row "get nothing, as before" and calls that FU7, not built. FU7 completes W36.
6. No sheet value.

## FU8

1. Asked: line 83. It follows the question after Q15 (line 23; answer at 25: "the one written on paper has priority"); that answer is about the date compared for a scanned list.
2. His words, line 85: "a"
3. Settled: a checklist is "a past checklist typed by hand" (so the two closing lines are not shown) as soon as its date is changed to an earlier day than the date it had. The evening-before case with its date unchanged is not one: the lines are shown.
4. Not settled: a date changed to an earlier day and then back; a date changed to a later day. A date changed to an earlier TIME of the same day does not meet "an earlier day", so by his words it is not one; that is a reading of "a", not an extra answer. Nothing more is needed to build CHK-47's case for typed checklists.
5. REQ uses "past checklist" in three places:
   - Line 167: "The date needs to be changeable by hand (it is a pre-filled editable field) in case the diver wants to add its past checklist manually."
   - Line 170: "A checklist dated in the past: its millivolts belong to the cells that were installed at that date…"
   - Line 172: "They are not shown when a scanned sheet or a past checklist typed by hand is validated: it is a past sheet. The exception is a scanned paper list dated the same day as the scan."
   - Line 178, "List past checklists", means history and is unrelated.
   - FU8 defines the term only for line 172, which is the line the question quoted. Line 170 is "dated in the past", a fact of the date, not of an edit. Do not read FU8 as the trigger of line 170 or of FU1/FU2.
6. No sheet value. The texts of the closing lines are unchanged.

## FU9

1. Asked: line 87. It follows U3 (line 147; answer at 149: "Refuse and show a message. The exception is the correclty formatted number with 2 decimal, we should just silently drop the extra decimal and accept the value.").
2. His words, line 89: "yes"
3. Settled: in a field that takes 2 decimals, 10.2399 is kept as 10.23, cut and not rounded, with no message.
4. Not settled: fields that take 1 decimal or none ("with 2 decimal" in U3; the example of FU9 is a field of 2). No sheet says how many decimals a field typed by the diver takes (FORMAT.md line 800 gives "Shown" only for parts filled by the application), so whether other fields exist is a fact of the code. Note: the kept value is the one judged. 13.004 mV becomes 13.00 and raises nothing on C1 ("above 13"), where 13.004 would be critical. That follows from his "accept the value"; I flag it but it is not a question.
5. REQ has no sentence. W27 is not contradicted: extra decimals are not "something around" the number.
6. Texts TX195 and TX505 are kept deferred for FU9 (D123 (c)).

## FU10

1. Asked: line 91. It follows no earlier answer; the choice was the main session's (D36 (2), D63 (c), D65 (b)).
2. His words, line 93: "b"
3. Settled: when the application cannot judge or cannot read a checklist, abort or cancel is the only way out, as today.
4. Not settled: nothing needed. What the abort records in that case (one notJudgedAtClosing warning, rules.md line 351) was not asked; it stays as today.
5. It limits REQ line 174, "The application still never blocks: the diver can complete the checklist.", and lines 87 and 89 ("The application does not block"; "does not prevent the checklist from finishing"). Those sentences are about warnings, but "never blocks" reads generally, so a sentence for his yes is advisable. It must not be written before he says yes.
6. TX401, TX609 and TX610 are unchanged. Nothing to build.

## FU11

1. Asked: line 95. It follows no earlier answer; it was seen on the device run of 2026-12-24 (D125 (a), D126 (c)).
2. His words, line 97: "b (the checklist was aborted, so we don't know if the timed check would have completed. The fact that the diver abort the checklist is a strong indication that he knows that his CCR is not safe to dive)."
3. Settled: in the record of an aborted checklist, a timer that the abort stopped has its time held recorded and no warning. Option b reads "for a timer that the abort stopped", with no kind named, so it covers every timed row the abort stops (negative check, positive check, pre-breathe, a timed sub-step).
4. Not settled:
   - The big button also stops running timers (D127 (a), D128 (a): "a closing (the abort confirmation, the big button)"). That was NOT asked. REQ line 92 still applies there literally, so today's behaviour has a source.
   - A timer stopped by an abort whose save FAILED, after which the checklist goes on. D124 (d): the run screen shows "The test was stopped before its duration". Not asked; it is not the record of an aborted checklist.
   - A timer that the diver stopped himself before the abort keeps its warning by line 92.
5. This is an exception to REQ line 92: "A timed test stopped before its duration is recorded and is a warning; this includes the pre-breathe. For the positive and negative checks, if the time defined by the checklist is not reached, it is a critical warning." A sentence for his yes is needed.
6. cell-types.md GR10 (line 222) and GR11 (line 228): the values are unchanged; their "What" lines describe the rule without the exception (a note, not a value).

## W13 to W38 ("all yes", line 105)

His "all yes" covers all 26, the eleven optional ones included: line 101 names them and line 103 says "One answer is enough: "all yes"". It does NOT cover the "Wait for a follow-up" list (proposed-sentences.md lines 225 to 237: "NOT proposed now").

- W13, W14, W15, W16, W17, W18, W20, W22, W23, W24, W25, W28, W29, W32, W34, W35, W37: still exactly right after the FU answers; no FU touches them.
- W19, W21, W26, W38: right, but no place was given (proposed-sentences.md lines 63, 79, 119, 220). W26's "with no warning" is now confirmed by his yes. The place is the main session's choice; any added line moves the line numbers that the sheets cite.
- W27: right. FU9 does not contradict it; the FU9 exception needs a sentence of its own.
- W31: right as his words (R11 (b)). FU4 (3) adds equal numbers and "critical lesser than warning", which needs a new sentence; the refusal question (FU4 (d)) stands.
- W33: right for "none entered". FU3 adds the 2-of-3 case as a new sentence.
- W36: right for "before any reading". FU7 adds the case after some readings as a new sentence.
- W30: HOLD. "On a unit of another model than the Symbios, the solid state sensor is offered…" against FU5's remark "the Sidewinder does not support solid state cells and any such modifications is not supported by the app".

## Readings that would be wider than his words

- FU3: "warning" for any partial unit (he answered 2 of 3 only).
- FU4: treating 0 years or 0 % as settled.
- FU4: applying "lesser" to info levels, or "higher" to above-side levels.
- FU4: reading 8.9 as a fixed 0.1 mV step.
- FU4: applying "accepted with a warning" to out-of-order pairs, or "refused" to bad numbers.
- FU5: turning the remark into a refusal of solid state sensors on the Sidewinder.
- FU5: carrying "red" to the oxygen side.
- FU6: carrying (b) to the info of a missing manufacture date (Q4).
- FU6: citing F14's "each cell" as the source.
- FU7: adding the missing-date infos, or deciding the month-before info as his.
- FU8: using it as the trigger of line 170 or of FU1/FU2.
- FU8: covering scanned sheets.
- FU9: extending the cut to fields of 1 or 0 decimals.
- FU11: extending "no warning" to timers stopped by the big button, or by a failed abort.

## Sentences of W13 to W38 to hold

- W30 only (see above). The others may be written as worded. W27, W31, W33 and W36 each get a new companion sentence, proposed for his yes.
- Also to propose (none written yet): FU1, FU2, FU3, FU4 (2) and (3), FU5 (if still wanted, given "moot"), FU6, FU7, FU8, FU9, FU10, and FU11 as an exception to line 92.

## Questions for Arnaud

1. FU5/R9: you wrote that a solid state sensor on a Sidewinder "is not supported by the app". Today the application offers it on every unit, with an orange warning (your R9 "a) yes"). Should the Sidewinder refuse a solid state sensor, or keep offering it with the warning?
2. FU3: one of three cells entered: warning or critical? Is it "warning" for every unit with at least one but not all of its cells entered (for example 4 of 5)?
3. FU4 (1): the warning for a bad number of a level: which level (info, warning or critical), and is it shown only when the number is typed, or as long as the number stays?
4. FU4 (3): two levels of one reading out of order or equal: refused (as today for strictly out of order), or accepted with a warning?
5. FU4 (2): is 0 years bad for the age of a solid state sensor? Is a linearity level of 0 %, or above 100 %, bad?
6. FU4 (3): must an info level be below the warning level (today info 10 mV, warning 9.5 mV)? Is "8.9" the closest allowed (0.1 mV), or only an example?
7. Q4 of the cell types sheet: is the info for a missing manufacture date shown for a solid state sensor, now that it has no warning from its manufacture date?
8. FU1: may the installation date typed for a created cell be empty? Must it be on or before the checklist's date?
9. FU7: does the record of an abort also carry the info for a missing installation or manufacture date of the cells with no reading?
10. FU9: does the silent cut also apply to a field that takes 1 decimal or none? Ask only if such a field exists.

## What can be built now with no further word of his

- FU1: the typed installation date of a created cell. Empty and order rules wait for Q8.
- FU2: nothing new; add a test that pins judging at the checklist's date.
- FU3: the warning for a unit with 2 of 3 cells. Other counts wait for Q2.
- FU4: 0 mV and 0 months accepted with a warning (the level waits for Q3). Equal critical and warning numbers are not allowed, and how is Q4. No largest age.
- FU5: Sidewinder C1 "critical when below 9 mV" and C3 "warning when below 35 mV" (R12). Q1 decides whether it matters. The origin citation is blocked by the checker label.
- FU6: one 75 % level per cell type, editable; LV8 removed, closing Q1 and Q2. Q4 waits. The origin label is blocked by the checker.
- FU7: the age warning of cells with no reading, in an abort after some readings.
- FU8: "a past checklist typed by hand" = date changed to an earlier day; the closing lines are hidden then.
- FU9: the 2-decimal cut, silent.
- FU10: nothing to build.
- FU11: no warning, time held recorded, for any timer the abort stopped, in the aborted record. Completion is unchanged.
