## Report: correction round, M2 part b (database, seeding, start-up and home branch)

**Result.** Every finding on the list is corrected, and `tools/check.sh` exits 0 on the last commit. Each correction has a test, and I showed each test fails with a deliberate fault in a scratch copy. Schema version 1 changed one last time, as D30 asked. The kept file was deleted and written once. Before that I rehearsed it twice in a copy: the two writes were byte-identical, and so was the real one (sha256 `881537e3…7f25b`). `database.md` again says version 1 is closed, which is now true. Version 1 of the hash's canonical form changed with S5, so the pinned bytes and hash in `run_hash_test.dart` changed (new hash `e61d01df…e4f914`, checked with Python hashlib).

### tools/check.sh (worktree, content of `faa7d78`, TMPDIR set to my scratch folder)
```
test report: 57 suites, 1 skipped test(s), 1 allowed
coverage: 5187 of 5238 lines = 99.03% (minimum 85%), 62 files under lib/, 7 excluded
durable saving: 52 saves, each one transaction, on sidewinder.L1 after 20 closed runs (written in 9318 ms); median 7.59 ms, slowest 10.39 ms, fastest 7.43 ms; closing the run with its hash 23.77 ms
00:20 +3: All tests passed!
PASS
EXIT 0
```
- `python3 -I tools/gate.py M2`: "M2: 16 requirements, 1 not proven" (PLAT-07, outside this list).
- Durable saving on Linux with the statement cache off: medians 7.67, 7.63 and 7.59 ms over three runs, against 7.56 ms before. That says nothing about a device.

### Commits and status
- Worktree: `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_de724a02-3f9-1`, branch `worktree-wf_de724a02-3f9-1`.
- Started from `634a204`. New commits:
  - `0af4a45`: the schema, the layer, the seeding, start-up and home, the kept file, both docs.
  - `faa7d78`: tests only.
- `git status --short` in the worktree: empty.
- Main checkout `git status --short`:
  - the five lines it had at the start;
  - one more untracked file, `tools/workflows/m2-data-layer-wave-2b-corrections.js`. I did not write it.
- No `/tmp/*_test*` folder from today was left behind.

### One line per finding
Each line names the test, then the fault and what the test printed. The fault logs are in `/tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/63c04285-a8f0-4056-97cf-34125324bddc/scratchpad/wave2b-seeding-corrections/faults{1,2,3,4}.log`; the driver is `faults.py` in the same folder.

**Database review**
- **M1** (`0af4a45`): four closed runs now hold every stored word of version 1 and a tolerance warning. `expectEveryHashedFieldHolds` asserts each word (`wordsOfVersion1`) and both values of each 0/1 column (`bitsOfVersion1`).
  - Each misread on its own (failed→passed, skipped→passed, warning→info, scanned→app, solidState→galvanic, imported→shipped, the tolerance's 0/1 flipped) fails the kept-file test with "Expected: empty", because the mismatches are not empty.
  - The review's combined fault fails the migration and seeding tests the same way.
  - The N3 default faults (altered=0, definition_origin=shipped, origin=app, empty levels copy), each on its own, also still fail.
- **S1** (`0af4a45`): `cachePreparedStatements: false`. Test: `test/data/db/prepared_statements_test.dart`, the review's 8 cases. With the cache on, all 8 printed "DatabaseFailureException(SqliteException): database is locked".
- **S2 with seeding S1** (`0af4a45`): `RunStarter` (`lib/data/repositories/run_starter.dart`) is the one way to start a run. `startRun(run, {RunCheck? check})` runs the check on the row it stored, before the transaction commits. `frozenCopiesOf` decodes what it built and throws `FrozenCopiesException`. `editLevel` refuses a unit outside the level's quantity and a level whose limit is a part. Tests: `test/data/seeding/run_starter_test.dart`, which holds the review's five cases plus a tolerance edit and an edit over a sealed file, and a test in `local_database_test.dart`. Faults:
  - no unit check, or no part check: "Expected: throws <Instance of 'ArgumentError'>";
  - every edit applies: "FrozenCopiesException($.levels[0].limit.unit levelUnit)";
  - no decode of the copies: "Expected: throws FrozenCopiesException";
  - no row check: "Expected: throws FrozenRunException";
  - a source test fails if code in `lib/` outside `lib/data/db` other than `RunStarter` calls `startRun`.
- **S3 with seeding S2** (`0af4a45`): triggers `runs_start_on_a_current_list` and `units_of_a_current_model_on_insert/_on_update`; the layer reports `ConstraintKind.retired`. Test: `test/data/db/retired_rows_test.dart`, in the four connection modes; a run in progress can still be completed, aborted or cancelled. Faults:
  - trigger removed: "Expected: throws … ConstraintKind.retired";
  - error not mapped to `retired`: same message.
- **S4 with start-up 2** (`0af4a45`):
  - `PRAGMA application_id` = 0x43435263 (the ASCII text "CCRc"), written in the creation transaction.
  - `checkTheFile` refuses a file that is not empty and lacks the identifier (`notThisApplication`), and a known version whose schema fingerprint is not kept (`schemaNotKept`).
  - The kept schema needs no development package at run time: `keptSchemaFingerprints` in `app_database.dart` holds the SHA-256 of the canonical JSON of the `sqlite_master` rows. A plain SELECT recomputes it in the database isolate. A test holds it equal to a freshly created file and to the kept file.
  - Tests in `open_database_file_test.dart` and `application_data_test.dart` cover the review's two cases (another application's file at version 1; a dropped table) and more, comparing every file's bytes before and after.
  - Faults: identifier check off: "throws … notThisApplication"; schema check off: "throws … schemaNotKept"; identifier not written: "Expected: <1128485475>".
  - The failure text is now "Nothing was deleted." in all five languages. "Or changed" was not true in two cases that also show the screen: lists that could not be read after seeding, and a first start that created the file before seeding failed.
- **S5** (`0af4a45`): columns `limit_distance_unscaled`, `limit_distance_scale` and `limit_distance_raises_level`, with CHECKs that keep a bound and a tolerance apart. Also in `AppliedLimit` and `recordWarning`, in the reader, in `HashedWarning` and in `runHashFieldsV1`. Tests: `applied_limit_and_names_test.dart`, `run_hash_test.dart`. Faults:
  - the field left out of the hash: the pinned-hash test fails;
  - the "apart" CHECK removed: "Expected: throws … ConstraintKind.check";
  - the distance not written: a CHECK failure.
- **S6** (`0af4a45`): a paragraph in `database.md` and in `seeding.md` (D31). `decodeFrozenRun` reads `formatVersion` from all three copies and chooses its reader; another version is `FrozenRunException(FrozenRunProblem.unknownFormatVersion)`. Test in `run_starter_test.dart`; the fault printed "Expected: throws … unknownFormatVersion".
- **R1** (`0af4a45`): CHECK `length > 0` on the names and units the review named, plus others (see Decisions). Test in `applied_limit_and_names_test.dart`; the fault printed "Expected: throws … ConstraintKind.check".
- **R3** (`0af4a45`): triggers `cell_types_pointed_no_delete/_insert/_update`, and `ON DELETE CASCADE` removed from the levels. Test: `cell_types_pointed_test.dart`, four modes. Faults:
  - delete trigger off: "Expected: throws … 1811 … row that a run points to: cell_types";
  - cascade put back: the levels differ after `REPLACE INTO` when foreign keys are on.

**Seeding review**
- **S1, S2**: covered above under database S2 and S3.
- **S3** (`0af4a45`): `currentLevels()` and `appliedLevels()`; `seeding.md` gains "Which read judges a value". The fault (retired levels kept) printed "Expected: not contains 'cell-types.LV5'".
- **R1** (`0af4a45`): the deciding test now starts its runs through `RunStarter`, then removes the list (with the reminder and the worksheets that need it), then the model, then changes the worksheet definition.
- **R2, R4** (`0af4a45`): one line each in `seeding.md`. R4 also has a test, the undecided-shipped case in `run_starter_test.dart`.

**Start-up review**
- **1** (`0af4a45`, `faa7d78`): `CatalogueModel.showsDraftNotice` is computed in the repository. Widget tests with the real `DatabaseApplicationData` cover the three cases asked for, plus a draft model over sealed shared files; repository tests are added too. Faults:
  - model sheet dropped from the rule: "Expected: true";
  - the widget computing it: the home screen test fails.
- **3** (`0af4a45`): only `SQLITE_NOTADB` and `SQLITE_CORRUPT` count as "not a database". A locked file or a folder that cannot be written is a `DatabaseFailureException`. The log gets `problem=<enum word>`. Faults:
  - every error treated as "not a database": "Expected: throws DatabaseFailureException";
  - nothing logged: "Expected: ['stage=database', 'problem=notADatabase']".
- **5** (`0af4a45`): `test/startup/draft_notice_test.dart` runs the real `assets/checklists` files, seeded into a temporary database, at 200% text in the four themes. The fault (an undecided title shown raw) failed in all four themes.
- **6** (`0af4a45`): a test holds the English text in the translation file and the generated text equal to TX8. The fault printed "Expected: 'Draft, not validated: do not use it for a dive'".
- **R4** (`0af4a45`, test in `faa7d78`): French now has a non-breaking space before ":" and straight apostrophes; the German, Spanish and Polish descriptions carry the review note. Test: `test/l10n/translation_drafts_test.dart`. Faults:
  - plain space: "Expected: not contains ' :'";
  - curly apostrophe: "not contains '’'";
  - German note removed: "Expected: contains 'to be reviewed by independent agents'".
- **R8** (`0af4a45`): the comment now says what `test/app_test.dart` does. The test now also asserts that no `.sqlite` file was written in the path_provider folder.

### Tests whose expectations I changed
- `immutability_test`: the pinned statement list gains the application id write, the identifier read and the fingerprint SELECT. The interface method list gains `currentLevels`.
- The migration test "a migration that leaves a row pointing to nothing" now deletes from `model_cell_counts`, because `DELETE FROM cell_types` is now refused by the new trigger first.
- The home-screen test "only a sealed sheet has no notice" became "the screen shows the notice exactly where the repository says". The rule itself moved to the repository and draft-notice tests.
- `inventedLevel` uses the quantity `millivoltsInAir` instead of `invented-quantity`, because `editLevel` now needs a quantity of the format.
- Closed-run counts went from 2 to `f.closed.length` (4). Tests that damage triggers now open the layer before the damage.
- The N2 test damages the last run listed, which is now `f.app`.
- `RecordingLog` keeps the log fields.

### Decisions taken
1. **R1 goes beyond the review's three columns, and this binds M5.** It also refuses an empty `diver_name`, `location`, `buddy`, `limit_key` and `limit_source`. A screen that clears one of these fields must save NULL, or the save fails. Free notes, the abort reason and a value's text may still be empty. This is now in schema version 1; if you want it narrower, it has to change before the merge.
2. **"No new key" for a cell type means its id only.** An existing test pins `type_key` as open. Consequence: a type renamed while no cell points to it can then be deleted when foreign keys are off. The values keep their own copy of the key and kind, so past records read the same; a test shows this.
3. **The application identifier is 0x43435263 ("CCRc").** It is ours, readable in the file header, and not registered with SQLite. If another application's file happened to carry it, the schema fingerprint check still refuses it.
4. **The kept schema is a fingerprint in the code.** It needs no development package at run time and is checked synchronously in the database isolate. A version 2 whose migrated SQL differs from its created SQL must keep both fingerprints (written in "Adding a schema version").
5. **An edit applies to a run only while it is valid for the level as shipped**: the shipped limit is a bound, a tolerance or undecided, and the edit's unit is one of the shipped quantity. Otherwise it is kept in its row and left aside.
6. **`startRun` without a check stays**, for the layer's tests, which use copies in no format. The application goes through `RunStarter`; a source test enforces it.
7. **The row check runs on the row as stored, inside the transaction, and rolls back on failure.** That checks exactly what is stored. `frozenCopiesOf` decodes the two shared files; the checklist itself is checked through the row.
8. **The failure screen says "Nothing was deleted."** in all five languages, for the reason given under S4.

### Notes
- **Reviewers' probes:** `readerScenario`, `lockScenario` and N4 drop triggers and then call `openIn`. They are now refused with `schemaNotKept`, so they must open the layer first and damage the file after. My tests do it in that order.
- **Not tested on its own:** that the identifier is written in the same transaction as the version. Only the existing test of a creation stopped half way covers it.
- **Not done:** start-up 4, R5, R7; seeding S4 and S5; database R2; and database R4 (the `currentSchemaVersion` sentence in "Adding a schema version" was added only as part of the fingerprint step).
- **Shared files:** no change needed in `tools/check.sh` or `pubspec.yaml`.

### Questions for Arnaud
none
