## 1. What I checked

- **The sheet:** `/home/arnaud/Code/universal-ccr-checklist/docs/content/cell-types.md`, as it stands on disk. It is untracked (`git status`: `?? docs/content/cell-types.md`) and has no `## Validation` part, so it is a draft. There is no fingerprint to check, no `ok` to compare with git, and no generated file ("not checked: absent", as the task says).
- **Sources read:**
  - REQUIREMENTS.md, whole.
  - `docs/step-5/plan.md`: Data model, gates, the answers A1 to A37 with every follow-up round, Open, defaults P29 and P30.
  - FORMAT.md, whole, lines 1 to 1201.
  - `docs/step-7/questions-for-arnaud.md`.
  - `docs/step-7/decisions.md`: D18, D20.
  - `docs/step-7/requirements-findings.md`: S20.
  - `docs/content/app-texts.md`: TX10, TX11.
  - `docs/content/sidewinder.md`: its `Shows` line.
- **Items:** 23 blocks and 4 questions. I checked 58 value parts (numbers, units, levels, sides, kinds, formula constants, decimals, filled-by, required) and 47 REQ quotes.
- **The quotes, by script:** every REQ quote is found exactly once in REQUIREMENTS.md. The lines are: L138 (CT1, CT2), L146 (LV1), L147 (LV2), L148 (LV3 to LV5), L149 (LV6), L151 (LV7), L113, L114, L115, L116, L99, L121, L124 and L150 (WP1 to WP4), L91 (GR1, GR2), L169 (GR3), L179 (age lines, GR4, GR5), L135 (GR6, GR7).
- **The meaning:** whether each sentence says what its row says, I compared by eye.

## 2. Totals

| Status | Count |
|---|---|
| matches (requirement) | 49 |
| differs | 0 |
| no source | 2: GR2 `Kind: minimum`; WP2 unit `mV` |
| two sources word it differently, not picked | 2: the side "at or above" of LV1 and of LV7 |
| matches (source document only) | 0 |
| PROPOSED text, no source by design | 2: names of CT1, CT2 |

## 3. Table

| Row | Value | Sentence (REQUIREMENTS.md line, or plan) | Status |
|---|---|---|---|
| CT1 Kind | galvanic | L138 "Some cells are galvanic, others are solid state sensors." | matches (requirement) |
| CT1 Name | "Galvanic cell" | PROPOSED; L138 gives no name | no source, PROPOSED |
| CT2 Kind | solid state | L138 | matches (requirement) |
| CT2 Name | "Solid state sensor" | PROPOSED; L138 "solid state sensors" | no source, PROPOSED |
| LV1 cell type | CT1 | L144 "Galvanic cells:" > L146 | matches (requirement) |
| LV1 quantity, number, unit | age from installation, 12 months | L146 "The limit is 12 months from the date of installation by default" | matches (requirement) |
| LV1 level | warning | L146 "A cell past its age limit is a warning." | matches (requirement) |
| LV1 side | at or above | L146 "past its age limit"; A17 (a) "Past the limit"; against L179 "then a warning (orange) at the limit" and A16 (d) "a warning at the limit" | two sources word it differently, not picked (see 4.A1) |
| LV2 cell type | CT1 | L147, under L144 "Galvanic cells:" | matches (requirement), for galvanic only (solid state: Q2, F14 b) |
| LV2 number, unit, level | 18 months, warning | L147 "a second warning at 18 months from the date of manufacture" | matches (requirement) |
| LV2 side | at or above | L147 "at 18 months"; L179 "a warning (orange) at the limit" | matches (requirement) |
| LV3 | CT1, mV in air, info, below, 10 mV | L148 "below 10 mV is an info" | matches (requirement) |
| LV4 | CT1, mV in air, warning, below, 9.5 mV | L148 "below 9.5 mV is a warning" | matches (requirement) |
| LV5 | CT1, mV in air, critical, below, 9 mV | L148 "below 9 mV is a critical warning" | matches (requirement) |
| LV6 | CT1, mV in O2, critical, below, 35 mV | L149 "we don't want to dive with cells below 35 mV. This is a critical warning." | matches (requirement) |
| LV7 cell type, quantity | CT2, age from installation | L151 "counted from the date of installation" | matches (requirement) |
| LV7 number, unit, level | 5 years, warning | L151 "a 5 year limit … A solid state sensor past its limit is a warning."; A17 (a) | matches (requirement) |
| LV7 side | at or above | L151 "past its limit"; against L179 "at the limit" | two sources word it differently, not picked (see 4.A1) |
| LV8 | CT2, age from manufacture, `? (Q2)` | F14 (b) is open | open question, correctly marked |
| LV9 | all, linearity, `WP4` | FORMAT L714; L150; L151 "the 75% linearity limit always apply" | matches FORMAT; "all" is one of F14 (a)'s two answers (see 4.D3) |
| WD1 Shows | TX10, TX11 | app-texts TX10 = L127 calibration warning; TX11 = L122 | matches; the same two texts are also on sidewinder.md W1 (4.D4) |
| WP1 Filled | by the diver | L113 "Note the millivolts of the O2 sensor in the air." | matches (requirement) |
| WP1 Holds | cell mV in air, mV, required | L99 "a tick is not enough, the value must be written"; A7 follow-up | matches (requirement) |
| WP2 Filled | by the application | L114 "(Computed by the application.)" | matches (requirement) |
| WP2 Formula | WP1 divided by 0.21 | L114 "Divide that number by 0.21." | matches (requirement) |
| WP2 Holds | number, mV | no sentence gives the unit; derived from L114 and L116 | no source (derived) |
| WP2 Shown | `? (Q3)` | F19 is open | open question |
| WP3 Filled | by the diver | L115 "When doing the O2 flush, note the millivolts." | matches (requirement) |
| WP3 Holds | cell mV in oxygen, mV, required | L99 | matches (requirement) |
| WP4 Filled | by the application | L116 | matches (requirement) |
| WP4 Formula | WP3 divided by WP2 | L116 "Divide the actual millivolts by the theoretical value." | matches (requirement) |
| WP4 Holds | linearity, % | L121 "shown as a percentage" | matches (requirement) |
| WP4 Shown | 2 decimals, cut | L121 "with 2 decimals"; L124 "That value is cut, not rounded"; A6 (d) | matches (requirement) |
| WP4 Limit | critical, below, 75 % | L124 "below 75%: it is a critical warning", "judged on the value shown with 2 decimals", "74.996 is shown as 74.99 and raises the critical warning"; L150; A6 (c) | matches (requirement). 75.00 does not raise it, 74.99 does: consistent with L124. |
| GR1 Value | 60 s | L91 "the default is 60 seconds for the negative check"; A1 (a) | matches (requirement) |
| GR1 Kind | maximum | L91 "as a maximum"; A1 (a) | matches (requirement) |
| GR1 Default for | negative check | L91 | matches (requirement) |
| GR2 Value | 3 min | L91 "and 3 minutes for the positive check"; A1 (a) | matches (requirement) |
| GR2 Kind | minimum | Only P30: "keep going" is offered, "since it is not a maximum". No sentence says "minimum". | no source (derived by elimination) |
| GR2 Default for | positive check | L91 | matches (requirement) |
| GR3 Value | 6 h | L169 "The offer appears after 6 hours by default"; A12 (c) | matches (requirement) |
| GR3 What, "counted from the last change" | P29 | plan default; REQUIREMENTS.md "Open points" (L250 area): "Its proposed defaults P1 to P31 stand" | matches (requirement via accepted default) |
| GR4 Value | 1 months | L179 "It starts 1 month before the limit"; "It applies to the three age limits"; A16 (a), (b) | matches (requirement); the plural is forced by the closed unit list |
| GR5 Value | info | L179 "an info (blue) during that month"; A16 (d) | matches (requirement) |
| GR6 Value | 28 | L135 "When the date has no day, the limit counts from the 28 of that month."; A15 (d) | matches (requirement) |
| GR7 Value | info | L135 "It is an info (blue)."; A15 (e) is in the plan but cannot be cited (4.D5) | matches (requirement) |
| Q1 to Q4 | questions | see section 7 | see section 7 |

## 4. Findings

### A. Wrong value or wrong quote

No number, unit, level or formula constant differs from its sentence. All 47 quotes are exact and on the right line. Three readings are not stated by any sentence:

1. **LV1 and LV7, side "at or above".** The row sentences say "past":
   - L146: "A cell past its age limit is a warning."
   - L151: "A solid state sensor past its limit is a warning."
   - A17 (a): "Past the limit is a warning."

   Two other sentences, also cited on both rows, say "at":
   - L179: "then a warning (orange) at the limit."
   - A16 (d): "a warning at the limit."

   "Past" read strictly is `above`; "at the limit" is `at or above`. The difference is the day of the limit itself. I pick neither. The drafter picked "at or above" and wrote it as decided. LV2 does not have this problem: L147 says "at 18 months".
2. **GR2 `Kind: minimum`.** No sentence says "minimum". P30 says only "not a maximum". "Minimum" follows only because the plan's data model ("kind (a minimum or a maximum)") and FORMAT allow two kinds. It is the drafter's reading. The safe side is consistent: keep going is offered.
3. **WP2 unit `mV`.** No sentence gives it. It is derived from L114 ("Divide that number by 0.21") applied to millivolts, and from L116, which divides the actual millivolts by it. `Holds` cannot carry an origin.

### B. Missing: values or rules of the named sections that are on no row and no question

1. **L142, "linearity health (optional)".** One of the "3 limiting factors" of the cell type is optional. Nothing on the sheet records it, and no question cites L139 to L142.
2. **L151, the default for solid state millivolts.** "if the documentation of the CCR model gives values for the galvanic cells, we use the same values for the solid state cells; if it does not, we use the 75% threshold by default", and "my own millivolt levels for galvanic cells … do not apply to a solid state sensor" (A17 c and d). The sheet only shows it by absence: CT2 has no millivolt levels. There is no block or line for it.
3. **Absences the Level grammar cannot write.** FORMAT's Tables of keys, line 1161: a Level `Limit` is `LIMIT` or QM, never `none`, so the drafter's claim is correct. Not recorded:
   - L148 "The cell type has no upper limit in air."
   - L149 "The cell type has no upper limit in O2."
   - L124 "There is no warning level above 75% and no rule for a result above 100%".
4. **L143, a level that belongs to no unit.** "A value outside the range printed by a checklist is a warning." The same holds for L88 (warning, and critical where the manual says "prohibited"). This may belong on each unit row's `Limit` level. The main session decides.
5. **L86, the levels of a failed step.** "A failed step is a warning if the step is optional and a critical warning if it is mandatory". FORMAT line 757 names "the level of a failed step" as a general rule of this sheet. These are two GR blocks, absent. They are outside the sections the task names.
6. **Configurability flags, not values:**
   - L146 "it is a configurable setting".
   - L147 "one general setting for all models".
   - L148 "the levels are configurable".
   - L139 "a configuration option that the user can edit".
7. **Notification once per cell and per limit.** L179 and A16 (c), (e). No value, so not on the sheet.
8. **L127, the FX CCR tolerance.** It belongs to the FX CCR sheet, not here. Not missing.

### C. Questions that should not be one, or that are incomplete

1. **Q1 (waits for F14 a): not decided, but its main sentence is not quoted.**
   - L139 to L142: "The rules live in the cell type. They are a configuration option that the user can edit, with 3 limiting factors: … linearity health (optional)."
   - This bears directly on "a level that each cell type carries and the user can edit". I do not decide it.
   - The question also frames itself as a point of the sheet's layout ("The sheet writes the 75% … once").
2. **Q2 (waits for F14 b): not decided, but two sentences that bear on it are not quoted.**
   - L179: "the three age limits (installation, manufacture, solid state)". It lists one limit for solid state.
   - L151: "the age limit … always apply". Singular.
   - Q2 matches F14 (b) and waits for it, which FORMAT allows. It is not asked twice.
3. **Q4: depends on Q2, and is partly answered.**
   - L135 is about "a cell" in general: "When a cell has no manufacture date, the warning from the manufacture date cannot be shown: a warning tells the user…". If F14 (b) is answered yes, L135 already answers Q4 (yes).
   - Q4 has no `Waits for` and is not tied to Q2.
   - The same L179 and L151 sentences are not quoted.
   - It is not in `questions-for-arnaud.md`. S20 of `requirements-findings.md` sends it to this sheet.
   - No text for the missing date is in `app-texts.md` (grep: none).
4. **Q3 (waits for F19): possibly a point of presentation under D20.** It is the decimals shown for WP2, and no limit judges WP2. It is not asked twice, because it waits for F19, which is already open.
5. **S20, first half.** The drafter says it is decided. L147 "one general setting for all models" says the 18 months does not vary by model. It does not say whether the 18 months is a level of a cell type or one setting of the application. Placing it on CT1 rests on L139 ("The rules live in the cell type"), on L144 ("Galvanic cells:") and on FORMAT's Quantity list. What it does for solid state stays F14 (b).

### D. Other

1. **GR7 and A15 (e).** It has only its REQ origin. A15 (e) is in the plan, line 400, inside the line `- **A15 (d).** … **(e)** …`. FORMAT's rule for `ANSWER A15 e` cannot match that line. This is a limit of the script, not of the content: L135 gives the value.
2. **GR3 and GR2 rest on the defaults.** P29 and P30 are plan defaults, accepted per REQUIREMENTS.md "Open points" ("Its proposed defaults P1 to P31 stand"). They are not REQUIREMENTS.md sentences.
3. **LV9 `Cell type: all`, with Q1 open.** FORMAT line 714 imposes the shape. If F14 (a) is answered "per cell type", the format changes, not only the sheet.
4. **TX10 and TX11 shown twice.** They are on WD1 and on sidewinder.md W1 (line 109): the same texts named twice.
5. **The whole sheet rests on F11's proposal.** Its General rules part depends on F11 ("listed in one part of the cell types sheet"), which is unanswered. F8 raises nothing on this sheet.
6. **GR4 `1 months`.** The plural is forced by the closed unit list. The diver does not read it.

## 5. Scripts

Run from `/home/arnaud/Code/universal-ccr-checklist`.

- **`python3 -I -B tools/content/sheet.py check docs/content/cell-types.md`:** no output, exit 0.
- **`python3 -I -B tools/content/sheet.py check docs/content/sidewinder.md`:** exit 0. Whole output:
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
- **`python3 -I -B tools/content/sheet.py check docs/content/app-texts.md`:** exit 0. Whole output:
```
docs/content/app-texts.md:178: info: check 17 [Q2]: a sentence that this answered question quotes is not in REQUIREMENTS.md; the quote is kept as the record of what he was asked
docs/content/app-texts.md:186: info: check 17 [Q3]: a sentence that this answered question quotes is not in REQUIREMENTS.md; the quote is kept as the record of what he was asked
docs/content/app-texts.md:192: info: check 17 [Q4]: a sentence that this answered question quotes is not in REQUIREMENTS.md; the quote is kept as the record of what he was asked
docs/content/app-texts.md:245: info: check 17 [Q11]: a sentence that this answered question quotes is not in REQUIREMENTS.md; the quote is kept as the record of what he was asked
docs/content/app-texts.md:266: info: check 17 [Q14]: a sentence that this answered question quotes is not in REQUIREMENTS.md; the quote is kept as the record of what he was asked
```
- **My own inline read-only Python** (`python3 -I -B -c …`): it located every `REQ` Origin and Quote of `cell-types.md` in REQUIREMENTS.md by line. All 47 are found, each on exactly one line (listed in section 1). Exit 0.

## 6. Not checked

- The five check 17 info lines of `app-texts.md`. I did not compare them with `git log -p -- REQUIREMENTS.md`, which FORMAT asks for.
- The drafter's scripts `gen.py` and `numbers.py`. I did not run them.
- `tools/check.sh`. It generates files.
- Generated files: absent.
- The scan, transcription and claims sources of the task list. This sheet cites none of them.

## 7. Questions for Arnaud

None of my own. One point is for the main session rather than for him: the day of an age limit (4.A1), where "past its limit" (L146, L151, A17 a) and "at the limit" (L179, A16 d) are worded differently.
