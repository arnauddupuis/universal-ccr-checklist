# Map: the sheet format and the checklist file format grow for the Sidewinder answers

Read-only planning map, 2026-12-06. Repository: `/home/arnaud/Code/universal-ccr-checklist`, `main` at `e06261f`, with `docs/content/sidewinder.md` and `docs/step-7/views/sidewinder.view.md` modified and not committed (the drafter's round). `python3 -I -B tools/content/sheet.py check docs/content/sidewinder.md` exits 0 on the working tree.

Rules this map applies: D25 (the decoder refuses only what a check of the sheets refuses), D29 (one grammar, held in `tools/content/sheet.py`; the generator never writes a file the decoder refuses), D31 (version 1 of the file format may only grow; a kept decoder reads every older file the same way), and D20 (format and presentation belong to the main session; only diving content goes to Arnaud).

## 0. What every point shares

- **FORMAT.md has a version, and it is checked.** `docs/content/FORMAT.md` line 3 reads "Format version 2". Every head writes `- Format: 2`: line 4 of the three real sheets, of the four fixtures in `tools/content/tests/fixtures/` (sample-unit, sample-sealable, cell-types, app-texts), and of the inline sheet at `tools/content/tests/test_sheet.py:912`. Check 5 (`sheet.py:1126`) refuses any other value, with the message "Format not 2" in PARTS (`sheet.py:244`); its test is `test_sheet.py:226`. FORMAT.md line 520 says: "The units are a closed list. ... the list grows only with a new version of this format."
  - **What a version change costs today:** the head line of 3 real sheets and 5 test sheets, check 5 with its message and test, and the FORMAT.md lines 3, 215, 871 (check 5) and 1006 (head table).
  - No sheet is sealed (`docs/content/VALIDATIONS.md` does not exist), and the head has no `Arnaud:` line. So no fingerprint and no `ok` is lost. Once one sheet is sealed, the same change means unseal, Arnaud's validation and a new seal. **Now is the cheapest moment.**
  - The generated files do not carry `Format` (checklist-format.md, "Head": "not carried").
- **The file format has a closed list of keys** (`formatObjectKeys`, `lib/data/format/format_values.dart:352-534`), and the JSON Schema (`assets/format/universal-ccr-checklist-1.schema.json`) mirrors it (`test/data/format/json_schema_test.dart`).
  - An application that does not know a new key, word or relation refuses the file with a typed error. It never reads it another way.
  - Where an older build could meet a newer file: never for the shipped files, which are bundled with each build. Possibly an import of M8, and a database downgraded by hand. In both cases refusing is the safe outcome. `formatVersion` stays 1 (D31) for every point below.
- **What protects D31 today:** the kept databases `test/data/db/kept/closed_runs_v1.sqlite` and `closed_runs_v2.sqlite`, whose frozen copies are decoded (`test/data/migration_test.dart:367`), and the re-encoding to the same bytes in `test/data/format/draft_sheets_test.dart`.
  - The "kept folder of generated files, never written again" that D31 asks for **does not exist** (`test/data/format/` has none). See open point 15.

## 1. Removing a block that an answered question names (N1, N2 for Q4; R39 for Q25 and Q38; R43 for Q26 b; R12 if Q42 is "a")

**What exists**
- Check 36 `about-exists` (`sheet.py:1918-1921`) accepts an `About` identifier only when it is in `self.ids`, in `self.values`, in `self.sources`, or is `Model`. An identifier listed in the head's `Removed` is in none of them.
- The `Removed` list is read only by check 7 (`sheet.py:1150-1189`).
- FORMAT.md line 678: "`About` lists the blocks the question is about, by identifier". FORMAT.md lines 40 and 181: his words move to a `History:` line before a block changes, and "`History:` lines are never removed". Nothing says what happens to them when the block itself goes.
- Questions are not carried in the file (checklist-format.md, "Source item that is not a row, Question, Validation"). The generator puts the `Kept: ? (Q4)` of N1 and N2 in `model.questions` (`generate.py:563-564`); that goes away with the blocks.
- The view (`sheet.py:2296-2330`) prints `About` as raw text, so it does not break.

**The smallest growth**
- Check 36 `about-exists` also accepts an identifier listed in `Removed`, **only for an answered question** (`self.question_answered(b)`, with no `? (Qn)` of it left). A new part, `36.about-removed`, refuses a removed identifier in the `About` of a question that is still open: Arnaud would be asked about a block he can no longer see.
- FORMAT.md, "Questions" and "Who may change a sheet": the rule above, plus one sentence for a removed block that holds his words. Before R12 goes, his filled `Arnaud:` line moves to a `History:` line of the row it is merged into, R20, in the form that check 37 already accepts. For example: `- History: 2026-12-06, row R12 removed and merged into this row (Q42), Arnaud: "That field is never going to be filled, ..."`.
  - Check 37 `history-form` (`sheet.py:1935`) accepts this today.
  - No `ANSWER R12 <date>` origin exists in any sheet (grep), so check 17 `history` cannot break.
- No new key and nothing new in the file: the file simply loses rows (`sidewinder.R39`, `sidewinder.R43`). The list's `Version` stays 1 while the sheet is a draft.

**What the sheet then writes** (by the content-drafter, after the merge; examples from the real rows)
- R1 (Q4): add `- Source: merged, KISS header "NAME:"` and `- Why: the KISS field "NAME:" is the same field as the Protec "Diver:"` with `  - Origin: ANSWER Q4`. R2 likewise with `KISS header "DATE:"`. The head becomes `- Removed: Q33, Q35, V13, N1, N2`. FORMAT.md line 420 already allows this. A header address needs no `Printed` line (`sheet.py:1344` asks it for whole items only).
- R39 (Q25 a): R11 gets `- Source: merged, KISS S2.5` and `- Printed: KISS S2.5 "I have turned my displays on."`, with ANSWER Q25 in its `Why`. Check 19 then still finds S2.5 cited once. Check 34 ignores `merged` lines.
- R43 (Q26 b): the format can write both readings: `merged, KISS S2.8` on R42 (part or whole), or an N block with `Kept: no` and Origin ANSWER Q26. Which one is a content choice (open point 20).

**Tests and mutations**
- `test_sheet.py` TestParts gets a case for `36.about-removed`.
- A TestDecisions case: an answered question whose `About` names a removed row passes; the same question with an empty `Arnaud:` line fails.
- `tools/content/mutation.py` needs no change: it finds the new `self.fail` site by itself and must report it caught.

**Not done here:** nothing for M5.

**Rejected**
- Rewriting the `About` of answered questions: FORMAT.md lines 40 and 678 say their text is a record that is never rewritten.
- Accepting a removed identifier in every question: it lets an open question about a block that no longer exists pass.

**Versions:** FORMAT.md, a growth of its check (it goes into version 3 with the others). The file format stays version 1 with no change.

## 2. One value shared by a header row and a step (Q6: R4 and R9)

**What exists**
- Check 18 `value` (`sheet.py:1498-1519`): a placeholder names a value of the row, or of an ancestor through `Parent` for a sub-step (FORMAT.md lines 464-467).
- Header rows sit under the list, before the first section, and have no `Parent` (check 24 `header-place`). A header row has a value only with `Field: other` (check 28 `header-value`).
- The decoder's `_placeholders` (`lib/data/format/model_decoder.dart:1482-1580`) builds `valuesHere` from `_family(row)` and fails with `placeholderNoValue` or `placeholderNoValueAbove`.
- `judgeRun` already walks `input.list.headers` first (`lib/rules/judge_run.dart:103-106`). A header value is a `RunValue` whose `stepKey` is the header row.

**The smallest growth**
- Check 18 `value` also accepts a value of a header row of the **same list** (`row_list(r)`).
- The decoder's `_placeholders` adds the values of `list.headers` to `valuesHere`. That needs the list passed in, or a map from row to list built in the second pass.
- **Sheet** (R9): `- Text: "Check that bailout system is appropriate for the planned dive depth of {V1}"`, then `- Value: none` with `  - Origin: ANSWER Q6` (check 23 needs this origin, because KISS S1.2 has values to write) and `- Limit: none`. V4 goes to `Removed`.
- **File:** `{"id": "sidewinder.R9", "kind": "step", "text": {"en": "... planned dive depth of {sidewinder.V1}"}, "tick": "mandatory", "values": [], "hardware": "always"}`.
- **D31:** no older file can hold such a placeholder, because the old decoder refuses it. An older build refuses the new file with `placeholderNoValue`.
- **Generator:** nothing to change (`placeholders()`, `generate.py:335-360`, maps `{V1}` to `{sidewinder.V1}` already).

**Tests**
- `test_sheet.py`: the part `18.value` still fails for a value of a header of another list, and for a value of a non-header row before.
- `test/data/format/malformed_files_test.dart:607-612`: check that `trial.V5` in that case is not a header value.
- A new accepted case in `format_decoder_test.dart`, and the row in `fixtures.dart` ("every feature").
- An invented sheet in `tools/content/tests/fixtures/` that `draft_sheets_test.dart` generates and decodes.

**Not done here (M5):** whether R9 shows the depth read-only or lets it be typed there; the required flag of V1 (Q41, open). M5 reads `RowValue` V1 at header R4 and the placeholder in R9.

**Rejected**
- A key like `Same value: V1`: two ways to say one thing.
- Keeping two values with a rule between them: that is not "one value".
- Putting the value on R9 and showing it in the header: a header's `Text` is its label and has no placeholder.

**Versions:** FORMAT.md, growth of check 18 (version 3). The file format stays version 1 (the decoder accepts more).

## 3. A unit that follows the Metric or Imperial setting: depth (m or ft), weight (kg or lb) (Q9 a)

**What exists**
- The sheet unit list: `UNIT` at `sheet.py:46`, FORMAT.md lines 520-533 and 958. `TYPE_UNITS['number']` is built from it (`sheet.py:207`). The `LIMIT`, `HOLDS` and `GRULE_VALUE` patterns all reuse `UNIT` (lines 69-77).
- The Dart `FormatUnit` (`lib/data/format/format_model.dart:228-259`). Its readers outside the format: `lib/rules/durations.dart:284-288` (a switch with a default), `lib/rules/calendar.dart:24-28`, `lib/rules/limits.dart:458-590`, `lib/rules/judge_run.dart:466-615`, `lib/data/seeding/frozen_copies.dart:246`.
- `test/data/vocabulary_test.dart:84` pins `FormatUnit.values` to the row "The unit of a number" of `docs/step-7/database.md:82`. Branch E edits that file.
- The setting is stored as `diver_settings.measurement_system IN ('metric','imperial')` (`lib/data/db/schema.drift:178-184`). Neither `answer_values` (`schema.drift:326-346`) nor `runs` stores a unit or the measurement system.
- checklist-format.md, "What a sheet can say and the format cannot yet", item 11, names this gap.

**The smallest growth (recommended)**
- **Sheet:** the unit slot of `VALUE` only gains two words, `m or ft` and `kg or lb`. The words follow Q9 b, "Only the unit used", and the setting chooses which one is shown.
  - Define `SETTING_UNIT = r'(?:m or ft|kg or lb)'` and use it in `VALUE` only: `named("unit", q(UNIT + "|" + SETTING_UNIT + "|none"))`.
  - `LIMIT`, `HOLDS`, `GRULE_VALUE` and `rule_re` keep `UNIT`. A limit, a part, a general rule or a tolerance in these words is then refused by check 4 grammar, with no new check.
  - `TYPE_UNITS['number']` gains them (only `number`). Check 28 `unit` then refuses them on any other type.
- **File:** a new optional key of a value, `unitBySetting`, with words `depth` or `weight`. It is allowed only on type `number` with `"unit": null`.
  - Example (R4): `{"id": "sidewinder.V1", "type": "number", "unit": null, "unitBySetting": "depth", "required": {"undecided": "sidewinder.Q41"}}`.
  - `checklist-format.md` says once: depth is m in Metric and ft in Imperial (REQUIREMENTS.md line 37, "the Imperial setting only changes depths to feet"); weight is kg or lb (his Q9 a, see below).
  - Two new `FormatMessage` ids: `unitBySettingNotNumber`, and `unitBySettingWithUnit`.
  - A limit with a number on such a value is already refused by `limitUnitNone` (`model_decoder.dart:1033-1044`), because the value's unit is null. The sheet refuses it too, by grammar.
  - `formatObjectKeys['value']`, the schema `value` (a property `unitBySetting` with enum `["depth", "weight"]`), the encoder and `RowValue` (a field and its props) gain the key.
- **Generator:** `value()` (`generate.py:672-708`) maps `m or ft` to `unit: None, unitBySetting: "depth"` and `kg or lb` to `"weight"`. The key order must equal the Dart encoder's (the bytes of `draft_sheets_test`).
- **D31:** old files have no such key. An older build refuses a new file (unknown key `unitBySetting`).
- **The weight half (`kg or lb`).** His Q9 a adds to REQUIREMENTS.md line 37, and the main session asks him before line 37 follows.
  - Plan: grow both words in this task.
  - FORMAT.md's unit table, whose second column is "A sentence of REQUIREMENTS.md that uses it", gets for `kg or lb` a row that cites `ANSWER Q9` of `sidewinder.md` and says that line 37 is to follow.
  - The content-drafter writes `kg or lb` on V17 only once the main session has his confirmation. Until then V17 keeps `? (Q9)`.
  - An unused word in the decoder costs nothing. Once a tester build has frozen it, it can never be removed (D31).

**Tests and mutations**
- `test_sheet.py`: check 28 `unit` refuses `text, m or ft, ...`; check 4 grammar refuses `Limit V1: warning when above 30 m or ft`.
- `test_generate.py`: the two mappings.
- `malformed_files_test.dart`: one case per new message. `json_schema_test.dart`: the fixtures stay valid.
- `draft_sheets_test.dart:262-275`: `expectWord<FormatUnit>(v.unit, unit, ...)` reads the sheet word. It must learn that `m or ft` and `kg or lb` give `unit` null and `unitBySetting`, otherwise it fails.

**Not done here (M5 and M4 screens):** showing m or ft from `diver_settings.measurement_system`; the tests that name PLAT-11, PLAT-30, PLAT-31 and CHK-01e (D44 (ae)). **M5 must decide how a typed depth is stored:** `answer_values` has no unit column and `runs` has no measurement system, so a depth typed in feet and one typed in metres are the same number in the record. That needs schema version 3, or a stored canonical unit. M5 reads `RowValue.unitBySetting`.

**Rejected**
- Adding `m or ft` to `FormatUnit`. The word would enter limits, holds, levels, general rules and tolerances, and need refusing in five places of the decoder. It would also change `docs/step-7/database.md:82` and the vocabulary test (both shared with branch E), and the type of every `valueUnit` in `lib/rules`.
- Four fixed units `m`, `ft`, `kg`, `lb`: the sheet would then fix one of them, against "by the Metric/Imperial setting".

**Versions:** FORMAT.md needs version 3 by its own words (line 520). The file format stays version 1.

## 4. A typed value that is a duration in hours and minutes (Q19 a, V15 on R22)

**What exists**
- `TYPE` (`sheet.py:50`; FORMAT.md lines 506-516 and 965).
- `ValueType` (`format_model.dart:192-224`), with `isNumeric`.
- `_checkTypeUnit` (`model_decoder.dart:1070-1088`) is an exhaustive switch, so the compiler forces a new arm. `_checkPerCell` (`model_decoder.dart:1090-...`) has a `never` list.
- `maxDecimals` and numbered limits are refused when `!t.isNumeric` (`model_decoder.dart:1006-1031`).
- The generator refuses "a limit with a number on a value of type choice, text or date" (`generate.py:703-705`), a case listed in checklist-format.md, "What the generator refuses".
- `quantityOfValue` (`judge_run.dart:27-31`) has a default arm.

**The smallest growth**
- **Sheet:** a new type `hours and minutes`, unit `none`, never `per cell`. `TYPE_UNITS` maps it to `['none']`; check 28 `never-per-cell` adds it.
  - Example (R22): `- Value V15: hours and minutes, none, optional`, with `  - Origin: ANSWER Q19` and `  - Origin: ANSWER Q10`.
  - `HOLDS` must not take it (see the HOLDS line under "What the sheet then writes" in point 5).
- **File:** `ValueType.hoursAndMinutes` with the wire `hoursAndMinutes`, `isNumeric` false. So the decoder already refuses `maxDecimals` and numbered limits. Add the `_checkTypeUnit` arm (`u == null`), the `never` per-cell list and the schema enum.
  - Example: `{"id": "sidewinder.V15", "type": "hoursAndMinutes", "unit": null, "required": false, "label": null}`.
- **Generator:** `TYPES` gains the word. Extend the refusal at `generate.py:703` to the new type, and the D25 list in checklist-format.md with it.
- **D31:** an older build refuses the new word (`r.word(..., ValueType.values)`).

**Tests:** `test_sheet.py` (28 `unit`, 28 `never-per-cell`), `test_generate.py`, `malformed_files_test.dart` (per cell, a unit, maxDecimals, a numbered limit), `format_decoder_test.dart`, `fixtures.dart`, `json_schema_test.dart`.

**Not done here (M5):** the entry field (hours and minutes), what is stored (`answer_values.number_unscaled` as minutes, or `text_value`), and how it is shown in the history. M5 reads `ValueType.hoursAndMinutes`.

**Rejected**
- `number, min`: he said "hours and minutes".
- Two values, h and min: KISS S1.15 prints one blank, and check 13 counts placeholders against blanks.
- `text`: Q19 offered free text and he chose otherwise.
- Calling it `duration`: it collides with the `Duration` key of timers.

**Versions:** FORMAT.md version 3 (the TYPE list grows). The file format stays version 1.

## 5. A value the application shows on a row, not typed: the age of each cell from its installation date (Q11 c, R10, V5)

**What exists, close to it**
- The parts of a worksheet definition that are `Filled: by the application`, with `Formula` and `Shown` (FORMAT.md lines 745-753; `generate.py:449-526`). A formula is only "divided by", so it cannot count months between two dates.
- The application texts with placeholders filled by the application (FORMAT.md line 796, `Placeholder {name}`).
- The age itself is already computed by the rules from the dates of a cell: `ageLimitDates` and `judgeCellAge` in `lib/rules/cell_age.dart` (branch E edits that file), and `CalendarCount` in `lib/rules/calendar.dart`.
- The dates of a cell are **not frozen** in a run (D28). A corrected installation date therefore changes what a past record would compute.

**The smallest growth**
- **Sheet:** a new type `cell age from installation`, with units `months` or `years` (the units of `QUANTITY_UNITS['age from installation']`), always `per cell`. A third word `filled by the application` replaces `required | optional`, and only this type takes it.
  - Two new parts of check 28: `age-per-cell` (always per cell) and `filled-by-application` (that word on another type, or this type with `required` or `optional`).
  - Example (R10): `- Value V5: cell age from installation, months, filled by the application, per cell`, with `  - Origin: PRINTED KISS S1.3 "months old."` and `  - Origin: ANSWER Q11`, then `- Label V5: none` and `- Limit V5: none`.
  - `HOLDS` (`sheet.py:72`) reuses `TYPE`. Give it its own narrower list, so that `Holds: cell age from installation, ...` is refused by grammar (open point 18).
- **File:** `ValueType.cellAgeFromInstallation`, `isNumeric` false (so no `maxDecimals` and no numbered limit, by the existing code). The unit must be months or years (a `_checkTypeUnit` arm). `perCell` must be true (a new message `cellAgeNotPerCell`, or the `must` list widened with a neutral message). `required` must be `false` (a new message `computedValueRequired`).
  - Example: `{"id": "sidewinder.V5", "type": "cellAgeFromInstallation", "unit": "months", "required": false, "perCell": true, "label": null}`.
  - `quantityOfValue` stays `null` for it. Mapping it to `Quantity.ageFromInstallation` would judge the age a second time, beside rule R7.
- **Generator:** `TYPES` gains the word. `required` is written false for `filled by the application`.
- **D31:** an older build refuses the new word.

**Tests**
- `test_sheet.py`: the two new parts and 28 `unit`.
- `test_generate.py`, `malformed_files_test.dart` (one case per new message), `format_decoder_test.dart`, `fixtures.dart`.
- `draft_sheets_test.dart:296-298` asserts `if (!t.isNumeric) expect(v.unit, Known(null))`. It fails for this type (non-numeric, in months). Adapt the test to "a type that holds no number has no unit", with a getter, or an explicit case.

**Not done here (M5):** computing and showing each cell's age at the date of the run (whole months? the D35 last-day rule?); whether the shown age is stored as an answer value, which the D28 point makes worth deciding; where R10 shows it (open point 7). M5 reads `ValueType.cellAgeFromInstallation` and `perCell`.

**Rejected**
- A worksheet part: it needs a formula on dates, against REQUIREMENTS.md "A general formula editor is not wanted for now".
- An application text with a placeholder: the KISS words would leave the unit sheet.
- A new row key `Computed V5`: two names for "a value of a row".
- `optional` as the third word: Arnaud would read "optional" for something nobody types.

**Versions:** FORMAT.md version 3. The file format stays version 1.

## 6. Limits from the manufacturer's manual on the columns of a defined worksheet (Q31; columns C1 and C3 of W1, parts WP1 and WP3 of WD1)

**What exists**
- A Column of a worksheet with a definition takes only `Label` and `Part` (FORMAT.md line 1069). Check 33 `part-and-own` (`sheet.py:1827-1831`) fails a column that has `Part` and any of `Filled`, `Content`, `Holds`, `Formula`, `Shown`, `Printed limit`, `Limit`.
- Check 33 `fills-printed-limit` (`sheet.py:1818-1820`) refuses a `Printed limit` on a row with `Value: none` and a `Fills` line. So a printed limit on a line of a *defined* worksheet has nowhere to go today.
- `Printed limit` cannot cite a manual: FORMAT.md line 1108, and the `ADDRESS` pattern of `sheet.py:91` (an `M<n>` address takes no text).
- The decoder forbids `limits` on a column with a part (`model_decoder.dart:387-401`, `ownKeysWithDefinition`). The schema's `column` already has `limits` (for printed tables).
- `WorksheetColumn` (`format_model.dart:1443-1472`) has `part` or `own`.
- The cross-file check of the parts is in `lib/data/format/cross_file_check.dart:61-69`.
- **The rules:** `_judgeTypedColumn` (`judge_run.dart:777-791`) judges a typed column with `body.limits` (the limits of the part) and the cell-type levels of its quantity, and nothing of the column.
- The level of a typed column's limit, the most conservative of two, and one warning per thing judged: rules.md 2.x, rule 2 and decision D36.

**The smallest growth**
- **Sheet:** a Column of a worksheet with a definition may carry `Printed limit` and `Limit` lines, which judge the part it shows. Check 33 `part-and-own` leaves `Printed limit` and `Limit` out of the `own` list when the worksheet has a definition.
  - The origin is required already: `origin_needed` (`sheet.py:1465-1469`) asks one for a column `Limit` that is not `none`, and `MANUAL M6` satisfies it.
  - Example (C1): `- Limit: warning when at ? (Q44) or above 13 mV`, with `  - Origin: MANUAL M6` and `  - Origin: ANSWER Q31`. C3 likewise, with `60 mV` and `MANUAL M7`. The numbers come from claims M6 ("between 9 and 13") and M7 ("35‐ 60 mV") and from Q31 b "Orange". 60 against 65: REQUIREMENTS.md line 103, "the lower of the high ends".
  - Whether to write the low ends as well depends on question 3 below.
- **The words that show the range** to the diver ("the text that shows them") need **no growth**. A `note` row with `Parent: R11` (and one with `Parent: R42`), `Source: new`, and a `Why` with `MANUAL M6` and `ANSWER Q31`, as FORMAT.md line 435 says for "a row whose words are new and whose content comes from a sentence of a manual". Or `Source: as printed, M6` with the whole sentence. The words are the drafter's proposal for Arnaud.
- **A needed sub-growth: deciding the side alone.** His answer decides the side ("above 13 mV ... Orange") and not the edge: neither M6, M7 nor his words say whether exactly 13 or 60 raises it (correction-report.md line 90). Today the sheet word is one token, `q(WORD)`. Writing `? (Q44)` for it leaves the side open as well, and D37 (d) then gives "not judged" for 20 mV.
  - Grow `LIMIT`'s word in `sheet.py:69` with the forms `at ? (Qn) or above` and `at ? (Qn) or below`.
  - File: `{"level": "warning", "side": "high", "numberRaises": {"undecided": "sidewinder.Q44"}, "number": "13", "unit": "mV", "sources": [{"kind": "manual", "reference": "M6, PDF page 27"}, {"kind": "arnaud", "reference": "Q31"}]}`.
  - The decoder already reads `side` and `numberRaises` apart (checklist-format.md, "Limits", "each or undecided"), and the rules already handle it (D37 (c)/(d)): **no Dart change**.
  - The generator's `limit()` (`generate.py:383-389`) calls `WORDS[x]` and would raise `KeyError` on the new form: it must map side from below or above and `numberRaises` to the marker.
  - The reader of `test_real_sheet_numbers.py` (`WORD` at line 50) must learn it. HANDOFF line 140 already asks for it ("A sheet must be able to decide the SIDE of a limit alone").
- **File:** a column with a part may carry `limits` (`ownKeysWithDefinition` stops listing `limits`). `WorksheetColumn` gets `List<Limit> limits` (default empty, in its props); the encoder omits an empty list.
  - Cross-file in `checkModelReferences`: the unit of each limit is the unit of the part's `holds` (a new `FormatMessage`, `columnLimitUnitAcross`). If open point 8 is taken, a limit is allowed only on a column whose part is filled by the diver (a new message).
  - `readPartBody`'s `LimitPlace(none: true, printed: true)` serves the column's limits.
- **Generator:** `worksheet()` (`generate.py:578-601`) reads the `Printed limit` and `Limit` lines of a column with `Part`, as `body()` does (`generate.py:515-525`). `unit_of` is the holds unit of the part, read from `self.s.sibling('cell-types.md')`, and is left unchecked when there is no sibling (the decoder catches it across files).
- **The rules, which this task must include (open point 11):** `_judgeTypedColumn` adds the column's limits, keyed `'<column id>#limits[i]'` (for example `sidewinder.C1#limits[0]`), beside the part's.
  - Without this, a file that carries "warning above 13 mV" gives no warning at 20 mV. That is the silent failure REQUIREMENTS.md "Out of range or failed item: warn and record" forbids.
  - It adds rows to the table of the worksheet rule in `docs/step-7/rules.md` and a table-driven test in `test/rules/` (`table_sync_test.dart` ties them). No numeric literal goes into `lib/rules` (`tools/lint/no_numeric_literals.py`).
- **D31:** old files have no column limits, so they decode, judge and encode as before. An older build refuses a new file (`ownKeysWithDefinition`). Closed runs keep their recorded warnings and are never judged again.

**Tests**
- `test_sheet.py`: the part `part-and-own` (still failing with `Filled` on a defined column), `21.decision-line` on a defined column, and the new word form in check 4.
- `test_generate.py`: the column limits, the side-alone form, and a refusal on a unit mismatch.
- `test_real_sheet_numbers.py`: the reader for column limits of a defined worksheet and the new word.
- `draft_sheets_test.dart:398-402` adds only `c.own!.limits`, so its "no decoded limit missed" check fails until it adds `c.limits`. Good: that guards it.
- `malformed_files_test.dart`: the new cross-file messages. `format_decoder_test.dart` and `fixtures.dart`.
- `real_cases_test.dart`: add C1 with its limit.
- `test/rules/`: a galvanic cell at a reading above 13 gives one warning; one below 9 gives one critical (LV5 only); a solid state cell above 13 gives the column warning (CELL-31). With the edge open, a reading exactly at 13 gives the D37 result.

**Not done here (M5, M6):** showing the range beside the columns, and the worksheet screen. M6 reads `WorksheetColumn.limits`, M5 the note rows.

**Rejected**
- Putting the limit in the part WP1: WD1 belongs to every model, and this range is KISS's.
- On the step row R11: FORMAT.md line 318 and check 33 `fills-printed-limit`.
- A new `Printed limit: M6 "between 9 and 13"` address: `printed` means "the words the form prints", and the manual is not the form.
- A cell-type level: a level belongs to a cell type, not to a model (check-sources-and-values.md line 192).

**Versions:** FORMAT.md version 3 (the Column table and the word grammar grow). The file format stays version 1 (the decoder accepts more).

## 7. Order of the work and the files of each step

**One implementer** is recommended, test first, in one worktree. Two implementers can only take the cut "Dart round, then Python round", one after the other in the same worktree. The two halves share `docs/step-7/checklist-format.md` and `test/data/format/draft_sheets_test.dart` (which runs the Python generator on the fixtures and decodes in Dart), so no parallel cut is clean.

0. **The main session, before the launch.** Commit the drafter round of `docs/content/sidewinder.md`, with its view and `docs/step-7/reviews/sidewinder-answers-1/`. Step 5 changes line 4 of that file, and `git merge` refuses while the main checkout holds local changes to it.
1. **The kept folder (D31 proof):** `test/data/format/kept/{sidewinder,cell-types,app-texts}.json`, generated once from the committed sheets at the start, and `test/data/format/kept_files_test.dart`. They decode as shipped with the decoder of each later step, and encode to the same bytes.
2. **The file format (Dart), points 2 to 6:** `lib/data/format/format_model.dart` (the two `ValueType` words, `RowValue.unitBySetting`, `WorksheetColumn.limits`), `format_values.dart` (`formatObjectKeys`), `model_decoder.dart` (`_value`, `_checkTypeUnit`, `_checkPerCell`, `_column`, `_placeholders`), `cross_file_check.dart`, `format_encoder.dart`, `format_error.dart`, and `assets/format/universal-ccr-checklist-1.schema.json`. Tests: `test/data/format/{format_decoder_test,malformed_files_test,json_schema_test,fixtures,real_cases_test}.dart`. Document: `docs/step-7/checklist-format.md` (the "A model file, key by key" tables and items 10 and 11 of "What a sheet can say and the format cannot yet").
3. **The rules, point 6:** `lib/rules/judge_run.dart` (`_judgeTypedColumn`), `docs/step-7/rules.md` (new rows), `test/rules/` (a table test).
4. **The grammar of the sheets:** `tools/content/sheet.py` (`SETTING_UNIT`, `TYPE`, `VALUE` with its third word, `HOLDS` narrowed, the `LIMIT` word, checks 5, 18, 28, 33, 36, PARTS), `docs/content/FORMAT.md` (version 3: lines 3, 215, 420, 464-470, 506-533, 559-571, 678, 871, 958-967, 1006, 1069, 1102-1110, checks 5, 18, 28, 33, 36), `tools/content/tests/test_sheet.py`, and the fixtures (`Format: 3`, plus the new forms in `sample-unit.md` so that "the samples pass" covers them). Then `python3 -I tools/content/mutation.py` must report 0 not caught.
5. **The generator:** `tools/content/generate.py` (`value()`, `limit()`, `worksheet()`), `tools/content/tests/test_generate.py`, `tools/content/tests/test_real_sheet_numbers.py` (its reader), the "fixtures" group of `test/data/format/draft_sheets_test.dart` (invented sheets with every new form, generated and decoded), its DATA-04 test (lines 262-298 and 398-402), and the sections "The generator" and "Sheet key, where it goes" of checklist-format.md.
6. **The heads** `- Format: 3` of `docs/content/{sidewinder,cell-types,app-texts}.md`, line 4 only. Then `tools/check.sh` exits 0 (in the worktree).
7. **After the merge (not this task):** one content-drafter writes the six points on `sidewinder.md`, then the two checks and the reading copy.

**Shared with the work in progress** (read with `git diff --name-only main...worktree-wf_44d224c3-b5c-N`):
- Branch 1 (D) touches `lib/app.dart`, `lib/data/settings/*`, `lib/startup/start_up.dart` and `lib/ui/disclaimer/*`: nothing in common.
- Branch 3 (F) touches `lib/reminders/*`, `docs/step-7/cell-reminders.md` and `test/reminders/*`: nothing in common.
- Branch 2 (E) touches `docs/step-7/rules.md` (one line, near 719, rule R7), `docs/step-7/database.md`, `lib/rules/cell_age.dart` and `lib/data/seeding/frozen_copies.dart`.
  - Shared file: **`docs/step-7/rules.md`** (another hunk, so a clean merge is expected) and the folder `lib/rules` (another file).
  - With the recommended form of point 3, `database.md` and `test/data/vocabulary_test.dart` are **not** touched. With the rejected `FormatUnit` form they would be: line 82 is far from E's hunks, but it would add a shared file.
- None of the three touches `tools/content`, `lib/data/format`, `assets/format`, `test/data/format` or `docs/content`.

## 8. Faults a reviewer should try

- **Check 36:** accept a removed identifier in the `About` of an *open* question; accept any unknown identifier; drop the acceptance (a test must fail each way).
- **Check 18:** accept a value of a header of another list, or of any earlier step. In the decoder, add every value of the file to `valuesHere`.
- **Setting units:**
  - allow `SETTING_UNIT` in `LIMIT`, `HOLDS` or `GRULE_VALUE`;
  - allow `m or ft` on `text`;
  - write `unit: "m or ft"` instead of null;
  - in the decoder, accept `unitBySetting` with a unit, or on a battery;
  - make the generator's key order differ from the encoder's.
- **`hours and minutes`:** accept it per cell, with `maxDecimals` or with a numbered limit; give it `isNumeric` true.
- **Cell age:**
  - accept `required: true`, `perCell` false, a unit of `mV`, or a numbered limit;
  - map it in `quantityOfValue` (a double judgement);
  - leave it in `HOLDS`;
  - accept `filled by the application` on a `number`.
- **Column limits:**
  - accept a limit in `%` on C1 (the unit across files);
  - drop the rules change (a reading at 20 mV gives no warning, and no test fails?);
  - key the column limit as the part's key (`cell-types.WP1#limits[0]`), so that a record names the cell types file;
  - make the encoder write `"limits": []` on an old column, which changes the bytes of the kept folder and of the frozen copies;
  - give `WorksheetColumn` equality without `limits`.
- **The side-alone form:** the generator writes `numberRaises: true` or `side` as undecided; the `KeyError` crash on `WORDS[x]`; the reader of the real numbers skips the form.
- **The version:** a `Format: 2` sheet that uses `m or ft` (it must fail check 5); check 5 accepts 2 and 3 both.
- **D31:** decode the kept folder and the kept databases with each step's decoder; re-encode to the same bytes.

## 9. Requirements a test of this task could name (`docs/step-7/requirements-reading.md`)

- **DATA-04** (`draft_sheets_test`, the types and units of the generated Sidewinder): "The data in `input_data` and the `scanned_checklists` are used to determine the data type of each field (PO2 in bar is a floating number, millivolts and volts are floats, etc.)."
- **FIELD-02** (the cell age as a typed per-cell value): "The answer type is not necessarily a basic type: `O2Cell` can be a type that requires a cell ID, which lets the application know what a value means (which cell, which battery) for the statistics."
- **CELL-31** (the rules test: a solid state cell judged by the manual's column range): "A millivolt range printed by the model's checklist or manual applies to a solid state sensor."
- **CELL-08** (the column limit and the cell-type level on one reading, one warning at the highest level): "When a checklist gives its own range for a value and the cell type has its own levels, the most conservative of the two applies ..."
- **FIELD-04** (a reading outside the manual range is warned and recorded): "Out of range or failed item: warn and record; the application does not block, the diver is ultimately responsible."

**Not to be named:**
- PLAT-11, PLAT-30, PLAT-31 and CHK-01e: what the diver sees; screens (D44 (ae)).
- FIELD-39 and FIELD-40: the "prohibited" (red) level is not what Q31 b gives, and the conflict is open.
- FIELD-03 and FIELD-30: completion is M7.

## 10. Open points for the main session (each with my recommendation)

1. **One FORMAT.md version 3 for all six points.** Every sheet and fixture head moves at once, and check 5 accepts 3 only. Recommended: yes, now, while nothing is sealed.
2. **The file form of setting units:** `unitBySetting: "depth" | "weight"` with `unit: null`, or two new `FormatUnit` words. Recommended: `unitBySetting`. It stays out of limits, levels, rules, `database.md` and the vocabulary test.
3. **The sheet words** `m or ft` and `kg or lb`. Recommended: yes. They are what the diver reads under each setting.
4. **The weight half (`kg or lb`)** before REQUIREMENTS.md line 37 follows. Recommended: grow it in this task. FORMAT's unit row cites ANSWER Q9 "to follow". The drafter writes V17's unit only after his confirmation.
5. **The name of the typed duration:** `hours and minutes`, unit `none`. Recommended: yes.
6. **The computed value:** type `cell age from installation`, third word `filled by the application`, `required: false` in the file. Recommended: yes.
7. **Where R10 shows the ages:** `{V5.1}, {V5.2}, {V5.3}` in the sentence, or a field under it. Recommended: a field under the sentence. "The number of cells comes from the unit, never from the sheet" (FORMAT.md line 518), with one FORMAT sentence that excepts an application-filled value from "a printed blank is a placeholder" (line 465). Presentation, D20.
8. **Column limits only on a part filled by the diver.** Recommended: yes. That is all Q31 needs, and computed columns keep their limits on the part.
9. **Allow `Printed limit` on a defined column too.** Recommended: yes. Today a printed limit on a line of a defined worksheet has nowhere to go (check 33 `fills-printed-limit`).
10. **The side-alone word** `at ? (Qn) or above` / `or below`, in this task. Recommended: yes. Without it, Q31 b is "not judged" for every reading.
11. **The rules judge column limits in this task.** Recommended: yes. Otherwise a carried limit is silently never judged.
12. **Close the D25 exception** "a limit in another unit than what it judges" with a check in `sheet.py` (values, and columns across the sibling `cell-types.md`, "not checked" without it), and take it off the list of checklist-format.md. Recommended: yes, since point 6 adds a case of it (HANDOFF line 158 lists it on the agenda).
13. **A removed block that holds his words** (R12): they move to a `History:` line of the row it merges into. Recommended: yes, as FORMAT text. No script change.
14. **Check 36** accepts a removed identifier only in an answered question. Recommended: yes.
15. **The kept folder of generated files** at the start of the task (D31). Recommended: yes. It is the direct proof that this growth reads every older file.
16. **Commit the drafter round** of `sidewinder.md` before the launch. Recommended: yes (step 0).
17. **One implementer.** Recommended: one; or two rounds in sequence (Dart, then Python) in one worktree.
18. **Narrow `HOLDS`** to the types a part can hold. Recommended: yes. TYPE grows by two, HOLDS reuses it, and this also closes item 10 of "What a sheet can say and the format cannot yet".
19. **Not in this task:** what `required` means on an optional step that is left unticked (R15, Q43; correction-report lines 67-71). Recommended: decide it before Q43 is sent.
20. **Not in this task:** the two readings of Q26 b (R43 merged into R42, or an N block `Kept: no`; correction-report lines 59-61) and Q37's words. The format writes both. Recommended: decide when the content-drafter round is briefed (check-his-words.md, group C).

## 11. Questions for Arnaud (diving content only)

1. **The edges of the KISS ranges (Q31).** Is a reading of exactly 13 mV in air, or exactly 60 mV in oxygen, a warning? M6 ("between 9 and 13") and M7 ("35‐ 60 mV") do not say, and neither does his answer (correction-report.md line 90). On the sheet it becomes a new question (Q44 in the examples above), possibly `Waits for: F2`, which is open.
2. **The level above the range (not new).** His "Orange" stands against REQUIREMENTS.md line 88, "If the manufacturer's manual says that diving is "prohibited" outside the limit, it is a critical warning (red)", and against M8, "If even just one of these 3 items doesn't comply, DO NOT DIVE!!!!". check-his-words.md line 102 and check-sources-and-values.md line 209 already raised it. Quote both to him.
3. **A solid state sensor on the Sidewinder below 9 mV in air or below 35 mV in oxygen.** Q31 told him "Below 9 mV and below 35 mV are already red". That holds for the galvanic type only: LV3 to LV6 name CT1, and CELL-30 says "Arnaud's own millivolt levels for galvanic cells ... do not apply to a solid state sensor". CELL-31 says the manual's range applies to a solid state sensor, but not at which level below its low end. Which level? This may fold into R9 of `questions-for-arnaud.md` (whether a solid state sensor is offered at all on a unit other than the Symbios).

## 12. What I did not read or could not settle

- **Read in part only:** `sheet.py` checks 19 to 27 and `view()` past line 2240; `model_decoder.dart` outside the value, column, worksheet and placeholder code; `docs/step-7/rules.md` beyond the lines I grepped.
- **Not read:** `format_encoder.dart`; `test_generate.py`, `test_review_round_2.py`, `real_cases_test.dart` and `fixtures.dart` (beyond their structure); `docs/step-5/plan.md`; the M4 branches beyond their file lists and the hunks of `rules.md` and `database.md`.
- **Not verified:**
  - that `test_sheet.py`'s existing case for `33.part-and-own` does not use a `Limit` line (if it does, point 6 changes it);
  - that `test/data/immutability_test.dart` pins nothing of `lib/data/format`;
  - which section of `rules.md` the new rows of the column limits belong to.
- **Not settled (content):** whether the low ends (9 mV and 35 mV) are written as column limits too. That depends on question 3.
- **Run:** only `python3 -I -B tools/content/sheet.py check docs/content/sidewinder.md` (exit 0). Not run: `tools/check.sh`, the tests, the mutation script, the generator.

### Critical Files for Implementation
- /home/arnaud/Code/universal-ccr-checklist/tools/content/sheet.py
- /home/arnaud/Code/universal-ccr-checklist/lib/data/format/model_decoder.dart
- /home/arnaud/Code/universal-ccr-checklist/tools/content/generate.py
- /home/arnaud/Code/universal-ccr-checklist/docs/content/FORMAT.md
- /home/arnaud/Code/universal-ccr-checklist/lib/rules/judge_run.dart
