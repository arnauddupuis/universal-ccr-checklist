## M3 closing review: the closing of a run, the shipped content outside a run, and the three checks of gate 2

Nothing has to be corrected before the merge. I found four things to correct later and a few remarks.

### 1. What I reviewed
- **Commit:** 18aaf0f (branch worktree-wf_ae789bdb-c8d-1), diff `d5a2d78..18aaf0f`, 47 files.
- **Checkout:** /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m3-closing (detached).
- **Probes:** in a copy of that checkout, /tmp/claude-1000/rv-m3-closing/copy. Scripts, logs and outputs are under /tmp/claude-1000/rv-m3-closing/.

### 2. Checks
- **`tools/check.sh`, in the review checkout:** exit 0. Last lines: "00:30 +3: All tests passed!", "PASS". Coverage line: "6336 of 6498 lines = 97.51%". The lint step ran its 12 tests, OK. `git status --short` was empty before and after.
- **`python3 -I tools/gate.py M3`:** "M3: 45 requirements, 0 not proven", exit 0.
- **The other milestones:** `gate.py` gives the same output in the review checkout and in the main checkout for M0, M1, M2 and M4 to M11. No test of the diff names a requirement of another milestone.
- **Item 1, what must not have moved:** `git diff d5a2d78 18aaf0f -- lib/data/db/schema.drift drift_schemas test/data/db/kept lib/data/db/run_hash.dart` is empty. `test/data/migration_test.dart`, which verifies the kept file, passed inside check.sh.
- **Not run:** nothing in this lens needs a device.

### 3. Findings

#### Must be corrected before the merge
None.

#### Should be corrected, can come later

**S1. The data-drives test moves only numbers, never the level, the side or the edge of a level. Before the gate of M3.**
- Where: `test/rules/data_drives_warning_test.dart`, `probeMillivolts`, `probeAge` and `probeLinearityLimit`, near lines 210-330.
- What is wrong: each probe filters on `w.level == b.level.valueOrNull` of the file as shipped, and changes only `number`.
- Proved by running, on the copy, in `lib/rules/limits.dart`: `limit.unit.valueOrNull == FormatUnit.percent ? WarningLevel.critical : limit.level.valueOrNull!`.
  - With that constant, `data_drives_warning_test`, `shipped_levels_test` and all of `test/rules` plus `test/data/repositories` pass.
  - The same line with `WarningLevel.info` fails (the LV9 probe and LIN-19), so the line is live.
  - So code that ignores the level of the linearity in the file would go unnoticed until the sheet changes it.
- The fault with a constant side, and the one with a constant edge, were caught only by the invented tables of `r07` and `r09`, not by gate 2.
- What did move the judgement, proved: a constant divisor, a constant for the months of an age, and a constant linearity limit each fail `data_drives_warning_test`.
- Correction: for each level and each part limit, also change the level (every other `WarningLevel`), the side and `numberRaises` in the copy. Expect the warning to move with each change, as `probeLevelRule` already does for GR5, GR7, GR8 and GR9.

**S2. An abort is refused whenever the judgement throws. Before M7, which calls `RunCloser`; the main session decides.**
- Where: `lib/data/repositories/run_closer.dart` lines 67-90, and `_closeWith` in `drift_local_database.dart`.
- Why it matters: REQUIREMENTS.md L173 says "The diver can abort at any moment", and the brief says "An abort is never stopped by its warnings nor by its reason".
- The author lists `FrozenRunException`, a warning row that the schema refuses, and a failure of SQLite. A further path is missing from that list: any exception thrown by `judgeRun` (a bug).
- Proved by running: `abortRun(run, warnings: (_) => throw StateError(...))` gives "status inProgress, warnings 0".
- The diver's only way out is then to cancel, and a cancelled checklist is not recorded (L168).
- Verdict: rolling back is the right side for a completion. For an abort it contradicts the brief.
- Correction: decide it in database.md. My recommendation:
  - when `warningsAtClosing` throws during an abort, the abort still closes the run;
  - it records one row of a new cause word, for example `notJudgedAtClosing` (`cause` is free text with `length > 0`, so the schema needs no change, but rules.md 2.4.2 has to add the word);
  - so the record never reads as "no warning";
  - plus a test in which the rules throw and the abort is recorded.
- The other paths I checked:
  - a refused reason (U+FEFF) gives `AbortReasonRefusedException`;
  - an empty reason, a reason of NUL, and a reason of 100000 characters are all accepted;
  - a fault after the closing update (injected in `_close` before the read-back) leaves the run unchanged with 0 warnings, and the abort that follows succeeds.

**S3. The source test can be bypassed through a wrapper inside `lib/data/db`. Before the gate of M3.**
- Where: `test/data/repositories/run_closer_test.dart` line 548, which skips every file under `lib/data/db/`.
- Proved by running: I added `lib/data/db/zz_finish.dart` (`extension Finish on LocalDatabase { Future<void> finish(int id) => completeRun(id); }`) and a caller in `lib/startup` that calls `db.finish(id)`. The test passes, and the run would close with no warnings.
- A direct `db.completeRun(id)` in `lib/startup` fails the test, as it should (proved).
- A tear-off and a call through `dynamic`: read only. The test matches the bare names in the source text, so both are caught.
- Correction: exclude only `lib/data/db/local_database.dart`, `drift_local_database.dart` and the generated files. Also assert that no file of `lib/data/db` other than those two names the closing methods.

**S4. The lint lets some domain values through. Before the gate of M3; it is cheap.**
- Proved by running, each fault alone, appended to a copy of `lib/rules/limits.dart`:
  - refused (exit 1): `75`, `0.21`, `9.5`, `0xC`, `1e1`, `.5`, `7_5`, `-1`, `'75'`, `' 75 '`, `r'75'`, `'''75'''`, `'7' '5'`, `"9.5"`, `'${75}'`;
  - comments pass, as they should;
  - let through (exit 0):

| Fault | How likely an honest author is to write it |
|---|---|
| `'aaaaaaaaaaaa'.length` | low |
| `int.parse('0x4B')` | low |
| `int.parse('\x37\x35')` and `'75'` | low |
| `'75%'.split('%').first` | low |
| `'K'.codeUnits.first` | low |
| `DateTime.daysPerWeek * DateTime.daysPerWeek` | moderate |
| `WarningLevel.critical.index` | moderate |

- A constant in a folder that `lib/rules` may import is also out of reach (moderate likelihood). `test/rules/pure_rules_test.dart` pins those imports to `lib/core/numbers`, `lib/core/dates` and `lib/data/format`. Today those folders hold `shownCharacters = 40`, `maxDecimalCharacters = 40`, `maxFormatDepth = 64` and `formatVersion = 1`, none a domain value.
- The allow-list: all 7 entries are arithmetic, not domain values: the hundred of per cent, and the 0, 1 and -1 of a comparison and of a counter. Entries are matched by whole line and counted; a duplicate line fails (proved).
- Correction:
  - also scan the three importable folders and refuse any public numeric constant there that `lib/rules` references, unless it is allowed;
  - add an allow-list of the `DateTime.*` and `Duration.*` names that `lib/rules` may use (today `monthsPerYear`, `january`, `microsecondsPerSecond`, `microsecondsPerMinute`);
  - refuse a string whose content decodes to a number (hex text, escapes).
- The data-drives test (S1) remains the backstop.

#### Remarks

**R1. The closing tests compare the record to itself.**
- Where: run_closer_test FIELD-04, line 257.
- `expected` is computed with `warningsAtClosing`, which uses the same `newWarningOf` that wrote the rows. A field dropped in `newWarningOf` would compare equal to itself, and only the five keys checked by hand are independent.
- My probe compared every recorded row with the `JudgedWarning` of `judgeRun`, field by field, through an independent mapping, after closing the file and opening it again:
  - 13 warnings, all 7 causes (valueLimit, computedLimit, answersRule, failedStep, cellAge, cellAgeNearing, cellManufactureDateMissing);
  - all 5 forms (bound, tolerance, comparison, tolerance between two answers, none);
  - an edited level (source `user`, edited by the user = true);
  - all equal, and the hash verifies.
- No kind of warning is refused by the table or stored changed.
- Correction: add this fixture to FIELD-04 (an edited level, a cell near its age limit, a missing manufacture date, a cell age reached), compared with `judgeRun` directly.

**R2. Races, proved by running.**
- `complete` and `saveValue` started together: the save gets `ClosedRunException`, the record matches the old value, and the hash verifies.
- A save started first, then `complete`: the new value is the one judged.
- Two completes and an abort started together: one succeeds and the two others get `ClosedRunException`; 13 warnings, recorded once.

**R3. The key of a limit (item 2e).**
- Every recorded key resolves in the run's own frozen JSON: by its id, then by the list and the index (proved, 13 of 13).
- The decoder's `isBlockId` refuses `#`, `[` and `]` in an identifier, so a key is never read two ways.
- The same key on two rows is by design and does not stop a reader: `cellAge` and `cellAgeNearing` share the key of the age level, and the cause tells them apart; one level applied to two cells gives two rows, told apart by the value.

**R4. An edited level loses its trailing zeros.**
- Proved: an edit of `40.00` is frozen as `"40"` (the format encoder writes canonical decimals) and recorded with scale 0.
- A typed number keeps its scale: V5 typed `9.0` is recorded as unscaled 90, scale 1.
- The record is consistent with the frozen copy. The sentence in rules.md 2.4.4, "1.50 and 1.5 are written as they were", holds only for typed numbers; say so there.

**R5. rules.md 2.7 says "no conversion of minutes into seconds".**
- `durations.dart` line 61, `asDuration`, converts with `Duration.microsecondsPerMinute`. That is arithmetic, not a domain value, but the sentence should say it.

**R6. Item 6: what M4 calls to judge the age of the cells today.**
- M4 calls `judgeCellAge(RunCell, typeKey, await (await data.currentCellTypes()).asTheyApplyNow(), today, hardwareOptions:)`.
- Missing for that:
  - `CellRulesData` is not provided to the widget tree: `lib/app.dart` line 106 provides only `ApplicationData`.
  - The mapping from a `CellRow` to a `RunCell` (a manufacture date with or without day becomes a `MonthDate`) exists only inline in `judgementInputOf` (`run_closer.dart` lines 138-150).
  - No helper turns a `cellTypeId` into a type key.
- Correction: expose `runCellOf(CellRow)` beside `judgementInputOf`, so that the home screen and the closing map a cell the same way.
- `asTheyApplyNow` reads `currentLevels()` and `cellTypes()` in two separate reads, outside one transaction. Harmless today.

**R7. The test of the shipped values (item 4).**
- Proved by running. Each change below, made alone on a copy of `docs/content/cell-types.md` and generated into the copy's assets, fails `shipped_levels_test`, in the test of its own requirement:
  - LV3 10→11, LV4 warning→info, LV5 below→at or below;
  - LV1: 12→13, months→years, at or above→above;
  - LV2 18→19, LV6 35→34, LV6 critical→warning, LV7 5→6 and years→months;
  - the divisor 0.21→0.22, the decimals 2→3, cut→rounded, the linearity 75→76;
  - GR1: 60→61, s→min, maximum→minimum;
  - GR2 3→4, GR3 6→7 h, GR4 1→2, GR5 info→warning, GR6 28→27, GR8 warning→info.
- GR2 kind minimum→maximum: the generator refuses `sidewinder.md` (check 31, "keep going"); with the cell-types.json generated anyway, FIELD-10 fails.
- The other direction, proved: "below 10 mV" changed to "below 11 mV" in a copy of REQUIREMENTS.md only, with the assets left as they were, fails CELL-13 in `expectQuoted`.
- So the expected number is typed once, inside the quoted sentence of the test. That quote is checked word for word against REQUIREMENTS.md, and the number is read out of it by a pattern that holds no digit. It is never read from the sheet.
- Every one of the 9 levels, 4 parts and 9 general rules of the generated file is claimed by exactly one group, and a final test fails otherwise.
- The level the draft leaves undecided, LV8, is asserted as `UndecidedLimit('cell-types.Q2')`.
- The positive check is asserted only as "not a maximum": with two kinds that pins `minimum` (default P30).

**R8. FIELD-04 and FIELD-06 quote L87 and L89 exactly, and prove them.**
- FIELD-06: a run with 4 critical warnings is completed and its hash verifies.

### 4. Requirements without a test, and gaps of the requirements trace
- `gate.py`: 0 of 45 not proven. In my lens, no test names a requirement it does not prove.
- Trace section 4: G10 (abort) is answered by L173. G21 and G23 are answered by L135 and L151. G16 (a run judged at its own date) and G25 (past records keep their warnings) are carried by the frozen copies and by the closing, which judges at the date of the run; the test "a run dated in the past" proves it.
- None of the trace gaps in this lens is left unanswered (REQUIREMENTS.md L250: "The questions of the step 3 report are all answered.").

### 5. What I did not review
- The engine of `lib/rules` against its specification, including whether `judgeRun` can throw on a decoded file (that would feed S2).
- The behaviour of the rules against REQUIREMENTS.md, which is the domain-checker's.
- The tables r01 to r12.
- `tools/lint/tests/` beyond running them.
- The integration tests beyond the run inside check.sh.

### 6. Questions for Arnaud
None.
