# M2, second wave: what a closed run freezes, and its hash. Implementer report

All five points of the task are built and tested, and `tools/check.sh` exits 0 on the final commit `5329e32`, with a clean tree.

## tools/check.sh
I ran it on `5329e32` in the worktree, after the last commit. The relevant lines of its output:
```
00:11 +906 ~1: All tests passed!
test report: 39 suites, 1 skipped test(s), 1 allowed
coverage: 4220 of 4234 lines = 99.67% (minimum 85%), 52 files under lib/, 7 excluded
00:03 +2: All tests passed!        (integration tests on the Linux target, run by check.sh)
PASS
exit 0
```
Full log: `/tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/63c04285-a8f0-4056-97cf-34125324bddc/scratchpad/wave2-hash/check3.log`

`python3 -I tools/gate.py M2` gives `M2: 16 requirements, 2 not proven`. The two are PLAT-07 and DATA-04, which this task does not own. CHK-37 is now named in 5 test files, FIELD-02 and FIELD-08 in 2 each.

## Worktree
- Path: `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_4e663f6c-1bd-1`
- Branch: `worktree-wf_4e663f6c-1bd-1`
- Started from `240d131`. The start checks passed: the branch is not main, and `merge-base --is-ancestor main HEAD` exited 0.
- Commits: `b55f0a6` (the work), `e2860dd` (corrections before review), `a0b2525` and `5329e32` (sentences of database.md).
- `git status --short`: empty.

## What was built

**1. What a closed run freezes.**
- New columns on `runs`: `definition_origin`, `unit_cell_count`, `unit_hardware_options_json` (a sorted JSON array of the option keys).
- New columns on `answer_values`: `cell_position`, `cell_type_key`, `cell_technology`.
- `startRun` copies the run columns from the definition and the unit rows. `saveValue` copies the cell columns from the cell, on insert and on each update.
- Triggers refuse a copy that differs from its row: `runs_start_with_the_copies_of_their_definition_and_unit`, `answer_values_copy_of_its_cell_on_insert` and `answer_values_copy_of_its_cell_on_update`. `runs_keep_their_unit_and_definition` refuses any later change of the run copies.
- database.md, section "What a closed run freezes", says how a recorded warning tells that its limit came from a created or an imported checklist: through `recorded_warnings.run_id` to `runs.definition_origin` and `altered`. It gives the SQL query and the interface call.

**2. What a run points to, protected on any connection.**
- Triggers `*_pointed_no_delete`, `*_pointed_no_insert` and `*_pointed_no_update` exist on `units`, `checklist_definitions`, `cells` and `models`.
- They refuse the delete of a row that a run points to, a new key (also through `rowid`), and a REPLACE, INSERT OR REPLACE or UPDATE OR REPLACE on any unique key (`model_key`, and the definition triple).
- L3 is closed: a cell cannot move to another unit, a definition cannot become a reminder or go to another model, a unit cannot change model.
- L4 is closed:
  - a new trigger, `units_cell_count_holds_its_cells_on_insert`, catches `REPLACE INTO units`;
  - `units_cell_count_holds_its_cells` now fires on any update, which also catches `UPDATE OR REPLACE units SET id = …`.
- Left open, and tested open under a closed run: the unit name, the cell dates, the cell type, the cell position, the model name and the definition `body_json`. The closed runs still match their hash after these changes.

**3. The hash.**
- New file `lib/data/db/run_hash.dart`: version 1 of the canonical form (`runHashFieldsV1`, 45 fields in a fixed order), its own JSON writer `canonicalJson`, and SHA-256 through `package:crypto`.
- `completeRun` and `abortRun` compute the hash inside the transaction that closes the run, on the content as it will be once closed (status, reason, closing instant). The hash is written in the same update, with `content_hash_form = 1`. CHECKs require a 64-character lowercase hex hash with its form, present exactly when the run is closed.
- `verifyRunHash` and `verifyClosedRunHashes` check the hashes. They read in one transaction and write nothing.
- database.md, section "The hash of a closed run", has:
  - the list of fields, each with the column it is read from today;
  - the list of left-out columns and the reason for each;
  - what the hash detects, and what it does not.
- `crypto` is now a direct dependency: `crypto: ^3.0.8` in pubspec.yaml. In pubspec.lock only `dependency: transitive` became `direct main`; the version and the sha256 are unchanged.

**4. The hash checks of the gate.** `test/data/migration_test.dart` checks every hash, and asserts that 2 closed runs were checked:
- after the upgrade from each kept version;
- after the file is reopened;
- after the test that rebuilds `runs` (the layer is wrapped around the rebuilt database).

Two limits: today the per-version test runs no migration, because version 1 is the only version, so the rebuild test is the one that checks hashes after a real migration. And `fixtureOfVersion` fails for any older version until its file is written in the SQL of that version.

**5. N2.** `schemaUpgradeImporters` now refuses every export of `schema_upgrade.dart`, by any file, `app_database.dart` included. It allows only an import by `app_database.dart`.

**New tests:**
- `test/data/db/run_hash_test.dart`:
  - the field list equals the table of database.md;
  - a change of each field changes the hash;
  - the hash does not depend on row ids or row order;
  - a pointer that finds no row never hashes like a step key;
  - the bytes and the hash of an invented run are pinned. The hash was computed separately with Python hashlib: `51094a85…dfe6b`.
- `test/data/db/run_hash_storage_test.dart`:
  - a reader written apart in the test finds the stored hash;
  - verification after close and reopen finds every run matching, and changes nothing;
  - one trigger dropped from a second raw connection and one value changed: the run is found;
  - every column of every run table is either read into the form, left out with the reason of database.md, or the `run_id`;
  - each column is changed behind the triggers on the completed and on the aborted run, is found, then is set back;
  - unknown form, removed hash, unreadable hardware copy;
  - a run set back to in progress.
- `test/data/db/what_a_run_points_to_test.dart`: the protections in the four modes (foreign keys and recursive triggers, each on and off), L3, L4, the upsert, the duplicate keys through the layer, and the corrections of M4.
- `test/data/db/frozen_copies_test.dart`: the copies through the layer, and the triggers and CHECKs on a raw connection.

**Existing tests changed:**
- `support.dart`, `local_database_test.dart` and `immutability_test.dart`: `completeRun` and `abortRun` take no hash.
- `immutability_test.dart`: the method list has the two verify methods.
- `local_database_test.dart`: a missing unit is now a `StateError`.
- `schema_test.dart`: its raw inserts carry the new columns.
- `migration_test.dart`, test "pointing to nothing": it now deletes `cell_types` instead of `units`, because the new trigger refuses the delete of the unit first.

## Proof that each test fails without what it tests
I made 42 deliberate faults in a copy outside the worktree, one at a time, with the copy rebuilt for each fault in schema.drift. Every one made at least one test fail.

| Faults | Tree they ran on | What the failures show |
|---|---|---|
| F1 to F16 | `b55f0a6` | for example F1, the form leaves out `cellTypesJson`: 3 tests fail, among them "a change of any field … changes the hash" |
| F17 to F42 | final tree | for example F17, the cell-count trigger back to `OF cell_count`: 4 tests fail, one per pragma mode; F41, a run set back to in progress no longer checked: 1 test fails |

F5's line no longer exists in the final code; F41 covers the same selection.

Scripts: `/tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/63c04285-a8f0-4056-97cf-34125324bddc/scratchpad/wave2-hash/faults.py` and `/tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/63c04285-a8f0-4056-97cf-34125324bddc/scratchpad/wave2-hash/faults2.py`. Run `faults.py <copy> <worktree> [F…]`; set `SECOND=1` for the second set.

Outputs: `/tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/63c04285-a8f0-4056-97cf-34125324bddc/scratchpad/wave2-hash/faults-a.txt`, `/tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/63c04285-a8f0-4056-97cf-34125324bddc/scratchpad/wave2-hash/faults-b.txt`, `/tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/63c04285-a8f0-4056-97cf-34125324bddc/scratchpad/wave2-hash/faults-c.txt` and `/tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/63c04285-a8f0-4056-97cf-34125324bddc/scratchpad/wave2-hash/faults-d.txt`.

## Decisions taken
They are rows 17 to 21 of the table "Decisions taken" of database.md, except the last three bullets, which are here only.
- **Columns, not one JSON text, for the frozen scalars (17).** Any SQLite tool can read them, the statistics can query a cell's position at the time of a value, a CHECK can hold them, and a trigger can compare them to their rows. The hardware options are kept as one JSON array: a child table would be one more run table, with three triggers and its rows in the hash.
- **Not frozen (17): the unit name and the cell dates.** Both are corrections of M4. A past record shows the corrected value, and its recorded warnings keep what judged it.
- **Models are protected too; `cell_types` and `cell_type_levels` are left to the foreign keys (18).** A model given a new key would leave the unit and the definition of a run pointing to nothing. No run row points to a cell type: the run freezes the levels, and each value the key and kind of its type.
- **`startRun` throws a `StateError` for a missing unit (19).** Before, it was a foreign key error. It must read the unit to copy from it.
- **How the canonical form is written (20).**
  - It has its own JSON writer, not `jsonEncode`, so that a library change can never alter it.
  - Children are sorted by their bytes and point to each other by their keys in the run, never by row ids.
  - A pointer that finds no row is `[]`, which no key can be.
  - The ids of the unit, the definition and the cell are in the form, because they are what the run points to. Row ids (`runs.id` and the ids of the children) are left out, so an import that numbers the rows again still verifies.
  - The closing instant (`last_changed_at`) is included: it is written in the same update as the hash.
- **The verification returns how many runs it checked (21).** An empty list of mismatches also comes from a check that read nothing.
- **The verification also checks a run that holds a hash while it says it is in progress.** That is a closed run set back behind the triggers. database.md says what one hash per run cannot see: a whole run deleted, or set back with its hash removed. Only the count shows those.
- **A run in progress keeps the copy of its levels and of its checklist without a trigger.** I added no trigger on `definition_json` and `cell_types_json` while the run is in progress, because D23 leaves to M4 and M5 what an edit of a level does to such a run.
- **A value's cell copy is taken again each time the value is written, while the run is in progress.** The task says the copy is taken when the value is written.

## API changes the repositories must follow
- `completeRun(int runId)` and `abortRun(int runId, {required String? reason})` no longer take `contentHash`.
- Two new methods:
  - `verifyRunHash(int runId)` returns `Future<RunHashMismatch?>`;
  - `verifyClosedRunHashes()` returns `Future<RunHashReport>`, with `checkedRuns` and `mismatches`.
- `RunRow` has new fields `definitionOrigin`, `unitCellCount`, `unitHardwareOptions` and `contentHashForm`. Its constructor is no longer `const`.
- `AnswerValueRow.cellAtWriting` is a new field of the new type `CellAtWriting` (position, typeKey, technology).
- `startRun` throws a `StateError` for a unit that does not exist.
- `addModel` or `addDefinition` under the key of a row that a run points to throws `ConstraintViolationException(ConstraintKind.rule)`, not `unique`.
- A row that a run points to cannot be deleted, given a new key, upserted (`INSERT … ON CONFLICT DO UPDATE`) or REPLACEd. The seeding and the start-up rewrite of shipped rows must use UPDATE.
- UPDATE stays open for: the unit name; the cell dates, type and position; the model name; the definition `body_json`. The definition origin and altered mark, the unit's number of cells and its options stay open too; the run has its own copies of them.

## Not done
- No repository, no seeding, no opening of the database at start: these are the next part of the wave.
- Nothing changed in `lib/data/format`, `tools/content` or `lib/data/settings`.
- No device was started and no Android build was run.

## Changes needed in shared files
None outside the files I own.

**For the main session:** decide later whether the frozen copy of the levels (`cell_types_json`) or of the checklist (`definition_json`) of a run in progress may change. D23 leaves this to M4 and M5. Today no trigger refuses it while the run is in progress; once the run is closed, the triggers and the hash hold both.

## Questions for Arnaud
none
