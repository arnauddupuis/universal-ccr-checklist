## Domain check: the Sidewinder sheet after the six waiting answers (FORMAT.md version 3)

**Verdict: hold for one correction.** Row R50 starts with a lower-case letter, which REQUIREMENTS.md line 105 forbids. Every other changed value, limit and unit matches its source, and the generated file carries exactly what the sheet says.

### 1. What I checked
- **Sheet:** /home/arnaud/Code/universal-ccr-checklist/docs/content/sidewinder.md, on `main` at a94a229 with uncommitted changes. The before-copy /tmp/claude-1000/s/825097398976/scratchpad/sw2/sidewinder.before.md is byte-identical to `HEAD:docs/content/sidewinder.md` (`cmp` says so).
- **Changed blocks (19):** the head, C1, C3, R1, R2, R4, R9, R10, R11, R22, R42, Q45; added R50, R51, Q46; removed N1, N2, R39, R43 (V4 removed inside R9).
- **Generated file:** /tmp/claude-1000/s/825097398976/scratchpad/sw2/check-sources/gen/sidewinder.json, compared field by field with the sheet for every changed row and column.
- **Order:** all 42 rows of the list, against the answers on places.
- **Source items:** 14 PROTEC items, 29 KISS items, 8 header fields and 7 other printed texts.
- **Answer lines:** every `Arnaud:` and `History:` line of the sheet, by script.

**Totals for section 2:** 33 items. 28 confirmed (including the five "Removed" lines), 0 not sourced, and 5 with a finding: one "differs" (R50, against REQUIREMENTS.md line 105) and four "confirmed" that carry a remark (items 8, 16, 19, 26).

### 2. Items, status and source
1. R1 `Source: merged, KISS header "NAME:"`. The transcription header has "NAME:". Merge origin is ANSWER Q4 "Yes"; the REQ quote is on line 207. **Confirmed.**
2. R2 `Source: merged, KISS header "DATE:"`. Same sources. **Confirmed.**
3. N1 and N2 removed. Q4 is answered, so they may stay in its `About` (FORMAT line 723). **Confirmed.**
4. R4 V1 type `number`. Printed "PLANNED DEPTH:". **Confirmed.**
5. R4 V1 unit `m or ft`. REQUIREMENTS.md line 37: "the Imperial setting only changes depths to feet." **Confirmed.**
6. R4 V1 required `? (Q41)`. Q41 is open. **Confirmed.**
7. R4 V1 origin `REQ "the Imperial setting only changes depths to feet."`. Found on line 37. **Confirmed.**
8. R4 V1 origin `ANSWER Q9`. **Confirmed, with a remark.** Q9 (b) "Only the unit used" is about the printed words in the texts, and the Q9 question itself says of the depth fields "nothing to answer for them". The unit rests on line 37 alone. See "Should be corrected", point 1.
9. R9 text `{V1}`. ANSWER Q6 "Yes" (one value). FORMAT line 496 / D47 (2) let a step name a header value. **Confirmed.**
10. R9 `Value: none`. Origin ANSWER Q6, as check 23 requires (KISS S1.2 has a value to write). **Confirmed.**
11. R9 `Questions: Q6, Q41`. Q41's `About` is R4, R9. **Confirmed.**
12. V4 removed. It was replaced by V1, and no `About` names it. **Confirmed.**
13. R10 text "Check age of sensors". This is the drafter's wording (PROPOSED). The printed item KISS S1.3 is "My sensors are ________ months old." The blank is dropped as FORMAT line 493 / D47 (7) require. **Confirmed.**
14. R10 V5 `cell age from installation, months, filled by the application, per cell`.
    - The type comes from ANSWER Q11 "c".
    - "months" comes from PRINTED KISS S1.3 "months old.".
    - "per cell" and "filled by the application" are required by FORMAT lines 549 and 551.
    - The generated file has `required:false`, `perCell:true`.
    - **Confirmed.** (Remark 5: Q10 had left R10 among the mandatory values.)
15. R10 `Limit V5: none`. FORMAT line 551: the age is judged by the cell-type levels only. **Confirmed.**
16. R11 `merged, KISS S2.5`, printed "I have turned my displays on.". The printed text equals the transcription (line 269). ANSWER Q25 "a" = "Yes: keep only R11". **Confirmed, with a remark:** the generated file does not carry `Source` lines, so this is a sheet-only check.
17. R39 removed. Same answer, Q25. **Confirmed.**
18. R22 V15 `hours and minutes, none, optional`.
    - "hours and minutes" comes from ANSWER Q19 "a) duration in hours and minutes".
    - "optional" comes from ANSWER Q10 "Optional: … R22 …".
    - The generated file has `hoursAndMinutes`, `required:false`.
    - **Confirmed.**
19. R42 `merged, KISS S2.8` (whole item). The printed text equals the transcription (line 301). It rests on ANSWER Q26 "a) Yes … b) No" and on decision D46 (c), which writes R42 as the whole KISS item. **Confirmed, with a remark:** treating the second sentence, "I have verified the sensor readings in air.", as part of the oxygen flush comes from D46 (c), not from his words (see Remarks).
20. R43 removed. **Confirmed** by Q26 (b) "No" and D46 (c).
21. C1 limit level `? (Q45)`. Q45 asks "Above 13 mV in air". **Confirmed.**
22. C1 side "above". Q31 asked about "a reading above 13 mV", and he answered "a) Yes". **Confirmed.**
23. C1 edge `? (Q46)`. **Confirmed.** Neither M6 nor his answer says whether 13 itself raises the level, and F2 is open.
24. C1 number 13 and unit mV.
    - Quote M6 says "between 9 and 13". It matches the claim (kiss-manual-r5, page 27, quote_found true).
    - Page 34 of the manual gives "10 mV +/‐ 3 mV in air", also 13.
    - Part WP1 holds `cell millivolts in air, mV`.
    - **Confirmed.**
25. C3 limit level `warning`. His Q31 (b) "Orange", and REQUIREMENTS.md line 89: "warning (in orange)". Q45 as written and as sent asks about air only. **Confirmed under the brief's reading.** See Remark 1 on D50 (f).
26. C3 side, edge and number 60 mV.
    - Quote M7 says "35‐ 60 mV" (claim on page 33).
    - The claims also give 35 to 65 mV for the Shearwater Petrel (rev D, page 33; Petrel 3, page 56).
    - REQUIREMENTS.md line 103: "the lower of the high ends", so 60.
    - **Confirmed.** The other 60 mV sentence of page 33, "valid millivolt range for calibration is 30‐ 70 mV", is a calibration range and is not used.
27. Low ends (9 and 35 mV) not written. Decision D47 says so (R12 is filed and not sent). **Confirmed.**
28. R24 V17 unit stays `? (Q9)`. FORMAT line 571: "no sheet writes it before that yes". **Confirmed.**
29. R50 note text. It equals M6 (check 13 passes), and its `Why` origin ANSWER Q31 (a) "Yes" is right. **Differs:**
    - REQUIREMENTS.md line 105: "A sentence always starts with a capital letter, in the whole application."
    - The text starts "safe to dive if …", because M6 cuts the sentence after its subject. The claim reads "The K‐22D sen‐ sors are safe to dive if …".
30. R51 note text "Good sensors should be in the range of 35‐ 60 mV at sea level in 100% oxygen.". It equals M7, and its `Why` origin is ANSWER Q31. **Confirmed.**
31. Q45 `About` changed from R11, R42 to C1. C1 holds its mark, and its `Arnaud:` line is empty. **Confirmed.**
32. Q46. It waits for F2, quotes Q31, M6 and M7, asks one yes-or-no question and proposes no answer. **Confirmed.**
33. Head: `Last numbers` R51, V20, Q46, and `Removed` adds N1, N2, V4, R39, R43. Check 7 passes. **Confirmed.**

**Generated file against the sheet** (by script):
- C1: level undecided Q45, side high, `numberRaises` undecided Q46, 13 mV, sources M6 page 27 and Q31.
- C3: level warning, side high, `numberRaises` undecided Q46, 60 mV, sources M7 page 33 and Q31.
- V1: `unitBySetting` depth, required undecided Q41.
- V5: `cellAgeFromInstallation`, months, `perCell`, `required:false`.
- V15: `hoursAndMinutes`, unit null, `required:false`.
- V17: unit undecided Q9, required true.
- R9: text holds `{sidewinder.V1}`.
- R50 and R51: notes with their parents.
- All identical to the sheet.

### 3. Order and source items
- **Generated order:** R8 R9 R10 R11 R50 R12 R13 R14 R15 R16 R17 R18 R19 R20 R21 R22 R23 R24 R25 R26 R27 R28 R29 R33 R30 R31 R32 R34 R35 R36 R38 R40 R41 R42 R51 R37 R44 R45 R46 R47 R48 R49.
- **Places against his answers:**
  - Q12: R11 at the place of KISS S1.4.
  - Q16: R20 between R19 and R21.
  - Q20 and Q36 (b): R33 between R29 and R30.
  - Q21: R35 at the place of KISS S2.3.
  - Q23 (b): R38 kept.
  - Q24 (b): R37 after R42. Only R51, a note of R42, stands between them.
  - Q25: R39 gone.
  - Q26: R43 gone.
  - Q37: R44 directly after R37. Before, the order was R42 R37 R43 R44; letter (a) "after R43" now lands in the same place.
  - R32 starts the second KISS sheet after the Protec assembly (REQUIREMENTS.md line 207).
  - All confirmed. Check 34 passes.
- **Every source item is accounted for**, each in exactly one place, by script over the `Source:` and `Item:` lines:
  - PROTEC: 14 of 14 items.
  - KISS: 29 of 29 items. S1.11 is split between R18 and N8; S2.4 is split between R37 and R38.
  - KISS S1.4, S1.13, S2.1, S2.3, S2.5 and S2.8 are merged into R11, R20, R33, R35, R11 and R42.
  - Headers: 8 of 8 (Diver, Date, NAME, DATE, DIVE LOCATION, PLANNED DEPTH, PLANNED SET POINT, TODAY’S DIVE NUMBER).
  - Other printed text: "INITIALS", "↓", "53", "54" and "PROTEC DIVE CENTERS" are N blocks. The two KISS notes are R32 and R49. The titles and footer are origins of the source and list lines.

### 4. Scripts
- **Check:** `cd /home/arnaud/Code/universal-ccr-checklist && python3 -I -B tools/content/sheet.py check docs/content/sidewinder.md` printed only the 10 `info: check 12` lines for M1 to M10. **Exit 0.**
  - M6 locator: "Page 27 (PDF page 27)". M7 locator: "Page 33 (PDF page 33), 'Shearwater Computers', 'Calibrate'". Both match the `Page` lines of the Quote blocks.
- **Generator:** `python3 -I -B tools/content/generate.py folder docs/content /tmp/claude-1000/s/825097398976/scratchpad/sw2/check-sources/gen` wrote app-texts.json, cell-types.json and sidewinder.json. **Exit 0.**
- **View:** `python3 -I -B tools/content/sheet.py view docs/content/sidewinder.md /tmp/claude-1000/s/825097398976/scratchpad/sw2/check-sources/sidewinder.view.md` printed "written". **Exit 0.**
  - It shows "? (Q45) when above 13 mV (exactly 13 mV: ? (Q46))" and "warning when above 60 mV (exactly 60 mV: ? (Q46))".
  - It lists 8 open questions: Q9, Q10, Q41 to Q46.
- **My own scripts (inline Python, read only):**
  - The before-copy equals HEAD.
  - Block-by-block comparison of `Arnaud:` and `History:` lines: none changed. Lines went from 111 to 110 (N1, N2, R39 and R43 left, all with empty lines; R50, R51 and Q46 added). No `History:` lines before or after.
  - Every changed block had an empty `Arnaud:` line before. L1's line is empty, so rows may be added and removed.
  - The item-to-row map of section 3.
  - The claims of the slug `sidewinder` in docs/step-3/evidence/claims.json.
- `tools/check.sh` was not run, as the brief asks.

### 5. Format points (what the script does not check)
- The drafter's claim "nothing the format cannot write" is true.
- The answered Q9 cannot get `Waits for: W9`: its `Arnaud:` line is filled, so FORMAT line 53 forbids the change.
- R9 (`Value: none` plus the header placeholder) follows FORMAT line 496.
- R10 (no placeholder for a value the application fills) follows FORMAT line 493.
- Column limits after `Part` follow FORMAT line 333.
- The edge word `at ? (Qn) or above` follows FORMAT lines 606 to 609.
- **One row is bent to fit:** R50. A Quote block may only be cited `as printed` (FORMAT line 463), and M6 is a piece of a sentence, so the row shows a lower-case fragment.

## Must be corrected
1. **R50:** its text starts with a lower-case letter, which REQUIREMENTS.md line 105 forbids ("A sentence always starts with a capital letter, in the whole application."). It is also a fragment: "AND they …" has no subject in view, because "The K‐22D sensors are" was cut. The format allows two ways out; choosing one is a presentation decision for the main session:
   - a `new` row with PROPOSED words and origins `MANUAL M6` plus ANSWER Q31 (FORMAT line 463);
   - a Quote block on another verified KISS sentence that starts with a capital. Page 29: "When you open up your new K‐22D sensors, they will have a millivolt reading between 9 and 13 millivolts. As long as they are in that range, they are safe to use." (claim found, quote_found true).

## Should be corrected
1. **R4 V1:** the origin `ANSWER Q9` does not give the depth unit. Q9's own text says the depth fields had "nothing to answer", and (b) is about the printed words. The REQ origin on line 37 is enough.

## Remarks (for the main session)
1. **Level of the oxygen limit (C3).** D50 (f) says "the level of the limits of Q31 is `? (Q45)`" (plural), and D46 (i) describes Q45 as "above the ranges of the KISS manual". But Q45 as written on the sheet, and as sent on 2026-12-06, asks "Above 13 mV in air" only. M8 ("DO NOT DIVE!!!!") is on page 27, the page of the air range. Page 33 (M7) gives "35‐ 60 mV" and "valid millivolt range for calibration is 30‐ 70 mV", and no "do not dive" was found among the verified claims. C3 = `warning` follows the brief and his unasked "Orange". If D50 (f) is meant literally, C3 becomes `? (Q45)` and Q45's question must be widened. That question was already sent.
2. **Where an answer and REQUIREMENTS.md must be quoted side by side:**
   - Q9 (a) "by the Metric/Imperial setting" against line 37 ("the Imperial setting only changes depths to feet"). This is W9 (a).
   - Q31 (b) "Orange" against line 88 ("If the manufacturer's manual says that diving is "prohibited" outside the limit, it is a critical warning (red).") and M8. This is Q45.
   - The C1 and C3 high ends against line 148 ("The cell type has no upper limit in air.") and line 149 ("The cell type has no upper limit in O2."). This is not a contradiction: the limit belongs to the column, not the cell type. But line 143 speaks of "the range printed by a checklist", and this range comes from the manual.
   - Q24 (b) and Q36 (b) against line 207 (the KISS order leads). This is W9 (c).
3. **Q46 waits for F2.** F2's examples are printed forms ("between 10 and 14 mV"); M6 and M7 are manual sentences. When F2 is answered, check that its answer is read as covering the ranges of a manual too.
4. **R51 sits between R42 and R37,** so R37 is no longer literally "right after R42" (Q24 (b)). R51 is a note shown with R42, which is what Q24 (b) intends.
5. **R10:** Q10 left R10 among the "mandatory" values. With Q11 "c" the diver types nothing, and the format makes the value never required (D46 (d), D47 (6)). D46 (d) also says R10 "keeps … its text"; the text lost its blank under D47 (7) and FORMAT line 493.
6. **R42:** the KISS sentence "I have verified the sensor readings in air." is now part of the oxygen-flush step. That comes from D46 (c), not from his words; Q26 (b) only says "No" to two rows.
7. **R51 spacing:** R51 keeps the manual's "35‐ 60". The spelling rule (line 105) names the paper forms only.
8. **Additional information:** his note to Q26 ("we make sure that the reading is ok or we calibrate the sensors in pure oxygen") agrees with the merge into R42 and decides nothing else.

## Not checked
- Other blocks unchanged by this round: their state is the one reviewed in docs/step-7/reviews/sidewinder-answers-1/.
- The word-for-word comparison of his answers: that is the other checker's lens.
- docs/step-7/views, tools/check.sh, and anything under .claude/worktrees.

## Questions for Arnaud
none. Q45 and Q46/F2, already open or sent, cover the open points. The D50 (f) point above is for the main session.

**Verdict:** hold for one correction (R50 must start with a capital letter, REQUIREMENTS.md line 105). Every other changed value, limit, order and source item is confirmed.
