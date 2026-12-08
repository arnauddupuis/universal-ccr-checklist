## Domain check of branch worktree-wf_ce89594a-bc4-1 at 4110fd1 (diff b1869aa..4110fd1)

I checked the branch read-only in /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_ce89594a-bc4-1. `git rev-parse --short HEAD` gave 4110fd1 and `git status --short` was empty before and after. 18 files changed. I did not run tools/check.sh, as the task asked, and I did not call the advisor.

Scratch folder: /tmp/claude-1000/s/999080772659/scratchpad/w9/check. It now holds only my outputs. The two extracted trees (old, new) are deleted.

**Totals:** 58 items checked.
- confirmed: 52
- differs: 1 (F25 does not quote his answers to Q17 and Q46)
- confirmed, with a consequence: 1 (the checker now treats F2 as answered)
- confirmed in their numbers and units only: 4 (the translations)
- not sourced: 0

The Sidewinder sheet is a draft: it has no recorded validation and docs/content/VALIDATIONS.md does not exist. So nothing on it counts as "matches (validated sheet)".

### Items that differ or need attention, first

- **D1, differs: F25 does not quote his two answers.** File: docs/step-7/questions-for-arnaud.md:100.
  - It quotes his F2 line exactly: "It's a rule for all printed limits."
  - It paraphrases Q17 as "exactly 1.25 V with the printed "(>1.25V)" is a warning (Q17)". The sheet (docs/content/sidewinder.md:1159) says `- Arnaud: Yes a warning (orange)`.
  - It paraphrases Q46 as "exactly 13 mV with "between 9 and 13" is not (Q46)". The sheet (sidewinder.md:1383) says `- Arnaud: No (greater than these values)`.
  - Checked by script: neither "Yes a warning (orange)" nor "No (greater than these values)" is in the F25 line. "(>1.25V)" and "between 9 and 13" are in it, and both are on the sheet.
  - F25 asks one thing ("a or b"). The chat record does quote both answers exactly.
- **D2, confirmed, with a consequence: the checker now treats F2 as answered.**
  - No row changes meaning today. Only Q17 (sidewinder.md:1158) and Q46 (sidewinder.md:1382) wait for F2, both already have their own answer, and no `? (Q17)` or `? (Q46)` is left on the sheet. No sheet cites `ANSWER GENERAL F2`. No info line names F2 on any of the three sheets.
  - But the check that held the origin back is now open. I ran a probe in scratch: I added `  - Origin: ANSWER GENERAL F2` under `- Limit V14` of R20, in a copy of the sheet.
    - At b1869aa, sheet.py refuses it: "check 17.general [R20]: F2 is not answered in docs/step-7/questions-for-arnaud.md", exit 1.
    - At 4110fd1, it passes with exit 0.
  - FORMAT.md:69-75 says that once F2 is answered, a row "is then written with the value his answer gives, and the origin ANSWER GENERAL F2". His F2 line decides only that there is one rule, not which one (F25 is open). A drafter could now cite F2 as if the rule were decided.

### One line per item

**1. REQUIREMENTS.md**

All of item 1 was checked by script, comparing the backtick text under W9 in questions-for-arnaud.md:189-191 with the file.

- Line count: 257 lines before and after. The changed lines are exactly [37, 207, 208]. Confirmed.
- Line 37, W9 (a): the new line is the old line with "the Imperial setting only changes depths to feet." replaced by `the Imperial setting only changes depths to feet and weights to pounds (lb).`, and nothing else. That text appears once in the file. Confirmed (W9 (a) and Arnaud "W9 a. Yes").
- Line 207, W9 (c): the sentence is inserted right after "...the millivolts in air first, then the oxygen flush.", and nothing else changed on the line. It appears once. Confirmed (W9 (c), as W9 places it).
- Line 208, W9 (b): the sentence is added at the end of the line, which is the "More generally..." line that W9 names. It appears once. Confirmed.
- Line 207, W10 (a): the four sentences on the ranges of the KISS manual are present in old and new line 207, unchanged, and equal to the backtick text of W10 (a). They now end the line. Confirmed.
- I found no other change in the file, so nothing changed for F2. Confirmed.

Each new sentence against the other sentences of the file (searched: feet, pounds, Imperial, bar, tick, weight, "adds a field to record the value", "These added fields are mandatory", "KISS order", "Protec order"):

- **(a) and L56** "PO2 is in bar", **L216** "the pressures are in bar", **L217** "9.5 ± 0.5 bar": no conflict. Pressures stay in bar, and the word "only" in (a) excludes them.
- **(a) and weights elsewhere:** line 37 is the only line of the file that names a weight.
- **(b) and the first sentence of L208**, "the pre-configured checklist adds a field to record the value": the negative check ".18/.19" and the positive check "above 1.00" are printed limits without a blank. A reader tells which applies because (b) comes right after and names its two steps: the named exception beats the general rule. No conflict.
- **(b) and L102**, "A limit to confirm and a value to record... writing the value is optional": L102 applies only when a step has a value. (b) says these two steps have none. No conflict.
- **(b) and L98** "Every step is a tick", and **(b) and L243** ".18/.19... should hold around 0.18 or 0.19 bar": consistent.
- **(b) and L91**, "negative check for 30 seconds": "a tick only" could be misread as "no timer". The colon limits it to "no field is added to record their PO2", so the timer stays. The sheet keeps `Duration: 60 s` on R35; that is unchanged and outside this change.
- **(b) and L209**, "These added fields are mandatory, like all sensor millivolts": L209 is about millivolt fields, and (b) about PO2. No conflict.
- **(c) and L207**, "the KISS order leads, except for the gases": (c) stands right after that sentence and adds two more exceptions ("Two more steps"). It is read as an extension, not a contradiction.
- **(c) "among the assembly steps" and L207** "The Protec assembly steps go between the two sheets": consistent. **(c) and L169**, the offer to redo the positive check: no conflict.

**2. The record of his words**

- Chat record, second exchange of chat-2026-12-07-sidewinder.md:
  - His five lines: the code block is identical to the five lines he typed (script). Confirmed.
  - "What he answered": the quoted questions match the task's text. Confirmed.
  - "How each of his lines is read" is marked "This part is ours, not his words." Its F2 bullet says one rule, "Which rule is not decided", and quotes Q17 "Yes a warning (orange)" and Q46 "No (greater than these values)" exactly. Its R13 bullet says it "decides nothing about the general question R12". Confirmed.
  - Its W9 bullet also describes where the three sentences now stand in REQUIREMENTS.md. That is a factual description of the change, and I verified it. It reads nothing more into his words.
- "Arnaud:" lines in questions-for-arnaud.md, each found once by script:
  - F2, line 98: "It's a rule for all printed limits." Confirmed.
  - W9, line 195: "W9. Yes to the 3 of them." "W9 a. Yes". Confirmed.
  - R13, line 208: "No (only galvanic cells)." Confirmed.
  - Each carries the suffix "(chat, 2026-12-07)" and nothing else.
- F25: the label is new (F21 to F24 exist, F25 does not at b1869aa) and it is placed right after F2's block. Differs (D1).
- The diff of questions-for-arnaud.md touches only these lines. Confirmed.
- `sheet.py check` on the three sheets:
  - sidewinder.md: exit 0. The 10 info lines of check 12 (M1 to M10), plus `sidewinder.md:1094: info: check 17 [Q9]: a sentence that this answered question quotes is not in REQUIREMENTS.md; the quote is kept as the record of what he was asked`. That is expected: Q9's quote of the old line 37 is kept as the record.
  - cell-types.md: exit 0, no lines.
  - app-texts.md: exit 0, 5 info lines of check 17 (Q2, Q3, Q4, Q11, Q14).
  - No line names F2. "Waits for: F2" appears only at sidewinder.md:1158 (Q17) and 1382 (Q46), both answered on their own.
  - No row changes meaning. The consequence is D2.

**3. The reading of the requirements**

- `reading.py check docs/step-7/requirements-reading.json`: "368 rows {'same': 202, 'reworded': 4, 'corrected': 12, 'changed': 3, 'new': 147}... result: OK", exit 0. `sha256sum REQUIREMENTS.md` gives e022b7f1..., the same as the stamp.
- PLAT-31 (changed row): the quote is found in line 37 only (script). The text says what the quote says. The identifier is kept, the milestone stays M4 (requirements-coverage.md, section M4), and the status stays "new" with a note giving the old and new words. Confirmed.
- PRE-44: the quote is the W9 (c) sentence, found in line 207 only. The text is the same sentence with "On the Sidewinder," in front. MC. Confirmed.
- PRE-45: the quote is the W9 (b) sentence, found in line 208 only. The text is identical to the quote. MC. Confirmed.
- Numbering: the PRE numbers end at 43, 44, 45, so PRE-44 and PRE-45 come after the last number of their family. Confirmed.
- `reading.py compare` (old reading against new): for line 37 it lists B PLAT-30 and PLAT-31; for line 207 it adds PRE-44; for line 208 it adds PRE-45. Exit 0. Confirmed.
- `reading.py render` to scratch, then `cmp` with docs/step-7/requirements-reading.md: identical. Confirmed.
- `tools/step5-plan/generate.py`, run in a scratch copy of 4110fd1: exit 0, "requirements: 368 ... 'MC': 83 ... 'M4': 32". `cmp` of its three outputs with docs/step-5: all identical. Confirmed.
- tools/gates-done.txt: not in the diff, and grep finds no PLAT-31, PRE-44 or PRE-45 in it. Confirmed.

**4. The Sidewinder sheet**

- R24, V17 (sidewinder.md:603): `number, kg or lb, required`, with the origins ANSWER Q9 and REQ "...weights to pounds (lb)." added.
  - lb: matches (requirement), L37.
  - kg: matches (source document only). It comes from PRINTED KISS S1.17 "lb/kg of weight." and his answer to Q9, "a) by the Metric/Imperial setting", on a draft sheet. REQUIREMENTS.md does not write "kg".
  - required: unchanged.
- R4 (V1), R9 (Why), R40 (Why, V18) and R41 (Why, V19): only the REQ quotes changed, to the new line 37. Every quote is found in line 37 (sheet.py check 17 passes). Confirmed.
- C1 (sidewinder.md:124-130): the origin "If the manufacturer's manual says that diving is "prohibited"..." (L88) is replaced by the L207 "A reading above 13 mV in air is a critical warning (red)...", and the L207 sentence on the edge is added.
  - The limit "critical when above 13 mV" matches (requirement), L207.
  - Remark R3 covers the removal of the L88 origin.
- C3: two L207 origins are added. The limit "warning when above 60 mV" matches (requirement), L207 "A reading above 60 mV in oxygen is a warning (orange)".
- R50 and R51: the L207 ranges sentence is added as an origin. The texts are unchanged: "9 to 13 mV" and "35‐ 60 mV" match (requirement) L207 "9 to 13 mV in air, 35 to 60 mV in oxygen".
- Generated checklist files: `generate.py sheet` at b1869aa and at 4110fd1, both exit 0, compared value by value by script. Every difference is accounted for:
  - `rows[16]` is sidewinder.R24/V17: the unit `{'undecided':'sidewinder.Q9'}` becomes `null`, with `unitBySetting: "weight"` added.
  - C1 `limits[0].sources[3]`: the L88 text is replaced by the L207 text, and a source "A reading of exactly 13 mV or exactly 60 mV raises nothing." is added.
  - C3 `limits[0].sources`: from 3 to 5, with the two L207 sentences.
  - Nothing else differs: no text, level, side, edge, number, unit, tick or "required".
- "Arnaud:" and "History:" lines: compared by script with their block, 110 before and 110 after, all identical. Confirmed.
- Reading copy: `sheet.py view` written to scratch (exit 0), then `cmp` with docs/step-7/views/sidewinder.view.md: identical. Confirmed.
- W9 (b) and (c) on the sheet: matches (requirement), L207 and L208.
  - R35 and R37 have `Value: none`.
  - R37 comes right after R42 and its note R51.
  - R33 is among the assembly steps, between R29 and R30, with `Place: moved`.
  - This part of the sheet is unchanged.

**5. settingsMeasurementNote** (lib/l10n; only the .arb files are tracked, the generated Dart files are git-ignored)

- en: "In this version every pressure is typed and shown in bar, also in Imperial: the Imperial setting only changes depths to feet and weights to pounds (lb). PO2 is always in bar."
  - Sentence 1 against L37: bar and Imperial are the same, "the first version" is shortened to "this version", and the depths, feet, weights and pounds (lb) part is word for word. Matches (requirement).
  - Sentence 2 shortens "PO2 is always in bar, even for people using imperial units." Matches (requirement).
  - The description is still "Draft, not validated by Arnaud" and quotes the new line 37.
- fr, es, de, pl, numbers and units only, against the English: each keeps bar, feet (pieds, pies, Fuß, stopy), weights to pounds (lb) (livres (lb), libras (lb), Pfund (lb), funty (lb)) and PO2 in bar. Each says the same and no more. Their descriptions are unchanged and still read "Draft, not validated".

**6. Tests that quote line 37 or line 207**

All quotes were checked by script against REQUIREMENTS.md: each is found once in its line.

- r09_answer_rules_test.dart, `units` (L37). This is context for rows R9.28 to R9.36 and names no requirement. Confirmed.
- shipped_files_run_test.dart, `depthBySetting` (L37), at line 1335. It names nothing and proves that V1 of R4 has `unitBySetting` depth on the shipped file. Confirmed.
- shipped_sidewinder_values_test.dart, `weightBySetting` (L37). It proves V17 of R24 on the shipped file: `unit` Known(null), `unitBySetting` weight, required, no limit. It names nothing (PLAT-31 is M4). Confirmed.
- settings_screen_test.dart, `_line37`. It checks that the English note holds the sentence word for word, and only "(lb)" in the other four languages. Confirmed (see remark R6).
- PRE-40 (`pre40`, the same as the reading's quote). It proves that the notes R50 and R51 cite the sentence and show both numbers and the unit, and that the high end of each range equals the limit number of C1 and C3. Confirmed.
- PRE-41 and PRE-42. Through `holdsAbove` and `holdsDecidedColumn`, they prove the level, side, edge, number and unit on the shipped file, for readings at 0.5x, 1x and 2x, for cells 1 and 2, with exactly one warning at that level and nothing left not judged. The "DO NOT DIVE" justification itself is not proven (see remark R5). Confirmed.
- PRE-43. It proves that exactly 13 in C1 and exactly 60 in C3, for the three invented cells, record no millivolt limit or level and leave none not judged. Age warnings are kept out. Confirmed.
- The identifiers of all four tests match the reading (PRE-40 to PRE-43 quotes are identical to the constants).

### Scripts

All commands below were run from the worktree.
- `sheet.py check` on the three sheets: exit 0, 0 and 0, with the output under item 2 above.
- `reading.py check`: exit 0, "result: OK".
- `reading.py compare` against the reading at b1869aa: exit 0.
- `reading.py render` into scratch, then `cmp`: 0.
- `tools/step5-plan/generate.py`, run inside a scratch copy of 4110fd1: exit 0, and `cmp` of its three outputs: 0.
- `generate.py sheet` at b1869aa and at 4110fd1, in scratch copies with input_data symlinked: exit 0 both times, then a JSON comparison by script.
- `sheet.py view` into scratch, then `cmp`: 0.
- The F2 probe of D2: exit 1 at b1869aa, exit 0 at 4110fd1.
- `gate.py`:
  - M0: "19 requirements, 0 not proven"
  - M2: "16, 0 not proven"
  - M3: "49, 0 not proven"
  - M4: "32 requirements, 2 not proven" (PLAT-30 and PLAT-31, as before; D44 (ae))
  - MC: "83 requirements, 78 not proven"; PRE-44 and PRE-45 are not proven.
- Every comparison above was made by script, not by eye.

### What I did not check
- tools/check.sh, flutter test and the tools/content unittest suite were not run (the task forbids check.sh). I take the implementer's claim of exit 0 unverified.
- The new oracle in `wholeRuns` (age levels put into `raised`) and the fault runs of the implementer.
- The quality of the translations beyond their numbers and units.
- The meaning of the rows of the Sidewinder sheet that this change did not touch.

### Must be corrected
None.

### Should be corrected
1. F25 (questions-for-arnaud.md:100) should quote his answers exactly: Q17 "Yes a warning (orange)" and Q46 "No (greater than these values)" (D1).
2. The F2 answer opens `ANSWER GENERAL F2` in sheet.py (D2). Until F25 is answered, something should stop a sheet from citing it as a decided rule: a decision line, or a note at FORMAT.md:69-75.
3. Two documents still say that the weight follows the setting only "after his yes to W9 (a)", which is now given:
   - docs/content/FORMAT.md:571 also says "no sheet writes it before that yes".
   - docs/step-7/checklist-format.md:385.
   They should cite line 37.

### Remarks
1. These places quote "the Imperial setting only changes depths to feet" without the weights. The quote is still a correct substring of the new line 37, but it is incomplete:
   - FORMAT.md:570
   - checklist-format.md:385 and 793
   - lib/data/format/format_model.dart:241-242 (its `weight` has no source)
   - D44 (ae), and the plan's A19 (c)
2. None of the edited origins of R35, R37 or R33 cites the new sentences of L208 and L207. They still rest on Q22, Q24 and Q36. No test names PRE-44 or PRE-45 (MC).
3. C1 lost its origin from L88 ("prohibited" means critical). That sentence is unchanged and still the general rule. Its replacement by L207 is narrower but correct.
4. The R24 Why line cites ANSWER Q9 but not the new REQ sentence, as the drafter noted.
5. The PRE-41 test does not prove the clause "the manual says "DO NOT DIVE" outside that range", which is a justification, not a behaviour.
6. The settings test checks only "(lb)" in the four translations, not that they mention depths, feet or bar.
7. The Polish "wagi" needs the translation review.

### Questions for Arnaud
none (F25 is already filed).

Verdict: merge
