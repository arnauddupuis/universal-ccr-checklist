# Answers of 2026-12-23, the content round (F19, F22): implementer-report

Saved by the main session on 2026-12-23 from the result of the run wf_255bd5cb-f34, whole. end_commit: fbac605. final_check_exit: 0. stopped: False.

---

The tests and comments now follow the two sheet changes, and tools/check.sh exits 0 on my last commit, fbac605, with a clean tree. No application code changed: the worksheet already showed the "/ .21" column with 2 decimals, cut, as soon as the generated file said so. Only tests and two comments in lib/ were behind.

STARTING STATE
- The four checks the task asked for were as expected: toplevel /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_255bd5cb-f34-1, branch answers-content-round, HEAD 527da40, status empty.
- One check of my standing rules failed: "git merge-base --is-ancestor main HEAD" exited 1. main is 61e4043 and the merge-base is e8d0577. "git log HEAD..main" shows one commit, 61e4043 "Handoff: the content round relaunched...", which changes only docs/HANDOFF.md (1 line). The task names this worktree and its base, so I went on.

FIRST tools/check.sh (on 527da40): exit 1, "FAIL: "$F" test --coverage". Every step before the unit tests passed. 10 tests failed, all about the old state of part WP2:
1. test/data/repositories/runs_repository_test.dart: "the worksheet of a view is the worksheet table of the rules, never a second computation: ... (the second column: decisions D61 (i), D64 (a))". It expected ComputationNotDone; it got ShownNumber:<ShownNumber[50.00]>.
2. test/rules/shipped_levels_test.dart: "LIN-03 L114: "Divide that number by 0.21." the theoretical value ... its display left undecided with its question". It expected Undecided('cell-types.Q3').
3. test/ui/run/parts/worksheet_part_test.dart: "LIN-07, ...: the linearity as the view gives it, cut at 2 decimals...". It found 0 widgets with text "92,20 %" (fr_FR).
4. test/ui/run/parts/worksheet_part_test.dart: "the second column, whose display is not decided: a dash once its reading is typed... ONE line under the table".
5. to 9. test/ui/run/run_no_question_ids_test.dart: "decision D73 (e), en / de / es / fr / pl, running: ...". Each expected the line "this version does not show the values of column / .21".
10. test/worksheet/confirmed_readings_test.dart: "invented edge rows on the shipped Sidewinder present behaviour, not decided: the theoretical value is not shown while the sheet leaves its display open...".
- On F22, no test failed. The old words of R11 and R42 remain only in test/data/format/kept/sidewinder.json (kept files do not move) and in the invented fixtures of test/data/format/real_cases_test.dart. I left both alone.

WHAT THE WORKSHEET SHOWS FOR THE "/ .21" COLUMN
- Before (497da40 and earlier, sheet "Shown: ? (Q3)"): a dash in each cell once its reading is typed, empty before, and one line under the table, "This version of the application does not show the values of column / .21 yet" (decision D61 (i)).
- After (sheet "Shown: 2 decimals, cut", origin ANSWER GENERAL F19): the value with its unit, cut at 2 decimals. With the invented readings 10.5, 11.2 and 12.1 it shows "50.00 mV", "53.33 mV" and "57.61 mV". 12.1 / 0.21 = 57.619..., so it is cut, not rounded to 57.62. There is no dash and no line, and the cell is still empty before a reading.
- The rule is lib/rules/worksheet_table.dart, `_shown`: any computed value other than the linearity is shown "at the decimals of its sheet, cut". No code changed.
- The tests that prove it are in test/ui/run/parts/worksheet_part_test.dart, test/worksheet/confirmed_readings_test.dart and test/rules/shipped_levels_test.dart. Each names F19 and quotes his words "same => 2 decimals cut" (docs/step-7/questions-for-arnaud.md line 372) and the question (line 370).

EACH CHANGED LINE AND ITS REASON (commits bdc5dd3 and fbac605)
- test/rules/shipped_levels_test.dart, LIN-03 test:
  - It asserted Undecided('cell-types.Q3'). It now asserts that WP2's shown equals Shown(decimals, cut), read from the sentences of L121 ("with 2 decimals") and L124 ("That value is cut"), and that it equals the linearity's shown.
  - His word "same" points to the linearity, so the 2 and the cut are read from REQUIREMENTS.md sentences, as the rule of this file requires; no number is typed.
  - The test name is changed to match.
- test/data/repositories/runs_repository_test.dart: the second column once its reading is typed was isA<ComputationNotDone>(); it is now isA<ShownNumber>(). The name's "(the second column: decisions D61 (i), D64 (a))" becomes "(the second column shown: answer F19)". The general check against the worksheet table is unchanged.
- test/ui/run/parts/worksheet_part_test.dart, "the second column" test, rewritten for the new content:
  - empty before readings, and two notice boxes;
  - with readings, for each cell: scale 2; value * divisor <= reading < (value + 0.01) * divisor, with the divisor taken from the shipped formula (that is, cut);
  - the drawn text is the value in millivolts;
  - at least one fixture tells a cut from a rounding;
  - no dash, and no "not decided" line.
  - The 2 is typed once, as the constant f19Decimals with the comment "The 2 of his words".
  - Added the import of ShippedParts.
- test/ui/run/parts/worksheet_part_test.dart, LIN-07 test:
  - Its assertions are unchanged. It gets a test window of 1200x600.
  - Why: with values in column 2, the French table no longer fits the default 800 dp window and is drawn cell by cell. There a value under the heading "%" is drawn without its unit (decision D76 (c)), so the drawn text "92,20 %" is not there.
- test/ui/run/run_no_question_ids_test.dart:
  - The header comment describes F19.
  - The check "the line is present when running" becomes "the line is absent", in every state.
- test/worksheet/confirmed_readings_test.dart:
  - The "present behaviour, not decided" test is replaced. On the shipped files, the theoretical value equals the oracle's cut at the decimals of LIN-07 (its own BigInt fractions), for 10.4 and for an invented 12.1 whose rounding would differ. Missing reading gives empty.
- lib/rules/worksheet_table.dart and lib/data/repositories/run_view.dart: doc comments only. They described the second column as waiting for Q3; they now say F19, 2 decimals, cut. The run_view comment keeps the general rule for a column whose display is not decided.
- test/data/repositories/run_seams_contracts_test.dart:
  - This test reads the run_view doc comment back, so the comment change broke it on my second run.
  - The M4 sentence now quotes the new comment ("the repository gives the number as shown ([ShownNumber])").
  - I added one entry that keeps the rule for an undecided column ("drawn as a dash and ONE line under the table") as a contract.
- No assertion was weakened. One assertion I had added myself (a notice box count after readings) was wrong, because cell warnings are notice boxes too. I removed it before committing; the original test made no such check.

tools/check.sh ON fbac605: every step ran.
- "08:49 +8247 ~1: All tests passed!"
- coverage passed
- "== integration tests on the Linux target ... 02:52 +10: All tests passed!"
- "PASS", exit 0.

COMMITS (branch answers-content-round):
- bdc5dd3 Tests follow the cell types sheet: the "/ .21" column is shown with 2 decimals, cut (his answer F19)
- fbac605 The contract of the second column read back from run_view.dart follows its comment (his answer F19)

git status --short: empty.

GIT_OPTIONAL_LOCKS=0 git diff --stat e8d0577 HEAD:
 docs/content/cell-types.md                         |  3 +-
 docs/content/sidewinder.md                         | 36 +++++++++--
 docs/step-7/views/cell-types.view.md               | 18 ++----
 docs/step-7/views/sidewinder.view.md               | 24 +++++--
 lib/data/repositories/run_view.dart                | 15 +++--
 lib/rules/worksheet_table.dart                     | 10 +--
 .../repositories/run_seams_contracts_test.dart     | 13 ++--
 test/data/repositories/runs_repository_test.dart   |  8 ++-
 test/rules/shipped_levels_test.dart                | 29 ++++++++-
 test/ui/run/parts/worksheet_part_test.dart         | 74 ++++++++++++++++++----
 test/ui/run/run_no_question_ids_test.dart          | 23 ++++---
 test/worksheet/confirmed_readings_test.dart        | 38 ++++++++---
 12 files changed, 210 insertions(+), 81 deletions(-)

WHAT I DID NOT DO
- I did not edit docs/content/*.md, the views, the kept files under test/data/format/kept/, or the invented fixtures that still use 'cell-types.Q3' as an undecided marker (test/data/format/fixtures.dart, test/data/repositories/level_editor_test.dart). Q3 still exists on the sheet.
- Q1, Q2, Q4 and F14 are untouched.
- No ARB key was added.
- The documents the F19 map names are not updated: rules.md (the "? (Q3)" row of section 8, O1, O4) and decisions.md (closing D61 (i)). Those are for the main session.
- I started no device or Android build and did not call the advisor tool.
- My scratch folder is deleted.

Questions for Arnaud: none.
