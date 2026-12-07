## Report: Arnaud's answers applied to /home/arnaud/Code/universal-ccr-checklist/docs/content/sidewinder.md

### The check
- `cd /home/arnaud/Code/universal-ccr-checklist && python3 -I -B tools/content/sheet.py check docs/content/sidewinder.md`: **exit 0**. It printed only the 10 `info: check 12` lines for M1 to M10 (claims of sidewinder, kiss-manual-r5). The last two lines are `...:83: info: check 12 [M9] ...` and `...:89: info: check 12 [M10] ...`.
- `python3 -I -B tools/content/sheet.py view docs/content/sidewinder.md /tmp/claude-1000/s/825097398976/scratchpad/sidewinder-answers/drafter/sidewinder.view.md`: exit 0. I read the view. It lists 7 open questions (Q4, Q9, Q10, Q19, Q41, Q42, Q43) and 34 answered ones.
- `diff /tmp/claude-1000/s/825097398976/scratchpad/sidewinder-answers/sidewinder.his-lines.md docs/content/sidewinder.md | grep -c '^[<>]'`: **306**.
- A script compared every block that has a filled `Arnaud:` line (R12 and the 38 questions): all are byte-identical to his file. In Q40 only the empty line before the new Q41 was added. No `Arnaud:` or `History:` line was written or changed. The only new `Arnaud:` lines are the empty ones of N8, Q41, Q42 and Q43.
- Head: `Last numbers: L1 S1 R49 V20 Q43 O0 B1 W1 C4 M10 N8`, `Removed: Q33, Q35, V13`.

### Answer by answer
| Q | His words | What they decide | What I wrote, and where / why nothing |
|---|---|---|---|
| Q1 | "c" | The About tab names both documents | KISS `Document: "Predive Checklist, ORCA SPIRIT ‐ SPIRIT LTE ‐ SPIRIT SIDEWINDER MANUAL"`. Origins: PRINTED KISS other "Predive Checklist", MANUAL M5, ANSWER Q1, PROPOSED. Joining the two names with ", " is my proposal: the format has one `Document` line. |
| Q2 | "b" | List title | L1 `Title: "Predive Checklist"` (PRINTED KISS other, ANSWER Q2) |
| Q3 | "a" | One section, no title, as drafted | Nothing to change |
| Q4 | "Yes" | KISS "NAME:"/"DATE:" are the same fields as R1/R2 | **Not written.** Writing it means `merged, KISS header` on R1/R2 and removing N1, N2. But the answered Q4 has `About: N1, N2`, and removing those blocks fails check 36.about-exists. N1 and N2 keep `Kept: ? (Q4)`. See "What the format cannot write". |
| Q5 | "Yes" | Dive Buddy is added | Origin ANSWER Q5 on the Why of R7 |
| Q6 | "Yes" | One value for R4 and R9 | **Not written**: the format cannot share one value between a header row and a step. His Q10 answer also gives them different requirements (see Q41). V1 and V4 stay separate. |
| Q7 | "bar (the setpoint is ... the commonly accepted value is 1.3)" | Unit bar | R5 `V2: number, bar, optional` (ANSWER Q7, ANSWER Q10). The 1.3 is additional information and decides nothing. |
| Q8 | "a (it's important ... we don't have to manage it)" | Counts the dives of the day | R6 `V3: number, none, optional` (ANSWER Q8, Q10) |
| Q9 | "a) by the Metric/Imperial setting. b) Only the unit used. The exception being PO2..." | (a) Weight follows the setting. (b) Texts show only the unit used | R9 text loses "feet/meter". R24 text loses "lb/kg". In R40 and R41, "PSI/BAR" becomes "bar". Each Why cites ANSWER Q9. **The units of V1, V4 and V17 stay `? (Q9)`**: the format has no metres, feet, kg or lb. |
| Q10 | "Optional: R4, R5, R6, R16, R22, R23. The others are mandatory." | Required or optional for each value | optional: V2, V3, V11, V15 (third part only), V16. required: V8, V9, V10, V17, V18, V19. All carry `Origin: ANSWER Q10`. **Left:** V1 and V4 (they meet Q6, so now `? (Q41)`); V5 (meets Q11); V6 and V7 (R12 has a filled line, so I cannot touch it). |
| Q11 | "c" | The application shows each cell's age from its installation date | **Not written**: the format has no row value computed by the application. R10 is unchanged and V5 keeps `? (Q10)`. |
| Q12 | "Yes" | KISS S1.4 merged into R11 at this place | R11: `merged, KISS S1.4` with its Printed line, Why + ANSWER Q12. `Place: ? (Q12)` removed. |
| Q13 | "Yes" | The PPO2 display is the dive computer | Nothing writable: R12 has a filled line. See R12 and Q42. |
| Q14 | "a) yes b) yes for each" | R15, R16, R17 optional; R17 gets a text field | `Step: optional` (ANSWER Q14) on R15, R16, R17. R17 gets `Value V20: text, none, ? (Q43)` and `Label V20: "Mixtures"` (ANSWER Q14 + PROPOSED; the label is my wording). |
| Q15 | "b" | Hours used only | R18 cites `changed, KISS S1.11 part "My absorbent has been used for ________ hours,"`. Its text becomes "Check that absorbent has been used for {V12} hours". V13 removed. New N8: `KISS S1.11 part "which means that I have ________ hours left on it."`, `Kept: no` (ANSWER Q15). |
| Q16 | "Yes" | KISS S1.13 merged into R20 at this place | R20: `merged, KISS S1.13` with Printed and Why (ANSWER Q16). Place removed. |
| Q17 | "Yes a warning (orange)" | Exactly 1.25 V is a warning | `Limit V14: warning when at or below 1.25 V` (PRINTED, REQ, ANSWER Q17). It decides this row only; F2 stays open. |
| Q18 | "none" | No label | `Label V14: none`, with `Questions: Q18` on R20. A `none` takes no origin. F6 stays open. |
| Q19 | "a) duration in hours and minutes. b) It is a percentage" | (a) Surface interval as h+min. (b) CNS in % | V16 `number, %, optional`. **V15 becomes `? (Q19), ? (Q19), optional`**: the format has no duration in hours and minutes. |
| Q20 | "Yes they are the same step (Protec wording is better)" | KISS S2.1 merged into R33 | R33: `merged, KISS S2.1` with Why (ANSWER Q20, Q36) |
| Q21 | "Yes" | KISS S2.3 merged into R35, here | R35: `merged, KISS S2.3` with Why. Place removed. |
| Q22 | "a" | Tick only | R35 and R37: `Value: none` (ANSWER Q22). `Limit: none` (ANSWER Q22) after each Protec printed limit. |
| Q23 | "a) Yes. b) Yes. Additional information: ..." | KISS S2.4 sentence 1 merged into R37; R38 kept | R37: `merged, KISS S2.4 part ...` with Why (ANSWER Q23). R38 unchanged. |
| Q24 | "b (Protec order makes a lot more sense...)" | R37 right after R42 | R37 moved after R42, with `Place: moved` (ANSWER Q24) |
| Q25 | "a" | Keep only R11; R39 goes | **Not written**: removing R39 fails check 36.about-exists, because the answered Q25 and Q38 name R39. R39 is unchanged and KISS S2.5 stays on R39. |
| Q26 | "a) Yes (Keep Protec word only). b) No. Additional information: ..." | (a) KISS "I’ve calibrated the sensors in oxygen." merged into R42. (b) Not two rows, so R43 is not a row of its own | (a) written: R42 `merged, KISS S2.8 part "I’ve calibrated the sensors in oxygen."`, Why + ANSWER Q26, `Place: ? (Q26)` removed. (b) **Not written**: removing R43 fails check 36.about-exists (answered Q26 names R43). R43 is unchanged. |
| Q27 | "Yes" | R46 is the pre-breathe | `Step: optional` (ANSWER Q27, REQ "The step can stay unticked when the checklist is completed") and `Role: pre-breathe` (ANSWER Q27) |
| Q28 | "Yes" | Keep going on R46 | `Duration: 5 min, minimum, keep going yes` (PRINTED, ANSWER Q28). It decides this row only; F17 stays open. |
| Q29 | "b" | R47 is a reminder in place | `Kind: reminder`, Why + ANSWER Q29 + REQ on reminders in place, `Hardware: always` |
| Q30 | "I answered in Q10" | Nothing about ticks: Q10 is about values | Nothing written. The other steps stay `mandatory` as drafted. |
| Q31 | "a) Yes. b) Orange (it should not happen but could)" | Show the KISS ranges 9–13 mV in air and 35–60 mV in oxygen; above 13 or above 60 is orange | **Not written**: format gap (see below). R11 and R42 are unchanged. |
| Q32 | "Yes" | No initials | N3 and N7: `Kept: no` (ANSWER Q32) |
| Q34 | "a" | Words to confirm only | `Limit: none` (ANSWER Q34) after the KISS printed limits of R35, R37, R40, R41 and R45 |
| Q36 | "b" | R33 goes between R29 and R30 | R33 moved, with `Place: moved` (ANSWER Q36) |
| Q37 | "a (the Protec style)" | R44 stays after R43 | `Place: ? (Q37)` removed. R44 is now at its Protec place (after R37, R43). `Questions: Q37` added. |
| Q38 | "None they are ok" | No KISS words changed | Nothing |
| Q39 | "Yes" | Logo and page numbers left out | N4, N5, N6: `Kept: no` (ANSWER Q39) |
| Q40 | "Yes" | Header order kept | Nothing |
| R12 remark | "That field is never going to be filled, it's useless. We should have a field to input the current voltage of the battery (like my manual addition on the Protec sheet). It's redundant with R20 (which is much better)" | It disagrees with Q10, which puts the values of R12 among "The others are mandatory". Nothing is decided. | R12 is untouched. **What would change if he confirms:** R12 removed (KISS S1.5 becomes `merged, KISS S1.5` on R20, with Printed and Why citing the answer); V6 and V7 removed; and, because the answered Q10 and Q13 name R12, the same check 36 blocker applies. The main session first moves his words to a `History:` line. Asked as Q42. The voltage field he wants is already V14 on R20. |

### Rows merged, moved, removed, turned into a reminder; order
- Merged (Protec words kept):
  - KISS S1.4 into R11
  - KISS S1.13 into R20
  - KISS S2.1 into R33
  - KISS S2.3 into R35
  - KISS S2.4, first sentence, into R37
  - KISS S2.8, first sentence, into R42
- Moved: R33 (Q36) and R37 (Q24).
- Turned into a reminder: R47.
- Removed: value V13 only. N8 added.
- Not removed, because check 36 blocks it: R39 (Q25), R43 (Q26 b), N1 and N2 (Q4).
- Order of L1: R1 R2 R3 R4 R5 R6 R7 | S1: R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19 R20 R21 R22 R23 R24 R25 R26 R27 R28 R29 R33 R30 R31 R32 R34 R35 R36 R38 R39 R40 R41 R42 R37 R43 R44 R45 R46 R47 R48 R49.

### What the format cannot write
1. **Removing a block that an answered question names** (Q4 for N1/N2; Q25 and Q38 for R39; Q26 for R43; and R12 if Q42 is "yes"). Check 36.about-exists (sheet.py line ~1920) does not accept identifiers listed in `Removed`. FORMAT.md, "Questions": "`About` lists the blocks the question is about, by identifier". Neither FORMAT.md nor the script says what happens once such a block is removed. Until this is solved, the view shows R39 and R43 as rows although Q25 and Q26 are listed as answered. Only Q4 shows as open ("? (Q4) is still written in N1, N2").
2. **One value shared by a header row and a step** (Q6, V1/V4). FORMAT.md: "A value placeholder names a value of the row, or of a row above it through Parent for a sub-step" (check 18), and headers have no `Parent`.
3. **A unit that follows the Metric/Imperial setting; metres, feet, kg, lb** (V1 and V4 depth, V17 weight; Q9 a). FORMAT.md: "The units are a closed list. A unit that is not on it is written `? (Qn)`; the list grows only with a new version of this format." The `UNIT` line holds mV, V, bar, %, s, min, h, months, years.
4. **A duration in hours and minutes as a typed value** (V15, Q19 a: "duration in hours and minutes"). The TYPE list has number, choice, text, date… and no duration type. A number takes a single unit.
5. **A value shown by the application per cell from the installation date** (R10, Q11 c). The format has no row value filled by the application outside a worksheet. FORMAT.md, "Values and their limits": the types are typed answers; `Formula` exists only in worksheet parts.
6. **Limits from the manual on the millivolt columns** (Q31: 9–13 mV in air, 35–60 mV in oxygen, orange above). R11 and R42 are `Value: none` + `Fills`. FORMAT.md: "The script refuses a `Printed limit` on a row that has `Value: none` and a `Fills` line". The columns of a defined worksheet (WD1) take only `Part`: `Limit` is allowed in a Column "when the worksheet is a `printed table`". And `Printed limit` cannot cite a manual (`M<n>` does not end with a quoted string). The text to show for the ranges is not decided either.

### Where an answer adds to or differs from REQUIREMENTS.md
- **Q9 a** "by the Metric/Imperial setting" (weight), against line 37: "the Imperial setting only changes depths to feet."
- **Q24 b** (positive check after the O2 flush, Protec order) and **Q36 b** (R33 at the Protec place), against line 207: "When the two documents order things differently the KISS order leads, except for the gases, where the Protec order makes more sense: the millivolts in air first, then the oxygen flush." His additional information in Q26 is wider: "For things that are in both checklist, Protec's one should have the priority."
- **Q22 a** (tick only on R35 and R37, which print a PO2 limit), against line 208: "More generally, when a checklist prints a limit but no blank to write the value (...), the pre-configured checklist adds a field to record the value." Also line 88: "a value outside a range printed by a checklist is a warning also for ... PO2."
- **Q34 a** (no warning on "the cylinder is full"): it is consistent with REQUIREMENTS.md. It answers F21 for this sheet only.
- **Q31 b** (above 13 mV in air or 60 mV in O2 is orange), beside line 148: "The cell type has no upper limit in air." and line 149: "The cell type has no upper limit in O2." This is a checklist range from the manual, which line 143 allows ("A value outside the range printed by a checklist is a warning"), but the range comes from the manual, not from the form.

### Points for the main session
- **Presentation:**
  - The joined Document text (Q1).
  - "bar" written in the texts of R40 and R41; the unit removed from the texts of R9 and R24, which shows the unit only if the field shows its own unit.
  - The CNS "%" (R23) is shown only by the field.
  - The proposed label "Mixtures" (V20).
- **Q30:** "I answered in Q10" does not fit a question about ticks. Q10 names R16, R22 and R23 as optional, which may be meant for their ticks too. Not applied. Ask him again only if you want to.
- **His additional information:**
  - Q7 "the commonly accepted value is 1.3" could bear on a limit for V2.
  - Q8 "important for successive dives and decompression but we don't have to manage it".
  - Q23: "the positive check from Protec does not cover the counter lung not being twisted, it's actually a good step to have" (supports R38).
  - Q26: "flush the loop with oxygen and monitor the cell (smooth increase). When it's stable ... we calibrate the sensors in pure oxygen. Then we do the positive pressure check. I honnestly don't like KISS procedure, it's misleading. For things that are in both checklist, Protec's one should have the priority." This bears on the merge of R43 and on the general order rule.
- **General questions:** F2, F6, F16 and F17 stay open. His Q17, Q18, Q10 and Q28 decide this sheet only. Q34 and Q39 also answer F21 and F23 for this sheet; Q5 answers F24 for this sheet.
- R6 still lists `Questions: Q8` and R22 lists `Q10`; both are also cited as origins. I kept the lines on purpose: they record what each block was asked.

### Questions for Arnaud
Written on the sheet:

**Q41** (About: R4, R9): In Q6 you answered "Yes": one value for the planned depth of the header (R4) and of the step on the bailout system (R9). In Q10 you answered "Optional: R4, R5, R6, R16, R22, R23. The others are mandatory.", so R4 is optional and R9 is mandatory. Must the planned depth be written to complete the checklist? Yes or no.

**Q42** (About: R12, R20): On R12 you wrote: "That field is never going to be filled, it's useless. We should have a field to input the current voltage of the battery (like my manual addition on the Protec sheet). It's redundant with R20 (which is much better)". In Q10 the values of R12 are among "The others are mandatory", and in Q13 you answered "Yes": the "PPO2 display" is your dive computer. Is the KISS item of R12 then the same step as R20, so that R12 is no longer shown and R20 keeps its Protec words and its voltage field? Yes or no.

**Q43** (About: R17): In Q14 you answered "a) yes b) yes for each": R17 is optional and gets a text field for the other mixtures. When the diver ticks R17, must that field be filled? Yes or no.
