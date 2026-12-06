## Correction round after the review of D39 (M3): report

All six items are corrected (item 6 had nothing to correct). `tools/check.sh` exits 0 on the last commit, and the gate prints `M3: 49 requirements, 0 not proven`. On the shipped files, only the B1 lines of the domain-checker's probes changed. Every other probe gives what it gave on bf4fe25.

### Where the work is
- **Worktree:** `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_5516d01e-e1a-1`
- **Branch:** `worktree-wf_5516d01e-e1a-1`
- **Started from:** bf4fe25. **Ended on:** 55c0a6d (`git rev-parse HEAD` = 55c0a6d7a8a716cbf790f3975f1108160b3db88a).
- **Commits** (new commits only: no amend, no merge, no push):
  - ed9424e: B1, N1, N2, N3 and N4.
  - 5d66ae9: R11.55 (the fallback when no answer is left) and R11.56 (a default that cannot be read beside a short role).
  - 55c0a6d: R11.57 (the one default of a row with a check and a pre-breathe belongs to the check).
- `git status --short`: empty.
- `sha256sum docs/content/cell-types.md`: `b57fa65c479e68e7e12b420668fb2fe435dbf0e954e184711c86867db3eea052`.
- **Not touched:** no file under `docs/content`, `lib/data`, `drift_schemas`, `test/data/db` or `tools` (the diff of these paths from bf4fe25 is 0 bytes).
- **Changed files:** `lib/rules/{events,limits,durations,cell_age,judge_run,answer_rules}.dart`, `test/rules/{r07_cell_age,r10_failed_step,r11_durations}_test.dart`, `docs/step-7/rules.md`.

### `tools/check.sh` on 55c0a6d
Log: `/tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/d29a6742-d9e0-4921-9cc8-e204baf9f534/scratchpad/m3-j-corrections/check4.log`. Last lines:
```
Ran 385 tests … Ran 18 tests
00:24 +2301 ~1: All tests passed!
test report: 81 suites, 1 skipped test(s), 1 allowed
coverage: 6645 of 6821 lines = 97.42% (minimum 85%), 75 files under lib/, 7 excluded
== integration tests on the Linux target … 00:19 +3: All tests passed!
PASS
exit 0
```
The script runs the Linux integration tests itself. The first run, before the commits, failed at `dart format` (exit 1). I ran `dart format lib/rules test/rules`, and every later run exits 0.

`python3 -I tools/gate.py M3` prints `M3: 49 requirements, 0 not proven`.

### One line per item
1. **B1 (with "values" F2): corrected in ed9424e.**
   - The warnings of GR12 and GR7 now come from the dates of the cell alone, through the new `judgeMissingDates`. `_judgeCells` calls it beside `cellTypesDiffer` and beside `cellTypeUnknown`, outside the "said once" guard.
   - `judgeCellAge` with a type key that the file does not have now also gives these warnings.
   - Tests: R7.64 to R7.67, and the new `judgeCellAge` test in `r07_cell_age_test.dart`. Decision 9.46 is rewritten, and R7 rules 6, 7, 10 and 11 are updated.
2. **N1: corrected in ed9424e.** Under each answer, the warning takes the highest level among the short roles; at equal levels the check's rule keeps the key. If the rule of a short role cannot be read, the result is not judged. Tests: R11.47 and R11.48. Decision 9.43 is rewritten.
3. **N2: corrected in ed9424e and 5d66ae9.**
   - An open duration beside a short role becomes an entry "is it higher?" with its question, `what` its rule, but only when that rule's level can be higher. So the 2.4.4 sentence stays true.
   - A default that cannot be read beside a short role gives the same entry, with its reason (decision 9.48 of my own).
   - Tests: R11.49, R11.50 (no entry when the level cannot be higher) and R11.56. Decision 9.48 is rewritten.
4. **N3: corrected in ed9424e.** A time held is compared only with the number and the unit, through the new `timeToReachAs`, so a kind left open on the row or on a default rule is no question there. A default rule with no kind at all stays `generalRuleForm`. `resolveDuration` still waits for the question of the kind. Tests: R11.40 (changed), R11.44, R11.45 and R11.46. Decision 9.52 is new.
5. **N4: corrected in ed9424e, 5d66ae9 and 55c0a6d.**
   - A pre-breathe without a duration has none, in `_resolve` and for the time held (rule 1 of R11, and checklist-format.md line 412: "`defaultFor` (`negativeCheck` or `positiveCheck`…").
   - An open role with no duration gives nothing when every answer gives nothing.
   - Two open roles never name the same role: `allowed` filters the answers, and when none is left every answer is judged, so the function never throws.
   - Third point: one entry per question. `alsoHigher` is now a set, a one-line change. Which of the two rules the key names is left as it was (the first).
   - Tests: R11.51 to R11.55, R11.57 and R10.18. Decisions 9.53 and 9.54 are new.
6. **Wording: nothing to correct.** `grep -rn "15,900"` finds it only in `docs/HANDOFF.md` and in reviews written by others, not in `rules.md` or any test comment of mine.

### Rows
- **Changed:** R11.40. Before: `nj cell-types.GR11/cell-types.Q30 @R10`. Now: `warning/timedTestStopped/cell-types.GR11 @R10`.
- **Added:**
  - R7.64 to R7.67
  - R10.18
  - R11.44 to R11.53, R11.55, R11.56 and R11.57, in the judgeRun table
  - R11.54, in the `resolveDuration` table
- **Removed:** none.
- Every added row has its line in `rules.md` and the same line in its test (`table_sync_test` passes). The header paragraph of `rules.md` lists them.

### The faults and what each printed
Each fault was made in the scratch copy, one at a time, and the copy was restored after each run.

| Fault | What failed | What the test printed |
|---|---|---|
| B1a: no missing-date warnings beside `cellTypesDiffer` | R7.65, R7.67 | `Actual: ['nj -/cellTypesDiffer @R1.V1 c1']` |
| B1b: none beside `cellTypeUnknown` | R7.64, R7.66 | `Actual: ['nj -/cellTypeUnknown @R1.V1 c1']` |
| B1c: `judgeCellAge` of an unknown type gives no date warnings | the new `judgeCellAge` test | `Actual: []` |
| N1: first short rule taken, whatever the levels | R11.47, R11.48 | `Expected: ['critical/timedTestStopped/cell-types.GR10 @R12']`, `Actual: ['warning/timedTestStopped/cell-types.GR11 @R12']` |
| N2: open duration beside a short role dropped | R11.49 | `Actual: ['info/timedTestStopped/cell-types.GR10 @R12']` |
| N2b: default that cannot be read beside a short role dropped | R11.56 | `Actual: ['info/timedTestStopped/cell-types.GR10 @R12']` |
| N3: open kind of a default is a question | R11.40, R11.44 | `Actual: ['nj cell-types.GR11/cell-types.Q30 @R10']` |
| N3b: open kind of the row is a question | R11.45, R11.46 | `Actual: ['nj cell-types.GR11/trial.Q57 @R12']` |
| N4a: `resolveDuration` gives a pre-breathe a default | R11.54 | `Actual: 'not decided generalRuleMissing'` |
| N4b: time held gives a pre-breathe a default | R11.51, R11.52 | `Actual: ['nj cell-types.GR10/generalRuleMissing @R12']` |
| N4c: no `allowed` filter | R11.53 | `Actual: ['info/timedTestStopped/cell-types.GR10 @R12', 'nj cell-types.GR11/trial.Q50 raise @R12']` |
| N4d: `alsoHigher` as a list again | R10.18 | the entry `'nj cell-types.GR8/cell-types.Q73 raise @R7'` twice |
| N4e: no fallback when no answer is left | R11.55 | `Bad state: No element` |
| N4f: a check's default given to the pre-breathe of its row | R11.57 | different from the expected `['warning/timedTestStopped/cell-types.GR11 @R12']`; the actual list was cut off in the log |

Every fault also failed the matching rows of `table_sync_test`.

### The probes, rerun on 55c0a6d
Everything ran from copies in `/tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/d29a6742-d9e0-4921-9cc8-e204baf9f534/scratchpad/m3-j-corrections` (`copy/test/probe`, output paths moved to my scratch folder).

- **The 14,900 recomputed cases** (cases of `/tmp/claude-1000/rc-m3-code`): bound 596, tol 172, lin 7,076, age 7,056, **0 differences** each.
- **The domain-checker's probes** (`rv-j-domain`):
  - d37 (393 lines), duration (12), ordinary (31), partial (543) and probe (289): identical, line for line.
  - j: 2 output lines differ (6 diff lines). j-variants: 2 lines differ (4 diff lines).
  - These four lines are exactly the B1 cases on the real files: "cell without installation date, type not known", "cell type key unknown string", "two values froze two types" and "type CT99 judgeCellAge". Each now has `W info/cellInstallationDateMissing/cell-types.GR12` beside `cellTypeUnknown` or `cellTypesDiffer`, at the shipped level info.
  - No other line moved. F1 and R46 are unchanged.
- **The reviewer's enumeration** (`j_probe_test.dart`, 100,000+ cases), with a copy of `oracle.py`:
  - On 55c0a6d, the only categories left are the oracle's own skips: A-amb 2,520, A-invalid 47,012, A-skip-negative 5,880.
  - On bf4fe25 it had also A-raise-level 1,044, A-at-least-unmarked 701, A-question-missing 304, A-nj-but-warn 640, A-nothing-but-nj 1,232, A-question-extra 16 and B-CT99 160. These are now **0**.
  - With a modified copy of the oracle that also judges a negative time held, it is still 0.
  - The 5,140 format-refused shapes (A-invalid) have no oracle.
- **Moved cases that the oracle had not flagged on bf4fe25: 1,135.** Each was read:
  - **15, family A21** (GR21's kind open): every held below 47 s is now a warning (GR11); 47 s and more gives nothing (N3).
  - **80, family B** (type CT99, no manufacture date): the warning of GR7 is now given beside `cellTypeUnknown` (item 1, GR7).
  - **1,040, family A.** Three kinds of change:
    - The key of an entry not judged moves from GR10 to GR11 where the pre-breathe used to ask for a default (N4).
    - `nj GR10/trial.Q50 raise` is added beside GR11 open, because the open role can now raise the higher level of GR10 (N1).
    - Rows with two open roles go from info GR10 to GR11, because "pre-breathe twice" was the only answer giving GR10 (N4).
- **Moved cases the oracle skips** (amb, invalid, negative): mostly `[neg, pre]` with one `default`, where `nj GR10/generalRuleMissing` becomes nothing (R11.57).
- **Other runs:**
  - The D37 enumeration of rv-j-code is byte-identical to `rv-j-code/d37/probe.json` (38,568 cases, 0 differences).
  - `extra_probe_test`: "two types" now gives GR12; "row kind open" gives GR11 at 10 s and nothing at 13 s and 20 s.
  - `allopen_probe_test`: passes, with no throw.
- **What I could not run:** the reviewer's `fault.py` and its fault sets.

### Decisions taken
These are engineering points, so they are mine (decision D20). They are in `rules.md`: 9.43, 9.46 and 9.48 are rewritten, 9.52 to 9.54 are new.
- **Equal levels:** among short roles at equal levels, the check's rule keeps the key.
- **A rule that cannot be read:** a short role whose rule cannot be read makes the result not judged.
- **"Is it higher?" entries:**
  - Named for an open duration only when its rule could raise a higher level.
  - In the order: the part named, then the open durations, then the general rules.
  - Also given for a default that cannot be read, with its reason.
- **`allowed` filter:** answers that name one role twice are dropped; when none is left, every answer is judged.
- **A `default` without `for`:** on a row with a check and a pre-breathe, it is the check's default only for the time held. `resolveDuration` still gives `generalRuleMissing` for that pre-breathe, and no shipped row has that shape.
- **`judgeCellAge`** with a type key that the file does not have gives the missing-date warnings plus `cellTypeUnknown`.

### API changes for M4, M5 and M6
- **M4:**
  - `judgeCellAge` now gives the missing-date warnings for an unknown type.
  - New `judgeMissingDates(cell, cellTypes)`.
- **M6 timers:**
  - `resolveDuration(row, preBreathe, …)` on a row without a duration now returns `NoDuration` instead of `generalRuleMissing`.
  - `judgeRun` no longer calls `resolveDurationAs`, which stays public.
- **New in `lib/rules`:**
  - `timeToReachAs` with `TimeToReach`, `ReachDuration`, `ReachNotDecided` and `NothingToReach`.
  - `EventAnswer` is now a class (`nothing`, `raises`, `highest`, `cannotTell`).
  - `judgeEvent` and `everyAnswer` take an optional `allowed`.

### What I did not do
- "values" F1 and F3 to F6, as the brief says.
- I did not change which of two general rules sharing one question the key names. The third point of N4 was corrected for the duplicate only.
- I did not run the reviewer's `fault.py` sets.
- Nothing in `database.md` or `checklist-format.md` needed changing: neither describes what moved.
- No shared file needs a change.

### Questions for Arnaud
None.
