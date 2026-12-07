## Review of M4 wave 2, task E (the repositories): the writes, the refusals, the wall and the wave 1 faults

### 1. What I reviewed
- **Commit:** `d52f3a5`, compared with main `018d102`. Four commits: `a91ad99`, `10e5343`, `37de5aa`, `d52f3a5`.
- **Checkout:** `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m4w2-e-writes`, detached.
- **Files touched:** only the allowed ones:
  - `lib/data/repositories/**` (including `catalogue_repository.dart`, `cell_age_today.dart` and one export line in `level_editor.dart`);
  - `test/data/repositories/**`;
  - `lib/startup/application_data.dart` and its test;
  - the three calls in `test/data/db/local_database_test.dart`;
  - `docs/step-7/database.md`.
- **Files not touched:** nothing under `lib/data/db`, `lib/ui`, `lib/navigation`, `lib/l10n`. No `.arb` file. `test/support/app_fixtures.dart` is unchanged.

### 2. Checks
- **`tools/check.sh`**, run in the review checkout with the default TMPDIR:
  - exit code **0**;
  - `test report: 92 suites, 1 skipped test(s), 1 allowed`;
  - `coverage: 7930 of 8157 lines = 97.22%`;
  - last lines: `00:54 +4: All tests passed!`, `PASS`.
  - Log: `/tmp/claude-1000/s/255942815893/scratchpad/rv-m4w2-e-writes/check.log`.
- **`git status --short` of the review checkout:** empty before the check and empty after it. Nothing changed.
- **`python3 -I tools/gate.py M4`:** `M4: 32 requirements, 12 not proven`. The new tests name CHK-01e and no other requirement. CHK-01e quotes REQUIREMENTS.md L165 word for word, as D43 (af) allows.
- **Full `flutter test test` in my scratch copy:** `+2581 ~1: All tests passed!`.
- **Not run:** nothing in this wave needs a device.
- **Main checkout:** `git status` there now shows ` M docs/content/sidewinder.md` and ` M docs/step-7/views/sidewinder.view.md`. I did not write them; another session or agent did.

### 3. Findings

#### The wave 1 faults (point 1): all caught
I made each fault in the copy and ran the full `test/`:

| Fault | What it does | Tests that fail |
|---|---|---|
| R8 | `cellsInstalledAt` gives the old cell when a removal and an installation fall on one day at one position | only "cells present behaviour, not decided (R8)…" (`+2580 -1`) |
| F7 | — | only "a unit with a recorded checklist AND a checklist in progress…" |
| O9 | — | only the R2 test |
| S2, S3, S4, S6 | each a different write announces without its unit | only the change-signal listener test |
| F10, F12, F5 | — | one `level_editor_test` test each |
| F6 | — | the migration orphan test |
| Extra | the run-in-progress check of `deleteUnit` removed (SCHEMA S2) | 3 tests |

No wave 1 fault passes every test, and the R8 fault fails nothing but the R8 test.

#### Must be corrected before the merge
**M1. `DiverData` still hands the whole layer to the screens, through `LevelEditor.database`. This departs from D43 (p).**
- **Where:** `lib/data/repositories/level_editor.dart:97`, `final LocalDatabase database;` (public). `DiverData.levelEditor()` returns this concrete `LevelEditor`.
- **What a screen can do:** call any write of the layer without importing `lib/data/db`, for example `editor.database.deleteUnit(...)`, `addCell(...)`, `setCellRemovalDate(...)` or `cancelRun(...)`, or the notification memory. That bypasses every check and typed refusal of the repositories.
- **Proven by running:**
  - I put the probes `probe_a_editor_database.dart` and `probe_d_diverdata.dart` under `lib/ui/zzprobe/`. `flutter analyze` printed "No issues found!" and `screens_reach_the_repositories_test.dart` printed "All tests passed!".
  - The source test catches only `.editLevel` and `.resetLevel`. Its own fixture (`'editor.database\n    .editLevel(...)'`) shows that the author knew the field is reachable.
- **Correction:** make the field private, or have `DiverData.levelEditor()` return an interface without `database`. Then adjust `application_data_test.dart` (lines 120-121) and any test that reads `levelEditor.database`.

#### Should be corrected, can come later
**S1. The wall test misses two ways to import the layer.** Fix before wave 3 adds files under `lib/ui`.
- **Where:** `test/data/repositories/screens_reach_the_repositories_test.dart`, `_directive` and `_resolved`.
- **Proven by running:** both probes compile clean, and the test still prints "All tests passed!":
  - `import 'package:universal_ccr_checklist/data/repositories/../db/local_database.dart';` passes, because package paths are not normalised for `..`;
  - a conditional import `import '…/units_repository.dart' if (dart.library.io) '../../data/db/local_database.dart';` passes, because only the first URI is read.
- **Correction:** normalise the `..` segments of the `package:` path too, and match every quoted URI of an `if (...)` clause.

**S2. `correctCell` with a position below 1 lets a raw database error out.**
- **Where:** `lib/data/repositories/units_repository.dart:747-766`.
- **Proven by running** (probe): `correctCell(position: 0)` and `correctCell(position: -1)` give `ConstraintViolationException(check): CHECK constraint failed: position >= 1`.
- **Inconsistent with the other writes:** `addCell` checks `position < 1` before the call (line 740), and `changeCell(position: 0)` gives the typed `cellBeyondCount`.
- **Correction:** check `position < 1` in `correctCell` and refuse it as `DiverRefusal.cellBeyondCount`, with a test. This is one line and can be done now.

**S3. A test named "present behaviour, not decided (R8)" holds a point that D40 (g) decides, and `database.md` calls it open.**
- **Where:** `units_repository_test.dart:1175`, and `database.md`, "The writes" ("a run dated on the new date itself is not counted, present behaviour, not decided, question R8").
- **What R8 asks:** which cell the millivolts of a checklist dated on the day of a change belong to (questions-for-arnaud.md L197).
- **What D40 (g) says:** count the checklists "dated before the new date". Strictly before is that plain sentence.
- **The test does not set up R8:** it has one cell and no change of cell.
- **Proven by running:** fault E21 (`isSmallerThanValue` becomes `isSmallerOrEqualValue`) fails both the layer test, named D40 (g) as decided, and this "R8" test. So the same behaviour is decided in one test and "not decided" in the other.
- **Correction:** rename the test as a plain D40 (g) test and drop R8 from it and from `database.md`. If an R8 case is wanted, it is the one where the new installation date is the removal day of another cell at that position.

**S4. A decided refusal is held only by the R9 test.**
- **Where:** `units_repository_test.dart:577`.
- **What the test holds besides R9:** a type that is no longer shipped is refused for `addCell` and `changeCell`, and the dates of a cell of that type can still be corrected (D40 (f)). Those are not R9 points.
- **Proven by running:** fault E25 (both conditions of `_checkOffered` dropped except `row == null`) fails only the R9 test.
- **Remark on the same check:** E09 (no `retired` check) and E10 (no shipped-file check) each pass every test. The two conditions are redundant with each other.
- **Correction:** move the retired-type refusals and the correction of the dates into the writes group, under their own name. Then the answer to R9 cannot remove their only test.

**S5. A row that is gone reaches a screen as a `StateError`.** For wave 3.
- **Proven by running:** `setRemovalDate`, `clearRemovalDate`, `archiveUnit`, `unarchiveUnit`, `deleteUnit`, `correctUnit`, `changeCell` and `chooseDefaultUnit` on a missing id each throw `StateError: Bad state: no … 9999`.
- **Why that is not usable:** a screen can tell "deleted by another screen, read again" from a bug only by catching an `Error`.
- **`recordedChecklistsBefore` on a missing cell** returns 0 silently.
- **Correction:** add a typed `DiverRefusal` for a row that is gone, or have the repository return a result type for it. Then document it in the interface.

**S6. The documentation for wave 4 is incomplete.** For wave 4.
- **`deleteUnit`:** its doc says to cancel the numbers of the unit's cells BEFORE the call (D41 (g)). The layer can still refuse the delete (`runInProgress`, `recordedRuns`). Following the doc then leaves a unit that stays with its reminders cancelled until the scheduler runs again.
  - Say that the caller runs the scheduler again after a refusal, or checks `UnitDetail.checklistInProgress` and `hasRecordedChecklists` first.
- **`setRemovalDate` and `clearRemovalDate`** (lines 465-474) say nothing about the reminders. A removed cell loses its pending reminders and its shown one leaves the shade (D40 (l), D43 (ab)). A cell put back is scheduled again.
- **`changeCell`** does not mention the shown notification of D43 (ab).

#### Remarks
- **D43 (u):** the three calls are correct. The shipped row is captured once before the edit. The other uses of `shippedAsStored` in that file (L625, L635, L658) come before any edit. I did not check the uses in other test files.
- **The `ccr_db_test_*` folders:** the author's account holds. About 30 complete runs of the whole `test/`, several with failing tests, under my own TMPDIR left nothing behind. `/tmp` itself holds live folders of other agents' runs, so I could not count leftovers there.
- **Two refusal types for screens.** `LevelEditor` still throws the layer's `RefusalException`, which `level_editor.dart` now re-exports. The editor screen of wave 3 will catch a different refusal type than the other screens. D43 (m) asks for "one typed exception". For wave 3: wrap it, or accept it in a decision.
- **What the `level_editor.dart` export opens:** only value types (`BoundLevel`, `CellTypeLevel`, `LevelLimit`, `LevelScope`, `PartLevel`, `ToleranceLevel`, `UndecidedLevel`) plus `Refusal` and `RefusalException`. It opens no write. The opening is the field of M1.
- **`OpenedData`** keeps `database` and `currentCellTypes` for wave 4. `runCellOf` has not moved.
- **No write of the notification memory:** the repositories write nothing of it and cancel nothing.
- **What was proven by running, apart from the findings above:**
  - Every refusal of D40 (c) to (g), D41 (a), (b), (n) and D42 (a) reaches the caller typed, and the file is left unchanged.
  - The pre-checks hold: model retired, cell count, option, empty or blank name (U+FEFF alone gives `emptyName`), text that cannot be stored (unit name and diver name), type not offered, position beyond the unit.
  - D43 (r): a type change while a value points to the cell gives `valuesPointToCell`.
  - D43 (s): a future installation date is accepted.
  - While a run is in progress, the dates of a cell can still be corrected and a type change gives `runInProgress`.
  - The mapping of `Refusal` is an exhaustive switch.
- **Each repository fault is caught:** E01 to E08 and E11 to E24 each fail at least one test. Only E09 and E10 pass alone (S4).

### 4. Requirements without a test, and gaps of the trace
- **Not proven (gate.py):** PLAT-21, PLAT-30, PLAT-31, CELL-05b, CELL-06, CELL-07b, CELL-11c, CHK-01d, CHK-01f, CHK-17, CHK-18, CHK-19. They belong to wave 3 or 4 by D43 (af) and D41 (m).
- **CHK-01e:** its test proves storage only. D43 (af) still asks for a screen test.
- **New trace gaps under this lens:** none.

### 5. What I did not review
- The other reviewer's lens: the reads, `cell_age_today.dart` (I made no faults in it), and whether each screen of wave 3 gets what it needs.
- The uses of `shippedAsStored` in `run_starter_test`, `seeding_test` and the other test files.
- `database.md` beyond the new section and the paragraph on errors.

### Files kept for a later reviewer
All under `/tmp/claude-1000/s/255942815893/scratchpad/rv-m4w2-e-writes/`:
- **The copy:** `proj/`. Its `build` and `.dart_tool` are deleted, so run `flutter pub get` and the database generation step of `tools/check.sh` in it first.
- **The faults:** `faults.py`. Run `python3 -I faults.py <copy> [names]`. It applies one fault at a time, runs `flutter test test --no-pub` with TMPDIR set to its own `tmp/`, lists the failing tests and restores the file.
  - Names: R8, F7, O9, S2, S3, S4, S6, F10, F12, F5, F6, SCHEMA-S2, E01 to E25.
  - Logs are in `logs/`; the summary is `faults.out`.
- **The writes probe:** `probes/zz_writes_probe_test.dart`. Copy it into `test/data/repositories/` of the copy and run it with `flutter test`. It prints one `PROBE` line per write.
- **The wall probes:** `probes/wall/probe_*.dart`. Copy them into `lib/ui/zzprobe/`, run `flutter analyze` and `screens_reach_the_repositories_test.dart`, then delete the folder. After a correction, the test should fail for probes a, b, c and d.

### Questions for Arnaud
None.

Verdict: do not merge yet (M1: `LevelEditor.database` still hands the screens the whole layer, against D43 (p)).
