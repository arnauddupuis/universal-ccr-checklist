## 1. The sheet

I drafted the cell types sheet as a new file: `/home/arnaud/Code/universal-ccr-checklist/docs/content/cell-types.md` (228 lines, format 2). It is not committed and I wrote no other file in the repository.

- **How it was written:** a script cuts every quoted sentence out of REQUIREMENTS.md by its first and last words. It stops if a sentence is not found exactly once. No sentence was typed by hand. The script is `/tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/63c04285-a8f0-4056-97cf-34125324bddc/scratchpad/cell-types/gen.py`.
- **Sources:** this sheet has no printed form, so it has no source steps. Its sources are the sentences of REQUIREMENTS.md and the answers named in the task. It has no Sources part.
- **Head:** `Last numbers: CT2 LV9 WD1 WP4 GR7 Q4`, `Removed: none`, `Version: 1`.
- **What it holds:** 23 blocks: 2 cell types, 9 levels, 1 worksheet definition with 4 parts, 7 general rules. There are also 4 questions.
  - **Decided by a sentence of REQUIREMENTS.md or an answer of the plan:** 18 blocks (LV1 to LV7, LV9, WD1, WP1, WP3, WP4, GR1 to GR7).
  - **Partly or wholly open:** 3 blocks. LV8 is a whole `? (Q2)`. WP2's `Shown` is `? (Q3)`. LV9 and GR7 are decided but carry `Questions: Q1` and `Questions: Q4`.
  - **New wording (`PROPOSED`):** 2 blocks, the names of CT1 and CT2.
  - **Changed from a source:** none.

| Block | What it holds |
|---|---|
| CT1 | "Galvanic cell", kind galvanic |
| CT2 | "Solid state sensor", kind solid state |
| LV1 | CT1, age from installation: warning when at or above 12 months |
| LV2 | CT1, age from manufacture: warning when at or above 18 months |
| LV3 | CT1, millivolts in air: info when below 10 mV |
| LV4 | CT1, millivolts in air: warning when below 9.5 mV |
| LV5 | CT1, millivolts in air: critical when below 9 mV |
| LV6 | CT1, millivolts in oxygen: critical when below 35 mV |
| LV7 | CT2, age from installation: warning when at or above 5 years |
| LV8 | CT2, age from manufacture: `? (Q2)` |
| LV9 | all, linearity: `WP4` (question Q1) |
| WD1 | the linearity worksheet, `Shows: TX10, TX11` |
| WP1 | by the diver; cell millivolts in air, mV, required |
| WP2 | by the application; number, mV; WP1 divided by 0.21; `Shown: ? (Q3)` |
| WP3 | by the diver; cell millivolts in oxygen, mV, required |
| WP4 | by the application; linearity, %; WP3 divided by WP2; 2 decimals, cut; critical when below 75 % |
| GR1 | 60 s, maximum, default for the negative check |
| GR2 | 3 min, minimum, default for the positive check |
| GR3 | 6 h, the delay before the offer to redo the positive check |
| GR4 | 1 months, how long before an age limit the warning starts |
| GR5 | info, the level during that time |
| GR6 | 28, the day used when a manufacture date has no day |
| GR7 | info, the level of the warning for a missing manufacture date (question Q4) |

**WD1 and WP1 to WP4** follow D18, in the order of the four steps of REQUIREMENTS.md.

**Points that are my reading, not a sentence. A checker should look at these:**
- **GR2 `Kind: minimum`:** this is the only value that no sentence states. P30 says only "since it is not a maximum", and the format allows only minimum or maximum. Its only origin is `ANSWER P30`.
- **"at or above" on LV1, LV2 and LV7:** my reading of "then a warning (orange) at the limit." and "It applies to the three age limits (installation, manufacture, solid state)."; both sentences are origins on all three lines. LV1 and LV7 also quote "past its age limit" / "past its limit".
- **WP2 unit `mV`:** no sentence gives it. I derived it from "Divide that number by 0.21" applied to millivolts. `Holds` cannot carry an origin.
- **WD1 `Shows: TX10, TX11`:** Arnaud's answer on TX10 says "With every linearity worksheet we display". The Sidewinder sheet's W1 already shows the same two texts, so they are named twice. The main session should pick which one stays.
- **WP1 and WP3 `required`:** the reason is on their `Filled` origins: REQ "for the millivolts of the O2 sensors, in air and in oxygen, a tick is not enough, the value must be written."
- **S20:**
  - Its first half (a level of the galvanic type, or one setting of the application?) is answered by the sentences cited on LV2: "Age from the date of manufacture: … It is one general setting for all models.", which REQUIREMENTS.md lists under "Galvanic cells:". FORMAT.md lists "age from manufacture" as a level.
  - Its second half became Q2 and Q4.

## 2. Scripts (run from the repository root, on the final file)

- `python3 -I -B tools/content/sheet.py check docs/content/cell-types.md`: no output, **exit 0**.
- `python3 -I -B tools/content/sheet.py check docs/content/sidewinder.md`: **exit 0**. The six "not checked" lines are gone: the five on WD1 and WP1 to WP4, and the one on R37 "default". Its whole output:
```
docs/content/sidewinder.md:31: info: check 12 [M1]: found in claims of sidewinder: source_id kiss-manual-r5, locator Page 24 (PDF page 24), 'POSITIVE / NEGATIVE TESTING:'
docs/content/sidewinder.md:37: info: check 12 [M2]: found in claims of sidewinder: source_id kiss-manual-r5, locator Page 24 (PDF page 24), 'POSITIVE / NEGATIVE TESTING:'
docs/content/sidewinder.md:43: info: check 12 [M3]: found in claims of sidewinder: source_id kiss-manual-r5, locator Page 65 (PDF page 65), Sidewinder addendum, list 'Not included with this kit:'
docs/content/sidewinder.md:49: info: check 12 [M4]: found in claims of sidewinder: source_id kiss-manual-r5, locator Page 67 (PDF page 67), Sidewinder addendum, 'COUNTERLUNG:'
docs/content/sidewinder.md:55: info: check 12 [M5]: found in claims of sidewinder: source_id kiss-manual-r5, locator Cover, PDF page 1 (every page footer prints 'MSL 72.161 Jetsam/Orca Spirit manual R.5')
docs/content/sidewinder.md:61: info: check 12 [M6]: found in claims of sidewinder: source_id kiss-manual-r5, locator Page 27 (PDF page 27), 'Sensor Installa on, the Sensor Head, & Display Op ons'
docs/content/sidewinder.md:67: info: check 12 [M7]: found in claims of sidewinder: source_id kiss-manual-r5, locator Page 33 (PDF page 33), 'Shearwater Computers', 'Calibrate'
docs/content/sidewinder.md:73: info: check 12 [M8]: found in claims of sidewinder: source_id kiss-manual-r5, locator Page 27 (PDF page 27), warning after the sensor millivolt range
docs/content/sidewinder.md:79: info: check 12 [M9]: found in claims of sidewinder: source_id kiss-manual-r5, locator Page 24 (PDF page 24), 'POSITIVE / NEGATIVE TESTING:'
docs/content/sidewinder.md:85: info: check 12 [M10]: found in claims of sidewinder: source_id kiss-manual-r5, locator Page 68 (PDF page 68), Sidewinder addendum, 'DSV—MOUTHPIECE:'
```
- `python3 -I -B tools/content/sheet.py check docs/content/app-texts.md`: **exit 0**. Its whole output:
```
docs/content/app-texts.md:178: info: check 17 [Q2]: a sentence that this answered question quotes is not in REQUIREMENTS.md; the quote is kept as the record of what he was asked
docs/content/app-texts.md:186: info: check 17 [Q3]: a sentence that this answered question quotes is not in REQUIREMENTS.md; the quote is kept as the record of what he was asked
docs/content/app-texts.md:192: info: check 17 [Q4]: a sentence that this answered question quotes is not in REQUIREMENTS.md; the quote is kept as the record of what he was asked
docs/content/app-texts.md:245: info: check 17 [Q11]: a sentence that this answered question quotes is not in REQUIREMENTS.md; the quote is kept as the record of what he was asked
docs/content/app-texts.md:266: info: check 17 [Q14]: a sentence that this answered question quotes is not in REQUIREMENTS.md; the quote is kept as the record of what he was asked
```
- `python3 -I -B tools/content/sheet.py view docs/content/cell-types.md <scratch>/cell-types-view.md`: **exit 0**. The reading copy is `/tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/63c04285-a8f0-4056-97cf-34125324bddc/scratchpad/cell-types/cell-types-view.md`.
- `python3 -I -B <scratch>/numbers.py docs/content/cell-types.md`: **exit 0**, "ALL FOUND". This is my own script. For every `Limit`, `Value`, `Formula` and `Shown` line, it checks that each number of the line appears in one of that line's own origins. `sheet.py` only checks that a quote exists.
- No script was missing. I did not run `tools/check.sh`, because it generates files.

**Answer origins:** `ANSWER A15 e` cannot pass the checker, because "(e)" sits inside the line that starts `- **A15 (d).**`. So GR7 has only its REQ origin. The other answer origins pass: A1 a, A6 c, A6 d, A12 c, A15 d, A16 a, A16 d, A17 a, P29, P30.

**Every number on the sheet, with the sentence it comes from (REQUIREMENTS.md, copied by script):**
- **12 months (LV1):** "Age: we start being careful around the 12 to 18 month period. A cell past its age limit is a warning. The limit is 12 months from the date of installation by default, and it is a configurable setting."
- **18 months (LV2):** "Age from the date of manufacture: a second warning at 18 months from the date of manufacture. It is one general setting for all models."
- **10, 9.5 and 9 mV (LV3, LV4, LV5):** "mV in air: below 10 mV is an info, below 9.5 mV is a warning and below 9 mV is a critical warning. The same levels apply to galvanic cells on all models: different levels per model make no sense."
- **35 mV (LV6):** "mV in O2: we don't want to dive with cells below 35 mV. This is a critical warning. The cell type has no upper limit in O2."
- **5 years (LV7):** "we start with a 5 year limit, counted from the date of installation. A solid state sensor past its limit is a warning." Also ANSWER A17 a.
- **0.21 (WP2):** "Divide that number by 0.21."
- **2 decimals, cut (WP4):**
  - "The coefficient is shown as a percentage with 2 decimals (more is useless)."
  - "The 75% is judged on the value shown with 2 decimals. That value is cut, not rounded: 74.996 is shown as 74.99 and raises the critical warning."
  - ANSWER A6 d.
- **75 % (WP4):**
  - "I wouldn't dive with a number below 75%: it is a critical warning."
  - "Linearity: below 75% is a critical warning."
  - The 2-decimal sentence above.
  - ANSWER A6 c.
- **60 s, maximum (GR1) and 3 min (GR2):** "When neither the checklist nor the manufacturer's manual gives a duration for the negative or the positive check, the default is 60 seconds for the negative check, as a maximum, and 3 minutes for the positive check." The kind of GR1 also cites "the default is 60 seconds for the negative check, as a maximum". Both also cite ANSWER A1 a.
- **6 h (GR3):** "The offer appears after 6 hours by default (or else we might bug the cave divers, who often have a long walk to their dive site), on every checklist that has a positive check." Also ANSWER A12 c and ANSWER P29.
- **1 month (GR4):**
  - "It starts 1 month before the limit, which seems sufficient to order new cells: an info (blue) during that month, then a warning (orange) at the limit."
  - "It applies to the three age limits (installation, manufacture, solid state)."
  - ANSWER A16 a.
  - The format needs a plural unit, so the sheet writes `1 months`.
- **28 (GR6):** "When the date has no day, the limit counts from the 28 of that month." Also ANSWER A15 d.
- **The levels with no number:**
  - GR5 info: the "It starts 1 month…" sentence and ANSWER A16 d.
  - GR7 info: "When a cell has no manufacture date, the warning from the manufacture date cannot be shown: a warning tells the user that the cell is missing its manufacture date, and it stays as long as the date is empty. It is an info (blue)."

## 3. Rows whose text differs from a source

None. The only diver-read texts are the two `PROPOSED` names, "Galvanic cell" and "Solid state sensor". REQUIREMENTS.md gives no name for either. Their nearest sentence, cited on both, is "Some cells are galvanic, others are solid state sensors."

## 4. Not drafted, and why

- **Conflicting limits** ("we always choose the most conservative…"; "When a checklist gives its own range for a value and the cell type has its own levels, the most conservative of the two applies."): this is a rule with no value, and a general rule holds one number, unit or level. The format has no block for it.
- **Levels of a failed step** ("A failed step is a warning if the step is optional and a critical warning if it is mandatory"): FORMAT.md names them as general rules, but my task's list of sources does not. The main session decides whether they go here: they would be two GR blocks.
- **Absences the format cannot write** (a Level block cannot say `none`), so the sheet shows nothing for them:
  - no millivolt levels for the solid state type ("my own millivolt levels for galvanic cells … do not apply to a solid state sensor");
  - "The cell type has no upper limit in air" and "in O2";
  - "There is no warning level above 75% and no rule for a result above 100%".
- **The Sidewinder draft:** nothing there is wrong in light of this sheet. Its only overlap is that W1 and WD1 both show TX10 and TX11.
- **General questions:**
  - The General rules part rests on F11's proposal, which is not answered yet.
  - F8 raises no question on this sheet.
  - S20's second half (is the missing-date info shown for a solid state sensor?) is not in `questions-for-arnaud.md`, so it is asked on this sheet as Q4, without `Waits for`. If the main session sees it as a rule for every unit, it belongs in that file.
- **Files I did not touch:** `docs/HANDOFF.md` and `docs/step-7/decisions.md` (the new line D27) changed on disk during my run, and `tools/workflows/m2-data-layer-wave-2a.js` is new. None of them is my change.

## 5. Questions for Arnaud

1. **Q1** (about LV9, WP4). Waits for F14. The sheet writes the 75% of the linearity once, for every cell type. Is that one value for the whole application, or a level of each cell type? Quotes: "Linearity: below 75% is a critical warning."; "the age limit and the 75% linearity limit always apply."
2. **Q2** (about CT2, LV8). Waits for F14. The 18 months from the manufacture date are written under "Galvanic cells". Does a solid state sensor also have a warning from its manufacture date? Quotes: the 18 months sentence (LV2); the 5 year sentence (LV7).
3. **Q3** (about WP2). Waits for F19. REQUIREMENTS.md gives the decimals of the coefficient only. With how many decimals, cut or rounded, is the theoretical value in O2 shown? Quotes: "The coefficient is shown as a percentage with 2 decimals (more is useless)."; "Divide that number by 0.21. This gives the theoretical value in O2. (Computed by the application.)"
4. **Q4** (about GR7). Waits for no general question. Is the info for a missing manufacture date shown for a solid state sensor too? Quotes: the missing manufacture date sentence (GR7); the 18 months sentence (LV2).
