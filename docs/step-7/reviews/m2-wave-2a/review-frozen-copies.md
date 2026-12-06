## Review of M2, second wave, part a: what a closed run freezes, and the triggers on what a run points to (my lens only)

One defect must be fixed before the merge. A raw SQL statement can move a run in progress to another unit, in all four modes. The layer then completes it with a hash that matches.

### 1. What I reviewed
- **Commit:** 5329e32 (branch worktree-wf_4e663f6c-1bd-1), diff against 240d131.
- **Checkout:** /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m2w2a-freeze
- **Read in full:** schema.drift; database.md, sections "Immutability", "What a closed run freezes", "What a run points to" and table "Decisions taken"; `startRun`, `saveValue`, `_close` and the readers in drift_local_database.dart; frozen_copies_test.dart; what_a_run_points_to_test.dart; the author's report; L3 and L4 of the first-wave review; the plan's Immutability row, "Upgrades" and P26.
- **Where I ran things:** in /tmp/claude-1000/rev-m2w2a-freeze. It holds `git archive` copies of 5329e32 (`new/`) and 240d131 (`old/`), and Python SQL probes on a schema built from schema.drift. The Python probes use sqlite 3.50.2. I repeated the main finding through the Dart layer on a file the layer made.

### 2. Checks
- `tools/check.sh`: **not run** (another agent runs it).
- `python3 -I tools/gate.py M2` in the checkout: `M2: 16 requirements, 2 not proven` (PLAT-07, DATA-04), exit 0. Neither belongs to this task.
- **Schema file kept for version 1:**
  - Read: check.sh lines 91-95 dump the schema of `lib/data/db/app_database.dart` and `cmp` every dumped file with `drift_schemas/app_database/<same name>`. A difference fails with "the schema changed".
  - Run, in `new/`: `build_runner build` exit 0, then `drift_dev schema dump`, then `cmp`. Result `same: drift_schema_v1.json`. So the kept file is the schema of schema.drift.
- **Probe test** `new/test/data/db/review_lens_test.dart` (scratch copy only): `00:01 +28: All tests passed!`, with the outputs quoted below.
- **Device timing:** not run (part b, for the device-tester).
- `git status --short` in the checkout before and after: empty. HEAD 5329e32 both times.

### 3. Findings

#### Must be corrected before the merge

**M1. A run in progress can be moved to another unit, or a new run can take over its rows, from any connection.** This breaks D22 ("a run keeps its unit, its checklist and its altered mark from its start") and the claim at schema.drift:341, "What a run is of, on which unit, and the copies it started with never change". It also gets around the trigger from the first wave that keeps a value on a cell of its run's unit (MOD-02b).

- **Cause:**
  - `runs_keep_their_unit_and_definition` (schema.drift:342-350) is an UPDATE trigger only, and does not cover `id`.
  - `REPLACE INTO runs` deletes the run in progress and inserts it again. That insert is checked only against the new unit (`runs_start_with_the_copies…`, schema.drift:325-339). Its answers and values are not checked again.
- **Proven by run, through the layer, on a file the layer made.** For each pragma mode, a raw `REPLACE INTO runs … SELECT id, <unit 2>, …, 3, '[]' … WHERE id = <open run>`, then `db.completeRun(open)`:
  ```
  REPLACE fk=true rec=true [OK] close=completed run.unitId=2 (was 1) values: [cell of unit 1] hashes 3/0
  REPLACE fk=true rec=false [OK] close=completed run.unitId=2 (was 1) values: [cell of unit 1] hashes 3/0
  REPLACE fk=false rec=true [OK] ...same
  REPLACE fk=false rec=false [OK] ...same
  ```
  The result is a completed record on unit 2 that holds a millivolt of a cell of unit 1, and its hash matches.
- **Second form, foreign keys off.**
  1. A raw `UPDATE runs SET id = 99 WHERE id = <open>` leaves the run's answers and values with no run.
  2. The layer opens the file without complaint.
  3. `cancelRun(99)`, then `startRun` on unit 2, which reuses the free id.
  ```
  REKEY opened open=3 fresh=3 on unit 2: values adopted=1 [CellSubject(1)] close=completed hashOK=true
  ```
- **Correction:**
  - Add `NEW.id IS NOT OLD.id` to `runs_keep_their_unit_and_definition`.
  - Add a `BEFORE INSERT ON runs` trigger that refuses the insert when a row of `runs`, `answers`, `answer_values` or `recorded_warnings` already carries `NEW.id`. This closes REPLACE and the take-over of left-over rows.
  - Test both in the four-mode loop of what_a_run_points_to_test.dart.

#### Should be corrected, can come later

**S1. The frozen copy of the checklist is not held to its definition (part b, before any repository calls `startRun`).**
- database.md:103 and the report say it on purpose: the caller gives `NewRun.definitionJson`, and no trigger checks it.
- A run can therefore carry `definition_origin='shipped'` and `altered=0`, both checked, next to a body that is not its definition's.
- Run, all four modes: insert a run with `definition_json='{"not":"the body"}'`, then `UPDATE runs SET definition_json=…, cell_types_json=…` on the run in progress. Both are accepted.
- Plan P26 says "a run in progress finishes on the version it started with", and D23 leaves only the levels open.
- `startRun` can copy `body_json` without reading it, as it already copies `altered`.
- **Correction:**
  - Drop `NewRun.definitionJson`.
  - Add `NEW.definition_json IS d.body_json` to the start trigger.
  - Add `definition_json` to `runs_keep_their_unit_and_definition`.

**S2. The copy of a cell is taken again at each write, so one run can hold copies that disagree with each other or with its own copies (M4; the count check can come in part b).**
- Run, in SQL that does what `saveValue` writes:
  - Swap the positions of cells 1 and 2 while the run is in progress, then rewrite only the value of cell 2, then close. Result `[(300, cell 1, pos 1), (302, cell 2, pos 1)]`: two millivolts at position 1 and none at position 2.
  - A value about a cell at position 4 is accepted in a run whose `unit_cell_count` is 3, after the unit was raised to 4 cells: `pos beyond run count: [(3, 4)]`.
  - A type corrected in the middle of a run leaves the earlier values with the old type and the later ones with the new type.
- Context: REQUIREMENTS.md L133 says "A cell does not change position and does not move to another unit, not in the first version". The brief left the position to M4.
- **Correction:**
  - A trigger `NEW.cell_position <= (SELECT unit_cell_count FROM runs WHERE id = NEW.run_id)`.
  - Then one rule that M4 picks: either the copy is taken at the first write only, or `_close` takes every copy of the run again in the closing transaction.

**S3. Rewriting shipped rows: part b must avoid three traps that nothing enforces.**
- **`INSERT OR IGNORE` is refused on a row that a run points to (run).** The BEFORE INSERT trigger aborts before the conflict is resolved, so the row is not quietly skipped. database.md:133 names only the upsert.
- **`REPLACE INTO cell_types` with foreign keys on deletes every level of the type in cascade, edited ones included (run).** Layer probe: `types[invented-type:galvanic:[]]`. The plan, "Upgrades", says "The user's edits of levels are kept, as edits".
- **A new version cannot drop a model's cell count or hardware option that a unit uses (run).** The foreign key refuses it.
- Everything else part b may rewrite stays open to UPDATE on a row that a run points to, in all four modes (run):
  - models: name, model_key, origin;
  - definitions: body_json, version, origin, altered, copied_from_id (kind and model_id stay refused);
  - cell types: type_key, technology;
  - every level column;
  - adding or deleting an unused cell count or option.
- **Correction:** say all of this in database.md and in part b's brief.

**S4. Tests missing on the "must still be allowed" side (part b).**
- what_a_run_points_to_test.dart:240 covers the unit name, the cell dates, type and position, the model name and the definition body.
- It does not cover the other columns that S3 lists as open, nor the cancel path.
- I proved by run that these pass in all four modes:
  - cancel a run, then delete the cell it alone pointed to;
  - a unit and a definition that only a cancelled run used can be deleted;
  - a cell created for a past date (REQUIREMENTS.md L170: "the cells are created on demand"), and a value of the run on it.
- **Correction:** pin them in a test, so that a later trigger cannot refuse them silently.

#### Remarks

- **R1. Corrected cell dates on a past record.** database.md:111 shows the corrected dates on purpose. A value is tied to its cell by id, so a correction can leave a past record's millivolts on a cell whose installation date is now after the run's date. That contradicts REQUIREMENTS.md L170, "its millivolts belong to the cells that were installed at that date". Nothing checks it. M4 should decide, for example by flagging such a correction.
- **R2. Through the interface, the past record does not change.** Run, both foreign-key modes, completed and aborted runs. Each change below gave `record-same=true hashes=2/0`:
  - unit: cell_count, options, name;
  - model: name, key, origin;
  - cell: position, type, dates;
  - definition: body, origin, altered, version, key;
  - level values; the cell type's key and kind; a REPLACE of the cell types;
  - `editLevel` and `setCellRemovalDate`.

  What `RunRow`, `answersOf`, `valuesOf` and `warningsOf` return is unchanged. Only the rows around the record change:
  - unit name and cell dates, which database.md shows on purpose;
  - the model's name, key and origin, which are frozen nowhere;
  - the definition's key and version, which are in the frozen body only if S1 holds.
- **R3. With foreign keys off, a run with a unit that does not exist is accepted, with an unchecked cell count (run).** Afterwards `INSERT INTO units VALUES (77,…)` is refused with "row that a run points to". `DROP TABLE units` also passes with foreign keys off; that is the same class as dropping triggers (database.md:93).
- **R4. Wording.** database.md:99 says "a trigger refuses one that differs from its row when it is written". A raw `UPDATE answer_values SET number_unscaled=…` after the cell changed keeps the old copy (run), because the trigger fires only on its own columns. This is true of `saveValue`, not of every write.
- **R5. Unindexed lookups (read only, not measured).** The new triggers look up `answer_values.cell_id`, `runs.unit_id` and `runs.definition_id`, which have no index. The cost grows with history on writes to cells, units and definitions, not on `saveValue`.

#### Cost (numbers only)
- 1000 `saveValue` calls per measure, three repeats, history of 0 and of 300 closed runs with 10 values each.
- Per call, after the first repeat:

| Value written | 240d131 | 5329e32 |
|---|---|---|
| about a cell, insert | 0.49-0.59 ms | 0.70-0.81 ms |
| about a cell, update | 0.47-0.56 ms | 0.67-0.75 ms |
| about no cell, update | 0.48-0.56 ms | 0.51-0.57 ms |

- First repeat, cold: 1.12 ms against 1.41 ms.
- The difference for a value about a cell is about 0.2 ms. It includes the extra `_cellNow` SELECT, not only the triggers.
- **Limit:** the files were on tmpfs (`findmnt /tmp` says tmpfs), so there is no fsync cost. The fsync cost is the same before and after.

### 4. Requirements and trace gaps
- **Requirements without a test:** PLAT-07 and DATA-04, not owned by this task.
- **FIELD-08:** frozen_copies_test.dart:34 shows that a run keeps its unit's options. That supports "representable" only indirectly.
- **Trace gaps that touch this lens:**
  - G25 (past records after an edit): answered by the frozen copies, subject to S1.
  - G36 (past date: which cells): REQUIREMENTS.md L170 now answers it; see R1.
  - G20 (Q28, a replaced cell's identity): I did not check whether it is answered.

### 5. Not reviewed
- The hash: run_hash.dart, run_hash_storage_test.dart, run_hash_test.dart, the hash part of migration_test.dart (another reviewer).
- Point 5 of the brief (N2).
- The author's 42 deliberate faults were not rerun.
- The device timing.

### 6. Questions for Arnaud
none
