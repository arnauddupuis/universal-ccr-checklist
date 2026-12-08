## Summary

I recorded Arnaud's answers to F2, W9 and R13, filed one new question (F25), changed three lines of REQUIREMENTS.md for W9, and updated the reading to match. Everything is in one commit on my worktree branch.

`tools/check.sh` exits 1 on that commit. That was expected: `docs/content/sidewinder.md` and two test files still quote the old sentence of line 37. Nothing else fails.

## Where it is

- **Worktree:** `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_ce89594a-bc4-1`
- **Branch:** `worktree-wf_ce89594a-bc4-1`
- **Commit:** `9853461`, one commit on top of `b1869aa`.
- **Before any change:** `tools/check.sh` exited 0 (it printed PASS).

The documenter persona says "commit nothing", but that rule assumes I have no worktree. I do have one, and CLAUDE.md lets a sub-agent commit on its own worktree branch, so I made this one commit. Every other git command was read-only.

`git diff b1869aa --stat`:
```
 REQUIREMENTS.md                           |  6 +++---
 docs/step-5/requirements-coverage.md      | 10 ++++++----
 docs/step-7/chat-2026-12-07-sidewinder.md | 31 +++++++++++++++++++++++++++++++
 docs/step-7/questions-for-arnaud.md       |  8 ++++++--
 docs/step-7/requirements-reading.json     | 26 ++++++++++++++++++++++----
 docs/step-7/requirements-reading.md       |  8 +++++---
 tools/step5-plan/generate.py              |  3 +++
 7 files changed, 76 insertions(+), 16 deletions(-)
```

## REQUIREMENTS.md: three lines changed

- `wc -l` gives 257 before and after.
- `git diff` shows exactly three changed lines and nothing else.
- A script copied the three sentences from the backticks under W9 in `questions-for-arnaud.md` and checked that each now appears once in the file.

His answer behind all three: "W9. Yes to the 3 of them." and "W9 a. Yes" (chat, 2026-12-07).

**Line 37 (W9 (a)).**
- Before, the end of the line: `...also in Imperial: the Imperial setting only changes depths to feet. PO2 is always in bar, even for people using imperial units.`
- After: `...also in Imperial: the Imperial setting only changes depths to feet and weights to pounds (lb). PO2 is always in bar, even for people using imperial units.`

**Line 207 (W9 (c)).**
- The new sentence is inserted right after `...the millivolts in air first, then the oxygen flush.`
- The sentence: `Two more steps are at their Protec place: the positive check, right after the oxygen flush, and the mouthpiece and mushroom valve check, among the assembly steps.`
- Everything else on the line is unchanged and stays after it, including the four W10 (a) sentences about the KISS ranges.

**Line 208 (W9 (b)).** W9 said line 208, and the file agrees: it is the line "More generally, when a checklist prints a limit but no blank to write the value...". This sentence is added at its end: `The negative and the positive check of the Sidewinder are a tick only: no field is added to record their PO2.`

## The reading of the requirements

It now has 368 rows: 202 same, 4 reworded, 12 corrected, 3 changed, 147 new. `reading.py` printed "OK", stamped the file as `e022b7f153e7`, and rendered `requirements-reading.md`. `generate.py` regenerated the coverage. The NEW table in `generate.py` gained the line `new('MC', 'PRE', 44, 45)`.

**Changed row: PLAT-31.**
- Milestone M4, unchanged.
- Status stays "new". `reading.py` refuses "changed" for a number that was not in the reading of 2026-12-02, and PLAT-31 was not. On 2026-12-05 a "new" row whose sentence changed was handled the same way: it kept "new" and its note said what changed (note: "On 2026-12-05 its label starts with a capital letter").
- Text: "In the first version the Imperial setting only changes depths to feet and weights to pounds (lb)."
- Quote: "the Imperial setting only changes depths to feet and weights to pounds (lb)."
- The note now gives the old words, the new words, W9 (a) and the chat file.

**One row, not one row plus a new row for weights.** The word "only" ties feet and pounds into one statement. If PLAT-31 kept "only changes depths to feet", it would be false today. So the meaning of PLAT-31 itself changed and it stays one row. This also follows the W10 commit: the PLAT-11 and PLAT-30 rows of line 37, and PRE-06 and PRE-29 of lines 208 and 207, keep "same" or "new" with their quotes unchanged.

**New rows** (milestone MC, status new, note "New on 2026-12-07 (his yes to W9 (x) ...)"):
- PRE-44, line 207, from W9 (c). Quote: "Two more steps are at their Protec place: the positive check, right after the oxygen flush, and the mouthpiece and mushroom valve check, among the assembly steps." Text: the same sentence, starting "On the Sidewinder, two more steps..." (the style of PRE-41).
- PRE-45, line 208, from W9 (b). Quote and text: "The negative and the positive check of the Sidewinder are a tick only: no field is added to record their PO2."
- The numbers follow line order, so (c) on line 207 got 44 and (b) on line 208 got 45.

No row moved into M0, M2 or M3, and no test names PLAT-31.

## His words, as written in `questions-for-arnaud.md`

- Under F2: `- Arnaud: "It's a rule for all printed limits." (chat, 2026-12-07)`
- Under W9: `- Arnaud: "W9. Yes to the 3 of them." "W9 a. Yes" (chat, 2026-12-07)`
- Under R13: `- Arnaud: "No (only galvanic cells)." (chat, 2026-12-07)`

**New question: F25.** In this file the F labels go up to F24, so F25 is the next free one. It is filed right after F2's block, in the exact words of the task, followed by an empty `- Arnaud:` line. Before using those words I checked that the sheet holds his answers: Q17 is "Yes a warning (orange)" and Q46 is "No (greater than these values)". I read every changed line with `git diff`, and nothing else in the file changed.

**Chat record.** `chat-2026-12-07-sidewinder.md` has a second exchange after the first, in the same shape:
1. What he answered: the texts of F2 and W9 were quoted from the file, and the three short items are given in the words of the task. It says the messages of ours are not kept whole here.
2. His five lines, exactly as he typed them.
3. "How each of his lines is read", marked as ours, with only the four readings of the task.

The first exchange is untouched. Its sentence "That was done in the chat the same day." is left as it was.

## tools/check.sh on the commit: exit 1

It stops at the first step that fails: `FAIL: python3 -I -B -m unittest discover -s tools/content/tests` (5 errors). All five come from these seven lines of the Sidewinder sheet, each `check 17.req: the REQ text is not in one line of REQUIREMENTS.md`:
- `docs/content/sidewinder.md:216` [R4]
- `:296` [R9]
- `:793` [R40]
- `:798` [R40]
- `:819` [R41]
- `:824` [R41]
- `:1087` [Q9]

The steps before it pass, including the reading, the rendered reading and the regenerated documents.

**Nothing else fails.** To show it, I ran a copy of `check.sh` from the scratch folder in which the content steps do not stop the script, plus a full `flutter test`. For the test run I made a scratch copy of the sheet with its seven quotes given the new sentence, only to rebuild the generated checklist files (a git-ignored folder). That copy is deleted, and the generated folder was rebuilt from the real sheets (it now lacks `sidewinder.json`, as it will until the sheet is corrected). Results:
- These pass: the numeric-literal lint, the gates M0, M2 and M3 inside `check.sh`, packages, database schema, translations, format, and analysis ("No issues found!").
- With the real sheet, many Flutter tests fail only because `sidewinder.json` cannot be generated.
- With the sheet fixed, 19 tests still fail, all because they quote the old sentence: "REQUIREMENTS.md line 37 does not hold the quote":
  - `test/rules/r09_answer_rules_test.dart`, rows R9.28 to R9.36, through `const units` on line 22.
  - The same nine rows again through `test/rules/table_sync_test.dart`.
  - One test of `test/rules/shipped_files_run_test.dart`, through `const depthBySetting` on lines 90–91, used on line 1141.
- Not run: the coverage step and the Linux integration tests. A search finds no quote of the old sentence in `integration_test/`.

**Gates on the commit:**
- `gate.py M0`: "M0: 19 requirements, 0 not proven" (exit 0)
- `gate.py M2`: "M2: 16 requirements, 0 not proven" (exit 0)
- `gate.py M3`: "M3: 49 requirements, 0 not proven" (exit 0)
- `gate.py M4`: "M4 PLAT-30: NOT PROVEN", "M4 PLAT-31: NOT PROVEN", "M4: 32 requirements, 2 not proven" (exit 1, the same as before; decision D44 (ae) leaves these two to the review of the gate)

## Places that still hold the old sentence of line 37

Only the first two groups make `check.sh` fail. I changed none of them.

**What the check reads (the next two agents fix these):**
- `docs/content/sidewinder.md` lines 216, 296, 793, 798, 819, 824 and 1087 (the content-drafter, with its reading copy `docs/step-7/views/sidewinder.view.md`).
- `test/rules/r09_answer_rules_test.dart` line 22, and `test/rules/shipped_files_run_test.dart` lines 90–91 (the implementer).

**Texts of the application (not failing):**
- `lib/l10n/app_en.arb` line 502 (`settingsMeasurementNote`) and line 504 (its description).
- `lib/l10n/app_localizations_en.dart` line 389, and `lib/l10n/app_localizations.dart` lines 714 and 717 (both generated from the .arb file).

**Documents:**
- `docs/step-7/checklist-format.md` lines 385 and 793
- `docs/content/FORMAT.md` line 570
- `docs/step-7/requirements-findings.md` line 79
- `docs/step-7/decisions.md` line 52 (D44 (ae))
- `docs/step-5/plan.md` lines 431 and 458: the record of A19 (c)
- review reports under `docs/step-7/reviews/`
- `tools/workflows/sidewinder-answers-round-1.js` and `-round-2.js` line 28, and `m2-data-layer-wave-1-corrections.js` line 75

Lines 81–82 of `requirements-findings.md` (step 7) also cite the plan's "Imperial only changes depths to feet".

## Points for the main session

1. The decisions behind the Sidewinder sheet are already written (D46 (h), D47). Now that W9 (a) is in, the weight row R24 can be written `kg or lb`, and Q9 of the sheet can say so.
2. `settingsMeasurementNote` in the five .arb files no longer matches line 37, because the weight now follows the setting too. It needs a texts round; I changed no code.
3. Five places still describe what Imperial changes without the weights. None makes a check fail:
   - The plan, A19 (c) and "What the answers changed".
   - `checklist-format.md` items 11 and 385.
   - FORMAT.md line 570.
   - D44 (ae).
4. `docs/HANDOFF.md`, `decisions.md` and `last-message-to-arnaud.md` are untouched. Per the task, they are yours.
5. The quotes in F25 come from the task. I checked them against the Sidewinder sheet (Q17 and Q46) and against line 148 of REQUIREMENTS.md ("between 9 and 13").

## Questions for Arnaud

None new from me; F25 is filed as the task asked.
