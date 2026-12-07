# Format growth for D47, round 1 (the file format and the rules, in Dart): report

## Result
Steps 1, 2 and 3 of section 7 of the map are done, in three commits. `tools/check.sh` exits 0 on the last commit, with a clean tree.

## `tools/check.sh`
I ran it on commit `2b212c3` with a clean tree. The log is in `/tmp/claude-1000/s/825097398976/scratchpad/fg1-dart/check1.log`. Last lines:
```
durable saving: 52 saves, each one transaction, on sidewinder.L1 after 20 closed runs (written in 11348 ms); median 9.66 ms, slowest 16.83 ms, fastest 4.54 ms; closing the run with its hash 28.38 ms
00:56 +4: All tests passed!
PASS
exit 0
```
`tools/check.sh` already runs the Linux integration tests, so they ran here (4 passed).

`python3 -I tools/gate.py M2` gives `M2: 16 requirements, 0 not proven`. `python3 -I tools/gate.py MC` gives `MC: 77 requirements, 77 not proven`, which is how it stood before this task; it is out of my scope.

## Worktree and git
- Worktree: `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_1e27f877-d80-1`
- Branch: `worktree-wf_1e27f877-d80-1`
- Start commit: `0a5ba6d`
- Commits:
  - `df9c0b8` step 1, the kept folder
  - `d1cfb9d` step 2, the file format
  - `2b212c3` step 3, the rules
- `git status --short` is empty.

## Step 1: the kept folder (D47 (15)). Done in `df9c0b8`.
- **The files:** `test/data/format/kept/{sidewinder,cell-types,app-texts}.json`. They are byte copies of what `python3 -I -B tools/content/generate.py folder docs/content assets/checklists` wrote at `0a5ba6d`, before any change to the decoder.
- **The test:** `test/data/format/kept_files_test.dart` decodes each file as shipped, through the one entry point with the two other kept files. It checks the draft state and checks that encoding gives the same bytes back.
- **How they are held:** that test pins the SHA-256 of each file and the exact list of files in the folder. A changed, added or removed file fails it. Nothing was added to `tools/check.sh`.
- **Fault tried:** I added one space in the kept `app-texts.json` in a copy. Both tests failed: `Expected: '1ffa7f86…' Actual: '0a5d278a…'`, and the re-encoding comparison failed too.
- **Faults F14 and D31:** an encoder that writes `"limits": []` on an old column fails both the kept-files test and `draft_sheets_test`. `migration_test` still decodes the kept databases.

## Step 2: the file format, points 2 to 6 of the map. Done in `d1cfb9d`.
Files changed:
- the model, values, decoder, cross-file check, encoder and errors: `lib/data/format/{format_model,format_values,model_decoder,cross_file_check,format_encoder,format_error}.dart`
- the schema: `assets/format/universal-ccr-checklist-1.schema.json`
- the document: `docs/step-7/checklist-format.md`
- the tests: `test/data/format/{fixtures,format_decoder_test,malformed_files_test,json_schema_test}.dart`

The fixture `fullModelJson` gains:
- header `trial.R41` with value `V41`, a depth;
- step `trial.R42`, whose text names the header value `{trial.V41}`, with `V42` (hours and minutes) and `V43` (a weight);
- step `trial.R43` with `V44`, the age of the cells;
- two limits on column `trial.C1`.

**Point 2, a placeholder may name a header value of the same list.**
- Any row of the list may do it, sub-steps included. A header of another list stays refused with `placeholderNoValue`.
- Tests: an accepted case in the fixture, a sub-step case, and the malformed case "a placeholder of a value of a header of another list".
- Fault F1 (every value of the file accepted as a placeholder) failed 4 tests, among them the cases of another row and of another list's header. Fault F2 (header values dropped) failed 63 tests.

**Point 3, `unitBySetting`.**
- Tests: malformed cases on a battery, on hours and minutes, on an undecided type, beside a unit, beside an undecided unit, an unknown word, and a limit with a unit.
- Faults that failed tests: F3 (accepted beside a unit), F4 (accepted on any type), F17 (not written), F21 (key order).

**Point 4, `hoursAndMinutes`.**
- Refusals: a unit (`typeUnit`), per cell (`neverPerCell`), `maxDecimals` (`maxDecimalsNotNumber`), and a limit with a number (`numberLimitNotAllowed`).
- Faults that failed tests: F5 (per cell accepted) and F6 (`isNumeric` true).

**Point 5, `cellAgeFromInstallation`.**
- Refusals: not per cell (`cellAgeNotPerCell`), `required` true or undecided (`computedValueRequired`), a unit other than months or years (`typeUnit`), `maxDecimals`, and a limit with a number.
- Faults that failed tests: F7 (required true), F20 (required undecided), F8 (per cell false), F9 (in mV).

**Point 6, the limits of a column with a part.**
- `WorksheetColumn.limits` exists, with a default of none; it is part of equality and unmodifiable. The decoder reads `limits` on a column with a part, allowing `none` with `printed`, or undecided, but no hardware and no part limit.
- `checkModelReferences` adds two refusals: `columnLimitNotDiverAcross` and `columnLimitUnitAcross`.
- Malformed cases: a part filled by the application, an undecided part, an undecided definition, a part whose `filled` is undecided, another unit, hardware, a part limit, and a missing source.
- Faults that failed tests: F11 (unit not checked), F16 (application part accepted), F19 (undecided definition accepted), F15 (equality without limits), F18 (`limits` still refused), F14 (`"limits": []` written).

**`checklist-format.md`** now covers:
- the new keys in "Values", the column with its own table, and the placeholders paragraph;
- the list of what the schema accepts and the decoder refuses, and the refusals of the model classes;
- item 11 of "What a sheet can say and the format cannot yet";
- a new paragraph in "Refused by the decoder and by no check of the sheets", listing what round 2 must refuse in the sheets.

The new examples there use a plain ``` fence, because `specification_example_test` allows only one ```json block.

## Step 3: the rules (D47 (11)). Done in `2b212c3`.
- **The code.** `lib/rules/judge_run.dart` `_judgeTypedColumn` now judges a reading by three sets of limits: the column's own, keyed `<column>#limits[i]`, then the part's, then the cell-type levels. It records one warning, at the highest level. At equal levels the column's own limit is recorded, before the part's, as a value's own limits come before the levels (R3.11). The numeric-literal lint passes.
- **The documentation.** `docs/step-7/rules.md` has a new section R14, "The limits of a column of a worksheet with a definition", with rows R14.1 to R14.17.
  - The section-1 rows of FIELD-04, CELL-08 and CELL-31 now also cite R14.
  - The key table in 2.4.3 now includes a column with a part.
- **The tests.**
  - `test/rules/r14_column_limits_test.dart` is registered in `table_sync_test.dart`. It covers a galvanic cell (CT21) and a solid state sensor (CT22) above, on and below each number. It also covers an open edge under D37: on the number it is "not judged", strictly beyond it is a warning, on the other side nothing. A part limit and a column limit each name their own key, and a unit mismatch gives `unitsDiffer`.
  - The tests name CELL-31, CELL-08 and FIELD-04, each beside its sentence of REQUIREMENTS.md.
  - `test/rules/value_types_d47_test.dart` checks that the new types get no quantity, and that a number stored for a cell age is not judged a second time by the age levels.
  - `test/rules/support/whole_run.dart`: `resolveKey` can now find the limits of a column with a part.
- **Faults that failed tests:**
  - F12 (column limits not judged): 20 tests failed, R14 rows and `table_sync` among them.
  - F13 (column limit keyed like the part's): 10 failed.
  - F10 (cell age mapped to an age quantity in `quantityOfValue`): 2 failed.

The output of every fault is in `/tmp/claude-1000/s/825097398976/scratchpad/fg1-dart/faults.log`. Each fault was made in a copy in my scratch folder, which I then deleted.

## New keys, words and messages, for the generator of round 2
**Value key order:** `id, type, battery, unit, unitBySetting, required, perCell, label, options, maxDecimals, hardware, limits`. `unitBySetting` is written only when present, and always with `"unit": null` and `"type": "number"`.
```
{"id": "x.V1", "type": "number", "unit": null, "unitBySetting": "depth", "required": true}
{"id": "x.V17", "type": "number", "unit": null, "unitBySetting": "weight", "required": true, "label": null}
```

**New `type` words:**
```
{"id": "x.V15", "type": "hoursAndMinutes", "unit": null, "required": false, "label": null}
{"id": "x.V5", "type": "cellAgeFromInstallation", "unit": "months", "required": false, "perCell": true, "label": null}
```

**A column with a part.** Key order: `id, label, part, limits`. `limits` is written only when the column has one or more. Each limit is written in the order of the encoder's `_limit`: `level, side, numberRaises, number, unit, printed, hardware, sources`.
```
{"id": "x.C1", "label": null, "part": "cell-types.WP1", "limits": [{"level": "warning", "side": "high", "numberRaises": {"undecided": "x.Q44"}, "number": "13", "unit": "mV", "sources": [{"kind": "manual", "reference": "M6, PDF page 27"}, {"kind": "arnaud", "reference": "Q31"}]}]}
```

**A step that names a header value of its list:**
```
{"id": "x.R9", "kind": "step", "text": {"en": "… planned dive depth of {x.V1}"}, "tick": "mandatory", "values": [], "hardware": "always"}
```

**New `FormatMessage` ids and their texts:**
- `unitBySettingNotNumber`: "A unit that follows the Metric or Imperial setting is on a value of type "number" only."
- `unitBySettingWithUnit`: "A value whose unit follows the Metric or Imperial setting has no unit of its own: write "unit": null."
- `cellAgeNotPerCell`: "The age of the cells is always one value per cell: write "perCell": true."
- `computedValueRequired`: "The application fills a value of type "cellAgeFromInstallation" and the diver never types it: write "required": false."
- `columnLimitNotDiverAcross`: "A column has limits of its own only when the part it shows is filled by the diver; <column> shows a part that is not decided." The other ending is "…shows a part that the diver does not fill, or not known to be."
- `columnLimitUnitAcross`: "The limit is in <u>, but the part that the column shows holds <v>: write the limit in the unit of what it judges." When the part holds a number without unit: "The limit is in <u>, but the part that the column shows holds a number without unit: a limit judges a number in its own unit."

**Changed texts:**
- `placeholderNoValue` now reads "… names no value of this row or of a header of its list."
- `placeholderNoValueAbove` now reads "… names no value of this row, of the rows above it or of a header of its list."

**Schema:** `value.type` gains the two type words, and a new property `value.unitBySetting` takes the words `["depth","weight"]`. `json_schema_test` ties both lists to the Dart enums.

## Decisions taken
1. **Strict refusals now, because version 1 may only grow (D31).** Refusing later would break files already written; accepting more later would not. So the decoder refuses:
   - `unitBySetting` on an undecided type, or beside an undecided unit;
   - `cellAgeFromInstallation` whose `required` is undecided;
   - column limits on an undecided part, an undecided definition, or a part whose `filled` is undecided.

   No sheet can write any of these today. Round 2 must make the sheets refuse them, as listed in `checklist-format.md`. Otherwise D25 does not hold.
2. **A column unit is not compared when the part's unit is undecided.** This follows the existing rule for a part's own limits.
3. **At equal levels the column's own limit is recorded** before the part's limit, then the levels.
4. **`unitBySetting` is a plain optional word, never undecided.** It shares one slot of the sheet line with the unit.
5. **The model classes throw `ArgumentError`** for `unitBySetting` beside a unit that is not a known null, and for `limits` on a column of a printed table.
6. **The kept folder is held by pinned hashes in a test**, not by a line in `tools/check.sh`.

## What I did not do
- **Steps 4 to 6**, which belong to round 2: `sheet.py`, `FORMAT.md`, `generate.py`, the sheet heads, and the sections "The generator" and "Sheet key, where it goes" of `checklist-format.md`.
- **`real_cases_test.dart`.** I did not add C1 with its limit: that file adds nothing the real sheet does not write, and the sheet has no column limit yet.
- **The DATA-04 check of `draft_sheets_test.dart` (lines ~262-298 and 398-402).** It must learn three things once a sheet writes the new forms:
  - `m or ft` gives `unit` null with `unitBySetting`;
  - `cellAgeFromInstallation` is not numeric yet has a unit;
  - the column limits (`c.limits`).

  It passes today because no sheet writes these forms.
- **Changes needed in shared files:** none outside the files of this task.

## Questions for Arnaud
None. The diving questions this growth raises (the edge Q44, orange or red Q45, the low end for a solid state sensor R12) are already filed by D46 (i) and D47. Nothing here was built on an answer to them.
