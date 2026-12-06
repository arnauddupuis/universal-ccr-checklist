## Report: M2 part b, second correction round (database, seeding, start-up, home screen)

**Worktree:** /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_de724a02-3f9-1
**Branch:** worktree-wf_de724a02-3f9-1
**Commits:** started from faa7d78 and ended on 3f65ada. There are two new commits, with no amend, no merge and no push:
- b3a1f3d: the corrections.
- 3f65ada: two more tests, and corrected sentences.

### tools/check.sh
It exited 0 on 3f65ada. The last lines (full log: /tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/63c04285-a8f0-4056-97cf-34125324bddc/scratchpad/wave2b-seeding-corrections-2/check3.log):
```
00:18 +1120 ~1: All tests passed!
test report: 58 suites, 1 skipped test(s), 1 allowed
coverage: 5227 of 5281 lines = 98.98% (minimum 85%), 62 files under lib/, 7 excluded
durable saving: 52 saves ... median 7.57 ms, slowest 10.55 ms ...
00:20 +3: All tests passed!
PASS
```
- The integration tests on the Linux target are part of check.sh and passed.
- `python3 -I tools/gate.py M2` prints "M2: 16 requirements, 1 not proven". The unproven one is PLAT-07, as before.
- **No schema change:** `git diff --stat faa7d78 -- lib/data/db/schema.drift test/data/db/kept drift_schemas` is empty. In a scratch copy I deleted the kept file and wrote it again with `WRITE_KEPT_FILE=true`. It is byte-identical to the committed one (`cmp` gave no difference; sha256 881537e3…f25b for both).

### git status --short
- **My worktree:** empty after the commit.
- **Main checkout:** ` M docs/HANDOFF.md`, ` M docs/step-7/decisions.md`, `?? docs/step-7/reviews/m2-wave-2b/` and five `?? tools/workflows/m2-data-layer-wave-2b*.js`. This includes `...-corrections-2.js`, which I did not write. I wrote nothing in the main checkout.

### Points
How each test was proven: the fault is made in a copy in the scratch folder (`.../wave2b-seeding-corrections-2/copy`, without `.git`), and the test runs against it. The driver is `faults.py`; its output is in `faults.log`, `faults2.log`, `faults3.log` and `faults4.log`.

- **B1, done.**
  - `editLevel` refuses a value, centre or distance that the format cannot write. It uses `isFormatDecimal`, the format's own rule, before any write, and the error does not hold the number.
  - `frozenCopiesOf` turns every error of its own encoding into `FrozenCopiesException.notWritten(...)`; `errors` is empty in that case.
  - Tests in `test/data/seeding/run_starter_test.dart`: -5 mV, a distance of -1, a centre of -9, and a 42-character number are refused, nothing is stored, and a run still starts. A stored edit of -5, or a distance of -1, gives `FrozenCopiesException`.
  - Fault "rule removed": the test printed `Which: emitted <null>`.
  - Fault "ArgumentError rethrown": the test printed `threw ArgumentError:<... "-5">`.
- **B2, done.**
  - The seeding no longer changes the place of an edited row. It only clears `retired` when it was set.
  - `editApplies` now also requires the same scope, the same cell type (named through `db.cellTypes()`) and the same quantity.
  - The form rule is kept. seeding.md says so.
  - Tests: mV in air, then mV in oxygen, then CT2, then `all`. Each time the row is unchanged, the run takes the shipped level, a second seeding writes nothing, and once the level is shipped back at the place of the edit, the edit applies again. Also: an edit of a level whose cell type is undecided, and a retired edit shipped again.
  - Fault "seeding moves the place": four tests fail (`Expected: 'millivoltsInAir' Actual: 'ageFromInstallation'`).
  - Fault "no place check": three fail (`Expected: false Actual: <true>`).
  - Fault "undecided never matches": the new test fails.
- **B3, done.**
  - `CHK-37` is removed from the title of the test in `retired_rows_test.dart`.
  - `applied_limit_and_names_test.dart`: before the trigger is dropped, raw updates of the distance, its scale and `distance_raises_level` of the aborted run's warning are refused with code 1811. The row and the hash are unchanged.
  - Fault "trigger dropped after open": `Expected: throws ... 1811 Actual: returned <null>`.
- **R-a, done.**
  - In `saveRunText` (diver's name, location, buddy) and `NewRun.diverName`, an empty text is stored as NULL. Notes stay as given.
  - The interface docs and decision 44 of database.md say so.
  - New test for each of the three fields and for `NewRun`. Both faults fail it.
- **R-c, done.** A sentence in database.md, "Adding a schema version", lists the shapes that the kept file does not hold. The migration test of version 2 must build those rows itself.
- **A, done.**
  - New `checkTheFileReadOnly(file)`: `openLocalDatabase` runs it on its own read-only connection, through `guardDatabase`, before drift opens the file.
  - A file that does not exist is skipped.
  - SQLite creates a `-shm` and an empty `-wal` to read a WAL file. They are deleted after the check when they were not there before.
  - What a read-only connection cannot do is a hot journal (`SQLITE_READONLY_ROLLBACK`) or a `-wal` whose index it may not rebuild (`SQLITE_READONLY_RECOVERY`). Such a file goes on to the check in `configureConnection`, which stays.
  - Tests: the two probes of the review (our schema with a table dropped in a live `-wal`, and another application's rows in a live `-wal`), each with and without `-shm`. The bytes of the file and of its `-wal`, and the set of file names, are compared before and after. Also: our file with a live `-wal` opens with its data; our file with a hot journal opens; a file that must be refused, with a hot journal, is refused `schemaNotKept`.
  - The docs of `checkTheFile`, `DatabaseFileRefusedException` and database.md now say what is true.
  - Fault "no read-only check": the four live-`-wal` tests fail (`at location [27] is <3> instead of <2>`).
  - Fault "created `-shm` left": six tests fail (an extra `...sqlite-shm`).
  - Fault "no hot-journal fallback": the fallback test fails.
  - Fault "`configureConnection` without the check": the refused-file-with-hot-journal test fails.
- **B, done.** Test in `open_database_file_test.dart`: ANALYZE (asserts `sqlite_stat1` exists), then `PRAGMA optimize` and VACUUM; the next opening is accepted. The review's narrowed-filter fault fails it.
- **C, done.**
  - The `@dataFailureText` description in all five ARB files says that the diver's units and records (cells, runs, values) are not deleted, and that the text is a draft for the sheet of the application's texts (`docs/content/app-texts.md`).
  - The English description also names the seeding deletions.
  - The shown text is unchanged. seeding.md was updated.
  - New `test/l10n/failure_text_description_test.dart`. Fault "German description as it was at faa7d78": it fails.
- **D, done.**
  - Each model section on the home screen gets a `ValueKey('model:<modelKey>')`.
  - The real-content test scrolls to each model and expects 1 notice under each draft model and 0 under the others.
  - Fault "notice shown twice": fails (`Found 2 widgets`).
  - Fault "notice only under the first model": I added a second draft model to the copy's assets (a renamed `sidewinder.json`). The unfaulted test passes with it, and all four theme tests fail with the fault (`Found 0 widgets`).

### Tests changed on purpose
- `run_starter_test.dart`: the assertion `kept.quantity == 'ageFromInstallation'` is now `'millivoltsInAir'` (B2).
- `applied_limit_and_names_test.dart`: the loop that expected the layer to refuse '' for the three fields now checks the schema refusal through raw SQL; the layer's behaviour has its own new test (R-a).
- `immutability_test.dart`: the hand-built edited level now has `cellTypeId: 1`, and the fixture passes a matching `CellTypeRow`. The kept file is unchanged.
- `seeding_test.dart`: the calls now pass `db.cellTypes()`.

### API changes
- `appliedLevels(content, stored, cellTypes)` and `frozenCopiesOf(content, stored, cellTypes)` take the cell types of the database as a third argument.
- `editApplies(shipped, CellTypeLevel edit, Map<int,String> typeKeys)`.
- `FrozenCopiesException.notWritten` and its field `notWritten`.
- New `checkTheFileReadOnly(File)`.
- `RunStarter` reads `cellTypes()` as well.

### Decisions taken
1. **B2:** I pass the cell types to `appliedLevels` and `frozenCopiesOf` instead of carrying a key on each `CellTypeLevel`. This avoids changing an equality that many tests read. The form rule stays (the shipped level is a bound, a tolerance or undecided), so the edit of a level whose shipped value became undecided still applies (R4). Decision 16 of seeding.md.
2. **B1:** `frozenCopiesOf` catches `on Error`, so every error, not only those of the encoder, becomes `FrozenCopiesException.notWritten`. The message keeps the name and the message of an `ArgumentError`, never its value.
3. **A:**
   - The read-only check runs synchronously in the isolate that calls `openLocalDatabase`. It is a few reads before drift's isolate exists.
   - Deleting the `-shm` and the empty `-wal` it created is safe because only this process opens the file on Android.
   - A file with a hot journal is not refused for that alone; locking the diver out of a good file would be worse.
   - A read-only connection in exclusive locking mode failed with SQLITE_IOERR 3850 in a probe of this round, which is not kept as a test.
   - Decision 46 of database.md.
4. **R-a:** I chose the layer mapping (Decision 44); the schema still refuses ''.
5. **B1 rule:** `isFormatDecimal` is the format's own rule. Decision 45.
6. **D:** a key on each model section, so the test finds each model's notice.

### Not done, and what later work must know
- **M4:** an edited row now stays at the place of the edit. Once the shipped level moves, the user cannot edit it at its new place, and the table holds no row for the shipped level there, since one row per level key. M4 will need a way to drop an edit or to edit at the new place, which may need a schema change (version 2).
- **R-b** (the tear-off of `startRun`): not in the list, not done.
- **Device test:** `integration_test/durable_saving_test.dart` was not run on Android after change A. That is for the device-tester.
- **Shared files:** no change needed.

### Questions for Arnaud
none
