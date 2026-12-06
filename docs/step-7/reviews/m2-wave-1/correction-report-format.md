## The correction round of the checklist file format (M2, first wave): report

All findings on the list are corrected, in three new commits on top of 06729ca. `tools/check.sh` exits 0 on the last commit. The requirements named by my tests are unchanged: FIELD-01, FIELD-02, FIELD-03, FIELD-08, MOD-03, MOD-04, MOD-05.

### Checks
- **`bash tools/check.sh`** on 12942cc: exit 0. Last lines:
  ```
  test report: 30 suites, 1 skipped test(s), 1 allowed
  coverage: 3103 of 3103 lines = 100.00% (minimum 85%), 44 files under lib/, 6 excluded
  00:03 +2: All tests passed!   (integration tests on the Linux target, which check.sh runs)
  PASS
  ```
- **`flutter test test/data/format`:** "+298: All tests passed!".
- **`python3 -I tools/gate.py M2`:** "M2: 16 requirements, 9 not proven". The 9 are PLAT-07, DATA-04, DATA-05, MOD-01a, MOD-01b, MOD-02a, MOD-02b, CELL-21, CHK-37: the database task and the second wave.
- **The review's fuzz, run again** with a throwaway test that is now deleted: 33,948 one-key changes and removals on the full file (read as shipped and as imported), the sealed file (shipped and created), the cell types file and the texts file. Output: `runs=33948 accepted=1231 refused=32717 thrown=0 failures=0`. That means:
  - nothing threw;
  - every refused file has errors;
  - every accepted file round-trips, and is valid under the schema validator of the tests.

### Worktree
- **Path:** /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_99638254-8b2-2
- **Branch:** worktree-wf_99638254-8b2-2
- **Started from:** 06729ca. **Ended on:** 12942cc. The new commits are 3d1109e, d4f3a87 and 12942cc; none amended.
- **`git status --short`:** empty.

### How I know each new test fails without its correction
Throwaway probe tests, run on 06729ca before any change and now deleted, failed for:
- decoder M1 (long message), M2 (the 200 KB file took more than 1 s), M3 (a 100-digit decimal was accepted), M4 (wrong paths), M5, M7 (formula with no divisor; negative number), S1, S2, S3, S7, R9, S8, R1 ×3, R4;
- says M1, M2, M4, M6, S1.

Two probes passed on 06729ca:
- **Depth 10000.** The overflow only shows at depth 100000 under `flutter test`; there it threw `StackOverflowError: Stack Overflow`.
- **Says S3.** The old notice happened to contain the word "draft". A deliberate fault (the old message put back) makes the new tests fail: `Expected: contains '"sealed"'` and `contains '"draft"'`.

Other findings were proven with a deliberate fault, then restored:
- one malformed case removed: `Set:[FormatMessage.ruleSameColumn]`;
- "1.25" put back into a message: `1.25 in lib/data/format/format_reader.dart`;
- "such as 3" put back: `3 in lib/data/format/format_reader.dart`;
- the R40 rule put back: `Expected: empty`;
- identifiers left uncut: `Expected: a value less than <400>, Actual: <1000052>`.

The full outputs are in /tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/63c04285-a8f0-4056-97cf-34125324bddc/scratchpad (probe-before.txt, probe-before-m1.txt, faults.txt, fuzz.txt, check3.txt); that folder may be cleared.

### Findings from the "says" review
- **M1, corrected in 3d1109e.** The state is now one of three, `SheetStatus` sealed / draft / none, and replaces `isDraft`. A file read as shipped without `sheet` is refused (`sheetMissing`), and so is a cell types or texts file without it.
  - Tests: group "the state of the sheet behind a file: sealed, draft or none" in format_decoder_test.dart.
- **M2, corrected in 3d1109e.** A source kind `user` is allowed in any origin. A created file keeps its sources; an imported file drops them. The specification has the table "What a recorded warning can say…".
  - Tests: "a source of kind "user"…" and "a created file keeps its sources" in format_decoder_test.dart, plus a `user` source in fullModelJson, which the schema test also checks.
  - The old test that expected a created file to drop its sources was changed.
- **M3, corrected in 3d1109e.** In real_cases_test.dart:
  - the first comment says exactly what is kept from the sheet and what is changed;
  - R40 has no rule; the "undecided rule identifier" test moved to malformed_files_test.dart, on the full fixture;
  - WP5 is filled by the application, as the sample sheet has it;
  - R37 was added, with GR2 so that its default duration resolves.
- **M4, corrected in 3d1109e and d4f3a87.**
  - The message examples are now "0.3", "7" and "12.75", and "such as 3" was removed.
  - Test in pure_dart_test.dart: no number of a limit, a duration, a formula or a cell count of a sheet in docs/content appears in lib/data/format.
- **M5, S2, S5, S7: sentences, in 3d1109e.** Items 10 to 14 of "What a sheet can say and the format cannot yet", and "What version 1 leaves open".
- **M6, corrected in 3d1109e.** List L4 is a second checklist; the MOD-03 test asserts two.
- **M7, corrected in 3d1109e.** The MOD-05 test title says "as far as the format carries it" and claims only cell counts and options.
- **S1, corrected in 3d1109e and 12942cc.** `questions` on the model, a list, a section and a row, in a draft only.
  - Tests: "a question that is not in a value is named…", plus malformed cases `questionsOutsideDraft` and `questionTwice`.
  - The specification says where the generator takes them from.
- **S3, corrected in 3d1109e.** The notice names the dropped state, and `LoadedModelFile.droppedSheet` keeps it.
  - Test: "an imported or created file that said "draft" keeps that mark".
- **S4 and S6: sentences, in 3d1109e.**
  - S4: the three checks for `tools/check.sh` are named as not built.
  - S6: what an imported file can still say about a manufacturer's document is named as an M8 point.

### Findings from the "decoder" review
- **M1, corrected in 3d1109e and 12942cc.** A file value is described by its type, a string or key is cut to 40 characters, and an unsafe character is written as its code. Identifiers inside messages are cut too.
  - Tests: group "no value of the file is ever written whole into a message", including depth 10000 by both entries.
- **M2, corrected in 3d1109e.**
  - A depth bound of 64 (`maxFormatDepth`) is checked before parsing, with the error kind `tooDeep`.
  - The scan of keys written twice builds a path only for a key found twice.
  - Tests: "of 200 KB of brackets is refused quickly", and the path tests in pure_dart_test.dart.
- **M3, corrected in 3d1109e.** A decimal longer than 40 characters is refused before parsing; one whose digits do not fit a 64-bit integer at its own scale is refused after.
  - Tests: cases `decimalTooLong` and `decimalTooLarge`, and "a decimal of a million digits is refused quickly".
- **M4, corrected in 3d1109e.** A list keeps each element at its own index. Checks of the whole list run only when every element was read.
  - Tests: the group "after a bad element of a list…" covers limits, durations, parts, definitions, cell counts and options.
- **M5, corrected in 3d1109e.** The rules of a worksheet are checked for units, for a column compared with itself, and for a printed column.
  - Tests: cases `ruleColumnUnits`, `ruleColumnToleranceUnit`, `ruleSameColumn`, `ruleOnPrintedColumn`.
- **M6, corrected in 3d1109e.** Every message has an id (`FormatMessage`, 176 values, each with its kind). There is one malformed case per id, and the test "every message of the decoder is produced by a malformed file" runs them all. Coverage of lib/data/format is 100%.
- **M7, corrected in 3d1109e.** The constructors throw `ArgumentError` on:
  - a formula with no divisor or two;
  - a negative or oversized decimal, a zero duration or divisor;
  - a sheet whose fingerprint and date do not match its state;
  - a column with both a part and keys of its own, or neither;
  - a `LocalizedText` in another language, or with an entry that is empty or holds a refused character.
  - Tests: group "the classes refuse what the format cannot write".
- **S1, corrected in 3d1109e.** Texts are written in the order of the languages, placeholders sorted. Test: group "equal models are encoded to the same bytes".
- **S2, corrected in 3d1109e.** Lists inside a `Known` and the sources of a formula are frozen. Test: group "the model is deeply immutable".
- **S8, corrected in 3d1109e.** `decodeModelFile` and `decodeModelFileText` now need `cellTypes:` and `appTexts:` and check the references. `decodeModelFileAlone` says in its first line that it does not check them.
  - Test: "the one entry point of a model file".
- **S10, corrected in 3d1109e.** The schema validator of the tests counts 1000.0 as an integer, as JSON Schema does, and a structural walk visits every schema at every depth.
  - Tests: "the validator counts integers as JSON Schema does…", and the walk test, which includes a negative case.
- **R1, corrected in 3d1109e and d4f3a87.**
  - No internal "source KEYA" prefix in a message.
  - No empty list printed: the separate messages `placeholdersDifferNone` and `appTextPlaceholdersNone`.
  - A byte order mark is named.
  - Every case asserts there is no `"source ` and no `: .` in any message, and a test checks the byte order mark message.
- **R4, corrected in 3d1109e.** The two scans never throw. Test: "the scans never throw, on any text".
- **R6, specification in 3d1109e.** "Which parser": `canonicalDecimalPattern`, then `ExactDecimal.parse`, and why not `parseTypedDecimal`.
- **R9, corrected in 3d1109e.** A formula in a shipped file must give its sources: FORMAT.md, table Part, `Formula` "Origin: yes, unless QM", enforced by check 17 (`needed`). Case "a formula without its sources in a shipped file".
- **S3 (characters), corrected in 3d1109e.**
  - C0/C1 controls other than the line feed, lone surrogates, and U+202A to U+202E and U+2066 to U+2069 are refused; a text that shows nothing is empty.
  - A joiner, a zero-width space or a direction mark inside a text is kept.
  - Tests: cases `controlCharacter`, `loneSurrogate`, `directionOverride`, `emptyText`, and "a text keeps a joiner…".
- **S4, S5, S6, S7, S9, S13, R3: by THE RULE.** S7 is refused (case "a limit on a header value"); the rest stay accepted. See the table below; the test group "accepted today, to decide" in format_decoder_test.dart decodes each accepted case and finds no error.
- **S11 and S12: sentences of the specification, in 3d1109e.** S11: "What the schema accepts and the decoder refuses, by design". S12: a column filled by two rows is allowed by check 33, and what the worksheet shows then is left to M6.

### THE RULE: each case, the check of the sheets, and the outcome
| Case | Check of FORMAT.md or line of sheet.py | Outcome |
|---|---|---|
| S4: a row rule whose `second` is its `first` | check 30 `values`/`first-row` (sheet.py 1726-1734) asks only that both are values | left accepted |
| S4: `second` is a value of another list | check 30; `self.values` holds the values of the whole sheet | left accepted |
| S4: `second` is a header value | check 30 | left accepted |
| S5: a formula that divides its own column, or a printed text column | check 8 `formula` (sheet.py 1202) checks only that the identifier exists | left accepted |
| S6: duplicates in `fills` columns, `madeFrom`, `shownAfter`; two columns on one part | checks 33 and 35 (sheet.py 1784-1871) check only existence | left accepted |
| S7: `limits` on a header value | check 29 `header` (sheet.py 1713-1715) | **refused**, with a comment in model_decoder.dart |
| S7: `hardware` on a header value | check 29 names only Limit, Rule and Duration | left accepted |
| S9: whole numbers with no upper bound | check 4 grammar: "whole number, 1 or more" | left accepted |
| S13: a low bound above a high bound, two identical limits | none | left accepted |
| R3: an unmatched brace | check 18 reads only `\{([^{}]*)\}` (sheet.py 83) | left accepted |
| R9: a formula without sources in a shipped file | tables at sheet.py 142 and 160 (Formula, origin "yes"); check 17 `needed` | **refused** |
| M1 (says): a shipped file without `sheet` | not content: provenance (plan, gate 1) | **refused** |

### Decisions taken
1. **Worksheet rules are refused where row rules are not.** I applied decoder M5 as listed, against THE RULE: no check of the sheets backs it, since check 30 `columns` asks only that both identifiers are columns. So a worksheet rule that compares a column with itself, compares two units, or names a printed column is refused, while a row rule that names itself (S4) stays accepted. Reason: the brief lists M5 as a correction without condition, and the README sorts M1 to M7 apart from "ONLY where a check". The specification lists this under "Refused by the decoder and by no check of the sheets".
2. **Lists keep their order; only maps are made canonical.** The task said "every unordered list". In the model, list equality is ordered, so equal models already encode their lists the same way. Sorting a list would break decode(encode(x)) == x and lose display order. Only the languages of a text and the placeholders of a text are unordered, and those are now canonical.
3. **The constructors refuse more than the four cases the review named:** a zero duration or divisor, an oversized decimal, and a `LocalizedText` with a bad language or entry. Reason: otherwise the classes would allow models the decoder refuses.
4. **The bounds, both engineering numbers with no domain meaning:**
   - `maxFormatDepth = 64`: the format nests at most 13 levels;
   - `maxDecimalCharacters = 40`: the longest decimal that fits and starts with "0." has 39 characters.
5. **Where the generator puts the questions that are not in a value.**
   - On a row: its `Questions` line and the `? (Qn)` of `Source` and `Place`.
   - On a list and a section: their `Questions` line.
   - On the model: the Model block's `Questions` line, the `Questions` of the Source, Option, Battery, Worksheet and Column blocks, and the `Questions` and `Kept: ? (Qn)` of the N blocks.
   - The task names `Kept`; the README says "Source and Place" only. N blocks sit outside every list (sheet.py PART_ORDER `(list )+npart`), so the model is the only place for them. A question named twice in one place is refused.
6. **One message id per message (`FormatMessage`), and `FormatError.kind` derived from it.** Reason: the test can then list every message and prove each has a case.
7. **The vocabulary table is tested against the code.** "One vocabulary with the database" in the specification is pinned by a test in specification_example_test.dart. `ChecklistOrigin` and `SheetStatus` got a `wire` word.

### A fix that was not on the list
A placeholder cell with too many digits, such as `{trial.V3.99999999999999999999999}`, made `int.parse` throw in the decoder. It now uses `int.tryParse` and gives the error `placeholderCellBeyond`.

### Changes you need to know
- **API changes in lib/data/format:**
  - `decodeModelFile` and `decodeModelFileText` take `cellTypes:` and `appTexts:`; the old single-file form is `decodeModelFileAlone`;
  - `isDraft` is replaced by `sheetStatus`;
  - `FormatError(path, id, message)`, with `kind` derived from `id`.
  - Nothing outside lib/data/format and test/data/format used these (grep).
- **Shared files:** none changed. The line of pubspec.yaml that ships the schema as an asset is still the one given in the first report; the schema keeps its path.
- **Refused by the decoder and by no check of the sheets, known before this round:** a limit in another unit than its value, part or column, and the unit refusals of a row rule. sheet.py never checks a unit against the value it judges. This is listed in the specification. FORMAT.md and sheet.py should add that check before the generator exists, or the generator must refuse those cases with a clear message.

### Questions for Arnaud
None.

Files are in /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_99638254-8b2-2:
- lib/data/format/*.dart
- test/data/format/*.dart
- assets/format/universal-ccr-checklist-1.schema.json
- docs/step-7/checklist-format.md
