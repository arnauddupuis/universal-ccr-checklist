## The last task of M3 (decision D39): report

All seven items, A to G, are done. `tools/check.sh` exits 0 on the last commit, `bf4fe25`, and `gate.py M3` prints "49 requirements, 0 not proven". The 15,900 recomputed cases give 0 differences. Arnaud's 27 confirmed cells are unchanged line for line.

### Evidence
- **`tools/check.sh` on bf4fe25** (log `/tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/d29a6742-d9e0-4921-9cc8-e204baf9f534/scratchpad/m3-j/check3.log`): exit 0.
  - Lint tests: "Ran 385 tests", "Ran 18 tests".
  - Unit and widget tests: "00:25 +2261 ~1: All tests passed!", "test report: 81 suites, 1 skipped test(s), 1 allowed".
  - Coverage: "coverage: 6555 of 6721 lines = 97.53% (minimum 85%)".
  - Linux integration tests: "00:19 +3: All tests passed!", then "PASS".
- **`python3 -I tools/gate.py M3`**: "M3: 49 requirements, 0 not proven".
- **Worktree**: `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_5516d01e-e1a-1`, branch `worktree-wf_5516d01e-e1a-1`.
- **Commits**: started from `b0aab8a`, ended on `bf4fe25`. In between: `83aee4f`, `bc29359`, `95b4957`, `80a971a`, `b3eb9f7`, `1bcc847`.
- **`git status --short`**: empty.
- **`sha256sum docs/content/cell-types.md`**: `b57fa65c479e68e7e12b420668fb2fe435dbf0e954e184711c86867db3eea052`, the same as the draft.
- **Requirement numbers in the added test lines**: every number is one of M3's 49 (CELL-07a, CELL-11a, CELL-33, CELL-34, FIELD-04, FIELD-35, FIELD-57, FIELD-58, LIN-05, LIN-10).

### Items
- **A, done (`83aee4f`).** The sheet was copied with `cp`, and the sha256 matches the draft. The reading copy was regenerated with `sheet.py view` (exit 0). Before any code, `flutter test test/rules` failed exactly the 5 tests named by the sheet check.
- **B, done (`bc29359`).**
  - A time held below the duration of its row is one warning, cause `timedTestStopped`.
  - The level is that of GR11 for a negative or positive check, and of GR10 otherwise. This holds for a maximum and for a default duration too.
  - No time held gives nothing, and a time held equal to the duration gives nothing.
  - A duration the sheet left open gives "not judged" with its question.
  - A role the sheet left open is judged under D37. The reason `heldBelowMinimum` is removed.
  - Tests: R11.13 to R11.16 and R11.27 to R11.43, plus two tests of `shipped_files_run_test.dart` on the real Sidewinder file:
    - R35 held 40 s and R37 held 2 min 59 s: each gives `critical/timedTestStopped/cell-types.GR11`. At their own durations: nothing.
    - R46 held 3 min: `warning/timedTestStopped/cell-types.GR10` plus `nj cell-types.GR11/sidewinder.Q27 raise` (D37 (c): a pre-breathe gives GR10, a check GR11). At 5 min: nothing.
- **C, done (`bc29359`).**
  - A cell without installation date gets the warning of GR12, cause `cellInstallationDateMissing`, once per cell, whatever its type.
  - The levels of its age from installation have nothing to judge. Nothing stays "not judged" for them, because no answer of a level can count an age from no date (R7, rule 7).
  - A cell with neither date gets both warnings (R7.54).
  - The reason `noInstallationDate` is removed.
  - Tests: R7.9, R7.34, R7.51 and R7.53 to R7.58, R7.63, plus CELL-33 on the shipped file.
- **D, done (`bc29359`).**
  - The rule gives the GR13 warning (cause `solidStateReadsZero`) only when the frozen type of the cell is of the kind `solidState`, the value is the reading in air, and `isZero` holds.
  - It is its own thing judged, next to the limits and levels of the value.
  - A kind left open is judged under D37 (d). An unknown type gives `cellTypeUnknown`; a value about no cell gives `noCell`.
  - `zeroDivisor` stays.
  - rules.md R4, rule 7 says what "the reading in air" is, with a worksheet and without one.
  - Tests: R4.21 to R4.33 and R8.6, plus CELL-34 on the real file.
- **E, done (`bc29359`).**
  - A general rule whose value is a level and that the sheet left open now has the three levels as answers: GR5, GR7 and GR8 to GR13. Info is recorded, and "is it higher?" names that rule's own question.
  - With the tick or the role also open, both questions are named (decision 9.40).
  - The R5 table is corrected.
  - Tests: R7.55, R7.59 to R7.61, R10.8, R10.13, R10.15, R10.16, R11.37, R11.39, R4.31.
- **F, done (`80a971a`, `b3eb9f7`).**
  - N1 and D39 (7): rules.md 2.4.4 is rewritten, row R7.62 is added, and the D37 sentence is limited to when GR5 is not above the level of the limit.
  - N2: `candidates` is removed.
  - N3: the oracle now records the keys where some answer gives nothing, and asserts that no recorded warning carries one.
  - N4: row R8.35 and a variant with the hardware condition open.
  - N6: decisions C and F are cited as D38 (C) and D38 (F), and 9.3 is rewritten.
  - F2 and F3: database.md refers to 2.4.4; rules.md 2.9 says "at least" for M4; 2.4.4 says that any "not judged" entry means the level may be higher.
  - F4: R7, rule 3.
- **G, done (`b3eb9f7`, `bf4fe25`).**
  - O5, O7 and O10 are settled, each with its sentence and requirement.
  - Every sentence on the review's list is corrected.
  - GR10 to GR13 are in 2.5 and in table F.
  - `shipped_levels_test.dart` claims GR10 to GR13, reading the level word out of each sentence (FIELD-57 warning, FIELD-58 critical, CELL-33 info, CELL-34 critical).
  - `data_drives_warning_test.dart` has a probe for each of the four.
  - `closing_record_test.dart` records one row of each new cause and compares it after the file is reopened, with the hash verified.

### Rows of the decision tables
- **Changed, 11 rows (old → new):**
  - R4.7: "the kind is not read" → "the kind does not choose the levels". Words only; the result is unchanged.
  - R7.9: `nj LV21/noInstallationDate` → `critical/cellInstallationDateMissing/GR12`; requirement CELL-10 → CELL-33.
  - R7.34: `nj LV21/Q46` → GR12.
  - R7.51: `nj LV21/noInstallationDate` → GR12.
  - R8.6: zeroDivisor alone → `warning/solidStateReadsZero/GR13 @R8.C1 c2` plus zeroDivisor.
  - R10.8: `nj GR9/Q28` → `info/failedStep/GR9` plus `nj GR9/Q28 raise`.
  - R10.13: `nj GR8/Q34` → `info/failedStep/GR8` plus `nj GR9/Q34 raise` plus `nj GR9/Q28 raise`.
  - R11.13: `nj R11/heldBelowMinimum` → `warning/timedTestStopped/GR11`.
  - R11.14: nothing → nothing.
  - R11.15: nothing → `warning/timedTestStopped/GR11`.
  - R11.16: nothing → nothing.
  - R11.13 to R11.16 now name FIELD-57 or FIELD-58 instead of none.
- **Added, 45 rows:** R4.21 to R4.33, R7.53 to R7.63, R8.35, R10.15 to R10.17, R11.27 to R11.43.
- **Removed:** none (252 rows before, 297 now).

### Faults
Each fault was made in `/tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/d29a6742-d9e0-4921-9cc8-e204baf9f534/scratchpad/m3-j/copyf`. Script: `faults.py`; results: `faults-1.json`, `faults-C2.json`, `faults-D7-B8.json`. Every fault fails at least one test.

| Fault | What failed |
|---|---|
| D1, GR13 also applied to a galvanic cell | 5: R4.25, R4.27, CELL-34 on the real file, and table_sync |
| D2, GR13 applied to oxygen | 4: R4.26, R8.7 |
| D3, applied to a negative number | 4: R4.24, R1.14 |
| D4, applied to 0.01 | 7: R4.23, R4.24, CELL-34 on the real file |
| D5, the kind not read | 5: R4.25, R4.27, CELL-34 on the real file |
| D6, an open kind taken as solid state | 2: R4.27 |
| D7, the zero flag dropped from `_levelChecks` | 2: R4.33 |
| B1, GR10 recorded next to GR11 | 31: R11.13, R11.15, the GR11 probe |
| B2, a missing time held judged as zero | 10, in the record and closing tests of `test/data/repositories` |
| B3, a time held equal to the duration judged | 6: R11.14, R11.27, the two real-file tests |
| B4, a maximum not judged | 12: R11.15, R11.28, the GR11 probe |
| B5, a check given GR10 | 27 |
| B6, an open role takes only its first answer | 5: R11.34, R11.39, FIELD-57 on the real file |
| B7, an open duration ignored | 4: R11.35, R11.40 |
| B8, the guard for an open role with no answers removed | 2: R11.43 |
| C1, the old behaviour back | 21 |
| C2, GR12 given only when a level of installation age applies | 2: R7.63 |
| C3, GR12 takes the level of GR7 | 22 |
| E1, an open general rule left not judged | 22 |
| E2, the general rule's question not named | 8: R7.60, R10.13, R10.16, R11.39 |
| E3, the highest answer recorded instead of the lowest | 26 |
| N4, the cell type of another part's level dropped | 2: R8.35 |
| N4, open hardware taken as "applies" | 6 variants of the shipped-files test |
| N3, case (d) recorded at its lowest level | 391 |

- **C2 first passed every test.** Row R7.63 was added for it; the fault then failed.
- **N3** fails on the new assertion: "Expected: not contains 'sidewinder.V14#limits[0]@v16'".

### Probes rerun on the final `lib/rules`
- **The 15,900 cases** (cmp.py): bound 596, tolerance 172, linearity 7,076, age 7,056, 0 differences each.
- **Domain probe**: 7 of 289 lines differ (shown as 14 diff lines), each explained:
  - two solid state cells at 0 mV in air, now critical GR13;
  - one galvanic cell without installation date, now info GR12;
  - four times held on R35 and R37, now critical GR11.
  - The 27 confirmed cells (section "SHEETS") are identical.
- **Duration probe**: 0 differences.
- **Partial probe**: 4 lines differ, all of variant Q (GR8 open). Each is now info GR8 plus "not judged" for Q14/Q27 and for GR8's question Q90.
- **D37 probe**: 102 diff lines. All concern a time held, a cell without installation date, a solid state sensor at 0 mV in air, or variant Y (GR5 open).
  - The lines for 0.01, negative readings, galvanic cells at zero, oxygen readings, and times held at or above the duration are unchanged.
- **How the probes were run**: from copies, with their output paths moved to my scratch folder (`base` and `final`). The baseline reproduced the reviewers' outputs with 0 differences. The variants were rebuilt from the new sheet with their `make_variants.py` and `make_variants2.py`; AS was the old file plus GR10 to GR13.

### Decisions taken
Recorded in rules.md as 9.40 to 9.51:
- **9.40**: the question of every open general rule is named in its own entry, next to the part named by 9.34.
- **9.41**: the three new causes have form `none` and are keyed by their general rule.
- **9.42**: an open role's answers are the format's roles the row lacks, `preBreathe` first.
- **9.43**: two roles and one time held give one warning, at the highest level.
- **9.44**: the state of the step does not matter.
- **9.45**: GR13 is its own thing judged.
- **9.46**: GR12 is given only when the type of the cell is known, as GR7.
- **9.47**: the two reasons are removed.
- **9.48**: an open duration is "not judged", keyed by the general rule.
- **9.49**: one `judgeEvent` for every event whose level is a general rule.
- **9.50**: an open kind has two answers.
- **9.51**: times are compared exactly, in microseconds.

Also outside 9.40 to 9.51:
- The run_closer test "closes with no warning" used a cell without installation date as its "not judged" example. It now removes GR12 from its invented file, so the date stays not judged.
- I added one paragraph to checklist-format.md that names the general rules the code reads.

### API changes for M4, M5 and M6
- **New cause words**: `timedTestStopped`, `solidStateReadsZero`, `cellInstallationDateMissing`.
  - Each has form `none` and is keyed by GR10/GR11, GR13 or GR12.
  - What a screen must show:
    - the time held short of its duration, about the step;
    - a solid state sensor reading zero in air, about the value and its cell;
    - a cell missing its installation date, about the cell.
  - A screen shows a row as "at least" its level when a `wouldRaise` entry sits next to it (rules.md 2.4.4).
- **`judgeCellAge`** (M4) now also returns the GR12 warning.
- **Removed**: `readLevelRule`, `candidates`, `NotJudgedReason.noInstallationDate` and `NotJudgedReason.heldBelowMinimum`.
- **Added**: `LevelRule.of`, `judgeEvent`, `resolveDurationAs`, `ResolvedDuration.reachedBy`, and `EveryAnswer.alsoHigher`.

### What I did not do
- The texts a diver reads for these warnings.
- Whether a millivolt field accepts a minus sign (M5).
- O3.
- The pre-breathe whose role is open, beyond B.
- The forms of numbers the lint still lets through.
- The review's F5, which is about content.
- Any change of FORMAT.md, of the generator, or of another sheet.

### Changes needed in shared files
- FORMAT.md: the sentence "belongs to no unit and to no cell type" must be amended for GR13, as D39 (5) says.
- `docs/step-7/gates.md`, row M3, could name the new claims. Nothing reads that file.

### Questions for Arnaud
None.
