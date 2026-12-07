## Review of the correction round of M4 task B (the rules that M4 calls)

### 1. What I reviewed
- **Commit:** 159ab16, branch worktree-wf_e397a7dc-305-2.
- **Corrections:** 5f6fede..159ab16.
- **Whole task:** 3926c7d..159ab16.
- **Checkout:** /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m4w1c-b-rules. I changed nothing in it beyond what tools/check.sh generates.
- **My work:** everything is in /tmp/claude-1000/s/255942815893/scratchpad/rc-m4w1-b-rules:
  - one copy of the project, `copy/`, with its build and .dart_tool deleted;
  - my probe, `probes/answers2_test.dart`;
  - the fault lists `*-faults.json` and `n8.json`, the run `faults-run.txt`, and the per-fault logs in `flog/`;
  - the outputs `walk-output.txt`, `answers-output.txt`, `answers2-output.txt`, `dates-actual.json`, `dom/` and `rc/out.json`.

### 2. Checks
- **tools/check.sh in the review checkout:** exit 0.
  - Unit and widget tests: "01:24 +2422 ~1: All tests passed!"
  - "test report: 83 suites, 1 skipped test(s), 1 allowed"
  - "coverage: 6806 of 6987 lines = 97.41%"
  - Linux integration tests: "00:34 +3: All tests passed!", then "PASS"
- **`git status --short`:** empty before tools/check.sh, empty after it, and empty at the end.
- **`python3 -I tools/gate.py M4`:** "M4: 32 requirements, 25 not proven".
  - CHK-19 is "NOT PROVEN".
  - CHK-43, CHK-44, CHK-45, CHK-46, CELL-24, CELL-25 and CELL-26 each give "1 test file(s): test/cells/warning_dates_test.dart".
- **Lint:** `tools/lint/no_numeric_literals.py lib/rules` exits 0. lib/rules uses no `DateTime.now`, no dart:io and no flutter.
- **Files touched:** 3926c7d..159ab16 touches only lib/rules/**, test/rules/**, test/cells/** and docs/step-7/rules.md.
  - Nothing under input_data/, docs/content/, assets/, tools/ or gates.md changed.
  - The sha256 of cell-types.md is still b57fa65c…3eea052.
- **Device part of row M4:** not run. It is not part of this task.

### 3. The numbered corrections

**1. Each day that every answer shares is given (D41 (h)): closed.**
- **The walk of the first review:** I adapted it to the new shape (the implementer's adaptation, which I read line by line) and ran it on 159ab16.
  - Shipped file: "cells 1521 days 3579354 … diffs 0".
  - Invented files: "cells 3703 days 8740230 unchecked-quantity-days 1361106 diffs 0".
  - On the limit day of an open edge it requires the judgement to be the lower of the two answers, with entries "is it higher?" drawn from the questions of the edge and of the levels.
  - A GR4 that cannot be read must give "not judged" with its question.
- **The adapted walk catches faults:**
  - Time before one day late in judgeCellAge: 1,822 differences on the shipped file.
  - Open edge with its limit day given: 64 differences on the invented files.
- **answers_test.dart, rerun:**
  - Open edge, cell installed 2023-07-31: "nearing 2023-12-29 warning; reached not decided (cell-types.Q53) critical". Edge raising gives reached 2024-02-29, edge not raising gives 2024-03-01, and both give nearing 2023-12-29.
  - Level of 0 months: both days are not decided. One answer has no time before and the other has one.
  - GR4 open: "nearing not decided (Q26); reached 2024-02-29".
  - GR5 absent: "level not decided (generalRuleMissing)", both days given.
- **The search for a moved or a missing day:** my probe `answers2_test.dart` compares the open file with each answer, for an open edge at 7 months, at 9, 0, 1 and 2 months edited by the user, for GR4 open (alone and with an open edge), GR5 open (alone and with an open edge), an open level with an open edge, an open side, open hardware and an open number.
  - It checks that a day given is every answer's day, and that "not decided" appears only where the answers differ.
  - Day by day, it checks that judgeCellAge carries an entry not judged where the answers differ, and gives their common warning where they agree.
  - Result: 2,352 entries and 1,933,008 day checks. No returned day is moved by an answer, and no day that every answer gives is missing.
  - Its only 7 differences are D41 (o) itself: a level left wholly undecided, on a cell without its date, gives "not dated Q" where my sampled answers (bound numbers only) would all give AgeNoDate.
- **The scheduler can use the shape without guessing.** It reads:
  - `AgeDated.nearingFrom`: AgeDayGiven(day) to schedule; AgeDayNotDecided to wait for the question; null when no answer leaves a time before;
  - `nearingLevel`: AgeWarningLevel ("at least" when `mayBeHigher` is not empty), or AgeLevelNotDecided;
  - `reachedFrom`, for "shown at once".

  "Not decided" is its own sealed type, apart from null, so an exhaustive switch cannot mistake it for "no notification ever". rules.md 2.9 writes this out. See remark R1 on the day that the type allows to be null.

**2. A solid state sensor without a manufacture date (D41 (o)): closed.**
- **The domain checker's probe on the real generated file:** `compare.py` prints "checks 490 differ 0".
  - What I adapted: only the printing of an entry. A given day prints as the bare date; a level prints as before.
  - Against the domain checker's actual.json, every probe of judgeCellAge and every past-run line is identical, so judgeCellAge is unchanged.
  - Exactly two date entries changed: "missing manuf solid" and "missing both solid". In both, LV8 went from "nodate cellManufactureDateMissing" to "notdated WaitsFor[cell-types.Q2]".
- **The test:** "present behaviour, not decided (Q2, Q4)" exists in test/cells/warning_dates_test.dart and quotes no sentence. Row R13.37 has the same name.
- **Nothing presents Q2 or Q4 as decided:** rules.md 2.9 and 9.59 list them as present behaviour.
- **Fault:** undoing the correction fails the Q2/Q4 test, R13.37 and its table_sync row.

**3. CHK-19 (D41 (m)): closed.**
- gate.py no longer counts CHK-19, as shown above.
- The sentence of L179 stays quoted in the title, with "(the number of its requirement is named by the test of the home screen and the test of the scheduler, decision D41 (m))", and in the header comment.
- The seven other requirements are named beside their sentences. `quote()` checks each one word for word through `expectQuoted`, and the tests pass.

**4. The small points: closed.**
- **R3, the helper compares every age key.** I made three faults that drop levels from the dates in a copy:
  - every level whose id ends in 7 (LV7, LV27): R13 rows fail inside `expectAgeDatesAgree` at age_dates.dart:322 ("Expected: empty, Actual: [(cell-types.LV27, cellAgeNearing, warning)]");
  - a level whose hardware is open: "a level that the dates do not list" (R13.16);
  - LV22 when the cell has its date: 60 failing, 10 with the helper's message.
- **R4, CHK-46.** The expected day comes from `plusMonths` and `monthsOf`, computed in the test from L146, L147 and L151, not from the function it tests. `groupCount` is dropped. `expectWarningDates` probes a year after the limit, and its walk runs to that day.
- **R5 and R6.** rules.md section 1 lists CHK-43 to CHK-46 and CELL-24 to CELL-26 as named, and CHK-19 as quoted only. 2.9 says "from its manufacture date on (R7, rule 8: nothing before it)".

**5. Nothing that was right moved: closed.**
- **Recomputed cases of /tmp/claude-1000/rc-m3-code:** bound 596, tol 172, lin 7076 and age 7056, 0 differences each.
- **Real values with Arnaud's 27 cells:** every output is byte-identical to rv-j-corr/dom. That is d37 393 lines, duration 12, j 392, j-variants 241, ordinary 31, partial 543, and probe 289.
- **gr11_absent_test.dart:** the same output as before (remark R1 of the first review, left as it is).
- **The fifteen faults of the sheet (C1 to C15)**, regenerated with exit 0 each time, all fail warning_dates_test. C15 fails at load, on a `singleWhere`.
- **table_sync** fails on:
  - a changed Result cell of R13.10, R11.66, R13.1 and R13.37;
  - a changed expected value of R13.10 and R13.37.

### 4. The one-line faults (lib/rules, tests run: test/rules, test/cells, test/data/repositories)
Every fault fails at least one test.

| Fault | Failing |
|---|---|
| L1 | 75 |
| L2 | 76 |
| L3 | 115 |
| L4 | 77 |
| L5 | 10 |
| L6 | 69 |
| L7 | 4 |
| L8 | 10 |
| L9 | 21 |
| L10 | 2 (R13.15) |
| L11 | 6 |
| L12 | 75 |
| L13 | 2 (R13.11) |
| L14 | 2 (R13.23) |
| L15 | 14 |
| L16 | 2 (R13.27) |
| L17 | 6 |
| L18 | 6 |

Eight more faults in the lines this round changed:

| Fault | Failing |
|---|---|
| N1, correction 2 undone | 3 |
| N2, open edge with its limit day given | 10 (the helper stops on a null check at age_dates.dart:145) |
| N3, level of 0 months with its nearing day given | 2 (R13.30) |
| N4, GR5 unreadable given a level | 4 |
| N5, GR4 unreadable ignored | 6 |
| N6, low side with an open edge dated | 2 (R13.36) |
| N7, `from` one day late | 12 |
| N9, a level with open hardware dropped | 2 |

### 5. Findings

**Must be corrected before the merge:** none.

**Should be corrected, can come later (wave 4, the scheduler):**
- **S1. Several faults are caught by one R13 row only** (plus its table_sync line): L10, L13, L14, L16, N3, N6 and N9. This was remark R7 of the first review and is still thin.
  - The scheduler wave should add a test per open part that goes through the scheduler's own reading of `ageLimitDates`: open edge, GR4, GR5 absent, 0-month level, low side.
  - Correction: name these cases in the brief of wave 4.

**Remarks:**
- **R1. `AgeDayGiven.day` is nullable for both days.** The code never gives null for `nearingFrom`, and the doc comment says "null only for the day a level is reached".
  - A scheduler that matches `AgeDayGiven(day: final d?)` and treats null as "never" would be safe today, but the type does not hold it.
  - Recommendation for wave 4: assert or test that `nearingFrom` given is never null, or split the type.
- **R2. The helper checks the limit day of an open edge loosely.**
  - It checks the entries "is it higher?" by membership in a set of questions, not as an exact list.
  - My answers2 probe found 0 differences on that day, so this is not a defect today.
- **R3. D35 sits under CHK-46.** The fixtures of the CHK-46 test (manufacture 2023-08-31; solid state 2020-02-29) put the "month before counted from a shortened limit" reading of D35 under a requirement ID. The domain check calls that reading "no source (D35)". It belongs with Arnaud's validation of the cell types sheet, as the domain check said.
- **R4. D41 (o) is implemented for every level left wholly undecided, not only LV8.** This is consistent with D41 (o) and is documented in 9.59.
- **R5. Two of the implementer's decisions are rules for wave 4 to confirm.** rules.md 2.9 now writes two of them as rules for the scheduler: "GR5 that cannot be read: schedules nothing", and "shown at once" compared with `limitDate` when the edge is open. They follow D40 (l) ("cannot be judged schedules nothing") and contradict neither D41 (h) nor REQUIREMENTS.md.

### 6. Requirements without a test, and gaps of the trace
- **Without a test, in task B's scope:** none. CHK-19 is now open on purpose (D41 (m)): the screen and scheduler tests must name it.
- **Gaps of the trace:** G22 is answered by REQUIREMENTS.md L179, as the first review said.

### 7. What I did not review
- Tasks A and C.
- The device part of row M4.
- The domain values one by one: the sheet is unchanged, and the domain-checker's comparison still gives 490 checks, 0 differ.
- R11 beyond the rows of the first review.

### 8. Questions for Arnaud
none

**Verdict: merge**
