## Review of the M4 task A correction round: data layer, schema version 2, migration (corrections 1, 2, 6, 7, 8, 10)

**Verdict: merge.** None of the corrections in my lens is broken. Three test gaps and two stale texts remain, and all can wait until wave 2.

### 1. What I reviewed
- **Commit:** 5bed87e, branch worktree-wf_e397a7dc-305-1.
- **Corrections:** ae4e118..5bed87e. The whole task is 3926c7d..5bed87e.
- **Checkout:** /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m4w1c-a-layer, detached, HEAD 5bed87e.
- **Scratch folder:** /tmp/claude-1000/s/255942815893/scratchpad/rc-m4w1-a-layer. It holds the copy of the project (`proj/`), the probes (`proj/test/probe/`), the logs (`fault-*.log`, `probe*.log`), the attack outputs (`*.txt`) and the scripts (`py/`).
- I deleted the `build` and `.dart_tool` folders of the copy at the end; 100M is left.

### 2. Checks
- **`tools/check.sh` in the checkout:** exit 0.
  - Last lines: `01:24 +2376 ~1: All tests passed!`, `test report: 84 suites, 1 skipped test(s), 1 allowed`, `coverage: 7211 of 7386 lines = 97.63%`, integration `00:36 +3: All tests passed!`, `PASS`.
  - `git status --short` was empty before and empty after.
- **`python3 -I tools/gate.py M4`:** `M4: 32 requirements, 20 not proven`. The 20 belong to later waves.
- **Kept file of version 1:** sha256 881537e3… in main and in the checkout. No diff 3926c7d..5bed87e under `test/data/db/kept/closed_runs_v1.sqlite`, `run_hash.dart` or its test.
- **Kept file of version 2, written again in the copy:** I moved it aside and ran `WRITE_KEPT_FILE=true`. The new file has the same bytes (sha256 1b2b41c6…, `cmp` SAME).
  - Its new tables hold values that are not defaults: diver_settings (1, 'Invented diver', 1, 'imperial'), unit_archives (2, '2026-01-01'), cell_notifications (one scheduled, one shown), and a sqlite_sequence row.
  - This round added no column. Its only schema line is the CHECK of `cell_notifications.id`, and the JSON diff confirms it.
- **Schema of a migrated file against a created one:** the sorted sqlite_master rows, internal autoindexes included, are identical (89 = 89) for the migrated kept, empty, two and wal_committed files. The kept v2 file is identical to a created one.
- **The fingerprint refuses a changed schema (P3):** a dropped trigger, a dropped index and an added trigger each give `DatabaseFileRefusedException(schemaNotKept)`.
- **A schema change without a version 3:** I changed the CHECK to `1999999998` in the copy and ran build_runner and the dump. `cmp` failed with "the schema changed: add a version". The migration, version 2 and open-file tests then failed: 18 or more, and the runner cut the list. I restored the copy.
- **The eight version-1 files of the first review, migrated again:**
  - The files: kept, two, removed_above, edited_level, in_progress, empty, hot_journal, wal_committed.
  - Every v1 table is unchanged and the new tables are empty. user_version goes 1→2, the application id is kept, `foreign_key_check` is empty and `integrity_check` is ok.
  - Hashes: 4 of 4, no mismatch, in every file that has runs. Every file reopens.
- **Raw attacks, four modes, on the kept v2 file and on the migrated kept v1:**
  - The old sets (closed, closed2, drops, a1 to a3, 289 attacks) and `new_rules.sql` give output byte-identical to the first review. The only difference between the two files is still `UPDATE OR REPLACE units SET id=1 WHERE id=2`, as before.
  - The new CHECK, attacked in all four modes: 0, -1, 2000000000, UPDATE and UPDATE OR REPLACE to 2147483647, INSERT OR REPLACE at 2000000001, and AUTOINCREMENT after `seq` set to 1999999999 or 2147483647 are all refused. 1999999999 and '5' are accepted, and 1999999999.5 is refused as a datatype mismatch.
- **Not run:** nothing in this lens needs a device.

### 3. The corrections
1. **Closed.**
   - Probe `orphan_probe_test` now prints `OR opened, units 1` twice, then `OR user_version 2`.
   - My probe `mig_probe_test`: a v1 file with an orphan cell 3, and a step changed in the copy that deletes unit 50 and so orphans cell 4. Opening is refused twice with `the migration leaves 1 rows that point to nothing: [cells 4 units]`, and user_version stays 1. With the real code the same file opens twice.
   - Fault F2 (the old check put back) fails 2 tests. F3 (the check disabled) fails 2 tests.
   - database.md point 4 says it.
2. **Closed.**
   - Probe P1: `setCellRemovalDate … runInProgress` and `addCell … runInProgress`.
   - My probe, each call alone: `setCellRemovalDate` is refused; `addCell` at an empty position, with or without a date, is refused. Another unit is not concerned, and after a cancel both calls pass.
   - F4 (no check in `addCell`) and F5 (none in `setCellRemovalDate`) each fail the D41 (a) test.
   - database.md:112 and decision 58 say what the code does, and what M5 must open.
6. **Closed.**
   - The CHECK is narrowed. `schema_version_2_test` tests 0, 2000000000, 2147483647 and 2147483648, the value 1999999999, and the next AUTOINCREMENT number.
   - The docs at lines 54, 339, 353 and 424 give the range.
7. **Closed.**
   - My probe: `deleteUnit` with its only run in progress gives `runInProgress`.
   - `setCellRemovalDate` before the installation, `correctCell` with an installation after the removal, and `changeCell` before the cell in place all give `removalBeforeInstallation`. A removal on the installation day is accepted.
   - F9, F10 and F11 (the check removed in each method) each fail 1 test. F8 (the same day refused) fails 1 test.
8. **Closed in substance; the letter of the brief is not met.**
   - Fault C7 (our own version write removed) still passes all 677 tests of `test/data`.
   - I checked why in drift 2.35.4. `lib/internal/versioned_schema.dart` lines 110–118 make `runMigrationSteps` write `pragma user_version = $newVersion` on the connection of the migration, so inside the transaction. With C7 the rule still holds.
   - Faults that do break the rule are caught. C7b (our write gives version 1) fails the new test, and the author's C8b (the steps outside the transaction) fails it too.
10. **Closed.**
    - Line 15, point 3 with its code sample, point 4, the range of the notification numbers, the 4→3 cells question for M5, what an import carries and what the scheduler must do (lines 355–359) are all present.
    - Two stale details remain (remark 1).

### 4. Findings

**Must be corrected before the merge:** none.

**Should be corrected, can come later (wave 2, with the repository of units and cells):**
- **S1. The orphan test does not pin the row identifier.**
  - Fault F6 keys the "already broken" set by table only, in `lib/data/db/schema_upgrade.dart:71`. All tests pass.
  - The repository tests put the old orphan in `cells` and the new break in `units`. A migration that breaks a row of a table that already held an orphan would then go through unseen.
  - Recommended: add the case of my probe to `migration_test.dart`, a new orphan in the same table as the old one.
- **S2. No test pins `deleteUnit` on a unit with a closed run and a run in progress.**
  - Fault F7 (`runs.every` → `runs.any`, `drift_local_database.dart:2126`) passes all tests.
  - Today the code gives `recordedRuns`, whose message says to archive. But `archiveUnit` is refused while the run is in progress, so the advice cannot be followed: the problem of S3 of the first review comes back in this mixed case.
  - Recommended: decide which refusal applies and pin it with a test.

**Remarks:**
1. **Stale or wrong text about the version write.**
   - database.md, point 3, cites drift as `lib/src/runtime/query_builder/schema/versioned_schema.dart … persistentSchemaVersion`. The real code is `lib/internal/versioned_schema.dart` lines 110–118, and `persistentSchemaVersion` is not there.
   - The doc comment of `migration` in `lib/data/db/app_database.dart` (about lines 72–78) still says drift writes the version "only after the migration, outside it", which is not true of `runMigrationSteps`.
2. **Remarks of the first review still open:** the kept v2 file still holds only `imperial`, never `metric`. `changeCell` on an archived unit is still accepted (probe: `OK 5`); neither D40 nor D41 decides it.
3. **The author wrote the kept v2 file twice in the worktree; only the second was committed.** The second write changed `makeFixture` so the fixture edit changes the number only. The committed file is reproducible (same bytes) and the v1 kept file did not move.
4. **Nothing else broke:**
   - The pinned list of interface methods only gains entries; this round did not touch it.
   - The import rule passes in `schema_test`. Outside `test/`, only `integration_test/durable_saving_test.dart` imports drift, and that file is unchanged from main.
   - The hash form, its pinned bytes and the run-table discovery test are unchanged.
   - No file of `lib/rules`, `lib/platform`, `lib/ui`, `lib/l10n`, `android` or `pubspec` changed.
5. **Faults made in the copy, and which test failed:**

   | Fault | What fails |
   |---|---|
   | C7 | none (drift writes the version itself) |
   | C7b | the version test, and the immutability source check |
   | F2 | 2 tests |
   | F3 | 2 tests |
   | F4 | 1 test |
   | F5 | 1 test |
   | F6 | **none** (S1) |
   | F7 | **none** (S2) |
   | F8 | 1 test |
   | F9 | 1 test |
   | F10 | 1 test |
   | F11 | 1 test |

   Every fault was restored; the `lib` of my copy is identical to the checkout.
6. **Leftover folders:** three `/tmp/ccr_db_test_*` folders exist, left by test runs of the repository. I did not delete them.

### 5. Requirements and trace
- This round names no new requirement in my lens. The 20 not proven requirements of M4 belong to later waves.
- I did not re-read section 4 of the requirements trace.

### 6. What I did not review
- Corrections 3, 4, 5 and 9, which are the other reviewer's lens.
- seeding.md beyond its links to database.md.
- The domain values: every fixture is invented.

### Questions for Arnaud
None.

**Verdict: merge.**
