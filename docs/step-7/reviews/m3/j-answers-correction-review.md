## Review of the correction round of the last M3 task (D39): commit 55c0a6d

**Verdict: merge.** Every finding sent to the round is closed. No probe on the real files moved apart from the B1 lines. Nothing found blocks the merge. Six small points (one defect, four missing tests, one reachable shape) should be done before the gate of M3; one disagreement goes to M6.

### What I reviewed
- **Commit:** 55c0a6d, branch worktree-wf_5516d01e-e1a-1. The correction is `git diff bf4fe25 55c0a6d`: 10 files under lib/rules, test/rules and docs/step-7/rules.md.
- **Checkout:** the detached checkout /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-j-c.
- **Scratch folder:** /tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/d29a6742-d9e0-4921-9cc8-e204baf9f534/scratchpad/rv-j-corr. It holds `copy/` (a copy of the checkout with the probes), `faults.json`, `faults2.json` and their `.out.json`, `new.json`, `dom/`, `rc/`, and `unflagged.json`.

### Checks
- **`tools/check.sh` in the review checkout:** exit 0. Last lines:
  - "Ran 385 tests", "Ran 18 tests", "00:28 +2301 ~1: All tests passed!"
  - "81 suites, 1 skipped test(s), 1 allowed"
  - "coverage: 6646 of 6821 lines = 97.43%"
  - Linux integration tests "00:30 +3: All tests passed!", then "PASS"
- **`git status --short`:** empty before the check, after it, and at the end.
- **`python3 -I tools/gate.py M3`:** "M3: 49 requirements, 0 not proven".
- **`sha256sum docs/content/cell-types.md`:** b57fa65c479e68e7e12b420668fb2fe435dbf0e954e184711c86867db3eea052.
- **`git diff b0aab8a 55c0a6d` on the closed paths** (schema.drift, drift_schemas, test/data/db/kept, run_hash.dart, docs/content, tools): only `docs/content/cell-types.md` (25+, 1-). From bf4fe25 to 55c0a6d, nothing under lib/data, tools or docs/content changed.
- **Not run:** any device part of the gate of M3. It goes to the device-tester.

### Table

| Finding (review, label) | State | Evidence |
|---|---|---|
| B1 GR12 for an unknown type ("code" B1, "values" F2) | closed | B-CT99: 160 → 0. The two-types probe now gives GR12 beside cellTypesDiffer. My faults B1a, B1b, B1d and B1e each fail R7.64, R7.65 or the new judgeCellAge test. "Once per cell" with two values has no test (finding 3). |
| B1 with GR7 (GR7 for an unknown type or two types) | closed | R7.66 and R7.67. Fault B1c (no GR7 from the dates alone) fails 6 tests. |
| N1 (the higher of the levels of the short roles) | closed | A-raise-level: 1,044 → 0. N1 and my M3 (the lower level taken) fail R11.47 and R11.48. The rule kept at equal levels has no test (finding 5). |
| N2 (an open duration beside a short role) | closed, with one new defect | A-at-least-unmarked: 701 → 0. A-question-missing: 304 → 0. The N2 fault fails R11.49; my M4 ("is it higher?" when the level cannot be higher) fails R11.50. New defect: when the rule of the open duration cannot be read, nothing is said (finding 1). |
| N3 (a kind left open, on a row or a default) | closed | R11.40 is changed. The 15 A21 cases match D39 (1). N3a, N3b, M5a and M5b (an open kind judged as a maximum only) each fail R11.40, R11.44, R11.45 or R11.46. |
| N4, first point (a pre-breathe takes no default; an open role with no duration) | closed, with a test gap | A-nothing-but-nj: 1,232 → 0. N4a, N4b and M10 fail R11.51, R11.52 or R11.54. Fault F2'' survives: no test proves that a check with no duration gets its default for a time held (finding 2). |
| N4, second point (two open roles never name one role) | closed | A-question-extra: 16 → 0. N4c fails R11.53. N4d fails R11.55 with "Bad state: No element". The fallback is reachable from a draft (finding 4). |
| N4, third point (one entry per question) | closed | R10.18. N4e (alsoHigher a list again) fails R10.18. |
| Wording, 15,900 | nothing to correct | Not found in rules.md, lib or test. |
| Nothing that was right moved | closed | 14,900 recomputed cases: 0 differences. Domain probes: identical except the B1 lines. The D37 enumeration is byte-identical. |

### Item 1: the enumeration, rerun
**`j_probe_test.dart` with `oracle.py`.**
- My `new.json` is byte-identical to the author's.
- Left after the oracle: only its own skips, A-amb 2,520, A-invalid 47,012 and A-skip-negative 5,880. Every other category is 0.
- The author's `oracle_neg.py` (it differs only by skipping a negative time held) on my `new.json`: A-amb 2,688 and A-invalid 49,728. Nothing else.

**Cases that moved and that the oracle had not flagged on bf4fe25: 1,135** (A 1,040, A21 15, B 80), the same count as the author.

The 1,040 of family A, classified by machine:

| Count | Before | After | Cause |
|---|---|---|---|
| 671 | `nj GR10/Q50` | `nj GR11/Q50` | the key moves |
| 85 | `nj GR10/generalRuleMissing` | `nj GR11/Q50` | the pre-breathe no longer asks for a default, so the answers now differ on the role |
| 76 | `nj GR10/generalRuleMissing` | `nj GR11/generalRuleMissing` | the key moves |
| 64 | – | `nj GR10/Q50 raise` added | N1 |
| 64 | `nj GR10/Q50` | `nj GR11/generalRuleMissing` | "pre-breathe twice" is gone; every answer has a check, and GR11 is missing |
| 48 | warning keyed GR10 | warning keyed GR11, same level | two open roles, equal levels |
| 32 | info GR10 with `GR11/Q50 raise` | info GR11 with `GR10/Q50 raise` | two open roles, GR10 left open |

The author's three kinds are broadly right, but 149 cases (85 + 64) change their reason, not only their key.

**Worked out by hand: 57 cases,** each against every answer under D37 (a) to (d), D39 (1) and (2), and REQUIREMENTS.md L92: "A timed test stopped before its duration is recorded and is a warning; this includes the pre-breathe. For the positive and negative checks, if the time defined by the checklist is not reached, it is a critical warning."
- All 15 A21 cases: below 47 s a warning of GR11; at 47 s and above, nothing.
- 12 B cases: GR7 at its level, once, beside cellTypeUnknown. GR7 left open gives info plus the entry of Q4.
- 30 A cases, across all 17 shapes. For example:
  - [neg, U], no duration, held 60 s, GR11 missing: neg reaches 47 s, pre has nothing, pos is short and cannot be read, so `nj GR11/Q50`.
  - [U, U2], t13max, held 0, GR11 missing: every allowed pair holds a check, so `nj GR11/generalRuleMissing`.
  - [neg, U], keepopen, held 0, GR10 warning, GR11 open: the lowest is info GR11, with Q50 (what GR10) and Q74.
- All 57 match the code.

### Item 2: nothing that was right moved
- **The 14,900 recomputed cases** of /tmp/claude-1000/rc-m3-code (output redirected to my `rc/`): bound 596, tol 172, lin 7,076, age 7,056, **0 differences**.
- **The domain-checker's probes:** d37 (393 lines), probe (289; it holds the 27 confirmed cells, the millivolt levels, the linearity around 75 and the ages), duration (12), ordinary (31) and partial (543) are identical line for line.
  - In j, 2 lines changed and 2 REC lines were added (390 → 392 lines).
  - In j-variants, 2 lines changed.
  - All four changed lines are B1: "cell without installation date, type not known", "cell type key unknown string", "two values froze two types" and "type CT99 judgeCellAge". Each now has `W info/cellInstallationDateMissing/cell-types.GR12` beside the entry not judged.
  - So the author's "four lines" is four changed lines plus two added record lines.
- **The D37 enumeration of rv-j-code:** byte-identical to `rv-j-code/d37/probe.json`.

### Item 3: the correction diff
- **judgeRun never throws.** No THROW in the 100,000+ cases, nor in my probes:
  - every part open at once, two open roles, a role with no duration;
  - a time held of -3 s, 0 and 2 h;
  - an unknown type with no dates, and two types with no dates;
  - GR21 as a level, without a unit, at zero, without a kind, or with its value and kind both open.

  The casts are safe: `ruleOfTick[ticked]!` covers both Tick values, and every return of `_readDefault` other than a `_Default` is a `DurationNotDecided`.
- **Rows:** 297 → 316. Added: R7.64 to R7.67, R10.18, R11.44 to R11.57. That is **19 rows added**, not 20; R11.40 is the 20th row touched. None removed. Each new row appears once in a test with its line, and `table_sync_test` passes.
- **Tests:** none loosened. The only removed lines are R11.40's old expectation and a test name made more precise; the default of the `r12` helper is unchanged.
- **No domain value in lib/rules:** the added lines of lib hold no level word, number or duration; tools/ is unchanged, so the lint got no new exception.
- **Quotations:** every new one is found with `grep -F`:
  - "none twice" and "`defaultFor` (`negativeCheck` or `positiveCheck`, at most one rule each" in checklist-format.md;
  - "with no such entry beside it, has the level of every answer" in rules.md 2.4.4;
  - D39 (1), (2) and (4) in decisions.md;
  - L91 and L135 in REQUIREMENTS.md.
- **The fallback** ("when none is left every answer is judged") runs only when no answer passes the filter. It cannot record a warning that a valid answer would not give, because then no valid answer exists. It takes the highest level, so it errs high. See finding 4 for where it can be reached.
- **M6 against the record:** see finding 6.

### Item 4: my faults (test/rules and test/data/repositories)
Caught, with the first row and message that failed:
- **M2** (missing-date warnings for a cell that has its dates, type unknown): 12 tests, R4.11, R4.17 and R4.18 among them; "is 'critical/cellInstallationDateMissing/…' instead of 'nj -/cellTypeUnknown @R1.V1 c3'".
- **M3** (the higher level among short roles taken as the lower): 10 tests; "Actual: ['info/timedTestStopped/cell-types.GR10 @R12']".
- **M4** ("is it higher?" when the level cannot be higher): R11.50.
- **M5a and M5b** (an open kind judged as a maximum only): R11.45 and R11.46, R11.40 and R11.44; "Actual: []".
- **M7** (equal to the duration counted as short): 10 tests.
- **M9** (minutes read as seconds): 9 tests.
- **M10** (an open pre-breathe answer that cannot tell): R11.51 and R11.52.
- **M11** (the missing-date warnings given twice beside cellTypesDiffer): R7.65 and R7.67.

**Not caught (exit 0).** For each, a probe shows a case whose output changes, so none is an equivalent fault:
- **M1:** GR7 and GR12 given once per value of an unknown-type cell. With two values the probe gives each warning twice.
- **M6:** at equal levels, the pre-breathe's rule keeps the key. [neg, pre] at warning/warning gives GR10 in place of GR11.
- **M8:** the open entries kept once per rule instead of once per question. Of the two entries Q35 and Q36, Q36 is lost.
- **F2''** (an adaptation of the first reviewer's F2): no default for a check without a duration. A neg row with no duration, held 12 s, gives `[]` in place of `warning GR11`.

**The first reviewer's fault sets, rerun on 55c0a6d:**
- Every fault that still applied failed at least one test: F1, F4 to F6, F8 to F12, F14 to F19, the 2 REQUIREMENTS faults and the 4 sheet faults.
- Adapted to the new code, F2', F7', F13', F20' and the 4 faults that fix a level in the code all fail too.
- F3 can no longer be made, since `ReachDuration` has no kind.

## Blocks the merge
None.

## Does not block the merge

1. **New defect (rest of N2): an open duration whose rule cannot be read is dropped without a word.** Before the gate of M3.
   - Probe: [neg, pre] with the negative check's duration open (trial.Q35), pre 20 s, GR10 warning, GR11 absent or a number, held 12 s. The record is `warning/timedTestStopped/GR10` with nothing beside it. With GR11 critical, the entry `nj GR11/trial.Q35 raise` is given.
   - The mirror case is the same: pre's duration open with GR10 unreadable.
   - Cause: `lib/rules/events.dart`, the loop over `said.open`, skips the open part when `levelOf(o.rule) == null`.
   - Under the answers where the check is short, the level cannot be told (D37 (d)). So the 2.4.4 reading ("no such entry beside it": the level of every answer) is false here, and the case disagrees with 9.48 and R11.56, which give an entry for a default that cannot be read.
   - The first reviewer's oracle (lines 94 to 98) makes the same choice, so its 0 differences do not cover this.
   - Correction: when the rule is unusable, add a `NotJudged(what: o.rule, why: o.why, wouldRaise: true)`, or the unusable reason; add a row.
   - No shipped file reaches it: every shipped file has GR10 and GR11.

2. **Missing test: a check with no duration, held short, gets the default of its general rule** (`timeToReachAs`, the `case null` branch). Before the gate of M3.
   - Fault F2'' (always `NothingToReach`) passes every test.
   - That branch is the L91 default for a check ("When neither the checklist nor the manufacturer's manual gives a duration for the negative or the positive check") applied to a time held (D39 (1)). Shipped R37 writes `default`, so it does not reach this branch.
   - Add a row: R12 [negativeCheck], no duration, held 12 s → warning GR11. Add the positive check against GR22 too.

3. **Missing test: GR7 and GR12 "once per cell" for an unknown type or two types.** Before the gate of M3.
   - R7.64 to R7.67 have one value per cell, so fault M1 passes.
   - Add a row: CT99 with no dates and two values about cell 1 → one GR12 and one GR7. The code is right today (probe E3).

4. **The fallback is reachable from a draft.** Before the gate of M3, as wording or as a check.
   - R11.55 says "(a file the format refuses)". But `model_decoder.dart` (lines 624 to 635) refuses only a role written twice. [neg, pos, U(Q50), U(Q58)] decodes.
   - The behaviour is safe: every answer is judged and the highest level is taken.
   - Correction: add a decoder check (no more roles than the format has), or reword R11.55 and 9.53 to say that a draft may hold it.

5. **Two engineering choices without a test.** Before the gate of M3.
   - The check's rule is the key at equal levels (9.43): fault M6 passes.
   - The open entries are kept once per question (two open durations of one rule): fault M8 passes.
   - Add a row for each: [neg, pre] both short at equal levels; [neg, pos, pre] with Q35 and Q36 open and pre short.

6. **M6 against the record: `resolveDuration` and `timeToReachAs` disagree on a shape the decoder accepts.** Goes to M6.
   - The shape is a row [negativeCheck, preBreathe] with one `default` without `for`. `_checkDuration` (model_decoder.dart around lines 864 to 878) accepts it, and `cross_file_check.dart` reads it as the check's default only.
   - `timeToReachAs(row, preBreathe)` gives `NothingToReach`; `resolveDuration(row, preBreathe)` gives `DurationNotDecided(generalRuleMissing)` (probe E6).
   - So a timer screen of M6 could show the pre-breathe's duration as not decided while the record says it has none.
   - Only 9.53 says this. The `resolveDuration` row of the 2.6 table, R11 rule 1 ("A row with one duration and no `for`: that one") and rule 3 say nothing.
   - Correction: in `_resolve`, mirror `timeToReachAs` (a DefaultDuration whose role is the pre-breathe gives `NoDuration`), add a `resolveDuration` row, and say it in the 2.6 table.

7. **Wording.** Nothing.
   - 19 rows were added, not 20.
   - The domain probes changed 4 lines and added 2 REC lines.
   - A default rule with no kind at all stays `generalRuleForm` even when the time held is above its number (9.52): consistent with the format, and no change is needed.

## Requirements without a test, and gaps of the trace
- `gate.py M3`: 49 requirements, 0 not proven. The missing tests of findings 2, 3 and 5 are under FIELD-10, FIELD-58, CELL-33 and M4.
- Section 4 of the trace: G11 (L92: "The time a test was really held is recorded.") and G23 are answered. No open gap touches this round.

## What I did not review
- The texts a diver reads (there are none yet).
- Device parts of the gate.
- Whether the domain values of the sheet are right (the domain-checker's work; the levels are unchanged here).
- "values" F1 and F3 to F6, which were not in this round.

## For the reviewer of the gate of M3
Start with the timed-test path. It is the newest code, and every shape it adds is reached only by user or draft files, never by the shipped ones:
- `_judgeHeld`, `judgeEvent`'s `EventAnswer.open` and `higherOpen`, and `timeToReachAs`.
- Check that findings 1 to 5 are closed by rows, the unreadable-rule entry above all.
- Confirm that 2.4.4's "at least" reading holds for every timed-test row M7 will show.

Then check that the `resolveDuration` and `timeToReachAs` disagreement (finding 6) is settled or handed to M6, and that GR12 and GR7 are given once per cell on every path: a known type, an unknown type, two types, and `judgeCellAge` for M4.

## Questions for Arnaud
None.
