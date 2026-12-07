
# Format growth for D47, round 2 (FORMAT.md version 3, the grammar, the generator): report

## Result
Steps 4, 5 and 6 of section 7 of the map are done, in four commits.
- `tools/check.sh` exits 0 on the last commit `517b8f2`, run with a clean tree.
- `python3 -I tools/content/mutation.py` reports 206 places, all caught.
- Each of the 41 faults I made (section 8 of the map, plus a few of my own) failed at least one test.
- `lib/` is unchanged: the generated invented files decode through the one entry point and encode back to the same bytes, so the generator and the decoder do not disagree anywhere.
- The kept folder still decodes to the same bytes (`kept_files_test`, inside `tools/check.sh`).

## Before starting: one check failed, and I went on
`git merge-base --is-ancestor main HEAD` failed. `main` (`7238f70`) has moved since this worktree was made, by two commits:
- `4a9c28d`: two M4 reports;
- `7238f70`: `docs/step-7/shell-settings.md`.

They are docs only and touch none of my files. The brief names this worktree at `2b212c3`, so I worked in it. `git rev-parse --show-toplevel` and `git branch --show-current` gave the worktree and `worktree-wf_1e27f877-d80-1`.

## `tools/check.sh`
Run on `517b8f2` with a clean tree. Log: `/tmp/claude-1000/s/825097398976/scratchpad/fg1-sheets/check1.log`. It ran every step, the Linux integration tests included. Last lines:
```
00:27 +4: All tests passed!
PASS
exit 0
```

## `python3 -I tools/content/mutation.py`
Run on the `sheet.py` of the commits, which is byte-identical to the one in the copy taken at the start of the run. Log: `/tmp/claude-1000/s/825097398976/scratchpad/fg1-sheets/mutation1.log`. Last lines:
```
2212: killed
2228: killed
206 places, 206 caught by a test, 0 not caught
```

## Gates
- `python3 -I tools/gate.py M2`: `M2: 16 requirements, 0 not proven`.
- `python3 -I tools/gate.py MC`: `MC: 77 requirements, 77 not proven`. That is how it stood before; it is out of this task.

## Git
- Start: `2b212c3`.
- Commits:
  - `3073375`: step 4. FORMAT.md version 3, `sheet.py`, the fixtures, `test_sheet.py`. At this commit alone the generator tests fail, and the real sheets still say Format 2, which check 5 refuses.
  - `d87c31b`: step 5. `generate.py`, `test_generate.py`, `test_real_sheet_numbers.py`, `draft_sheets_test.dart`, `checklist-format.md`.
  - `90da6c1`: step 6. `- Format: 3` in the three sheet heads, that line only. The three reading copies were written again by the script and came out unchanged.
  - `517b8f2`: one FORMAT.md sentence for D47 (7).
- `git status --short` is empty.

## Step 4: the grammar and FORMAT.md version 3 (done, `3073375` and `517b8f2`)
`tools/content/sheet.py`:
- **Format 3 only.** Check 5 accepts `3` and nothing else. Tests: case `5.format` with `Format: 2`, and with `4`. Fault V1 (check 5 accepts both 2 and 3) failed `test_case_056_D47_5_format`.
- **`m or ft` and `kg or lb` on a typed number only.** `SETTING_UNIT` is used in `VALUE` only, so `LIMIT`, `HOLDS`, `GRULE_VALUE` and `rule_re` refuse it by grammar. `TYPE_UNITS['number']` gains the two words. A new part, `28.setting-unit`, refuses them on a type that is `? (Qn)`.
  - Faults U1 (allowed in `LIMIT`), U2 (in `HOLDS`), U3 (in a general rule), U4 (on `text`) and U5 (on an undecided type): each failed its case (`test_case_224` to `228`).
- **`hours and minutes`.** Unit `none`, never per cell.
  - Fault H1 (per cell accepted) failed `test_case_234_D47_28_never_per_cell`.
  - Fault H2 (with a unit) failed `test_case_233_D47_28_unit`.
- **`cell age from installation`.** Units months or years, a third word `filled by the application`, always per cell. New parts `28.age-per-cell` and `28.filled-by-application`: the word on another type, or on a type `? (Qn)`, and this type with `required`, `optional` or `? (Qn)`.
  - Faults that failed tests: A1 (required accepted) failed cases 237 and 238; A2 (the word on a `number`) failed 239 and 240; A3 (not per cell) failed 236; A4 (in mV) failed 235.
- **What a part holds is a list of its own (D47 (18)).** `HOLDS_TYPE` is `number`, `text`, `date`, the two millivolt types and `linearity`. Fault A5 (`HOLDS` back on `TYPE`) failed cases 229 to 232, which cover choice, battery, hours and minutes and cell age.
- **A limit that decides its side alone.** `LIMIT_WORD` gains `at ? (Qn) or above` and `at ? (Qn) or below`, in limits only, not in rules.
  - Fault W4 (the word accepted in a rule) failed `test_case_241`.
  - A test shows the form accepted in a value, a level and a part.
- **The limits and printed limits of a column that shows a part.**
  - Check 33 no longer counts `Printed limit` and `Limit` as own keys of a column with `Part`, unless its worksheet is a printed table.
  - The new part `33.column-limit` refuses limits on such a column when the part is `? (Qn)`, when the `Definition` is `? (Qn)`, or when the part's `Filled` in `cell-types.md` is not `by the diver`. Without `cell-types.md` it prints "not checked".
  - Faults that failed tests: C2 (a part filled by the application, or one whose `Filled` is undecided) failed cases 250 and 251; C3 (undecided part) failed 249; C4 (undecided definition) failed 252; C5 (`Limit` still an own key) failed 246 tests.
- **A limit is in the unit of what it judges (D47 (12)).** New part `29.limit-unit`. It covers the limits of a value (`none` and the setting units included), of a part, of a column of a printed table, and of a column that shows a part, compared with that part's `Holds` in `cell-types.md`. Without `cell-types.md` it prints "not checked". A tolerance whose two units differ stays `4.tolerance-units`.
  - Faults that failed tests: L1 (not checked on values) failed 4 cases; L2 (not checked on parts and printed-table columns) failed 2; C1 (not checked on a column with a part) failed case 247.
- **A placeholder may name a value of a header of the same list** (check 18). The header rows are the rows written under the list, which is what the generator puts in `headers` and the decoder in `headerValuesOfRow`.
  - Fault S18a (a header of another list accepted) failed case 256.
  - Fault S18b (any value of the sheet accepted) failed cases 120, 256 and 257.
  - Fault S18c (header values dropped) failed 244 tests, since the sample uses the form.
- **Removed blocks in `About`** (check 36). An answered question, with no `? (Qn)` of it left, may name an identifier listed in `Removed`. An open one fails the new part `36.about-removed`.
  - Fault S36a (an open question accepted) failed cases 253 to 255.
  - Fault S36b (any unknown identifier accepted) failed case 217.
  - Fault S36c (the acceptance dropped) failed 245 tests.
- **The reading copy (`view`)** says each new form in plain words. A test reads them on the fixture as Arnaud would:
  - `V10: number, m or ft, required (in m or ft, as the Metric or Imperial setting says)`
  - `V12: hours and minutes, none, optional (a duration typed in hours and minutes)`
  - `V13: cell age from installation, months, filled by the application, per cell (not typed: the application shows the age of each cell from its installation date)`
  - `shows {V1}, the value of the header R2`
  - `warning when above 23 mV (exactly 23 mV: ? (Q13)) printed SAMPLE S1.2 "(sample bound 7)" → no limit`
  - `| Q14 | R23 (removed) | Sample answer fourteen, invented for the tests. |`
  - Faults P1 and P2 each failed that test.

`docs/content/FORMAT.md` version 3:
- the version text and a list of what version 3 adds;
- in "Who may change a sheet", the words of Arnaud on a removed block move to a `History:` line of the row it is merged into;
- the head example;
- the column limits under "Worksheets", with a syntax example;
- the header placeholder, and the exception that the age of the cells stands in a field under the sentence (D47 (7));
- the types table, the third word `filled by the application`, the per-cell rules, and a second unit table for `m or ft` and `kg or lb` with its sources;
- the two new limit words, and that a limit is in the unit of what it judges;
- `About` and removed blocks under "Questions";
- `Holds` and `HOLDS_TYPE`;
- checks 5, 18, 28, 29, 33 and 36, and "not checked" now also for checks 29 and 33;
- the shared grammar, the head table and the Column table.

The fixture `sample-unit.md` now holds every new form: row R25 with V10 to V13, the limits and printed limit of column C1 with Q13, and Q14 answered about the removed row R23. Its head and the four fixtures say `Format: 3`.

I also changed the inputs of six existing cases, so that they still fail only their own part on the grown sample. Their expected parts did not change: `6.value`, `7.not-every-number`, `21.entry`, `26.step-extra`, `28.never-per-cell` and `28.header-one-value`.

## Step 5: the generator (done, `d87c31b`)
`tools/content/generate.py`:
- `m or ft` and `kg or lb` give `"unit": null` with `"unitBySetting": "depth"` or `"weight"`, in the encoder's key order.
- The two new type words; `filled by the application` gives `"required": false`.
- The side-alone word gives the side, with `numberRaises` undecided.
- Columns with `Part` get `limits` after `part`, in the unit of the part read from the sibling `cell-types.md`.
- The refusal of a limit with a number now also covers `hours and minutes` and `cell age from installation`.
- The `HOLDS_TYPES` refusal is gone: the grammar refuses those types first, so it could no longer be reached.

Faults (copies in my scratch folder):
- U6 (`"unit": "m or ft"`): failed `test_the_values_of_format_version_3`, and in Dart the decoder refused the file.
- U7 (key order): failed the same Python test, and in Dart the bytes differed (`"required"` against `"unitBySetting"`).
- A6 (`required` true for the age): failed the Python test, and the decoder refused the file.
- C6 (column limits dropped): failed 3 Python tests, and Dart (`Expected an object with length of <2>`).
- W1 (`numberRaises` true): failed 3 Python tests plus `InventedSample`, and Dart (`Undecided … Q13` against `Known true`).
- W2 (side undecided): failed 3 tests plus `InventedSample`.
- W3 (`WORDS[x]` on the new word, which raises `KeyError`): 6 failures and 44 errors.
- H3 (numbered limit refusal not extended): failed 2 subtests.

`tools/content/tests/test_generate.py`:
- new cases for the forms of version 3 and their key order;
- the side-alone form;
- the column limits;
- the generator still refuses a wrong column unit when only checks 1 to 28 run;
- the column limits are written when `cell-types.md` is absent.

Tests changed because the sheets now refuse first:
- a limit in another unit, and `Holds: choice` or `battery`, are now asserted as refusals of `sheet.py check` (`29.limit-unit`, `4.grammar`) at the line;
- the numbered limit refusal is asserted with an undecided unit, on `date`, `hours and minutes` and the cell age.

`tools/content/tests/test_real_sheet_numbers.py`:
- its own reader learns the side-alone form;
- a new test runs the same comparison on the workable invented sample;
- fault F-aa (the reader skips the form) failed 2 tests.

`test/data/format/draft_sheets_test.dart`:
- DATA-04 learns the setting units, the unit of the cell age and `c.limits`;
- its body became a function that also runs on the invented sample, which does not name DATA-04;
- the fixtures test asserts the decoded R25, V10 to V13, and C1 with its `Undecided` Q13.

Faults in the test itself:
- D1 (column limits dropped from the walk) failed with `Expected: not null`;
- D2 (setting units unknown) failed with `Expected: 'm or ft' Actual: <null>`;
- D3 (no special case for the cell age) failed with `Expected Known[null] Actual Known[months]`.

`docs/step-7/checklist-format.md`:
- "What the generator refuses": the generator refusals updated;
- "Sheet key, where it goes": the new words and the column `Limit`;
- items 10 and 11 marked closed;
- the limit-unit exception leaves "Refused by the decoder and by no check of the sheets";
- the first-round paragraph there now names the sheet check that refuses each case;
- a note in "The generator" on the invented sample.

Full fault log: `/tmp/claude-1000/s/825097398976/scratchpad/fg1-sheets/faults.log`.

## Step 6: the heads (done, `90da6c1`)
`- Format: 3` on line 4 of `docs/content/sidewinder.md`, `cell-types.md` and `app-texts.md`; `git diff` shows only that line. The real sheets pass every new check. No `Arnaud:` line was touched.

## For the content-drafter
### One example line per new form, from `tools/content/tests/fixtures/sample-unit.md`
- Unit by the setting: `- Value V10: number, m or ft, required` and `- Value V11: number, kg or lb, optional`.
- Duration: `- Value V12: hours and minutes, none, optional`.
- Age of the cells: `- Value V13: cell age from installation, months, filled by the application, per cell`, then `- Label V13: none` and `- Limit V13: none`.
- Header placeholder: `- Text: "Sample step of the forms of version 3, with the extra {V1}"`, where V1 is the value of header R2 of the same list.
- Side decided alone, as a column limit: `- Limit: warning when at ? (Q13) or above 23 mV` with `  - Origin: PROPOSED`, in Column C1 (`Part: WP1`).
- Printed limit on a column with a part: `- Printed limit: SAMPLE S1.2 "(sample bound 7)"`, then `- Limit: none` with `  - Origin: PROPOSED`.
- Removed block in an answered question: `### Q14` with `- About: R23`, R23 being listed in `- Removed:`.
- Words of Arnaud on a removed block (FORMAT.md text): `- History: 2026-12-06, row R12 removed and merged into this row (Q42), Arnaud: "…"`.

### Lines of `sidewinder.md` the format can now take
- **Q4 (R1, R2; N1, N2 removed).**
  - R1: `- Source: merged, KISS header "NAME:"` and a `- Why:` with `  - Origin: ANSWER Q4`.
  - R2: `- Source: merged, KISS header "DATE:"` with the same kind of `Why`.
  - Head: `- Removed: Q33, Q35, V13, N1, N2`. The answered Q4 keeps `About: N1, N2`.
- **Q6 (R9; V4 removed).**
  - R9: `- Text: "Check that bailout system is appropriate for the planned dive depth of {V1}"`, `- Value: none` with `  - Origin: ANSWER Q6` (check 23 asks it), and `- Limit: none`.
  - The `Value V4`, `Label V4` and `Limit V4` lines go, and V4 joins `Removed`.
- **Q9 (a).**
  - `- Value V1: number, m or ft, ? (Q41)` with its PRINTED origin and `  - Origin: ANSWER Q9`.
  - V17 may become `- Value V17: number, kg or lb, required`, but only after Arnaud's yes to W9 (D47 (2) to (4)).
- **Q11 (R10).**
  - `- Value V5: cell age from installation, months, filled by the application, per cell` with `  - Origin: PRINTED KISS S1.3 "months old."` and `  - Origin: ANSWER Q11`; then `- Label V5: none` and `- Limit V5: none`.
  - The `Text` loses the `{V5}` blank (field under the sentence, D47 (7)). The row stays `changed`, with its `Printed` line. The words of the text are the drafter's proposal.
- **Q19 (R22).** `- Value V15: hours and minutes, none, optional` with `  - Origin: ANSWER Q19` and `  - Origin: ANSWER Q10`.
- **Q25 (R39 removed).**
  - R11 gets `- Source: merged, KISS S2.5` and `- Printed: KISS S2.5 "I have turned my displays on."`, and `  - Origin: ANSWER Q25` in its `Why`.
  - R39 joins `Removed`. The answered Q25 and Q38 may keep R39 in `About`.
- **Q26 (b) (R43 removed; D46 (c): R42 is the whole KISS item).**
  - R42: `- Source: merged, KISS S2.8` and `- Printed: KISS S2.8 "I’ve calibrated the sensors in oxygen. I have verified the sensor readings in air."`, in place of its `part` line.
  - R43 joins `Removed`.
- **Q31 (C1, C3).**
  - C1, after the origins of `Part`: `- Limit: <level> when at ? (Qn) or above 13 mV` with `  - Origin: MANUAL M6` and `  - Origin: ANSWER Q31`.
  - C3: the same with `60 mV` and `  - Origin: MANUAL M7`.
  - The numbers come from M6 ("between 9 and 13") and M7 ("35‐ 60 mV"). The unit is that of WP1 and WP3 in `cell-types.md` (`cell millivolts in air, mV`, `cell millivolts in oxygen, mV`).
  - `<level>`: Q31 b says orange (`warning`), but Q45 re-asks it and is open, so `? (Q45)` is the form that presumes nothing.
  - `Qn` is the open edge question. The map's example number Q44 is already used on the real sheet (the ticks of R22 and R23), so it needs a new number. Every question named there must have C1 or C3 in its `About`.
- **Q42 (if "a").** His words on R12 move to a `History:` line of R20 in the form above, before R12 joins `Removed`.

## Decisions taken
1. I worked in the given worktree although `main` had moved by two docs-only commits (see "Before starting").
2. **`limit-unit` is one part of check 29**, which already holds the limits. It covers values, parts, printed-table columns and columns with a part (across files). Without `cell-types.md` it prints "not checked", so `seal` refuses the sheet.
3. **`column-limit` is one part of check 33**, with the reason in its message. An undecided `Definition` is reported there, not as `part-and-own`.
4. **`setting-unit` is a new part** for a type that is `? (Qn)`. A decided wrong type stays `28.unit`, so one failure is reported once.
5. **`filled by the application` on a type that is `? (Qn)` is refused.** The word belongs to the age type only, and the decoder would otherwise receive `"required": false` on an undecided type.
6. **The side-alone word is in limits only**, of values, rows, levels, parts and columns, not in rules.
7. **"Answered" for removed blocks means the same as for check 17 and `seal`:** his answer, and no `? (Qn)` of the question left.
8. **The generator keeps its own unit refusal as a second line (D29).** A test proves it still works when only checks 1 to 28 run.
9. **The generator's `HOLDS_TYPES` refusal was removed**, since the grammar now refuses those types first and the branch could not be reached. Its test now asserts the check 4 refusal.
10. **The DATA-04 body became a reusable function**, so that its new branches run today on the invented sample. The real sheet writes none of the new forms yet.
11. **Two FORMAT.md sentences are text only, with no check:**
    - the exception for the age field under the sentence (D47 (7));
    - the move of his words to a `History:` line (D47 (13)).
12. **The intermediate commits `3073375` and `d87c31b` do not pass on their own.** The real heads move only in `90da6c1`, as step 6 asks.

## What I did not do
- **No `lib/` change.** The generator and the decoder do not disagree on any new form: the Dart round trip of the invented sample passes.
- **`real_cases_test.dart` is unchanged.** The real sheet writes none of the forms yet.
- **No sheet check refuses a numbered limit on `hours and minutes` or on the cell age when its unit passes.** The generator refuses it, and `checklist-format.md` lists it on the agenda, as the map says.
- **No content of `sidewinder.md` beyond its `Format` line.** No `Arnaud:` or `History:` line was touched.
- **Nothing in `docs/step-7/rules.md`, the schema or `input_data`.**
- **Changes needed in shared files:** none. HANDOFF line 140 asks for the side-alone form, which is now built; updating it is the main session's.

## Questions for Arnaud
None. The diving questions this growth meets are already filed by D46 and D47, and nothing here is built on an answer to them:
- the edge of the KISS ranges;
- Q45, orange or red above 13 mV;
- R12, the level below the low end for a solid state sensor.
