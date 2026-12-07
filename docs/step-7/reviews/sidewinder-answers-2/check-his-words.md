## Domain check, Arnaud's answers against what was written: /home/arnaud/Code/universal-ccr-checklist/docs/content/sidewinder.md (uncommitted, HEAD a94a229)

**Scope.** I compared the sheet with /tmp/claude-1000/s/825097398976/scratchpad/sw2/sidewinder.before.md. The diff has 129 changed lines.
- I read in full: the questions Q1 to Q46 and all 39 filled `Arnaud:` lines; every changed block (R1, R2, R4, R9, R10, R11, R50, R22, R42, R51, C1, C3, Q45, Q46, the head); the removed N1, N2, R39, R43 and V4.
- I also read FORMAT.md (lines 60–724), REQUIREMENTS.md (lines 37, 85–105, 143–151, 205–219), decisions D20, D46, D47 and D50, and docs/step-7/questions-for-arnaud.md (F2, F16, W9, R12).
- I changed no file of the repository. My scratch folder is /tmp/claude-1000/s/825097398976/scratchpad/sw2/check-words.

### Scripts
- `cd /home/arnaud/Code/universal-ccr-checklist && python3 -I -B tools/content/sheet.py check docs/content/sidewinder.md`: it printed only the 10 `info: check 12` lines, M1 to M10. **Exit 0.**
- `... sheet.py view docs/content/sidewinder.md /tmp/claude-1000/s/825097398976/scratchpad/sw2/check-words/view.md`: printed "written", exit 0. Its list of open questions has 8 entries: Q9, Q10, Q41, Q42, Q43, Q44, Q45, Q46.
- `python3 -I -B /tmp/claude-1000/s/825097398976/scratchpad/sw2/check-words/cmp.py <before> docs/content/sidewinder.md`: compares every `Arnaud:` and `History:` line block by block, and every block that has a filled `Arnaud:` line. Exit 0. Output:
  - The `Arnaud:` lines that differ belong only to the blocks that left or were added: N1, N2, R39 and R43 left, all four with empty lines; R50, R51 and Q46 were added.
  - 111 `Arnaud:` lines before, 110 after. 0 `History:` lines before and after.
  - None of the 39 filled blocks changed or was removed.
- `git status --short`: only ` M docs/content/sidewinder.md`.
- `? (Qn)` marks left in the sheet: Q10 (lines 364 and 368), Q41 (209), Q43 (467), Q45 and Q46 (123), Q46 (143), Q9 (603).

### 1. The answers written in this round
- **Q4 "Yes"** (R1, R2; N1 and N2 removed): **applied as said.** Q4 asked only whether the fields are the same. The Protec words are kept by the REQ line 207 that the rows cite, and FORMAT.md line 448 lets a header row carry `merged`.
- **Q6 "Yes"** (R9 shows {V1}; `Value: none` with ANSWER Q6; V4 removed): **applied as said.** "Typed once" follows from "one value for both". Whether the value is required is still left to Q41, which is right.
- **Q9 (a) and (b)**: **applied as said, with one remark.**
  - (a), the weight, is not written, and the reason holds: D47 (4), D50 (f) and FORMAT.md line 571 say "no sheet writes it before that yes" to W9 (a).
  - The unit `m or ft` on V1 rests on REQ line 37.
  - Remark: V1 also cites `ANSWER Q9`, but Q9 told him "The depth fields (V1, V4) … nothing to answer for them". That origin credits him with something he was told not to answer. FORMAT.md line 96 asks for that origin when a `? (Qn)` mark is replaced, so this is harmless.
- **Q11 "c"** (V5 is `cell age from installation, months, filled by the application, per cell`; the text is now "Check age of sensors"): **applied as said.**
  - "Under the sentence" comes from D47 (7), not from his words. The Why carries PROPOSED for it, which is right.
  - What was not said: Q10 had listed R10's values among "The others are mandatory". This round removed `? (Q10)` from V5, and neither the row nor the report says how Q10's "mandatory" is read now that the diver types nothing. See "Should be corrected" 3.
- **Q19 (a) "duration in hours and minutes"** (V15 is `hours and minutes, none, optional`, with origins Q19 and Q10): **applied as said.**
- **Q25 "a"** (KISS S2.5 is merged into R11; R39 removed): **applied as said.** His letter (a) reads "keep only R11".
- **Q26 (b) "No"** (R42 now merges the whole of KISS S2.8; R43 removed):
  - Removing R43 is **applied as said.**
  - The Why is **applied wider than said.** It reads: "The KISS item "I’ve calibrated the sensors in oxygen. I have verified the sensor readings in air." is the same step as the oxygen flush", with origin ANSWER Q26.
    - His (a) "Yes" covers only the first sentence, "I’ve calibrated the sensors in oxygen."
    - His (b) "No" says only that the second sentence is not a row of its own. He never said that "verified the sensor readings in air" is the same step as the oxygen flush.
    - FORMAT.md line 458 allows `merged` only "where Arnaud said so". Merging that sentence was decided by the main session (D46 (c)), not by him.
- **Q31 "a) Yes. b) Orange"**:
  - **C3** (`warning when at ? (Q46) or above 60 mV`): **applied as said.** Q45 asks only about air, and M8 ("DO NOT DIVE") is on the air page, page 27. The claims of page 33 hold no "do not dive" sentence, and the search recorded in claims.json found the explicit stops elsewhere: sensors, a leaking sensor, absorbent, OPV. This disagrees with the wording of D50 (f), "the level of the limits of Q31 is `? (Q45)`"; the main session should settle that, but by his words C3 is a warning.
  - **C1** (`? (Q45) when at ? (Q46) or above 13 mV`): **applied as said.**
  - **The low ends** (9 mV, 35 mV) are not written, and the reason holds: D47, the cell type levels, and R12 of questions-for-arnaud.md, which is filed and not sent.
  - **R51**: **applied as said.**
  - **R50**: **applied wider than said.** He said yes to "Print the ranges … 9 to 13 mV in air". R50 shows a piece of a sentence: "safe to dive if the millivolt reading is between 9 and 13, AND they can be calibrated in both air and oxygen."
    - It drops the subject of the manual's sentence ("The K‐22D sensors are safe to dive if…").
    - It starts in lower case.
    - It adds a second condition, calibration in both gases, that is not the range.

### 2. Answers that meet each other
- **Q10, Q13 and the remark on R12.** R12 has not changed: V6 and V7 still read `? (Q10)`, and Q42 asks him (a) or (b). The sheet decides nothing. This is the only correct reading.
- **Q10, Q14, Q27 and Q30 (which ticks and which values are optional).**
  - Values: R4, R5, R6, R16, R22 and R23 are optional, the others required. R15 has an optional step and a required value (D46 (a)). R17 is `? (Q43)`. R9 is left to Q41. All of this matches his lines.
  - Ticks: R15, R16 and R17 are optional (Q14 a) and R46 is optional (Q27).
  - However, **R22 and R23 are written `Step: mandatory` while Q44 is open**. Q44 asks exactly whether those ticks may stay empty, and it is named on neither row's `Questions` line. The other reading, ticks optional, is the one Q44 asks about. This was already so before this round.
- **Q24, Q26 and Q37.** The order now reads R41, R42 (R51 is its note), R37, R44. In the before-copy it read R42, R37, R43, R44, so with R43 gone both letters of Q37 give the same place. Q24 (b), "right after R42", holds, and his explanation in Q26 ("Then we do the positive pressure check") agrees with it. This is the only reading.
  - For the second sentence of KISS S2.8 there are two readings, and the diver sees the same thing in both:
    - (i) it is merged into R42 (written, D46 (c));
    - (ii) it is an N block for that part, `Kept: no`, with ANSWER Q26.
  - Neither is a question for him.
- **Q9 and the units.**
  - Depths are `m or ft` (REQ line 37). Pressures are in bar, which matches his "other exceptions that we previously defined".
  - The weight waits for W9 (a). R24's Why already says "the weight follows the Metric/Imperial setting", with ANSWER Q9, while V17 is still `? (Q9)`. The row states the answer in one line and leaves it open in the other. This was already so before.

### 3. The new question Q46
- It quotes his Q31 line exactly ("a) Yes. b) Orange (it should not happen but could)"), and its quotes "between 9 and 13" and "35‐ 60 mV" are exact.
- It proposes no answer.
- Nothing already answers it:
  - F2, sent, has no answer.
  - Q17 decided only the 1.25 V of R20.
  - REQ line 127 ("a value exactly on the tolerance is inside it") covers the FX CCR tables only.
- It waits for F2, so it needs no message of its own.
- Remark: it puts two cases (13 mV in air, 60 mV in oxygen) under one yes or no. If F2 comes back "row by row", he may want to answer each case on its own.

### 4. A missing question?
None. Nothing that the drafter decided needs a decision of diving content that his words leave open. The points above are wording and the main session's own decisions.

### 5. Lines of his
No `Arnaud:` or `History:` line differs, and no filled block changed (script above). No `History:` move was needed: the four removed blocks had empty lines and the L1 line is empty.

### 6. The drafter's lists
- "Where an answer adds to or differs from REQUIREMENTS.md":
  - Q9 (a) beside line 37: true.
  - Q31 (b) beside line 88 and M8: true.
  - Q24 (b) and Q36 (b) beside line 207: true.
  - The item "cell type has no upper limit" is not a difference: that sentence is about the levels of the cell type. The real addition is another one. No REQ sentence says that a range of the **manual** applies to galvanic cells: line 143 names a range "printed by a checklist", and line 151 names "a millivolt range printed by the model's checklist or manual" for solid state sensors only. His Q31 (a) adds this.
- Missing from it: R50 against REQ line 105, "A sentence always starts with a capital letter, in the whole application."
- Missing from "Points for the main session":
  - how Q10's "mandatory" on R10 is read after Q11 (c);
  - the Why of R42, which says more than Q26;
  - R22 and R23 marked mandatory while Q44 is open;
  - the view lists the answered Q9 and Q10 among the open questions.
- True as written: the D50 (f) point, the V1 origin point, the Q44 `Questions` line point.

## Must be corrected
1. **R50** (lines 345–352) shows a diver a text that starts in lower case, against REQ line 105: "A sentence always starts with a capital letter, in the whole application."
   - It is a piece of a sentence without its subject. The manual says "The K‐22D sensors are safe to dive if…".
   - It adds "AND they can be calibrated in both air and oxygen", which is more than the "ranges" he said yes to in Q31 (a).
   - The wording is for the main session (a full sentence of the manual, or a `new` note with PROPOSED); it is not a question for him.

## Should be corrected
1. **The Why of R42** (line 847): it says the whole KISS item "is the same step as the oxygen flush", with origin ANSWER Q26. His words cover the first sentence only (a) and "not a row of its own" for the second (b). The Why should say only that, or the second sentence should become an N block `Kept: no` with ANSWER Q26.
2. **R22 and R23** carry `Step: mandatory` while Q44, open, asks exactly that. Write `Step: ? (Q44)`, or at least name Q44 on their `Questions` lines. R22 lists Q10 there instead. This was already so before this round.
3. **R10 / Q10**: say in the Why of R10, or in the report, how his "The others are mandatory" (Q10, which lists R10) is read now that Q11 (c) means the diver types nothing. REQ line 135 already makes a missing installation date an info only, so this is not a question for him.

## Remarks
- The view lists Q9 and Q10, which he answered, as "still open". The message to him must not present them as questions, since he asked for fewer of them (D20).
- V1's origin `ANSWER Q9` credits him with something Q9 told him not to answer. The format asks for it, so it is harmless.
- C3 is `warning` by his own word "Orange", which differs from the wording of D50 (f). The main session should record which one stands.
- R24's Why says the weight follows the setting, while V17 is `? (Q9)`. This was already so before.
- The KISS ranges are given for the K‐22D (M6; REQ line 148). The C1 and C3 limits apply whatever the cell type on a Sidewinder. That is the question he answered as it was asked; the solid state case is filed as R12.
- Q46 bundles two cases in one yes or no.

## Questions for Arnaud
None.

**Verdict:** six of the eight answers are written as he answered them. Q26 (the Why of R42) and Q31 (the note R50) are written wider than his words, and R50 breaks REQ line 105. Correct R50, then the three points above.
