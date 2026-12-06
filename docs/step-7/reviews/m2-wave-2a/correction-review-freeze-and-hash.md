## Review of the M2 wave 2a correction round: what a closed run freezes, and its hash

**Verdict: merge.** Every finding sent to this round is closed, and each has a test that fails when its fault comes back. Nothing I ran makes the layer write or keep a wrong record. Two residual defects of hash M1 and hash M2 go to part b, as N1 and N2 below.

**What I reviewed**
- Commit b7654cc (branch worktree-wf_4e663f6c-1bd-1), against 5329e32: the commits 0430ab5, 4048a0d and b7654cc. I read the whole correction diff.
- Checkout: /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m2w2ac-db. HEAD is b7654cc.
- Every probe ran in copies under /tmp/claude-1000/rc-m2w2a-db:
  - `proj/` is b7654cc;
  - `old/` is 5329e32, made with a read-only `git archive` (outside the list of git commands I was given);
  - `mut/` holds the faults;
  - `py/` holds the Python probes, on Python's SQLite 3.50.2.

### Checks

| Check | Result |
|---|---|
| `tools/check.sh` in the checkout | exit 0. Last lines: `00:03 +2: All tests passed!`, `PASS`. It printed "test report: 41 suites, 1 skipped test(s), 1 allowed" and "coverage: 4277 of 4291 lines = 99.67%". |
| `git status --short` | empty before the run, after it, and at the end |
| `python3 -I tools/gate.py M2` | "16 requirements, 2 not proven": PLAT-07 and DATA-04, both part b |
| gate.py for M0 to M14 | No requirement of another milestone is newly counted. M7 CHK-14 is the same as on main. |
| Kept file written again in a copy | Same bytes as the committed file, and the same content (sqlite_master, user_version, every row). A second write is refused. The file is 160 KB. |
| Device test | not run (part b) |

### Table

| Finding (review, label) | Status | Evidence |
|---|---|---|
| Hash M1 (lone surrogate) | closed, with a residual defect (N1) | The probe now gives an ArgumentError, the run stays in progress, and an abort with a corrected reason matches its hash. Removing `_storable(reason)` fails 2 tests in stored_texts_test; removing the read-back fails the rollback test. A leading U+FEFF still goes through (N1). |
| Hash M2 (one damaged run) | closed, with a residual defect (N2) | `x'ff'` in each of the 27 TEXT columns of the 4 run tables, in each closed run (54 cases): one mismatch with no computed hash, 2 runs checked, the other run matches. If the listing decodes `notes` again, the M2 test fails. N2 appears only when another connection writes. |
| Hash M3 (fixture fills every field) | closed (gap in N3) | The review's mutation (the rebuild loses notes, location and buddy) fails the rebuild test: "Expected: empty, Actual: [RunHashMismatch, RunHashMismatch]". |
| Hash M4 (identifiers in the form) | closed | database.md is reworded. With `unitId` taken out of the form, the renumbering test and the column test fail. |
| Hash S1 (kept file) | closed | Written again: same bytes. The migration test checks the stored hashes without recomputing them. A wrong reader (`location` read from `buddy`) fails 4 tests: the kept-file test and 3 in run_hash_storage_test. The author says only the kept-file test fails, which is wrong but harmless. |
| Hash S2 (options as a set) | closed | Documented in database.md and decision 26. The pinned hash is unchanged. |
| CHK-37 out of run_hash_test | closed | Taken out of the title and the header comment. |
| Copies M1 (REPLACE, new key) | closed | Probes in the 4 modes: both REPLACE probes, `UPDATE id` and `UPDATE rowid` are refused. `UPDATE OR REPLACE` of `id` and of `unit_id` is refused. A run deleted, then a new run inserted with the key SQLite picks or with id 3, is refused. Removing the AFTER trigger fails the FK-off tests; removing the BEFORE trigger fails 4; removing `NEW.id` from the keep trigger fails 4. |
| Copies S1 (body copied and held) | closed | Removing the body check from the start trigger fails frozen_copies; removing `definition_json` from the keep trigger fails 5 tests. |
| Copies S2, first half (position within the run's cells) | closed | Turning the insert trigger off fails the test in all 4 modes. |
| Copies S3 (what the seeding may do) | closed | database.md only; I read it. |
| Copies S4 (what must stay allowed) | closed | A fault that refuses deleting a unit fails 5 tests. |
| Copies R4 (wording) | closed | database.md and the schema.drift comment; read. |
| Copies R5 (indexes) | closed | Dropping `runs_of_a_unit` fails the EXPLAIN QUERY PLAN test in schema_test. |

### Blocks the merge
None.

### Does not block the merge

**N1. A text that starts with U+FEFF is stored as given but read back without it.** Destination: part b, with the repositories. The guarantee "stored exactly as it is given, or refused" (database.md line 155, `LocalDatabase` doc) is false for a leading U+FEFF.
- What I saw:
  - `saveRunText(notes, '﻿Invented')` stores `EFBBBF496E…` in the file, but both the layer and the raw sqlite3 package read `Invented`. Dart's UTF-8 decoder drops a leading BOM.
  - The same happens to a text value, the diver's name, a battery name and the keys.
  - `abortRun(reason: '﻿…')` throws `StateError: the database does not hold what was hashed; it stays in progress`. Nothing is written (`everything` is the same before and after), and `abortRun(reason: null)` then works.
  - Behind the triggers, adding `x'efbbbf'` in front of the notes of a closed run is not seen: `verifyRunHash` gives null.
  - A JSON body that starts with U+FEFF is refused by `json_valid`. One that holds it inside, and a 2 MB body, are copied exactly.
  - NUL (leading, trailing or alone), U+FFFE, U+FFFF, U+FFFD, CR LF, an empty text and a 3 MB text are all stored as given and match their hash.
- Correction: `_storable` (drift_local_database.dart:1179) also refuses a text that starts with U+FEFF, with an ArgumentError that holds no text. Add a leading U+FEFF to `halves` in stored_texts_test.dart, and fix the sentence of database.md.

**N2. When a run cannot be decoded, the verification leaves a statement half read, and the layer then fails once another connection writes.** Destination: part b, with hash S3 (the second connection).
- What I saw:
  - Scenario E: `verifyRunHash` on a damaged run gives a mismatch. Then a raw connection writes. Then `saveRunText` and `completeRun` fail with `DatabaseFailureException(SqliteException): database is locked`, and so does a second `verifyClosedRunHashes`.
  - Scenario I: the same when the damaged run is the last one listed by `verifyClosedRunHashes`.
  - Scenario H: the same steps without the other writer are clean.
  - Scenario J: calling `verifyRunHash` on a sound run in between clears it. So the cause is the cached statement left half read.
- It is not new: 5329e32 behaves the same after its throw. But that path is now a normal outcome, and database.md says one damaged run never hides the report on the others.
- The M2 test damages the run with the lower id and then checks the other run, which resets the statement. That hides the defect.
- Correction: read the texts of a run in `_verify`/`_hashedRun` so that a decoding error cannot happen while SQLite is stepping (select the text columns as BLOB and decode them in Dart), or reset the statement after the error. Extend the M2 test: damage the last run, verify, write from a raw connection, then complete the run in progress and verify again.

**N3. The kept file holds the default value in some hashed fields, so a migration that writes defaults passes.** Destination: part b. Version 1 can still be written again.
- Evidence: a rebuild that writes `altered = 0`, `cell_types_json = '[]'`, `definition_origin = 'shipped'` and `origin = 'app'` passes all 8 migration tests.
- The fixture also has only `level` info, `limit_side` low, and `started_at` = `last_changed_at`.
- Correction: give one closed run `altered = 1` and a created definition, origin `typed`, a non-empty invented `cellTypesJson` and a closing instant after its start. Then write the kept file again.

**N4. Nothing tests the SQLite branch of `_verify`.** Destination: part b, or nothing.
- Evidence: with the `rethrow` removed, all 472 tests of test/data pass.
- Probe: `DROP TABLE recorded_warnings` behind the triggers makes both verifications throw `DatabaseFailureException(SqliteException): no such table`. The line the author drew (a file failure is thrown, damaged content is a mismatch) is right.
- Correction: a test with that drop.

**N5. Decision D7: no test keeps the typed text out of the ArgumentError.** Destination: part b.
- Evidence: a fault that adds `$text` to the message passes stored_texts_test, and the error then reads "...cannot store as it is: Secret �".
- Correction: in `_refusedText`, also check that `'$e'` does not contain the text.

**N6. The screen that takes the abort reason must never let a refused reason stop an abort.** Destination: the milestone of the run screen. REQUIREMENTS.md line 173: "The diver can abort at any moment." A reason with half a character gives an ArgumentError, and with N1 a leading U+FEFF gives a StateError. Abort without a reason always worked in my probes. The screen must offer that, and say why.

**N7. database.md line 155:** the sentence "It is the SHA-256 of the canonical form below…" now ends the paragraph "Texts are stored as given". Move it back under "The hash of a closed run". Destination: part b.

**N8. Re-pointing rows.**
- What I saw: with foreign keys off, the run in progress deleted and a run inserted on unit 2 under a new id (60). Then `UPDATE answers`, the battery and text values and the warnings `SET run_id = 60` are all accepted. A cell value is refused ("value of a cell of another unit").
- Similarly, `INSERT OR REPLACE` that conflicts on `runs_one_in_progress` with a new id (foreign keys off) deletes the run in progress behind the triggers and leaves its rows orphaned. No rows are taken over, and with foreign keys on it is refused.
- Destination: nothing. A tool that can write a run in progress can write these rows itself. Optional: a trigger that refuses `UPDATE OF run_id` on the three child tables.

**N9. Cost of 1000 `saveValue` calls, per call, after the first repeat (tmpfs, no fsync).**

| | 5329e32 | b7654cc |
|---|---|---|
| fixture body, insert about a cell | 0.70-0.76 ms | 0.76-0.79 ms |
| fixture body, update about a cell | 0.70-0.72 ms | 0.73-0.78 ms |
| fixture body, update about no cell | 0.56-0.60 ms | 0.60-0.62 ms |
| 200 KB body, insert about a cell | 0.66-0.72 ms | 0.84-0.88 ms |
| 200 KB body, update about a cell | 0.70-0.73 ms | 0.81-0.86 ms |
| 200 KB body, update about no cell | 0.55-0.60 ms | 0.66-0.72 ms |

- With the 200 KB body, the new keep trigger fires on every touch of a run and compares `definition_json`, adding about 0.15 ms per call. Destination: nothing.
- My Python probes ran during the first (fixture body) benches; the 200 KB benches ran alone.

### Other questions of the brief
- **The rest of hash M1.** A non-JSON text that SQLite stores differently and is not a lone surrogate: only the leading U+FEFF of N1. The hash before closing reads every text but the reason from the database, so only the reason can differ at the read-back. When it does, the run stays in progress, nothing is written, and an abort without a reason works. No ArgumentError or StateError holds the text. Every text the layer writes passes through `_storable`; the others (cell dates, run date and time, levels) are formatted values, not typed text.
- **The rest of hash M2.** A damaged run never reaches the SQLite branch inside one verification. It does so only through N2.
- **Copies S1.** `startRun` reads the definition and inserts the run in one transaction, and the BEFORE INSERT trigger compares the copy with `body_json` at the moment of the insert. A body changed in between is refused, never copied stale. P1 and P24 make a scanned or typed sheet a run of a checklist the diver chose, so no path needs another text.
- **The guards "only while the run is in progress".** In the 4 modes, a closed run is refused by the immutability triggers for the same statements:
  - `REPLACE INTO runs` under a closed key (also with recursive triggers off);
  - `UPDATE OR REPLACE runs SET id = <closed>`;
  - a value beyond the number of cells, inserted into a closed run;
  - `cell_position` changed in a closed run.
- **The AFTER INSERT trigger.** Rows left with foreign keys off, then all 4 modes: the insert under the key SQLite picks, under id 3, and inside `BEGIN … COMMIT` is refused and undone. An earlier change in the same transaction is kept, and the transaction stays open.

### Decisions the author took alone
- **Hash M1, hash the caller's reason then read the run back:** sound. It fails closed and makes "a run closed by the layer matches its hash" hold whatever happens, but the guard must also cover N1.
- **The verification rethrows SQLite errors:** the right line, but it needs N4's test and N2's correction.
- **The new triggers apply only to a run in progress:** sound, verified above.
- **Two extra `run_id` indexes:** sound.
- **The options kept as a set:** sound and documented.
- **The kept file, binary, written by a `_test.dart` on request:** sound. It refuses to write over itself. If the schema changes without a new kept file, `validateDatabaseSchema` in the migration test should catch it; I read that and did not run it.

### Requirements without a test, and gaps of the trace
- PLAT-07 and DATA-04 (part b).
- Trace gap G10 is answered by REQUIREMENTS.md line 173.

### Not reviewed
- The generator branch, and FORMAT.md.
- Mutations of the author that I did not run again: the `on FormatException` fault, the guard made a no-op, the open-columns faults beyond S4.
- The device test.
- I read in full neither section 4 of the requirements trace nor the M2 rows of the coverage file; I only searched them for G10, G20, G25 and G36.

### Questions for Arnaud
none
