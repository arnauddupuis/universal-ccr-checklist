## Review of the format growth (FORMAT.md version 3): the grammar, FORMAT.md and the generator

**What I reviewed:** branch worktree-wf_1e27f877-d80-1 at commit 591f7d1, the diff `615206d...591f7d1`. I read it in the detached checkout /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-fg1-sheets. `git rev-parse --show-toplevel` gave that checkout and HEAD was 591f7d1b7c74afe88b0e02e762f778c996ab1404.

### tools/check.sh
This was the first run of the whole check on this branch together with the second wave of M4.
- `git status --short` before: empty.
- It ran in the checkout. Last lines:
  ```
  00:59 +4: All tests passed!
  PASS
  EXIT 0
  ```
  Log: /tmp/claude-1000/s/825097398976/scratchpad/rv-fg1-sheets/check.log
- `git status --short` after: empty. It was still empty after all my probes.
- Gates: `python3 -I tools/gate.py M2` gives "16 requirements, 0 not proven". M3 gives "49, 0 not proven". MC gives "77, 77 not proven", which is how it stood before this branch.

### 1. The six answers written on a copy of the real Sidewinder sheet
I edited a copy of the real sheet, kept with its two sibling sheets in /tmp/claude-1000/s/825097398976/scratchpad/rv-fg1-sheets/sheets/. The edit script is bin/apply.py in the same folder. The edits:
- **Head:** `Removed: Q33, Q35, V13, N1, N2, V4, R39, R43`.
- **Q4:** R1 and R2 get `Source: merged, KISS header "NAME:"` and `"DATE:"`, with a `Why` whose origin is `ANSWER Q4`. N1 and N2 are removed.
- **Q6:** V1 is `number, m or ft, ? (Q41)` with an `ANSWER Q9` origin. R9 says `{V1}` and has `Value: none` (origin `ANSWER Q6`). V4 is removed.
- **Q11:** V5 is `cell age from installation, months, filled by the application, per cell`. The text of R10 no longer holds the blank.
- **Q19:** V15 is `hours and minutes, none, optional`.
- **Q25:** R39 is merged into R11 (`merged, KISS S2.5`).
- **Q26 b:** R43 is merged into R42 as the whole S2.8.
- **Q31:** C1 gets `Limit: ? (Q45) when at ? (Q46) or above 13 mV` (MANUAL M6, ANSWER Q31). C3 gets the same with 60 mV (MANUAL M7).
  - The About of Q45 gains C1 and C3.
  - A new open question Q46 holds the edge.
  - The level stays `? (Q45)` because Q45 is open. I decided no content.

Results:
- `sheet.py check` exits 0.
- `generate.py folder` writes the three files. The new keys are as expected:
  - V1: `"unit": null, "unitBySetting": "depth"`.
  - V5: `cellAgeFromInstallation`, `"months"`, `required: false`, `perCell: true`.
  - V15: `hoursAndMinutes`.
  - C1 and C3: `limits` with `side: "high"` and `numberRaises: {"undecided": "sidewinder.Q46"}`.
- The Dart decoder reads all three files as shipped with no error. Each encodes back to the same bytes. I used a script with the decoder and encoder that draft_sheets_test uses: decodeModelFileText (shipped), decodeCellTypesFileText, decodeAppTextsFileText, then formatJsonText.
- `kg or lb` on V17 (a separate variant, since W9 is not answered) also passes check, the generator and the round trip.
- An open question that names a removed block is refused. I removed R12 while Q42 is still open: `36.about-removed [Q42]`.
- The move of his words on R12 works when Q42 is answered (answered on the copy only, as a probe). The `History:` line in the FORMAT form on R20 makes check exit 0.
- **Reading copy:** the view of my copy says each form in words Arnaud can read:
  - "in m or ft, as the Metric or Imperial setting says"
  - "shows {V1}, the value of the header R4"
  - "not typed: the application shows the age of each cell from its installation date"
  - "a duration typed in hours and minutes"
  - "? (Q45) when above 13 mV (exactly 13 mV: ? (Q46))"
  - "N1 (removed)", "R39 (removed)"
- **All six answers can be written today.** The drafter must also add C1 and C3 to the About of Q45, and give the edge question a new number. The map's Q44 is already used.

### 2. New checks and refusals (each one run by me)
Every probe below was refused with the named part:
- `Format: 2` on a sheet that uses the new forms: `5.format`.
- `m or ft` in a column limit, in a tolerance, in a rule, in `kg or lb` in a level, in a Holds, and in a general rule Value: `4.grammar` each.
- `m or ft` on `text`: `28.unit`. On an undecided type: `28.setting-unit`.
- `filled by the application` on a `number` or on an undecided type: `28.filled-by-application`.
- The cell age with `required`, or with `? (Q11)`: `filled-by-application`. Not per cell: `age-per-cell`. In mV: `28.unit`.
- `hours and minutes` per cell: `never-per-cell`. In min: `28.unit`.
- Holds `hours and minutes` or cell age: `4.grammar`.
- Limit units (`29.limit-unit`):
  - on a value: mV on V8 in %; bar on an `m or ft` value; h on V15 in `none`;
  - across files: % on C1, whose part WP1 holds mV.
- Without cell-types.md: "not checked" for checks 29 and 33, and exit 0.
- Column limits on WP2, which the application fills: `33.column-limit`. Without origin: `17.needed`. A lone `Limit: none`: grammar. Before `Part`: `3.order`.
- The side-alone word in a Rule: `4.grammar`.
- A placeholder of a value of an earlier step: `18.value`.
- An unknown identifier in About: `36.about-exists`.
- An answered question with a `? (Qn)` of itself still on the sheet, naming a removed block: `36.about-removed`.

### 3. Mutation
- `python3 -I tools/content/mutation.py`, last lines:
  ```
  2212: killed
  2228: killed
  206 places, 206 caught by a test, 0 not caught
  ```
  Every new failure site was killed: 1175, 1565, 1769, 1774, 1776, 1778, 1841, 1937, 1969, 2053 and 2057.
- Eight faults of my own in the new lines of generate.py, each caught by a Python test:
  - G1, `kg or lb` gives depth: `test_the_values_of_format_version_3`.
  - G2, the cell age removed from NO_NUMBER_TYPES: `Refusals.test_limit_with_a_number_on_a_value_without_number [cell age]`.
  - G3, the same for hours and minutes: same test `[hours and minutes]`.
  - G4, the side-alone word always high: `test_a_limit_that_decides_its_side_alone [below]`.
  - G5, the column unit never compared: `test_the_unit_of_a_column_that_shows_a_part_is_compared_by_the_generator_too`.
  - G6, an empty `limits` written on every defined column: `test_worksheet_of_a_definition`.
  - G7, a wrong wire word for hours and minutes: `test_the_values_of_format_version_3`.
  - G8, `part` dropped from a column: `test_worksheet_of_a_definition`.
- Six faults of mine in sheet.py, each caught:
  - check 36 ignores the markers left: case 255;
  - HOLDS takes `hours and minutes`: case 231;
  - limit-unit skips the setting units: case 244;
  - column-limit accepts a part whose Filled is undecided: case 251;
  - the view drops "(removed)": the D47 view test;
  - plain_limit drops the edge question: the same view test.

### 4. D29 and D25
- I found no sheet that passes `check` while the generator crashes on it. The side-alone word generates and round-trips in a value, a level, a part and a column. The fully undecided form, a column tolerance, a whole `? (Q45)` column limit and a WP1 Holds with an undecided unit all do too.
- The key order of the generator is the encoder's: every probe re-encodes to the same bytes.
- One case of D29 not holding is found below (Should 3).
- One D25 exception grows (Should 2).

### 5. FORMAT.md against the script
- The three real sheets differ from main by line 4 only (`- Format: 3`). No `Arnaud:` or `History:` line moved.
- The committed views equal a fresh `view` of the real sheets.
- The unit tables, types, column table, head, checks 5, 18, 28, 29, 33 and 36, and the "not checked" list match the script.
- Two sentences that no check holds are not marked as such (Should 1).

### 6. test_real_sheet_numbers.py
- Its own BOUND regex learned `at ? (Qn) or above` and `at ? (Qn) or below`. It imports no pattern of sheet.py.
- On my edited copy it reads two "a bound whose side alone is decided" forms, with `differences(...) == []` for all three files.

### Findings

**Must be corrected before the merge**
None.

**Should be corrected, can come later**
1. **FORMAT.md presents two rules as held, but no check holds them** (map section 5; D47 (7), (13)). The report admits both are "text only", but FORMAT.md does not say so.
   - "a value `filled by the application` … is shown in a field under the sentence, never inside it" (FORMAT.md, "Blanks in a sentence"). Probe: R10 with `Text: "Check age of sensors: {V5.1}"` passes check, the generator and the decoder.
   - The move of his words to a `History:` line of the merged row ("Who may change a sheet").
   - Correction: add a `18.filled-by-application` part that refuses a placeholder of such a value, and say in FORMAT that the History move is not checked. Do it before the content-drafter round, which writes R10 next.
2. **A D25 exception grows with the two new types.** A numbered limit on `cell age from installation` passes `sheet.py check`. Only the generator refuses it, at `sidewinder.md:311`. The decoder refuses it too.
   - The case a drafter is most likely to write is exactly this: `Limit V5: warning when above 12 months`, since its unit matches. The same holds on `hours and minutes` with a `? (Qn)` unit.
   - It is listed in checklist-format.md:225 as refused only by the generator.
   - Correction: one part of check 29 (a numbered limit on a type that holds no number), and remove the item from that list. Place: sheet.py check 29.
3. **Without cell-types.md beside the sheet, the generator writes a file that the decoder refuses** (D29). With C1 at `above 13 %`, check exits 0 with "not checked" and `generate.py` writes the file. Decoded with the real cell types, the file gives `$.worksheets[0].columns[0].limits[0].unit … (unitMismatch)`.
   - It is only a corner case: seal refuses "not checked", and docs/content always holds cell-types.md.
   - Correction: the generator refuses a column limit whose part it cannot read, instead of writing it (generate.py `worksheet()`, `unit_of = None`).
4. **A value in `m or ft` or `kg or lb` can carry `Limit: warning when above 30 ? (Q46)`.** It passes check, the generator and the decoder. No answer to Q46 can ever be written there, because check 29 refuses every unit of the list on such a value.
   - Correction: on a value whose unit follows the setting, allow only `none` or `? (Qn)` as its limit, and say so in FORMAT ("Values and their limits").

**Remarks**
- `kg or lb` is in the grammar now. Nothing stops a drafter from writing it before Arnaud's yes to W9 (D47 (4)). REQUIREMENTS.md line 37 still says "the Imperial setting only changes depths to feet". The FORMAT unit table says this, so the drafter's brief must too.
- A header row may now name another header's value in its own Text: `Planned Set Point: {V1}` passes and decodes. FORMAT says "Any row may". This is harmless but odd for a label.
- A depth per cell (`number, m or ft, required, per cell`) passes and decodes. It means nothing, but it is not wrong.
- On the real sheet, the drafter must also update the stale `Why` of R10 ("A colon before the blank") and Q45's About.
- I could not check the report's claim of 41 faults. My own 14 faults in sheet.py and generate.py were all caught.

### What I did not review
- The Dart decoder, cross_file_check.dart, judge_run.dart, rules.md and the schema. Two other reviewers have those.
- DATA-04 on my edited copy: I ran only the decode and same-bytes round trip of draft_sheets_test, not its type and unit assertions.
- The milestone needs no device.

### Questions for Arnaud
None.

Scratch kept (logs, the sheet copy and the probe scripts): /tmp/claude-1000/s/825097398976/scratchpad/rv-fg1-sheets. I deleted the probes, mutant copies and temp folders.

Verdict: merge
