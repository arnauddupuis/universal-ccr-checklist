**The gate of M2 is not met.** The `tools/check.sh` line that proves PLAT-07 can never fail, and the device report's permission dump, the only other proof, is in none of the result files.

## What I reviewed
- Detached checkout of `main` at a36411145770f81a84893b147528162f7b814d0d, in `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m2-gate`.
- All probes ran in a copy of that checkout, `/tmp/claude-1000/gate-m2-lines/copy`.

## Checks
- **Command 1, `tools/check.sh`:** exit 0.
  - Last lines: `durable saving: 52 saves ... median 7.73 ms, slowest 11.42 ms, fastest 7.51 ms; closing the run with its hash 23.52 ms`, then `All tests passed!` and `PASS`.
  - `test report: 58 suites, 1 skipped test(s), 1 allowed`. The skipped test is the light-theme 7:1 contrast test, waiting for questions U5 and U6. It is not an M2 test.
  - Coverage is 99.02%.
  - `git status --short` was empty before and empty after.
- **Command 2, `python3 -I tools/gate.py M2`:** exit 0.
  - Output, whole: PLAT-07: tools/check.sh; DATA-04: draft_sheets_test; DATA-05: local_database_test, application_data_test; MOD-01a: local_database_test, seeding_test; MOD-01b: local_database_test, catalogue_repository_test, seeding_test; MOD-02a: local_database_test; MOD-02b: local_database_test, schema_test, what_a_run_points_to_test; MOD-03: format_decoder_test, seeding_test; MOD-04, MOD-05, FIELD-01, FIELD-03: format_decoder_test; FIELD-02, FIELD-08: frozen_copies_test, format_decoder_test; CELL-21: local_database_test; CHK-37: 8 files.
  - Last line: `M2: 16 requirements, 0 not proven`.

## Requirements of M2

| Req | Sentence of REQUIREMENTS.md | Verdict |
|---|---|---|
| PLAT-07 | L35 "Offline first: offline is the main target. Only the Google Drive backup needs a network." | **Named only.** `tools/check.sh:54` is `! grep -q 'android.permission.INTERNET' "$MANIFEST"   # PLAT-07`. Under `set -e`, bash ignores a command negated with `!`, and the ERR trap does not fire. With INTERNET added to the manifest of my copy, check.sh went straight past the "facts" step. The second proof of D33 (the merged manifest read on the device run) is the `aapt2` output in m2-device-run.md, which no result file holds; the APK and the `device-m2` worktree are deleted. What does hold today: the real manifest has no INTERNET (`grep -c` = 0), the library manifests of the 5 Android plugins declare no permission, and `lib/` has no network code. |
| DATA-04 | L56 types of each field (PO2 in bar is a float, mV and V are floats) | Proven. `draft_sheets_test` "DATA-04" checks that the type and unit of every value of the Sidewinder file, and of every part its worksheet cites, are those of the sheets, with bar → number and battery → volts. It requires `decidedValues`, `decidedParts` and `exact` > 0. That the sheets match `input_data` is gate MC (domain-checker). |
| DATA-05 | L58 "saved locally on the device as a sqlite or json database" | Proven: SQLite header, WAL with synchronous FULL, opened in the given folder at start. |
| MOD-01a | L66 model is a type of rebreather | Proven: model rows from seeding and the layer. |
| MOD-01b | L66 "Checklists are attached to a model." | Proven: a model's definitions are not another's; a definition cannot exist without its model; the catalogue lists by model. |
| MOD-02a | L67 unit owned by the user | Proven. |
| MOD-02b | L67 its cells and checklist history belong to it | Proven: cells and runs per unit; a trigger refuses a value about another unit's cell; a run cannot move to another unit. |
| MOD-03 | L68 several checklists per model | Proven: two checklist lists in one file, one definition per list. |
| MOD-04 | L69 sections representable | Proven, by the format. |
| MOD-05 | L70 several configurations, rEvo variations | Proven as far as the format can: cell counts and hardware options. What a variation is stays open (trace gap G18, Q12) and the test says so. |
| FIELD-01 | L74-78 label, question, typed answer | Proven, by the format. |
| FIELD-02 | L80 `O2Cell` type needs a cell ID | Proven: per-cell values, battery reference, and a value keeps its cell's position and type. |
| FIELD-03 | L84 `mandatory` boolean | Proven for what a data layer can hold: `required`, tick mandatory or optional. The clause "cannot be completed while a mandatory value is missing" is FIELD-30 of M7. |
| FIELD-08 | L90 hardware-dependent items representable | Proven: hardware on rows, values and limits; a run keeps its unit's options. |
| CELL-21 | L134 battery has no identity, series per battery | Proven: series per unit and battery name, oldest first, closed runs only, another unit kept apart. |
| CHK-37 | L173 "immutable like a completed one" | Proven for M2 (the database refuses), by the trigger tests and probes (a) below. M7 owes the second proof (gates.md). |

## Lines of the gate (gates.md, row M2)

| Line | Done? | Evidence |
|---|---|---|
| Check (commands 1 and 2) | **Exits 0, but PLAT-07 is not really checked** | See PLAT-07 above. |
| (a) `test/data/immutability_test.dart` | Done | In my copy of `schema.drift`, with the code regenerated: (1) I added `invented_photos(run_id REFERENCES runs)` without triggers. The test "CHK-14 CHK-37 every run table has a trigger…" failed with `['invented_photos BEFORE INSERT', '… UPDATE', '… DELETE']`, and 7 other tests failed. (2) I dropped `recorded_warnings_closed_no_delete`. It failed with `['recorded_warnings BEFORE DELETE']`. The test requires the WHEN condition to be exactly `IN ('completed', 'aborted')`, so a trigger that covers only completed runs fails it too. |
| (b) `test/data/migration_test.dart` | Done for what version 1 allows | It copies `test/data/db/kept/closed_runs_v1.sqlite`, last written in 0af4a45 and unchanged since. That file holds 4 closed runs with their stored `content_hash`. The hash is written only at close (`drift_local_database.dart:890`); `verifyClosedRunHashes` recomputes it and compares, and never rewrites it. **Today** the kept-file test only proves that the current code agrees with the hashes stored by version 1 and that every hashed field holds a value: version 1 → 1 runs no migration. My fault (the rebuild of `runs` writes NULL into `location`, in `schema_upgrade.dart`) failed only "a migration that rebuilds the table runs" (4 × RunHashMismatch). That test starts from `makeFixture`, whose hashes come from today's code. The kept-file test stayed green. It will only show a lost field once a version 2 migrates the kept file. |
| (c) `test/data/format/draft_sheets_test.dart` | Done | The three sheets of docs/content (app-texts, cell-types, sidewinder) are decoded as shipped and encoded back to the same bytes. With `assets/checklists/sidewinder.json` removed in the copy, 3 tests failed (`Expected [... 'sidewinder.json'] Actual ['app-texts.json','cell-types.json']`, then PathNotFound). No sheet exists outside docs/content except the invented fixtures, which the test also covers. |
| (d) Device: `integration_test/durable_saving_test.dart` | Timing done. Report partly unsupported. | `.exit` files: `RUN1 EXIT 0`, `RUN2 EXIT 0`. The JSON files say `success: True`. The log lines match the report's table number for number (3.75/8.39/3.10/18.44 and 4.57/11.38/3.61/21.96), and SQLite 3.54.1 is built with clang-21. The recipe `dba512d7…` with arm64, 8 CPU and 8 GB matches REQUIREMENTS.md L48 and `start.out`. The instance was stopped (`devices-started.txt`). The code is the same between e143367 and a364111 (docs only). |

## Findings, most serious first
1. **Blocks the gate.** `tools/check.sh:54`: the PLAT-07 check can never fail (shown above). It was added in 11d27fd by the main session and not reviewed.
   - Correction: `if grep -q 'android.permission.INTERNET' "$MANIFEST"; then false; fi   # PLAT-07`. gate.py reads the tag after `#` on a line that is not a comment, so the tag still counts.
   - Then run the INTERNET probe again, and keep a file with the output of `aapt2 dump permissions` of the release build for D33.
2. **m2-device-run.md claims things no result file supports:**
   - the `aapt2 dump permissions` output;
   - `/dev/block/vda5 on /data type ext4`;
   - `libsqlite3.so` for the three ABIs and the three assets inside the APK;
   - the commit e143367, which only HANDOFF gives.
   
   `release-build.log` shows only the build (55.5 MB). "Linux median 7.6 ms" is 7.67 in `check-prepare.log` (7.73 in my run). "In memory" is supported: `/tmp` is tmpfs.
   - Correction: save these outputs as files in the next device run, or mark these lines as not kept.
3. **D34 mixes runs.** "4 ms at the median" fits neither run (3.75 and 4.57). "11 ms" and "22 ms" are run 2's values (11.38 and 21.96, rounded).
   - Otherwise the decision follows from what was measured: well under its own 50 ms. It says that 50 ms has no source, that a cloud device is not a phone, and that a power cut was not tested. It closes no open point of the plan.
   - Correction: give both runs' figures.
4. **Commit e143367: the refused branch deletes files under a live connection (low).** In the refused branch, `checkTheFileReadOnly` deletes a `-shm`, and a `-wal` that is empty, when neither existed before the check. Nothing tests this with another connection open. My probe opened a second WAL connection during the check of a refused file and wrote after the deletion. A third connection opened then got `SqliteException(522) disk I/O error`. The second connection's row survived only because it closed cleanly.
   - In `lib/` the only caller is `openLocalDatabase` at start, before any connection exists, and Android runs one process. So I see no case today where it deletes a file that holds data: a deleted `-wal` is always empty, and a `-shm` holds only an index.
   - The change leaves a refused file changed in one case: a hot journal, which SQLite rolls back before the check refuses. It is documented, tested and deliberate (decision 46).
   - The injected `SQLITE_READONLY_RECOVERY` path leaves the file and its `-wal` unchanged but leaves a new `-shm` beside them. The test asserts this, so the docs' "nothing beside" is true only for refused files.
   - Correction: also keep files that appeared during the check if they were not created by this connection, or say in database.md that only one connection may exist when the check runs.

## Requirements without a test, and gaps of the trace
- Without a real proof: PLAT-07 (finding 1).
- Open gaps that touch M2: G18 (what a rEvo variation is, Q12) and G19 (what decides that a hardware item applies). Neither is presented as decided.

## What I did not review
- REQUIREMENTS.md, plan.md and the reviews were read only in the parts named above.
- I read the full bodies of `checkTheFile` and `configureConnection` only through the diff.
- I did not read `run_starter_test.dart` or `tools/workflows/m2-gate-leftovers.js` from e143367.
- I did not read every CHK-37 test file in full.
- I did not build a release APK, and I did not run the device suite.

## Questions for Arnaud
None.

**The gate of M2 is not met:** PLAT-07 is only named. Its line in `tools/check.sh` cannot fail, and the device report's permission dump, D33's second proof, is in no result file. Fix line 54, check that the probe now fails, and keep the `aapt2` output as a file.
