I made all five changes (A to E). `tools/check.sh` exits 0 on the last commit, and `python3 -I tools/gate.py M3` still prints "M3: 45 requirements, 0 not proven". Everything is committed on the worktree branch, nothing pushed.

## Checks
- **`tools/check.sh`** on HEAD `0fb6a72`: exit 0. Last lines:
  - `00:24 +2147 ~1: All tests passed!`
  - `test report: 81 suites, 1 skipped test(s), 1 allowed`
  - `coverage: 6485 of 6652 lines = 97.49% (minimum 85%)`
  - Linux integration tests: `00:19 +3: All tests passed!`, then `PASS`
  - Log: `/tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/d29a6742-d9e0-4921-9cc8-e204baf9f534/scratchpad/m3-d37/check-final2.log`
- **The closed parts did not move:** `git diff --stat 6f433a4 HEAD -- lib/data/db drift_schemas test/data/db/kept docs/content tools` is empty (no change to the schema, the hash, the kept file, the sheets or the tools).
- **Worktree:** `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_41c970f8-027-1`, branch `worktree-wf_41c970f8-027-1`. Started from `6f433a4`, ended on `0fb6a72`. `git status --short` is empty.

## Items
- **A (D37 in the code and in rules.md), done.** Commits `3c8f356`, `2978037`, `0fb6a72`; tests are the tables R4 to R10, tied to rules.md by `test/rules/table_sync_test.dart`.
  - One function, `everyAnswer` in `lib/rules/limits.dart`, now works out every combination of the open answers for every kind of limit: bounds, tolerances, rules between two answers, cell-type levels, ages, computed-part limits and the open tick of a failed step.
  - rules.md:
    - R5 is rewritten around D37's own words (a) to (d), every quote checked with `grep -F` against decisions.md.
    - The quotes from the correction brief that were attributed to D36 are removed, and decision 9.29 is marked reversed.
    - Section 2.4.4 now says how a reader tells each recorded shape, that a screen (M5, M7) must show such a row as "at least" its level, and what a recorded row really holds. The false sentence "The value was strictly beyond the number" is corrected.
    - R10 has the requested sentence about an open tick recorded under GR8 or GR9.
    - Decisions 9.33 to 9.39 are added.
  - **Storage:** every D37 case fits the warnings table as it is; no case had to stay "not judged" for lack of a column.
- **B (abort that succeeds writes no "not judged" row), done.** Commit `5437df1`, a new test in `test/data/repositories/run_closer_test.dart`: a clean aborted run records zero rows, and a run aborted with warnings records its warnings and no such row.
- **C (the oracle of the shipped-files test), done.** Commit `fd1b1f3`, `test/rules/shipped_files_run_test.dart`.
  - `undecidedMet` now works out the answers of the open parts itself, per number judged, with its own calendar for ages.
  - It is also run on variants built in memory from the generated files:
    - the battery limit with its side decided alone, or with its level open;
    - each level LV1 to LV9 with its level, side, edge or cell type open;
    - the WP4 limit with its level open.
  - Each variant runs once with the usual numbers and once exactly on the limit's number.
  - The commit message says the old rule fails 104 tests; the real count is 92, corrected in the message of `ca33074`.
- **D (the record against the rules), done.** Commit `e037bc9`, a second run in `closing_record_test.dart`. It records an open level at the lowest level, an open side as an empty side beside its number, and an age on its limit day with an open edge as "time before" with an empty edge. It is compared after the file is reopened, and the hash verifies. `database.md` is updated in `ca33074`.
- **E (gates.md row M3), done.** Commit `51c735b`.

## Rows changed and added (none removed)
| Row | Before | Now |
|---|---|---|
| R4.19 | `info/valueLimit/cell-types.LV23 @R1.V1 c1`; `nj cell-types.LV24/cell-types.Q24 raise @R1.V1 c1` | `warning/valueLimit/cell-types.LV24 @R1.V1 c1` |
| R5.7 | `nj trial.V3#limits[0]/trial.Q25 raise @R3.V3 B1` | `info/valueLimit/trial.V3#limits[0] @R3.V3 B1`; `nj trial.V3#limits[0]/trial.Q25 raise @R3.V3 B1` |
| R5.8 | `nj trial.V3#limits[0]/trial.Q25 @R3.V3 B1` | none |
| R7.38 | `nj cell-types.LV21/cell-types.Q53 @R1.V1 c1` | `warning/cellAgeNearing/cell-types.LV21 @R1.V1 c1`; `nj cell-types.LV21/cell-types.Q53 raise @R1.V1 c1` |
| R10.6 | `nj cell-types.GR9/trial.Q34 @R7` | the same entry with ` raise` |
| R10.12 | `nj cell-types.GR8/trial.Q34 @R7` | the same entry with ` raise` |
| R5.19 | — | wording of its Expected cell only; result unchanged |

R10.6 and R10.12 are a change to a hint only: the brief said the open tick is unchanged. The recorded warning is unchanged; only the `wouldRaise` hint of its "not judged" entry changed, because its meaning changed (decision 9.36).

Rows added (26): R4.20, R5.20 to R5.26, R6.9, R6.10, R7.44 to R7.52, R8.33, R8.34, R9.24 to R9.27, R10.14.

## Nothing that was right moved
All probes ran on a copy of the final HEAD in the scratch folder (`.../m3-d37/final`). Outputs are in `.../m3-d37/probe-out`, the baselines (`*-base.txt`) taken on unchanged main.
- **The reviewer's 15,900 cases:** run with copies of `arith_probe_test.dart` and `cmp.py` reading `.../m3-d37/oracle`. Bounds 596, tolerances 172, linearity 7,076, ages 7,056: 0 differences each.
- **The domain probe:** 289 lines, of which 2 differ: the open-tick failed steps R15 and R46, `wouldRaise=false` becoming `true`. With that flag reset the files are identical, so Arnaud's 27 cells are byte-identical. The duration probe is identical.
- **The variants probe:** 61 lines differ, each a D37 case:
  - an open level gives info plus "not judged" below its number, and nothing above it;
  - an open level of an age gives the info of the month before;
  - an open edge on the limit day gives the time before;
  - the four failed steps differ only in the hint.
- **My D37 enumeration of 4,272 bounds and tolerances:** 0 mismatches. The same enumeration against the old code gives 336 mismatches.
- **The side probe** needed one edit to compile, in `final/test/probe/side_probe_test.dart`:
  `sed -i -e 's/\${c is LimitUnjudged ? c.wouldRaise : '"''"'}/\${c is LimitUnjudged ? false : '"''"'}/' -e 's/\${rc is LimitUnjudged ? rc.wouldRaise : '"''"'}/\${rc is LimitUnjudged ? false : '"''"'}/'`

## Faults
Each fault was made in a scratch copy, run, then restored. Specs and outputs are in `.../m3-d37/faults-*.json` and `*.out`.
- **A1 to A12** each fail `test/rules`:

| Fault | What failed |
|---|---|
| A1, the highest answer recorded instead of the lowest | R4.20, R5.7, R5.23, R5.24, R9.25, R9.26 |
| A2, an open level not judged (the old rule) | R5.7, R5.8, R5.22, R5.23, R6.9, R6.10, R8.34 and more |
| A3, an open side not judged | R5.20 |
| A4, a cell type that may name another type in a one-type file | R4.19, R7.50, R7.51, R8.33 |
| A6, an open age level not judged | R7.46, R7.47, and the LV7 variant |
| A7, the question named under case (d) | R5.22, R6.9 |
| A8, the "may be higher" entry not given | R4.20, R5.7, R8.34, R9.25 and the variants |
| A9, an open side written as low | R5.20 |
| A10, the tick hint left false | R10.6, R10.12 |
| A11, an open level of a rule not judged | R9.25 |
| A12, a single reason not named | R10.14, R7.24 |

- **A5 (no tie-break in an age) passed every test at first**, so I added row R7.52. Now A5 fails R7.52, and the reversed tie-break fails R7.44 and R7.52.
- **The old `lib/rules` under the new tests** fails R4.19, R5.7, R5.8, R5.20, R5.22 to R5.24, R5.26, R6.9, R6.10, R7.38, R7.44 to R7.52, R8.33, R9.24 to R9.27, R10.6, R10.12, R10.14, the new closing test and the variants. R4.20, R5.21, R5.25 and R8.34 pass on both versions, so they pin behaviour rather than prove the change.
- **B:** the reviewer's fault F2b fails the new test ("Expected: empty, Actual: [Instance of 'NewWarning']").
- **C:** the old oracle rule fails 92 variant tests. A8 fails the level-open variants.
- **D:** a null side written as low (D1) and an empty edge of the time before written as raising (D3) fail only the new run. A lowest level written one level higher (D2) fails both runs.

## Decisions taken
- 9.33 to 9.39, written in rules.md:
  - one enumeration for every form;
  - which question is named;
  - an answer under which nothing can be told;
  - the new meaning of `wouldRaise`;
  - "the same warning" means the same level and the same cause;
  - two tie-breaks kept apart: the weaker claim wins within one age level, the highest wins across limits;
  - units are compared before the answers are worked out.
- The oracle of C checks the keys exactly, and only that the question named is one of that limit's open questions. That is looser than the exact pairs it checked before, because which question is named is an engineering rule (9.34) that the oracle should not copy.
- The oracle uses `computePart` and `shownForLimits` for the linearity value. That arithmetic is checked separately by R8 and the 7,076 cases; the judgement of what is open is written in the test.

## API changes M4, M5 and M6 must follow
- `LimitUnjudged.wouldRaise` is removed.
- `LimitRaised` gains `mayBeHigher` (`Why?`).
- `NotJudged.wouldRaise` now marks the "is it higher?" entry beside a warning recorded at the lowest level.
- `levelApplies` (in `cell_age.dart`) is removed; use `levelTypePart(level, typeKey, file)` in `limits.dart`.
- `everyAnswer` is now generic (`parts`, `outcomeOf`, `same`, `lower`) and returns `EveryAnswer<T>`. New public names: `OpenPart`, `AnswerOutcome`, `RaisesNothing`, `Raises`, `CannotTell`, `judgeAnswers`, `lowerLevel`.
- `judgeLimit` takes an optional `cellType: OpenPart`.
- A warning's limit may have `side` null on a bound or comparison, and `numberRaises` null on an age row of the time before.
- M4's `judgeCellAge` can now return a warning together with a `wouldRaise` entry; the home screen must show that warning as "at least" its level.

## What I did not do
- O3 (Symbios), the pre-breathe whose role is open (code N7, values N5 and N6), the lint forms still let through (code N5), the texts a diver reads, including a text for `notJudgedAtClosing` (values N8), FORMAT.md and the content sheets.
- The table-sync gap where an input changed only in a test's setup still passes (code N3).
- For the main session: some quotations of the lettered decisions C and F of the M3 brief in rules.md (lines with "Decision C:", the quote "A value that is missing gives no warning about its range", and decision F's quotes in R8 and section 7) are not in decisions.md. They predate this task.

## Questions for Arnaud
None.
