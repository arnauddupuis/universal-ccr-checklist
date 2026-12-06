## Domain check of commit b5ffa93: the three files generated from the draft content sheets

The three files match their sheets value by value. I found no wrong value, nothing missing and nothing invented. Every number, side and level in `cell-types.json` also matches the REQUIREMENTS.md sentence its sheet quotes. Three things should be corrected later; nothing has to be corrected before the merge.

**What I checked:** the checkout `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m2w2a-dom` at HEAD b5ffa93d2cf0, and these pairs:
- `assets/checklists/sidewinder.json` against `docs/content/sidewinder.md`
- `assets/checklists/app-texts.json` against `docs/content/app-texts.md`
- `assets/checklists/cell-types.json` against `docs/content/cell-types.md` (untracked, as expected)

All three sheets are drafts: none has `## Validation` and `docs/content/VALIDATIONS.md` does not exist. All three files say `"sheet": {"file": …, "state": "draft"}`. So no item can have the status "matches (validated sheet)". "Equal to sheet" below means equal to a draft. For `cell-types.json` I also give the REQUIREMENTS.md status.

### Counts (all by script unless marked by eye)

**`sidewinder.json`:**
- **Rows:** 49 in the sheet and 49 in the file, in the same order. All equal: 7 headers in `headers`, then 42 rows in S1.
- **Values:** 19, all equal. Checked: type, battery, unit, required, perCell, label, options.
- **Limits:** 43 Limit lines in the sheet give 8 entries in the file, all equal: the V14 bound and 7 undecided limits with their printed words. The other 35 lines say `none` and correctly give no entry.
- **Durations:** 37 Duration lines give 3 entries, all equal: R35, R37 and R46. The other 34 say `none`.
- **Other row keys:** printed durations, hardware, fills, parent, roles, ticks and row `questions` are all equal.
- **Undecided markers:** 44 in the file: 42 in rows, plus `sources[1].document` (Q1) and the list title (Q2). Each stands where the sheet has `? (Qn)`. None holds a value.
- **The 61 `? (Qn)` of the sheet:**
  - 20 are on Source, Place and Kept lines. They are carried as `questions`, not as values.
  - 41 are in value places and give the 44 markers. Q17 covers `side` and `numberRaises`, and the whole `Value V15: ? (Q19)` covers `type`, `unit` and `required`.
- **Questions:** the file names 38 questions, the same 38 the sheet defines. None is missing and none is extra. Q33 and Q35 are removed on the sheet and absent from the file.
- **Nothing the sheet does not say:** the script compares each row both ways and found no extra key, value, default or number.

**`app-texts.json`:** 19 texts, all equal character for character. Only the `Text` line is carried, never `Shown`. The sheet has no `Placeholder` lines and the file has no `placeholders`. Only `en` is present.

**`cell-types.json`:** all equal to the sheet.
- 2 cell types.
- 9 levels: 7 bounds, 1 undecided (Q2) and 1 `{"part": WP4}`.
- Worksheet definition WD1 with its `what` and `shows`, and its 4 parts: `filled`, `holds`, 2 formulas, `shown` and the WP4 limit.
- 9 general rules.
- All 60 `REQ "…"` origins of `cell-types.md` are verbatim in REQUIREMENTS.md (also true for the 93 of `sidewinder.md`).

### `cell-types.json`, its sheet and REQUIREMENTS.md side by side (compared by eye)

| Item | File | Sheet | REQUIREMENTS.md | Status |
|---|---|---|---|---|
| LV1, CT1, age from installation | warning, high, numberRaises true, "12" months | line 32: "warning when at or above 12 months" | line 146: "The limit is 12 months from the date of installation… past its age limit is a warning"; line 179: "a warning (orange) at the limit" | matches (requirement) |
| LV2, CT1, age from manufacture | warning, high, true, "18" months | line 42: "at or above 18 months" | line 147: "a second warning at 18 months from the date of manufacture" | matches (requirement) |
| LV3, CT1, millivolts in air | info, low, false, "10" mV | line 51: "info when below 10 mV" | line 148: "below 10 mV is an info" | matches (requirement) |
| LV4 | warning, low, false, "9.5" mV | line 59 | line 148: "below 9.5 mV is a warning" | matches (requirement) |
| LV5 | critical, low, false, "9" mV | line 67 | line 148: "below 9 mV is a critical warning" | matches (requirement) |
| LV6, CT1, millivolts in oxygen | critical, low, false, "35" mV | line 75 | line 149: "below 35 mV. This is a critical warning" | matches (requirement) |
| LV7, CT2, age from installation | warning, high, true, "5" years | line 82: "at or above 5 years" | line 151: "a 5 year limit, counted from the date of installation… past its limit is a warning"; line 179 | matches (requirement) |
| LV8, CT2, age from manufacture | `{"undecided": "cell-types.Q2"}` | line 93: `? (Q2)` | not settled | marker equal to sheet |
| LV9, all, linearity | `{"part": "cell-types.WP4"}` | line 99: "WP4" | lines 150 and 151 | equal to sheet |
| WP1 | diver, cellMillivoltsInAir, mV, required | lines 109–112 | lines 99 and 113 | equal to sheet. Type and unit have no REQ origin on the sheet |
| WP2 | application, number, mV; WP1 ÷ "0.21"; shown undecided Q3 | lines 116–121 | line 114: "Divide that number by 0.21" | divisor: matches (requirement). `shown` is a marker equal to sheet |
| WP3 | diver, cellMillivoltsInOxygen, mV, required | lines 125–128 | lines 99 and 115 | equal to sheet |
| WP4 | application, linearity, %; WP3 ÷ WP2; 2 decimals, cut; critical, low, false, "75" % | lines 132–146 | line 116 (formula); line 121 ("2 decimals"); line 124 ("below 75%… critical… cut, not rounded: 74.996 is shown as 74.99") | matches (requirement) |
| GR1 | "60" s, maximum, defaultFor negativeCheck | lines 153–159 | line 91: "60 seconds for the negative check, as a maximum" | matches (requirement) |
| GR2 | "3" min, **minimum**, defaultFor positiveCheck | lines 164–169; `Kind` has Origin ANSWER P30 only | line 91: "3 minutes for the positive check". The kind is in no sentence; plan P30: "keep going… since it is not a maximum" | 3 min: matches (requirement). "minimum": no REQ sentence; the sheet's only origin is P30 |
| GR3 | "6" h | line 174 | line 169: "after 6 hours by default" | matches (requirement) |
| GR4 | "1" months | line 182 | line 179: "It starts 1 month before the limit" | matches (requirement) |
| GR5 | level info | line 190 | line 179: "an info (blue) during that month" | matches (requirement) |
| GR6 | "28", no unit | line 197 | line 135: "counts from the 28 of that month" | matches (requirement) |
| GR7 | level info | line 204 | line 135: "It is an info (blue)." | matches (requirement) |
| GR8 | level warning | line 211 | line 86: "a warning if the step is optional" | matches (requirement) |
| GR9 | level critical | line 217 | line 86: "a critical warning if it is mandatory" | matches (requirement) |
| CT1, CT2 | "Galvanic cell" galvanic; "Solid state sensor" solidState | lines 12–23 | line 138 gives the kinds; the names are PROPOSED | kinds: matches (requirement). Names: equal to draft sheet |

The Sidewinder values that REQUIREMENTS.md gives, compared by eye:
- **R20, computer battery V14:** battery B1, V, optional, tick mandatory; limit warning at 1.25 V, its side undecided (Q17), printed words "(>1.25V)". REQUIREMENTS.md lines 102, 205 and 88: matches (requirement) for the level, the tick and "optional".
- **R35, negative check:** 60 s, maximum, keep going false. Line 219: matches (requirement).
- **R37, positive check:** the default, keep going true. Lines 219 and 91, plus P30: matches (requirement).
- **R46, pre-breathe:** 5 min, minimum, keep going undecided (Q28). Printed KISS "for at least 5 minutes": matches (source document only). The tick and role are undecided (Q27), as on the sheet.

### Findings

**Must be corrected before the merge:** none in the three files. No value, text, number, side or level differs.

**Should be corrected, can come later:**

1. **GR2 "minimum" loses its only source in the file.**
   - Where: `tools/content/generate.py`; `docs/step-7/checklist-format.md`, line 574 ("Under any other key: not carried").
   - What: the origins of a general rule's `Kind` line are dropped. In `cell-types.json`, `generalRules[1]` says `"kind": "minimum"` with the sources REQ line 91 and "A1 a". Neither says "minimum". The sheet's only origin for it, `ANSWER P30` (cell-types.md line 168), is not in the file. GR1's Kind origins are dropped too, but GR1's Value sources already say "as a maximum".
   - Evidence: read in the file and the sheet. It is not a difference between file and sheet: the generator follows the specification.
   - Correction: carry the Kind origins into the rule's `sources`, or add sources on `kind`. When: before M3, whose gate asserts each shipped value against its requirement.
2. **The cell types and texts files drop their open questions.**
   - What: checklist-format.md item 15 drops the `Questions` lines of these two sheets. LV9 (`Questions: Q1`: whether the 75% is one value for the whole application or a level per cell type that the user can edit) and GR7 (Q4) read as decided in the file. The same holds for TX1, TX7, TX16, TX18 and TX19 (Q26, Q27).
   - Risk: today the whole file is "draft", which covers it. But a test build cannot show that this one level is open.
   - Correction: allow `questions` on levels, parts and general rules in a draft. When: the main session, before the format is frozen.
3. **The percentage step of `linearity` is not stated where the code will read it.**
   - Where: `docs/step-7/checklist-format.md`, lines 386–396.
   - What: it never says that a `linearity` part holds the quotient shown as a percentage. That is the step between WP3 ÷ WP2 (about 0.9) and the limit "75" %, and the step that makes "2 decimals, cut" apply to the percentage (74.996 → 74.99). FORMAT.md line 749 says it; the file format specification does not.
   - Correction: add one sentence quoting FORMAT.md line 749. When: before M3/M6 implement the limit and the cut.

**Remarks:**
- The origins of WP4 `Shown` (REQ "cut, not rounded…" and A6 d) and of every Part `Filled` are not carried: `shown` has no `sources`. The values themselves are correct.
- LV1, LV2 and LV7 `numberRaises: true` (at or above). REQUIREMENTS.md says "past its limit" (lines 146 and 151) and also "a warning (orange) at the limit" (line 179, A16 d). The sheet follows line 179, so this is not a question.
- The author's report (`/home/arnaud/Code/universal-ccr-checklist/docs/step-7/reviews/m2-wave-2a/report-generator.md`) is out of date now that `cell-types.md` exists:
  - Line 64 says the W1 column types "belong to the missing cell types sheet".
  - Its "not carried" list (lines 132–139) omits what `cell-types.md` loses: the Kind origins (finding 1), the Shown and Filled origins, and the questions Q1 and Q4.
  - Its line claim that R37's default is at sidewinder.json line 771 is correct.

### Commands (run from the checkout; outputs went to scratch only)

- **Sheet checker:** `python3 -I -B tools/content/sheet.py check docs/content/{sidewinder,cell-types,app-texts}.md`. Exit 0 for all three.
  - sidewinder: 10 info lines (check 12, M1 to M10 found in claims).
  - cell-types: no output.
  - app-texts: 5 info lines (check 17, Q2, Q3, Q4, Q11 and Q14 quote sentences no longer in REQUIREMENTS.md).
- **Regeneration:** `python3 -I -B tools/content/generate.py folder docs/content <mktemp dir>`, exit 0. `cmp` against `assets/checklists/*.json`: all three byte-identical.
- **Sidewinder comparison:** `/tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/63c04285-a8f0-4056-97cf-34125324bddc/scratchpad/cmp_sw.py`. It is an independent line reader written from the mapping table, not `sheet.py`'s parser. Output: "sheet rows 49 json rows 49 / order equal: True / MANUAL ref …R35.durations[0].sources[1].reference 'M2, PDF page 24' / checked {'rows': 49, 'values': 19, 'limits': 8, 'durations': 3, 'markers': 42} differences 0 / json markers total 44". Exit 0. The MANUAL reference equals "Mn, <Page>" as specified, and M2's Page is "PDF page 24".
- **Cell types comparison:** `…/scratchpad/cmp_ct.py`. Output: "{'cellTypes': 2, 'levels': 9, 'worksheetDefinitions': 1, 'generalRules': 9} parts 4 diffs 0". Exit 0.
- **App texts:** an inline script found 19 texts in each, "equal: True", no other keys, languages {'en'}. Another inline script checked the question ids: 38 used, all 38 defined.
- **REQ quotes:** an inline check found every `REQ "…"` origin of cell-types (60) and sidewinder (93) verbatim in REQUIREMENTS.md. The 5 app-texts quotes it did not find are those of answered Q blocks, the same ones check 17 reports.
- **Dart test:** `flutter pub get`, then `flutter test test/data/format/draft_sheets_test.dart`: "+10: All tests passed!". It decodes the three files with cell types and texts present. `git status` afterwards shows only `?? docs/content/cell-types.md`.

Compared by eye, not by script: the model, battery, sources, worksheet W1 and columns C1 to C4, the heads of the list and section, `model.questions` (Q4, Q32, Q39, from the N blocks' Kept lines), and the REQUIREMENTS.md table above.

### What I did not check
- FORMAT.md was not read whole; I read only the parts on parts and general rules.
- The sheet texts were not compared with the PROTEC and KISS documents. That is the sheet's own review, outside this task.
- No fingerprint or VALIDATIONS.md line could be checked: all three sheets are drafts.
- The files hold only `en`, so there were no translations to check.
- I did not run `tools/check.sh`, as instructed.

### Questions for Arnaud
None. Every open point is already a question on its sheet: cell-types Q1 to Q4, Sidewinder Q1 to Q40.
