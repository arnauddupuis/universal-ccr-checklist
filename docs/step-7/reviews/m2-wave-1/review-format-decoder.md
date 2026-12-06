## Review of M2, wave 1, the checklist file format: decoder, encoder and JSON Schema

### 1. What I reviewed
- **Commit:** 06729ca, branch worktree-wf_99638254-8b2-2, two commits on 411b95f (7d73cc3, 06729ca).
- **Checkout:** /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m2w1-fmt-d, detached at 06729ca8d60d77b68d731288943be321c04a67b3.
- **Read:**
  - the brief, tools/workflows/m2-data-layer-wave-1.js (COMMON and TASK_FORMAT);
  - the author's report;
  - all of lib/data/format/*.dart (format_model.dart through grep of its constructors and props);
  - json_schema_test.dart, fixtures.dart and pure_dart_test.dart in test/data/format;
  - the spec sections "Rules for every file", "The decoder", "The JSON Schema", "Limits", "Rules between two answers" and "What version 1 leaves open";
  - FORMAT.md, line 85 (numbers) and checks 28 to 35;
  - the gates.md row M2;
  - section 4 of requirements-trace.md.
- **All my probes are throwaway files in /tmp/claude-1000/review-m2w1-fmt-d-probe/.** Nothing was written in the checkout.

### 2. Checks
- **`git status --short`:** empty before and after check.sh.
- **`bash tools/check.sh`:** exit 0. Last lines:
  ```
  00:10 +663 ~1: All tests passed!
  test report: 30 suites, 1 skipped test(s), 1 allowed
  coverage: 2787 of 2822 lines = 98.76% (minimum 85%), 44 files under lib/, 6 excluded
  00:03 +2: All tests passed!
  PASS
  EXIT 0
  ```
- **`python3 -I tools/gate.py M2`:** "M2: 16 requirements, 9 not proven".
  - Named in test/data/format/format_decoder_test.dart: FIELD-01, FIELD-02, FIELD-03, FIELD-08, MOD-03, MOD-04, MOD-05.
  - Not proven: PLAT-07, DATA-04, DATA-05, MOD-01a, MOD-01b, MOD-02a, MOD-02b, CELL-21, CHK-37. These belong to the database task and wave 2.
- **Mutation fuzz, proved by running:** 57,428 single-key replacements and removals, on the full fixture (shipped and imported), the sealed fixture, the cell types file and the texts file.
  - The decoder threw 0 times.
  - Every one of the 2,213 accepted files round-trips.
- **Insertion fuzz, proved by running:** 64,212 absent keys added as `[]`, `{}` or `null`. No crash, and the 107 accepted files round-trip.
- **Schema against a real validator, proved by running** (Python jsonschema 4.23, Draft202012Validator):
  - `check_schema` passes: the schema is valid 2020-12.
  - Over all the fuzz files, no file is accepted by the decoder and refused by the schema.
- **Not run:** nothing needs a device for this task.

### 3. Findings

#### Must be corrected before the merge

**M1. The decoder throws StackOverflowError on a 10 KB file (proved).**
- Where: lib/data/format/format_parts.dart:100 and :109, the `jsonEncode(json['formatVersion'])` and `jsonEncode(json['kind'])` used in the error messages.
- Input: `{"format":"universal-ccr-checklist","formatVersion":` followed by 5,000 `[` and 5,000 `]`, then `}`, 10,053 characters. `decodeModelFileText(..., origin: imported)` throws StackOverflowError. Bisected: depth 3,000 passes, 5,000 overflows. The same happens through `kind`.
- A StackOverflowError is an Error, not an Exception, so an M8 import would crash.
- The same messages also copy the whole value into the text: a 5 MB string in `kind` gave a 5,000,059-character message.
- Fix: never jsonEncode a value from the file into a message. Describe its type, or cut a scalar to about 40 characters. Add a malformed case at depth 10,000.

**M2. The duplicate-key scanner is quadratic in the depth: a 200 KB file takes about 10 s and a 2 MB file runs out of memory (proved).**
- Where: lib/data/format/json_duplicate_keys.dart:27-31 and 36-39. Every open container builds and keeps its full path string.
- Input `{"x":` followed by N `[`, N `]` and `}`; `jsonDecode` against `findDuplicateKeys`:

  | Depth | Size | jsonDecode | Scanner |
  |---|---|---|---|
  | 30,000 | 60 KB | 15 ms | 854 ms |
  | 100,000 | 200 KB | 23 ms | 9,639 ms |
  | 1,000,000 | 2 MB | 174 ms | OutOfMemoryError after 17 s |

- Through `decodeModelFileText`, a 200 KB file with the deep value under an unknown key took 10.9 s, then returned errors.
- `maxLength` does not protect against this, since 1 MB is enough.
- Fix: build paths lazily, only when a duplicate is found (keep a stack of segments). Also cap the depth before scanning: the format nests about 12 levels, so refuse a depth over a bound such as 64 with a new error kind, before any other work. Add a timing test.

**M3. Decimals have no bound on their length (proved).**
- Where: format_reader.dart:298 and format_values.dart:175.
- A limit `number` of 1,000,000 digits is accepted after 28,176 ms (quadratic `BigInt.parse`). 100,000 digits take 81 ms; a 400-digit number is accepted at once.
- Such a limit can never be compared with a value that is stored as a 64-bit scaled integer (lib/core/numbers `fitsScaledInt`).
- Fix: refuse a decimal string over a few dozen characters before parsing it, or one that fails `fitsScaledInt(scale)`, with `notExactDecimal` and a message.

**M4. After a bad element, error paths point to the wrong element and add false errors (proved).**
- Cause: `list` and `listAt` drop the elements that fail (format_reader.dart:381-386). The callers then index the filtered list to build paths and counts:
  - the limits loop of `_value`, model_decoder.dart:810-821;
  - `readPartBody`, format_parts.dart:737-748;
  - `_checkDurations`, model_decoder.dart:664-713;
  - `_definition` in shared_decoders.dart:278-294.
- Input: `values[0].limits[0] = "bad"` and `limits[1].unit = "bar"`. Result: `...limits[0] wrongType`, then `...limits[0].unit unitMismatch`. The bad unit is in `limits[1]`.
- Input: row R12, `durations[0] = "bad"` and `durations[1].for = "preBreathe"`. All errors land on `durations[0]`, with two false ones:
  - "A row with one duration does not say which role it is for." The row has two.
  - `defaultWithoutRole`.
- The same counting gives misleading follow-up errors:
  - `cellsAllowed: [0]` also says "Give at least one number."
  - Two options with one id also say "A choice has two options or more."
- Fix: keep each element's index with it, or run these checks on the raw JSON list. Stop the count checks once an element has failed. Add a test with two bad elements.

**M5. Rules of a printed-table worksheet are never checked for units or types (proved).**
- The author's report says the decoder refuses "a limit or rule in another unit than its value". `FormatErrorKind.unitMismatch` is documented "A limit or rule in another unit than what it judges", and the brief asks for it. `_worksheets` (model_decoder.dart:996-1022) checks only that the columns exist. Accepted:
  - `$.worksheets[1].rules[1].unit = "V"` on two `mV` columns;
  - `rules[0].second = "trial.C5"`, a printed text column, compared with the number column C6;
  - `rules[0].second = "trial.C6"`, a column compared with itself.
- Fix: apply the unit and self checks of `_rowRule` to worksheet rules, using the columns' `holds.unit`. Refuse a rule on a column filled `printed`. Add malformed cases.

**M6. "One malformed fixture per error message" (the brief, item 6) is not met.**
- The suite has one case per `FormatErrorKind`, not per message. lcov shows these error paths are never run:
  - format_parts.dart:
    - 260: a limit that is not an object;
    - 266: `printed` where it is not allowed;
    - 275: `hardware` on a limit that may not have it;
    - 293: `none` not allowed here;
    - 302: `none` that is not true;
    - 424: a rule that is not an object;
    - 532: a duration that is not an object;
    - 553: `default` that is not true.
  - model_decoder.dart:
    - 160: `cellsAllowed: []`;
    - 871: "never one value per cell";
    - 1009-1010: a formula divisor column that does not exist;
    - 1086-1087: "Only a sub-step under a step has a tick";
    - 1278: "is not one value per cell".
  - format_reader.dart:165, 206, 219, 291, 330: wrong types.
- Fix: add one case each to malformed_files_test.dart. Each case would also have caught M4.

**M7. The encoder throws, or writes another model, for models the classes allow (proved).**
- `Formula(dividend:)` with neither divisor: `encodeModelFile` throws "Null check operator used on a null value" (format_encoder.dart:194).
- With both divisors, the encoder silently drops `divisorNumber`: decode(encode(x)) != x.
- `canonicalDecimal` throws ArgumentError on a negative `ExactDecimal`, and every number class accepts one.
- A draft `SheetLink` with a fingerprint, and a `WorksheetColumn` with both `part` and `own`, are written in a form the decoder refuses.
- The brief asks for decode(encode(x)) == x. The classes check nothing, so wave 2's generator, or any code that builds models, can produce a file that cannot be written or read back.
- Fix: assert the invariants in the constructors (one divisor exactly, no sign, fingerprint exactly when sealed, `part` xor `own`), or make the encoder refuse with a clear error. Test both.

#### Should be corrected, can be in the second wave

**S1. Equal models are encoded to different bytes (proved).**
- `model.name` written `{"fr":…,"en":…}` and written `{"en":…,"fr":…}` decode to equal models with equal hashCode, but `formatJsonText(encodeModelFile(...))` differs.
- The hash of a run (wave 2) and check.sh's "regenerate and compare" both need one canonical text.
- Fix: write language entries in `formatLanguages` order, and app-text `placeholders` sorted.

**S2. The model is not fully immutable (proved).**
- `Formula.sources` is stored as given (format_model.dart:1372). On a decoded file, `.add()` succeeds.
- A `Known<List<…>>` built in Dart keeps the caller's list: changing it changed the hashCode.
- Fix: `List.unmodifiable` in `Formula`, and copy the lists the decoder or generator wraps.

**S3. Texts accept invisible, control and bidirectional-override characters (proved).**
- Accepted as a whole `text.en` or `printed`:
  - `\u0000`;
  - `\u001b[31m`;
  - `‮evil` (U+202E, which reverses the display, so a printed limit "(>1.5V)" can be shown reversed);
  - `​` (zero-width space);
  - `‏` (right-to-left mark);
  - a lone `\ud800`.
- The spec says "An entry is never empty", but a zero-width space alone passes, because `trim()` does not remove it.
- An imported file (M8) is the attack surface.
- Fix: refuse C0/C1 controls except perhaps `\n`, refuse lone surrogates, refuse the bidi override and isolate characters U+202A-U+202E and U+2066-U+2069, and treat a text made only of format characters as empty.

**S4. Rules between two answers can name themselves or another list (proved).**
- Accepted:
  - `rules[0].second = "trial.V5"` on the rule whose `first` is V5, for both a compare and a tolerance rule;
  - `second` naming a value of another list (V11 in L3);
  - `second` naming a header value.
- The spec (checklist-format.md, "Rules between two answers") says "`second` a value of the file", and FORMAT.md check 30 says only "both identifiers are values".
- A run is one list, so the run of L1 never holds L3's answer.
- Fix: refuse first == second, and decide (engineering) whether `second` must be in the same list; say it in the spec.

**S5. Formulas are not checked for what they divide (proved).**
- Accepted:
  - a formula whose dividend is its own column C7;
  - a dividend that is the printed text column C5.
- Fix: refuse a self reference and a text or printed column.

**S6. Lists that should hold distinct items accept duplicates (proved).**
- The same column twice in one `fills[].columns`.
- `madeFrom: ["KEYA","KEYA"]`.
- `shownAfter: ["trial.L1","trial.L1"]`.
- Two columns of one worksheet on one `part`.

**S7. Header values may carry limits (proved).**
- `headers[4].values[0].limits = [a bound]` is accepted.
- FORMAT.md check 29: "A `header` row never has a `Limit`, `Rule` or `Duration` line (`header`)."
- Fix: forbid `limits` and `hardware` in `_value` when `header` is true.

**S8. `decodeModelFile` alone accepts references to missing texts and parts (proved).**
- Accepted: `shows: ["app-texts.TX999"]`, `definition: "cell-types.WD9"`, `part: "cell-types.WP99"`. Only `checkModelReferences` refuses them.
- A caller (M8) that forgets the second call accepts a broken file.
- Fix: one entry point that does both, or say so in the doc comment of `decodeModelFile`.

**S9. Whole numbers have no upper bound (proved).** `maxDecimals`, `version` and `shown.decimals` accept 9223372036854775807. Fix: set sane maxima.

**S10. The test's schema validator is weaker than its claims.**
- json_schema_test.dart:63: `'integer' => value is int`. JSON Schema 2020-12 counts `1000.0` as an integer, and the real validator accepted `cellsAllowed[1] = 1000.0`, which the decoder refuses (15 fuzz files). This is a real schema/decoder difference. Say it in the spec, or add a pattern-free way to refuse it.
- The "every keyword is checked" test (lines 152-165) validates `{}`, `[]` and `'x'` against each definition, so it never descends into the subschemas inside `properties` or `items`. An unknown keyword there would pass.
- Fix: walk the schema tree structurally.

**S11. The other schema/decoder differences, sorted (all "schema accepts, decoder refuses").**
- By design (cross references, or keys a kind of row allows):
  - `undecidedOutsideDraft`, `unknownReference`, `duplicateIdentifier`, `badPlaceholder`, `notFilled`;
  - `missingKey` and `notAllowedHere` by row kind;
  - `missingSource`, `unitMismatch`, `maximumKeepsGoing`, `defaultWithoutRole`.
- Could be expressed in the schema, cheaply:
  - a text of whitespace only: a pattern `\S`;
  - `zeroNumber`: a pattern that refuses "0" for durations and divisors.
- Neither is a defect, but say them in the spec's schema section.

**S12. Columns filled by two rows.**
- "C1 filled by R13 and R20" is accepted. FORMAT.md check 33 says "named by at least one `Fills` line", so this is allowed by the sheet format.
- Which row's answer wins is not specified: state it in the spec (engineering).

**S13. Contradictory and duplicate limits are accepted (proved).**
- A `warning` low 1.5 together with a `warning` high 1 on the same value, so every value raises.
- Two identical limits.
- Fix: refuse a low bound above a high bound of the same level and hardware, and exact duplicates.

#### Remarks
- **R1. Message texts.**
  - The internal prefix leaks: "The identifier "source KEYA" is already given at $.sources[0].key".
  - An empty list prints badly: `"The placeholders of this language are not those of "en": ."`.
  - A BOM gives "Unexpected character (at character 0)", which a writer cannot see. Name the BOM.
- **R2. Ten errors sampled:** the paths point to the right key in each, except the M4 cases. Errors for a missing key point at the parent object, which is acceptable.
- **R3. Unbalanced braces in a text pass silently** (`"Invented {trial.V2 pre-breathe"` is accepted). Refuse an unmatched `{` or `}` in row texts and app texts.
- **R4. `findDuplicateKeys` is public but throws on text that is not JSON.**
  - Inputs: `{"a` and `"abc"` give RangeError; `,` gives StateError.
  - It is only called after `jsonDecode` succeeds.
  - Make it private, or document it. Paths for keys that contain `.` or `[` are ambiguous.
- **R5. Can the scanner and `jsonDecode` disagree on the keys of valid JSON?** I found no case.
  - Checked, as tests: `"a"` against `"a"` is flagged; `"\ud800"` twice is flagged.
  - Checked by reading: braces and quotes inside strings are handled; escaped backslashes are handled; `"é"` against `"é"` gives two keys in both, the same as `jsonDecode`.
- **R6. Exactness holds.**
  - No double reaches a domain number: `num` is only tested in order to refuse it (format_reader.dart:281).
  - The grammar matches FORMAT.md line 85.
  - Numbers are read by `ExactDecimal.parse` of lib/core/numbers.
  - The brief's "strict parser" wording would point to typed_decimal_parser.dart ("The strict parser of the numbers a diver types"), which accepts a comma, so it is not suitable for files. The author's choice is right, but the spec should say which parser is used and why.
- **R7. Pure Dart holds.** No Flutter import in lib/data/format, and pure_dart_test.dart checks it. pubspec.yaml and pubspec.lock are unchanged.
- **R8. The quoted sentences exist.** The two REQUIREMENTS.md sentences quoted in decoder messages are in REQUIREMENTS.md, L91 ("Where a duration is a maximum, the possibility to keep going is not offered.") and L93 ("The step can stay unticked when the checklist is completed").
- **R9. Formula sources are not required in a shipped file.** In `readPartBody`, `sources` is optional on a formula even for a shipped file, while the spec says the origin is given for "limits, rules, durations and formulas". Decide whether it is required.

### 4. Requirements without a test, and trace gaps
- The 7 named requirements have tests in format_decoder_test.dart. I did not judge each proof in depth: another reviewer covers what the format can say.
- The 9 not proven belong to the database task and wave 2.
- Gaps of the trace (section 4) that touch the format. I did not check whether each is answered:
  - G34: the import/export format, and what "validated" means. The spec leaves the import to M8.
  - G19: hardware options.
  - G18: rEvo variations, MOD-05.
  - G30: limits that are not a range.
  - G33: decimals, D21.
  - G38: translations, open in the spec.
  - G12: durations.

### 5. What I did not review
- I did not read plan.md "Technical choices" and "Data model", decisions.md (D21 only through the spec), requirements-coverage.md beyond the M2 rows, or storage.md.
- I did not judge the requirement tests in depth, nor what the format can say against the sheets (the other reviewer). That covers real_cases_test.dart, specification_example_test.dart, the spec's "Sheet key, where it goes" table, and the example file of the spec.
- I did not review the cell types and app texts decoders beyond fuzz and reading.
- I did not review the database task.

### 6. Questions for Arnaud
None.
