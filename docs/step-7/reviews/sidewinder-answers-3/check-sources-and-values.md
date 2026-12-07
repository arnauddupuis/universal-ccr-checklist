## Check of the sources and values: Sidewinder sheet, answers Q41 to Q46

### What I checked
- **Sheet:** /home/arnaud/Code/universal-ccr-checklist/docs/content/sidewinder.md, working tree on top of HEAD 4c0b1b0.
- **Copies:**
  - /tmp/claude-1000/s/999080772659/scratchpad/sw3/sidewinder.as-he-answered.md. It is byte-identical to `git show HEAD:docs/content/sidewinder.md` (`cmp`).
  - /tmp/claude-1000/s/999080772659/scratchpad/sw3/sidewinder.before.md
- **The two diffs, block by block:**
  - as-he-answered to before: R12 is removed, and a History line is added to R20.
  - before to sheet: 31 changed lines, in the head, C1, C3, R4, R17, R20, R22 and R23.
- **Sheet state:** it is a draft.
  - No `ok` line (`grep -c "^- Arnaud: ok"` gives 0).
  - No `## Validation` part.
  - docs/content/VALIDATIONS.md does not exist.
  - So nothing here is "validated sheet". Each status below cites REQUIREMENTS.md, his answer on the sheet, or the source document.
- **Items checked:** 22 values, limits and texts (list below). I also accounted for 43 source items (PROTEC S1.1 to S1.14, KISS S1.1 to S1.17, KISS S2.1 to S2.12), the row order, and the Arnaud and History lines of all 122 blocks.

### Totals
- **Confirmed:** 20.
- **Differs:** 0.
- **No source:** 0.
- **Confirmed, with a remark on its REQ origin:** 2.
  - Item 5: the REQ origin of C1 is a sentence written for limits that are not about cells.
  - Item 21: the meaning of `required` on an optional step.

### Items (place, value, source, status)
1. **Head, `Removed: … R12, V6, V7`.** Q42 "a" removes R12, and V6 and V7 were its values. `Last numbers` is unchanged (R51, V20), so no number is reused. Confirmed.
2. **Quote M6** (PDF p. 27): "safe to dive if the millivolt reading is between 9 and 13, AND they can be calibrated in both air and oxygen."
   - docs/step-3/evidence/claims.json, kiss-manual-r5, "Page 27 … 'Sensor Installa on…'", has "…sors are safe to dive if the millivolt reading is between 9 and 13, AND they can be calibrated in both air and oxygen." Confirmed.
   - check 12 reports it as an info line, found.
3. **Quote M7** (PDF p. 33): "Good sensors should be in the range of 35‐ 60 mV at sea level in 100% oxygen."
   - claims.json, "Page 33 … 'Shearwater Computers', 'Calibrate'", has "Good sensors should be in the range of\n35‐ 60 mV at sea level in 100% oxygen." Confirmed.
   - The claims also record that Shearwater's own manuals print 35 to 65. That was known before this round and settled by Q31.
4. **Quote M8** (PDF p. 27, warning): "If even just one of these 3 items doesn't comply, DO NOT DIVE!!!!"
   - claims.json, "Page 27 … warning after the sensor millivolt range", has "…If even just one of these 3\nitems doesn't comply, DO NOT DIVE!!!!" Confirmed.
   - It is on the same page as M6, the range in air.
5. **C1, `Limit: critical when above 13 mV`.**
   - Number and unit 13 mV: M6 "between 9 and 13". Confirmed.
   - Side "above": Q31 (b) "above 13 mV in air". Confirmed.
   - Edge: the number itself does not raise. Q46 "No (greater than these values)", and FORMAT.md l.604 "`above` | larger than the number. The number itself does not raise it." Confirmed.
   - Level critical: Q45 "b", where b is "red, as that sentence gives". Confirmed.
   - The added origin `MANUAL M8` is the "DO NOT DIVE" sentence on the page of M6. Confirmed.
   - The added origin `REQ "If the manufacturer's manual says … "prohibited" … critical warning (red)."` is found at REQUIREMENTS.md l.88, but under "Printed limits that are not about cells", and the manual says "DO NOT DIVE", not "prohibited". On its own it does not cover a cell value. The level rests on his Q45. Confirmed, with a remark (see Remarks).
6. **C3, `Limit: warning when above 60 mV`.**
   - 60 mV: M7. Confirmed.
   - Side above: Q31 (b). Confirmed.
   - Edge "above": Q46. Confirmed.
   - Level warning: Q31 (b) "Orange", and D52 (a), because Q45 asks about the air only. Confirmed and unchanged.
7. **Columns C2 and C4, cell-types.md (LV3 to LV9).** Not changed. `git status` shows cell-types.md unchanged. Its levels LV3 to LV6 have no upper side, which agrees with REQUIREMENTS.md l.148 and l.149, "no upper limit". Confirmed.
8. **R4, V1 `number, m or ft, optional`.**
   - "optional": Q41 "No (it's optional)" and Q10 "Optional: R4, …". Confirmed.
   - Type and unit: unchanged (Q9 a, REQ "the Imperial setting only changes depths to feet."). Confirmed.
9. **R4, the new origins `ANSWER Q10` and `ANSWER Q41`.** Q10's line names R4 as optional. Confirmed.
10. **R9, still `Step: mandatory`, and `{V1}` in its text.** Unchanged. Mandatory is the general case (FORMAT.md l.503) and Q10 says "The others are mandatory". Confirmed. Its text can now show an empty depth: a presentation point.
11. **R17, V20 `text, none, required`.** Q43 "Yes" to "When the diver ticks R17, must that field be filled?" The word `required` is confirmed. What the file makes of it is in item 21.
12. **R17, `Step: optional` (ANSWER Q14).** Unchanged. Confirmed.
13. **R22, `Step: optional` + `ANSWER Q44`.** Q44 "Yes". REQUIREMENTS.md l.85 allows it. Confirmed. V15 stays optional (Q10).
14. **R23, `Step: optional` + `ANSWER Q44`.** Same as R22. Confirmed. V16 stays optional (Q10).
15. **R20, `Source: merged, KISS S1.5` and the Printed line.**
    - The Printed line, compared by script, is equal character for character to the transcription docs/step-5/research/sidewinder/kiss-predive-checklist.md l.81 with its backticks removed: "My PPO2 display uses ________ batteries and they have ________ hours left on them."
    - It is also identical to the Printed line of the old R12.
    - Confirmed.
16. **R20, the `Why` added for S1.5.** Each part rests on a source:
    - "the PPO2 display is the dive computer whose battery is on this row": Q13 "Yes".
    - "calls it redundant with this row": his R12 words "It's redundant with R20 (which is much better)".
    - "that row is removed": Q42 "a".
    - "Its two blanks … get no value": his R12 words "That field is never going to be filled, it's useless" and Q42 "a".
    - The `merged` status agrees with the main session's History line "merged into this row" (FORMAT.md l.56).
    - Confirmed.
17. **R20, the rest of the row.** Unchanged in the sheet and in the generated file.
    - Tick mandatory.
    - V14 `battery B1, V, optional`.
    - `warning when at or below 1.25 V`, with Printed "(>1.25V)" and Q17.
    - Confirmed (REQUIREMENTS.md l.102 and l.205).
18. **R20, the History line.**
    - Its form is "date, what changed (no double quotes), Arnaud: "…"", as FORMAT.md l.56 and l.203 ask, and it comes before `- Arnaud:`.
    - His words are equal by script to R12's `Arnaud:` line in sidewinder.as-he-answered.md (`True`).
    - The date 2026-12-06 is the date of commit d8024e1, which first holds the remark.
    - Confirmed.
19. **R20, the origin `ANSWER R20 2026-12-06`.** It resolves to that History line (FORMAT.md l.121). Confirmed.
20. **The `About` lines of Q10, Q13 and Q42 still name R12.** FORMAT.md l.723 allows a removed identifier in the `About` of an answered question. The view shows "R12 (removed)". Confirmed.
21. **What the file means by `required` on an optional step (V20, and also V10 on R15).** The words are confirmed. The meaning differs from his answer once read through the format (item 5 of the lens):
    - The drafter's claim is TRUE.
      - FORMAT.md l.550 says only "`required` or `optional` is about the value. It is separate from `Step`, which is about the tick."
      - docs/step-7/checklist-format.md l.373 defines `"required": true` as "the value must be filled before the checklist is completed".
      - No line of either file says "only when the step is passed", although D46 (a) says "the format says it".
    - No row is bent: R17 is written like R15.
    - The generated file carries R17 `"tick": "optional"` and V20 `"required": true`.
    - An application that follows checklist-format.md l.373 literally would ask for the Mixtures field even when R17 is skipped or left unanswered. That is MORE than his "Yes" to "When the diver ticks R17".
22. **Q46 keeps `Waits for: F2`.** The check accepts it. His own line answers Q46. Confirmed. It decides nothing about F2, Q17 or any other limit: Q17 and V14 are untouched.

### What the generated file carries (/tmp/claude-1000/s/999080772659/scratchpad/sw3/check-sources/gen/sidewinder.json)
- **C1:** level critical, side high, `numberRaises: false`, number "13", unit mV. Sources: M6 p.27, Q31, M8 p.27 warning, the REQ l.88 sentence, Q45, Q46.
- **C3:** level warning, side high, `numberRaises: false`, number "60", unit mV. Sources: M7 p.33, Q31, Q46.
- **R4 V1:** number, unit null, unitBySetting depth, required false.
- **R9:** tick mandatory, values [], text "…planned dive depth of {sidewinder.V1}", questions Q6 and Q41.
- **R17:** tick optional; V20 text, unit null, required true, label "Mixtures".
- **R20:** tick mandatory; V14 battery B1, unit V, required false; limit warning, side low, `numberRaises: true`, number 1.25, unit V, printed "(>1.25V)". Same as before.
- **R22:** tick optional; V15 hoursAndMinutes, required false.
- **R23:** tick optional; V16 number, unit %, required false.
- **Search for R12:** the strings "R12", "V6", "V7", "PPO2 display" and "hours left" each occur 0 times in the file.

### Accounting of the source items and the order (by script: /tmp/claude-1000/s/999080772659/scratchpad/sw3/check-sources/items.py)
- before.md: 43 numbered items, 42 placed. KISS S1.5 is missing.
- Sheet: 43 of 43 placed. KISS S1.5 is on R20 as `merged`.
- Comparing the placements of every item, header and "other" text between before.md and the sheet, the only difference is the added line `KISS S1.5 ['R20:merged']`.
- Row order, as-he-answered: R1 … R11 R50 **R12** R13 … R49.
- Row order, sheet: the same without R12. Nothing else moved, and the generated file has the same order.

### Arnaud and History lines (by script)
- From as-he-answered to the sheet, the only differences are:
  - R12's `Arnaud:` line, gone with its block;
  - R20's added History line.
- From before.md to the sheet, no `Arnaud:` or `History:` line differs.
- Blocks changed between before.md and the sheet: C1, C3, R4, R17, R20, R22, R23. All of them have an empty `Arnaud:` line, so no answered block was changed.
- His six lines Q41 to Q46 are identical to the task text and to HEAD.

### Scripts
- `cd /home/arnaud/Code/universal-ccr-checklist && python3 -I -B tools/content/sheet.py check docs/content/sidewinder.md`: exit **0**. It printed 10 lines, all `info` (check 12, found in claims: M1 to M10). No line is anything other than info.
- `python3 -I -B tools/content/sheet.py view docs/content/sidewinder.md /tmp/claude-1000/s/999080772659/scratchpad/sw3/check-sources/sidewinder.view.md`: "written", exit 0.
  - Open questions: 1 (Q9, because of `? (Q9)` on V17).
  - Answered: 43.
  - W1 row "Limits": "critical when above 13 mV | | warning when above 60 mV |".
- `python3 -I -B tools/content/generate.py folder docs/content /tmp/claude-1000/s/999080772659/scratchpad/sw3/check-sources/gen`: exit 0. It wrote app-texts.json, cell-types.json and sidewinder.json.
- The comparison scripts written in the scratch folder only read files.
- `git status` afterwards: unchanged (` M docs/HANDOFF.md`, ` M docs/content/sidewinder.md`, two untracked workflow scripts).

### Must be corrected
- none

### Should be corrected (for the main session; engineering, not a question for Arnaud)
1. **Say in the format that a required value counts only once its step is passed.**
   - D46 (a) says "the format says it", but neither FORMAT.md (l.550) nor docs/step-7/checklist-format.md (l.373, l.381) says it.
   - l.373 says the opposite for an optional step: "the value must be filled before the checklist is completed".
   - Read literally, the file makes V20 (R17) and V10 (R15) mandatory even when their optional step is skipped. That is more than Q43 and Q14 give.
   - One sentence in both files, saying the value is asked only when the step is marked as passed, would close it.
   - The sheet itself needs no change.

### Remarks
1. **Where an answer differs from or adds to REQUIREMENTS.md** (to propose to him before the file follows, D52 (f); REQUIREMENTS.md is not changed in this round):
   - **Q45 "b" (critical above 13 mV in air) against l.88.** l.88: "If the manufacturer's manual says that diving is "prohibited" outside the limit, it is a critical warning (red)." It sits under "Printed limits that are not about cells", and the manual's word is "DO NOT DIVE".
   - **Q45 against l.143.** l.143: "A value outside the range printed by a checklist is a warning". The Sidewinder range comes from the manual, not from a checklist.
   - **Q45 against l.148 and l.149.** Both say "The cell type has no upper limit". That is still true: the upper limit is on the checklist's column, not on the cell type.
   - **Q46 against l.127.** l.127 says "a value exactly on the tolerance is inside it" for the FX CCR only. Q46 agrees with it for these two limits and decides nothing about F2.
   - **Q43 against l.84.** l.84: "a checklist cannot be completed while a mandatory value is missing". It says nothing of a mandatory value on an optional step: Q43 and D46 (a) add that.
   - **Q41 and Q44** fit l.85 and add nothing.
2. **The REQ l.88 origin on C1** goes into the shipped file as a "requirements" source of a cell limit. If REQUIREMENTS.md later gets a sentence for the manual's ranges on cells, that origin should cite it instead.
3. **R9:** a mandatory step whose text shows an optional `{V1}` that may be empty. Presentation, for M5.
4. **R9 `Questions: Q6, Q41` and Q46 `Waits for: F2`** stay on answered questions. Both are accepted by check and harmless, and the file carries R9's question list.
5. **C1 is now critical, and the edges of C1 and C3 are no longer open.** The tests of the rules on the shipped files that expected an open level or edge must follow (drafter's point 3, D54 (a)). I did not check this, because it is outside the sheet.

### Not checked
- The other checker's lens: each of his answers against what was written for it, word by word.
- Rows not changed in this round, beyond the item accounting and order.
- tools/check.sh: not run, as instructed.
- The scans: not needed.

### Questions for Arnaud
none

**Verdict:** every changed value, limit, level, side, edge and text matches its source; check exits 0; R12 is fully gone from the sheet and the file; KISS S1.5 is accounted for on R20. One should-correct for the main session: the format's definition of `required` on an optional step.
