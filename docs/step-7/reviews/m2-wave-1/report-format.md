## Result: the checklist file format, version 1 (not frozen), task of M2 wave 1

**tools/check.sh** ran in full on commit 06729ca, the last commit. Its last lines and exit code:
```
test report: 30 suites, 1 skipped test(s), 1 allowed
== coverage, with nothing hidden from it inside a source file
coverage: 2787 of 2822 lines = 98.76% (minimum 85%), 44 files under lib/, 6 excluded
== integration tests on the Linux target
00:03 +2: All tests passed!
PASS
exit 0
```
The Linux integration tests are part of check.sh, so they ran too. `flutter test test/data/format` gives `+177: All tests passed!`.

`python3 -I tools/gate.py M2` reports `M2: 16 requirements, 9 not proven`. My tests prove the 7 the task named: FIELD-01, FIELD-02, FIELD-03, FIELD-08, MOD-03, MOD-04, MOD-05, all in `test/data/format/format_decoder_test.dart`. Each test quotes its sentence of REQUIREMENTS.md. The 9 left (PLAT-07, DATA-04, DATA-05, MOD-01a, MOD-01b, MOD-02a, MOD-02b, CELL-21, CHK-37) belong to the database task. Two of my tests check what the format says about MOD-01b and CELL-21 but carry no requirement number, so they do not stand in for the database proof.

**Git**
- Worktree: `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_99638254-8b2-2`
- Branch: `worktree-wf_99638254-8b2-2`, started from `411b95f`
- Commits: `7d73cc3`, then `06729ca` (not amended). `git status --short` is empty.

**Files (all new)**
- Code, pure Dart (no Flutter import, checked by a test), in `lib/data/format/`:
  - `format_values.dart`: equality, `Decided`/`Known`/`Undecided`, `LocalizedText`, the decimal grammar, identifiers, `formatObjectKeys`
  - `format_model.dart`: the immutable classes
  - `format_error.dart`, `format_reader.dart`, `format_parts.dart`
  - `model_decoder.dart`, `shared_decoders.dart`: the decoders of the cell types file and the application texts file
  - `cross_file_check.dart`, `format_encoder.dart`, `json_duplicate_keys.dart`
- JSON Schema: `assets/format/universal-ccr-checklist-1.schema.json`
- Specification: `docs/step-7/checklist-format.md`. It covers:
  - every key of every file
  - one complete invented example, which a test decodes
  - a table placing every key of FORMAT.md's "Tables of keys"
  - what a sheet can say that the format cannot yet
  - what version 1 leaves open
- Tests in `test/data/format/`:
  - `fixtures.dart`: invented values, and says so in its header
  - `format_decoder_test.dart`: the requirements, the round trip, where a checklist comes from, undecided values, D21
  - `malformed_files_test.dart`: about 130 malformed files, one change each, each expecting its error kind at its path. A last test checks that every `FormatErrorKind` is produced by at least one of them.
  - `json_schema_test.dart`, `real_cases_test.dart`, `specification_example_test.dart`, `pure_dart_test.dart`

## What the format does
- **Three files.** A model file holds the model (cells allowed and by default, hardware options, batteries), its sources, worksheets and lists. The other two are the cell types file and the application texts file.
- **Head of every file:** `format`, `formatVersion: 1`, `kind`, `defaultLanguage`, and an optional `sheet`.
- **Identifiers** are written `sidewinder.R12`, and every block follows that rule.
- **Numbers of the domain** are decimal strings, read with `ExactDecimal`.
- **The strict decoder** returns the file, or every error with its JSON path, its kind and a message. It refuses:
  - unknown or missing keys, wrong types
  - decimals that are not exact, identifiers used twice, keys written twice in one object
  - references to nothing (value, column, option, battery, worksheet, list, source, part, text)
  - placeholders that do not match the row or differ between languages
  - a maximum duration that offers "keep going", a limit or rule in another unit than its value
  - keys a kind of row does not allow, a mandatory pre-breathe, a `default` duration on a row without the matching role
  - a column no row fills, and markers outside a draft
- **Round trip:** decode(encode(x)) equals x. It is tested on the fixtures and on a model built in Dart that never went through the decoder.

## Decisions taken
1. **Decimal grammar:** the grammar of a number of FORMAT.md (no sign, no trailing zero, no leading zero). A JSON number in its place is refused. Counts (cells, versions, decimals) are JSON integers, and `2.0` is refused. Reason: one grammar for sheets, files and schema, and exactness.
2. **Undecided marker:** `{"undecided": "<file>.Q<n>"}` in place of a value or of one part of it. It is allowed only in a draft. One `? (Qn)` that covers two keys is written on both: the word of a limit becomes `side` and `numberRaises`; a whole `Value Vn: ? (Qn)` becomes `type`, `unit` and `required`. `Value: ? (Qn)` becomes `"values": {"undecided": …}`. Reason: never a guessed value, and the application can tell an undecided row.
3. **Tie to the seal:** `sheet: {file, state: draft|sealed, fingerprint, validatedOn}`. The fingerprint is the one of the sheet's `## Validation` and of its last line of VALIDATIONS.md. Reason: what FORMAT.md, "Drafts", leaves to this specification.
4. **Origin given by the caller:** `decodeModelFile(json, origin:)` returns a `LoadedModelFile(file, origin)`. For any origin other than shipped:
   - `sheet` is read and not kept, with a notice `ignoredSheet`;
   - the `sources` of limits, rules, durations and formulas are read and not kept, with a notice `ignoredSources`.

   The file is accepted, not refused, so that M8 can test "an imported file that claims to be shipped is marked imported". Since the file then has no sheet, any undecided marker in it is refused.
5. **Source kinds:** printed, manual, requirements, arnaud, proposed. Every `ANSWER …` origin maps to `arnaud`. The file cannot say "edited by the user": that is a mark of the database.
6. **Identifiers live in arrays of objects,** never as object keys. The decoder also scans the text for keys written twice, because `jsonDecode('{"a":1,"a":2}')` gives `{a: 2}` (checked on this machine).
7. **Model identifiers:** `cell-types` and `app-texts` are refused. Cross-file references are `cell-types.WD1` and `app-texts.TX10`.
8. **`maxLength`** of an imported text is a parameter of the caller; the format sets no number.
9. **D21:** `maxDecimals` is an optional key. No default is applied anywhere in `lib/data/format`.
10. **Texts:** `{"en": …}` maps. A text of several printed cells is a list of texts. Placeholders are written with full identifiers, `{sidewinder.V7.2}`.
11. **Equality:** `Known` and `Undecided` compare by value, whatever their type argument.
12. **Malformed files** are written as a table of changes to the full fixture, not as separate files.
13. **The schema** is tested with a small validator written in the test. It knows only the keywords the schema uses and fails on any other. Its `$id` is `https://arnauddupuis.github.io/universal-ccr-checklist/format/universal-ccr-checklist-1.schema.json`. It is placed in `assets/format/` so that it ships with the version of the format it describes; the version number is in the file name.

## What a sheet can say that the format cannot yet
- Origins of anything other than limits, rules, durations, formulas and general rules.
- How a row stands for its source (`Source` statuses, `Printed`, `Why`) and `Place`; the file keeps the order only.
- N blocks with `Kept`, Quote blocks, and the file, address, SHA-256 and transcription of each source.
- The questions themselves: a marker names a question only.
- The address of a printed limit or duration: only its words are kept.
- `Shown` of an application text, `His words`, the `Arnaud:` and `History:` lines.
- A negative number.
- A level raised by a choice of the diver (FORMAT.md does not have this either).

## What I did not do
- **The generator** from the sheets. So the gate line "encodes every draft content sheet that exists" is not met. Instead, the hardest rows of the Sidewinder draft and of the sample cell types sheet are written in the format by hand, with invented values (`real_cases_test.dart`).
- **The schema has no source script in the repository.** I composed it with a script kept only in the scratchpad; the JSON file is now the source.
- **No command-line entry** to the Dart decoder for the Python generator.
- No database and no screen. pubspec.yaml is unchanged and no package was added.

## Changes needed in shared files (main session)
- **pubspec.yaml**, under `flutter:`:
  ```
    assets:
      - assets/format/universal-ccr-checklist-1.schema.json
  ```
- **docs/step-7/gates.md**, row M2: it names `test/data/format_test.dart`. My tests are in `test/data/format/`. The "encodes every draft sheet" test needs the generator.

## What the next wave needs from me
- **The generator** writes the canonical form. It can be checked by decoding the output with `decodeModelFile`, then comparing `encodeModelFile` with what it wrote.
- **The specification's table "Sheet key, where it goes"** is its input.
- **check.sh** should regenerate each file and compare it, and check that the fingerprint matches VALIDATIONS.md.
- **Still open for later milestones:** where the D21 default lives (M5), the import limits and identifier collisions (M8), how translations are marked as validated, and F8 and F9 (what the application shows for an undecided row or a draft cell types sheet). These are left undecided on purpose.

## Questions for Arnaud
None.