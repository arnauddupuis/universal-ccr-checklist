## Domain check, his words against what was written: Sidewinder sheet, answers Q41 to Q46

**Scope.** `/home/arnaud/Code/universal-ccr-checklist/docs/content/sidewinder.md` (working tree; HEAD 4c0b1b0). I compared it with the before-copy and the as-he-answered copy in `/tmp/claude-1000/s/999080772659/scratchpad/sw3/`. The round changed 31 diff lines. I checked all of them and read every question named in the brief in full.

**Commands I ran (all read only):**
- `diff before.md sidewinder.md` and `diff as-he-answered.md before.md`. The output is as the drafter describes it.
- `git show HEAD:docs/content/sidewinder.md | diff - as-he-answered.md` printed nothing: the as-he-answered copy is identical to HEAD.
- I diffed his non-empty `Arnaud:` and `History:` lines between HEAD and now. The only difference is that the R12 `Arnaud:` line became the `History:` line of R20. His words are the same character for character. The remark was first committed on 2026-12-06 (d8024e1), so the date on the History line is correct.
- `python3 -I -B tools/content/sheet.py check docs/content/sidewinder.md`: exit 0, and no line other than `info`.
- `python3 -I -B tools/content/sheet.py view docs/content/sidewinder.md /tmp/claude-1000/s/999080772659/scratchpad/sw3/check-words/sidewinder.view.md`: prints "written", exit 0.
- I did not run `tools/check.sh`, did not read the generated files, and did not compare texts with their sources (that is the other checker's lens).

### 1. The six answers

**Q41, "No (it's optional)": applied as said.**
- What changed: V1 on R4 (line 214) is now `number, m or ft, optional`, with origins `ANSWER Q10` and `ANSWER Q41`.
- Q10 does name R4 as optional (line 1097), so that origin is true.
- R9 keeps `Step: mandatory`. That tick comes from Q10 ("The others are mandatory") through Q30 ("I answered in Q10"). Q41 asked only "Must the planned depth be written": nothing about the tick of R9 was changed. That is right.
- "it's optional" could in theory be read as "R9 is optional". The question was about the depth, so that reading goes beyond his words. Nothing was built on it.

**Q42, "a": applied, in form (A), which says slightly more than his words. See group 2.**
- `Removed` now has R12, V6 and V7.
- On R20 (lines 507 to 514): `Source: merged, KISS S1.5`, its `Printed` line, a longer `Why`, and origins Q13, `R20 2026-12-06` and Q42.

**Q43, "Yes (I might come back on this later after I field test the app)": applied as said.**
- V20 on R17 (line 454) is now `text, none, required`, with origin `ANSWER Q43`. `Step: optional` (Q14) is unchanged.
- "required" means "required once ticked" only through decision D46 (a): "A required value belongs to its step: it is asked when the step is marked as passed".
- His bracket decides nothing and opens no question, and none was opened.

**Q44, "Yes": applied as said.**
- R22 and R23 (lines 555 and 576) are now `Step: optional` with origin `ANSWER Q44`. Their values were already optional by Q10.

**Q45, "b (I understand why they say that, it's the safe way of doing it).": applied as said, and only to the air.**
- C1 (line 123) is now `critical when above 13 mV`.
- Its new origins are M8, the REQ line-88 sentence ("prohibited … critical warning (red)", which option (b) names), and Q45.
- C3 (oxygen) stays `warning`, from Q31 "Orange" and D52 (a). Q45 was not applied to the oxygen.

**Q46, "No (greater than these values)": applied as said.**
- C1 and C3 are now `above` 13 mV and `above` 60 mV. FORMAT.md line 604 defines `above` as "larger than the number. The number itself does not raise it."
- No other limit was touched. R20 keeps `at or below 1.25 V`, from his Q17 answer.
- Q46 keeps `Waits for: F2`, and F2 in `docs/step-7/questions-for-arnaud.md` line 96 still has an empty `Arnaud:` line. Nothing was built on F2 or W9.

### 2. Where several answers meet

**Q10, Q13, his R12 remark and Q42.** His words are: "useless", "We should have a field to input the current voltage of the battery", "redundant with R20 (which is much better)", and "a" to an option that reads "R12 is removed, as your remark says".
- **Form (B)** says his words and nothing more: an N block with `Kept: no` and origin `ANSWER Q42`. He chose "removed", not "the same step".
- **Form (A)**, "merged", is defined in FORMAT.md line 458 as "This item is the same step as the row … only where Arnaud said so". It rests on his word "redundant" plus Q13 "Yes". That is a defensible reading, but a slightly wider one: it records the KISS item asking for the type of batteries and the hours left as done by the voltage check. He called that check "much better", not "the same".
- **The History line on R20** reads "row R12 removed and merged into this row". It is true under (A). Under (B) its word "merged" would be false, and only the main session may touch it.
- Either form changes nothing the diver types or ticks: R20 keeps its text, V14 stays optional and its tick stays mandatory (REQ line 205).
- Q10 and Q13 now show "R12 (removed)" in the view. That is correct, since both are answered.

**Q6, Q10 and Q41 (planned depth).** There is one value (Q6). It is optional in the header (Q10 and Q41), and R9 shows it through `{V1}` with a mandatory tick. This is the only reading of the three answers together. When V1 is empty, R9 shows a blank in its text; that is a presentation point.

**Q14 and Q43 (R17).** The step is optional and its field is required once ticked. Read with D46 (a), this is the only reading. Without D46 (a), "required" on an optional step could be read as blocking completion even when R17 is skipped, which would contradict Q14 (a). FORMAT.md does not say D46 (a): I checked line 550 and grepped FORMAT.md and `docs/step-7/checklist-format.md`.

**Q10, Q30 and Q44 (R22 and R23).** Both the values (Q10) and the ticks (Q44) are optional. This is the only reading.

**Q31, Q45 and Q46 (air and oxygen).**
- Air: above 13 mV is critical (red), and exactly 13 mV raises nothing.
- Oxygen: above 60 mV is a warning (orange), and exactly 60 mV raises nothing.
- The low ends (below 9 mV and below 35 mV) stay with the cell-type levels (REQ lines 148 and 149).
- One could argue that his reason in Q45 ("the safe way of doing it") would also apply to the oxygen. His words cover only the air, and the "DO NOT DIVE" of M8 stands on the page of the air range (D52 (a)). The sheet keeps the oxygen at orange, which is the right reading.

### 3. New questions

None were added, which is what the brief expected.

### 4. Missing questions

I found no row decided where his words do not decide. The (A)/(B) choice is a question of how the sheet records his remark, not of diving content: nothing the diver does changes.

### 5. The view

- **Open questions: one, Q9.** He answered it. It stays open only because V17 (R24, the weight) still carries `? (Q9)`, waiting for his yes to W9 (a) (`docs/step-7/questions-for-arnaud.md` line 186, `Arnaud:` empty; D46 (h), D47 (2) to (4)). It is not waiting for a new answer from him.
- **43 answered.** Q41 to Q46 are listed with his words.
- **The worksheet line** reads: `Limits | critical when above 13 mV | | warning when above 60 mV |`. Both levels and the edge are readable, in the same terms as REQUIREMENTS.md ("critical warning (red)", "warning (in orange)"). The view never prints "red" or "orange".
- **R20** shows only "(History: 1)" in its Arnaud column, not his words. Its Why says "the remark on its removed row calls it redundant", but someone reading only the view cannot see that remark.

### 6. The drafter's list against REQUIREMENTS.md

I verified each claim against the file. The line numbers 84, 85, 88, 124, 127, 143, 148, 149 and 151 are all correct, and each quote is exact.
- Q45 and Q31 against 143, 88 and 151: true. The manual says "DO NOT DIVE", not "prohibited": true.
- Q46 against 127 and 124: true. It agrees with the FX CCR sentence and decides nothing about F2.
- Q43 against 84: true. It adds that a required value of an optional step is needed only once the step is ticked.
- Q41 and Q44 fit 85: true.
- Missing: none. Q42 agrees with line 205 ("a real field for the computer battery voltage … recording the measured voltage is optional") and adds nothing to it.

**What a D52 (f) sentence would stand beside (lines 143 to 151, quoted):**
- 143: "When a checklist gives its own range for a value and the cell type has its own levels, the most conservative of the two applies. … A value outside the range printed by a checklist is a warning."
- 148: "mV in air: below 10 mV is an info, below 9.5 mV is a warning and below 9 mV is a critical warning. … The 9 mV is the lower side of the KISS range for the K-22D sensor ("safe to dive if the millivolt reading is between 9 and 13"). The cell type has no upper limit in air."
- 149: "mV in O2: we don't want to dive with cells below 35 mV. This is a critical warning. The cell type has no upper limit in O2."
- 151: "… a millivolt range printed by the model's checklist or manual does; …" (this is about solid state sensors).

**What his answers add, in his words only:**
- Q31 (a) "Yes": the ranges of the KISS manual, 9 to 13 mV in air and 35 to 60 mV in oxygen, are shown on the Sidewinder millivolt steps, for galvanic cells. Line 143 speaks only of a range "printed by a checklist", and line 151 gives the manual's range only to solid state sensors.
- Q45 "b": above 13 mV in air is red. Line 143 makes a value outside a checklist range "a warning".
- Q31 (b) "Orange (it should not happen but could)": above 60 mV in oxygen is orange.
- Q46 "No (greater than these values)": exactly 13 mV and exactly 60 mV are inside.

### Must be corrected

None.

### Should be corrected

1. **Q42, (A) or (B), for the main session to choose.** Form (A) records S1.5 as "the same step" as R20, from his word "redundant". Form (B) records "removed" and nothing more. Keep (A) only if "redundant with R20" is taken to mean "same step"; the History line written by the main session already says "merged". If (B) is chosen, the main session has to correct the word "merged" in that History line itself.
2. **FORMAT.md does not say D46 (a)**, although D46 (a) states "the format says it". The meaning of V20 (and of V10 on R15) rests on that decision alone. This is engineering, for the main session, not a question for him.

### Remarks

- R9 shows `{V1}`, which may now be empty: presentation for M5.
- D54 (a): the level above 13 mV in air is no longer open. The tests that assumed an open level, and open edges on C1 and C3, must follow.
- C1 keeps origin `ANSWER Q31` beside `critical`. Q31 (a) gives the range, while its (b) "Orange" has been replaced for the air by Q45. That is acceptable, but someone reading the origins should know.
- The view does not show the text of the History line on R20.
- The drafter is right that the D47 "R12" (the solid state question in the general file) is not this sheet's R12.

### Questions for Arnaud

none

**Verdict:** all six answers are written as he gave them, and nothing is built on F2 or W9. The one reading slightly wider than his words is Q42 recorded as "merged" on R20; the main session chooses between keeping it or recording R12 as a source item that is not a row.
