## Review of M4, wave 1, task B (the rules that M4 calls)

### 1. What I reviewed
- **Commit:** 5f6fede, on branch worktree-wf_e397a7dc-305-2. The diff is 3926c7d..5f6fede, in four commits: dcb0790, b659b49, 9f385e2 and 5f6fede.
- **Checkout:** /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m4w1-b-rules. I changed nothing there except what tools/check.sh generates.
- **Copies, probes and faults:** all in /tmp/claude-1000/s/255942815893/scratchpad/rv-m4w1-b-rules/ (`copy/`, `faults.py`, `*-faults.json` with their `.txt` results, `flog/`, `walk-output.txt`, `answers-output.txt`).

### 2. Checks
- **tools/check.sh in the review checkout:** exit 0. Its last lines:
  - "00:53 +2405 ~1: All tests passed!"
  - "test report: 83 suites, 1 skipped test(s), 1 allowed"
  - "coverage: 6772 of 6955 lines = 97.37%". The author reported 6771 lines (97.35%), a negligible difference.
  - Linux integration: "00:30 +3: All tests passed!", then "PASS".
- **`git status --short`:** empty before and empty after check.sh.
- **`python3 -I tools/gate.py M4`:** exit 1, "M4: 32 requirements, 24 not proven". Eight are named in test/cells/warning_dates_test.dart: CELL-24, CELL-25, CELL-26, CHK-19, CHK-43, CHK-44, CHK-45 and CHK-46. The other 24 belong to tasks A and C and to later waves.
- **Lint:** `tools/lint/no_numeric_literals.py lib/rules` exits 0. lib/rules reads no clock (`DateTime.now`) and imports neither dart:io nor flutter.
- **Files touched (item 7):**
  - The diff touches only docs/step-7/rules.md, lib/rules/** (calendar, cell_age, durations, events, judge_run), test/cells/warning_dates_test.dart and test/rules/** (data_drives_warning, r11, r13, shipped_levels, support/age_dates, table_sync).
  - Nothing under tools/, docs/content/, input_data/, assets/ or gates.md changed.
  - The sha256 of cell-types.md is still b57fa65c…3eea052.
- **Nothing that was right moved (item 4).** I ran both sets myself on 5f6fede; both folders still exist:
  - Recomputed cases (copies of /tmp/claude-1000/rc-m3-code: arith_probe, cases.json, cmp.py): bound 596, tol 172, lin 7076, age 7056, 0 differences each.
  - Real-value probes (copies of rv-j-domain/copy/test/probe/*, output redirected to my folder): every file is byte-identical to rv-j-corr/dom. That is d37 393 lines, duration 12, j 392, j-variants 241, ordinary 31, partial 543, and probe 289 (Arnaud's 27 cells).
  - Every line of the lib/rules diff outside `ageLimitDates` is explained:
    - `dayAfter` in calendar.dart is used only by the new function.
    - events.dart is finding 1.
    - `ReachNotDecided.number` and `mayBeShort` in durations.dart, and `mayBeShort` in judge_run.dart, are finding 2.
    - The `format_values` import in cell_age.dart serves the new function.
- **Device parts:** not run. Row M4's `integration_test/cell_notification_test.dart` is not part of this task.

### 3. Findings

**Must be corrected before the merge:** none.

**Should be corrected, can come later**

**S1. An open edge makes the whole level "not dated", so no notification is sent although every answer sends it on the same day.**
- **Where:** lib/rules/cell_age.dart, `_datesOfLevel`, the loop over the open parts (about line 712). The rule is in rules.md 9.57 and R13.10.
- **Proved by running** `copy/test/review/answers_test.dart` (output in `answers-output.txt`). For a cell installed 2023-07-31 with LV21 at 7 months:
  - With the edge open: "not dated cell-types.Q53".
  - Edge raises: "nearing 2023-12-29 …; reached 2024-02-29".
  - Edge does not raise: "nearing 2023-12-29 …; reached 2024-03-01".
  - The same holds for 2023-01-15 (2023-06-15 under both answers) and 2024-02-29 (2024-12-28 under both answers).
  - The time before is counted from the limit date, which does not depend on the edge. Only the degenerate 0-month level differs (no time before when the edge raises).
- **What the other parts do:**
  - An open side, hardware condition, or cell type in a file of two types does move the date: one answer gives a low side or no entry at all. "Not dated" is right for those.
  - `GR5` absent leaves the day known but its level unknown, which D40 (l) "cannot be judged" covers.
- **What each decision asks:**
  - D37 ("a date only where every answer gives the same date", which the author cites) asks for `nearingFrom` here.
  - D40 (l), read literally ("A limit that the sheet left open … schedules nothing"), asks for nothing.
  - Neither says what to do with a limit open in a part that moves no date. On that point D40 (l), read literally, contradicts D37 and L179 ("The notification is sent once per cell and per limit, when the month before the limit starts.").
- **Consequence:** on those days `judgeCellAge` already gives `cellAgeNearing` (R7.39), so the home screen shows the warning but no notification is scheduled. That breaks the "on the home screen … and as a notification" of L179, and a diver misses a notification that every answer sends.
- **Reach:** only a draft sheet. LV1, LV2 and LV7 all write "at or above".
- **Correction:** give `nearingFrom` and `nearingLevel` when they are the same under every answer, and make `reachedFrom` "not decided" with its question. The main session should also say whether D40 (l) means a whole open limit or any open part. Do it before the wave that writes the scheduler, because it changes the shape of `AgeDated`.

**S2. CHK-19 is counted proven by a test that cannot prove it.**
- **Where:** test/cells/warning_dates_test.dart, line 313.
- **What the test does:** it shows that `judgeCellAge`, `judgeRun` and `ageLimitDates` agree on the first day of the time before.
- **What the requirement asks:** CHK-19 is "The warning is shown on the home screen, during the checklist and as a notification". gates.md line 45 gives M4 "on the home screen and as a notification".
- **The risk:** gate.py now counts CHK-19 as proven (I read the gate.py output), so it will not flag a missing home-screen or notification test later.
- **Correction:** drop "CHK-19" from this title now, so gate.py keeps it open until the widget test of the home screen and the device notification test name it. Or keep it, and have the brief of the screens wave and the gate reviewer require those tests. Due before the gate of M4.

**Remarks**

**R1. Decision 9.55 can record a key that one answer would not give, and says "is it higher?" beside a critical warning.** Proved by running `copy/test/review/gr11_absent_test.dart`:
- With GR11 absent, GR10 critical and both roles short, the result is `critical/timedTestStopped/cell-types.GR10` plus `nj cell-types.GR11/generalRuleMissing raise`.
- Under the answer GR11=critical, the row is keyed `GR11` instead (R11.63: at equal levels the check's rule keeps the key).
- The level and the cause are the same under every answer, so D37 (b) holds for them, but the recorded `limit_key` is not the same under every answer.
- The entry also says `wouldRaise` true beside a critical, where nothing can be higher, so a screen would show "at least critical". R11.60 does the same, so this follows precedent.
- Only a cell types file without GR10 or GR11 reaches it.

**R2. A level whose `GR4` or `GR5` cannot be read loses its known limit day.** The whole level becomes `AgeNotDated` (9.57), although `reachedFrom` is the same under every answer. The screen of a cell then cannot show it. This is harmless for notifications.

**R3. The repository helper `expectAgeDatesAgree` checks less than it could** (test/rules/support/age_dates.dart lines 117–143):
- It skips, on every day, any quantity that has a not-dated level.
- It filters the warnings of `judgeCellAge` to the keys that `ageLimitDates` listed, so a level wrongly dropped by `ageLimitDates` is caught only by a row's Result cell.
- My own walk (below) compares every age key and found nothing. I recommend comparing all age-level keys of the file.

**R4. The CHK-46 test computes part of its expectation from the function it tests.** Line 431 computes the expected `nearingFrom` from `schedule.limitDate`, which is `ageLimitDates`' own output. The limit date is checked independently in `expectWarningDates`. "Sent once" is the scheduler's part, and no rule can prove it.

**R5. Section 1 of rules.md (line 95) is not updated.** It still lists only CHK-43 to CHK-45 and CELL-24 to CELL-26, but R13 names CHK-46 and the gate test also names CHK-19 and CHK-46.

**R6. One wording slip in 2.9.** It says "every solid state sensor with a manufacture date gives `nj LV8/Q2` on every day". Under R7 rule 8, that is from the start of its age on, not every day.

**R7. Several faults are caught by a single R13 row only** (plus table_sync): L8, L10, L13, L14, L16 and L17 in the list below. They are covered, but thinly.

### Item 1: `ageLimitDates` against `judgeCellAge`, day by day
- **Purity:** the function takes no date, reads no clock, and the lint passes.
- **My own walk** is `copy/test/review/walk_test.dart`, with its output in `walk-output.txt`. On each day it compares the whole age output of `judgeCellAge` for every age key of the file:
  - each warning (key, cause, level);
  - each "is it higher?" entry;
  - the missing-date warnings and their entries;
  - entries with `what` null;
  - for a not-dated level, that `judgeCellAge` says the same question or reason on some day.
- **Window:** every day from 2 months before the first date to 2 months after the last limit.
- **Cells on the real generated cell-types.json:**
  - Installation on every day of 2023-12, 2024-01, 2024-02 (29 February included), 2024-03 and 2024-04.
  - For each, a manufacture date with a day (the same day, and 2 months earlier, which gives invalid dates such as 2024-02-30), without a day, and none; plus no installation date.
  - Each cell as galvanic and as solid state, and one unknown type.
  - Result: 1,521 cells and 3,579,354 days. 1,441,544 quantity-days were skipped because a level of that quantity is not dated (LV8/Q2, or a manufacture date that is not a date). **0 differences.**
- **Cells on invented files:** 16 installation days (the 29th, 30th and 31st and 29 February among them), times the same date variants, times 23 files:
  - the default file; GR4 at 1 month and at 1 year; LV21 edited to 9 months;
  - a hardware condition with the option present and absent; hardware open;
  - an open number, unit, edge, level and side;
  - edge "above"; a low side; cell type open in a file of two types; a whole limit open;
  - GR5, GR4, GR6, GR7 and GR12 open; GR6 at 31; GR5 critical above an info level;
  - an unknown type.
  - Result: 3,703 cells and 8,740,230 days. 2,110,180 quantity-days were skipped as not dated. **0 differences.**
- **The walk does detect faults:** with the time before one day late in `judgeCellAge`, it reports 1,822 differences on the real file and 4,808 on the invented files.
- **D37 search:** I found no case where a returned date is moved by some answer. An open level and an open GR5 give the same days under all three answers, with "at least". The one case of no date where every answer gives the same date is the open edge (S1).

### Item 2: rules.md and the tests stay in sync
Each fault fails test/rules/table_sync_test.dart:
- the Result cell of R13.10 changed in rules.md;
- the expected value of R13.10 changed in r13_age_dates_test.dart (also fails R13.10 itself);
- the Result cell of R11.66 changed;
- one date in the Result cell of R13.1 changed.

### Item 3: the four points left by the review of the gate of M3
All four are closed:
- **Finding 1:** I reran that review's probe T2 and now get `critical GR11` plus `nj GR10/generalRuleMissing raise`.
  - Undoing the fix fails R11.66.
  - Widening it to any readable level fails R11.67.
- **Finding 2:** probe T4 now gives `critical GR11` alone.
  - `mayBeShort` always true fails R11.68 and R11.69.
  - Always false fails R11.49, R11.56, R11.58 and R11.59.
- **Finding 3:** comparing every time held with one minute, or with twice its number, fails data_drives_warning_test for GR1 and GR2.
- **Finding 4:** LIN-18 now quotes L124, "The 75% is judged on the value shown with 2 decimals."; L121 is quoted without a number.

### Item 5: the gate test against faults in the sheet
I made each fault in a copy of docs/content/cell-types.md and regenerated the assets with tools/content/generate.py. Generation exited 0 every time, and warning_dates_test failed every time:
- C1: LV1 12 months → 13 months
- C2: LV2 18 months → 17 months
- C3: LV7 5 years → 6 years
- C4: GR4 1 month → 2 months
- C5: GR5 info → warning
- C6–C8: "at or above" → "above" for LV1, LV2 and LV7
- C9: LV1 warning → critical
- C10: LV7 warning → info
- C11: GR6 28 → 27
- C12: GR7 info → warning
- C13: GR12 info → warning
- C14: LV2 months → years
- C15: LV1 moved to CT2

Other checks of the gate test:
- Every named sentence is quoted word for word (`expectQuoted`).
- The tests of a past run are named "present behaviour, not decided (R4)", quote no sentence and contain no requirement ID. Q2 and Q4 are named the same way.
- No ID of another milestone appears in the new test files.

### Item 6: rules.md 2.9 against D40 (k) and (l) and the code
- The calls name `hardwareOptions` (D40 (k)), and `ageLimitDates` serves the notifications.
- The home screen shows "at least" only beside a `wouldRaise` true entry with the same `what` and key, which the code gives. Plain entries and those with `what` null are kept off it.
- The Q4 behaviour is stated as present behaviour, not decided.
- The names it cites exist on this commit: `CellRulesData`, `asTheyApplyNow`, `runCellOf`, `UnitRow.hardwareOptions` and `LocalDatabase.cellTypes()`.
- The only point against D37 is S1.

### Item 8: one-line faults in a copy of lib/rules
I ran test/rules, test/cells and test/data/repositories after each fault. Every fault fails at least one test:

| # | Fault | Failing |
|---|---|---|
| L1 | time before one day late (`ageLimitDates`) | 62 failing (warning_dates CHK-19/43/45/46, R4) |
| L2 | time before one day late (`judgeCellAge`) | 63 failing |
| L3 | limit day excluded (`judgeCellAge`) | 96 failing |
| L4 | limit day excluded (`ageLimitDates`) | 57 failing |
| L5 | the 28 replaced by the 1st | 10 failing (warning_dates "no day", R7.11, R7.12, data_drives GR6) |
| L6 | last day of the month rule dropped in `addCount` | 54 failing |
| L7 | last day dropped for the day of GR6 | 4 failing (R7.28, R13.5 and their table_sync) |
| L8 | open edge read as raising (`ageLimitDates`) | 2 failing (R13.10) |
| L9 | open edge read as raising (`judgeCellAge`) | 11 failing (R7.38, R7.44, R7.45, closing_record) |
| L10 | hardware condition ignored (`ageLimitDates`) | 2 failing (R13.15) |
| L11 | hardware condition ignored (`judgeCellAge`) | 4 failing (R7.41, R13.16) |
| L12 | time before at the level of the limit instead of GR5 | 60 failing |
| L13 | open side read as high | 2 failing (R13.11) |
| L14 | open cell type read as applying | 2 failing (R13.23) |
| L15 | `dayAfter` wrong at the end of a month | 4 failing |
| L16 | time before not clamped at the start | 2 failing (R13.27) |
| L17 | GR4 open ignored | 2 failing (R13.18) |
| L18 | a missing date given as not dated | 6 failing |

### 4. Requirements without a test, and gaps of the trace
- **Without a test:** none for task B's scope. CHK-19 is named without being proven (S2). CHK-46's "once" and CELL-24/25's "tells the user" are proven only as far as a rule can.
- **Gaps of the trace:** G22 (requirements-trace.md section 4) touches this milestone, and REQUIREMENTS.md L179 now answers it.

### 5. What I did not review
- The device part of row M4.
- Tasks A and C.
- The domain values one by one, which is the domain-checker's job (the sha of cell-types.md is unchanged).
- R11 rows other than R11.66 to R11.70.

### 6. Questions for Arnaud
None.
