# Texts wave, Task 0: review

Saved by the main session on 2026-12-23 from the result of the run wf_d48481fa-6e6, whole. Verdict: merge.

---

FIRST: WHAT THE CODE PROVED FALSE
1. The implementer's report and the tie's own docstring both say the assembly can empty tools/content/tests/app_texts_keys_without_block.txt. It cannot without editing a test. I wrote all 637 missing blocks into a copy of the sheet and emptied the list. The checker passed and TheTie passed, but TheTieFails.test_a_key_without_block_that_is_not_listed failed on `self.assertTrue(left)` ("[] is not true", test_app_texts_tie.py, line 149).
2. Two other tests will break the same way when the code round of D115 (c) (4) makes disclaimerText equal to TX1: test_a_known_difference_that_no_longer_differs and test_a_difference_that_is_not_known (known={}). Both rely on TX1 still differing in the real files. I found this by reading the tests; I did not run it.
3. The brief asked that "a test holds [app-texts.json] against the file generated before your change". The implementer replaced that with invariant tests ("the sheet without the part and without its Key lines gives the same bytes"). No test pins the bytes of 4c36313. My own cmp shows the bytes are the same.
4. The implementer's corrections of the map hold. The map says 636 new blocks (TX20 to TX655); with one block per key it is 637, up to TX656. That is 653 ARB keys minus 16 named today, and the list file holds 637 keys. Main was indeed stale at 4c36313: the old sheet.py regenerates cell-types.view.md as cd07574 has it, not as 4c36313 has it.

VERDICT: merge. None of the "do not merge yet" conditions is met. Point 1 must be corrected before the assembly (S1 below).

WHAT I REVIEWED
- Commits 4c36313..4423bdf of the branch worktree-wf_d48481fa-6e6-1 (cd07574, 62d502d, 861ae0a, d74e797, 4423bdf).
- Checkout: my worktree /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_d48481fa-6e6-7, detached at 4423bdf (rev-parse checked).
- Probes ran in a copy made with git archive under /home/arnaud/.claude/jobs/1e84495a/tmp/rv-app-texts-task-0. The copy is deleted; only check.log is left there.

TOOLS/CHECK.SH (run once in the foreground, timeout 3000)
- git status --short before: empty. After: empty.
- Exit code: 0.
- Last lines: "02:47 +10: All tests passed!" then "PASS".
- Content tests: "Ran 477 tests in 9.784s OK". Flutter: "+7990 ~1: All tests passed!". Integration tests on Linux: "+10: All tests passed!".
- Log: /home/arnaud/.claude/jobs/1e84495a/tmp/rv-app-texts-task-0/check.log.

GENERATED FILES, BYTE FOR BYTE
- I generated the files with the 4c36313 tools on the 4c36313 sheets, and with the 4423bdf tools on the 4423bdf sheets. cmp found app-texts.json, cell-types.json and sidewinder.json identical, and identical to the files tools/check.sh wrote.
- app-texts.json sha256: 1ffa7f8604ebe9f3c538a6dabfc4a0d93e9b2971d3d32e2e9e846fb60ebd51b2, as the implementer said.
- With all 637 blocks added to the new part, app-texts.json is still identical to the 4c36313 file.
- The diff stat names only docs/content, docs/step-7 (checklist-format.md, two views) and tools/content. No file of lib/, test/, integration_test/, android/ or assets/ changed. No kept file, schema version or format version moved; FORMAT.md still says Format 3.
- "git diff 4c36313 4423bdf -- docs/content/app-texts.md", read line by line: only 16 added "- Key:" lines, on TX1 to TX9 and TX13 to TX19. No "Arnaud:" line, "History:" line, text, "Shown" line or question block changed. No heading was added.

MUST BE CORRECTED BEFORE THE MERGE
None.

SHOULD BE CORRECTED (LATER)
S1. Do this before the assembly. tools/content/tests/test_app_texts_tie.py, TheTieFails, is built on the transient state of the real files:
- test_a_key_without_block_that_is_not_listed (line 149) fails once the list is empty, which is the planned end state.
- test_a_known_difference_that_no_longer_differs and test_a_difference_that_is_not_known fail once TX1 equals disclaimerText.
- test_a_text_that_differs_by_one_character and test_placeholders_that_differ depend on TX17 and TX19 keeping today's words.
Correction: run TheTieFails on a small invented sheet, ARB and list written in a temporary folder (one known difference, one listed key, one keyed block), not on copies of the real files. Otherwise the assembly or the code round has to edit the tie's own tests.

S2. Nothing pins the bytes of app-texts.json, as the brief asked (see point 3 above). The invariant tests catch the realistic regressions: I checked by reading them, and the implementer's fault 1 (the generator carrying all Text blocks) was caught. Correction: add a sha256 of the generated real file at 4c36313 to InterfaceTexts, with a comment saying that a legitimate change to "## Texts" updates it. Or record in decisions.md that this deviation is accepted.

S3. Three FORMAT.md sentences the checker does not hold or holds otherwise:
- "A block never moves from one part to the other." The checker cannot hold this. Reword it as a rule for writers (who may move what) or remove it.
- The view rule says "each form of a plural or a select is on a line of its own". forms() in sheet.py view splits only the top-level choices: a plural nested inside a form is not split. No ARB text nests one today.
- The tie is said to hold "its placeholders are those of the key". It compares the Placeholder lines with the ARB declaration. That is enough only because check 3 ties the lines to the arguments of the text. Worth one sentence.

S4. The fixture cases in test_sheet.py name real ARB keys (commonTryAgain, ageMonths, applicationName), because the checker looks keys up in lib/l10n/app_en.arb. A later code round that renames one of these keys breaks unrelated fixture tests. test_D115_a_key_of_app_en_arb_is_not_checked_without_the_file also expects exactly 3 notes. Correction: let Sheet take the ARB path (or root) in the tests and point the fixtures at an invented ARB under tools/content/tests/fixtures.

S5. The sheet's checks now depend on the code:
- Removing or renaming an ARB key that a block names makes check 9.key fail.
- So `generate.py folder` refuses app-texts.md, and the "checklist files" step of tools/check.sh fails, as do RealSheets, InterfaceTexts and the test_real_sheet_numbers tests (fault F5).
This is intended (it forces the block to change), but checklist-format.md and the briefs of later code rounds should say so: the shipped file of the texts cannot be generated until the sheet follows the ARB.

S6. docs/step-7/checklist-format.md, "Sheet key, where it goes", table "Text of the application": it has no row "Key | not carried". The implementer flagged this too.

PROBES, CASE BY CASE
All on a copy of the real app-texts.md, block TX20 in "## Interface texts", Last numbers raised.
- Plain text: exit 0.
- "Cell {position} · {type}" with both Placeholder lines: 0. With one missing: 3.placeholder-missing.
- Plural with one argument and its Placeholder line: 0. Without the Placeholder line: 3.placeholder-missing.
- Plural with two arguments ({count} and a nested {name}): 0. One Placeholder missing: 3.placeholder-missing {name}.
- Select with an "other" form: 0. Without "other": 4.message.
- Apostrophe and "#" inside a plural: 0.
- Unbalanced "}": 4.message.
- Key missing: 3.required. Key twice in the new part: 6.key-twice. Key also named in "## Texts" (closingAbortBack): 6.key-twice.
- Key unknown: 9.key. "@commonTryAgain": 4.grammar.
- Numbers with a hole (TX21, no TX20): 7.not-every-number. Last numbers not raised: 7.not-every-number.
- Part placed before "## Texts", after "## Questions", or twice: 3.parts. Part present but empty: 0.
- An ICU plural in a block of "## Texts" (TX19): refused, 3.placeholder-missing ({1 month}, {count}). A camelCase placeholder in "## Texts": 3.placeholder-missing.
- Shows naming a block of the new part: sidewinder.md "Shows: TX10, TX20" gives 9.interface-text [W1]; cell-types.md "Shows: TX20, TX11" gives 9.interface-text [WD1]; an unknown TX21 gives 9.missing.
- Every one of the 637 listed keys written as a block, its Text copied from the ARB, with its Placeholder lines and Origin PROPOSED:
  - the checker passes;
  - the view writes, with ageMonths shown as "{count} =1: 1 month" and "{count} other: {count} months";
  - app-texts.json is unchanged;
  - the tie passes except S1.
  So the format can hold every text of app_en.arb, including the 17 plurals, "…", "·", "—", the apostrophes and the inner double quotes.
- Letter (g) checked in the code: each of the 16 keys is used in the file the block's Shown names (disclaimer_screen.dart; confirmation_screen.dart and complete_button.dart; completed_screen.dart; closing_texts.dart; draft_notice.dart; settings_screen.dart and home_screen.dart; start_up.dart; run_closing_menu.dart; abort_dialog.dart).
  - The 15 keys other than disclaimerText equal their block's text.
  - TX7's text is also historyOutcomeAborted's (left listed), and TX14/TX18 and TX19 also match other keys (closingCancelBack, closingTimersBack), which correctly get blocks of their own.
  - No ARB text equals TX10, TX11 or TX12.

MY FAULTS AND WHAT CAUGHT EACH
- F1, an ARB text changed by one character (closingAbortBack "...checklisT"): TheTie text test fails on TX19; the checker passes.
- F2, an ARB text given a trailing space: the TheTie text test fails.
- F3, an ARB text given a non-breaking space: the TheTie text test fails.
- F4a, a placeholder renamed in the ARB text and its metadata (homeCellLine, with the 637 blocks in): the TheTie text test fails on TX61.
- F4b, a placeholder renamed in the ARB metadata only: TheTie test_each_english_text_is_a_message_whose_arguments_are_its_placeholders and the text test fail.
- F4c, a placeholder renamed in the block's Text and Placeholder line: the checker passes; the TheTie text test fails.
- F5, a key removed from app_en.arb (closingAbortBack): check 9.key [TX19]; the TheTie text test fails; RealSheets, InterfaceTexts and the test_real_sheet_numbers tests error, because generation is refused.
- F6, blocks added and their keys left in the list: TheTie completeness test fails ("keys ... that a block names: remove them from the list"). All listed but one key not named: the completeness test fails.
- F7, the TX1 known difference made equal (ARB side): the TheTie text test fails with "TX1 and disclaimerText no longer differ: remove disclaimerText from KNOWN_DIFFERENCES".
- Every fault was caught. In each faulted run, the TheTieFails tests that copy the real files also fail, as expected.

TIME OF THE NEW TESTS
- test_app_texts_tie.py: 0.14 s on today's files, 0.40 s with 653 blocks.
- The whole content suite: 9.8 s for 477 tests.
- The view of the full sheet: 0.08 s. Generating it: 0.13 s.

FORMAT.MD READ AS A DRAFTER
A block can be written from FORMAT.md alone: "The two parts" gives the Key line, its place (first), the ICU rule, one Placeholder per argument, the character-for-character rule and the list file. Two things are not in FORMAT.md and belong in the drafters' brief: the fixed list of screen names that begins each Shown (D115 (c) (7)), and that drafters do not edit the list file (the assembly does). The model block I would give a drafter:

### Text TX<n>
- Key: ageMonths
- Text: "{count, plural, =1{1 month} other{{count} months}}"
  - Origin: PROPOSED
- Shown: <screen from the fixed list>: <where and when, plain statements, references by name, no quotation>
- Placeholder {count}: <what the application puts there, from the code>
- Arnaud:

Rules for it:
- Text: the value of the key in lib/l10n/app_en.arb copied exactly, with its quotes, apostrophes, "…" and spaces.
- Key: always first.
- Placeholder: one line per argument at any depth, named as in the ARB; none for a text without arguments.
- Origin: add REQ or ANSWER origins only when they truly give or ask for the words.
- Never write an "Arnaud:" answer, a "History:" line or a question number.

NOT REVIEWED
- tools/content/mutation.py: not run.
- No device was used, and none is needed: no Dart file changed.
- I read the view only through the probes and the stale check.

QUESTIONS FOR ARNAUD
None.
