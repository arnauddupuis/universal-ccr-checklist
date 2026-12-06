## Database, second correction round of M2 wave 1: report

All five points (B1, L6, L1, L2, L5) are done and committed. `tools/check.sh` exits 0 on the last commit, and each new test fails under the mutation it is meant to catch.

**tools/check.sh** (run at 22d05e2, exit 0):
- `No issues found!`
- `00:09 +568 ~1: All tests passed!`
- `test report: 28 suites, 1 skipped test(s), 1 allowed`
- `coverage: 1662 of 1675 lines = 99.22% (minimum 85%), 41 files under lib/, 7 excluded`
- Linux integration: `00:03 +2: All tests passed!`
- Last line: `PASS`
- Log: /tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/63c04285-a8f0-4056-97cf-34125324bddc/scratchpad/check2.log

`python3 -I tools/gate.py M2` still prints `M2: 16 requirements, 9 not proven`. Those nine are the wave-2 requirements the review listed.

**Worktree:**
- Path: /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_99638254-8b2-1
- Branch: worktree-wf_99638254-8b2-1
- Started from f3c5f8d. My first check passed: the branch is not `main`, and the merge-base check exited 0.
- Commits:
  - 35009e9 "M2, first wave, second correction round of the database"
  - 22d05e2 "M2, first wave: the comments on the frozen cell-type levels follow the NOT NULL column"
- `git status --short` is empty.

**Mutations.** I ran them in an rsync copy of the worktree, without `.git`, at /tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/63c04285-a8f0-4056-97cf-34125324bddc/scratchpad/mut/copy. The replacements are the same as in the reviewer's `mutate.py` and `mutl.py`.

### The points

- **B1 (blocker)**, in test/data/migration_test.dart:
  - `snapshot()` now holds every table of `sqlite_master` (names not starting with `sqlite_`), plus the triggers, views and indexes.
  - The test "rolled back" also checks that `PRAGMA foreign_key_check` finds nothing after the failure, and that `units` was not empty before.
  - A new test throws after `rebuildTable(runs)`. It then checks that the view `battery_values` is still there, that the trigger names are unchanged, that no `tmp_for_copy_runs` is left, that the foreign-key check finds nothing, that the snapshot is unchanged, and that `foreign_keys` is 1.
  - Mutation `no_transaction` (`db.transaction(() async {` becomes `(() async {`, then `})();`) gave:
    - rolled back: `Expected: <0> Actual: <5>`
    - middle: `Expected: ['battery_values'] Actual: []`
    - `+9 -2: Some tests failed.`

- **L6:**
  - Schema (still version 1, dumped again into drift_schemas/app_database/drift_schema_v1.json): `cell_types_json TEXT NOT NULL CHECK (json_valid(cell_types_json))`, and the table CHECK that tied the column to the status is gone.
  - Code: `NewRun.cellTypesJson` is required, and `RunRow.cellTypesJson` is now a non-null `String`.
  - The old test "a run is not completed nor aborted without the frozen copy" asserted the dead end. I replaced it with a CHK-33 test that quotes "The diver can abort at any moment." It starts a run, aborts it at once, and checks that a raw `UPDATE runs SET cell_types_json = NULL` on a run in progress is refused with SQLITE_CONSTRAINT_NOTNULL.
  - Three other tests follow the new rule:
    - test/data/immutability_test.dart: the expected refusal code changed from 275 (CHECK) to `SqlExtendedError.SQLITE_CONSTRAINT_NOTNULL`, and the count now covers every run.
    - The raw insert in test/data/db/schema_test.dart gained `cell_types_json '[]'`.
    - Six `NewRun(` calls in local_database_test.dart gained the argument.
  - Mutation (old schema restored, `build_runner` run again): `Expected: throws <Instance of 'SqliteException'> with extendedResultCode: <1299> Actual: ... returned <null>`.
  - The abort-at-once part alone also passes on the old code. The NOT NULL check is what fails without the correction.
  - database.md now says this in decision 7, line 44 and line 88. The review's "decision 4" is decision 7 of database.md. Comments updated in schema.drift and on `completeRun`.

- **L1:**
  - In immutability_test.dart, one resolver, `libraryImports()`, is now used both by `databaseImportsOutside` and by a new `schemaUpgradeImporters()`. The new function scans every file of lib/, inside lib/data/db too, and allows only lib/data/db/app_database.dart.
  - The test also feeds it a package URI, a double-quoted import, `./` and an export.
  - Mutation, both with the package-URI import and with `import "schema_upgrade.dart"` (each adding a call to `upgradeSchema` in drift_local_database.dart), gave: `Expected: empty Actual: ['lib/data/db/drift_local_database.dart: schema_upgrade.dart']`.

- **L2:**
  - New test in local_database_test.dart. An invented trigger (a test fixture, created from a second raw connection) refuses `DELETE` on `runs`, the last delete of a cancel.
  - `cancelRun` then throws `ConstraintViolationException(rule)`. The run, its answers, values and warnings are still equal to what they were before. After the trigger is dropped, the cancel works.
  - Mutation `cancel_no_tx` (`_write` replaced by `guardDatabase`): `Expected: [Instance of 'AnswerRow', Instance of 'AnswerRow'] Actual: []`.

- **L5 (docs only, no test):**
  - database.md, point 4, says what drift 2.35.4 `alterTable` does with views:
    - It sets `pragma legacy_alter_table = 1` around the rename (lines 259-266 and 300).
    - It drops and recreates views only when that pragma cannot be written (lines 267-291).
    - Its step 8 recreates only entries whose `tbl_name` is the rebuilt table (line 184).
    - The M1 error came from a rebuild in raw SQL, not from drift.
  - `rebuildTable` still drops the views first, so the procedure does not rest on that pragma. The same is said in the doc comment of schema_upgrade.dart.
  - Point 5 now says that the migration test of the first real schema change must change the text of a trigger in the version N-1 file before migrating.
  - Probe in the copy (`alterTable(runs)` with no drop and no recreate): `BEFORE` and `AFTER` give the same `name|tbl_name|sql` of `battery_values|battery_values|...`, `SAME: true`, and `legacy_alter_table` afterwards is 0.
  - This partly contradicts the review. It said that `alterTable` "already drops and recreates the views". On the normal path it keeps them, and drops them only in the fallback.

### Not done

- L3, L4 and L7, as the brief says.
- The "README line 30" that the review names is not in the worktree (grep for "Kept for the second wave" finds nothing). The main session must update it to say that the moment of the frozen copy is settled at start.
- CHK-33 belongs to M7 in requirements-coverage.md. This test proves only the storage side: a run can always be aborted.

### Decisions taken

1. "Decision 4" of the brief is decision 7 of database.md; database.md's own decision 4 is unchanged. Decision 7 cites P26 by analogy, as the main session's decision: P26's own text speaks of the definition.
2. `rebuildTable` keeps its view drop, and the doc says why. Removing it would change code under a tests-only blocker, and would leave the "middle" test unable to catch `no_transaction`.
3. In the L2 test, the refusal comes from a persistent trigger created on a second raw connection. It is a test fixture and is dropped in the test.
4. Expected error codes come from the `package:sqlite3` constants, not from literal numbers.
5. Tests changed beyond the list, because the schema change of L6 requires it: the expected code in immutability_test.dart, the replaced dead-end test, and the raw insert in schema_test.dart.

### Questions for Arnaud

None.
