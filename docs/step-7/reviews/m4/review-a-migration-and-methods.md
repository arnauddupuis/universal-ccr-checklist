## 1. What I reviewed

- Branch `worktree-wf_e397a7dc-305-1`, commit ae4e118. Diff against main 3926c7d.
- Checkout: /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m4w1-a-layer (detached, HEAD ae4e118).
- Lens: schema version 2 as a migration and as a closed schema, and the new methods as transactions.
- Probes, copies and logs are all in /tmp/claude-1000/s/255942815893/scratchpad/rv-m4w1-a-layer (copies of the project in `proj/` and `proj2/`, scripts in `py/`, results in `out/`).
- The three earlier probe folders are all still on disk: /tmp/claude-1000/rv-m2w2b-db, /tmp/claude-1000/rc-m2w2a-db and /tmp/claude-1000/rev-m2w1-dba. I re-ran their SQL attack files (closed.sql, closed2.sql, drops.sql, a1 to a3).

## 2. Checks

- **`tools/check.sh` in the review checkout:** last lines `00:30 +3: All tests passed!`, `PASS`, exit 0.
  - `git status --short` was empty before and empty after.
- **`python3 -I tools/gate.py M4`:** `M4: 32 requirements, 20 not proven`. The 12 it counts as proven are all in test/data/db/units_cells_settings_test.dart: PLAT-11, CELL-01, -02, -03, -04, -05a, -19, -20, -22, CHK-01a, -01b, -01c.
- **`python3 -I tools/gate.py M2`, branch against main:** `M2: 16 requirements, 0 not proven` on both. The only line that differs is CHK-37: 8 test files on main, 9 on the branch (schema_version_2_test.dart is added). CHK-14 is not an M2 requirement.
- **Kept file of version 1:** no diff against main.
- **Kept file of version 2, written again in a copy:** I moved it aside and ran `flutter test --dart-define=WRITE_KEPT_FILE=true test/data/db/kept/kept_file_test.dart`. The new file has the same bytes (sha256 a65d02e3…).
  - Its new tables hold values that are not defaults: diver_settings (1, 'Invented diver', 1, 'imperial'), unit_archives (2, '2026-01-01'), cell_notifications in both states, sqlite_sequence.
- **A schema change without a version 3:** I added a CHECK to `unit_archives.archived_on` in a copy and ran the commands of the database step. The `cmp` against drift_schema_v2.json failed ("the schema changed: add a version"). The migration and open-file tests then failed: 17 of them, the fingerprint test among them.
- **A file of version 2 whose schema is not the kept one:** a dropped trigger, a dropped index and an added trigger were each refused with `DatabaseFileRefusedException(schemaNotKept)`.
- **Not run:** nothing in this lens needs a device.

## 3. Findings

### Must be corrected before the merge

**M1. The migration stops for ever on a file of version 1 that holds a row pointing to nothing.**
- Where: lib/data/db/schema_upgrade.dart:41.
- What happens: `upgradeSchema` runs `PRAGMA foreign_key_check` on the whole file and throws on any row it returns, including rows that were already there before the migration. Version 2 rebuilds no table, so the check can only find rows that a tool wrote earlier.
- Proved by running: I built a copy of the kept v1 file with an orphan cell. A connection with foreign keys off (as the sqlite3 command line has by default) inserted unit 2 with a cell, then deleted unit 2. Version 1 opened this file without complaint.
  - Opened through the layer, it fails twice in a row with `DatabaseFailureException … the migration leaves 1 rows that point to nothing: [{table: cells, rowid: 3, parent: units…}]`, and user_version stays at 1.
  - So after the update the diver can never open their history again, until someone repairs the file by hand.
- Recommended correction: keep the check for what the migration itself breaks. Either read `foreign_key_check` before the steps and refuse only rows that are new afterwards, or check only the tables that `rebuildTable` rebuilt. Add a test that migrates such a file (built from the kept v1 file) with nothing changed. Document it in "Adding a schema version", point 4.

**M2. Decision 54 does not hold: a run in progress can still change the cell of a position.**
- Where: lib/data/db/drift_local_database.dart:498 (`setCellRemovalDate`) and :482 (`addCell`). The false claim is in docs/step-7/database.md:112 and in decision 54, line 415.
- What happens: these two version-1 methods have no run-in-progress check, so the refusal that `changeCell` and `clearCellRemovalDate` give is bypassed in two calls.
- Proved by running (probe P1): with a run in progress on the unit:
  1. `saveValue` on cell 1 at position 1;
  2. `setCellRemovalDate(cell 1)` → OK;
  3. `addCell(position 1)` → OK;
  4. `saveValue` on the new cell 2, another step → OK;
  5. `saveValue` on the removed cell 1, a third step → OK;
  6. `completeRun` → OK.
  - The completed run now holds values of two cells at position 1, and one value of a cell that was no longer installed. That is exactly what D40 (f) and decision 54 say can never happen.
- Recommended correction:
  - Refuse with `Refusal.runInProgress` while a run is in progress on the unit: `setCellRemovalDate`, and `addCell` of an installed cell.
  - Add a test of the two-call sequence.
  - Correct database.md:112, which presents the rule as held.
  - `saveValue` could also refuse a cell that has a removal date, but that touches version-1 behaviour: leave it to the main session.

### Should be corrected, can come later

**S1. Nothing tests that the migration writes its version inside its transaction.**
- Where: lib/data/db/app_database.dart:92.
- Fault C7 (that `_writeVersionAndIdentifier()` call removed, so drift writes the version after the transaction): all 163 tests of the targeted set pass. database.md says a crash between the two writes would leave the file refused for ever.
- When: before the merge if it is cheap, otherwise in wave 2.
- Recommended correction: a test database class whose `onUpgrade` calls the real one and then reads `PRAGMA user_version` before drift's own write, expecting 2.

**S2. Cell histories can overlap at one position.**
- Where: `changeCell` (drift_local_database.dart:2214) and `correctCell` (:2124).
- Proved by running (probe P2): position 2 held a removed cell, installed 2025-01-01 and removed 2025-12-01. `changeCell(position 2, date 2025-06-01)` was accepted. `cellsInstalledAt(2025-07-01)` then returns two cells at position 2.
- Why it matters: REQUIREMENTS.md line 169, "its millivolts belong to the cells that were installed at that date". Milestone M5 builds on `cellsInstalledAt`.
- Also seen: a second change on the same day leaves a cell installed and removed that same day (cell 2 in P2). No harm, but it should be stated as a decision.
- When: wave 2, before the screens, or M5 at the latest.
- Recommended correction: refuse a change or an installation date that falls inside the life of another cell at that position, with a `Refusal`.

**S3. Some refusals of D40 that a screen must explain come back as a raw CHECK.**
- `changeCell` dated before the installation of the cell in place, and `correctCell` with an installation date after the removal date, throw `ConstraintViolationException(check)` with SQLite's text.
- `deleteUnit` on a unit whose only run is in progress gives `Refusal.recordedRuns`, which tells the diver to archive. But `archiveUnit` is refused in that state (`runInProgress`), so the advice cannot be followed.
- When: wave 2, before the screens.
- Recommended correction: dedicated `Refusal` values checked by the layer, and `runInProgress` from `deleteUnit` when the only run is in progress.

**S4. "Adding a schema version" is stale for whoever makes version 3** (docs/step-7/database.md).
- Line 15 still says of schema_upgrade.dart: "Nothing calls it while version 1 is the last."
- Point 3 (line 298) still says to add the `schema steps` command to check.sh, which is already there.
- The code sample at line 304 lacks the version write inside the transaction (see S1).
- Point 4 says nothing about rows that already pointed to nothing before the migration (see M1).
- When: with M1.

**S5. CELL-05a is counted as proven without the O2ptima CM.**
- Where: units_cells_settings_test.dart:145.
- The test uses an invented model of 3 or 4 cells. Nothing reads the shipped CM file, nor the choice of 3 or 4 when the unit is created.
- When: the wave of the screen that creates a unit.

### Remarks

- **REPLACE and an archived unit.** `REPLACE INTO units` on a unit with no runs deletes its archive mark and its chosen-default setting when foreign keys or recursive triggers are on (the application sets both on). `REPLACE INTO cells` deletes that cell's remembered notifications, including those already shown, so the same notification could be shown twice.
  - Proved on a raw connection in all four pragma modes. The layer itself never uses REPLACE.
  - A unit that has runs is protected by `units_pointed_no_insert`.
- **Rows left pointing to nothing by raw writes with foreign keys off.** `UPDATE cells SET id=…` or `UPDATE units SET id=…` leave notifications, archive marks or settings pointing to nothing. The layer then throws `StateError` from `forgetScheduledCellNotifications`, and `diverSettings().chosenDefaultUnitId` names a unit that does not exist.
- **Rules held by the layer only, not by the database:**
  - no archiving while a run is in progress (a raw archive under a run is accepted);
  - D40 (f) "no correction of type or position once a value points to the cell";
  - `changeCell` and `rememberCellNotification` both accept their write on an archived unit or a removed cell.
- **Every attack held by a trigger or a constraint**, in the four modes (foreign_keys and recursive_triggers each on and off), on both the created and the migrated file:
  - one installed cell per position: insert, update of the position, removal date cleared, update of the unit, UPDATE OR REPLACE, REPLACE;
  - the number of cells counted against installed cells only: down to 3 after the fourth cell was removed is allowed; refused while a fourth is installed; a removal date cleared beyond the count is refused;
  - the default unit and the archive mark emptied when their unit is deleted;
  - notifications deleted with their cell, and kept when the cell gets a removal date;
  - no run inserted on an archived unit;
  - `cell_types_json` of a run in progress cannot change.
  - The old closed-run attacks give the same result on both files. The only rows that change are through the DDL already known from M2 (DROP or ALTER of a table, DROP of a trigger), which the fingerprint refuses at the next opening. A pointed unit name, model key or cell type can change, by design.
  - The only difference between the two files is `UPDATE OR REPLACE units SET id=1 WHERE id=2`, because unit 2 exists only in the kept v2 file.
- **The kept v2 file stores `imperial` only, never `metric`.** A later version that misreads `metric` would not be caught by the migration test. Cheap to add before the file is committed.
- **`cellsInstalledAt` treats a cell with no installation date as installed at every date.** This is an undocumented decision that M5 will rest on. Add it to the decisions table of database.md.
- **The PLAT-11 quote** drops the bold of REQUIREMENTS.md line 37 ("**Units:**"); the words are the same. The CHK-01a test quotes the whole line 165 but proves only the name.

**What held when I ran it:**
- **Migration through the layer, 8 version-1 files:** the kept file; two installed cells at one position; a removed cell above the number of cells; a level edited by the user; a run in progress; an empty database; a hot rollback journal; a WAL with committed frames not yet checkpointed.
  - Every table of version 1 kept every row unchanged. The new tables are empty. user_version 2, application id kept, `foreign_key_check` empty, `integrity_check` ok.
  - 4 of 4 hashes verify; the empty file has no closed run to check.
  - Each file is accepted when opened again. The hot journal is rolled back first.
- **A unit with two installed cells at one position:** `cellsOf` and `cellsInstalledAt` show both cells; a third is refused; `changeCell` removes both and installs one. This matches database.md.
- **Schema of a migrated file against a new file:** the same set of sqlite_master rows with the same SQL, internal indexes included. The order differs: the three new tables and `cells_of_a_unit` come after the version-1 tables. The fingerprint sorts by type and name, so this is harmless.
- **Transactions:** I injected a throw in the middle of `correctUnit`, `deleteUnit`, `changeCell` and of the real step from 1 to 2. Each time the file was unchanged. After the failed migration the file was still version 1 with the same content, and an opening with the original code migrated it.
- **Unchanged, as required:** run_hash.dart and its pinned test; the vocabulary test; schema_test. No file of tasks B or C is touched. check.sh changes in the database step only. Nothing outside lib/data/db imports drift or sqlite3. The pinned method list only gains entries. The run-table discovery test is unchanged, and the new tables are correctly not run tables.

**Faults made in a copy, and which tests caught them.**

With the fingerprint check on, every schema fault fails 59 to 61 tests through the fingerprint. The behavioural failures below were counted with that check turned off.

| Fault | What fails |
|---|---|
| S1: update trigger of one-per-position forgets a change of position | the raw rules test, plus 3 migration and fingerprint tests |
| S2: the count includes removed cells | "number of cells does not go below an installed cell", the raw count test, the rows of version 2, the migration tests |
| S3: `cells_position_on_update` no longer fires on `removal_date` | the raw count test, plus migration tests |
| S4: `cell_types_json` dropped from the run-in-progress trigger | the D40 (h) level-editor test, 2 immutability tests, the raw test |
| S5: the default unit no longer emptied by the trigger | the raw test on a connection without foreign keys |
| S6: the insert trigger of one-per-position disabled | the two-cells file test and the raw test |
| C1: removal date one day off | 4 tests (CELL-19, cells installed at a date, the two-cells file, the rows of version 2) |
| C2: `correctCell` without its run-in-progress check | 1 test |
| C3: `editLevel` without the numbers-only check | the level-editor refusal test |
| C4: closed-run count off by one | the D40 (g) test |
| C5: `cellsInstalledAt` off by one | 3 tests |
| C6: triggers and views not recreated by the migration | 4 migration tests |
| C7: version written after the transaction | **none** (S1 above) |
| C8: `correctUnit` counts removed cells | 2 tests |
| C9 to C11: run-in-progress refusal dropped from `archiveUnit`, `clearCellRemovalDate`, `changeCell` | 1 test each |
| C12: default unit = the one created last | 2 tests |
| C13: index `cells_of_a_unit` not created by the migration | 3 tests |
| C14: `resetLevel` leaves the level marked edited | 2 tests |
| C15: a shown notification can be scheduled again | 1 test |

## 4. Requirements without a test, and gaps of the trace

- **Each named requirement against REQUIREMENTS.md, and what its test proves:**
  - **Quoted word for word:** CELL-01, -02, -03, -04, -05a, -19, -20, -22, CHK-01a, -01b, -01c (lines 131 to 137 and 165), and CHK-14 and CHK-37 (lines 173 and 175). PLAT-11 drops the bold of line 37 (remark above).
  - **Proved as far as a data layer can:** all of them except CELL-05a (S5 above).
  - **CELL-20:** the layer still allows a correction of the position while no value points to the cell. That follows D40 (f), which treats it as a correction, not a change.
- **The other 20 requirements of M4** are not proven yet. They belong to the later waves.
- **Section 4 of the requirements trace:** not re-read for this lens. The other reviewer of this commit covers what the next waves need.

## 5. What I did not review

- The change signal, the API for the screens, and what version 2 should already hold for M5 to M11 (the other reviewer's lens).
- catalogue_repository.dart and application_data.dart beyond their diff.
- Task A's changes to seeding.md (listed under "Changes I need" in its report).
- Each domain value of the sheets, which needs the domain-checker. No domain value is used in this diff: every fixture is invented.

## 6. Questions for Arnaud

none
