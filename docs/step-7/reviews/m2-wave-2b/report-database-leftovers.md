## M2 part b: the leftovers of the database reviews (N1 to N5, N7)

All six findings are fixed and committed. `tools/check.sh` exits 0, the tree is clean, and each fix has a test that fails when the fix is taken out (the faults are listed below).

### Checks
- **`tools/check.sh`** (last run, on the final tree): exit 0. It prints "test report: 42 suites, 1 skipped test(s), 1 allowed" and "coverage: 4326 of 4340 lines = 99.68%". Its last step, "integration tests on the Linux target", ends with `00:03 +2: All tests passed!` and `PASS`. The log is `/tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/63c04285-a8f0-4056-97cf-34125324bddc/scratchpad/wave2b-db-leftovers/check3.log`.
- **Before any change**, on the commit I started from, `tools/check.sh` also exited 0.
- **`python3 -I tools/gate.py M0` to `M14`:** the same as `main` per HANDOFF.
  - M2: 16 requirements, 1 not proven (PLAT-07).
  - M7: 35 requirements, 34 not proven, as on `main`.
  - My tests name only CHK-37, an M2 requirement.
- **New lines in `lib/data/db`:** none is left uncovered in `coverage/lcov.info`. The lines still uncovered were uncovered before.

### Git
- **Worktree:** `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_de724a02-3f9-1`
- **Branch:** `worktree-wf_de724a02-3f9-1`
- **Started from:** d012ff8. `main` is an ancestor; the branch check printed `worktree-wf_de724a02-3f9-1`.
- **Commits:** 4332314, 24f761e, 85c793f (last).
- **`git status --short`:** empty.

### One line per finding
- **N1 (leading U+FEFF):**
  - **Fix:** every text the layer writes is now refused with an `ArgumentError` when it starts with U+FEFF, before anything is written. A U+FEFF anywhere else in a text is still stored and read back.
  - **Docs:** the sentence in `database.md` and the `LocalDatabase` doc now say "stored and read back as given, or refused".
  - **Tests:** a leading U+FEFF is added to the list of refused texts in `stored_texts_test.dart`, at the start of the JSON texts too. "U+FEFF inside the text" and "at the end" are added to the texts that must be kept exactly.
  - **Fault** (the check switched off in a copy): two tests fail. The model key was written ("emitted <2>"), and the abort went through ("emitted <null>").
- **N2 (statement left half read):**
  - **Fix:** the reader of the hash now asks SQLite for every text as raw bytes (`CAST(... AS BLOB)`) and decodes them in Dart after SQLite has finished. This covers all four run tables and the stored hash. A bad text now fails in Dart, never in the middle of a SQLite read.
  - **New test, in `run_hash_storage_test.dart`:**
    - it damages the last run the verification lists (the aborted one), in `notes`, in `content_hash` and in a warning's `cause`;
    - after each check (all runs, then one run), a raw connection writes, then the layer writes;
    - it then completes the run in progress and checks again: 3 runs checked, 1 mismatch.
  - **On the old code** this test fails with `DatabaseFailureException(SqliteException): database is locked`. With the old reader put back (and the N1 fix kept), the same failure appears.
- **N3 (default values in the fixture and the kept file):**
  - **Fixture:** the completed and aborted runs of `makeFixture` now hold no default value where a default could stand:
    - they run a created definition that the user altered from the shipped one (`copied_from_id` points to the shipped one);
    - they are typed from paper;
    - their copy of the levels is not empty (invented content);
    - they hold two warnings, info/low and critical/high;
    - the fixture's clock moves one second at each reading, so each run closes after it started.
  - **Migration test:** `expectEveryHashedFieldHolds` now also checks those values. The old kept file fails it ("Expected: <1> Actual: <0>, the completed run 1: altered").
  - **Kept file:** deleted and written again by the documented command. Written twice, it has the same bytes (`cmp`). A third write is refused ("exists: a kept file is never written again").
  - **The review's mutation** (a rebuild of `runs` that writes `altered` 0, `cell_types_json` '[]', `definition_origin` 'shipped', `origin` 'app'):
    - it now fails the rebuild test ("Expected: empty, Actual: [RunHashMismatch, RunHashMismatch]");
    - with the old fixture and the old test it passes all 8 migration tests, as the review found.
- **N4 (an error of SQLite itself):** a new test drops `recorded_warnings` behind the triggers. Both verifications must then throw a `DatabaseFailureException` containing "no such table". With the `rethrow` removed, it fails: "emitted <Instance of 'RunHashReport'>".
- **N5 (the error never holds the text):** for every refused text, the test checks:
  - the error names the right field and holds no part of the text;
  - its `'$e'` is identical for a "twin" text in which every letter is changed.
  
  The review's fault (`$text` added to the message) fails. So does a subtler fault that leaks only five letters ("Expected ... Inven / Actual ... Jowfo"); my first version of the check, on the word "Invented", let that one through.
- **N7:** the sentences "It is the SHA-256 …" and "A `CHECK` holds both …" are back as the first paragraph under "The hash of a closed run".

### Side effects of the fixture change
- **Two tests broke and were fixed without loosening them:**
  - The renumbering test now also follows `copied_from_id`.
  - The "can still be deleted" test now compares the counts with those before the extra rows were added; it first asserts there are 2 definitions.
- **Some tests lost their subject**, because the closed runs no longer point to the shipped definition. `RunsFixture` now gives `closedRunsDefinitionId`, and these tests cover both definitions:
  - deleting a definition, giving it a new key, writing it again;
  - changing its kind or its model;
  - the columns left open to update;
  - the foreign-keys-on delete test.
  
  The kept file does not change with this.
- **Evidence that the new reader computes the same hashes as the old one:** the kept-file test, run with the old kept file and the old migration test against the new code, passes.

### Decisions taken
- **N2: read the texts as bytes rather than reset the statement.** drift caches its statements and gives no way to reset one. Reading bytes makes the error impossible during any read.
- **The hash reader keeps a leading U+FEFF that Dart's decoder drops.** The hash then reads what is stored, so a U+FEFF put in front of a text behind the triggers is found (new test; it fails without the put-back: "Expected: not null, Actual: <null>, runs.notes"). The layer never writes one.
  - A run closed before this change whose text started with U+FEFF would now be reported as a mismatch. Version 1 holds no tester's data.
- **Only the leading U+FEFF is refused,** not every one, so other texts stay as typed.
- **N2 got its own new test** instead of extending the old one, which still checks the lower run and the other run.
- **The N5 check compares the error with a twin text's error,** not with a marker word.
- **`closedRun` changed for every caller** (typed, non-empty levels, a second warning), with an optional `definitionId`. `makeFixture` passes the created definition.
- **`database.md` decision rows 28 to 30** record N1, N2 and N3. `docs/step-7/decisions.md` is not my file: the main session may want to copy them there (as D28 did for rows 17 to 27).

### What I did not do
- Only the hash reader reads texts as bytes. `run`, `answersOf`, `valuesOf`, `warningsOf` and `batteryValues` still decode while SQLite reads. I did not probe whether a damaged row leaves a statement half read there; it is outside N1 to N7.
- N6, N8 and N9 were not part of the task and are untouched.
- No device was used and no Android build was run.

### For the implementer who follows in this worktree (seeding and start-up)
- **The API of `LocalDatabase` has not changed.** What changed:
  - any text that starts with U+FEFF is now an `ArgumentError`, as is half of a character. A file read with a byte order mark must have it stripped before a text from it is stored. The JSON bodies already were refused by `json_valid`; now the layer refuses them first.
  - the error never holds the text.
- **Test helpers:**
  - `closedRun(db, s, aborted:, definitionId:)` makes a typed run with non-empty levels (`inventedLevelsJson`) and two warnings.
  - `makeFixture()` has two definitions (the shipped one, used by the run in progress; a created, altered one, used by the closed runs, in `RunsFixture.closedRunsDefinitionId`) and a clock that moves.
- **The kept file is written again** whenever the schema of version 1, `makeFixture`, `closedRun` or what the layer writes for them changes:
  - delete `test/data/db/kept/closed_runs_v1.sqlite`;
  - from the root of the project, run `flutter test --dart-define=WRITE_KEPT_FILE=true test/data/db/kept/kept_file_test.dart`;
  - commit it in the same commit.
  - Never open it with a tool that leaves `-wal` or `-shm` files beside it. Python's sqlite3 did that once here; I deleted them, and `cmp` showed the file unchanged.
- **Rules for the seeding** are in "What the seeding of the shipped rows may and may not do" of `database.md`: rewrite with UPDATE only, and never `REPLACE INTO cell_types`.

### Changes needed in shared files
None.

### Questions for Arnaud
none
