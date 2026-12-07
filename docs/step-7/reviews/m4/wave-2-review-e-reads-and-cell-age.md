## Review of M4 wave 2, task E (the repositories). Lens: what the screens read, how the age of a cell is judged, and what wave 3 needs

### 1. What I reviewed
- **Commit:** d52f3a5 (diff `018d102..d52f3a5`, 4 commits: a91ad99, 10e5343, 37de5aa, d52f3a5).
- **Checkout:** `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m4w2-e-reads` (detached).
- **Read in full:** `units_repository.dart`, `cell_age_today.dart`, `diver_settings_repository.dart`, the `application_data.dart`, `catalogue_repository.dart` and `level_editor.dart` diffs, the `database.md` diff, `units_repository_test.dart`, `cell_age_today_test.dart`, `diver_settings_repository_test.dart` and `screens_reach_the_repositories_test.dart`.
- **Specification read:** rules.md 2.3, 2.4.4, 2.6 and 2.9; D40 to D43; the brief (COMMON and E); the author's report.

### 2. Checks
- **`tools/check.sh` in the review checkout:** exit 0, in 4m58s.
  - Last lines: `test report: 92 suites, 1 skipped test(s), 1 allowed`, `coverage: 7930 of 8157 lines = 97.22%`, the integration tests `All tests passed!`, `PASS`.
  - Log: `/tmp/claude-1000/s/255942815893/scratchpad/rv-m4w2-e-reads/check.log`.
- **`git status --short`:** empty before the check and empty after it.
- **`python3 -I tools/gate.py M4`:** "M4: 32 requirements, 12 not proven". The only requirement number in the new tests is CHK-01e (`diver_settings_repository_test.dart:60`). It quotes REQUIREMENTS.md L165 word for word, and the test proves the setting is stored, read back after reopening, and "not chosen" on a new file. That matches D43 (af).
- **Paths that must not change:** none of `lib/l10n`, `lib/ui`, `lib/navigation`, `lib/data/db`, `lib/rules` or `input_data` is touched.
- **No domain value in `lib/data/repositories`:** I searched for numbers and level words. The only hits are position counting and a sort comparator.
- **Device:** not applicable to this branch.

**Probes**, all in `/tmp/claude-1000/s/255942815893/scratchpad/rv-m4w2-e-reads/probes/`. To run one:
1. Copy it to `<copy>/test/review_probe/`.
2. Run `flutter pub get --offline && flutter gen-l10n` in the copy.
3. Run `TMPDIR=<scratch>/tmp flutter test test/review_probe/<file>`.

The copy is `/tmp/claude-1000/s/255942815893/scratchpad/rv-m4w2-e-reads/copy`, with its `.dart_tool` and `build` deleted. All probes pass on d52f3a5.

- **`reads_probe_test.dart` PROBE 1** seeds the REAL `assets/checklists` files into a real database. It builds 30 cells covering:
  - every age state of LV1, LV2 and LV7: before the time before, in it, the day before the limit, on the limit, past it;
  - LV8/Q2, with and without a manufacture date;
  - missing installation date, missing manufacture date, and both missing.

  It compares `unitsToday`, `unit()` and `cell()` (age and `dates`) with `judgeCellAge` and `ageLimitDates` called directly, with the type key of the cell, `asTheyApplyNow()` and the options of its unit. It does this three times: as shipped, after a `LevelEditor` edit of LV1, and after a reseed that sets that edit aside. There is **no difference** in any case. It also checks, entry by entry, that nothing is dropped.
- **PROBE 2** uses the shipped file with GR5, GR7 and GR12 undecided and the edge of LV2 undecided. It gives two "at least" warnings with two entries on one cell (LV1 and LV2), an open edge on the limit day ("at least" with Q1 and Q2), and GR12 with GR7 both "at least". The pairing is correct.
- **PROBE 3:**
  - An installed cell beyond the cell count is refused by a trigger, in v2 and already in v1 (`drift_schema_v1.json:1887`).
  - The default unit falls back correctly when the chosen unit is archived or deleted.
  - `unit()` of an archived unit judges its cells.
- **`cost_probe_test.dart` (PROBE 4):** `unit()` with 0, 100 and 300 aborted runs on the shipped model.
- **`faults.py <copy> [--full] [letters]`:** logs in `faults.log` and `faults-full.log`.

### 3. Findings

**Must be corrected before the merge**

1. **The dates on the screen of a cell are not tested against the file as it applies now (fault B survives the project's tests).**
   - Where: `units_repository.dart:600-605`.
   - Fault B: `ageLimitDates(..., file, ...)` changed to `content.cellTypes`. All project tests still pass (exit 0); only my PROBE 1 fails.
   - Effect: after the diver edits a level, the screen of the cell would show the shipped dates while the home screen judges with the edit.
   - Correction: in "an edit of a level applies at the next read" (`units_repository_test.dart:377`), also assert that `cell(..).dates` equals `CellDatesRead(ageLimitDates(.., asTheyApplyNow()))` and differs from the dates of the shipped file.

2. **The hardware options of `ageLimitDates` in `cell()` are not tested (fault A survives the full suite).**
   - Where: `units_repository.dart:604`.
   - Fault A: `hardwareOptions: unit.hardwareOptions` removed. The full suite still exits 0.
   - The hardware test (`:325`) checks only `judgeCellAge` through `unitsToday`.
   - Correction: in that test, also compare `cell(c).dates` for the equipped unit and the bare unit with `ageLimitDates(... hardwareOptions: ...)`, and assert that the two differ.

3. **D43 (p) does not hold: the layer is still handed out through `LevelEditor.database`.**
   - Where: `level_editor.dart:97`, the public field `final LocalDatabase database`; `DiverData.levelEditor()` hands out that editor.
   - Proved by running: a file in `lib/ui` that only imports `startup/application_data.dart` and calls `(await data.levelEditor()).database.deleteUnit(1)` and `.addCell(...)` passes `flutter analyze` and both tests of `screens_reach_the_repositories_test.dart`.
   - So a screen can bypass `cellTypeNotOffered`, `emptyName`, `cellCountNotAllowed` and the other checks of the repository.
   - Correction: make the fields of `LevelEditor` private, or hand out an interface. Extend the source test to refuse `.database` in the screen folders. This borders on the other reviewer's lens.

**Should be corrected, can come later**

4. **The home default unit is not tested through `unitsToday` (fault D survives the full suite).**
   - Where: `units_repository.dart:532`.
   - Fault D: `defaultUnitId` replaced by the first listed unit; the full suite exits 0.
   - The home test only has the first unit as default.
   - Correction: in this branch or at the start of wave 3, choose the second unit and assert `unitsToday().defaultUnitId`.

5. **`hasRecordedChecklists` is never tested with aborted runs only (fault E survives the full suite).**
   - Where: `units_repository.dart:565-569`.
   - Fault E: `aborted` dropped; the full suite exits 0, because the test completes a run before it aborts one.
   - Effect: the unit screen would offer delete, and the layer would then refuse it (D40 (d)).
   - Correction: one test with a unit whose only run is aborted. Wave 3 at the latest.

6. **`unit()` reads every run of the unit with its three frozen copies, on every change signal.**
   - Where: `units_repository.dart:557`.
   - Measured with PROBE 4: 300 runs means 15.4 MB read per call, 76 ms on this desktop (100 runs: 5.1 MB, 34 ms). `unitsToday()` stays at about 10-20 ms.
   - The scheduler's writes (`DataArea.cellNotifications`) also fire the signal.
   - The layer is closed in this wave. Correction: a count/exists method when the layer next opens (M5/M7), and meanwhile wave 3 re-reads only on the areas it needs.

7. **The cell-type editor screen cannot be tested without a real database.**
   - `UnitsRepository` and `DiverSettingsRepository` are interfaces with constructible value types, so a fake is possible.
   - `LevelEditor` is a concrete class over `LocalDatabase`, has no `changes()`, and `ShippedLevelRow` (the type of `EditableLevel.shipped`) is not exported.
   - Correction, wave 3: an interface for the editor, and export `ShippedLevelRow`.

8. **No project test runs the repository over the shipped files.** The brief, point 7, says "with the shipped content where a value of the domain is compared". All tests use the invented "F"/"trial" files. PROBE 1 types no domain value; adopt it as a test.

9. **Fault F survives the full suite.**
   - Where: `units_repository.dart:936`.
   - Fault F: the preference for a definition that is not retired is inverted.
   - The fault survives because the retired-model test retires every definition.
   - Correction: a test with one retired and one current body that name the model differently.

**Remarks**

10. **The hardware claim checked out, and it is broader than the author says.**
    - The decoder refuses `hardware` on the limit of **any** cell types file, not only a shipped one: `shared_decoders.dart:252-257` passes `LimitPlace(part: linearity)` without `hardware`; `format_parts.dart:357-366`; checklist-format.md L397 says "without `printed` and `hardware`".
    - `asTheyApplyNow` decodes as a run does, so the hardware path of 2.9 cannot be reached in the application.
    - The test judges with a file the decoder would refuse.
    - rules.md 2.9 ("no shipped level has one today") and database.md ("A shipped cell types file cannot hold...") understate this. Say "no cell types file can".
11. **The pairing of 2.9 (same key) is narrower than 2.4.4.** 2.4.4 says "any entry not judged about the same ... cell ... means that the level ... may be higher".
    - `cell_age.dart:100-104` names entries after every candidate level, but only the highest becomes the warning. With two age levels in one quantity, the entry of the losing level goes to `notDecided`, and the home screen shows the winning warning as decided.
    - This cannot happen with the shipped file: one age level per quantity per type (LV1, LV2, LV7, LV8).
    - Take it into account when 2.9 is rewritten with the home screen (D43 (o)).
12. **`classifyCellAge` drops nothing.** I checked this by reading (a sealed `Why` with two cases; `continue` only for an entry that is paired and is in `mayBeHigher`) and by running PROBES 1 and 2.
    - A paired entry keeps only its `Why`; its place and key are those of the warning.
    - `CellAgeNotJudged` and `cannotJudge` keep a home screen from looking clean. `notDecided` alone (for example a solid state sensor with a manufacture date: LV8/Q2) is hidden on home by D40 (k), as decided.
13. **The reads are not one snapshot.** `unitsToday` reads the units, the cells of each unit, the default unit and the file separately. A write in between can give a `defaultUnitId` that is not in the list; the next change signal heals it.
14. **The repository has no clock.** A screen must read again when the day changes or when the application resumes; nothing signals a new date.
15. **A removed cell gets no age and no dates (`CellDetail.age` and `dates` are null).** That is acceptable: no sentence asks for the age of a removed cell. The screen should tell "removed" by `cell.installed`, not by a null age. Say so in the doc comment.
16. **An archived unit:** `unit()` and `cell()` show the coloured warnings of its cells, while D43 (z) treats them as removed for the reminders. Wave 3 decides how to present it.
17. **Names come from the shipped file of this start.** That matches `fileNow`, which is seeded from the same content. A retired type gives a null name and `cellTypeUnknown`, which is consistent. Keeping `Decided<CellKind>` keeps the question of the sheet: I agree with leaving the map there.
    - Not tested: an option that a READABLE body no longer names (`NamedOption(key, null)`); only the unreadable body is tested.
18. **Fault M survives the full suite:** the `!t.retired` filter in `cellTypesOffered` is redundant, because the loop goes over `content.cellTypes`.
19. **Fault C survives the full suite,** but an installed cell beyond the count cannot exist (triggers in v1 and v2), so the extension of the positions is dead defensive code.
20. **Change signal:** `LocalDatabase.changes()` announces a write "once it is kept" (`local_database.dart:2471-2475`), so a read after the signal sees it. A screen should filter by `areas`:

    | Screen | Areas to listen to |
    |---|---|
    | Home | units, cells, levels, settings |
    | A unit | the same, plus runs |
    | Settings | settings, units |

**What each wave-3 screen gets** (map.md section 6):
- **Home:** `unitsToday(today)` and `changes()`; the lists come from the catalogue. It works.
- **Settings:** `DiverSettingsRepository.read`, `setName`, `setMeasurementSystem`, `chooseDefaultUnit`. It works.
- **Create a unit:** `CatalogueRepository` (`cellsAllowed`, `cellsByDefault`, option names, the notice) and `addUnit`. It works.
- **A unit:** `unit(id, today)`, `correctUnit`, `deleteUnit`, `archiveUnit`, `unarchiveUnit`. It works, with the cost of finding 6.
- **A cell, new or corrected:** `cellTypesOffered`, `addCell`, `correctCell`, `recordedChecklistsBefore`, `setRemovalDate`, `clearRemovalDate`, `cell()`. It works.
- **Change a cell:** `changeCell`. It works.
- **The cell-type editor:** `LevelEditor` covers it, with the gaps of findings 3 and 7. The names of the cell types come from `cellTypesOffered`, by `cellTypeId`.

**Faults I ran** (log in `faults.log`; the six that survived were run again against the full suite, `faults-full.log`):
- **Caught:** G (options of the summary), H (pairing without `wouldRaise`), I (open levels sorted as "cannot judge"), J (removed cells), K ("installed" read as every cell), L (default unit in the settings), N (the draft notice rule).
- **Not caught by any project test:** A, B (caught only by my probe), C, D, E, F, M.

### 4. Requirements and gaps
- **CHK-01e:** proven by its test, as D43 (af) allows.
- **Present behaviour, not decided:** the tests of R9, R10 and R8 are named that way and quote no sentence that does not say it.
- **CELL-05b, CELL-06, CELL-07b, CELL-11c, CHK-17, CHK-18, PLAT-21:** rightly not named; they wait for the wave 3 screens.
- **Not covered:** I did not re-read section 4 of the requirements trace for this branch.

### 5. What I did not review
- The writes and refusals in depth: `diver_refusal.dart` and the write tests at lines 774-1190, which are the other reviewer's lens.
- The D43 (u) change in `local_database_test.dart`, and the `application_data_test.dart` rewrite.
- The integration tests beyond `check.sh`.

### 6. Questions for Arnaud
None.

Verdict: do not merge yet (findings 1 to 3: the dates on the screen of a cell are not tested against the file as it applies now or the options of the unit, and `LevelEditor.database` still hands the layer to the screens).
