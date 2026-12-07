## Correction pass on /home/arnaud/Code/universal-ccr-checklist/docs/content/sidewinder.md

### The check
- I ran `cd /home/arnaud/Code/universal-ccr-checklist && python3 -I -B tools/content/sheet.py check docs/content/sidewinder.md`.
  - It printed only the 10 `info: check 12` lines for M1 to M10 (claims of sidewinder, kiss-manual-r5). The last line is `docs/content/sidewinder.md:89: info: check 12 [M10]: found in claims of sidewinder: source_id kiss-manual-r5, locator Page 68 (PDF page 68), Sidewinder addendum, 'DSV—MOUTHPIECE:'`.
  - **Exit code: 0.**
- I ran `python3 -I -B tools/content/sheet.py view docs/content/sidewinder.md /tmp/claude-1000/s/825097398976/scratchpad/sidewinder-answers/drafter-corrections/sidewinder.view.md`. It exited 0, and I read the new Q42 there.
- I compared the filled `Arnaud:` and `History:` lines of the sheet with his file (sidewinder.his-lines.md). They are identical ("same-filled-lines"). I wrote and changed no `Arnaud:` or `History:` line.

### The findings, one by one
Neither checker had anything under "Must be corrected".

**Checker of the sources and values, "Should be corrected":**
1. **Q4, Q25 a and Q26 b are answered but not applied, because check 36 blocks the removals.** Not corrected. The fix needs a change to FORMAT.md or to check 36 of sheet.py, and that is the main session's decision. N1, N2, R39 and R43 are unchanged.
2. **Q41 may be avoidable: write V1 optional and V4 required from Q10.** Not corrected, because the two checkers disagree.
   - The other checker judged Q41 "Acceptable".
   - It also said that leaving V1 and V4 as `? (Q41)` "holds".
   - The sheet still has V1 and V4 as `number, ? (Q9), ? (Q41)`, and Q41 is unchanged.
3. **His answers against REQUIREMENTS.md (Q22, Q24 and Q36, Q9 a, Q31 b).** Not corrected. These are for the main session to take to him, and nothing on the sheet changes.

**Checker of his words, "Should be corrected":**
1. **Narrow Q42 to the clash with Q10.** Corrected: Q42 now offers a or b. The other checker had called Q42 "legitimate as a record" and did not object to rewording it.
   - The question no longer cites Q13 and drops its `Quote: ANSWER Q13`.
   - It keeps `About: R12, R20` and the quotes PRINTED KISS S1.5, PRINTED PROTEC S1.2 and ANSWER Q10.
2. **Settle what a required value means on an optional step that is skipped (R15 now, R17 with Q43) before Q43 is sent.** Not corrected. This is an engineering point for the main session. Q43 is unchanged.
3. **Decide whether to ask Q30 again with the case of R22 and R23.** Not corrected. The main session decides this. R22 and R23 are still `Step: mandatory`.
4. **Add the missing items to the first drafter's two lists.** These are report items, not sheet changes. They are listed below for the main session.

I acted on nothing that the checkers listed only as remarks. The label "Mixtures" with its origin ANSWER Q14 is unchanged.

### The new questions, as they now stand on the sheet
**Q41**
- About: R4, R9
- Question: In Q6 you answered "Yes": one value for the planned depth of the header (R4) and of the step on the bailout system (R9). In Q10 you answered "Optional: R4, R5, R6, R16, R22, R23. The others are mandatory.", so R4 is optional and R9 is mandatory. Must the planned depth be written to complete the checklist? Yes or no.
  - Quote: ANSWER Q6
  - Quote: ANSWER Q10
  - Quote: PRINTED KISS header "PLANNED DEPTH:"
  - Quote: PRINTED KISS S1.2 "the dive depth I am planning of,"
- Arnaud:

**Q42**
- About: R12, R20
- Question: On R12 you wrote: "That field is never going to be filled, it's useless. We should have a field to input the current voltage of the battery (like my manual addition on the Protec sheet). It's redundant with R20 (which is much better)". In Q10 you answered "Optional: R4, R5, R6, R16, R22, R23. The others are mandatory.", which leaves the two values of R12 mandatory. Which one applies to R12? a) R12 is removed, as your remark says. b) R12 is kept, with its two values mandatory, as Q10 says. a or b.
  - Quote: PRINTED KISS S1.5 "My PPO2 display uses"
  - Quote: PRINTED PROTEC S1.2 "Check voltage of computer battery (>1.25V)"
  - Quote: ANSWER Q10
- Arnaud:

**Q43**
- About: R17
- Question: In Q14 you answered "a) yes b) yes for each": R17 is optional and gets a text field for the other mixtures. When the diver ticks R17, must that field be filled? Yes or no.
  - Quote: PRINTED KISS S1.10 "I will also write down the mixture"
  - Quote: ANSWER Q14
- Arnaud:

### Left for the main session
**Format or check 36**
- Q4, Q25 a and Q26 b cannot be applied while the blocks they would remove are named by answered questions.
- Q26 b can be read two ways:
  - R42 becomes `merged, KISS S2.8` whole;
  - or R43's sentence becomes an N block with `Kept: no`.
- Until R43 goes, R44 is not at its Protec place. Protec prints it right after the positive check. The first drafter's report says "R44 is now at its Protec place", which is not true. The sheet itself does not say it.
- Q37: his words "(the Protec style)" do not fit the letter "a" while R43 stays.

**Q41**
- The checkers disagree on whether Q41 should be removed and V1 and V4 written from Q10 alone (V1 optional, V4 required).

**Q43 and R15**
- What a required value means on an optional step that is left unticked is not defined anywhere.
- R15 has `Step: optional` (Q14 a) and a value V10 that is `required` (Q10). REQ l.84 says a checklist "cannot be completed while a mandatory value is missing".
- Q43 assumes "required when ticked". Settle this before Q43 is sent.

**Q30 ("I answered in Q10")**
- Decide whether to ask again, with the concrete case: on the first dive of the day, R22 (surface interval) cannot be left unticked, because the step is `mandatory`.

**Q14 b ("yes for each")**
- It can be read two ways:
  - one text field, which is V20 as drafted;
  - one field for each extra cylinder.

**Q11 c**
- It adds a behaviour that is not in REQUIREMENTS.md: the application shows each cell's age.
- Decide whether R10 keeps a tick and the typed value "{V5} months old" (`? (Q10)`) until the format can write the computed age.

**Answers that add to or differ from REQUIREMENTS.md (quote both before he is asked)**
- Q22 a against REQ l.208 and l.88.
- Q24 b and Q36 b against REQ l.207. Q26's additional information, "For things that are in both checklist, Protec's one should have the priority", is wider than l.207.
- Q9 a against REQ l.37.
- Q31 b "Orange" against REQ l.88 ("prohibited" means red), with M8 "If even just one of these 3 items doesn't comply, DO NOT DIVE!!!!", page 27.
  - The edges at 13 mV and 60 mV are not given.
  - The Shearwater manuals give 35–65 mV.
- Q10 together with Q14 on R15, against REQ l.84.

**Before Arnaud reads the view**
- The view lists Q4, Q9, Q10 and Q19 as still open although he answered them.
- These are format gaps (`? (Q9)` on V1, V4 and V17; `? (Q19)` on V15; `? (Q10)` on V5, V6 and V7; Q4 on N1 and N2), not new questions for him.

**Presentation points**
- The joined Document line.
- The label "Mixtures" (proposed). Its `Origin: ANSWER Q14` gives it more weight than his words carry.
- "bar" is kept in the texts of R40 and R41, while the units are taken out of the texts of R9 and R24.
- His additional information in Q7, Q8, Q23 and Q26 decides nothing on this sheet.

### Questions for Arnaud
No new question. Q41, Q42 (reworded) and Q43 are on the sheet as shown above.
