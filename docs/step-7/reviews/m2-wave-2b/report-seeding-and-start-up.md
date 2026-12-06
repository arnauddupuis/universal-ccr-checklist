## M2 part b: seeding, frozen copies, repositories, start-up, home screen, device test, schema version 1 closed

The work is done and committed. `tools/check.sh` exits 0 on the last commit, and the worktree is clean.

There was one incident: I wrote the device test into the main checkout by mistake. It is moved and the main checkout is as I found it (see "Incidents").

### Checks
- **`tools/check.sh`, last run on 634a204:** `test report: 50 suites, 1 skipped test(s), 1 allowed`; `coverage: 5057 of 5114 lines = 98.89% (minimum 85%)`. The Linux integration tests end `00:20 +3: All tests passed!`, then `PASS` and `exit 0`.
  - Log: `/tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/63c04285-a8f0-4056-97cf-34125324bddc/scratchpad/wave2b-seeding/check4.log`.
  - An earlier run, check1.log, failed at `drift_dev schema dump`: it needs `schemaVersion` written as a literal. That is fixed in a244dd8, and the committed `drift_schema_v1.json` is byte-equal to a fresh dump (`cmp`).
- **`python3 -I tools/gate.py`:**
  - M2: 16 requirements, 1 not proven (PLAT-07, not covered by this task).
  - M0: 19 requirements, 0 not proven.
  - M7: 34 of 35 not proven, the same as before this task.
  - `grep -rn PLAT-21 test integration_test` finds nothing.
- **Device test on Linux** (`integration_test/durable_saving_test.dart`, inside check.sh):
  - SQLite 3.54.1, source id `2026-10-16 14:45:20 555e07ef…`.
  - 52 saves, each one transaction, on `sidewinder.L1` after 20 closed runs.
  - Median 7.64 ms, slowest 10.30 ms, fastest 7.41 ms; closing the run with its hash took 21.11 ms.
  - **These timings say nothing about durable cost:** `/tmp` here is a tmpfs (`findmnt -T /tmp`).

### Git
- **Worktree:** `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_de724a02-3f9-1`.
- **Branch:** `worktree-wf_de724a02-3f9-1`.
- **Started from:** 85c793f. `main` is an ancestor, and the branch check printed the branch name.
- **Commits:** a128d3e, c8e70cb, 39d5158, ff8c7f5, 6e991fe, a244dd8, bdeab2b, 634a204 (last).
- **`git status --short`:** empty in the worktree. In the main checkout it shows only what was there at the start (`M docs/HANDOFF.md`, `M docs/step-7/decisions.md`, `?? tools/workflows/m2-data-layer-wave-2b.js`).

### What was built
1. **Seeding** (`lib/data/seeding/`; documented in `docs/step-7/seeding.md`, with a table of what each key of each file becomes).
   - At every start the assets of `assets/checklists/` are read and decoded strictly, as shipped, before the database is touched.
   - Everything is written in one transaction by `LocalDatabase.writeShippedContent`, and only what differs is written, by INSERT or UPDATE. It never uses REPLACE, an upsert or INSERT OR IGNORE.
   - A new version of a list gets a new row; the same version with another body is updated in place.
   - Anything no longer shipped is kept and marked `retired`.
   - A user's edit of a level is kept.
   - A number of cells or a hardware option that a unit uses is kept.
   - An undecided level is stored with form `undecided` and no number; a part reference is stored as `part_key` with no number.
2. **Frozen copies.**
   - A definition's body is the whole model file, and the run freezes its list key (`runs.definition_key`, new).
   - `cell_types_json` holds the whole cell types file as it applies: each edited level carries the user's limit and the single source `user`.
   - `app_texts_json` (new) holds the whole application texts file.
   - Both new columns are in hash form v1, so the pinned bytes and hash changed (new hash `8d5c67a9…`, computed with Python hashlib).
   - `decodeFrozenRun(run)` reads a run back from its own row only.
   - The test that decides is in `test/data/seeding/seeding_test.dart`, the CHK-37 test, and it passes.
3. **Repositories.** `CatalogueRepository` / `DatabaseCatalogueRepository` (`lib/data/repositories/`). Nothing else.
4. **Start-up.**
   - `DatabaseLocation` is an interface. Only `lib/main.dart` passes `ApplicationSupportDatabaseLocation` (support directory for the file, cache directory as SQLite's temporary folder; a test pins which is which). Every test passes temporary folders.
   - `DatabaseApplicationData` opens the data once. On failure it logs one error line with the stage and the error type, and the home screen is replaced by `DataFailureView`. The file is never deleted, renamed or recreated.
   - The opener refuses three kinds of file before any pragma: not a database, a SQLite file of another application, an unknown schema version (`checkTheFile`). Without this check, opening a rollback-journal file of version 99 changed its bytes (probe).
   - A new file is created in one transaction that also writes `user_version`.
   - Tests show the file byte for byte unchanged in each failure case, and no database file at all when a shipped file is refused on the first start.
5. **Home screen.**
   - Each model, its draft notice unless its sheet is `sealed`, and its lists by title, each with its kind.
   - An undecided name, title or kind reads as "… not decided yet".
   - Tapping a row does nothing.
   - The guideline tests cover 4 themes × 3 states (list, loading, failure), plus 200% text in the 5 languages.
6. **Device test.** It asserts the 4 facts and prints the numbers.
   - The test tells the bundled SQLite from the system one by its compile options. It checks the options of the connection the application opened against `_defaultDefines` of `sqlite3-3.9.2/lib/src/hook/compile/description.dart` (lines 582–605).
   - On this machine, Fedora's system SQLite 3.50.2 has `TEMP_STORE=1` and `MAX_EXPR_DEPTH=1000` and lacks `OMIT_AUTHORIZATION`. The bundled one has `TEMP_STORE=2`, `MAX_EXPR_DEPTH=0` and the `OMIT_*` options.
   - `PRAGMA compile_options` writes `STRICT_SUBTYPE=1` as `STRICT_SUBTYPE` and does not echo the four `HAVE_LOCALTIME_R/_S`, `HAVE_MALLOC_USABLE_SIZE`, `HAVE_STRCHRNUL`.
   - The version must be at least 3054000 (the package CHANGELOG at 3.7.1: "Update SQLite to 3.54.0").
   - I did not observe Android's system SQLite; the device run prints what it sees.
7. **Version 1 closed.**
   - The kept file was rewritten once, as the last change to the schema. Written twice it gives the same bytes (`cmp`), and a third write is refused.
   - Its closed runs now hold copies that decode, and the migration test checks this (`expectEveryClosedRunDecodes`).
   - `database.md` has a new section, "Version 1 is closed": the next change is version 2.

### Faults run in a copy
The copy is at `…/scratchpad/wave2b-seeding/copy`, the script at `fault.py`. Each fault made at least one test fail:

| Fault | Failed tests | What the test printed |
|---|---|---|
| F1: `checkTheFile` removed | 7 | "threw DatabaseFailureException", and for the foreign file "emitted <Instance of D…" (it opened and created tables) |
| F2: edits not kept | 1 | — |
| F3: no transaction around the seeding | 2 | the dump differs |
| F4: edits ignored in `frozenCopiesOf` | 1 | "Expected 8.25 Actual 7.5" |
| F5a: notice always on | 2 | — |
| F5b: notice never on | 3 | — |
| F6: creation not in a transaction | 1 | "Expected <0> Actual <6>" |
| F7: `<>` in place of `IS NOT 'checklist'` | 1 | "emitted <1>" |
| F8: app texts not hashed | 2 | — |
| F9: seeding writes on every start | 3 | — |
| F10: retired model listed | 1 | caught only after I added a test: the first run caught nothing |
| F11: old version listed | 1 | — |
| F12: database opened before decoding | 1 | — |
| F14: old version not retired | 3 | — |
| F16: a number of cells a unit uses deleted | 1 | FOREIGN KEY |
| F17: undecided title shown empty | 2 | — |
| F18: shipped body text not checked | 1 | — |

### Requirements of M2 that my tests name
MOD-01a, MOD-01b, MOD-03, DATA-05, CHK-37.

### Decisions taken
They are listed in `docs/step-7/seeding.md` ("Decisions taken", 11 rows) and as rows 31–35 of the decision table in `database.md`. In short:
1. **Body = whole model file, plus a run column for the list key.** A file cut to one list does not always decode (`shownAfter`, worksheets, rules across lists).
2. **The whole cell types and application texts files are frozen per run.** The decoder needs both, and the run then holds everything it was run with.
3. **An edited level becomes source `user` with no reference.** It is the format's own mark; the decoder accepts it (probe).
4. **A partly undecided bound or tolerance is stored wholly undecided.**
5. **Nothing is deleted: rows become `retired`.** Counts and options a unit uses are kept.
6. **Schema version 1 changes:**
   - `retired` (default 0) on models, definitions, cell types and levels;
   - nullable `models.name`, `cell_types.technology`, `checklist_definitions.kind`;
   - `cell_type_levels` rebuilt with four forms and a CHECK for each;
   - a run is refused on a list of undecided kind.
7. **The file check happens before any pragma,** and a new file is created atomically. I checked that drift writes the version after `onCreate`: engines.dart, lines 557–563.
8. **The schema version is written as a literal** for `drift_dev schema dump`; a test holds it equal to `currentSchemaVersion`.
9. **Shipped files are found by name** (`cell-types.json`, `app-texts.json`); a model in two files is refused.
10. **A model of the user that holds a shipped model's key stops the seeding with a StateError.** M8 must give user models keys that a shipped model never takes.
11. **A list whose kind changes without a new version,** on a row a run points to, makes the whole seeding refused by the existing trigger.
12. **The draft notice uses the warning (orange) colours and icon,** with a side band. Red is kept for critical warnings.
13. **Home presentation:** models ordered by key, the kind word under each title, a spinner with a line of text while loading.
14. **The English notice is an ARB string,** with the words of REQUIREMENTS.md's example. They are also TX8 of the app-texts sheet, which is not validated. The other four languages and every new text are drafts marked as such.
15. **Settings untouched** (D6).

### What I did not do / limits
- **No check that frozen copies decode before a run starts or a level is edited.** Nothing refuses a run, or a level edit, whose copies would not decode. That is for M4/M5.
- **PLAT-07 is not proven.**
- **I did not run the application on Linux** outside the tests, and started no device or Android build.
- **The size each run carries:** the three frozen texts for a real Sidewinder run are about 49.8 KB today (sidewinder.json 31366 bytes + cell-types.json 15109 + app-texts.json 3277).
- **The data-at-start widget tests** open the data through `tester.runAsync`. The full `startApplication` chain with real data is proven by the Linux integration tests only.
- **`test/app_test.dart` calls the real `main()`.** It opens a database in the mocked temporary folder, and that open is not awaited or closed under fake async.

### Pinned items I changed
- **Hash v1 bytes and digest** in `run_hash_test.dart`.
- **The table "Fields of version 1"** in `database.md`.
- **The method list of `LocalDatabase`** in `immutability_test.dart`: added `levels`, `writeShippedContent`, `databaseEngine`.
- **Pinned SQL calls** in `immutability_test.dart`:
  - `open_local_database.dart`: the two reads of the file check;
  - `app_database.dart`: the version write at creation.
- **The kept file** `test/data/db/kept/closed_runs_v1.sqlite`.
- **`drift_schema_v1.json`**, re-dumped in a128d3e before closing.
- **Raw-SQL inserts in existing db tests,** for the new columns.

### Incidents
1. **Device test written into the main checkout.** I wrote `integration_test/durable_saving_test.dart` with a path missing the worktree part, so it went to `/home/arnaud/Code/universal-ccr-checklist/integration_test/`. I copied it into the worktree (`cmp` equal), deleted it from the main checkout, and the main checkout's `git status` is back to its starting state. Commit ff8c7f5's message names the file but does not contain it; it was added in 6e991fe.
2. **Two files copied to `/tmp` itself** (`/tmp/app_database.dart`, `/tmp/open_database_file_test.dart`) by a slip in one command. Both were removed at once.
3. **Hung test processes killed.** Two of my own `flutter test` runs of `start_up_data_test.dart` hung on fake async; I killed them by PID (982028, 982030).

### Changes needed in shared files
- **`tools/check.sh` and `pubspec.yaml`:** none. `provider`, `path_provider` and the `assets/checklists/` asset were already there.
- **`docs/step-7/decisions.md`:** the main session may copy `database.md` rows 31–35 and the seeding decisions into it, as D28 did.

### For the main session (not diving questions)
- **The plan and decisions A/B pull against each other.** The plan, "Order", says: "The file format of M2 is not frozen before the content sheets of every unit exist at least as drafts." But under decisions A/B every run row, and the kept file of v1, which is never rewritten, now holds format-version-1 text that `expectEveryClosedRunDecodes` decodes with the current decoder. A later change of the decoder (the other implementer's branch, or FORMAT.md work) that refuses those bytes fails that test at the merge, and would make testers' runs unreadable. I picked neither side.
- **My tests depend on the other implementer's fixtures.** They import `test/data/format/fixtures.dart` (indices such as `$.lists[3]` and `$.levels[4]`) and rely on the decoder accepting a `user` source without a reference. The content of the kept file also came from those fixtures as of this commit.

### Questions for Arnaud
none
