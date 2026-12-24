# Texts wave, the assembly: check:implementer

Saved by the main session on 2026-12-24 from the result of the run wf_d5db4eeb-38a, whole. end_commit: 4f6e962. final_check_exit: 0. stopped: False.

---

The tools now follow the assembled sheet. tools/check.sh exits 0 on my last commit 4f6e962 with a clean tree. assets/checklists/app-texts.json is byte for byte what it was at 52f52bc (cmp exit 0). Emptying the list broke no test, so no existing test or tool line had to change.

START CHECKS
- Worktree: /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_d5db4eeb-38a-1, branch texts-assembly, HEAD 5dd9440, status empty.
- "git merge-base --is-ancestor main HEAD" exited 1. Cause: local main is b8049bc, one handoff commit after 52f52bc (it changes docs/HANDOFF.md and tools/workflows/texts-wave-assembly.js). This branch starts at 52f52bc, as the task says, so I went on.

(1) THE LIST: tools/content/tests/app_texts_keys_without_block.txt
- The 666 keys are removed; only the comment header is left.
- The header's sentence about "until that assembly" now reads: "The assembly of the wave of the texts (the part "## Interface texts", TX20 to TX685) gave every key its block and left no key here. From now on, a round that adds a key to app_en.arb adds its block to the sheet in that same round, never a line here."
- The first three header lines and the line "Lines that start with "#" ..." are unchanged.

(2) THE FIRST tools/check.sh (on the emptied list, before any other change)
- It failed nothing. Exit 0, in 683 s.
- Content suite: "Ran 485 tests in 11.261s OK". This includes the tie test, which now passes on the real sheet with 682 keys, an empty list and no known difference.
- sheet.py check: the same info lines the assembler listed (check 17 for Q2, Q3, Q4, Q11, Q14, Q24 of app-texts; check 36 for Q2 of cell-types; check 12 for M1 to M10 and check 17 for Q9 of sidewinder). No failure.
- Unit and widget tests: "06:43 +8569 ~1: All tests passed!". Linux integration: "02:49 +10: All tests passed!". Then "PASS", exit 0.

(3) LINES CHANGED BECAUSE OF THE OLD STATE
- None: no count, size, list or reading copy held the old state. No assertion and no other test was touched.
- app-texts.json: I generated it from "git show 52f52bc:docs/content/app-texts.md" in my scratch folder and from the current sheet. "cmp" exited 0 and both have sha256 1ffa7f86…51b2, 3277 bytes. The generator is the same at both commits (diff 52f52bc..5dd9440 touches only the sheet and its view).
- After each check.sh, cmp of assets/checklists/app-texts.json against the 52f52bc copy also exited 0. No kept file, schema or format version moved.

(4) THE NEW TEST: test/l10n/draft_mark_test.dart (Apache header; dart format and flutter analyze clean; 9 tests, "All tests passed!")
- Rule: the "@key" description in lib/l10n/app_en.arb begins with the draft mark (regex ^Draft, not validated by Arnaud[.:]) EXACTLY WHEN the block of that key has no "ok" on its "Arnaud:" line.
- Exact form of the mark: 681 of the 682 English descriptions start with "Draft, not validated by Arnaud", followed by "." or ":" (counted by script over app_en.arb).
- What counts as an "ok": "ok (<date>)" or "ok (chat, <date>)". That is the form in docs/content/FORMAT.md ("The `Arnaud:` line and `History:`") and in sheet.py `accepted` and check 37. A line with anything else leaves the text a draft.
- How it reads the sheet: it parses docs/content/app-texts.md itself, the parts "## Texts" and "## Interface texts", and needs exactly one block per key. Today all 685 Text blocks have an empty "Arnaud:" line, so every key except the exempt one must carry the mark, and does.
- The exempt key, one today: applicationName. Its description has never carried the mark: "The name of the application, the same in every language (REQUIREMENTS.md, "Name" …)". Its text is the name REQUIREMENTS.md line 33 gives ("the application is called "Universal CCR Checklist""), not an agent's draft. The test holds that this key has no mark and that its block TX20 takes its text from REQUIREMENTS.md ("Origin: REQ"). It also holds that every exempt key exists in app_en.arb.
- Its comment says what happens at his first "ok": the test fails for that key until its description in app_en.arb loses the mark, so the copied "ok" and the description without its mark go in the same commit. A block whose "ok" is moved to a "History:" line becomes a draft again and takes the mark back in that commit. Only English is read; the other languages wait for their own validation (D115 (c) (5)).
- An invented test fixture (a small sheet and ARB) shows the check can fail in each case: no "ok" without mark, "ok" with mark, the chat form of "ok", a line that is not an "ok", a key with no block or with two blocks, and an exempt key with a mark or with a text not taken from REQUIREMENTS.md.
- No requirement number is proven here. The test proves the review's S3 (prep-review.md) and D122 (f).

TIMES
- Content tests: 485 tests in 11.3 s (first run) and 11.1 s (last run).
- Whole tools/check.sh: 683 s on the first run (new worktree, packages fetched), 561 s on the last.

tools/check.sh ON MY LAST COMMIT 4f6e962
- Content suite "Ran 485 tests in 11.087s OK". Unit and widget tests "06:41 +8578 ~1: All tests passed!" (8569 plus the 9 new ones).
- Last lines: "01:51 +10: All tests passed!", "PASS", "exit 0".

COMMITS (on texts-assembly)
- baabec5 "Empty the list of the keys without a block: …"
- 4f6e962 "A test that the draft mark of each English text follows the Arnaud line of its block …"

git status --short: empty.

GIT_OPTIONAL_LOCKS=0 git diff --stat 52f52bc HEAD | tail -5:
 docs/content/app-texts.md                          | 5214 +++++++++++++++++++-
 docs/step-7/views/app-texts.view.md                |  669 ++-
 test/l10n/draft_mark_test.dart                     |  260 +
 .../content/tests/app_texts_keys_without_block.txt |  672 +--
 4 files changed, 6144 insertions(+), 671 deletions(-)

The scratch folder /home/arnaud/.claude/jobs/1e84495a/tmp/texts-assembly-impl is deleted.

WHAT I DID NOT DO
- I did not edit docs/content/*.md, a fragment, an ARB file, tools/check.sh or the tie test.
- I did not merge, push or amend, and started no device and no Android build.
- The tie test's docstring still says "The assembly of the wave empties that list." It is still true, so I left it.
- To note for the main session: test/ui/run/parts/m6_run_row_parts_test.dart (around line 140) requires the draft mark on the "parts" keys in all five languages. When Arnaud writes an "ok" on one of those blocks, that test must change in the same commit as the description, or it will fail.

Questions for Arnaud: none.
