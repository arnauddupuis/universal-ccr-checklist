## Review of the corrections of task E, round 1 (M4 wave 2): units, cells, deleteCell, the row that is gone

### 1. What I reviewed
- Commit: ca1e80c (branch worktree-wf_44d224c3-b5c-2). The first round runs d52f3a5..1ef1d38; I also read the whole diff from main 069a647.
- Checkout: /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m4w2-e-writes. I checked `rev-parse --show-toplevel` and `HEAD`: both are right.
- Scratch folder: /tmp/claude-1000/s/825097398976/scratchpad/rc-m4w2-e-units. It holds faults.py, faults.out, faults_full.out, probes/zz_rc_delete_probe_test.dart, probes/wall/*.dart, writes_probe_now.txt and reads_probe.txt. I deleted the build and .dart_tool folders of the project copy.

### 2. Checks
- **tools/check.sh, run in the checkout:** exit 0. Last lines:
  - `01:30 +2601 ~1: All tests passed!`
  - `test report: 95 suites, 1 skipped test(s), 1 allowed`
  - `coverage: 8103 of 8312 lines = 97.49%`
  - Linux integration tests: `00:36 +4: All tests passed!` then `PASS`
- **`git status --short`:** empty before and after check.sh, and empty at the end.
- **`python3 -I tools/gate.py M4`:** `M4: 32 requirements, 12 not proven`, unchanged. No test of this round names a requirement.
- **Frozen paths:** `git diff 069a647 ca1e80c` changes nothing in schema.drift, drift_schemas/, test/data/db/kept/, app_database.dart, schema_versions.g.dart, run_hash.dart, schema_upgrade.dart or input_data/. In test/data/immutability_test.dart the only change is one line added to the pinned list: `deleteCell`.
- **Faults:** 66 one-line faults, run on a copy, against test/data and test/startup. The faults that passed there were run again against the whole of test/.
- **Probes:** the first reviewers' writes probe gives output identical to the implementer's `writes_probe_after.txt`. PROBE 1 to 3 of READS pass.
- **Not run:** nothing in this round needs a device.

### 3. The corrections of E1
1. **deleteCell: closed, except for the two test gaps listed under "Must".** I probed a real file through the layer and through the repository.
   - Refused, with the file bytes, the WAL and every row unchanged and no signal:
     - `runInProgress` for a cell with a value and for a cell with none, while a run is in progress on its unit;
     - `valuesPointToCell` for a value of a completed run, of an aborted run, and of the new cell of a change.
   - When kept:
     - the notification rows of the cell go, and those of other cells stay;
     - the four run tables are byte-identical, and `verifyClosedRunHashes` gives the same report before and after;
     - one signal, `[cellNotifications, cells] unit 1`.
   - It is kept on an archived unit, and on the only cell of its position (that position then shows 0 cells).
   - Undoing a mistaken change (delete the new cell, then clear the removal date of the old one) leaves every row and `unitsToday` as before. In the other order it is refused with `secondInstalledCell`.
   - A run holds no other copy of a cell: `judgementInputOf` reads only the cells that values point to.
   - Faults n1, n3, n4, n6, n7, n8 and n9 each fail a test.
2. **The row that is gone: closed.**
   - All 13 writes and the count give `DiverRowGoneException` of the right kind, with nothing written, on the ids 9999, a deleted id, 0 and −1. `unit()` and `cell()` give null.
   - No `StateError` is left on a path that a screen can reach. The only ones left are for a missing model or cell type, which only a broken file can cause.
   - Faults n8 to n12 fail a test.
3. **The dates on the home screen (`CellToday.dates`): closed.**
   - The adopted test compares `CellToday.dates` with `CellDetail.dates` and with `ageLimitDates` called directly, in three passes: as shipped, after an edit, after a reseed that sets the edit aside.
   - My run of PROBE 1 passes.
   - The faults on the shipped file (for `cell()`, and separately for the home screen) and the fault without the hardware options each fail a test.
4. **The missing tests: closed.** READS faults A, B, D, E and F now fail a test. Every WRITES fault and G, H, I, J, K, L and N fail a test. E25 fails the new test of a type no longer shipped, not the R9 test. E21 fails the renamed D40 (g) test and the layer test. As D45 (l) allows, E09, E10, C and M pass the whole suite.
5. **PROBE 1 adopted as a test over the shipped files: closed.** See 3.
6. **The wall test, probes b and c: closed.** Both now fail the test. Other bypasses remain: see the findings.
7. **correctCell at a position below 1: closed.** 0 and −1 give `cellBeyondCount`, and fault n13 fails a test.
8. **The R8 test renamed for D40 (g): closed.**
9. **The R9 test split: closed** (see 4).
10. **The comments and database.md: closed.** Each sentence this round added matches the code I probed and the text of D40 (l), D43 (ab) and D45 (i), (o). `limitHardwareNotAllowed` exists, and so does checklist-format.md line 397.
11. **Nothing that was right moved: closed** (see 4 and the writes probe).

### 4. Findings

**Must be corrected before the merge**
- **M1. D43 (p) is still open through the other repositories.** The same hole that D45 (d) closed for the editor stays in four classes and in one method. I proved it with probes under lib/ui of my copy: `flutter analyze` says "No issues found!" and the wall test passes. The probes are probe_e_units_cast.dart, probe_f_open.dart and probe_g_others.dart. Paths:
  - `(await data.units() as DatabaseUnitsRepository).database.cancelRun(1)` / `.completeRun` / `.deleteCell`; also `.content`;
  - `(await data.diverSettings() as DatabaseDiverSettingsRepository).database.deleteUnit(1)`;
  - `(await (data as DatabaseApplicationData).open()).database...` (OpenedData.database is public);
  - `(await app.catalogue() as DatabaseCatalogueRepository).database`, and `(await rules.currentCellTypes() as DatabaseCurrentCellTypes).database`.
  - RunStarter and RunCloser also keep a public `database`, but DiverData does not hand them out today.

  What a last small round should change:
  - Make these fields private: `database`, `content` and `cellTypes` of DatabaseUnitsRepository (units_repository.dart:585-589; `_Reading` reads them in the same library); `database` and `units` of DatabaseDiverSettingsRepository (diver_settings_repository.dart:101); `database` of DatabaseCatalogueRepository (catalogue_repository.dart:136); `database` and `content` of DatabaseCurrentCellTypes (current_cell_types.dart:35-38); and the same for RunStarter and RunCloser. The named constructor parameters can stay.
  - Extend the wall test. Apply `publicLayerNames` to every file of lib/data/repositories, not only level_editor.dart. Refuse, in lib/ui, lib/navigation and lib/widgets, any mention of the implementation names (`DatabaseUnitsRepository`, `DatabaseDiverSettingsRepository`, `DatabaseCatalogueRepository`, `DatabaseCurrentCellTypes`, `DatabaseLevelEditor`, `DatabaseApplicationData`, `OpenedData`, `RunStarter`, `RunCloser`). That closes the `open()` path without changing what OpenedData gives to the code that is not a screen.
  - Put probes e, f and g among the fixtures of the test.
- **M2. deleteCell over-refuses and no test sees it** (fault n2). Changing the run check in drift_local_database.dart, deleteCell (about line 2483), to "any run in progress, on any unit" passes the whole suite. My probe shows that the code today is right ("inProgress on U, delete cell of other unit => OK null"), but nothing holds it. Add a case where a run is in progress on another unit and the deletion is kept, at the layer and in the repository.
- **M3. Fault n14 passes the whole suite.** If `_ofUnit` reads `database.cell(unitId)` instead of `database.unit(unitId)`, no test fails. The cause: in "a row that is gone" (units_repository_test.dart:1557-1563) the gone unit and the gone cell have the same id, 2. Give them different ids, for example by adding a second cell before them.

**Should be corrected, can come later**
- **S1. The ids of cells and units are given again after a deletion.** `cells.id` and `units.id` are `INTEGER PRIMARY KEY` without AUTOINCREMENT, and the schema is closed.
  - Probe: I deleted the cell with the highest id (4), and the next `addCell` got id 4. Then `setRemovalDate(4)`, from a screen that still held the deleted cell, gave "OK null" and wrote on the new cell, which is on another unit. So `DiverRowGoneException` cannot hold its promise, "a row the screen named is gone", once an add comes in between. deleteCell makes this the usual sequence: a mistake, its deletion, then the right cell.
  - Notification numbers are not affected (AUTOINCREMENT).
  - Now: one sentence in database.md, "A row that is gone", and on `UnitsRepository`: an id may be given again after a deletion, so a screen reads again on the change signal and keeps no id across a deletion.
  - Later: AUTOINCREMENT on cells and units at the next schema version, in the notes of version 3.
- **S2. The wall test can be passed by its text alone.** These pass both the test and the analysis (probes in probes/wall):
  - a comment between `import` and the address (h);
  - an address of adjacent literals, `'../../data/' 'db/local_database.dart'` (i);
  - a percent-encoded segment, `'../../data/%64b/local_database.dart'` (j);
  - a directive that does not start its line, `library; import '...db...';` (m);
  - an export chain through a new file of lib/data/repositories, `export '../db/local_database.dart' show LocalDatabase;` (l).

  The deferred import (k) is caught. Recommended for the wave-3 round of the wall: read the directives with `package:analyzer`, which is already in pubspec.lock through drift_dev and would need to become a direct dev dependency. Failing that: remove comments first, join adjacent literals, decode `%xx`, and follow the exports of non-screen files, refusing `LocalDatabase` and `ShippedContent` in what reaches a screen.

**Remarks**
- deleteCell deletes the notification rows explicitly. The trigger `cells_deleted_leave_no_notification` and `ON DELETE CASCADE` do the same, so fault n5 (that explicit DELETE dropped) passes every test. This redundancy is meant (database.md says so), and I recommend no change.
- `changeCell` on a unit that is gone, with a type that is not offered, gives `cellTypeNotOffered`, not `DiverRowGoneException`: the type check runs first. This is harmless; swap the order if wave 3 shows the two differently.
- Fault n15 of my list does not compile, so it proves nothing. I do not count it.

### 5. Requirements without a test; gaps of the trace
- The gate is unchanged: 12 of 32 M4 requirements are not proven. That is the state of the milestone, not of this round, and no requirement names deleteCell.
- I did not re-read section 4 of requirements-trace.md for this round, which is narrow. REQUIREMENTS.md:175 ("neither modified nor deleted") concerns completed runs, and the probe shows they stay byte-identical.

### 6. What I did not review
- The second round (the editor of the levels, `editLevel` and `undecided`, frozen_copies, the rules.md and cell_age.dart changes): that is the other reviewer's lens.
- The cost probe (D45 (l)) and task F.

### Questions for Arnaud
None.

**Verdict: do not merge yet.** M1 to M3 are one small round: the fields made private, the wall test extended to the implementation names with probes e, f and g as fixtures, and two tests.
