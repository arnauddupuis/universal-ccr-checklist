## 1. What I reviewed
- Commit **4110fd1**, on branch worktree-wf_ce89594a-bc4-1, cut from main at b1869aa. Its range has three commits: 9853461, 5e07ac1 and 4110fd1. I read the whole diff and put the weight on the tests and on the texts on the code side.
- **My checkout:** /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_ce89594a-bc4-5, detached at 4110fd1 with `git checkout --detach 4110fd1`, as the task asked. My role's rules forbid checkout. I ran it only because this is my own worktree, which the task gave me.
- `git rev-parse --show-toplevel` gives that path, and `git rev-parse HEAD` gives 4110fd1f4666a6f5502a2cf6346c5917015a2dbc.
- **Fault copy:** /tmp/claude-1000/s/999080772659/scratchpad/w9/review/copy, made with rsync. It is deleted, build and .dart_tool included.
- **Logs:** they are kept in /tmp/claude-1000/s/999080772659/scratchpad/w9/review.

## 2. Checks
- **`bash tools/check.sh`** in my worktree: exit 0.
  - `git status --short` printed nothing before and nothing after.
  - Its last lines: `02:34 +4015 ~1: All tests passed!` (unit and widget tests), then `00:55 +4: All tests passed!` (integration tests on Linux), then `PASS`.
  - Log: /tmp/claude-1000/s/999080772659/scratchpad/w9/review/check1.log
- **`python3 -I tools/gate.py`**, on 4110fd1 and on a copy of b1869aa made with `git archive`:

| Gate | 4110fd1 | b1869aa | Same output? |
|---|---|---|---|
| M0 | "19 requirements, 0 not proven", exit 0 | the same | identical |
| M2 | "16 requirements, 0 not proven", exit 0 | the same | identical |
| M3 | "49 requirements, 0 not proven", exit 0 | the same | identical |
| M4 | "32 requirements, 2 not proven" (PLAT-30, PLAT-31), exit 1 | the same | identical |
| M5 | 27 of 27 not proven | the same | identical |
| MC | "83 requirements, 78 not proven" | "81, 80 not proven" | no, see below |

  - On MC, PRE-40 to PRE-43 are now each named by `test/rules/shipped_files_run_test.dart`. PRE-44 and PRE-45 are new and not proven.
  - `tools/gates-done.txt` holds M0, M2 and M3 only, so the failures of M4 and MC break no check.
- **Not run:**
  - Anything on a device. Nothing of this branch needs one.
  - The full test suite inside the fault copy. There I ran only the 5 test files the branch touched, each fault at a time; the results are in point 5.

## 3. Point by point

**1. Check and gates.** They hold, as above.

**2. The old sentence of line 37** ("the Imperial setting only changes depths to feet.").
- I searched the whole checkout. Under lib, test and tools, the full old sentence that ends after "feet." is gone.
- What is left on the code side:
  - `lib/data/format/format_model.dart:241-242`, the doc comment of `UnitBySetting.depth`, still quotes `"the Imperial setting only changes depths to feet"`. It is a cut piece of the new line, so no check catches it, but it is misleading. The implementer reported it and left it.
  - The three workflow scripts under tools/workflows hold the old words. They record past rounds.
- Documents left behind:
  - `docs/content/FORMAT.md:570-571`. Line 571 still says "REQUIREMENTS.md is to follow it after his yes to W9 (a) … and no sheet writes it before that yes". That is stale now.
  - `docs/step-7/checklist-format.md:385` and `:793`.
  - D44 (ae) and plan A19 (c), which are records.
  - The Q9 block of the Sidewinder sheet (`docs/content/sidewinder.md:1094`) quotes the old full sentence. It is the record of the question as it was asked, and the domain-checker reads the sheet.
- Every test that quotes line 37 now has the new words. That is `r09_answer_rules_test.dart:22`, `shipped_files_run_test.dart:91`, `shipped_sidewinder_values_test.dart:52` and `settings_screen_test.dart:228`.
- What the mechanical checks hold:
  - `expectQuoted` checks at run time that the quote is a piece of line n. It holds only for the constants passed to it; the settings test does its own check, `readAsLinesSync()[36]`.
  - `tools/gate.py` only looks for the number of each requirement.
  - `tools/test_report.py` only checks that every test ran and none was skipped.
- What they do not hold:
  - That a test naming a requirement quotes that requirement's own sentence.
  - That a quote is the whole sentence: a cut piece passes, which is why format_model.dart went unnoticed.
  - Comments, the descriptions in the .arb files, and the documents.

**3. The tests of test/rules.**
- **Expected values.** The expected values of PRE-40 to PRE-43 come from their sentences: the numbers, the unit, the level words mapped through `levelWords`, and the ranges. The limit lines and the origin lines are read from the sheet, and the file's limits are compared with them.
  - The one value typed by hand is the mapping `levelWords`, from the words of a level to the level in the code. The two sentences it quotes (L88 and L179) are only checked to exist in REQUIREMENTS.md. That is acceptable.
- **The weight V17 of R24.** The file carries `"unit": null` and `"unitBySetting": "weight"`, required, with no limit.
  - The test reads `kg or lb` from the sheet and the row of the units table in FORMAT.md, and checks that the origin cites L37 on the sheet.
  - An invented 7 records nothing, which is `isEmpty` on the summary that also holds what is not judged.
  - lib/rules does not read the setting at all: `MeasurementSystem` appears nowhere in lib/rules. So the judgement is the same under both settings by construction.
  - The number is passed as typed, as `RunValue.number` (an `ExactDecimal`). No code converts it.
  - The only use of `unitBySetting` in lib/rules is `_measuresDiffer`, at `judge_run.dart:1103`.
- **PRE-41 and PRE-42.**
  - A reading above the number, for a galvanic cell (cell 1) and a solid state sensor (cell 2), records one warning at the level of the sentence: critical for C1 at 13 mV, warning for C3 at 60 mV.
  - The test also checks the side, the edge (false), the number and the unit, and that nothing is left not judged.
- **PRE-43.** A reading of exactly the number, for each of the 3 invented cells, records no warning of a limit or a level about that reading, and leaves none not judged. Ages are left out, which is right.
- **PRE-40.** The steps R11 and R42 each have one note, R50 and R51, which cite the sentence. The English text holds both numbers and the unit, and the high end of each range equals the number of the limit of its column.
- **The whole runs.** The new assertion is in place: every recorded warning of a limit or a level must be among the oracle's `raised`, by key and place.
  - Adding the ages to `raised` is consistent with the rest of the oracle. Ages that depend on an open answer have '-' or 'cannot tell' among their outcomes, so they are not added.
  - My fault F1 below confirms it: 234 whole runs fail on the new reason "a warning that no limit of the files raises there".

**4. The note under Metric or Imperial.**
- The five texts all add the weights with "(lb)". The English one holds the new sentence word for word.
- Nothing under lib/ui changed: `git diff --stat b1869aa 4110fd1 -- lib/ui` is empty.
- I saw these cases pass in build/test-report.json of my run:
  - In `test/ui/screens_test.dart`, "settings, one unit with long names, a name, Metric, {en, de, es, fr, pl}: at 200% text size on a small phone, nothing overflows from the top of the screen to its end", and the other settings cases at 200%. All end in success.
  - In `settings_screen_test.dart`, "under Metric or Imperial, always, …": success.

## 4. Eight faults of my own

Each fault was put in the copy and the copy was put back after it. I ran 5 test files each time: shipped_files_run, shipped_sidewinder_values, settings_screen, r09_answer_rules and table_sync.

| # | Fault | Result |
|---|---|---|
| F1 | lib/rules: the limit of C1 also applied to C3 (`judge_run.dart:749`) | 238 failures, 234 of them whole runs. Message: "does not contain 'sidewinder.C3#limits[1]@v19' … a warning that no limit of the files raises there". Also CELL-31, PRE-42 and PRE-43. |
| F2 | lib/rules: a "high" limit whose number is 60 raises on the number itself (`limits.dart:28`) | 9 failures, among them CELL-31 C3, PRE-42, PRE-43 and the readings of the columns. |
| F3 | sidewinder.json: the level of C3 lowered from warning to info | 2 failures: CELL-31 C3 and PRE-42. |
| F4 | sidewinder.json: the note R50 says "8 to 13 mV" | 1 failure: PRE-40. |
| F5 | sidewinder.json: V17 no longer required | 1 failure: the R24 weight test. |
| F6 | app_de.arb: "Gewichte in Fuß (lb)" in place of "Pfund (lb)", then gen-l10n | **No test fails.** The test of the five languages checks only "(lb)". |
| F7 | REQUIREMENTS.md: "exactly 12 mV or exactly 60 mV" | 1 failure: PRE-43, the number against the limit. The reading step of check.sh would fail too. |
| F8 | lib/rules: no column limits for a solid state sensor (cell-types.CT2) | 10 failures: CELL-31 C1 and C3, PRE-41, PRE-42, and 6 tests of the readings of the columns. |

## 5. Must be corrected before the merge
None.

## 6. Should be corrected, can come later
1. **`lib/data/format/format_model.dart:241-242`.**
   - The comment of `UnitBySetting.depth` should quote "the Imperial setting only changes depths to feet and weights to pounds (lb)".
   - `weight` should get the same source.
   - It is a comment only; it belongs to the owner of lib/data.
2. **`docs/content/FORMAT.md:570-571`.**
   - Row `m or ft` should cite the new words.
   - Row `kg or lb` should cite REQUIREMENTS.md line 37 in place of "is to follow it after his yes to W9 (a) … no sheet writes it before that yes", which is no longer true.
   - The same goes for `docs/step-7/checklist-format.md:385` and `:793`.
3. **F6.** In fr, es, de and pl, nothing holds that the note names the weights. Only the symbol "(lb)" is checked.
   - A test cannot judge a translation. Leave it to the translation review that the .arb descriptions already call for ("to be reviewed by independent agents").
   - The Polish "wagi" is flagged there too.
4. **PRE-44 and PRE-45** (REQUIREMENTS.md L207 and L208, new in 9853461) have no test. MC is not in gates-done, so nothing fails today.
   - They need tests on the shipped Sidewinder file: the positive check right after the oxygen flush; the mouthpiece and mushroom valve check among the assembly steps; and no value on the negative and positive checks.
   - These belong to the next content round.

## 7. Remarks
- The mechanical checks never hold that a test naming a requirement quotes that requirement's sentence, nor that a quote is the whole sentence (see point 2).
- The test "PRE-40" checks that both numbers and the unit appear in the note. It does not check their order or the gas. This is enough for what the sentence says.
- The Q9 block of the sheet keeps the old sentence as the quote of the question that was asked. That is a record, and it is for the domain-checker.
- I did not call the advisor.

## 8. What I did not review
- The sentences, the reading and the Sidewinder sheet value by value: the domain-checker does that.
- docs/step-7/chat-2026-12-07-sidewinder.md and questions-for-arnaud.md.
- generate.py beyond its three added lines.
- No device was started.

## Questions for Arnaud
None.

**Verdict: merge.**
