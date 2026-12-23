# Texts wave, Task 0: report of the implementer

Saved by the main session on 2026-12-23 from the result of the run wf_d48481fa-6e6, whole. Branch `worktree-wf_d48481fa-6e6-1`, last commit `4423bdf`.

## The first check, on the untouched checkout

The first run was on the untouched checkout at 4c36313: "timeout 3000 tools/check.sh" exited 1 and stopped at the content sheets step:
  stale reading copy: docs/step-7/views/app-texts.view.md
  stale reading copy: docs/step-7/views/cell-types.view.md
  FAIL: test "$sheets_ok" = 0
The 441 content tests passed (OK). The only failure was two stale reading copies. Arnaud's answers in the general list (3043f2b) made Q27 of app-texts.md answered through U14 and Q1 of cell-types.md answered through F14, but the views were never regenerated. Running sheet.py view rewrote both. A second whole run with those two regenerated copies exited 0 (PASS: 7990 Flutter tests, then the integration tests). So, apart from the two views, main is green after this morning's merge.

---

Task 0 of the texts wave is done: letters (a) to (h) are all in, and the whole check passes on my last commit (4423bdf, exit 0, clean tree). One thing you should know first: main itself was failing at the start, and I committed a fix for that.

WHAT THE CODE OR THE FILES PROVED FALSE, FIRST
1. Main was not green. The first tools/check.sh on 4c36313 exited 1 on two stale reading copies (app-texts.view.md and cell-types.view.md). Cause: Arnaud's answers in the general list made Q27 (app-texts) and Q1 (cell-types) answered, and the views were not regenerated. I regenerated both with sheet.py view and committed them in cd07574. cell-types.view.md is not one of my files; I committed it anyway because the whole check cannot pass without it. It is generated output, not hand-edited.
2. The map's numbers do not fit D115 (c) (2). Map section 5 counts 636 new blocks, TX20 to TX655, with T8 at 97 blocks. That count lets TX7 cover two keys. With one block per key (D115 (c) (2) and this brief), historyOutcomeAborted needs its own block. So it is 637 new blocks, TX20 to TX656, and T8 has 98. The keys list file I wrote holds 637 keys. The main session should correct the drafters' ranges.
Every other sentence I relied on held in the code:
- 653 keys in app_en.arb.
- 17 plural texts.
- Check 3 reads every brace group as a placeholder.
- The generator writes app-texts.json in app_texts_file.
- FORMAT.md lines 18 and 37 say what the brief says.
- The 16 key pairs: each text matches the ARB except TX1/disclaimerText, and each key is used where the block's Shown says. TX14/closingAbortAction is in run_closing_menu.dart, TX18/closingAbortConfirm in abort_dialog.dart, TX7/closingAbortedOutcome in confirmation_screen.dart and closing_texts.dart.

THE WHOLE CHECK
- First run (4c36313, untouched): exit 1.
  stale reading copy: docs/step-7/views/app-texts.view.md
  stale reading copy: docs/step-7/views/cell-types.view.md
  FAIL: test "$sheets_ok" = 0
  The 441 content tests passed.
- Second run, with those two copies regenerated: PASS, exit 0.
- Last commit (4423bdf): exit 0. Last lines: "01:51 +10: All tests passed!" then "PASS". Content tests: "Ran 477 tests ... OK". Flutter: "+7990 ~1: All tests passed!". Integration tests on Linux: "+10: All tests passed!" (check.sh runs them).

WORKTREE, BRANCH, COMMITS
- Worktree: /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_d48481fa-6e6-1
- Branch: worktree-wf_d48481fa-6e6-1. I did NOT run "git checkout -b app-texts-task-0": my agent rules allow only status, diff, log, show, rev-parse, branch --show-current, merge-base, add and commit. Please create the branch name you want from 4423bdf.
- Started from 4c36313. Commits:
  - cd07574: the two views regenerated.
  - 62d502d: sheet.py, generate.py, the 16 Key lines, the view.
  - 861ae0a: the tests and the fixture.
  - d74e797: the tie test and the list of keys without a block.
  - 4423bdf: FORMAT.md and checklist-format.md.
- git status --short: empty.

GIT_OPTIONAL_LOCKS=0 git diff --stat 4c36313 HEAD
 docs/content/FORMAT.md                             |  47 +-
 docs/content/app-texts.md                          |  16 +
 docs/step-7/checklist-format.md                    |   1 +
 docs/step-7/views/app-texts.view.md                |  58 +-
 docs/step-7/views/cell-types.view.md               |  21 +-
 tools/content/generate.py                          |   5 +-
 tools/content/sheet.py                             | 198 ++++++-
 .../content/tests/app_texts_keys_without_block.txt | 642 +++++++++++++++++++++
 tools/content/tests/fixtures/app-texts.md          |  20 +-
 tools/content/tests/test_app_texts_tie.py          | 159 +++++
 tools/content/tests/test_generate.py               |  60 +-
 tools/content/tests/test_sheet.py                  |  86 +++
 12 files changed, 1238 insertions(+), 75 deletions(-)

APP-TEXTS.JSON
"cmp assets/checklists/app-texts.json <scratch>/app-texts.start.json" gives exit 0. The start copy was taken after the second run at 4c36313 (sha256 1ffa7f86...51b2); the compared file is the one the final check generated. No Dart file, ARB file, kept file, schema version or format version moved.

THE DIFF OF THE SHEET
"GIT_OPTIONAL_LOCKS=0 git diff 4c36313 HEAD -- docs/content/app-texts.md" holds only 16 added "- Key:" lines. No text, Shown, Arnaud, History or question line changed, and no heading was added (the new part is optional while empty).

THE LETTERS
(a) Done in 62d502d. sheet.py has a heading "## Interface texts" between "## Texts" and "## Questions for Arnaud", with the order head, txpart, (itpart), qpart, (validation). Text blocks keep the same form and the same TX numbering, so check 7 and Last numbers count both parts. generate.py carries only s.texts('txpart'). Tests in test_generate.py, class InterfaceTexts:
- on the fixture, the part and the Key lines are not carried: the bytes are equal to the sheet with the part removed and its Key lines stripped;
- a camelCase plural placeholder is not refused in the part, while the same name in "## Texts" is still refused;
- on the real sheet, the file holds exactly the blocks of "## Texts", and stripping the Key lines gives the same bytes.
The existing exact JSON test of the fixture still passes with the new part in the fixture.
(b) Done in 62d502d, tested in 861ae0a. "Key" is the first line of a Text block, grammar [a-z][A-Za-z0-9_]*. It is required in the new part (3.required), optional in "## Texts", named once in the sheet (new failure 6.key-twice), and must be a key of lib/l10n/app_en.arb read from the root (new failure 9.key; "not checked" when the file cannot be read).
(c) Done. A text of the new part is read as an ICU message: plain text, {name}, and plural, select or selectordinal with an "other" form, no form twice, and an apostrophe as a plain character. Its arguments at any depth are its placeholders. A text that cannot be read fails the new 4.message. "## Texts" is unchanged, and a TestParts case holds that.
(d) Done. A Shows on a unit row or a worksheet definition that names a block of the new part fails the new 9.interface-text. There are TestParts cases for both the unit sheet and cell-types.
(e) Done. The view has one table per part ("None." when a part is empty), a Key column, and one line per plural or select form ("{count} other: ..."). Tests: test_D115_the_reading_copy_shows_both_parts_... and test_D115_..._empty. docs/step-7/views/app-texts.view.md is regenerated in 62d502d.
(f) Done in d74e797: tools/content/tests/test_app_texts_tie.py runs in under 1 s without Flutter.
- TheTie checks three things: each block with a Key has the ARB English text character for character and the ARB placeholders (KNOWN_DIFFERENCES = {disclaimerText: TX1}, reason D115 (c) (4), and an entry that no longer differs fails); every ARB key has exactly one block or is listed in app_texts_keys_without_block.txt, never both; every ARB text parses as a message whose arguments are its declared placeholders (all 653 do).
- TheTieFails reruns the tie on changed copies, one per kind of difference: a text differing by one character, a known difference that no longer differs, a difference that is not known, differing placeholders, a listed key that has a block, a key without a block that is not listed, and a listed key that the ARB does not have.
- tools/check.sh needed no new line: unittest discover already runs the new file.
(g) Done in 62d502d. Key lines added to 16 blocks: TX1 disclaimerText, TX2 disclaimerDoNotShowAgain, TX3 disclaimerAccept, TX4 closingQuestion, TX5 closingBubbleCheck, TX6 closingKnowYourPo2, TX7 closingAbortedOutcome, TX8 homeDraftNotice, TX9 translationNotice, TX13 brokenPartMessage, TX14 closingAbortAction, TX15 closingAbortTitle, TX16 closingAbortLine, TX17 closingAbortReason, TX18 closingAbortConfirm, TX19 closingAbortBack. TX10 to TX12 have none. historyOutcomeAborted stays in the list for a block of its own.
(h) Done in 4423bdf. FORMAT.md now has:
- a paragraph "After decision D115 (c), still version 3" (the sheets stay Format: 3);
- the table of sheets, and lib/l10n/app_en.arb in the files read from the root (line 37);
- the view;
- a new section "The two parts" under "The application texts sheet", with an example;
- checks 3, 4, 6 and 9, with the new parts;
- the key table: Key, Text and Placeholder.
checklist-format.md, "The generator", has a bullet saying the part and the Key lines are not carried. Every new failure has its TestParts case; test_every_part_has_a_case passes.

PLANTED FAULTS
All in one copy under the scratch folder, deleted at the end. In that copy, 5 errors were the baseline: sidewinder.md's File lines point into input_data, which I did not copy because the rules forbid writing into any input_data/. Those 5 errors are left out below.
1. The generator carries all Text blocks: CellTypesAndTexts.test_app_texts, InterfaceTexts.test_the_part_and_the_key_lines_are_not_carried and InterfaceTexts.test_a_name_that_the_file_refuses_is_not_refused_in_the_part fail, and RealSheets errors on app-texts.
2. A Key named twice (TX18 given closingAbortAction): check prints "app-texts.md:163: check 6.key-twice [TX18]: the key closingAbortAction is already named by TX14". TheTie (text and completeness), RealSheets and InterfaceTexts (real sheet) fail.
3. A Key not in the ARB (TX19 given closingAbortBackX): "check 9.key [TX19]: lib/l10n/app_en.arb has no key closingAbortBackX". The tie tests and RealSheets fail.
4. A block of the new part without a Key:
   - on the real sheet: "check 3.required [TX20]: required key "Key" is missing in the part "## Interface texts"", and RealSheets and InterfaceTexts error;
   - with that rule removed from sheet.py: TestParts test_case_269_D115_3_required fails.
5. A Text one character off (TX19 "Back to the checklist."): the checker passes; TheTie.test_the_text_of_each_block_is_the_english_text_of_its_key fails, plus the TheTieFails tests that copy the real files.
6. A Shows naming a block of the new part:
   - sidewinder.md "Shows: TX10, TX20" with TX20 in the new part: "check 9.interface-text [W1]: TX20 is a text of the part "## Interface texts" ...", and RealSheets fails;
   - with that check removed from sheet.py: test_case_285 and test_case_286 (D115_9_interface_text) fail.
7. A plural whose argument has no Placeholder line:
   - on the real sheet: "check 3.placeholder-missing [TX20]: no "Placeholder {count}" line", and TheTie fails on placeholders;
   - with sheet.py reading the part brace by brace: 20 tests of test_sheet.py fail, among them the samples and the D115 cases;
   - with the Placeholder line present: no new failure.

THE FORM A DRAFTER MUST GIVE A BLOCK OF THE NEW PART
Plain:
### Text TX<n>
- Key: <key of app_en.arb>
- Text: "<the English text of that key, character for character>"
  - Origin: PROPOSED   (or REQ "..." / ANSWER ..., as in "## Texts")
- Shown: <screen, moment>
- Arnaud:
Plural (the ARB text copied whole; one Placeholder line per argument):
### Text TX<n>
- Key: ageMonths
- Text: "<the ARB text exactly, for example {count, plural, =1{...} other{{count} ...}}>"
  - Origin: PROPOSED
- Shown: <screen, moment>
- Placeholder {count}: <what the application puts there>
- Arnaud:
The part heading "## Interface texts" goes once, after the last block of "## Texts". Questions and History lines go where they go in any block.

HOW THE ASSEMBLY EMPTIES THE LIST
For every block it adds with "Key: k", it deletes the line "k" from tools/content/tests/app_texts_keys_without_block.txt. The test fails for a key both listed and named, and for a key that is neither. At the end only the comment header is left; the file stays, and a later key gets its block in the round that adds it. The assembly also sets Last numbers, and its fragments carry the Key lines. TX1 stays the one known difference until the code round of D115 (c) (4) removes it from KNOWN_DIFFERENCES.

DECISIONS TAKEN
- The new part is optional while empty, like nothing else in the format. This keeps the existing fixtures and the real sheet's diff to Key lines only.
- Key is the first line of a block, so the block names its key before its words.
- A block of the new part without a Key reuses the existing failure 3.required. The new failure names are 4.message, 6.key-twice, 9.key and 9.interface-text.
- An unreadable ARB file gives "not checked", as check 9 does for a missing sheet; seal refuses on it.
- (a) is held by invariant tests ("the sheet without the part and without its Key lines gives the same bytes") rather than by a pinned copy of today's JSON. A pinned copy would fail on every legitimate change Arnaud makes to "## Texts" and force a test-fixture edit each time. The byte-for-byte claim against 4c36313 rests on the cmp above.
- In the reading copy, a plural is shown as the exact text, then one line per form.
- Corrected existing test lines: test_generate.py open_questions now skips Text blocks of the new part. They are not carried, so their questions are not looked for in the file; it was a single condition, and no assertion was weakened.
- The fixture app-texts.md gets Key: applicationName on TX1 and the new part with TX5 (commonTryAgain) and TX6 (ageMonths plural), Last numbers TX6. The keys are real because the checker looks them up; the texts are invented.
- No requirement number is written in the new tests: Task 0 proves no row of requirements-coverage.md, and the tie serves gate 1.

WHAT I DID NOT DO
- No new Text block and no wording.
- No ARB, Dart, French or REQUIREMENTS.md change.
- I did not run tools/content/mutation.py (slow, and not part of check.sh).
- I did not create branch app-texts-task-0 (see above).
- I did not touch checklist-format.md outside "The generator". The table "Text of the application" in its section "Sheet key, where it goes" could get a row "Key | not carried" and a line saying the part "## Interface texts" is not carried; that needs the owner of that section.

QUESTIONS FOR ARNAUD
None.
