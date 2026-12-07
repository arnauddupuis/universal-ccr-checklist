## Review of the format growth (D47) through the checklist file format and D31: commit 591f7d1

**Verdict: merge.** No defect in the file format and nothing for D31 must be corrected before the merge. Two points should be corrected later (below).

**What I reviewed:**
- Commit `591f7d1` (branch `worktree-wf_1e27f877-d80-1` with main `615206d` merged in), as `git diff 615206d...591f7d1`.
- Checkout `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-fg1-format`. `git rev-parse --show-toplevel` and `HEAD` are the checkout and `591f7d1b7c74afe88b0e02e762f778c996ab1404`.
- I did not call the advisor.

### tools/check.sh (first run of the whole check on this branch with the second wave of M4)
- `git status --short` was empty before and after the run.
- It exits 0. Last lines:
  ```
  durable saving: 52 saves, … closing the run with its hash 25.77 ms
  01:00 +4: All tests passed!
  PASS
  EXIT 0
  ```
- Every step ran, the Linux integration tests included.
- Gates:
  - `python3 -I tools/gate.py M2`: "M2: 16 requirements, 0 not proven".
  - `M3`: "49 requirements, 0 not proven".
  - `MC`: "77 requirements, 77 not proven", as it stood before this branch.

### 1. D31
- **I generated the kept files again myself.**
  - Method: `git archive 0a5ba6d REQUIREMENTS.md docs tools/content` into my scratch folder, with `input_data` linked to the checkout's (unchanged between 0a5ba6d and 591f7d1), then `generate.py folder docs/content out`.
  - `cmp` with `test/data/format/kept/*.json`: sidewinder, cell-types and app-texts are all byte-identical.
  - They are also identical to the `assets/checklists/` that `check.sh` generated on 591f7d1. The heads now say `Format: 3`, and the generated files do not carry that line.
- **A kept file cannot change unnoticed.** `kept_files_test.dart` pins the SHA-256 of each file and the exact list of the folder. F1 below (an encoder that writes `"limits": []`) makes "every kept file decodes as shipped and encodes to the same bytes" fail.
- **The kept databases.**
  - `migration_test` decodes the frozen copies of `closed_runs_v1` and `closed_runs_v2`, and every hash matches (it passed in `check.sh`).
  - My own probe: I extracted the frozen texts of runs 1 to 4 of both databases (model, cell types, texts, each with its own origin) and decoded them with the new decoder. All 8 runs give 0 errors and re-encode to the same bytes, all three files.
- **Files of the new kind given to the 0a5ba6d decoder.** I built 5 variants of the kept `sidewinder.json`, each with one new piece. The new decoder accepts all five (with the kept cell types and texts). The old decoder (a path dependency on `git archive 0a5ba6d lib assets`) refuses every one with a typed error:
  - placeholder of a header value: `placeholderNoValue badPlaceholder`
  - `unitBySetting`: `unknownKey`
  - `hoursAndMinutes`: `wordNotAllowed notAllowedWord`
  - `cellAgeFromInstallation`: `wordNotAllowed notAllowedWord`
  - column limits: `ownKeysWithDefinition notAllowedHere`

### 2. Each new piece
- **Malformed-file cases.** Each new refusal has one: `unitBySettingNotNumber` ×3, `unitBySettingWithUnit` ×2, `wordNotAllowed`, `limitUnitNone`, `neverPerCell`, `typeUnit` ×3, `maxDecimalsNotNumber` ×2, `numberLimitNotAllowed` ×2, `computedValueRequired` ×2, `cellAgeNotPerCell`, `placeholderNoValue`, `columnLimitNotDiverAcross` ×4, `columnLimitUnitAcross`, `limitHardwareNotAllowed`, `partLimitNotAllowed`, `missingSource`. The model classes have their `ArgumentError` tests.
- **The faults I made**, in a scratch copy, against `test/data/format`. Every one made a test fail:

| Fault | Result |
|---|---|
| F1: encoder writes `limits` on every column with a part | -8 (kept files, draft sheets, specification example, round trip) |
| F2: encoder writes `"unitBySetting": null` | -11 |
| F3: `unitBySetting` written before `unit` | -2 (key-order test, and the fixture bytes in `draft_sheets_test`) |
| F4: `RowValue` props without `unitBySetting` | -1 |
| F5: `WorksheetColumn` props without `limits` | -1 |
| F6: age `required: true` accepted | -3 |
| F7: age `required` undecided accepted | -1 |
| F8: age not per cell accepted | -2 |
| F9: hours and minutes with any unit | -1 |
| F10: age in mV | -1 |
| F11: hours and minutes per cell | -1 |
| F12: `hoursAndMinutes` counted as numeric | -3 |
| F13: age counted as numeric | -3 |
| F14: every value of the file allowed as a placeholder | -4 |
| F15: headers of another list allowed | -1 |
| F16: header values dropped | -65 |
| F17: column limits on a part the application fills | -2 |
| F18: undecided part or definition skipped | -2 |
| F19c: column unit not compared | -2 |
| F20: `unitBySetting` on any type | -4 |
| F21: `unitBySetting` on an undecided type | -1 |
| F22: `unitBySetting` beside a unit | -3 |
| F23: schema type enum shortened | -3 |
| F24: schema without `unitBySetting` | -4 |
| F25: `formatObjectKeys` without `unitBySetting` | -107 |
| F26: extra word in the schema's `unitBySetting` enum | -1 |

- **What the encoder writes on an old file.** Nothing new: `limits` only when there is one, `unitBySetting` only when set (F1 and F2 caught). The key order equals the generator's, shown by the bytes of the fixture sample in `draft_sheets_test` (F3).
- **The JSON Schema.** It accepts the fixtures, and the new test ties the type enum and the `unitBySetting` enum to the Dart enums.
- **Equality.** Equality and hash include `unitBySetting` and `limits` (F4, F5).

### 3. D25: every refusal the branch adds, and the sheet check that refuses the same thing
I ran `sheet.py check` from the checkout on scratch copies of `sample-unit.md`.

| Decoder refusal | Sheet check that refuses it |
|---|---|
| `unitBySettingNotNumber` on a decided type | 28 `unit` |
| `unitBySettingNotNumber` on an undecided type | 28 `setting-unit` (probed: `? (Q6), m or ft` fails it) |
| `unitBySettingWithUnit` | one slot of the line, by grammar |
| `computedValueRequired` | 28 `filled-by-application` (probed: `? (Q6)` and `optional` both fail) |
| `cellAgeNotPerCell` | 28 `age-per-cell` |
| `typeUnit` and `neverPerCell` on the new types | 28 |
| `columnLimitNotDiverAcross` | 33 `column-limit` (probed: undecided part with `Limit: ? (Q9)` or printed + `none` fails it) |
| `columnLimitUnitAcross` | 29 `limit-unit` |
| hardware on a column limit | 3 `sub-line` (probed) |
| part limit on a column | 4 `grammar` (probed) |
| placeholder of a header value of another list | 18 |

The only form that the sheets accept and the decoder refuses: a numbered limit on the age or on hours and minutes. Probed: `Limit V13: warning when above 7 months` passes `sheet.py check` unchanged. It is listed in checklist-format.md under "What the generator refuses", and the generator refuses it, so D25 and D29 hold. Every form that round 1 said "no sheet can write" is now refused by a sheet check.

### 4. Code outside `lib/data/format` that reads the format
- No `switch` on `ValueType` in `lib/` outside the format but `quantityOfValue` (`lib/rules/judge_run.dart:27`). Its default gives null to both new types, on purpose and tested (`value_types_d47_test.dart`).
- The `FormatUnit` switches in `durations`, `calendar`, `cell_age`, `limits`, `frozen_copies` and `level_editor` are about levels and timers, and never meet the new types. No code outside the format builds a `RowValue` or a `WorksheetColumn` again, so no copy drops the new fields.
- **What closing a run does today:**
  - A value of either new type that has a number goes through `_judgeTyped` with no numbered limit and no quantity, so nothing is raised and the value is stored as written.
  - A per-cell age value only marks its cell as "reached", so the cell-age rule R7 judges the cell once.
- **What M5 inherits:**
  - how a duration in hours and minutes is stored (`number_unscaled` as minutes, or text);
  - whether the age is stored at all;
  - how a depth or weight is stored: no unit column and no measurement system are recorded (D47 "For M5");
  - that R9 must write the header value V1 under its header row (stepKey R4), never under R9.

### 5. checklist-format.md against the code
Every added sentence matches the code: the column limits table, `columnLimitNotDiverAcross` and `columnLimitUnitAcross`, the key `<m>.C<n>#limits[i]`, the placeholder paragraph, the Values table, "the words of D47", the sheet-key rows, the D25 lists and items 10 and 11. Two small points:
- The new parenthesis in the "schema accepts / decoder refuses" list names a message id (`columnLimitNotDiverAcross`) where the rest of that list names kinds.
- "A unit that the part leaves undecided is not compared" also holds when the whole `holds` of the part is undecided. The sentence does not say so.

### Must be corrected before the merge
None.

### Should be corrected, can come later
1. **Rules between two answers ignore `unitBySetting` and the two new types.**
   - Where: `judgeAnswerRule` (`lib/rules/answer_rules.dart:39-41`) compares only the `FormatUnit` of the two values. `judge_run.dart:1137-1142` passes `firstValue.unit` and `secondValue.unit`.
   - So a rule between a depth and a weight, a depth and a number without unit, or a duration in hours and minutes and a depth (all `unit: null`) is judged as two numbers in the same unit. Two different `FormatUnit`s give `unitsDiffer` (not judged); these do not.
   - Probed: adding `Rule: warning when V10 above V11` (depth against weight) and `Rule: warning when V12 above V10` to R25 of `sample-unit.md` leaves `sheet.py check` output unchanged. The decoder does not check rule units (`model_decoder.dart:1556`).
   - The table "Accepted today, to decide" of checklist-format.md says the run "compares two numbers of different units", which no longer describes these cases.
   - Recommended:
     - `judgeAnswerRule` gives `unitsDiffer` (not judged) when `unitBySetting` differs, or when either value is `hoursAndMinutes` or `cellAgeFromInstallation`;
     - a row in "Accepted today, to decide";
     - a `sheet.py` check later, before any sheet writes a Rule on these values or with M5's storage of depths, whichever comes first.
2. **The kept databases' frozen copies are decoded but never encoded again in a test.**
   - Where: `test/data/migration_test.dart:358-376`.
   - My probe shows they re-encode to the same bytes today. Their model is the small invented one, with no worksheet column, so they do not guard the column encoding; only the kept folder does.
   - Recommended: add the re-encoding comparison to `expectEveryClosedRunDecodes`.

### Remarks
- The numbered limit on `cell age from installation` (months) and on `hours and minutes` stays a refusal of the generator only (agenda list). A check-28 part would close it.
- The malformed cases have no case for a column limit on a part filled `printed` (same code path as the application case), none for the "part holds a number without unit" wording of `columnLimitUnitAcross`, and none for `"unitBySetting": null`.
- The new FIELD-02 test (`format_decoder_test.dart:1111`) quotes REQUIREMENTS.md line 80 exactly. It proves that the age is one value per cell, a weak reading of "a type that requires a cell ID".
- `weight` in `unitBySetting` goes beyond REQUIREMENTS.md line 37 ("the Imperial setting only changes depths to feet"), as D46 (h) and D47 (2-4) record. checklist-format.md says it follows only after his yes, and no sheet uses it. Gap G31 of requirements-trace §4 is touched by this; the main session has already asked it as W9.

### Not reviewed
- The rules R14 and the grammar and generator beyond what D25 needed: the other reviewers' lenses.
- Gate parts that need a device: none in this lens.

**Scratch:** `/tmp/claude-1000/s/825097398976/scratchpad/rv-fg1-format`. It keeps `check.log`, `scripts/` and `variants/`; the copy of the project and every `.dart_tool` there are deleted. `git status --short` of the checkout is still empty at the end.

### Questions for Arnaud
None.

Verdict: merge
