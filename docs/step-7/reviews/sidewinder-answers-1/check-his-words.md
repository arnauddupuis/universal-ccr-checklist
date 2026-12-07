## Domain checker: does the sheet say what Arnaud answered? (docs/content/sidewinder.md)

**What I checked:** /home/arnaud/Code/universal-ccr-checklist/docs/content/sidewinder.md (working tree, HEAD e06261f, not committed) against /tmp/claude-1000/s/825097398976/scratchpad/sidewinder-answers/sidewinder.his-lines.md, which is byte-identical to `HEAD:docs/content/sidewinder.md` (`cmp`). I read all 442 lines of the diff (/tmp/claude-1000/s/825097398976/scratchpad/sidewinder-answers/check-words/diff.txt), his 39 lines, the new questions Q41 to Q43, REQUIREMENTS.md, FORMAT.md (relevant parts), questions-for-arnaud.md (Part 1), the Q18 chat, HANDOFF "What the checkers taught" and `check_36` of sheet.py.

### Scripts
- `python3 -I -B tools/content/sheet.py check docs/content/sidewinder.md`: **exit 0**. It printed only 10 `info: check 12` lines (M1 to M10, found in claims of sidewinder, kiss-manual-r5).
- `python3 -I -B tools/content/sheet.py view docs/content/sidewinder.md /tmp/claude-1000/s/825097398976/scratchpad/sidewinder-answers/check-words/view.md`: exit 0. It lists "still open (7)": Q4, Q9, Q10, Q19, Q41, Q42, Q43. Four of these are answered ("Answered, and ? is still written in …"). It lists "answered (34)".
- A Python comparison script (inline, read only) found:
  - Old file: 105 `Arnaud:`/`History:` lines. New file: 109. The 4 new ones are the empty lines of N8, Q41, Q42 and Q43.
  - The 39 filled `Arnaud:` lines are identical, in the same order.
  - Of the 39 blocks with a filled line, none changed, except Q40: one blank line was added at its end, before the new Q41.
  - No `History:` line in either file.
  - Blocks only in the new file: N8, Q41, Q42, Q43. No block removed.
- Quotes checked by script: his R12 line is found exactly in Q42, his Q10 line in Q41 and his Q14 line in Q43.
- I checked the drafter's claim that check 36 blocks the removals in sheet.py, lines 1918-1921. An `About` identifier must be in `self.ids`, a value or a source, and a removed identifier is in none of them. The blocker is real.

### His 39 lines
| Line | His words | Status |
|---|---|---|
| Q1 | "c" | Applied as said. The joined `Document` text is a proposal, marked PROPOSED. |
| Q2 | "b" | Applied as said (L1 Title). |
| Q3 | "a" | Applied as said (nothing to change). |
| Q4 | "Yes" | Not applied. Reason: check 36 about-exists. The reason holds: FORMAT l.420 wants `merged` on R1 and R2 and the N blocks gone, and Q4 names N1 and N2. |
| Q5 | "Yes" | Applied as said (R7 Why + ANSWER Q5). |
| Q6 | "Yes" | Not applied. Reason: no shared value (check 18) and the clash with Q10 (Q41). The reason holds. |
| Q7 | "bar (…1.3)" | Applied as said (V2 bar). The 1.3 is not turned into a limit. |
| Q8 | "a (…)" | Applied as said (origin on V3). |
| Q9 | "a) by the Metric/Imperial setting. b) Only the unit used. …" | (b) applied as said: units taken out of the texts of R9 and R24, "bar" in R40 and R41; REQ l.37 makes every pressure bar. (a) not applied: no kg or lb unit in the format. The reason holds (FORMAT, "The units are a closed list"). |
| Q10 | "Optional: R4, R5, R6, R16, R22, R23. The others are mandatory." | Applied as said for V2, V3, V8 to V11, V15 to V19. Not applied to V1 and V4 (Q6, now Q41: holds), to V5 (meets Q11 c: holds) and to V6 and V7 (R12 has a filled line, FORMAT l.40: holds). |
| Q11 | "c" | Not applied. Reason: the format has no value that the application computes on a row. The reason holds. The sheet still shows a typed "{V5} months old" with `? (Q10)`. |
| Q12 | "Yes" | Applied as said. |
| Q13 | "Yes" | Not applied: R12 has a filled line. The reason holds. |
| Q14 | "a) yes b) yes for each" | (a) applied as said. (b) applied in one of two possible readings: see group A. |
| Q15 | "b" | Applied as said (R18 part; V13 removed; N8 `Kept: no`). |
| Q16 | "Yes" | Applied as said. |
| Q17 | "Yes a warning (orange)" | Applied as said ("warning when at or below 1.25 V"). Decides this row only; F2 stays open. |
| Q18 | "none" | Applied as said. |
| Q19 | "a) duration in hours and minutes. b) It is a percentage …" | (b) applied as said (V16 %). (a) not applied: no duration type. The reason holds. |
| Q20 | "Yes they are the same step (Protec wording is better)" | Applied as said. |
| Q21 | "Yes" | Applied as said. |
| Q22 | "a" | Applied as said (R35 and R37: `Value: none`, `Limit: none`). |
| Q23 | "a) Yes. b) Yes. Additional information: …" | Applied as said. The additional information decides nothing. |
| Q24 | "b (Protec order …)" | Applied as said: R37 is right after R42, `Place: moved`. |
| Q25 | "a" | Not applied: check 36 (Q25 and Q38 name R39). The reason holds. |
| Q26 | "a) Yes (Keep Protec word only). b) No. Additional information: …" | (a) applied as said. (b) not applied: check 36. The reason holds, but what (b) does with R43's sentence has two readings (group C). |
| Q27 | "Yes" | Applied as said (optional, pre-breathe). |
| Q28 | "Yes" | Applied as said (keep going yes). Decides this row only; F17 stays open. |
| Q29 | "b" | Applied as said (`Kind: reminder`). |
| Q30 | "I answered in Q10" | Does not fit its question. Nothing written, nothing asked again: see group B. |
| Q31 | "a) Yes. b) Orange (it should not happen but could)" | Not applied: Value none + Fills refuses a Printed limit (FORMAT l.318, check 33 fills-printed-limit), and the text to show is not decided. The reason holds. |
| Q32 | "Yes" | Applied as said (N3, N7). |
| Q34 | "a" | Applied as said: `Limit: none` on R35, R37, R40, R41, R45. |
| Q36 | "b" | Applied as said (R33 between R29 and R30, `Place: moved`). |
| Q37 | "a (the Protec style)" | Letter applied; the words in brackets do not fit the letter. (a) is "after R43"; Protec prints R44 right after the positive check, which is (b). See group C. |
| Q38 | "None they are ok" | Applied as said (nothing). |
| Q39 | "Yes" | Applied as said (N4, N5, N6). |
| Q40 | "Yes" | Applied as said (nothing). |
| R12 | "That field is never going to be filled, it's useless. … It's redundant with R20 (which is much better)" | Not applied: filled line. The reason holds. Asked as Q42 (see below). |

### Answers that meet each other
- **Q10, Q13 and the remark on R12.** Q10 puts R12 among "The others are mandatory". His remark says the field "is never going to be filled, it's useless … redundant with R20". Q13 "Yes": the PPO2 display is the dive computer. The sheet leaves R12 untouched and decides nothing. That is the only correct state.
- **Group A: Q14 b.** "yes for each" has two readings.
  - (1) He echoes "Yes or no for each" of the question: one text field. This is what the drafter wrote: V20, label "Mixtures".
  - (2) One field for each extra cylinder.
- **Group B: Q10, Q14, Q27, Q30.**
  - Ticks written optional: R15, R16, R17 (Q14) and R46 (Q27). Values written optional: V2, V3, V11, V15, V16.
  - Read literally, Q30 says the list of Q10 is also his list of optional ticks. Among steps that makes R16 (already optional), R22 and R23 optional.
  - The other reading: he read Q30 as about values, and the ticks of R22 and R23 stay mandatory.
  - Concrete case: on the first dive of the day, a diver leaves R22 (surface interval) unticked. Today the checklist cannot be completed (`Step: mandatory`).
  - A second clash, R15: Q14 makes the step optional and Q10 makes V10 required. A diver with no secondary bailout cylinder skips R15. Plan l.104 says "A required value must be filled", and REQ l.84 says a checklist "cannot be completed while a mandatory value is missing". So this diver cannot complete the checklist, unless "required" means "required when ticked", which neither REQUIREMENTS.md, the plan nor FORMAT says. Q43 assumes that meaning ("When the diver ticks R17").
- **Group C: Q24, Q26, Q37.**
  - The order now: R41 R42 R37 R43 R44.
  - The drafter says "R44 is now at its Protec place (after R37, R43)". That is not true: Protec puts R44 right after R37. Only Q37's letter is met.
  - Once R43 goes (Q26 b), letter (a) and "the Protec style" give the same order. No question is needed then.
  - What is left of R43 is not said by "b) No".
    - Reading 1, from the question "Keep two rows?": one row, R42 `merged, KISS S2.8` whole.
    - Reading 2: R43's sentence becomes an N block `Kept: no`.
    - His additional information does not mention the readings in air.
- **Q9 and the units.** The only reading is the one written: pressures stay bar (REQ l.37, "other exceptions that we previously defined"), PO2 bar, depth and weight follow the setting, and no unit words in the texts. V1, V4 and V17 keep `? (Q9)` only because of the format.

### New questions
- **Q41** (planned depth, R4 and R9):
  - It quotes Q10 exactly and the "Yes" of Q6.
  - It asks one thing of diving content, by yes or no, and proposes no answer.
  - It is not answered by REQUIREMENTS.md, by F16 (open) or by another of his lines.
  - Acceptable.
- **Q42** (R12):
  - The quote is exact.
  - It is the question he is most likely to find already answered: his own line says "redundant with R20". The only thing his words leave open is the clash with Q10's blanket "The others are mandatory".
  - Acceptable only as a confirmation of that clash. Better phrased on the clash alone, for example "R12: removed, as your remark says, or kept with its two values mandatory, as Q10 says? a or b".
- **Q43** (R17 field):
  - The quote is exact, and the question is not answered elsewhere.
  - But "When the diver ticks R17" assumes that a required value binds only when its step is ticked. No document says so, and the same point is left silent on R15 (group B).
  - Acceptable once the main session fixes what a required value means on an optional step that is left unticked.

### Questions missing
- Q30: HANDOFF says "When an answer does not fit its question, explain with a concrete case and ask again". The drafter wrote "Ask him again only if you want to". The concrete case is R22 and R23, group B. Under D20 the main session may defer this, because the drafted default (mandatory) stays. But his line may say otherwise.
- No row was decided where his words do not decide, except V20, which is one field (reading 1 of Q14 b).

### The drafter's lists
**"Adds to or differs from REQUIREMENTS.md":** each listed item is true. Missing:
- **Q31 b "Orange" beside REQ l.88:** "If the manufacturer's manual says that diving is "prohibited" outside the limit, it is a critical warning (red)". M8 says "If even just one of these 3 items doesn't comply, DO NOT DIVE!!!!", after M6 "between 9 and 13". Q31 itself quoted l.88. The heading of l.88 is "Printed limits that are not about cells", so whether it applies is for the main session to ask, not to decide.
- **Q11 c** adds a behaviour that is not in REQUIREMENTS.md: the age of each cell shown on a step of the checklist.
- **Q10 with Q14 on R15**, against REQ l.84 (group B).

**"Points for the main session":** each listed item is true. Missing:
- the two readings of Q14 b;
- Q26 b: what becomes of R43's sentence;
- Q37: the words in brackets against the letter, and the false claim "at its Protec place";
- R15: a required value on an optional step;
- R10 under Q11 c: does the step keep a tick and a typed value until the format can write it.

### Must be corrected
- None in the sheet. No line says more than his words, and no `Arnaud:` line or block with a filled line changed.

### Should be corrected
1. Q42: narrow it to the clash with Q10, or present it as a confirmation. He may read it as already answered.
2. Settle, as an engineering point and before Q43 is sent, what a required value means on a skipped optional step: R15 today, R17 with Q43.
3. Decide whether to ask Q30 again with the R22 and R23 case.
4. Add the missing items above to the drafter's two lists.

### Remarks
- The view lists Q4, Q9, Q10 and Q19 under "still open", although he answered them. Each says "Answered, and ? is still written in …". Q9 had told him "nothing to answer" for the depth units. Before he reads the view, tell him these are gaps of the format, not new questions.
- `Label V20: "Mixtures"`: a label he was not asked for (F6 is open, and Q18 gave "none" on R20). It is marked PROPOSED, but `Origin: ANSWER Q14` gives it more weight than his words carry.
- The drafter's report says "R44 is now at its Protec place". As shown in group C, this is not true while R43 stays.

### Not checked
- Texts and values against the sources: the other checker's lens.
- The `info` lines of check 12 against the claims.
- tools/check.sh: not run, as the task says.

### Questions for Arnaud
None new from this check. Whether Q30 is asked again (group B) is for the main session to decide.

**Verdict:** within the limits of the format, the sheet applies his words faithfully, and no line of his was changed. Q42 risks asking him something he already answered, Q43 rests on a meaning of "required" that nothing defines, and Q30 was left without being asked again.
