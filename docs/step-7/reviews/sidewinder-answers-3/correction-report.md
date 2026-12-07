## Correction pass, Sidewinder sheet (Q41 to Q46): nothing to correct, so the sheet is unchanged

Neither checker found anything that this pass may correct. Both write "Must be corrected: none". Each item under "Should be corrected" is a decision for the main session or a change outside the sheet. So I did not change `/home/arnaud/Code/universal-ccr-checklist/docs/content/sidewinder.md`: it is as the first drafter left it. I did not call the advisor tool.

### The check
- Command: `cd /home/arnaud/Code/universal-ccr-checklist && python3 -I -B tools/content/sheet.py check docs/content/sidewinder.md`
- Exit code: **0**.
- It printed no line that is not `info`. The last line is `docs/content/sidewinder.md:89: info: check 12 [M10]: found in claims of sidewinder: source_id kiss-manual-r5, locator Page 68 (PDF page 68), Sidewinder addendum, 'DSV—MOUTHPIECE:'`.
- I created the scratch folder `/tmp/claude-1000/s/999080772659/scratchpad/sw3/drafter-corrections` but wrote nothing in it, because nothing was changed.

### Each finding
**Checker of the sources and the values**
- Must be corrected: none.
- Should be corrected 1, the format should say that a required value counts only once its optional step is passed (FORMAT.md line 550, `docs/step-7/checklist-format.md` lines 373 and 381). **Not corrected.**
  - It is a change of FORMAT.md and checklist-format.md, not of the sheet, and the checker says itself "The sheet itself needs no change".
  - Left for the main session.

**Checker of his words**
- Must be corrected: none.
- Should be corrected 1, Q42 recorded as form (A), `merged, KISS S1.5` on R20, or form (B), a source item that is not a row. **Not corrected.**
  - The checker gives this choice to the main session.
  - It is a reading of his words ("redundant with R20 (which is much better)" against his "a" to "R12 is removed, as your remark says").
  - It is also tied to the History line of R20 ("merged into this row"), which only the main session may change.
  - The sheet keeps form (A). If the main session chooses (B), it must also correct the word "merged" in that History line itself.
- Should be corrected 2, FORMAT.md does not say what decision D46 (a) says. **Not corrected**, for the same reason as finding 1 of the other checker: it is outside the sheet. Left for the main session.

### New questions on the sheet
none

### What is left for the main session
1. **Q42, (A) or (B).** Keep `merged` on R20, or record KISS S1.5 as removed with `Kept: no` and `ANSWER Q42`. Under (B), the History line of R20 must be corrected.
2. **One sentence in FORMAT.md and checklist-format.md.** It should say that a `required` value of an optional step is asked only when the step is marked as passed (D46 (a)). Without it, V20 on R17 and V10 on R15 read as blocking completion.
3. **Where his answers add to or differ from REQUIREMENTS.md, to ask him before REQUIREMENTS.md follows (D52 (f)):**
   - Q45 "b", above 13 mV in air is red, against line 88. Line 88 sits under "Printed limits that are not about cells", and the manual's words are "DO NOT DIVE", not "prohibited".
   - Q45 and Q31 against line 143: "A value outside the range printed by a checklist is a warning". The Sidewinder range comes from the manual, not from a checklist.
   - Q45 and Q31 against line 151, where the manual's millivolt range is given only for solid state sensors.
   - Q46 against line 127. It agrees with that line for these two limits and decides nothing about F2.
   - Q43 against line 84: it adds that a required value of an optional step is needed only once the step is ticked.
4. **C1 is now critical, and the edges of C1 and C3 are `above`.** The tests of the rules on the shipped files that expected an open level or an open edge must follow (D54 (a)).
5. **R9** is a mandatory step whose text shows `{V1}`, which may now be empty. Presentation, for M5.
6. **The REQ line-88 origin on C1** should cite a new sentence if REQUIREMENTS.md later gets one for the manual's ranges on cells.
7. **The view shows only "(History: 1)" on R20,** not his remark. That is a point of the view tool.

### Questions for Arnaud
none
