# Milestone M2, first wave: reports, reviews and what was done with each finding

Kept by the main session on 2026-12-05. The two implementers' reports and the four reviews are here as they were returned (the reviewers read commits `4f60c44`, the database, and `06729ca`, the checklist file format).

| File | What it is |
|---|---|
| [report-database.md](report-database.md) | The implementer's report of the database task |
| [report-format.md](report-format.md) | The implementer's report of the checklist file format task |
| [review-database-schema.md](review-database-schema.md) | Reviewer: the schema and the immutability, attacked with SQL |
| [review-database-layer.md](review-database-layer.md) | Reviewer: the Dart layer, its tests and the shared files |
| [review-format-says.md](review-format-says.md) | Reviewer: what the format can say, against FORMAT.md and the two draft sheets |
| [review-format-decoder.md](review-format-decoder.md) | Reviewer: the decoder, the encoder and the JSON Schema under attack |

The labels below are those of each review (M: must, S: should, R: remark).

The correction round and its review:

| File | What it is |
|---|---|
| [correction-report-database.md](correction-report-database.md) | The implementer's report of the corrections of the database (commit `f3c5f8d`) |
| [correction-report-format.md](correction-report-format.md) | The implementer's report of the corrections of the format (commit `12942cc`) |
| [correction-review-database.md](correction-review-database.md) | Reviewer: every finding closed (the first probes run again); one blocker, B1; L1 to L7 |
| [correction-review-format.md](correction-review-format.md) | Reviewer: every finding closed; one blocker, B1; eight points that do not block |

The second correction round and its review:

| File | What it is |
|---|---|
| [correction-2-report-database.md](correction-2-report-database.md) | The implementer's report (commit `22d05e2`) |
| [correction-2-report-format.md](correction-2-report-format.md) | The implementer's report (commit `16739cf`) |
| [correction-2-review-database.md](correction-2-review-database.md) | Reviewer: the five points closed; verdict "merge"; N1 and N2 |
| [correction-2-review-format.md](correction-2-review-format.md) | Reviewer: the five points closed; verdict "merge"; three points that do not block |

Both branches were merged into `main` on 2026-12-05 (`c808078`, `c993633`), with `tools/check.sh` at exit 0 after each merge. After the merge the main session took the number CHK-33 out of the title of a storage test (N1 of the last database review: the requirement belongs to M7), and wrote `test/data/vocabulary_test.dart`.

## Sent to the correction round of the first wave

- **Database, schema review:** M1 (a rebuild of `runs` must not wipe the closed runs: the procedure, proven by a test), M2 (the two false sentences of `database.md` are corrected; no new trigger), M3, S2, S3, S4, S5, S6, R1, R2, R3, R5 (the view of battery values reads closed runs only), R6.
- **Database, layer review:** M1 to M6, S1 to S7, R2, R4 (the reason of the decision on `drift_flutter`).
- **Format, "what it can say":** M1 (three states of a sheet: sealed, draft, none), M2 (a source kind `user`), M3 to M7, S1 (the `questions` marker), S3, and the lists of the specification asked by S2, S4, S5, S6, S7.
- **Format, decoder review:** M1 to M7, S1, S2, S8, S10, R1, R4, R6, R9; and S3, S4, S5, S6, S7, S9, S13, R3 each ONLY where a check of FORMAT.md already refuses the same thing on a sheet (otherwise the case stays accepted and is listed as open in the specification); S11 and S12 as sentences of the specification.
- **Both:** one vocabulary. The database stores the words of the file format for what comes from a file (level, side, kind of list, kind of cell, kind of source, unit).

## Sent to the second, small correction round

- **Database:** B1 (the rollback of a failed migration is proven by a test that sees every table), L6 (the frozen copy of the cell-type levels is taken when a run starts, so it is required at the start and a run can always be closed: a decision of the main session, as default P26 does for the definition), L1, L2, and the sentence of L5.
- **Format:** B1 (a rule between two answers is refused only where check 30 of FORMAT.md refuses it: the unit refusals of rules, of a row and of a worksheet, become "accepted today, to decide"; a LIMIT in another unit than its value stays refused), and the points 1, 4, 5 and 6 that do not block.

## Kept for the second wave of M2

One item, "what a closed run freezes", for the task of the hash and of the frozen copy:

- The unit's number of cells and its hardware options, the position and the type of each cell a value points to, the origin of the definition and its altered mark are frozen in the run and covered by its hash (schema review S1; format review S6: a recorded warning must be able to say that its limit came from an imported or a created checklist).
- What a closed run points to (its unit, its definition, the cell of a value) can be deleted or given another key by a connection that has not set `foreign_keys` (schema review M2). Decide there whether triggers refuse it on any connection. No trigger may freeze an attribute of a cell or of a unit that a diver must be able to correct in M4 (a date typed wrong).
- The frozen copy of the cell-type levels is taken when a run starts (decided since: decision D23). What an edit of a level does to a run in progress is decided with the screens (M4, M5).

- From the review of the corrections of the database: the new rules of the schema can be undone from the other side (L3: a cell moved to another unit, a definition turned into a reminder or given to another model, once a run points to them); `REPLACE INTO units` gets past the trigger on the number of cells (L4).
- From the review of the corrections of the format: a `user` source in a sealed shipped file is never "validated by Arnaud": the altered mark of the database decides (point 2).

- From the last review of the database: a file of `lib/data/db` may still `export` `schema_upgrade.dart` through `app_database.dart`; the test should refuse every export and allow only the import (N2).
- From the last review of the format: the comment of `sampleUnitRulesJson` in `test/data/format/real_cases_test.dart` gives a wrong reason for leaving out `Limit V3: none` (the specification maps it to "no entry").

Others:

- **The sheets and the format must agree before the generator exists (main session, FORMAT.md and `tools/content/sheet.py`; the two lists of the specification, "Refused by the decoder and by no check of the sheets" and "Accepted today, to decide", are its agenda; decision D25):** whether `Shown` is allowed on a part filled by the diver (the decoder refuses it, check 33 of FORMAT.md does not, and only the invented fixture `sample-unit.md`, line 98, has it); a check that a limit is in the unit of its value (the decoder refuses it, the sheets do not check it); whether a rule may compare two values of different units, and how a table of columns with no unit writes a tolerance (the FX CCR "PO2" table); the fixture `tools/content/tests/fixtures/sample-unit.md` has such rules at lines 88 and 227 to 233.
- The test that no number of a sheet is in `lib/data/format` does not read the numbers of REQUIREMENTS.md.

- The generator of the checklist files: it fills `questions` from the `Questions` line and from the `? (Qn)` of `Source` and `Place`; `tools/check.sh` regenerates each file and compares, checks the fingerprint against `docs/content/VALIDATIONS.md`, and the versions of the lists against its `L<n>=` (format review S4).
- A test that pins the vocabulary shared by the schema and the format, after both are merged.
- PLAT-07 and DATA-04 of M2 have no test and no owner yet.
- One debug Android build proves that `package:sqlite3` ships its SQLite library: the four points of the layer review, R3.

## Kept for later milestones

- **M4:** whether a cell's type, position or dates may be corrected once a closed run points to it (schema review S1).
- **M5:** where the default of decision D21 (two decimals) lives; what the screen keeps while a number is half typed.
- **M8:** a file read as created keeps sources that name Arnaud or a manufacturer's document, so a crafted backup could make a limit of a user's checklist name them (review of the corrections of the format, point 3); a definition is never updated in place, an edit creates a new version (schema review R4, storage.md section 3); an import that drops a `draft` sheet keeps a notice (format review S3); the largest length of an imported file and of its texts; what an imported file may say about a manufacturer's document (format review S6).
- **FORMAT.md, before the next unit sheet (main session):** `Holds` allows `choice` and a battery, which the file format does not carry (format review M5); no unit of depth that follows the Metric or Imperial setting (S2); no key feeds `maxDecimals` (S5); a number of cells that depends on an option, and a hardware condition on two options (S7).

## Dropped

- Schema review R7 (the migration test builds its file with the current code): right for one version; the test fails by itself when version 2 arrives.
