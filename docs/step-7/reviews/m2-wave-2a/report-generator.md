## Report: M2 second wave, the checklist file generator

The generator is built and committed on my branch, and `tools/check.sh` exits 0. Both real drafts generate and decode as shipped with no error. Each re-encodes to the same bytes. No change to `sheet.py` or `lib/data/format` was needed.

### tools/check.sh (final run, after every change)
```
== content sheets (gate 1): the tests of the script, then every sheet of docs/content
Ran 348 tests in 6.278s
OK
== checklist files (gate 1): generated from every sheet of docs/content, never written by hand
assets/checklists/app-texts.json: written from docs/content/app-texts.md
assets/checklists/sidewinder.json: written from docs/content/sidewinder.md
...
test report: 36 suites, 1 skipped test(s), 1 allowed
coverage: 3923 of 3936 lines = 99.67% (minimum 85%), 51 files under lib/, 7 excluded
== integration tests on the Linux target
00:03 +2: All tests passed!
PASS
```
Exit code 0. The Linux integration tests are part of this script and passed.

Other commands:
- `flutter test test/data/format/draft_sheets_test.dart`: "+9: All tests passed!".
- `python3 -I tools/gate.py M2`: DATA-04 is now proven by `test/data/format/draft_sheets_test.dart`. The output ends "16 requirements, 1 not proven" (PLAT-07, which was not my task), exit 1.

### Worktree
- Path: `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_4e663f6c-1bd-2`
- Branch: `worktree-wf_4e663f6c-1bd-2`
- Started from `240d131`; ended on `b5ffa93`, after two commits (`a945380` and `b5ffa93`). No amend.
- `git status --short`: empty.

### Files
- **New:** `tools/content/generate.py`, `tools/content/tests/test_generate.py` (54 tests), `test/data/format/draft_sheets_test.dart`.
- **Changed:**
  - `tools/check.sh`: one new step, "checklist files", after the sheet checks and before the gates, packages, analysis and tests.
  - `.gitignore`: two lines, not one: a comment and `/assets/checklists/`.
  - `docs/step-7/checklist-format.md`: details below.
- **Unchanged:** `sheet.py`, `lib/data/format/**`, the JSON Schema, `docs/content/**`, `pubspec.yaml`. `tools/content/mutation.py` was not run.

### What was built
1. **`generate.py`** (standard library only). It loads `sheet.py` by path through importlib and uses its parser and helpers.
   - **Commands:** `sheet <in.md> <out.json>` or `folder <dir> <outdir>`, with `[--sealed-only] [--questions F]`.
   - **What it refuses:** a sheet that `sheet.py check` refuses. A "not checked" line is not a refusal.
   - **State:** "draft" when the sheet has no `## Validation`. "sealed" carries the fingerprint and date.
   - **Seal checks:** `check_seal` recomputes the fingerprint and compares the fingerprint and date with the last line of `VALIDATIONS.md`. `check_versions` compares the versions of the file it is about to write with `L<n>=` / `sheet=`.
   - **Output:** `json.dumps(indent=2, ensure_ascii=False) + "\n"`, with keys in the order of `format_encoder.dart`. A refused sheet gets no file, and the message is `<sheet>:<line>: refused: <reason>`.
2. **The `check.sh` step:** `python3 -I -B tools/content/generate.py folder docs/content assets/checklists`. It empties `*.json` first, tries every sheet, and fails if one is refused.
3. **`draft_sheets_test.dart`:**
   - It requires one file in `assets/checklists/` per sheet of `docs/content`, and no other file.
   - Each file is decoded as shipped and its state is compared with the state of the sheet ("draft" today). The bytes after re-encoding must be the same.
   - Model files go through `decodeModelFileText` with the generated cell types and texts files. While `cell-types.md` is absent, the test uses `decodeModelFileAlone` plus a check of the application texts only, and prints that it did. That check runs the real `checkModelReferences` against an empty cell types file and keeps only the `textMissingAcross` errors. It has its own test.
   - When the cell types file exists, `checkCellTypesReferences` is run too.
   - The invented fixtures are generated into a temporary folder with `Process.run`:
     - the cell types, texts and small sealable sheets;
     - a sealed copy, sealed with `sheet.py seal`;
     - `sample-unit.md` as it stands: the test asserts the generator's two messages, for Shown on the diver column C3 and for W3 having no column;
     - an edited copy, decoded through the one entry point.
4. **DATA-04:** the test quotes the sentence. On the Sidewinder file it checks:
   - every value with a decided type carries its type and unit;
   - the battery value is in V;
   - a value in bar is a number;
   - every decided number of a limit is read as an exact decimal, equal to the string in the file.

   It prints what stays open: the units of V1, V4 and V17 (Q9) and of V2 (Q7); V15 (Q19); V16 (Q19); the values of R35 and R37 (Q22); and the types of the W1 columns, which belong to the missing cell types sheet.

   **Please judge this one:** the PO2 and millivolt examples of DATA-04 itself are exactly what the draft leaves open today.

### Evidence that each piece is tested
- **Python:** each fault was made in a copy of `generate.py` outside the worktree and run with `GENERATE_UNDER_TEST`. All 78 faults made the tests fail. Some of the tests that failed:

  | Fault | Test that failed |
  |---|---|
  | no refusal of Shown on a diver part | `Refusals.test_shown_on_a_part_filled_by_the_diver`, `test_the_sample_unit_as_it_stands` |
  | no questions from Source and Place | `RealSheets.test_every_real_sheet`, `UnitSheet.test_other_rows` |
  | no fingerprint check | `Sealed.test_the_seal_is_checked_when_a_file_is_written` |
  | no versions check | `Sealed.test_versions_are_checked_when_a_file_is_written` |
  | `--sealed-only` ignored | `test_sealed_only_on_the_command_line`, `test_sealed_only_refuses_a_draft` |
  | stale files kept | `FolderMode.test_one_file_per_sheet_and_the_stale_ones_removed` |
  | the "at or below" word swapped | `UnitSheet.test_placeholders_roles_and_durations_per_role` |
  | the manual reference dropped | `UnitSheet.test_step_with_values_limits_rules_and_durations` |
  | app text placeholders not sorted | `Placeholders.test_the_placeholders_of_a_text_sorted_by_name` |

  Every refusal, every entry of WORDS, ROLES, TYPES, FILLED, QUANTITIES and CELL_KINDS, and every boolean (tolerance, keep going, required) was faulted the same way. The fault scripts are `/tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/63c04285-a8f0-4056-97cf-34125324bddc/scratchpad/faults.py` and `/tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/63c04285-a8f0-4056-97cf-34125324bddc/scratchpad/dartfaults.py`.
- **Dart:**
  - Swapping `number` and `unit` in the order of a limit: the sidewinder round trip failed with `Expected: ..."unit": "V"... Actual: ..."number": "...`.
  - Placeholders not prefixed: the decoder reported `{V4} is not a placeholder ... (badPlaceholder)`.
  - Five faults on the forms that only the fixtures have (tolerance key order, tolerance rule order, "none" limit order, unsorted placeholders, a decimal read as a float) each failed "the sample unit, without what the decoder refuses...".
  - Removing the `textMissingAcross` filter, in a temporary test copy that I deleted, failed 3 tests.
- **Every refusal of the generator was seen accepted by `sheet.py check` and refused by the Dart decoder** while I wrote it, the sheet-name refusal included (`$.sheet.file: "Sample_sealable.md" is not the name of a content sheet (badForm)`).

### Decisions taken
- **File names:** `<sheet stem>.json` in `assets/checklists/`. A sheet name is unique in its folder and is the file's `sheet.file`, so a file is traced to its sheet by its name.
- **Generated files are not committed.** This is the main session's D27; it still has to be recorded in `decisions.md`.
- **MANUAL origin reference:** written `Mn, <Page of the Quote>`, for example `M2, PDF page 24`.
- **Where the sheet grammar is finer than the format** (no real sheet has these):
  - a Formula with one `? (Qn)` identifier becomes a whole undecided formula;
  - a tolerance with one unit `? (Qn)` gets an undecided unit;
  - a question named twice is written once.
- **Missing cell types file:** handled with an empty `CellTypesFile` plus the real `checkModelReferences`, filtered to `textMissingAcross`. I added no function to lib.
- **Test fixture edits:** the sample unit is made "workable" by edits in a temporary copy, never in the fixture. These edits also add the forms no other sheet has, so that the Dart round trip holds their key order.
- **`GENERATE_UNDER_TEST`:** an environment variable in both test files, like `SHEET_UNDER_TEST`, to run a faulty copy of the generator.

### Changes to the specification (`checklist-format.md`)
- A new section "The generator": the commands, where the files go and why, the canonical text, the state of the sheet, the choices above, and what it refuses.
- The three checks are now marked: 1 built (`check_seal`, and the files are regenerated at every run); 2 built and wired to nothing (`--sealed-only`, for M12); 3 built (`check_versions`).
- The "next wave" and "not built yet" mentions are updated.
- The two lists at the end are not touched.

### Refusals the decoder makes and no sheet check makes
Besides the two known cases (a limit in another unit, Shown on a diver part), the generator now refuses the following. Each was found and confirmed as described above. They are the main session's agenda with FORMAT.md:
- a duration of zero, a divisor of zero, or a default duration that is not a number above zero in s or min;
- a decimal longer than 40 characters, or whose digits do not fit in 64 bits, and whole numbers that do not fit in 64 bits;
- in Cells allowed, a number of cells below 1, or the same number written twice; a placeholder for cell 0, or for a cell beyond the largest allowed;
- a model Id of `cell-types` or `app-texts`, and a sheet file name outside `[a-z0-9-]+.md`;
- strings with control or direction characters, or that show nothing. This applies to names, What and Placeholder lines, printed words and references;
- a numeric limit on a choice, text or date value;
- a Hardware sub-line under a Limit that judges no value;
- Holds of a choice or a battery; required/optional on a part filled by the application or printed; a diver part without required/optional; Holds, Formula or Shown on a printed column;
- a worksheet with no column, or a definition with no part;
- an app-text placeholder name that is not small letters, digits and `_`.

The first real `cell-types.md` will meet these refusals.

### Point 5: what the real drafts need from the format
The real drafts force no change. The five known cases are all carried today (lines of `assets/checklists/sidewinder.json`):
- **Revision: none printed:** `"revision": "nonePrinted"` (line 39).
- **Duration: default:** R37 has `{"default": true, "keepGoing": true, sources...}` (line 771). The number is checked only once the cell types file exists.
- **Shows: TX10, TX11 on W1:** `"shows": ["app-texts.TX10", "app-texts.TX11"]` (lines 59–60).
- **The two depth fields:** V1 and V4 have `"unit": {"undecided": "sidewinder.Q9"}`.
- **The linearity worksheet:** `"definition": "cell-types.WD1"` with parts `cell-types.WP1` to `WP4` (lines 57–89).

### What the real drafts say that the generated files do not carry
This follows the specification's list:
- source File, Address, SHA-256 and Transcription; the Quote blocks M1 to M10;
- Source status, Printed, Why and Place, except the `? (Qn)` of Source and Place, which go to the row's questions;
- the N items, except their `Kept ? (Qn)`, which go to the model's questions;
- the question texts, quotes and Waits for; the Arnaud: and History: lines;
- the origins of texts, labels, names, roles and ticks;
- the `Questions` lines of `app-texts.md` (TX1, TX7, TX16, TX18, TX19) and its Shown lines.

Not carried by the generator, and in no real draft today: a `? (Qn)` inside a Why line.

### Line `pubspec.yaml` needs (main session, at the merge)
Under `flutter: assets:`, beside the schema:
```
    - assets/checklists/
```
I checked this in a scratch project. When the folder is absent:
- `flutter test` passes;
- `flutter analyze` warns `asset_directory_does_not_exist`, which is fatal in `check.sh`;
- `flutter build` fails, from the Flutter documentation, not run.

The generation step comes before the analysis in `check.sh`, so `check.sh` passes. A fresh checkout must run `check.sh`, or the generator, before an analysis or a build. The specification says so.

### Not done
- `mutation.py` was not run.
- `decisions.md` (D27), `gates.md` (unchanged: the test name is `draft_sheets_test.dart`) and HANDOFF are not touched.
- The `pubspec.yaml` line, as above.
- No device or Android build was started.

### Questions for Arnaud
none
