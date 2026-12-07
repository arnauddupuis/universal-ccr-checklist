The five corrections are done in one new commit, 159ab16, on top of 5f6fede. `tools/check.sh` exits 0 on that commit and the tree is clean. Every probe I was asked to run again gives what it gave before, apart from the changes the corrections were meant to make.

## Checks
- **`tools/check.sh` on 159ab16:** exit 0. Full log: `/tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/d29a6742-d9e0-4921-9cc8-e204baf9f534/scratchpad/m4-b/check-corr1.log`. Last lines:
  - `00:34 +2422 ~1: All tests passed!`
  - `test report: 83 suites, 1 skipped test(s), 1 allowed`
  - `coverage: 6805 of 6987 lines = 97.40% (minimum 85%), 75 files under lib/, 7 excluded`
  - Linux integration tests: `00:22 +3: All tests passed!`, then `PASS`
- **`python3 -I tools/gate.py M4`:** `M4: 32 requirements, 25 not proven`. It was 24 before. CHK-19 is now `NOT PROVEN`, which correction 3 intends. CHK-43 to CHK-46 and CELL-24 to CELL-26 are still found in `test/cells/warning_dates_test.dart`.
- **Commits:** started from 5f6fede, ended on 159ab16. It is one commit because the change of shape of correction 1 breaks the compilation of every test file that reads it, so the corrections could not stand apart.
- **`git status --short`:** empty, before and after `check.sh`.

## The corrections

### 1. Each day that every answer shares is given (D41 (h); RULES S1 and R2): done, 159ab16
- **Code:** in `lib/rules/cell_age.dart`, `_datesOfLevel` now works out the day the limit is reached and the time before under each answer of the edge, then keeps each day separately.
  - **An open edge:** the day the time before starts is given; the day the limit is reached is "not decided" with the question of the edge. Exception: when one answer leaves no day for a time before and the other leaves one (a level of 0 months, R13.30), that day is not decided either.
  - **GR4 that cannot be read:** the day the time before starts is not decided, with its question or reason; the day the limit is reached is still given.
  - **GR5 that cannot be read:** the day is given, its level is not decided, and the day the limit is reached is given.
  - **An open side, hardware condition or cell type:** the whole level is not dated, as before.
  - **An open edge on a bound low:** not dated, as before (see "Decisions taken").
- **Rows:** R13.10 and R13.18 are changed. R13.30 to R13.36 are added: edge on a 0-month level, GR5 absent, GR4 absent, edge with GR5 absent, edge with GR4 open, the limit day where the reached level is the lower one, a low side with an open edge.
- **rules.md:** R13 rule 1 is rewritten, decision 9.57 is rewritten, 9.58 is completed, and 2.6 and 2.9 follow.
- **Faults (in a copy, each undone after its run):**
  - G1 (the edge put back in the "not dated" loop): R13.10, R13.30, R13.33, R13.34 and R13.35 fail. The test printed `Expected 'cell-types.LV21 nearing 2023-12-29 warning; reached not decided (cell-types.Q53) critical'` and got `not dated cell-types.Q53`.
  - G2 (GR4 that cannot be read makes the whole level not dated): R13.18, R13.32 and R13.34 fail.
  - G3 (GR5 that cannot be read makes the whole level not dated): R13.31 and R13.33 fail.
- **The repository's walk:** passes on every R13 row and on the shipped file. It now also checks the "not decided" days. On the limit day of an open edge, it checks the warning (the lower of the two answers) and that each "is it higher?" entry is one of the questions of the edge and of the two levels. It does not check their exact list.
- **The reviewer's walk (`walk_test.dart`), run again on 159ab16:**
  - Shipped file: `cells 1521 days 3579354 ... diffs 0`.
  - Invented files: `cells 3703 days 8740230 ... diffs 0`.
  - The quantity-days it skips on the invented files fell from 2,110,180 to 1,361,106, because fewer levels are now "not dated".
  - I adapted it to the new shape, in a copy at `/tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/d29a6742-d9e0-4921-9cc8-e204baf9f534/scratchpad/m4-b/rv/walk_test.dart`; each change is marked `ADAPTED`:
    - it reads the new `AgeDay` and `AgeLevel` fields;
    - on the limit day of an open edge it checks the questions loosely, as above;
    - a level without its date may be "not dated Q" when its whole limit is undecided (correction 2).
- **`answers_test.dart`, run again:** an open edge on a cell installed 2023-07-31 now prints `cell-types.LV21 nearing 2023-12-29 warning; reached not decided (cell-types.Q53) critical`. Before it printed `not dated cell-types.Q53`. GR5 absent prints `nearing 2023-12-29 level not decided (generalRuleMissing); reached 2024-02-29 critical`, and GR4 open prints `nearing not decided (cell-types.Q26) warning; reached 2024-02-29 critical`.

### 2. A solid state sensor without manufacture date (D41 (o); DATES S1): done, 159ab16
- **Code:** in `ageLimitDates`, a level whose whole limit the sheet left undecided gives `AgeNotDated(WaitsFor(q))` even when the cell lacks the date of its age. `judgeCellAge` is unchanged.
- **Tests:**
  - A new test, "present behaviour, not decided (Q2, Q4)", on the real generated file. `ageLimitDates` gives LV8 not dated with the question read from the file (Q2). `judgeCellAge` gives the info of GR7 and nothing about LV8, on three days. The walk agrees.
  - Row R13.37 pins the same thing on an invented file.
- **rules.md:** decision 9.59 is added. 2.9 lists this under "Open questions that this shows as decided".
- **Fault G4** (the check removed): the new test and R13.37 fail. The test printed `Expected: AgeNotDated[WaitsFor[cell-types.Q2]]  Actual: AgeNoDate[cellManufactureDateMissing]`.
- **Domain-checker probe, run again:** `compare.py` prints `checks 490 differ 0`. I adapted only its printing function (`sched`), so that a given day prints as before. Against its earlier `actual.json`, exactly two cases changed, both from correction 2: "missing manuf solid" and "missing both solid", where LV8 went from `nodate cellManufactureDateMissing` to `notdated WaitsFor[cell-types.Q2]`. Every probe of `judgeCellAge` and the past-run lines are identical.

### 3. CHK-19 is no longer named (D41 (m); RULES S2): done, 159ab16
- The ID "CHK-19" no longer appears in `test/cells/warning_dates_test.dart`.
- The sentence of L179 stays quoted, and the title and the header say that the test of the home screen and the test of the scheduler will name the requirement.
- Fault: putting `CHK-19` back in the title in a copy makes gate.py print `M4 CHK-19: 1 test file(s)` and `24 not proven`. Undone, it prints `NOT PROVEN`.

### 4. The small points: done, 159ab16
- **RULES R3.** `expectAgeDatesAgree` now compares every age level of the file on every day.
  - It no longer skips a quantity because one of its levels is not dated.
  - A level that the dates do not list must give nothing.
  - A not-dated level may give the warning only if it is not lower than what the dated levels give.
  - Fault G5 (a level whose hardware is open dropped from the dates): R13.16 now fails inside the walk, printing `... : a level that the dates do not list` with `NotJudged[... cell-types.LV21, WaitsFor[cell-types.Q55]]`. Before, only the row's Result cell would have caught it.
- **RULES R4 and DATES R3.**
  - The CHK-45/CHK-46 test computes each limit day and its notification day from its own sentence (L146, L147, L151) and the fixture dates, driven by the three words read from L179.
  - The `groupCount` assertion is dropped.
  - `expectWarningDates` probes a year after the limit, and its walk runs to that day.
  - Fault G6 (the limit date of `ageLimitDates` one day late): the new CHK-46 test fails with `Expected AgeDayGiven[2024-12-31] Actual AgeDayGiven[2025-01-01]`. The same fault in the code and tests of 5f6fede leaves the old CHK-46 test passing (`+1: All tests passed!`).
  - Fault G7 (`judgeCellAge` drops a warning from the next calendar year on): 6 tests fail, `expectWarningDates` among them, `on 2026-01-31` expected `cellAge warning`. The old tests at 5f6fede also catch it, through the walk of the Q2 test, so this fault does not show that the year-after probe was missing.
- **RULES R5.** Section 1 of rules.md now lists what the tests of M4 name: CHK-43 to CHK-46 and CELL-24 to CELL-26. It says that CHK-19 is quoted without being named.
- **RULES R6 and DATES R2.** 2.9 now reads "from its manufacture date on (R7, rule 8: nothing before it)".

### 5. Nothing that was right moved: done
These were run on a copy of 159ab16 with `run_probes.sh` and `cmp.py`:
- **Recomputed cases (`/tmp/claude-1000/rc-m3-code`):** bound 596, tol 172, lin 7076, age 7056, 0 differences each.
- **Real values with Arnaud's 27 confirmed cells:** every file is byte-identical to `rv-j-corr/dom` (d37 393 lines, duration 12, j 392, j-variants 241, ordinary 31, partial 543, probe 289).
- **The domain-checker comparison:** see correction 2 (`checks 490 differ 0`).
- **`gr11_absent_test.dart`:** unchanged output. Remark R1 is not part of this round.

## Decisions taken
- **`AgeDated` gains `from`,** the start of the age, so that a caller and the walk know where a "not decided" time before begins.
- **When both GR4 and the edge make the day the time before starts unknown,** it is named by GR4's question or reason.
- **A bound low with an open edge stays "not dated":** its last day moves, it has no meaning for an age in REQUIREMENTS.md, and it announces nothing.
- **GR5 that cannot be read:** in 2.9 I wrote that the scheduler schedules nothing. `judgeCellAge` gives only "not judged" on those days, so the home screen shows nothing either. This is a proposal for the scheduler wave.
- **"Shown at once" when the day the limit is reached is not decided:** 2.9 says to compare today with `limitDate`, the earlier of the two possible days. Also a proposal for the scheduler wave.
- **Only a whole limit left undecided** gives "not dated" without its date (correction 2). A level with only an open number, for example, still gives `AgeNoDate`.
- **Rows of present behaviour quote no sentence:** `AgeRow` skips `expectQuoted` for them (R13.37), as D40 (p) asks.

## What changed in the API that the next wave must use
- **`AgeDated` now holds:**
  - `from`, `limitDate`;
  - `limitDateRaises`: `bool?`, null when the edge is open;
  - `reachedFrom`: `AgeDay`, either `AgeDayGiven(day)` (day null: never reached) or `AgeDayNotDecided(why)`;
  - `reachedLevel`: `AgeWarningLevel`;
  - `nearingFrom`: `AgeDay?`, null when no answer leaves a time before;
  - `nearingLevel`: `AgeLevel?`, either an `AgeWarningLevel` or `AgeLevelNotDecided(why)`;
  - `editedByUser`.
- **The scheduler, for each `e` in `ageLimitDates(...).limits`:** schedule on `d` when all three hold:
  - `e.schedule` is `AgeDated`;
  - its `nearingFrom` is `AgeDayGiven(day: d)`;
  - its `nearingLevel` is `AgeWarningLevel(level: l, mayBeHigher: q)`.

  The level is `l`, "at least" `l` when `q` is not empty. The key is (cell, `e.levelKey`, `d`). Everything else schedules nothing.
- **The screen of a cell:** each day and each level, or "not decided yet" with `why.question ?? why.reason`.
- 2.9 of rules.md writes this out in full.

## Changes needed in files that are not mine
None. Under D41 (m), the brief of the screens and scheduler wave, and the review of the gate of M4, must ask for a test that names CHK-19; that belongs to the main session.

## What I did not do
- Remark R1 of RULES (decision 9.55), as the task says.
- I did not run the reviewer's `faults.py` again: it backed remark R7 (thin coverage), which is not in this round.
- I did not run the adapted reviewer walk against a fault, so I have not shown that the adapted walk still detects one.
- The scratch folder keeps one copy (`cur`), with its `build` and `.dart_tool` deleted; it is 92M now.

## Questions for Arnaud
none
