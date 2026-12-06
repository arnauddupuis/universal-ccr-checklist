## Cell types sheet: correction round

I corrected six of the 22 findings, half-corrected one, and left 15 unchanged with the reason below. All three checks pass with exit 0.

Changes in brief:
- The sheet gains two general rules, GR8 and GR9 (the level of a failed step).
- Q1 is reworded, and Q1, Q2 and Q4 carry more quotes.
- LV3 to LV5 and WP4 have extra origin lines.
- `Last numbers` is now `CT2 LV9 WD1 WP4 GR9 Q4`.
- No text a diver reads changed.

I edited only `/home/arnaud/Code/universal-ccr-checklist/docs/content/cell-types.md`, by script. Every new REQ quote was cut out of REQUIREMENTS.md, not typed. The script is `/tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/63c04285-a8f0-4056-97cf-34125324bddc/scratchpad/cell-types/fix.py`. `git status --short` shows the same four entries as at the start. I committed nothing and wrote no `Arnaud:` or `History:` line.

## Findings, one line each

- **A1 (LV1 and LV7, side "at or above"):** the side is not changed. I added `ANSWER A16 d` to both rows, so both wordings are now on each row.
  - Reason: `at or above` is the only side under which every cited sentence is true. L179 says "then a warning (orange) at the limit", A16 (d) says "a warning at the limit", and L179 says "It applies to the three age limits (installation, manufacture, solid state)."
  - "A cell past its age limit is a warning" (L146) and "A solid state sensor past its limit is a warning" (L151) are also true under `at or above`. "A warning at the limit" is false under `above`.
  - So there is nothing to pick between. It is still listed under "What I could not settle", because the checker sends it to the main session.
- **A2 (GR2 `Kind: minimum`):** not changed.
  - FORMAT line 775 allows only "`Kind` is `minimum` or `maximum`, or `? (Qn)`".
  - P30 says "keep going" is offered "since it is not a maximum". It rules out `maximum`, which leaves `minimum`.
  - L91 is consistent: "Where a duration is a maximum, the possibility to keep going is not offered."
- **A3 (WP2 unit `mV`):** not changed. `Holds` takes no origin (FORMAT table, Part: `Holds` has no origin column).
  - WP1 is millivolts divided by the plain number 0.21 (L114).
  - L116 divides "the actual millivolts by the theoretical value", which gives a coefficient with no unit only if WP2 is in mV.
- **B1 (L142, "linearity health (optional)"):** corrected through Q1. It now quotes L139, "The rules live in the **cell type**." and "They are a configuration option that the user can edit, with 3 limiting factors:", and L142, "**linearity health** (optional)."
- **B2 (default for solid state millivolts):** not changed. The format has no key for it.
  - CT2 having no millivolt level is the written decision (L151: "So my own millivolt levels for galvanic cells … do not apply to a solid state sensor").
  - "a millivolt range printed by the model's checklist or manual does" applies on the unit sheets, through their printed limits.
- **B3 (no upper level):** corrected as origins.
  - LV3, LV4 and LV5 now also have the origin `REQ "The cell type has no upper limit in air."`.
  - WP4 `Limit` now also has `REQ "There is no warning level above 75% and no rule for a result above 100%"`.
  - LV6 already quoted "The cell type has no upper limit in O2." No new block, since a Level `Limit` cannot be `none` (FORMAT line 1161).
- **B4 (L143 and L88, a value outside a printed range):** not changed.
  - That level is written on each `Limit` line of a unit row with its origin (FORMAT, "Limits").
  - FORMAT line 778 keeps this sheet for values "that belong to no unit".
- **B5 (L86, the level of a failed step):** corrected. FORMAT line 757 names "the level of a failed step" as a general rule of this sheet. I added:
  - GR8 "level of a failed step that is optional": `warning`;
  - GR9 "level of a failed step that is mandatory, which means every step that is not optional": `critical`;
  - both with `REQ "A failed step is a warning if the step is optional and a critical warning if it is mandatory, which means every step that is not optional."`
- **B6 (flags that say a setting is configurable):** not changed. They are not values, and no key of the Cell type, Level or General rule tables can carry them (FORMAT lines 1147 to 1192).
- **B7 (one notification per cell and per limit):** not changed. It has no value, and no key exists for it.
- **B8 (L127, the FX CCR tolerance):** not changed. The checker agrees it belongs to the FX CCR sheet.
- **C1 (Q1):** corrected.
  - The question is now F14 (a) in its own words: "Is the 75% of the linearity one value for the whole application, or a level that each cell type carries and the user can edit?"
  - I dropped the framing about the sheet's layout ("The sheet writes …") and added the L139 and L142 quotes. It still waits for F14.
- **C2 (Q2):** corrected. I added the quotes `REQ "It applies to the three age limits (installation, manufacture, solid state)."` (L179) and `REQ "the age limit and the 75% linearity limit always apply."` (L151). It still waits for F14.
- **C3 (Q4):** corrected.
  - The question is now conditional: "If a solid state sensor has no warning from its manufacture date (F14 b, Q2), is the info for a missing manufacture date still shown for it?"
  - I added CT2 to `About`, and the L179 and L151 quotes.
  - I did not add `Waits for: F14`: an answer "no" to F14 (b) would not answer Q4, and `seal` would still count Q4 as answered.
  - I did not write the reading "if F14 b is yes, L135 already answers it" on the sheet, because it would say more than his words. It is in the report below.
- **C4 (Q3 is presentation under D20):** not changed on the sheet.
  - `Shown` is required on a part filled by the application, with an origin unless it is QM (FORMAT line 1180), and no sentence gives it for WP2.
  - Q3 waits for F19, which is open in `questions-for-arnaud.md`; no decision in `decisions.md` settles it (I grepped F19 and "decimal").
  - If the main session decides F19 under D20, Q3 is answered through it.
- **C5 (S20, first half):** not changed.
  - L139 says "The rules live in the **cell type**." L147 is a sub-item of L144 "Galvanic cells:".
  - L147 says "It is one general setting for all models". One galvanic cell type for all models matches that, as L148 says the same of the millivolt levels ("The same levels apply to galvanic cells on all models").
- **D1 (GR7 cannot cite A15 e):** not changed. The script matches only `- **A15.` or `- **A15 (e).**`, and the plan writes (e) inside the line `- **A15 (d).** …`. This is a limit of the script, and L135 gives the value.
- **D2 (GR2 and GR3 rest on P29 and P30):** not changed. The defaults were accepted ("The defaults stand", plan line 221), and the origins already name them.
- **D3 (LV9 `Cell type: all` while Q1 is open):** not changed. FORMAT line 714 imposes the shape. If F14 (a) is answered "per cell type", the format changes.
- **D4 (TX10 and TX11 named twice):** not changed here.
  - `Shows` on WD1 is right: FORMAT line 753 says "shown with every worksheet of this definition", and TX10 says "with every linearity worksheet".
  - The duplicate is `Shows: TX10, TX11` on W1 of `docs/content/sidewinder.md` (line 109), which I may not edit.
- **D5 (the sheet rests on F11):** not changed. Nothing to do until F11 is answered.
- **D6 (GR4 `1 months`):** not changed. The plural is forced by the closed list of units, and the diver does not read the line.

## Outputs of the checks

All three were run from `/home/arnaud/Code/universal-ccr-checklist`, on the final file.

- `python3 -I -B tools/content/sheet.py check docs/content/cell-types.md`: no output, exit 0.
- `python3 -I -B tools/content/sheet.py check docs/content/sidewinder.md`: exit 0. Whole output:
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
- `python3 -I -B tools/content/sheet.py check docs/content/app-texts.md`: exit 0. Whole output:
```
docs/content/app-texts.md:178: info: check 17 [Q2]: a sentence that this answered question quotes is not in REQUIREMENTS.md; the quote is kept as the record of what he was asked
docs/content/app-texts.md:186: info: check 17 [Q3]: a sentence that this answered question quotes is not in REQUIREMENTS.md; the quote is kept as the record of what he was asked
docs/content/app-texts.md:192: info: check 17 [Q4]: a sentence that this answered question quotes is not in REQUIREMENTS.md; the quote is kept as the record of what he was asked
docs/content/app-texts.md:245: info: check 17 [Q11]: a sentence that this answered question quotes is not in REQUIREMENTS.md; the quote is kept as the record of what he was asked
docs/content/app-texts.md:266: info: check 17 [Q14]: a sentence that this answered question quotes is not in REQUIREMENTS.md; the quote is kept as the record of what he was asked
```
- `python3 -I -B tools/content/sheet.py view docs/content/cell-types.md /tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/63c04285-a8f0-4056-97cf-34125324bddc/scratchpad/cell-types/cell-types-view.md`: "written", exit 0. I read the view.
- `python3 -I -B /tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/63c04285-a8f0-4056-97cf-34125324bddc/scratchpad/cell-types/numbers.py docs/content/cell-types.md`: "ALL FOUND", exit 0. It finds every number of a Limit, Value, Formula or Shown line in an origin of that line. It does not cover the levels of GR5, GR7, GR8 and GR9, which are words, not numbers.

## Questions of the sheet

1. **Q1** (about LV9, WP4; waits for F14): Is the 75% of the linearity one value for the whole application, or a level that each cell type carries and the user can edit?
2. **Q2** (about CT2, LV8; waits for F14): The 18 months from the manufacture date are written under "Galvanic cells". Does a solid state sensor also have a warning from its manufacture date?
3. **Q3** (about WP2; waits for F19): REQUIREMENTS.md gives the decimals of the coefficient only. With how many decimals, cut or rounded, is the theoretical value in O2 shown?
4. **Q4** (about GR7, CT2; no `Waits for`): If a solid state sensor has no warning from its manufacture date (F14 b, Q2), is the info for a missing manufacture date still shown for it?

## Every number and level on the sheet, with its sentence

| Row | Value | Sentence (REQ unless marked) |
|---|---|---|
| LV1 | warning, at or above, 12 months | "Age: we start being careful around the 12 to 18 month period. A cell past its age limit is a warning. The limit is 12 months from the date of installation by default, and it is a configurable setting."; "It starts 1 month before the limit, which seems sufficient to order new cells: an info (blue) during that month, then a warning (orange) at the limit."; "It applies to the three age limits (installation, manufacture, solid state)."; ANSWER A16 d |
| LV2 | warning, at or above, 18 months | "Age from the date of manufacture: a second warning at 18 months from the date of manufacture. It is one general setting for all models."; the two L179 sentences above |
| LV3 | info, below, 10 mV | "mV in air: below 10 mV is an info, below 9.5 mV is a warning and below 9 mV is a critical warning. The same levels apply to galvanic cells on all models: different levels per model make no sense."; "The cell type has no upper limit in air." |
| LV4 | warning, below, 9.5 mV | same two sentences as LV3 |
| LV5 | critical, below, 9 mV | same two sentences as LV3 |
| LV6 | critical, below, 35 mV | "mV in O2: we don't want to dive with cells below 35 mV. This is a critical warning. The cell type has no upper limit in O2." |
| LV7 | warning, at or above, 5 years | "we start with a 5 year limit, counted from the date of installation. A solid state sensor past its limit is a warning."; ANSWER A17 a; the two L179 sentences; ANSWER A16 d |
| WP2 | Formula: divided by 0.21 | "Divide that number by 0.21." |
| WP4 | Shown: 2 decimals, cut | "The coefficient is shown as a percentage with 2 decimals (more is useless)."; "The 75% is judged on the value shown with 2 decimals. That value is cut, not rounded: 74.996 is shown as 74.99 and raises the critical warning."; ANSWER A6 d |
| WP4 | Limit: critical, below, 75 % | "I wouldn't dive with a number below 75%: it is a critical warning."; "Linearity: below 75% is a critical warning."; the "judged on the value shown with 2 decimals" sentence; "There is no warning level above 75% and no rule for a result above 100%"; ANSWER A6 c |
| GR1 | 60 s, maximum | "When neither the checklist nor the manufacturer's manual gives a duration for the negative or the positive check, the default is 60 seconds for the negative check, as a maximum, and 3 minutes for the positive check."; ANSWER A1 a; Kind: "the default is 60 seconds for the negative check, as a maximum" |
| GR2 | 3 min, minimum | the same L91 sentence; ANSWER A1 a; Kind: ANSWER P30 |
| GR3 | 6 h | "The offer appears after 6 hours by default (or else we might bug the cave divers, who often have a long walk to their dive site), on every checklist that has a positive check."; ANSWER A12 c; ANSWER P29 |
| GR4 | 1 months | "It starts 1 month before the limit, …"; "It applies to the three age limits (installation, manufacture, solid state)."; ANSWER A16 a |
| GR5 | info | "It starts 1 month before the limit, … an info (blue) during that month, then a warning (orange) at the limit."; ANSWER A16 d |
| GR6 | 28 | "When the date has no day, the limit counts from the 28 of that month."; ANSWER A15 d |
| GR7 | info | "When a cell has no manufacture date, the warning from the manufacture date cannot be shown: a warning tells the user that the cell is missing its manufacture date, and it stays as long as the date is empty. It is an info (blue)." |
| GR8 | warning | "A failed step is a warning if the step is optional and a critical warning if it is mandatory, which means every step that is not optional." |
| GR9 | critical | the same sentence as GR8 |

## What I could not settle (for the main session)

1. **The day of an age limit (A1).** The sheet keeps `at or above` for LV1 and LV7, the only side under which L146, L151 and A17 (a) ("past") and L179 and A16 (d) ("at the limit") are all true. Whether that needs his confirmation is the main session's call.
2. **Q3 and F19.** These are the decimals of the "/ .21" value, possibly a point of presentation under D20. `Shown` is required and has no source, so it stays `? (Q3)` until F19 is decided.
3. **Q4 is not in `questions-for-arnaud.md`** (S20 sends it to this sheet). It is open only if F14 (b) is answered "no". My reading, not on the sheet: if F14 (b) is "yes", L135 ("When a cell has no manufacture date …") already answers Q4 with yes.
4. **D4.** `Shows: TX10, TX11` is on both WD1 and sidewinder.md W1. The one on W1 duplicates WD1's, and I may not edit that sheet.
5. **D1.** `ANSWER A15 e` cannot be cited: the plan writes (e) inside the A15 (d) line, and the script does not find it there.
6. **B2, B6, B7: no key in the format.** The millivolt default for solid state, the configurable flags and the once-per-limit notification cannot be written on this sheet.
7. **F14 (a) answered "per cell type"** would change FORMAT line 714 (one linearity limit, in WP4), not only this sheet.

Questions for Arnaud: Q1 to Q4 above, and none of my own beyond them.
