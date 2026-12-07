## Domain check: sources and values of /home/arnaud/Code/universal-ccr-checklist/docs/content/sidewinder.md after the drafter applied Arnaud's answers

### 1. What I checked
- **Scope:** `diff /tmp/claude-1000/s/825097398976/scratchpad/sidewinder-answers/sidewinder.his-lines.md docs/content/sidewinder.md` gives 306 changed lines. His file is byte-identical to `HEAD:docs/content/sidewinder.md`, checked with cmp. The sheet is not sealed. It has no `ok` line, no `## Validation` part, and `docs/content/VALIDATIONS.md` does not exist. So no sheet here is a validated source, and no check of blocks against an earlier `ok` commit applies.
- **Files I read:**
  - REQUIREMENTS.md, whole.
  - FORMAT.md, whole.
  - The KISS transcription `docs/step-5/research/sidewinder/kiss-predive-checklist.md` and the Protec transcription `docs/step-1/templates/sidewinder.md`.
  - The claims of slug `sidewinder` in `docs/step-3/evidence/claims.json` (M6, M7, M8).
  - `docs/content/cell-types.md` (levels LV3 to LV6, GR2), `docs/step-7/questions-for-arnaud.md` (F2, F6, F16, F17, F21, F23, F24), `docs/step-7/chat-2026-12-06-sidewinder.md`, decision D20, and plan P30 and A27.
- **Items:** 64 changed items were checked, each one listed in section 2, plus the order of the 49 rows and the 75 source items counted in section 3.

### 2. Items, status and source
Status words used: **confirmed**, **differs** (both sides quoted), **not sourced**. Every block is a draft, so no status is "validated sheet".

**Texts**
1. Source KISS `Document: "Predive Checklist, ORCA SPIRIT ‐ SPIRIT LTE ‐ SPIRIT SIDEWINDER MANUAL"`: **confirmed in its two parts.**
   - KISS other "Predive Checklist" (transcription lines 1 and 358).
   - M5, the same bytes (U+2010 hyphens), checked by script.
   - Q1 "c".
   - Joining the two names with ", " is PROPOSED and has no source.
2. L1 `Title: "Predive Checklist"`: **confirmed** (KISS other "Predive Checklist"; Q2 "b").
3. R9 text without "feet/meter": **confirmed** (Q9 b "Only the unit used"; REQ l.37 "the Imperial setting only changes depths to feet.").
4. R24 text without "lb/kg": **confirmed for the text** (Q9 b). The Why says "the weight follows the Metric/Imperial setting". That is Q9 a, and it **differs** from REQ l.37: "the Imperial setting only changes depths to feet." (see Remarks).
5. R40 and R41: "PSI/BAR" becomes "bar". **Confirmed** (REQ l.37 "every pressure is typed and shown in bar, also in Imperial"; Q9 b).
6. R18 text "Check that absorbent has been used for {V12} hours", with Source `changed, KISS S1.11 part "My absorbent has been used for ________ hours,"`: **confirmed** (Q15 "b"). Each part is found in item S1.11, and the script's check 19 passes.
7. N8 `KISS S1.11 part "which means that I have ________ hours left on it."`, `Kept: no`: **confirmed** (Q15 b). Together with item 6, every character of S1.11 is accounted for.
8. Printed lines added on R11 (KISS S1.4), R20 (S1.13), R33 (S2.1) and R35 (S2.3): **confirmed** against the transcription. The script's check 14 passes, and I compared each by eye with transcription lines 68, 169, 229 and 249.
9. Quoted parts of R37 (S2.4 first sentence) and R42 (S2.8 first sentence): **confirmed**. Each is found in its item (transcription lines 259 and 301).
10. N3, N7 `Kept: no` (Q32 "Yes"): **confirmed**.
11. N4, N5, N6 `Kept: no` (Q39 "Yes"): **confirmed**.

**Merges.** For each, I checked that the Why cites the answer and REQ l.207 "when both documents have the same step the Protec words are kept".
12. R11 + KISS S1.4: **confirmed** (Q12 "Yes").
13. R20 + KISS S1.13: **confirmed** (Q16 "Yes").
14. R33 + KISS S2.1: **confirmed** (Q20 "Yes they are the same step (Protec wording is better)").
15. R35 + KISS S2.3: **confirmed** (Q21 "Yes").
16. R37 + KISS S2.4 first sentence: **confirmed** (Q23 a "Yes").
17. R42 + KISS S2.8 first sentence: **confirmed** (Q26 a "Yes (Keep Protec word only)").

**Values**
18. V2 `number, bar, optional`: **confirmed** (Q7 "bar"; Q10 "Optional: … R5"; REQ l.37 "PO2 is always in bar").
19. V3 `number, none, optional`: **confirmed** (Q8 a; Q10 R6).
20. V8 `number, %, required`: **confirmed** (Q10 "The others are mandatory"; R13 is named in Q10's About). The type and unit are unchanged.
21. V9 `text, none, required`: **confirmed** (Q10, R14).
22. V10 `text, none, required`: **confirmed by Q10 (R15)**, but it sits on R15, whose step Q14 a made optional (see Remarks).
23. V11 `text, none, optional`: **confirmed** (Q10, R16).
24. V15 `? (Q19), ? (Q19), optional`:
    - "optional" is **confirmed** (Q10, R22).
    - The type stays a marker. Q19 a ("duration in hours and minutes") cannot be written, because TYPE (FORMAT l.965) has no duration type.
25. V16 `number, %, optional`: **confirmed** (Q19 b "It is a percentage"; Q10, R23).
26. V17 `number, ? (Q9), required`: "required" is **confirmed** (Q10, R24). The unit gap is confirmed: UNIT (FORMAT l.958) has no kg or lb.
27. V18 `number, bar, required` and V19 `number, bar, required`:
    - The unit is **confirmed** (REQ l.37).
    - "required" is **confirmed by Q10** (R40, R41).
    - REQ l.102 may bear on it: "when a step has a limit to confirm and a value to record …, ticking is mandatory and writing the value is optional". The sheet itself writes "the cylinder is full" as a `Printed limit` on R40 and R41. However, F16 in questions-for-arnaud.md gives "a cylinder pressure" as a blank that no sentence covers. This is a Remark, not a "differs".
28. V20 `text, none, ? (Q43)` on R17: the type is **confirmed** (Q14 b "yes"). Whether it is required is not given by any file (R17 is not in Q10's About), so Q43 is legitimate.
29. Label V20 "Mixtures": **not sourced**. It is PROPOSED; his answer gives the field, not the label.
30. V1 and V4 `? (Q41)`: Q10 gives V1 optional (R4) and V4 required (R9). The format keeps them as two values. See "Should be corrected" 2.
31. V13 removed, and `Removed: …, V13`: **confirmed** (Q15 b).
32. V5, V6, V7 still `? (Q10)`: left on purpose.
    - V5: Q11 c (the age is computed by the application) has no form in the format.
    - V6 and V7: R12 has a filled `Arnaud:` line, so it cannot change.

**Limits, labels, levels**
33. `Limit V14: warning when at or below 1.25 V`: **confirmed**, and it is exactly what the sources give.
    - Side: Protec S1.2 "(>1.25V)". Below 1.25 V is outside the printed range.
    - Level: REQ l.88 "a value outside a range printed by a checklist is a warning also for battery voltages". No file in scope gives a "prohibited" for this voltage (KISS S1.13 "Printed limits: none").
    - Edge: Q17 "Yes a warning (orange)" puts 1.25 V itself in the warning.
    - Nothing more is written: no info level and no critical level.
34. `Label V14: none`: **confirmed** (Q18 "none"; chat file: his "aaaah ok thanks", then the answer "none"). F6 stays open.
35. R35 and R37 `Value: none` with ANSWER Q22, and `Limit: none` (ANSWER Q22) after the Protec printed limits "(should hold .18/.19)" and "Check that cells maintain above 1.00":
    - **confirmed by Q22 "a"**;
    - **differs** from REQ l.208: "More generally, when a checklist prints a limit but no blank to write the value (…), the pre-configured checklist adds a field to record the value." With no value, REQ l.88 (PO2 outside a printed range is a warning) has nothing to judge.
36. `Limit: none` (ANSWER Q34) after the KISS printed states:
    - R35 "it maintains full vacuum pressure";
    - R37 "it maintains full pressure";
    - R40 "I have verified that the cylinder is full.";
    - R41 "checked that the cylinder is full.";
    - R45 "that it is full".

    All **confirmed**: Q34 "a" means words to confirm, no warning. They are consistent with REQ, which gives no number for a state.
37. R46:
    - `Step: optional`: **confirmed** (Q27 "Yes"; REQ l.93 "The step can stay unticked when the checklist is completed").
    - `Role: pre-breathe`: **confirmed** (Q27).
    - `Duration: 5 min, minimum, keep going yes`: **confirmed**. "5 min, minimum" is KISS S2.10 "for at least 5 minutes" and REQ l.93 "a full 5 minutes". "keep going yes" is Q28 "Yes". F17 stays open.
38. R47 `Kind: reminder`: **confirmed** (Q29 "b"; REQ l.100 "A reminder that is one step inside a checklist … is shown in place, without a tick."). `Hardware: always` is allowed on a reminder.
39. R15, R16, R17 `Step: optional`: **confirmed** (Q14 a "yes").
40. R7 Why + ANSWER Q5: **confirmed** (Q5 "Yes"; REQ l.101).
41. R37 duration `default, keep going yes`: unchanged by the move. **Confirmed**: REQ l.219 gives "we default to 3 minutes"; cell-types GR2 is 3 min, minimum; plan P30 offers "keep going".

**Order** (details in section 3)
42. R33 moved between R29 and R30 with `Place: moved`: **confirmed by Q36 "b"**.
    - It agrees with REQ l.207 "The Protec assembly steps go between the two sheets of the KISS checklist".
    - It **differs** from REQ l.207 "When the two documents order things differently the KISS order leads, except for the gases …". In KISS order, S2.1 is the first item of the second sheet.
43. R37 moved right after R42 with `Place: moved`: **confirmed by Q24 "b"**. It **differs** from REQ l.207: the exception there is only "the millivolts in air first, then the oxygen flush", and a positive check is not named.
44. R44 stays after R43 (Q37 "a (the Protec style)"): **confirmed**. It is also right after R37 and R43, in Protec order.

**Questions the drafter added**
45. Q41: may be avoidable (see "Should be corrected" 2).
46. Q42: legitimate as a record. It does not change R12.
47. Q43: legitimate.

All quotes of these three questions resolve: check exit 0, and I checked each by eye against the transcription.

### 3. Order and source items, counted against the transcriptions
**New order of L1:** R1 to R7 (header), then R8 to R29, R33, R30, R31, R32, R34, R35, R36, R38, R39, R40, R41, R42, R37, R43, R44, R45, R46, R47, R48, R49. This list comes from a script that compares the block order of the two files.

**Protec, 14 items:**

| Protec item | Row |
|---|---|
| S1.1 | R11 |
| S1.2 | R20 |
| S1.3 to S1.7 | R25 to R29 |
| S1.8 | R33 |
| S1.9 | R30 |
| S1.10 | R31 |
| S1.11 | R35 |
| S1.12 | R42 |
| S1.13 | R37 |
| S1.14 | R44 |

The full Protec order is now intact. Other Protec text:
- Header "Diver:" is R1 and "Date:" is R2.
- The table is W1.
- The title is the Document of Source PROTEC.
- The logo is N4.

**KISS sheet 1, 17 items:**
- S1.1 to S1.17 are R8 to R24, in order.
- S1.4 is merged into R11, S1.13 is merged into R20, and S1.11 is split between R18 and N8.

**KISS sheet 2, 12 items:**

| KISS item | Row |
|---|---|
| S2.1 | R33 (merged; now in the Protec assembly) |
| S2.2 | R34 |
| S2.3 | R35 (merged) |
| S2.4, first sentence | R37 (merged; now after S2.8, first sentence) |
| S2.4, second sentence | R38 |
| S2.5 | R39 |
| S2.6 | R40 |
| S2.7 | R41 |
| S2.8, first sentence | R42 (merged) |
| S2.8, second sentence | R43 |
| S2.9 to S2.12 | R45 to R48 |

KISS order is kept except for S2.1 and the first sentence of S2.4, which are Q36 and Q24.

**KISS header, 6 fields:**
- "NAME:" and "DATE:" are N1 and N2.
- The other four are R3 to R6.

**KISS other text:**
- "Predive Checklist" is the L1 title and the Document.
- "INITIALS" is N3 and "↓" is N7.
- "53" and "54" are N5 and N6.
- The MSL line is the Revision.
- The top note of page 54 is R32.
- The red line is R49.

Nothing is dropped. The script's check 19 also passes.

**Not applied, although answered:** Q4 (N1 and N2 should become `merged` on R1 and R2), Q25 a (R39 should go), and Q26 b "No" (R43 should not be its own row). R43 now stands after the positive check. That goes beyond his Q26 procedure ("flush … calibrate … Then we do the positive pressure check").

### 4. Scripts
- `cd /home/arnaud/Code/universal-ccr-checklist && python3 -I -B tools/content/sheet.py check docs/content/sidewinder.md`: **exit 0**. The output is the 10 lines `info: check 12 [M1..M10]`, all with source_id kiss-manual-r5. The locators match the Page lines of M1 to M10. No other line.
- `python3 -I -B tools/content/sheet.py view docs/content/sidewinder.md /tmp/claude-1000/s/825097398976/scratchpad/sidewinder-answers/check-sources/sidewinder.view.md`: **exit 0**. It shows "still open (7)", which are Q4, Q9, Q10, Q19, Q41, Q42, Q43, and "answered (34)".
- `/tmp/claude-1000/s/825097398976/scratchpad/sidewinder-answers/check-sources/blocks.py` (it only reads):
  - No `Arnaud:` or `History:` line changed: 105 lines before and 109 after; the 4 new ones are the empty lines of N8, Q41, Q42, Q43. There are 0 `History:` lines in both files.
  - No block with a filled `Arnaud:` line changed (R12 and the 38 questions; only the empty line after Q40 was added).
  - No block was removed.
- `diff … | grep -c '^[<>]'` gives 306.
- A Python read of claims.json, slug sidewinder, gives:
  - M6: page 27, "between 9 and 13".
  - M7: page 33, "35‐ 60 mV".
  - M8: page 27, "If even just one of these 3 items doesn't comply, DO NOT DIVE!!!!".
  - Two more claims, from `shearwater-petrel-revd` and `shearwater-petrel3-revb`: "35 - 65 mV".

### 5. The drafter's "format cannot write" points, checked against FORMAT.md and the script
1. **Removing a block that an answered question names: true.** sheet.py lines 1918 to 1921 accept only identifiers that exist, not those listed in `Removed`. FORMAT l.43 and l.40 forbid any agent to change an answered question. FORMAT l.420 says what Q4 needs (a header field `merged` on the header row "once Arnaud said so"). Only the removal of N1 and N2 is blocked; writing the merge itself is not.
2. **One value shared by a header and a step: true.** FORMAT l.465 and l.467 (placeholders through `Parent` only), and check 18 (l.890).
3. **Depth and weight units: true.** FORMAT l.520 and l.958.
4. **A duration in hours and minutes: true.** TYPE, FORMAT l.965.
5. **An age computed per cell on a row: true.** `Formula` exists only in Part and Column blocks (FORMAT l.750, l.1069).
6. **Manual mV ranges on R11 and R42: true.**
   - FORMAT l.318 (no `Printed limit` on a row with `Value: none` and `Fills`; check 33).
   - FORMAT l.1069 (limits in a Column only with `printed table`).
   - FORMAT l.1108 (`M<n>` does not end with a quoted string).
   - A Level block (FORMAT l.712) is per cell type and cannot hold a range of one model.

No row is bent to fit. Gaps are left as markers or as untouched rows, not forced into a wrong form.

### Must be corrected
- None in the written values. Every written number, unit, side, edge, level and duration matches its answer and its REQ sentence, except the REQ differences listed under Should. Those come from Arnaud's own answers, and the main session decides on them.

### Should be corrected (main session)
1. **Answered, but not applied because of check 36:** Q4, Q25 a and Q26 b. The view lists Q25 and Q26 as answered, yet it still shows R39 and R43 as rows. R43 now stands after the positive check. Until the format or check 36 changes, the sheet shows rows that his answers removed.
2. **Q41 may be avoidable under D20.**
   - Q10's words give V1 optional (R4) and V4 required (R9). The format keeps two values anyway.
   - If the value is one, R9 "mandatory" makes it required at completion.
   - V1 and V4 could carry ANSWER Q10 now, and the sharing could stay a format gap.
3. **Answers against REQUIREMENTS.md.** Quote both and ask him before REQUIREMENTS.md follows:
   - **Q22 "a"** against REQ l.208, "the pre-configured checklist adds a field to record the value", and l.88, "a value outside a range printed by a checklist is a warning also for … PO2". The sheet as written follows Q22.
   - **Q24 "b"** and **Q36 "b"** against REQ l.207, "When the two documents order things differently the KISS order leads, except for the gases, where the Protec order makes more sense: the millivolts in air first, then the oxygen flush." Q26's additional information, "For things that are in both checklist, Protec's one should have the priority", is wider than l.207.
   - **Q9 "a) by the Metric/Imperial setting"** (weight) against REQ l.37, "the Imperial setting only changes depths to feet." It is cited in the Why of R24.
   - **Q31 "b) Orange"** (above 13 mV in air) against REQ l.88, "If the manufacturer's manual says that diving is "prohibited" outside the limit, it is a critical warning (red)", and M8, "If even just one of these 3 items doesn't comply, DO NOT DIVE!!!!" (page 27, the 9–13 mV range of M6). Nothing is written yet.

### Remarks
- **Q31 is not writable, and when it becomes writable:**
  - The edges of "between 9 and 13" and "35‐ 60 mV" (is exactly 13 mV or 60 mV inside?) are given neither by his words nor by M6 or M7. They depend on F2 or on a question on this row.
  - claims.json also holds 35–65 mV for the Shearwater Petrel manuals (shearwater-petrel-revd, shearwater-petrel3-revb). By REQ l.103, "the lower of the high ends", the upper end is 60.
  - Below 9 mV in air and below 35 mV in O2 stay critical through LV5 and LV6 of cell-types.md. That is consistent with REQ l.143 ("the most conservative of the two applies") and l.148 and l.149 (no upper limit in the cell type).
- **V10 required on R15, whose step is optional** (Q10 plus Q14 a). Q10 lists R16 as optional but not R15. Q43 raises the same tick-versus-value point only for R17. Whether a required value is still required when its step is skipped is application behaviour, so it is for the main session, not a question.
- **REQ l.102 and V18/V19.** "A limit to confirm and a value to record … writing the value is optional" could be read as covering R40 and R41, whose "cylinder is full" the sheet writes as a `Printed limit`. F16 treats a cylinder pressure as uncovered, so I report it, not as "differs".
- **Q30 "I answered in Q10".** If Q10 also covers ticks, R22 and R23 would be optional steps; they are still `Step: mandatory`. Nothing is written, which is right.
- **Markers.** V15 still carries `? (Q19)` and V1, V4, V17 still carry `? (Q9)`, although both questions are answered. The view therefore lists Q9 and Q19 as open: these are format gaps, not his.
- **Presentation (D20):**
  - "bar" is kept in the texts of R40 and R41, while the units are removed from R9 and R24.
  - The proposed label "Mixtures" has no source.
  - The joined Document line is a proposal.
- **His additional information**, which decides nothing on this sheet:
  - Q7 "the commonly accepted value is 1.3" (V2 has no limit, which is right).
  - Q8 "we don't have to manage it".
  - Q23, which supports R38.
  - Q26, on the procedure and the Protec priority.

### What I did not check
- I did not run `tools/check.sh` (excluded by the task).
- No generated data files.
- No PDF or scan: only the transcriptions and the claims.
- I did not compare his answers with what was written for them word by word; that belongs to the other checker.
- The unchanged blocks only as far as they bear on the order and the merges.

### Questions for Arnaud
none. Q43 is the only point that no file answers (whether the R17 field must be filled), and it is already written on the sheet.

**Verdict:** Every written value, limit, level, duration, unit and text matches its source; nothing is invented and no row is bent to fit. The sheet still holds three answers that the format blocks (Q4, Q25, Q26 b) and five answers that differ from REQUIREMENTS.md (Q22, Q24, Q36, Q9 a, Q31 b), which the main session must take to Arnaud.
