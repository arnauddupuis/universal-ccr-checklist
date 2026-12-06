## Correction round review: M2 wave 1, database task. Commit f3c5f8d (branch worktree-wf_99638254-8b2-1)

I read it in the detached checkout /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m2w1c-db, at HEAD f3c5f8d817b3c03b4b67c5d220177b9d5320d196. The diff I read is `GIT_OPTIONAL_LOCKS=0 git diff 4f60c44 f3c5f8d`, 14 files.

My probes, mutations and outputs are all in /tmp/claude-1000/rc-m2w1c-db/:
- SQL attacks a1–a5, run in the four modes, and their out-*.txt.
- mut/, holding the mutation scripts and their outputs.
- copy/, a tar copy of the checkout used for the Dart probes and the mutations.

I wrote nothing in the checkout or in the first reviewers' folders.

### Checks
- **`git status --short`:** empty before; empty after check.sh, the probes and the mutations.
- **`bash tools/check.sh`** (run once, in the checkout): exit 0.
  - Analysis: `No issues found!`
  - Tests: `00:11 +566 ~1: All tests passed!` and `test report: 28 suites, 1 skipped test(s), 1 allowed`.
  - Coverage: `coverage: 1662 of 1675 lines = 99.22% (minimum 85%), 41 files under lib/, 7 excluded`.
  - Linux integration: `00:03 +2: All tests passed!`
  - Last line: `PASS`. Log: /tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/63c04285-a8f0-4056-97cf-34125324bddc/scratchpad/rc-check.log
- **`python3 -I tools/gate.py M2`:** exit 1, `M2: 16 requirements, 9 not proven`.
  - Not proven: PLAT-07, DATA-04, MOD-03, MOD-04, MOD-05, FIELD-01, FIELD-02, FIELD-03, FIELD-08. This is expected for wave 1.
- **SQL attacks:** they ran on Python's SQLite 3.50.2, on a file that the first reviewer's build.py built from schema.drift.
- **Dart probes and mutations:** they ran with `flutter test` on the bundled SQLite 3.54.1, which the probe printed.
- **Not run:**
  - The device timing (`integration_test/durable_saving_test.dart`). It is wave 2 and goes to the device-tester.
  - Any Android build.

### Status of each finding sent to this round

| Finding | Status | Evidence |
|---|---|---|
| Schema M1(a): no cascade; cancel deletes explicitly | closed, with a new test gap (L2 below) | Attack a4, FK on: `DROP TABLE runs`, `answers` and `answer_values` each give `REFUSED: FOREIGN KEY constraint failed`, 0 closed rows changed. Mutation `cascade_back` fails the "no foreign key deletes in cascade" test. Mutation `cancel_no_tx` (cancelRun without the transaction): `+80: All tests passed!` |
| Schema M1(b): rebuild procedure and its test | closed, with a new defect (B1) | On f3c5f8d my probe gives `units before=1 after=1 fkcheck=0 fk=1`. The mutation `fk_left_on` fails the rebuild test (and 3 others), `no_view` fails it, and `no_fk_check` fails "rolled back". The mutations `no_transaction`, `no_readback`, `no_triggers` and `no_view_drop` each give `All tests passed!` |
| Schema M1: is the exemption narrow? | narrow from outside lib/data/db; not narrow inside it (L1) | In the copy, drift_local_database.dart was given `import "package:…/schema_upgrade.dart";` and a method that calls `upgradeSchema(_db, …)`. immutability_test gave `+18: All tests passed!`, and `flutter analyze` gave `No issues found!` |
| Schema M2: the two sentences of database.md | closed | database.md:54 and decision 6 now say "only on a connection that has set `foreign_keys = ON`", which matches attack a1: deleting or re-keying a parent is accepted with FK off and refused with FK on. |
| Schema M3: frozen levels required at close | closed (see L6) | a2: `UPDATE runs SET status='aborted', content_hash='h', cell_types_json=NULL` gives `REFUSED: CHECK … cell_types_json`. Mutation `no_m3` fails 2 tests. |
| Schema S2: a value's cell is of the run's unit | closed on answer_values (hole from the cells side: L3) | a2 and a4, 4 modes: `REFUSED: value of a cell of another unit` (insert, update, INSERT OR REPLACE). `no_s2` fails 2 tests and `no_s2_update` fails 1. But `UPDATE cells SET unit_id=5 WHERE id=2` gives `OK` in all modes. |
| Schema S3: altered mark taken from the definition | closed | a4: `run without the altered mark of its definition`; `UPDATE runs SET altered=1` on the open run is refused. Mutations `altered_caller` (layer) and `no_altered` (schema) each fail a test. |
| Schema S4: run tables by column; WHEN clause read | closed | Probes rerun: A `missing=[run_photos BEFORE INSERT, …UPDATE, …DELETE]`, B `missing=[runs BEFORE UPDATE]`, C `missing=[run_photos BEFORE INSERT, run_photos BEFORE DELETE]`, D `missing=[answers BEFORE UPDATE]`. validate_probe: `comparing answers_closed_no_delete … does not contain anything with this name`. My probe E (an extra `RAISE(IGNORE)` in the body) gives `missing=[answers BEFORE DELETE]`. |
| Schema S5: checklist of the unit's model, never a reminder | closed at insert (hole from the definition and unit side: L3) | a4, 4 modes: `REFUSED: run of a definition that is not a checklist of the model of its unit`. Mutations `no_s5` and `s5_model_only` each fail 2 tests. |
| Schema S6: never inserted closed | closed | a2 and a4: `REFUSED: closed run is immutable: runs`. `no_s6` fails the test. |
| Schema R1: dates and times that do not exist | closed | a2: `2026-13`, `2026-99-99`, `2026-00-00`, `''`, `2026-02-31` and `99:99` are all REFUSED. `r1_glob_only` fails the test. |
| Schema R2: cell count against the cells | closed for UPDATE; hole through REPLACE (L4) | a4: `UPDATE units SET cell_count=1` gives `REFUSED: unit has a cell beyond this number of cells`, and `no_r2` fails the test. a5: `INSERT INTO model_cell_counts VALUES (1,1); REPLACE INTO units VALUES (1,1,'U',1);` gives `OK` in all 4 modes, with cell 2 left at position 2. |
| Schema R3: warning guard | closed | a1 and a4, FK off: `REFUSED: closed run is immutable: recorded_warnings`. `no_r3` fails 2 tests. |
| Schema R5: view reads closed runs only | closed | `no_r5` fails 2 tests. |
| Schema R6 / layer S7: one folder | closed | build.yaml `test_dir: test/data/db/generated/`. |
| Layer M1: refusal classified from the SQLite error | closed | proof_test rerun: `in-progress FK error surfaced as ConstraintViolationException`. The mutations `no_code` and `contains` each fail the mapping test. |
| Layer M2: no drift type leaves the interface | closed | edges_test rerun: `FK error type: ConstraintViolationException`, `second run error type: RunAlreadyInProgressException`, `closed: ClosedRunException`. The mutation `no_unwrap` fails 18 tests. A background-isolate SQL error inside upgradeSchema surfaces as DriftRemoteException, but that is migration code and not the interface. |
| Layer M3: a write that fails leaves nothing | closed | edges_test: `answers after failed write: 0`; lastChangedAt unchanged. |
| Layer M4: readers; two models and two units | closed | Mutations `cells_any_unit`, `runs_any_unit`, `defs_any_model` and `model_sets_mutable` each fail the MOD test. |
| Layer M5: CELL-21 per unit, by date | closed | Mutations `(unit_id = :unit_id OR 1)` and `ORDER BY run_id` each fail the CELL-21 test. |
| Layer M6: CHK quotes in migration_test | closed | migration_test.dart:7-11 quotes REQUIREMENTS.md lines 175 and 173 word for word. |
| Layer S1: every write touches last_changed_at | closed | Mutation `timer_no_touch` fails "every write of a run marks the run as changed now". |
| Layer S2, S3, S5, S6; R2, R4 | closed (read; author's mutations not rerun except S6) | S3 test at local_database_test.dart:125; S5 at :157 asserts `tempDirectory` and `TEMP_STORE=2`; the exclusion is `^lib/data/db/[^/]*\.g\.dart$`; the R4 text is in database.md decision 2. |
| Vocabulary | closed | local_database.dart:29-102 stores exactly info/warning/critical, low/high, checklist/reminder, shipped/created/imported and galvanic/solidState. database.md:62-70 lists those, plus printed/manual/requirements/arnaud/proposed/user and mV/V/bar/%/s/min/h/months/years. The only `solid_state` left is the negative test at schema_test.dart:353. |
| Closed-run immutability overall (a1–a3, four modes) | holds | `grep -c 'CLOSED ROWS CHANGED'`: 0 in out-a1, out-a2, out-a3 and out-a4b. |

### Blocks the merge

**B1. The rollback of a failed migration is not proven, and the test titled "rolled back" cannot see it.**
- **Where:** test/data/migration_test.dart:201-230.
- **What the test checks:** `snapshot()` (lines 54-76) holds the run tables and the schema only. The step deletes `units`, which is not a run table.
- **Mutation `no_transaction`:** in lib/data/db/schema_upgrade.dart, `db.transaction(() async {…})` was replaced by a plain call. Running `flutter test test/data/migration_test.dart test/data/immutability_test.dart` gave `+24: All tests passed!`
- **My probe on the same mutation:**
  - `PROBE rollback: error=StateError fk=1 units before=1 after=0 fkcheck=5`: the migration is kept, and the closed runs point to a unit that no longer exists.
  - `PROBE middle: … views=0`: after an error in the middle, the view is gone.
- **On f3c5f8d the code is right:** `units before=1 after=1 fkcheck=0`; `views=1`.
- **Why it blocks:** "nothing of the migration is kept" (database.md:133) is what protects a diver's history in every future version, and no test would catch its loss.
- **Correction (tests only):**
  - In "a migration that leaves a row pointing to nothing is rolled back", also assert that `PRAGMA foreign_key_check` is empty after the failure and that the count of units is unchanged. Better: snapshot every table, not only the run tables.
  - Add a case where a step throws in the middle, after `rebuildTable`, and assert that the view and every trigger are still there.

### Does not block the merge

- **L1. The exemption can be reached from inside lib/data/db.**
  - immutability_test.dart:860-867 finds who imports schema_upgrade.dart by the literal `'schema_upgrade.dart'`. A package URI or a double-quoted import passes.
  - Probe: drift_local_database.dart imported it and called `upgradeSchema(_db, …)` on the application's own connection. Result: `+18: All tests passed!` and `No issues found!`
  - Today's harm is limited: the immutability triggers still hold with foreign keys off (attack a1), and `foreign_key_check` rolls the call back.
  - Correction: resolve each import as `databaseImportsOutside` does, and allow app_database.dart only.
  - Where: the second wave, before the repositories are written.
- **L2. "in one transaction" of cancelRun is not proven.**
  - The code is one transaction (`_write`, drift_local_database.dart:679).
  - Mutation `cancel_no_tx`: `+80: All tests passed!` The test title at local_database_test.dart:1056-1058 claims more than it proves.
  - Only an in-progress run is at stake. a4 shows that the cancel-style deletes aimed at closed runs are refused (`REFUSED: closed run is immutable: recorded_warnings`), and the migration and immutability tests show `cancelRun` on a closed run throws ClosedRunException with no row changed.
  - Correction: a raw trigger that refuses the `DELETE` of the run, then assert that its answers, values and warnings are still there.
  - Where: the second wave.
- **L3. The new invariants can be undone from the other side, in all four modes.** No method of the layer does any of these.
  - `UPDATE cells SET unit_id=5 WHERE id=2`: a value of the open run then points to a cell of another unit, which undoes S2.
  - `UPDATE checklist_definitions SET kind='reminder'` and `… SET model_id=3`: the run is then of a reminder or of another model, which undoes S5.
  - `DELETE FROM unit_hardware_options; … UPDATE units SET model_id=2`.
  - This goes with the item "what a closed run freezes" (README, "Kept for the second wave"). database.md:46 and :56 say "a cell of the unit of the run: trigger"; add "at insert and update of the value".
  - Where: the second wave.
- **L4. The R2 trigger is bypassed by `REPLACE INTO units`** (a5, all four modes).
  - Correction: a `BEFORE INSERT ON units` trigger with the same WHEN on `NEW.id`. It fires before REPLACE deletes the row.
  - Where: the second wave, with schema S1 (the REPLACE of a unit).
- **L5. Pieces of the procedure that no test can see today.**
  - `no_readback`: the read-back of `foreign_keys` after the `finally` is skipped when there is an error. An error never leaves them off: probes `fk=1` after a Dart error, after an SQL error and after the foreign-key-check error.
  - `no_triggers`: passes, because N+1 is the same schema and alterTable's step 8 recreates the triggers of `runs` from their old text.
  - `no_view_drop`: changes no behaviour, because drift's alterTable already drops and recreates the views (drift 2.35.4 migration.dart, around lines 280-306). Only the pinned count of the no-bypass test notices. database.md:135 gives a reason for the drop that comes from raw SQL, not from drift; soften it.
  - Correction: when version 2 arrives, its migration test changes a trigger text in the file before migrating.
  - Where: the first schema change.
- **L6. A run started without `cellTypesJson` can never be completed or aborted, only cancelled.**
  - `NewRun.cellTypesJson` is `String?` (local_database.dart:678), there is no method to set it later, and the CHECK refuses the close. local_database_test.dart:656-679 shows both refusals.
  - REQUIREMENTS.md: "The diver can abort at any moment".
  - Decision 4 and README line 30 keep the moment the copy is taken for wave 2.
  - Correction: make it required in `NewRun`, or let `completeRun` and `abortRun` take it. It must be settled before any run screen calls `startRun`.
  - Where: the second wave.
- **L7. Decision 6:** a warning of the run in progress that points to an answer of a closed run is reported as `ClosedRunException`, although the run written to is open. Only a caller's bug reaches it, and the doc of `recordWarning` says so. Acceptable; see the decisions below.

### Decisions the author took alone
1. **Sources and units stay free text:** sound. A CHECK would make every new word of the format a rebuild of a run table. The pin test is the main session's.
2. **`runs_keep_their_unit_and_definition`:** sound for what the plan says today.
   - P24 (plan.md:248): "To import a paper sheet, the diver first chooses the unit and the checklist". P1 (plan.md:225): the scanned sheet is the run in progress, and it can be cancelled.
   - Without the trigger, an update would undo S3 and S5.
   - Its protection covers the runs side only (see L3).
3. **R2 counts removed cells:** sound. History keeps each cell's position valid. REQUIREMENTS.md:137 has the user choose 3 or 4 cells at creation and says nothing of a later change; M4 must know that the count cannot drop below a removed cell's position.
4. **Frozen levels only at startRun:** to change. The decision itself is for wave 2, but today's API is a dead end (L6).
5. **Year 0000 and 24:00 refused:** sound. It matches `CalendarDate` ("The year, from 1 to 9999", calendar_date.dart) and `ClockTime` (`hourOutOfRange`, "between 00 and 23").
6. **ClosedRunException for a warning that points into a closed run:** sound enough, and documented. Mapping a trigger hit that comes from another run to `ConstraintKind.rule` would be more exact; it is not needed now.
7. **Result codes from package:sqlite3; `DriftRemoteException` from `package:drift/isolate.dart`:** sound.
8. **API changes:** sound. The probes adapted with no other change.
9. **Notes for reviewers:** accurate. a3's reminder case stops at the foreign key with FK on and reaches the trigger with FK off; I confirmed the trigger directly in a4.

Shared files: build.yaml, tools/coverage-exclusions.txt and drift_schema_v1.json changed, all allowed by the correction brief (R6, R2, "may still be changed and dumped again"). tools/check.sh, .gitignore and pubspec are unchanged. I found no domain value in schema.drift or lib/data/db (gate 2).

### Requirements and trace
- **Requirements without a test:** PLAT-07, DATA-04, MOD-03, MOD-04, MOD-05, FIELD-01, FIELD-02, FIELD-03, FIELD-08, as gate.py reports. They are wave 2 or another task.
- **Tested in this task:** DATA-05, MOD-01a, MOD-01b, MOD-02a, MOD-02b, CELL-21 and CHK-37 (CHK-14 too, in the test titles). A mutation fails each MOD and CELL-21 test.
- **Requirements trace:** I did not read section 4 of `docs/step-5/research/requirements-trace.md`.

### What I did not review
- Section 4 of the requirements trace.
- schema_test.dart and support.dart, beyond the tests that the mutations hit.
- The S2 durability test and the S3 and S5 mutations of the author: read, not rerun.
- The device and Android parts.
- The format task.

### Questions for Arnaud
None.

**Verdict:** correct B1 first; it is a test-only change. Then merge.
