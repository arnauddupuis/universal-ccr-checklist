## Correction pass on /home/arnaud/Code/universal-ccr-checklist/docs/content/sidewinder.md

I made three corrections. Two findings are not corrected, and the reasons are below. I added no new question.

### The check
- `cd /home/arnaud/Code/universal-ccr-checklist && python3 -I -B tools/content/sheet.py check docs/content/sidewinder.md`
  - It prints only the 10 `info: check 12` lines for M1 to M10. The last line is `docs/content/sidewinder.md:89: info: check 12 [M10]: found in claims of sidewinder: source_id kiss-manual-r5, locator Page 68 (PDF page 68), Sidewinder addendum, 'DSV—MOUTHPIECE:'`.
  - **Exit 0.**
  - One intermediate run exited 1, on check 36.questions-and-marker for R22 and R23. I had named Q44 on their `Questions` lines while they also carry `? (Q44)`. I removed Q44 from those two lines and the check passed. No row was weakened.
- `python3 -I -B tools/content/sheet.py view docs/content/sidewinder.md /tmp/claude-1000/s/825097398976/scratchpad/sw2/drafter-corrections/sidewinder.view.md`: printed "written", exit 0.
- A script compared every block that has a filled `Arnaud:` line with the before-copy: 0 changed. The sheet has 0 `History:` lines. I wrote or changed no `Arnaud:` or `History:` line.
- `git status --short`: only ` M docs/content/sidewinder.md`.
- The diff against the before-copy now has 136 changed lines (129 before this pass).
- The edit script is /tmp/claude-1000/s/825097398976/scratchpad/sw2/drafter-corrections/apply.py. It asserts the REQ sentence it quotes and the two KISS sentences it copies; a small inline fix followed it.

### Findings of the checker of the sources and the values

**Must 1, R50 in lower case: corrected.**
- R50 is now a `new` note:
  - `- Text: "Range of the KISS manual in air: 9 to 13 mV"`
  - `- Source: new`
  - `- Why: the range of the KISS manual for the millivolts in air (M6, "between 9 and 13"), shown with the step where they are noted. New words: the sentence of the manual is cut before its subject, so it would start in lower case, and it adds the calibration in both gases, which is not the range. No final full stop.`
  - Origins: `ANSWER Q31`, `MANUAL M6`, `REQ "A sentence always starts with a capital letter, in the whole application."` (REQUIREMENTS.md line 105, asserted by script), `PROPOSED`.
- The text before was `"safe to dive if the millivolt reading is between 9 and 13, AND they can be calibrated in both air and oxygen."` (`as printed, M6`).
- The source of the new numbers is M6 ("between 9 and 13"). The words are my proposal.
- **Why not the full manual sentence:** the claim quote breaks a word, "The K‐22D sen‐\nsors are …", so a Quote block holding the full sentence would not pass check 12.
- **Why not the page 29 sentence:** "When you open up your new K‐22D sensors, …" is about new sensors and was not used.
- Both checkers called the choice of wording a presentation decision for the main session. The one written here is a proposal and can be replaced.

**Should 1, remove `ANSWER Q9` from V1: not corrected.**
- The two checkers disagree. The checker of his words calls that origin harmless and asked by FORMAT.md line 96: a `? (Qn)` mark "is replaced by a value only after its question is answered, and the value then has the origin `ANSWER Q4`".
- V1's unit was `? (Q9)` before, so the format asks for `ANSWER Q9`. The origin stays, beside `REQ "the Imperial setting only changes depths to feet."`.

### Findings of the checker of his words

**Must 1, R50: corrected** as above. The new text prints only the range, which answers "more than the ranges he said yes to".

**Should 1, the Why of R42: corrected.**
- It now says only what his words say:
  - `- Why: spelling of "coloumn". The KISS sentence "I’ve calibrated the sensors in oxygen." is the same step as the oxygen flush: one row with the Protec words only. The second sentence of the KISS item, "I have verified the sensor readings in air.", is not a row of its own.`
  - Origins unchanged.
- The Why before was: `The KISS item "I’ve calibrated the sensors in oxygen. I have verified the sensor readings in air." is the same step as the oxygen flush: one row with the Protec words only; its second sentence is not a row of its own.`
- `Source: merged, KISS S2.8` (the whole item) is left as D46 (c) decided.
- The other way out, an N block `Kept: no` with `ANSWER Q26` for the second sentence and R42 back to `merged, KISS S2.8 part "I’ve calibrated the sensors in oxygen."`, would reverse D46 (c). That is for the main session.

**Should 2, R22 and R23 ticks while Q44 is open: corrected.**
- R22 and R23 now read `- Step: ? (Q44)` (was `mandatory`).
- Check 36 refuses naming Q44 on a `Questions` line of a block that carries `? (Q44)`. So R22 keeps `Questions: Q10`, and R23 has no `Questions` line.
- The view shows "tick ? (Q44)" and lists Q44 on both rows.

**Should 3, how Q10's "mandatory" on R10 is read after Q11 (c): not written on the sheet; it is reported here, as the finding allows.**
- His Q10 line is "Optional: R4, R5, R6, R16, R22, R23. The others are mandatory." It names R10 among the mandatory ones.
- After his Q11 "c", V5 is `filled by the application`. FORMAT.md says such a value "is never required" (D47 (6)) because the diver types nothing.
- "Mandatory" in Q10 therefore has no typed value to apply to on R10. The tick of R10 stays `Step: mandatory`.
- REQUIREMENTS.md line 135 already makes a missing installation date an info only.
- This is not a question for him.

### New questions as they now stand on the sheet
None was added by this pass. Q46, written by the first drafter, is unchanged:
- About: C1, C3
- Question: In Q31 you answered "a) Yes. b) Orange (it should not happen but could)": a reading above the range of the KISS manual raises a level, above 13 mV in air ("between 9 and 13") and above 60 mV in oxygen ("35‐ 60 mV"). Does a reading of exactly 13 mV in air, or exactly 60 mV in oxygen, raise it? Yes or no.
  - Quote: ANSWER Q31
  - Quote: MANUAL M6
  - Quote: MANUAL M7
- Waits for: F2
- Arnaud: (empty)

### Left for the main session
1. **R50 wording.** "Range of the KISS manual in air: 9 to 13 mV" is my proposal. R51 still shows the manual sentence as printed ("Good sensors should be in the range of 35‐ 60 mV at sea level in 100% oxygen."), so the two notes differ in form. Choose whether R51 should match R50.
2. **R42.** The merge of the whole KISS S2.8 rests on D46 (c), not on his words. The N block alternative is described above.
3. **The level of the oxygen limit (C3).** C3 is `warning`, from his "Orange". D50 (f) says "the level of the limits of Q31 is `? (Q45)`" (plural), but Q45 as sent asks about air only. Record which one stands.
4. **Sentences to quote side by side before REQUIREMENTS.md follows:**
   - Q9 (a), the weight by the Metric/Imperial setting, beside line 37 (W9 (a)).
   - Q31 (b) "Orange" beside line 88 and M8 (this is Q45).
   - Q24 (b) and Q36 (b) beside line 207 (W9 (c)).
   - His Q31 (a) adds a range of the manual for galvanic cells. Line 143 names only a range "printed by a checklist", and line 151 names "a millivolt range printed by the model's checklist or manual" for solid state sensors only.
5. **Answered questions shown as open.** The view still lists Q9 (because of `? (Q9)` on V17, waiting for W9 (a)) and Q10 (because of `? (Q10)` on R12, waiting for Q42). Do not present them to him as questions (D20).
6. **Q46 and F2.** Q46 bundles two cases under one yes or no. When F2 is answered, check that its answer is read as covering the ranges of a manual too.
7. **His additional information.** His note on Q26 agrees with R42 and decides nothing else. Q23 still supports R38.

### Questions for Arnaud
None new.
