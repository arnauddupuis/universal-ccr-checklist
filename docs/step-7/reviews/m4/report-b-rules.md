# Task B of M4, first wave (the rules that M4 calls): finished after the crash

All four items of the task are done and committed. `tools/check.sh` exits 0. The gate test `test/cells/warning_dates_test.dart` exists and names 8 of the 32 requirements of M4. The other 24 belong to tasks A and C and to the screens.

## Checks
- **`tools/check.sh`: exit 0.** Full log: `/tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/d29a6742-d9e0-4921-9cc8-e204baf9f534/scratchpad/m4-b/check-final.log`. Its last lines:
  - `00:22 +2405 ~1: All tests passed!`
  - `test report: 83 suites, 1 skipped test(s), 1 allowed`
  - `coverage: 6771 of 6955 lines = 97.35% (minimum 85%), 75 files under lib/, 7 excluded`
  - Linux integration tests: `00:18 +3: All tests passed!`, then `PASS`.
- **`python3 -I tools/gate.py M4`:** `M4: 32 requirements, 24 not proven`. CHK-19, CHK-43, CHK-44, CHK-45, CHK-46, CELL-24, CELL-25 and CELL-26 are each found in `test/cells/warning_dates_test.dart`.
- **Git:**
  - Worktree: `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_e397a7dc-305-2`, branch `worktree-wf_e397a7dc-305-2`.
  - Started from 3926c7d (main merged in). My predecessor's work was uncommitted on top of it.
  - Ended on 5f6fede. Four new commits: dcb0790, b659b49, 9f385e2, 5f6fede.
  - `git status --short` is empty.

## What I found on disk, and what I did, item by item
Before trusting the files I ran `flutter pub get` (exit 0), `dart analyze lib/rules test/rules` (no issues), the lint (exit 0) and `flutter test test/rules` (`+1178: All tests passed!`). No file had been cut short: `test/rules/support/age_dates.dart` was whole, all 189 lines.

**Item 3: the four findings of the review of the gate of M3.**
- **Found:** the code and the tests were done.
  - Finding 1: `lib/rules/events.dart`, rows R11.66 and R11.67.
  - Finding 2: `ReachNotDecided.mayBeShort` in `durations.dart`, used in `judge_run.dart`; rows R11.68 to R11.70.
  - Finding 3: a time held on each side of each default number, in `data_drives_warning_test.dart`.
  - Finding 4: LIN-18 now quotes L124 in `shipped_levels_test.dart`.
  - Missing: in `rules.md`, the rows cited decisions 9.55 and 9.56, which did not exist yet. R11 rule 6 and section 6 were not updated.
- **Did (commit dcb0790):**
  - Added decisions 9.55 and 9.56.
  - Rewrote the two sentences of R11 rule 6.
  - Added the probe of a time held to section 6 point 2.
  - Added a dated "Corrected for M4" paragraph at the top of `rules.md`.

**Item 1: the dates of the age limits, `ageLimitDates`.**
- **Found:** about half done.
  - The function was written in `cell_age.dart`, with `dayAfter` in `calendar.dart`.
  - The support file `test/rules/support/age_dates.dart` was written: `expectAgeDatesAgree` walks every day of a window and compares the dates with `judgeCellAge`.
  - Missing: the test of the rows, and the table R13 in `rules.md`.
- **Did (commit b659b49):**
  - Wrote `test/rules/r13_age_dates_test.dart` with 29 rows, R13.1 to R13.29, and two extra tests. Each row also compares the dates with `judgeCellAge` on every day from 2019-01-01 to 2027-12-31, or the window the row gives.
  - The rows cover:
    - the three limits (R13.1, R13.2);
    - a manufacture date without a day (R13.3, R13.5);
    - days that do not exist, decision D35 (R13.2, R13.4, R13.6, R13.12);
    - no installation date and no manufacture date (R13.7, R13.8);
    - an open level (R13.9), an open edge (R13.10), an open side (R13.11);
    - an edited level (R13.12, R13.13, R13.27, R13.28);
    - a hardware condition: the option present, absent and open (R13.14 to R13.16);
    - the open shipped-like LV28 (R13.17);
    - GR4 and GR5 open (R13.18, R13.19);
    - an unknown cell type (R13.20);
    - a limit date that does not raise (R13.21);
    - a low side (R13.22);
    - an open cell type in a file of one type and of two types (R13.23, R13.24);
    - a manufacture date that is not a date, and GR6 open (R13.25, R13.26);
    - limits after year 9999 (R13.29).
  - Added section R13 to `rules.md`, the function to its table 2.6, and decisions 9.57 and 9.58.
  - Registered the new file in `table_sync_test.dart`.
  - I first added a clamp for a limit date before the start. The format refuses negative numbers (`not a decimal of the format: no sign`), so that code could never run: I removed it, and R13.28 now tests a level edited to 0 months.

**Item 2: `test/cells/warning_dates_test.dart`.**
- **Found:** not started.
- **Did (commit 9f385e2):** wrote it, 12 tests, on the real generated `assets/checklists/cell-types.json`.
  - Every number of months or years and every level is read out of the quoted sentence: L146, L147, L151, L179 and L135. The expected days are computed in the test with Dart's own `DateTime` and the rule of D35, not with `lib/rules`.
  - For a galvanic cell (from installation, from manufacture, and from a manufacture date without a day) and for a solid state sensor: nothing the day before the month before the limit; the info from its first day to the day before the limit; the warning on the limit day and after. `ageLimitDates` gives the same days, and the two functions agree on every day around them.
  - Missing manufacture date of a galvanic cell (CELL-24, CELL-25, CELL-26): the info on every day, and gone once the date is given.
  - Missing installation date, for both kinds: quotes L135 but names no requirement, since CELL-33 belongs to M3.
  - Named "present behaviour, not decided":
    - (Q2) the solid state age from manufacture is not dated;
    - (Q4) a solid state sensor without manufacture date gets the info;
    - (R4) two tests of a run dated in the past.
  - CHK-19 is proven as far as a rule can: the home screen function (`judgeCellAge`), the checklist function (`judgeRun`) and the notification function (`ageLimitDates`) agree on the same day.

**Item 4: `rules.md` 2.9.**
- **Found:** not started.
- **Did (commit 5f6fede):** rewrote 2.9 for what M4 calls:
  - `judgeCellAge` with `hardwareOptions: unit.hardwareOptions` for the home screen and the screen of a cell;
  - `ageLimitDates` for the notifications, with which entries schedule nothing;
  - what the home screen shows, decision D40 (k): "at least", and a plain "not judged" shown only on the screen of the cell;
  - the info for a solid state sensor without manufacture date, which follows open point O2 while Q4 is open, and R4.

  The references to it in 2.6 and 2.4.4 are updated too.

## The faults
Each was made in the copy `/tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/d29a6742-d9e0-4921-9cc8-e204baf9f534/scratchpad/m4-b/fcopy`. The logs are in `.../m4-b/faults/F*.log` and the script is `.../m4-b/faults/run_faults.py`.

| Fault | What failed | What it printed |
|---|---|---|
| F1: `ageLimitDates` ignores the edge (`reachedFrom = limitDate`) | R13.21; the test of the year 9999 limit | Expected `(LV21, cellAge, critical)`, Actual `(LV21, cellAgeNearing, warning)` |
| F2: the month before starts at the start of the age | 35 tests, including 4 of `warning_dates_test` (CHK-19, CHK-43, CHK-45/46, R4) | Expected `(cell-types.LV1, cellAgeNearing, info)`, Actual `[]` |
| F3: the hardware options are not passed in `ageLimitDates` | R13.14 | Expected the LV21 and LV22 entries; Actual only the LV22 entry |
| F4: an open edge is dated | R13.10 | `Null check operator used on a null value` in `_datesOfLevel` |
| F5: the month before at the level of the limit instead of GR5 | 33 tests, including `warning_dates_test` | Expected `(cell-types.LV1, cellAgeNearing, warning)` against what the judgement gives |
| F6: a time held compared with twice the default duration | `data_drives_warning_test` GR1 and GR2 (finding 3) | `Expected: <false> Actual: <true>`, with reason `cell-types.GR1 at 60, held 60.1 s` and `cell-types.GR2 at 3, held 3.1 min` |
| F7: finding 1 undone in `events.dart` | R11.66 | Expected `critical/timedTestStopped/cell-types.GR11 @R12` and the entry beside it; Actual only `nj cell-types.GR10/generalRuleMissing @R12` |
| F8: `mayBeShort` always true | R11.68, R11.69 | an extra `nj cell-types.GR10/trial.Q81 raise @R12` |
| F9: `open: notDecided` restored in `judge_run.dart` | R11.68, R11.69 | the same extra entry |

## Nothing that was right moved
Both folders still exist. I ran the probes with the scripts my predecessor had set up (`.../m4-b/run_probes.sh` and `.../m4-b/cmp.py`), on a copy of the final tree:
- **Recomputed cases:** bound 596, tol 172, lin 7076, age 7056, 0 differences each.
- **Probe on real values:** every output file is byte-identical to `rv-j-corr/dom`: d37 393 lines, duration 12, j 392, j-variants 241, ordinary 31, partial 543, probe 289 (Arnaud's 27 confirmed cells).

## Decisions taken
- **9.55:** in `judgeEvent`, a rule that is read at the top level is recorded, with the entry "not judged" of the rule that cannot be read beside it, wouldRaise true.
- **9.56:** beside a short role, a duration whose unit alone is open gives an entry "is it higher?" only if the time held can be short under some unit.
- **9.57:** a level gets all its dates or none. An open edge, side, hardware or cell type of a file with several types, or GR4/GR5 that cannot be read, makes the whole level "not dated". Reasons: decision D37, and D40 (l) "schedules nothing".
- **9.58:** the dates are given as first days (`nearingFrom`, `reachedFrom`) plus the limit date. A low side is a shape of its own with no month before. A missing date is `AgeNoDate`, never scheduled. No clock is read.
- An open level, of the level itself or of GR5, moves no date. The lowest level is given with its question ("at least"), under decision D37 (c).
- `ageLimitDates` takes no run date and returns the same thing on every day.

## The API for the next wave (the screens of M4)
1. **The home screen, and the screen of a cell:**
   `judgeCellAge(runCellOf(cell), typeKey, file, today, hardwareOptions: unit.hardwareOptions)`
   - `file` is `await (await context.read<CellRulesData>().currentCellTypes()).asTheyApplyNow()`.
   - `typeKey` comes from `LocalDatabase.cellTypes()`, by `cellTypeId`.
   - Show each warning with its level. Show "at least" its level when an entry "not judged" with `wouldRaise` true and `what == warning.limit.key` sits beside it. Show a plain "not judged" only on the screen of the cell, as "not decided yet".
2. **The notifications and the dates of a cell:**
   `final dates = ageLimitDates(runCellOf(cell), typeKey, file, hardwareOptions: unit.hardwareOptions);`
   For each `e` in `dates.limits` whose `e.schedule` is `AgeDated(:nearingFrom?, :nearingLevel, :reachedFrom)`, schedule on `nearingFrom`, keyed by (cell id, `e.levelKey`, `nearingFrom`). Its level is `nearingLevel.level`, "at least" when `nearingLevel.mayBeHigher` is not empty. Every other kind of entry, and `dates.notDated`, schedules nothing.
3. **For display:**
   - `AgeNotDated(:why)`: `why.question ?? why.reason`.
   - `AgeNoDate(:cause)`: the cell lacks the date that this age counts from.

## Changes needed in files that are not mine
None. `UnitRow.hardwareOptions` and `runCellOf` already exist. The row M4 of `gates.md` is unchanged: I did not rename the test file.

## What I did not do
- No notification scheduling, no screens and no database work: those are tasks A and C and later waves.
- No test names CHK-31 or CHK-32: they belong to M5 and depend on R2 and R4. The tests of a past run are named "present behaviour, not decided (R4)".
- CHK-46 is proven only as far as a rule can: one dated entry per cell and per limit, on the first day of the month before. Sending it once is the scheduler's job.

## Questions for Arnaud
None. R4, Q2 and Q4 remain open as before; their tests are marked "present behaviour, not decided".
