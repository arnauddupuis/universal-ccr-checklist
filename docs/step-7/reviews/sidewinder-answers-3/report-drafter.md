## Sidewinder sheet: Arnaud's answers to Q41 to Q46 are written, and the check passes

I changed only `/home/arnaud/Code/universal-ccr-checklist/docs/content/sidewinder.md`. I wrote or changed no `Arnaud:` or `History:` line: a script compared all of them with the before-copy and found them identical. I added no new question. Every change rests on his six lines and on REQUIREMENTS.md, plus the M8 sentence of the KISS manual that Q45 quotes.

`git status` also shows ` M docs/HANDOFF.md` and the untracked file `tools/workflows/sidewinder-answers-round-3.js`. Neither is mine.

### The check
- Command: `cd /home/arnaud/Code/universal-ccr-checklist && python3 -I -B tools/content/sheet.py check docs/content/sidewinder.md`
  - It prints no line that is not `info`. The last line is `docs/content/sidewinder.md:89: info: check 12 [M10]: found in claims of sidewinder: source_id kiss-manual-r5, locator Page 68 (PDF page 68), Sidewinder addendum, 'DSV—MOUTHPIECE:'`.
  - **Exit code: 0.** On the before-copy it failed: checks 7.not-every-number (R, V), 19.nowhere (KISS S1.5) and 36.about-exists (Q10, Q13, Q42).
- `diff /tmp/claude-1000/s/999080772659/scratchpad/sw3/sidewinder.before.md docs/content/sidewinder.md | grep -c '^[<>]'` prints **31**.
- View: `python3 -I -B tools/content/sheet.py view docs/content/sidewinder.md /tmp/claude-1000/s/999080772659/scratchpad/sw3/drafter/sidewinder.view.md` prints "written", exit 0.
- The edit script, with assertions on the copied texts: `/tmp/claude-1000/s/999080772659/scratchpad/sw3/drafter/apply.py`.
  - It copies the KISS S1.5 text from `docs/step-5/research/sidewinder/kiss-predive-checklist.md` with the backticks removed, and asserts it.
  - It asserts that the REQ sentence it quotes is in REQUIREMENTS.md.

### The six points

**1. Q41**, his line: "No (it's optional)"
- Row R4, value V1, which R9 shows through `{V1}`. It is now:
  - `- Value V1: number, m or ft, optional`
  - Origins: the three it had (`PRINTED KISS header "PLANNED DEPTH:"`, `REQ "the Imperial setting only changes depths to feet."`, `ANSWER Q9`), plus `  - Origin: ANSWER Q10` (his Q10 names R4 as optional) and `  - Origin: ANSWER Q41`.
- The R9 line `- Questions: Q6, Q41` is unchanged. Q41 is a question about R9 and it is now answered. The sheet keeps answered questions on `Questions` lines (Q6 on R9, Q10 on R22, Q14 on R14), and the check accepts it.
  - R9 still has the mark `Step: mandatory`, as in Q10 ("The others are mandatory"). Its text then shows an optional depth that may be empty; see Points for the main session, 1.

**2. Q42**, his line: "a"
- Head: `- Removed: Q33, Q35, V13, N1, N2, V4, R39, R43, R12, V6, V7`. `Last numbers` is unchanged.
- I chose form **(A)**: KISS S1.5 is merged on R20. Added to R20:
  - `- Source: merged, KISS S1.5`
  - `- Printed: KISS S1.5 "My PPO2 display uses ________ batteries and they have ________ hours left on them."`
  - The `Why` line is now: `- Why: the KISS item on the battery voltage is the same step: one row with the Protec words and the voltage field, at this place. The KISS item on the batteries of the PPO2 display is not a row of its own: the PPO2 display is the dive computer whose battery is on this row, the remark on its removed row calls it redundant with this row, and that row is removed. Its two blanks (the batteries, the hours left) get no value.`
  - New origins under it: `  - Origin: ANSWER Q13`, `  - Origin: ANSWER R20 2026-12-06` (his remark, kept on the History line of R20) and `  - Origin: ANSWER Q42`.
- Why (A) and not (B):
  - His remark names R20 ("It's redundant with R20 (which is much better)").
  - His "Yes" to Q13 makes the PPO2 display of that item the computer whose battery is on R20.
  - FORMAT.md, "A block removed after his answer", is the path for a block removed into the row it merges with. The History line that the main session wrote says "merged into this row", and (A) says no more than that.
  - Arnaud now reads the printed S1.5 words on R20.
- The `merged` status needs a `REQ` or `ANSWER` origin (check 15). It has three.
- Nothing is changed for his "We should have a field to input the current voltage of the battery". R20 already holds that field (V14, `battery B1, V, optional`).
- The marks `? (Q10)` of V6 and V7 left the sheet with the block. Q10, Q13 and Q42 keep R12 in their `About`. Now that R12 is listed as removed and they are answered, the view shows "R12 (removed)".

**3. Q43**, his line: "Yes (I might come back on this later after I field test the app)"
- Row R17 is now:
  - `- Value V20: text, none, required`
  - Origins: `  - Origin: ANSWER Q14` (kept) and `  - Origin: ANSWER Q43`.
- `- Step: optional` with `ANSWER Q14` is unchanged.
- This is the form of R15 (an optional step with a required value). It means "required once ticked" only through decision D46 (a); see the next section of the report.
- His bracket decides nothing and opens no question.

**4. Q44**, his line: "Yes"
- Rows R22 and R23: `- Step: ? (Q44)` becomes `- Step: optional` with `  - Origin: ANSWER Q44`.

**5. Q45**, his line: "b (I understand why they say that, it's the safe way of doing it)."
- Column C1 is now `- Limit: critical when above 13 mV`.
- Origins: `MANUAL M6` and `ANSWER Q31` (kept), then `MANUAL M8`, `REQ "If the manufacturer's manual says that diving is "prohibited" outside the limit, it is a critical warning (red)."`, `ANSWER Q45` and `ANSWER Q46`.
- The level of C3 (above 60 mV in oxygen) stays `warning`, from his Q31 answer and D52 (a).

**6. Q46**, his line: "No (greater than these values)"
- C1 now reads `critical when above 13 mV` (point 5), with `ANSWER Q46`.
- C3 is now `- Limit: warning when above 60 mV`, with `  - Origin: ANSWER Q46` added to `MANUAL M7` and `ANSWER Q31`.
- "above" is the word of FORMAT.md line 604: "larger than the number. The number itself does not raise it."
- The block Q46 keeps `- Waits for: F2`, and the check accepts it.
- Nothing else that waits for F2 was touched. The mark `? (Q9)` on V17, which waits for W9 (a), stays.

### Order of the list after the changes
R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R50 R13 R14 R15 R16 R17 R18 R19 R20 R21 R22 R23 R24 R25 R26 R27 R28 R29 R33 R30 R31 R32 R34 R35 R36 R38 R40 R41 R42 R51 R37 R44 R45 R46 R47 R48 R49

### Open questions as the view lists them
- **One, Q9** (about R4, R9, R24, R40, R41). He answered it. The view lists it only because `? (Q9)` is still written on V17, the unit of the weight on R24.
  - It waits for his yes to W9 (a) of `docs/step-7/questions-for-arnaud.md` (decision D46 (h), D47 (2) to (4)).
  - It is not a question to ask him again.
- 43 questions are listed as answered.

### Where an answer adds to or differs from REQUIREMENTS.md
- **Q45 and Q31 against lines 143, 88 and 151.**
  - Line 143: "When a checklist gives its own range for a value and the cell type has its own levels, the most conservative of the two applies. … A value outside the range printed by a checklist is a warning."
  - Line 151, on solid state sensors: "a millivolt range printed by the model's checklist or manual does".
  - Line 88: "If the manufacturer's manual says that diving is "prohibited" outside the limit, it is a critical warning (red)."
  - His answers do two things these lines do not say for the Sidewinder:
    - they apply a range of the KISS **manual**, which no checklist prints, to galvanic cells (Q31 (a) "Yes");
    - they make the side above 13 mV in air red (Q45 "b"), above 60 mV in oxygen orange (Q31 (b) "Orange").
  - Line 143 speaks only of a range "printed by a checklist", and it makes that a warning. Line 148 says "The cell type has no upper limit in air", and line 149 the same "in O2".
  - Line 88 is under "Printed limits that are not about cells". Q45 applies its rule to a cell value, on the strength of M8 "If even just one of these 3 items doesn't comply, DO NOT DIVE!!!!". The manual says "DO NOT DIVE", not "prohibited".
  - This is the sentence that D52 (f) said to propose to him once Q45 was answered. It is now answered.
- **Q46 against lines 127 and 124.** One sentence of REQUIREMENTS.md speaks of a value exactly on a limit:
  - line 127: "On the FX CCR tables, a reading outside the printed tolerance is a warning, and a value exactly on the tolerance is inside it."
  - Line 124 also gives the exact edge of the linearity: "74.996 is shown as 74.99 and raises the critical warning", with "below 75%".
  - No sentence covers the ranges of a manual or the Sidewinder millivolts.
  - His Q46 "No (greater than these values)" agrees with the FX CCR sentence for these two limits. It decides nothing about F2.
- **Q43 against line 84.** Line 84: "If a field is marked mandatory, a value is needed to move forward: a checklist cannot be completed while a mandatory value is missing."
  - It does not say that a mandatory field of an optional step is needed only once the step is ticked. His Q43 "Yes" (and D46 (a)) adds that.
- **Q41 and Q44** add nothing. They fit line 85: "a checklist can be completed with a step left unanswered if and only if that step is marked optional."

### What the format still cannot write
- **A value that is required only once its optional step is ticked.**
  - FORMAT.md line 550 says only: "`required` or `optional` is about the value. It is separate from `Step`, which is about the tick."
  - D46 (a) says "the format says it", but no line of FORMAT.md or `docs/step-7/checklist-format.md` says that a required value of an optional step is asked only when the step is passed.
  - V20, like V10 on R15, is therefore written `required` on an optional step, and its meaning rests on D46 (a) alone. The format should say it in one sentence.

### Points for the main session
1. **R9:** the step is mandatory (Q10) and shows `{V1}`, which is now optional. What the text shows when the planned depth is empty is a point of presentation for M5.
2. **The History line of R20:** with form (A), it says the same as the sheet. Nothing to do.
3. **D54 (a):** the level above 13 mV in air is no longer open. It is `critical`, so the tests of the rules on the shipped files that wrote it as an open level must follow (a red level now, and an edge `above`, no longer open, on C1 and C3).
4. **The R12 that D47 cites,** "filed as R12 and not sent" (the solid state level below the KISS ranges), is not this sheet's row R12. It is untouched.

### Questions for Arnaud
none
