## Domain check of the format growth (commit 591f7d1, diff 615206d...591f7d1)

**Checkout:** /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-fg1-domain. `git rev-parse --show-toplevel` gives that path and `git rev-parse HEAD` gives 591f7d1b7c74afe88b0e02e762f778c996ab1404.

### tools/check.sh (first run of the branch together with M4 wave 2)
- **Exit code 0. No failure.**
- Python: "Ran 429 tests ... OK" and "Ran 18 tests ... OK".
- Flutter: "02:15 +2908 ~1: All tests passed!".
- Integration: "01:00 +4: All tests passed!", then "PASS", "EXIT 0".
- `git status --short` was empty before the run and empty after it.
- Log: /tmp/claude-1000/s/825097398976/scratchpad/rv-fg1-domain/check.log

### Other scripts (read-only, output under the scratch folder)
- `python3 -I -B tools/content/sheet.py check` on the three sheets:
  - sidewinder: exit 0, info lines only (check 12, M1 to M10).
  - cell-types: exit 0.
  - app-texts: exit 0, info lines only (check 17, Q2, Q3, Q4, Q11, Q14).
- **The kept folder matches its sheets byte for byte (by script).**
  - I extracted `git archive 0a5ba6d` (docs, tools, REQUIREMENTS.md, input_data/checklists_templates) into the scratch folder.
  - The 0a5ba6d generator wrote the three files from the 0a5ba6d sheets. `cmp` with test/data/format/kept/*.json: sidewinder, cell-types and app-texts are identical.
  - The generator at HEAD on the HEAD sheets also writes bytes identical to the kept files.
  - Between 0a5ba6d and 591f7d1 the three sheets differ only in the `Format: 2` → `3` line (`git diff`).
  - The real numbers in the kept files (cell-types: 0.21, 1, 3, 5, 6, 9, 9.5, 10, 12, 18, 28, 35, 60, 75; sidewinder: 1.25, 5 min, 60 s) are therefore exactly the draft sheets' numbers.
  - Status: **matches (source document only)**. The sheets are drafts: no VALIDATIONS.md and no `ok`.
- No fault was run in a copy. My lens is the values; the three code reviewers run the faults.

### 1. rules.md (R14, section 1 rows, 2.4.3)
- **Requirement line numbers.** I checked them with `grep -n` on REQUIREMENTS.md: FIELD-04 L87, CELL-08 L143, CELL-31 L151. All match (requirement).
- **R14 quotes.** They match REQUIREMENTS.md word for word:
  - L151: "So my own millivolt levels ... always apply."
  - L143: the whole line.
  - L87: the whole line.
  - The test constants `cell31`, `cell08` and `field04` are checked by `expectQuoted` against REQUIREMENTS.md (trial.dart:838), and that test passed in check.sh.
  - Their sense agrees with requirements-reading.md (CELL-31 line 255, CELL-08 line 237, FIELD-04 line 140).
- **Decision quotes.** D36 ("one warning is recorded ... applies")") and D47 (11) ("the rules judge these limits ... silent failure") are each found once in decisions.md (grep -c = 1).
- **Every number of R14.1 to R14.17 is invented, from test/rules/support/trial.dart or r14_column_limits_test.dart:**
  - C1 limits 56.7 / 39.5 mV: r14 test `c1Limits`.
  - LV23 info < 41.3, LV24 warning < 37.7, LV25 critical < 33.1, LV26 ≤ 52.25: trial.dart:104-125.
  - CT21 galvanic and CT22 solid state: trial.dart:84-85.
  - WP21 60.1 mV: `_withCriticalAbove`. C3 61.3 mV: R14.15.
  - The trial.dart header says "INVENTED ... None is a limit, level ... of any rebreather".
  - Each expected result follows from these fixtures. I recomputed by hand R14.6 (40.0: info LV23), R14.7 (39.0: column warning), R14.8 (37.0: tie, column first), R14.9 (33.0: LV25 critical) and R14.13 (60.2: WP21 critical).
- **Solid state sensor, L151.** R14 gives exactly what L151 says.
  - R14.1 and R14.3 judge CT22 by the manual's column range: "a millivolt range printed by the model's checklist or manual does".
  - No galvanic mV level judges CT22: "my own millivolt levels ... do not apply to a solid state sensor" (rule R4; fixture).
  - The age and 75% limits stay with R7 and R8. R14 adds no level of its own (R14 rule 6, "No new limit").
- **Test names.** Each named test proves its sentence. R14.10-12 and R14.16-17 name FIELD-04 for "not judged" outcomes, as R5.20-R5.26 already do.

### 2. FORMAT.md version 3
- **`m or ft`**: cites L37 "the Imperial setting only changes depths to feet". Matches (requirement). Metric = m is not written literally in L37; it is the other side of that sentence.
- **`kg or lb`**: cites "Arnaud's answer Q9 (a) ... 'by the Metric/Imperial setting'". It matches sidewinder.md line 1097: "a) by the Metric/Imperial setting."
  - The row says REQUIREMENTS.md follows only after his yes (D46 (h)). It does not name W9 (a).
  - The weight is decided nowhere: sidewinder.md R24 keeps `Value V17: number, ? (Q9), required`. Only the invented fixtures use `kg or lb` (sample-unit V11, trial V43).
- **`hours and minutes`**: cites only D47 (5). **No citation of Q19** (sidewinder.md: "a) duration in hours and minutes"). `grep Q19 FORMAT.md` finds nothing. This is S1 below.
- **`cell age from installation`**: cites "Arnaud's answer Q11". It matches sidewinder.md Q11 "Arnaud: c" ("(c) the application shows the age of each cell from its installation date"). Its units `months` and `years` are already rows of the table (L146, L151).
- **Example lines.** All write `…` for numbers, with these exceptions:
  - line 604 writes "above 13" outside a quote (R1);
  - the column example (lines ~331-341) writes level `warning` on the exact Sidewinder case (S2);
  - the History example names the real R12 and Q42 (R2).
  - Fixture numbers (23 mV, 7, 41 %, 43, 12.5) are in sheets headed "invented for the tests". 12.5 mV is in the checklist-format example, which says "(Invented numbers and words...)".

### 3. checklist-format.md, sentences of fact
- "A depth is shown in the unit of the setting (... 'the Imperial setting only changes depths to feet')": matches L37 (requirement).
- "the weight follows the setting by Arnaud's answer Q9 ..., which REQUIREMENTS.md follows only after his yes": matches Q9 (a); pending W9 (a) is said.
- "the planned depth of the Sidewinder" as one value: matches sidewinder Q6 "Arnaud: Yes".
- Its example number 12.5 mV is marked invented.

### 4. Tests
- I searched the added lines of test/ and tools/ for 9, 9.5, 10, 13, 35, 60, 75, 8.5, 14, 12, 18 and 1.25 with mV, %, months or V. None was found outside the REQUIREMENTS quotes of rules.md R14 and r14_column_limits_test.dart.
- The real numbers that appear are only the kept generated files, checked above.
- draft_sheets_test quotes L56 (DATA-04) word for word, and L37 ("every pressure is typed and shown in bar").

### 5. What the branch must not decide
- **Q45** (level above the KISS ranges) is not decided in code. sidewinder.md is unchanged but for `Format`, and no column limit is written. Only FORMAT's example shows `warning` (S2).
- **F2** (value exactly on a number) is not decided. R14 rule 4 and R14.10 leave the number itself "not judged" with its question (D37). The new words `at ? (Qn) or above/below` keep it open.
- **R12** (solid state sensor below the low ends): no low end is written on any real sheet. R14.3's low bound is an invented fixture. No default exists in lib/ (I grepped the added lines of lib/, generate.py and sheet.py for levels and numbers: none).

### Findings
**Must be corrected before the merge:** none.

**Should be corrected, can come later (FORMAT.md, before the content-drafter writes Q19 and Q31 on the Sidewinder sheet):**
- **S1.** `hours and minutes` (FORMAT.md, the bullet near line 549 and the type table row) cites no answer of Arnaud, while the age cites Q11 and the weight cites Q9. Add "Arnaud's answer Q19 (a) of the Sidewinder sheet: 'duration in hours and minutes'".
- **S2.** The Column example (`Label: "MV"`, `PRINTED PROTEC table "Linearity Worksheet"`, `Part: WP1`, `Limit: warning when at ? (Q7) or above … mV`, `MANUAL M2`) and the view phrase "warning when above … mV" show the exact Sidewinder case whose level is open (Q45: orange or red). FORMAT line 20 says examples propose no content, but a drafter copying it writes `warning`. Write the level as `? (Qn)` in that example, or use an invented label and table.

**Remarks:**
- **R1.** FORMAT line 604, "above 13 ... whether 13 itself": this is the KISS M6 number outside a quoted example, against line 20. Use "…".
- **R2.** The FORMAT History example "row R12 removed and merged into this row (Q42)" uses the real R12 and Q42 of the Sidewinder sheet. Q42 is open, and its options are "removed" or "kept", not "merged". Use identifiers that do not collide.
- **R3.** The `kg or lb` row should name W9 (a) beside D46 (h). checklist-format.md line 384 says "Which unit each setting shows ... is milestone M5's", while the FORMAT table states m/ft and kg/lb. Align the two.
- **R4.** The invented 60.1 mV critical (R14.13) and 61.3 mV warning on the oxygen column (R14.15) sit next to the KISS 60 mV (M7). They are marked invented, but numbers far from the real ranges would not read as an answer to Q45.
- **R5.** FORMAT's placeholder example text "Check that bailout system is appropriate for the planned dive depth of {V1}" is the Sidewinder draft's proposed wording (R9), not a transcription or REQUIREMENTS.md text as line 20 asks.

### Item statuses (summary)
- **matches (requirement):** 9.
  - The three rules.md section 1 rows (L87, L143, L151).
  - The three R14 quotes.
  - FORMAT `m or ft` (L37).
  - checklist-format depth sentence (L37).
  - draft_sheets_test L56 and L37 quotes.
- **matches (answer on a draft sheet, not validated):** 4.
  - `kg or lb` and the weight sentence (Q9 a).
  - Cell age (Q11 c).
  - Shared depth (Q6).
- **matches (source document only):** the 3 kept files, compared with the draft sheets by script.
- **invented fixtures, marked:**
  - all R14 numbers;
  - the value_types_d47 test (30 months against LV21 at 7 months);
  - sample-unit (23 mV, 7, 41 %, 43);
  - checklist-format 12.5 mV.
- **differs:** none.
- **no source:** `hours and minutes` has no answer cited in FORMAT. The source exists (Q19 a) but is not cited (S1).

### Not checked
- The code paths of lib/data/format and sheet.py beyond the grep for defaults. That is the three code reviewers' lens.
- The faults of map section 8.

### Clean-up
- Scratch folder /tmp/claude-1000/s/825097398976/scratchpad/rv-fg1-domain, about 1 MB left: check.log, gen0a5/, genhead/.
- The project copy is deleted.
- The checkout's build and .dart_tool from check.sh are left in place.

### Questions for Arnaud
None new. Q45, F2, W9 and R12 are already filed.

**Verdict: merge**
