## Review of M2, part b, second wave: the second small correction round (database, seeding, start-up, home screen)

**Verdict: merge.** Every point of the brief is closed, and nothing I found blocks the merge. In none of my probes was a committed row lost or a data file deleted.

### What I reviewed
- **Commit:** 3f65ada (branch worktree-wf_de724a02-3f9-1). I read the whole diff `faa7d78..3f65ada`: 21 files, two commits, b3a1f3d and 3f65ada.
- **Checkout:** /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m2w2bd-db
- **Scratch folder:** /tmp/claude-1000/rd-m2w2b-db
  - `proj/` is a copy of the checkout, without `.git` and `build`. My probes are in `proj/test/probe/` (`b1_probe_test.dart`, `a2_probe_test.dart`) and in `probe_saved/a_probe_test.dart`.
  - The fault drivers and their output: `faults.py`, `faults.log`, `faults2.log`.
  - The probe of a second connection: `race/race.py`.

### Checks
- **`tools/check.sh` in the checkout:** exit 0. Its last lines: `00:29 +3: All tests passed!` then `PASS` (full log: /tmp/claude-1000/rd-m2w2b-db/check.log).
- **`git status --short`:** empty before `check.sh` and empty after it.
  - After my probes it shows two untracked files that I created by mistake: `test/data/db/kept/closed_runs_v1.sqlite-shm` and `closed_runs_v1.sqlite-wal`. My read-only `sqlite3` command on the kept file made them.
  - The kept file itself is unchanged: `git diff -- test/data/db/kept` is empty.
  - Delete those two files, or the whole review checkout. I did not, since my rules forbid deleting anything in the checkout.
- **Version 1 is untouched:** `git diff faa7d78 3f65ada -- lib/data/db/schema.drift drift_schemas test/data/db/kept lib/data/db/run_hash.dart test/data/db/run_hash_test.dart` is empty, so the pinned hash is unchanged. Nothing under `input_data/`, `assets/` or `docs/content/` changed.
- **`python3 -I tools/gate.py M2`:** "M2: 16 requirements, 1 not proven". The one not proven is PLAT-07, as before this round.
- **Not run (needs a device):** `integration_test/durable_saving_test.dart` on Android, after change A. It is for the device-tester.

### The points

| Point | Result | Evidence |
|---|---|---|
| A, a refused file keeps its `-wal` | closed | **Refused files:** probes R1, R1b, R2, R2b, R3, R3b, R4, R4b. These are not a database (also with a garbage `-wal`), another application (closed cleanly and with a live `-wal`), version 99 (clean and with a live `-wal`), and a schema not kept (clean and with a live `-wal` and `-shm`). Each is refused with the right problem, and the file and `-wal` bytes and the set of names are unchanged; only a `-shm` that was already there is rewritten. A refused file with an empty `-wal` that was already there keeps it.<br>**Good files of ours:** a file closed cleanly; an unreplayed `-wal` with and without `-shm` (its rows are there after the open); an empty `-wal` alone; a `-shm` alone; an empty file; no file. All open with every committed row.<br>**What the check deletes:** called directly on the cases with a `-wal` alone or a `-shm` alone, it deletes nothing. The files that disappear afterwards are removed by SQLite when the application's connection closes.<br>**Other cases:** symbolic links for `-wal` and `-shm` (dangling, or pointing to a `-wal` with data) give a failure of the database and nothing is deleted. Folders named `-wal` or `-shm` are kept with what they hold.<br>**Faults:** removing the read-only check, deleting the `-wal` always, deleting the `-shm` always, leaving the created `-shm`, leaving the created `-wal`, removing the hot-journal fallback, and removing the check in `configureConnection` each make tests fail. |
| A, the fallback (hot journal) | closed | A file that must be refused and has a hot journal is still refused (problems notThisApplication, unknownSchemaVersion, schemaNotKept). SQLite rolls the journal back first, so the file bytes change and the `-journal` goes, but the committed rows and the schema are the same before and after (probe R5). Nothing of ours is written first. |
| B, ANALYZE, PRAGMA optimize and VACUUM | closed | The last reviewer's fault F6 now fails the new test. |
| B1, numbers the format cannot write | closed | A sign, a 42-character number, and 20 digits (more than a 64-bit integer holds) are all refused by `isFormatDecimal` before anything is stored. The error does not hold the number. Faults: removing the rule, letting `frozenCopiesOf` rethrow the raw ArgumentError, and putting the value in the message each make tests fail. |
| B2, an edit stays at its place | closed | The faults "the seeding moves the place", "no check of the place", "no check of the cell type", "no check of the quantity" and "any edit applies under all" each make tests fail. The cases mV in oxygen, another cell type and all, and back again, are tested.<br>On the author's note: only `RunStarter` reads the levels in `lib/`, through `appliedLevels`. A new run freezes the shipped level (the tests assert `frozen == shipped`). `currentLevels()` and `levelsOf()` return the edited row at its old place. |
| B3, the CHK-37 tags | closed | The tag is gone from `retired_rows_test`. `applied_limit_and_names_test` now asserts that the triggers refuse an update of the tolerance of an aborted run's warning (code 1811) before any trigger is dropped. That proves "immutable like a completed one" (REQUIREMENTS.md line 173). |
| R-a, empty texts stored as NULL | closed | The faults "name not mapped", "notes mapped too" and "the name of a new run not mapped" each make tests fail. |
| R-c, what the kept file does not hold | closed | The sentence in database.md matches the review's list, except for one word (finding 7). |
| C, the description of the failure text | closed | The five ARB descriptions say what the sentence means and that it is a draft for the sheet of the application's texts. The new test covers it. |
| D, one notice per draft model | closed | I added a second draft model to the copy (sidewinder.json with every `sidewinder` renamed `zzwinder`). Without a fault the test passes. With the notice shown under sidewinder only, the real-content tests fail: "Found 0 … descending from model:zzwinder". |

### Findings: none blocks the merge

1. **A: the `-shm` that the check created is deleted even if another connection uses it** (`lib/data/db/open_local_database.dart`, the `finally` of `checkTheFileReadOnly`).
   - **Probe (race/race.py):** a second connection opens the file after the `wasThere` snapshot.
     - If it commits after the delete, its rows go into a `-wal` that no longer has a name. A new connection gets "disk I/O error", and the rows would be lost if the process died before that connection closed.
     - If it commits before the delete, nothing is lost.
   - **Not reachable today:** the start-up opens the file once (`_opening ??= _open()`), `lib/` has no other place that opens it, and the manifest has no `android:process`.
   - **Correction:** delete the created `-wal` and `-shm` only when the file is refused. On acceptance, leave them: the application's connection opens next, and SQLite removes them when it closes.
   - **Where:** with this branch or before M11, since the import will reuse the check.
2. **A: the `SQLITE_READONLY_RECOVERY` fallback is not tested, and I could not reach it.**
   - A read-only folder gives code 14 (`CANTOPEN`), which is reported as a failure. A zeroed, read-only `-shm` is read without error.
   - My fault FA6 (that code rethrown) passes every test.
   - On that path, a refused WAL file would be written into the file when the application's connection closes, which is the old A.
   - **Correction:** a test that reaches it, or drop that code from the fallback so it becomes a failure. Before the gate of M2.
3. **A: which errors the read-only check passes on is not tested.** FA7 (every SQLite error swallowed) passes every test. The effect is the same, since the application's connection then meets the same error. Optional test.
4. **A, wording:** the documentation of `DatabaseFileRefusedException` says the file is "left byte for byte as it was". That is false for a hot journal, which SQLite rolls back first. database.md says so; the class documentation should too.
5. **B2, a missing test:** an edit made for one cell type, or for all, and then shipped with the cell type undecided. My fault B2e ("undecided matches any scope") passes every test. Add the case to `test/data/seeding/run_starter_test.dart`.
6. **B2, for M4:** once a shipped level moves, `currentLevels()` and `levelsOf()` show the edit at its old place. There is no row for the level at its new place, and `editLevel` can only edit the old place. Nothing in `lib/` judges a value from the table today. Add this to "Kept for later", M4, in docs/step-7/reviews/m2-wave-2b/README.md.
7. **R-c, one word:** database.md says "no cell type without a kind". `cell_types` has no kind column. The missing shape is a list (`checklist_definitions.kind`) whose kind is NULL. Fix the word in database.md.
8. **B1, a choice to revisit:** `frozenCopiesOf` catches every `Error` (`on Error`). A programming error such as a StateError, TypeError or RangeError is then reported as `notWritten` with only its type, which hides bugs. Catch `ArgumentError` only, or keep the type in the log. M3 or later.

No test was weakened without a reason. The four test changes the author made on purpose match B2 and R-a. I found no domain value in the code and no change outside the brief.

### Requirements without a test, and gaps of the trace
- PLAT-07 is not proven, as before this round and outside it.
- I did not read section 4 of the requirements trace in this round.

### What I did not review
- I did not reread REQUIREMENTS.md whole, nor the plan or the trace. I read only the CHK-37 sentence (line 173) and its row in requirements-coverage.md.
- I did not rerun the last database reviewer's SQL mutation suite (`/tmp/claude-1000/rc-m2w2b-db/mutate.py`): this round does not touch the schema or the triggers.
- The Android device test is not run.

### Questions for Arnaud
none
