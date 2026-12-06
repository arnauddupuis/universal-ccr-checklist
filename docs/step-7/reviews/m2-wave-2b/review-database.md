## Review of M2 wave 2, part b: the database layer (lens: N1–N5 and N7, the schema as it will stay, the hash, the kept file, the opener, the other readers)

The commit can merge once M1 below is done. M1 is the last free chance to strengthen the kept file of version 1. Every closed-run attack I ran was refused in all four modes, the pinned hash is correct, and N1 to N5 and N7 are closed. One class of defect (S1) is still open behind every reader except the one for the hash, and a one-line fix is proven.

### 1. What I reviewed
- **Commit:** 634a204 (branch worktree-wf_de724a02-3f9-1), diff against d012ff8.
- **Checkout:** /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m2w2b-db
- **Probes:** all in /tmp/claude-1000/rv-m2w2b-db:
  - `proj/` is an rsync copy of the checkout after check.sh;
  - `sql/` holds the SQL attacks;
  - `py/` holds the faults and the pinned-hash check;
  - `mutlogs/` holds the fault logs.

### 2. Checks
| Check | Result |
|---|---|
| `tools/check.sh` in the review checkout | exit 0. Ends with "test report: 50 suites, 1 skipped test(s), 1 allowed", "coverage: 5058 of 5114 lines = 98.90%", "00:30 +3: All tests passed!", "PASS". Log: /tmp/claude-1000/rv-m2w2b-db/check.log |
| `git status --short`, review checkout | empty before check.sh, after it, and at the end (HEAD 634a204) |
| `git status --short`, main checkout | `M docs/HANDOFF.md`, `M docs/step-7/decisions.md`, `?? docs/step-7/reviews/m2-wave-2b/`, `?? tools/workflows/m2-data-layer-wave-2b.js`, `?? tools/workflows/m2-data-layer-wave-2b-review.js`. I wrote none of these; the last one was not in the start snapshot. |
| `python3 -I tools/gate.py M2` | "16 requirements, 1 not proven": PLAT-07 |
| Device part of the gate (durable saving on Android) | **not run**: for the device-tester. On Linux (tmpfs) the test printed: median 7.53 ms, slowest 8.20 ms, 52 saves. |

### 3. Findings

#### Must be corrected before the merge

**M1. The kept file of version 1 holds only some of the words of version 1, so a version 2 that misreads the others passes every test.**
- **Where:** test/data/db/kept/closed_runs_v1.sqlite, test/data/immutability_test.dart `makeFixture`, test/data/db/support.dart `closedRun`.
- **What the closed runs hold (read from the committed file):**
  - answer states `passed` and `not_answered` only;
  - warning levels `info` and `critical` only;
  - run origin `typed` only;
  - definition origin `created` only;
  - cell kind `galvanic` only.
- **Missing words:**
  - states `failed` and `skipped`;
  - warning level `warning`;
  - run origins `app` and `scanned` on a closed run;
  - definition origins `shipped` and `imported` on a closed run;
  - cell kind `solidState`.
- database.md, "The words of version 1", says a later version maps renamed words back in `_hashedRun`. Only this file can check that mapping against hashes that the code of version 1 stored.
- **Proven by running:** fault `w_words_misread` makes `_hashedRun` read failed and skipped as passed, warning as info, scanned as app, solidState as galvanic, and imported as shipped.
  - On migration_test and kept_file_test: 9 tests, all pass.
  - On all of test/data: 538 tests, all pass.
- **Correction:**
  - Give the fixture closed runs (or a third and a fourth one) every stored word, with invented content: an answer `failed`, an answer `skipped`, a warning of level `warning`, a value about a cell of a `solidState` type, one closed run `scanned` and one `app`, closed runs of a `shipped` and of an `imported` definition.
  - Extend `expectEveryHashedFieldHolds` to assert each word is present, then write the kept file again once.
  - This also lets M3 below reuse the same single rewrite.
- **Why "must":** after the merge, the kept file of version 1 is never written again (D30). The only later remedy is a second file of version 1, written by checking out the old code.

#### Should be corrected, can come later

**S1. The "database is locked" defect of N2 is reachable through every reader except the one for the hash.**
- **Where:** lib/data/db/drift_local_database.dart `run`, `runInProgress`, `runsOf`, `answersOf`, `valuesOf`, `warningsOf`, `batteryValues`.
- **Conditions I proved:**
  - a text that is not UTF-8 in a row (written by a raw tool, or later by an imported file);
  - then the reader (it throws `DatabaseFailureException(FormatException)`);
  - then a write from a second connection.
- **Result (proven by running, probe `proj/test/data/db/rv_probe_test.dart`, test "P6"):** for all 8 cases, every later write of the layer fails with `DatabaseFailureException(SqliteException): database is locked`.
- **It persists** (`rv_probe2_test.dart`):
  - 3 more writes fail;
  - a read of a sound run through another reader does not clear it;
  - without a second writer, writes succeed.
- **Reach today:** no code in lib calls these readers yet, and the application opens one connection only.
- **Correction:** `cachePreparedStatements: false` in `NativeDatabase.createInBackground` (open_local_database.dart:45), with a test of the 8 cases.
  - With that one change, all 8 cases and the persistence probe write normally (proven by running).
  - Durable saving on Linux, one run each on tmpfs: median 7.81 ms with the cache and 7.68 ms without. That is no evidence about a device.
- **Destination:** before M5, the first screen to call these readers. It is free now: it touches no schema.

**S2. A run can start with frozen copies that do not decode, and once closed it stays unreadable for ever.**
- **What blocks it today:** `startRun` checks only `json_valid`, and the start trigger does not look at `cell_types_json` or `app_texts_json`.
  - Proven on a raw connection: a run inserted with `'{}'` as both files.
  - Read for the layer: drift_local_database.dart:463-515 has no check either.
  - The author's report says the same.
- **Correction:** the code that starts a run (the M5 repository) builds the row and runs `decodeFrozenRun` on it before `startRun`, and refuses a run that does not decode. The same holds for `editLevel` during a run (D23).
- **Destination:** M5.

**S3. A run can start on a retired list of a retired model.**
- **Evidence:**
  - Proven on a raw connection: an insert into `runs` on a definition and model both `retired = 1` was accepted.
  - Read for the layer: `startRun` does not check `retired`.
- **Correction:** a trigger, or a check in `startRun`, so that a new run is refused on a retired definition. Past runs keep theirs.
- **Destination:** M5. Cheap later, since adding a trigger in version 2 needs no table rebuild.

**S4. `checkTheFile` takes any SQLite file whose `user_version` is 1 for its own, and the open then changes its bytes.**
- **Where:** lib/data/db/open_local_database.dart:248-280.
- **Proven by running:** a file of another application (one table, `user_version = 1`, journal mode delete) is accepted ("opened: accepted as ours"). `models()` then fails with "no such table". The file differs at offsets 18, 19, 27, 95, 98 and 99: the WAL mode and the change counter.
- database.md says a SQLite file "that this application did not write" is refused; that holds only at version 0.
- **Correction:**
  - Write `PRAGMA application_id = <constant of ours>` in `onCreate`, in the same transaction as the version.
  - Refuse a file whose application_id is not ours, unless the file is empty.
  - Free before the merge (the kept file would be written once more, with M1). After the merge, every existing file has application_id 0 for ever, so the check must accept 0 with version 1, which is weaker.
  - At least correct the sentence of database.md.
- **Destination:** before the merge if it is taken; otherwise before M11, whose import must check a file before it replaces the database.

**S5. A recorded warning cannot hold a tolerance as its "limit applied".**
- **What this commit added:** levels can be tolerances (centre, distance, and whether a value exactly at the distance raises the level). REQUIREMENTS.md line 127 names printed tolerances ("+/- 2 mV, +/- 0.05"). The plan says: "Recorded warning: … the limit applied"; gate 2: "Every recorded warning keeps its origin: the limit that was applied".
- **The gap:** `recorded_warnings` (schema.drift:293-313) and `HashedWarning` hold one number with a side, no distance.
- `limit_key` into the frozen copy is enough for a printed tolerance, since `definition_json` is held while the run is in progress. It is not enough for a cell-type level, since `cell_types_json` stays open during a run (D23).
- **Evidence:** read only.
- **Correction:** either add the nullable columns `limit_distance_unscaled`, `limit_distance_scale` and `limit_distance_raises_level` to the table and to hash form 1 now, or write in database.md that M3 records a tolerance only by `limit_key`, and accept that.
- **Later cost:** schema version 2 plus hash form 2 beside form 1.
- **Destination:** decide before the merge.

**S6. Frozen copies, and the kept file, hold text of checklist format version 1, which the current decoder must still read.**
- checklist-format.md:232 says "`formatVersion` … `1`; any other is refused". D24 says the format is "version 1 and not frozen". `expectEveryClosedRunDecodes` decodes the kept file with the decoder of the day.
- So any later change of the decoder that refuses those bytes, or reads them differently, breaks the migration test and makes testers' closed runs unreadable.
- **Correction:** a rule in database.md and checklist-format.md: a change of the format that changes how a frozen copy reads raises `formatVersion`, and `decodeFrozenRun` keeps a reader for each version.
- **Destination:** before the gate of M2 (documentation; for the main session). The seeding author raised the same point.

#### Remarks
- **R1. Empty texts are accepted.** `models.name`, `units.name` and the `unit` of a level accept `''` (raw connection, proven; the layer read only). An empty name reads as a name. A `CHECK (length(x) > 0)` is free now; after the merge it means a table rebuild.
- **R2. A cell type whose kind is undecided refuses every value about its cells.** This includes the mandatory millivolts of REQUIREMENTS.md line 99 (proven: the CHECK and the copy trigger both refuse). Both shipped types are decided today. M5 must say why rather than show a generic failure.
- **R3. Cell types are not protected the way units, cells, models and definitions are.** With foreign keys off, `DELETE FROM cell_types` removes the type of a cell that values point to. With them on, `REPLACE INTO cell_types` cascades and deletes that type's levels, the user's edits included. Values keep their own copies, and database.md does not claim otherwise.
- **R4. "Adding a schema version", point 1,** names `schemaVersion` but not `currentSchemaVersion`. A test holds the two equal, so it is caught.
- **R5. Schema changes are not stopped by the triggers,** as database.md documents ("What the triggers do not stop"). `DROP TABLE recorded_warnings` succeeds with foreign keys on, `ALTER TABLE runs DROP COLUMN notes` and `RENAME` succeed in all four modes, and `DROP TABLE runs`, `answers` and `answer_values` succeed with foreign keys off. The hash detects the dropped table (N4).

### Item 1: N1 to N5 and N7
| Finding | Status | Evidence (all run) |
|---|---|---|
| N1 | closed | A leading U+FEFF gives an ArgumentError, also for `reason` (the run stays in progress) and for `valueKey`. U+FEFF inside or at the end of a text is stored and read back equal. A U+FEFF added behind the triggers is a mismatch. Fault `n1_no_bom_check` fails 2 tests in stored_texts_test. |
| N2 | closed for the hash reader | Scenarios E, H and I, and on the new columns I3/I5 (`app_texts_json`) and I4 (`definition_key`): every write after it succeeds, the second verify gives 3 checked and 1 mismatch. Fault `n2_decode_while_stepping` fails 2 tests. The other readers are S1. |
| N3 | closed for defaults | Faults `n3_rebuild_defaults` and `n3b_rebuild_new_fields` (`app_texts_json` set to '{}') each fail the rebuild test. The kept file has no word coverage (M1). |
| N4 | closed | The drop gives `DatabaseFailureException(SqliteException): no such table` from both verifications. Fault `n4_no_rethrow` fails 1 test. |
| N5 | closed | Neither error holds the text. Fault `n5_error_holds_text` fails 2 tests. |
| N7 | closed | Read: the sentence is the first paragraph under "The hash of a closed run". |

### Item 2a: SQL attacks on a file built from the final schema
- **Run:** Python sqlite3 3.50.2, built by `sql/build.py`, attacks in `sql/closed2.sql` and `sql/drops.sql`, outputs `sql/out-closed2.txt`.
- **Setup:** 93 statements in each of the 4 modes. The new columns are covered (`app_texts_json`, `definition_key`, `retired`, NULL kinds).

| Group | fk on, rec off | fk on, rec on | fk off, rec off | fk off, rec on |
|---|---|---|---|---|
| UPDATE, DELETE, REPLACE, upsert, OR IGNORE, OR REPLACE and rowid changes on rows of closed runs (55) | all refused, 0 changed | same | same | same |
| Units, models, definitions, cells that a run points to (delete, new key, REPLACE, OR REPLACE, kind to NULL or to reminder, another model) | all refused | same | same | same |
| `DELETE FROM cell_types` | refused (foreign key) | refused | accepted (R3) | accepted (R3) |
| Run in progress: `app_texts_json`, `definition_key` changed | refused | same | same | same |
| Run on a list of undecided kind; run with another `definition_key` | refused | same | same | same |
| Expected to pass: retired on models, lists, types and levels; `models.name` set to NULL; `cell_types_json` of the run in progress | pass | same | same | same |

- The CHECKs of `cell_type_levels`: a loop of 53 cases (each form; each needed column missing; each forbidden column given; `edited` per form; `applies_to` against `cell_type_id`) found no defect. Only `unit = ''` was accepted (R1).

### Item 2b: what is held where
| Change | Held by |
|---|---|
| A run refused on a list of undecided kind | the database: a trigger (`IS NOT 'checklist'`) |
| A value refused about a cell of undecided kind | the database: a CHECK and the copy trigger |
| `name` NULL only for a shipped model; `retired` only when shipped | the database: CHECKs |
| A run refused on a retired list | held by nothing (S3) |
| Copies that decode | held by nothing (S2) |

- No NULL reads as a value in the layer: `technology` and `kind` stay null in `CellTypeRow` and `DefinitionRow`.
- The kept file holds none of the new shapes: no retired row, no NULL name, kind or technology, only a bound level.

### Item 3: the hash
- **Pinned hash:** `8d5c67a9…5114` is the SHA-256 of the pinned bytes (`py/pin.py`, Python hashlib: True).
- **Table "Fields of version 1":** equals `runHashFieldsV1`, 47 fields in the same order. Every column of the 4 run tables is either in the form, in the table of what is left out, or is `run_id`.
- **The new fields are covered:** faults that leave `appTextsJson` or `definitionKey` out of the form each fail 4 tests.
- **No unseen change found:** the frozen texts are hashed exactly as stored. The only change the hash does not see is the order and spacing of the options, which is documented.
- **Nothing in the form that an M4 correction would change:** it holds row identifiers that the triggers keep, and copies.
- **Possibly missing:** see S5.

### Item 4: the kept file
- Written again in a copy: the same bytes (`cmp`). A second write is refused.
- Its `sqlite_master` equals that of a file the layer creates: 72 objects, version 1.
- Hashed fields hold values that are not defaults, but not every word (M1).
- Its closed runs decode: `expectEveryClosedRunDecodes` passes in check.sh.
- **If the schema changes without a version 2** (both faults made in a copy):
  - a CHECK added on `notes` makes the schema step of check.sh fail ("the schema changed") and the CHK-37 test of the kept file fail;
  - a trigger's message changed is caught by both as well.
- "Adding a schema version" is complete apart from R4 and S6.

### Item 5: the opener
Proven by running:
- **Creation stopped half way:** a throw after the first tables leaves a 4 KB file with version 0 and no objects. The next start creates it (version 1, 72 objects).
- **A process killed in the middle of a creation:** the next start creates the file. The WAL was 0 bytes, so no uncommitted frame was tested.
- **A foreign file:** see S4.

### Item 6: the other readers
The defect is reachable through all of them (S1). Correct it before M5, by turning off drift's cache of prepared statements.

### 4. Requirements without a test, and gaps of the trace
- PLAT-07: not proven (gate.py). It is outside this lens.
- I did not read section 4 of the requirements trace whole.

### 5. What I did not review
- The seeding and frozen copies as content, the start-up, the home screen, the translations: the other two reviewers' lenses.
- These earlier attacks were not run again one by one: a2 to a5 of rc-m2w1c-db and p1 to p5 of rev-m2w2a-freeze. They use positional VALUES that the new columns break; my `closed2.sql` covers their groups with explicit columns.
- requirements-coverage.md, gates.md beyond the row M2, the plan's "Proposed defaults" and "Open", seeding.md whole, and D20 to D29 beyond their summaries.
- The cost of S1's fix on a device.

### 6. Questions for Arnaud
none
