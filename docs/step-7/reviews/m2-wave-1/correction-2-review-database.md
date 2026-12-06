## Review of the second correction round of M2 wave 1 (database): commit 22d05e2

**Verdict: merge.** All five points of the brief are closed, and nothing in the diff blocks the merge. One small new finding (N1) goes to the main session.

**What I reviewed**
- The commit is 22d05e2 on branch worktree-wf_99638254-8b2-1. I read it in the detached checkout /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m2w1d-db.
- I read the whole diff `GIT_OPTIONAL_LOCKS=0 git diff f3c5f8d 22d05e2`: 10 files, commits 35009e9 and 22d05e2.
- My probes, copy and outputs are in /tmp/claude-1000/rv-m2w1d-db/. I wrote nothing in the old reviewer's folder, in the checkout or in the main checkout.

### Checks
- **`git status --short` in the checkout:** empty before check.sh and empty after everything I ran.
- **`bash tools/check.sh`:** exit 0.
  - `No issues found!`
  - `00:10 +568 ~1: All tests passed!`
  - `test report: 28 suites, 1 skipped test(s), 1 allowed`
  - `coverage: 1662 of 1675 lines = 99.22% (minimum 85%)`
  - Linux integration: `00:03 +2: All tests passed!`
  - Last line: `PASS`. Log: /tmp/claude-1000/rv-m2w1d-db/check.log
- **`python3 -I tools/gate.py M2`:** exit 1, `M2: 16 requirements, 9 not proven`. Same as the last review; these are wave 2.
- **Kept schema file:** `cmp build/schema-dump/drift_schema_v1.json drift_schemas/app_database/drift_schema_v1.json` exits 0. check.sh's own compare passed too, so drift_schemas/app_database/drift_schema_v1.json is the schema of schema.drift.
- **drift version:** pubspec.lock pins drift 2.35.4.
- **Not run:** the device timing (`integration_test/durable_saving_test.dart`, wave 2, for the device-tester) and any Android build.

### The points of the brief

| Point | Status | Evidence on 22d05e2 |
|---|---|---|
| **B1: the transaction** | closed | Mutation `no_transaction` (the transaction of schema_upgrade.dart replaced by a plain call): `+23 -2: Some tests failed.` The "rolled back" test fails with `Expected: <0> Actual: <5>` from foreign_key_check. The new "middle" test fails with `Expected: ['battery_values'] Actual: []`. |
| **B1: the foreign key check** | closed | Mutation `no_fk_check` fails "rolled back": `Actual: <Instance of 'Future<void>'>`. |
| **B1: foreign keys on again after an error** | closed | Mutation `no_finally` fails both tests (`Expected: <1> Actual: <0>`). `no_view` and `fk_left_on` still fail. |
| **B1: what the snapshot covers** | closed | It now holds every table of `sqlite_master` (names not starting with `sqlite_`) plus the text of every trigger, view and index. After an error in the middle, the test also checks: the view name, every trigger name, no `tmp_for_copy_runs`, nothing points to nothing, and foreign keys back to 1. |
| **L6: cell_types_json NOT NULL from the start** | closed | See the attacks and the mutation below. |
| **L1: who imports schema_upgrade.dart** | closed | I added an import plus a call to `upgradeSchema` in drift_local_database.dart, written three ways: a package URI, `"schema_upgrade.dart"` in double quotes, and `'schema_upgrade.dart'`. Each gives `+17 -1: Some tests failed`, with `Actual: ['lib/data/db/drift_local_database.dart: schema_upgrade.dart']`. `dart analyze` finds no issue, so only the test catches it. |
| **L2: cancelRun is one transaction** | closed | Mutation `cancel_no_tx` fails the new test with `Expected: [Instance of 'AnswerRow', Instance of 'AnswerRow'] Actual: []`. `cancel_runs_first` fails 2 tests. |
| **L5: the sentences of database.md** | closed (text only, as the brief says) | `no_readback` and `no_triggers` still give `+25: All tests passed!`. The brief settled L5 as a sentence, so this is not a finding. database.md point 5 now says that the first real schema change must change the text of a trigger before migrating. |

**L6 in detail**
- I built a file from the new schema.drift with build.py, with the open run given `cell_types_json '[]'`. I gave the run-4 inserts of a4 and a4b the column as well (a4n.sql, a4bn.sql), so that they still reach their triggers.
- I ran a1, a2, a3, a4n, a4bn and a5, plus a new a6 of L6 attacks, in the 4 modes, on Python's SQLite 3.50.2. `CLOSED ROWS CHANGED` appears 0 times in all seven outputs.
- **a6:** every way of setting `cell_types_json` on closed runs 1 and 2 is refused with `closed run is immutable: runs`. That covers setting it to NULL, setting it to `'[]'`, `UPDATE OR REPLACE`, `UPDATE OR IGNORE`, `INSERT OR REPLACE`, an upsert with `DO UPDATE SET cell_types_json=NULL`, and `REPLACE`.
  - Setting it to NULL on the open run, closing it with NULL, and inserting a run without it each give `NOT NULL constraint failed`.
  - `'not json'` gives `CHECK … json_valid`.
- **Compared with the old outputs:** the results are the same line for line, except for one expected change: closing run 3 is now `OK`, because it holds its copy from the start.
  - The lines that are `OK` with "WHAT THE RECORD POINTS TO CHANGED" are L4, schema S1 and L3. The README keeps them for the second wave.
  - a4 ends with the same Python traceback as on the old commit.
- **Mutation:** I put back the schema.drift of f3c5f8d, adapted the two Dart lines to the nullable column, and ran build_runner again. The immutability test and the CHK-33 test then fail, both with `Expected: throws … extendedResultCode: <1299> Actual: <Closure: () => void>`.

**The drift question: the author is right.** I read drift 2.35.4 `lib/src/runtime/query_builder/migration.dart` in the pub cache:
- On the normal path, `alterTable` sets `pragma legacy_alter_table = 1` (line 266) and sets it back to 0 after the rename (line 300).
- It drops views (`DROP VIEW`, line 288) only in the `on Object` fallback, when that pragma cannot be written.
- Its step 8 recreates only the entries found by `WHERE tbl_name = ?` (line 184).

The last review's claim that alterTable "already drops and recreates the views" was wrong. database.md point 4 now says what the code does, with the right lines, and so does the doc comment of `rebuildTable`.

### Findings not closed, or new

**N1. The CHK-33 test now counts as M7's proof (does not block the merge).**
- **Where:** test/data/db/local_database_test.dart:660.
- **Sound part:** the quote "The diver can abort at any moment." is exact (REQUIREMENTS.md line 173, under "### Checklists"), and what the title says after the colon is all that the test proves.
- **The problem:** the test names CHK-33, and `tools/gate.py M7` now reports `M7 CHK-33: 1 test file(s): test/data/db/local_database_test.dart`.
  - CHK-33 belongs to M7 in requirements-coverage.md.
  - It is not in the table "Requirements that two milestones must prove" of docs/step-7/gates.md, so no M7 reviewer will be told that the screens still need their own proof.
  - The abort-at-once half of the test also passes on the old schema; only the NOT NULL half fails without the correction.
- **Fix (main session, or the second wave):** the simplest is to remove the ID from the title and keep the quote, as the cancel tests beside it do. Otherwise add a row to that table: CHK-33, first proof M2 (a run can always be closed), second proof M7 (abort from every screen).

**N2. An export of schema_upgrade.dart is allowed from app_database.dart (does not block the merge).**
- **Where:** immutability_test.dart, new L1 test.
- **The problem:** the test asserts that `export 'schema_upgrade.dart'` in app_database.dart is allowed. Such an export would hand `upgradeSchema` to every file that imports app_database.dart.
- **Fix:** refuse an export everywhere and allow only an import from app_database.dart. This goes to the second wave.

**Diff scope:** no domain value in the code, no change under `input_data/`, and no test weakened or removed without a reason. The test that asserted the old dead end was replaced as L6 required. The change of the expected code from 275 to `SQLITE_CONSTRAINT_NOTNULL` follows the schema change, and its count now covers every run. Every change is inside what the brief allowed.

### Not reviewed
- REQUIREMENTS.md as a whole and the plan: I read only what this round touches.
- Section 4 of the requirements trace.
- The device and Android parts.
- The format branch.

### Questions for Arnaud
None.
