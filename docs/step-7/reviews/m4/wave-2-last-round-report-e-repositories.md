## Task E, last small round (D48 (a) to (d)): report

All five corrections are done. `tools/check.sh` exits 0 on the last commit with a clean tree. The finding to read first is under correction 4: a run never freezes 12.0, so the new test gives the rules 12.0 in memory.

### Checks
- **`tools/check.sh`**, run again on commit eee34cd with a clean tree: **exit 0**.
  - Unit tests: `00:26 +2666 ~1: All tests passed!`
  - `test report: 97 suites, 1 skipped test(s), 1 allowed`
  - `coverage: 8205 of 8415 lines = 97.50% (minimum 85%), 86 files under lib/, 8 excluded`
  - Linux integration tests: `00:28 +4: All tests passed!` then `PASS`
  - Log: /tmp/claude-1000/s/255942815893/scratchpad/m4w2-e/check6.log
- **`python3 -I tools/gate.py M4`**: `M4: 32 requirements, 12 not proven`, unchanged. No test of this round names a requirement.
- **Commits**: started from c5a4c64 (worktree and branch checked; `main` is an ancestor). Ended on **eee34cd**, one new commit, no amend, no merge, no push.
- **`git status --short`**: empty.
- **Fault runs**: one fault at a time, in a copy of the project (/tmp/claude-1000/s/255942815893/scratchpad/m4w2-e/proj). The script is /tmp/claude-1000/s/255942815893/scratchpad/m4w2-e/round3/faults3.py, its output `faults3.out` and its logs `logs/` beside it. All 14 faults fail at least one test.

### 1. The wall for every repository (D48 (a)): done, eee34cd
- **The fields are now private:**
  - `database`, `content` and `cellTypes` of DatabaseUnitsRepository (and `_Reading` reads them).
  - `database` and `units` of DatabaseDiverSettingsRepository.
  - `database` of DatabaseCatalogueRepository.
  - `database` and `content` of DatabaseCurrentCellTypes.
  - `database` and `content` of RunStarter; `database` of RunCloser.
  - Dart 3.14 private named parameters (`required this._database`) keep the named parameters (`database:`), so no caller changed.
- **No class of lib/ that is not a screen read these fields**: the analysis found only the test test/startup/application_data_test.dart. That test now checks how the repositories behave on the opened data instead of comparing the fields:
  - `cellTypesOffered()` gives the rows of `opened.database` in the order of `opened.content`;
  - `settings.setName` writes into `opened.database`.
  - It no longer compares `cellTypes` with `opened.currentCellTypes`: both are built over the same database and content, so no behaviour tells them apart.
- **The test of the sources** (test/data/repositories/screens_reach_the_repositories_test.dart) has two new tests:
  - Every file of lib/data/repositories, a new one included, has no public name typed by `LocalDatabase` or `ShippedContent`. It exports none of `LocalDatabase`, `Refusal`, `RefusalException` or `ConstraintViolationException`.
  - Under lib/ui, lib/navigation and lib/widgets, no file names, outside a comment, `DatabaseUnitsRepository`, `DatabaseDiverSettingsRepository`, `DatabaseCatalogueRepository`, `DatabaseCurrentCellTypes`, `DatabaseLevelEditor`, `DatabaseApplicationData` or `OpenedData`. RunStarter and RunCloser are allowed there.
- **Faults that each fail the new test**: a public getter put back in each of the six classes (7 faults); a new file `zz_new.dart` that exports `LocalDatabase` and `Refusal`; `RefusalException` added to the export of diver_settings_repository.dart. Example output: `Expected: empty / Actual: ['database'] / lib/data/repositories/units_repository.dart`.
- **The probes are fixtures of the test, and each is refused.** I ran each again under lib/ui of the copy:

| Probe | Refused by the test (name it casts to) | Analysis now |
|---|---|---|
| e (units) | `DatabaseUnitsRepository` | 3 errors: "The getter 'database' isn't defined for the type 'DatabaseUnitsRepository'", the same for `DatabaseDiverSettingsRepository`, and `content` |
| f (units) | `DatabaseApplicationData` | "No issues found!" (`OpenedData.database` stays public for the code that is not a screen) |
| g (units) | `DatabaseCatalogueRepository` | 2 errors: `database` not defined for `DatabaseCatalogueRepository` and for `DatabaseCurrentCellTypes` |
| probe_e_cast (editor) | `DatabaseApplicationData` | 2 errors: `database` and `content` not defined for `DatabaseUnitsRepository` |

  - **probe_e_cast is rebuilt from the text of the review**: `/tmp/claude-1000/s/825097398976/scratchpad/rc-m4w2-e-editor/proj/lib/ui/zzprobe/probe_e_cast.dart` no longer exists. My copy is /tmp/claude-1000/s/255942815893/scratchpad/m4w2-e/round3/probe_e_cast.dart.

### 2. A run in progress on ANOTHER unit does not stop deleting a cell (D48 (b)): done, eee34cd
- Two new tests:
  - at the layer: test/data/db/units_cells_settings_test.dart, "a checklist in progress on another unit does not stop the deletion of a cell…";
  - in the repository: test/data/repositories/units_repository_test.dart, same name.
  - Each also checks that the cell of the unit with the run is still refused.
- **Fault n2** fails both:
  - the layer test printed `RefusalException(runInProgress): x`;
  - the repository test printed `DiverRefusedException(runInProgress)`.
- The reviewer's probe zz_rc_delete_probe_test.dart now prints `PROBE inProgress on U, delete cell of other unit => OK null`.

### 3. Different numbers in "a row that is gone" (D48 (b)): done, eee34cd
- A second cell is added before the gone unit and cell. The gone unit is now 2 and the gone cell 3.
- The test asserts that they differ, that a cell numbered like the gone unit exists, and that no unit is numbered like the gone cell.
- **Fault n14** (adapted to `_database`) fails it: `Expected: throws DiverRowGoneException(unit 2) … threw StateError: Bad state: no unit 2`.

### 4. The rules on 12.0 and 1.0, and the editor on an unknown word (D48 (c)): done, eee34cd
- **Finding:** a run never freezes 12.0. The frozen copy is written in the canonical form of the format, so a run started after the editor took 12.0 and 1.0 holds `"number": "12"` and `"1"`. A decoded file cannot hold "12.0" either, because `canonicalDecimalPattern` refuses it.
  - So the test first asserts that the frozen texts after 12.0/1.0 and after 12/1 are identical.
  - It then builds in memory, from that frozen file, levels LV2 = 12.0 months and LV5 = 1.0 year (a `BoundLimit` accepts 12.0), and checks their scale.
  - On six invented days it asserts `judgeCellAge` is equal for 12.0/1.0 and for 12/1, and that `notWholeCalendarCount` never appears. At least one warning is raised.
  - It asserts `ageLimitDates` is equal, with LV2 and LV5 both dated (`AgeDated`).
  - It sits in test/data/repositories/level_editor_test.dart beside the 12.0 test. No table of rules.md changed.
- **Fault G6b** fails it: the rules gave `NotJudged[… cell-types.LV2, Because[NotJudgedReason.notWholeCalendarCount]]` on 2024-02-01.
- **Fault G6d** fails it: `AgeLimitDates[cell-types.LV2 …, AgeNotDated[Because[NotJudgedReason.notWholeCalendarCount]]]`, where `AgeDated[2024-01-15, 2025-01-15, …]` was expected.
- **`editNumber`** now gets the quantity and unit from a new top-level function, `knownQuantityAndUnit(String quantity, String unit)` in level_editor.dart. It throws a `StateError` (an error of the program, not a refusal) on a word the format does not know, and the whole-count test is no longer skipped. A test calls it with two invented words.
  - The fault that returns a default pair instead fails it: `Expected: throws StateError / returned (Quantity.millivoltsInAir, FormatUnit.millivolts)`.
- The comment of the existing 12.0 test still says "a run freezes it". That is true only as "12"; I left that comment as it was.

### 5. The number of a deleted cell or unit can be given again (D48 (d)): done, eee34cd, no code
- **docs/step-7/database.md**, "A row that is gone": the number of a deleted cell or unit can be given again; a screen reads again on `changes()` and keeps no number across a deletion.
- **database.md, the notes on what version 3 adds** (end of the paragraph "Read before it was closed…"): `AUTOINCREMENT` on `cells.id` and `units.id`.
- **database.md, other changes:** the repositories paragraph and the wall paragraph describe the D48 (a) wall (and point to D48 (e) for what is kept for wave 3), and the decision table has two new rows, 74 and 75.
- **The comment of the interface `UnitsRepository`** says the same as the "A row that is gone" note.
- The probe still prints `PROBE new cell on U pos 2 gets id 4 (reuses deleted o1b id: true)` and `PROBE stale screen setRemovalDate(o1b) => OK null`. That is expected, since the schema is closed.

### What changed in "The API that the next waves use"
- **No public field `database`, `content`, `cellTypes` or `units`** remains on the six classes. The code that is not a screen is still wired from `OpenedData.database` and `content`, which stay public.
- **The constructors are unchanged**: the same named parameters.
- **New public function** in level_editor.dart: `(format.Quantity, format.FormatUnit) knownQuantityAndUnit(String quantity, String unit)`.
- **Screens may not name** the implementations or `OpenedData` (list in correction 1). They may still name RunStarter and RunCloser.

### What I did not do
- D48 (e), the other ways around the text of the wall test: kept for task G of wave 3. Probe f is held by the wall test alone, not by the analysis.
- The order of the checks of `changeCell`, and a light read of the runs of a unit.
- No change to lib/data/db, the schema, the kept files, the pinned list, lib/rules or tools/check.sh. No device, no Android build.
- I did not call the advisor.
- Scratch: one copy of the project is left, with its build and .dart_tool deleted (150 MB in total).

### Shared files
No change to a shared file is needed.

### Questions for Arnaud
None.
