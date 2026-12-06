## Review: M2, second wave, part B. Lens: start-up, the database file, repository, home screen, texts

### 1. What I reviewed
- **Commit:** 634a204, branch worktree-wf_de724a02-3f9-1, diff `d012ff8..634a204`.
- **Checkout:** /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m2w2b-start (detached).
- **Probes:** in a copy at /tmp/claude-1000/rv-m2w2b-start/copy, under `test/probe/*.dart`. Their outputs are under /tmp/claude-1000/rv-m2w2b-start/probes/.

### 2. Checks
- **`tools/check.sh`** in the review checkout ended with `00:29 +3: All tests passed!` / `PASS` / `EXIT 0`.
  - `test report: 50 suites, 1 skipped test(s), 1 allowed`.
  - `coverage: 5058 of 5114 lines = 98.90%`.
  - Device test on Linux: SQLite 3.54.1; 52 saves; median 7.54 ms, slowest 8.89 ms; closing 22.28 ms.
  - Log: /tmp/claude-1000/rv-m2w2b-start/check.log.
- **`git status --short`:** empty before check.sh, after it, and after all probes.
- **`python3 -I tools/gate.py M2`:** `M2: 16 requirements, 1 not proven` (PLAT-07).
- **The database of this machine** (/home/arnaud/.local/share/io.github.arnauddupuis.universalccrchecklist):
  - I listed it with times (`ls -laR --time-style=full-iso`) and took md5 sums before anything, after check.sh, and again after every probe. It was identical each time: `logs/app.log` 0e7cd63a…, `shared_preferences.json` 99914b93…, and no database file in it.
  - Nothing of the application is under ~/.cache, and ~/.local/share/flutter_tester does not exist.
  - No new `/tmp/app_test*` or `/tmp/*_test*` folder was left. The three `/tmp/start_up_data_test*` folders date from 01:14 to 01:20, before my run, and did not grow (remark R6).
- **How the tests give their folders** (read, and probed):
  - Every test passes temporary folders. Only `lib/main.dart` builds `ApplicationSupportDatabaseLocation`.
  - `test/startup/application_data_test.dart:95` calls that class only against a mocked channel that returns `/invented/...`, and opens nothing.
  - Both integration tests pass temporary folders, and check.sh also sets a temporary XDG_DATA_HOME.
  - Under `flutter test`, `PathProviderPlatform.instance` is `MethodChannelPathProvider` (probe), so the channel mock of `test/app_test.dart` is the one in effect.
  - `app_test`, run with a print added in my copy: the support folder holds only `logs/app.log` (INFO "Application started", then the expected WARNING about shared_preferences). No database file, no database log line, no leftover folder. **Observed, not explained:** the open never got past the fake-async waits. It did not open a database, as the author's report says it does, and it left nothing behind.
- **Not run: device.** `integration_test/durable_saving_test.dart` on Android goes to the device-tester. Three points to check there, none verified by me:
  - (a) `Directory.systemTemp` (line 203) is writable inside the app on Android;
  - (b) the compile options of package:sqlite3 on Android contain `_optionsOfThePackage`, a list seen on Linux only;
  - (c) `assets/checklists/` must be generated (check.sh) before the APK is built, or the test fails at stage shippedFiles.

### 3. Findings

**Must be corrected before the merge**
- None. No case changed the real database, no notice is weaker in a language, and in no case was the disclaimer replaced or delayed.

**Should be corrected, can come later**

1. **A sealed model is shown without the notice when its cell types or texts file is still a draft.** Before the gate of M2, and in any case before any sheet is sealed.
   - Where: `lib/ui/home/home_screen.dart:101` and `lib/data/repositories/catalogue_repository.dart:147` read only the model file's `sheetStatus`. `CellTypesFile` and `AppTextsFile` carry their own `sheetStatus`, which is ignored.
   - Proved by running: the invented shipped files already have `mini` sealed over a draft `cell-types.md` and `app-texts.md`. They decode, and the catalogue reports `mini sheet=SheetStatus.sealed`, so no notice is shown.
   - No exposure today: all three shipped files are draft. Once the Sidewinder sheet is sealed, its levels from a draft cell types sheet would show as validated.
   - Correction: compute "needs the notice" in the repository or the view model as "not (model, cell types and app texts all sealed)". Add a widget test with real `DatabaseApplicationData` for each of the three cases.

2. **A version 1 file whose schema is not the kept one is accepted. A SQLite file of another application at user_version 1 is changed, and the failure screen then says "Nothing was deleted or changed".** Before the gate of M2.
   - Proved by running, through `DatabaseApplicationData`:
     - Kept schema with `answer_values` dropped: `OPENED inserted=0`. No failure screen, no error logged. In rollback-journal mode the file bytes changed, since the journal mode was set to WAL. The diver would meet the failure only at the first save of a value, during a run.
     - Another application's file (`CREATE TABLE t(x)`, `user_version=1`, rollback mode): `FAILED ApplicationDataException(seeding, DatabaseFailureException)`, and the file sha256 changed (09a15fe0… → bde7c14c…). Yet `dataFailureText` (`lib/l10n/app_en.arb:59`, and the same in the four other languages) says "Nothing was deleted or changed".
   - Correction:
     - In `checkTheFile` (`lib/data/db/open_local_database.dart:67`), before the pragmas, compare `sqlite_master` (type, name, sql) with the schema of `currentSchemaVersion`. Use a constant generated from `drift_schemas/app_database/drift_schema_v1.json`, or an in-memory database created by the schema. Refuse with a new problem, `schemaNotKept`.
     - Either change the text to "Nothing was deleted" or keep it true. Add these two cases to `application_data_test.dart`.

3. **A locked database and a read-only folder are reported as "not a database".** Before the gate of M2.
   - Where: `open_local_database.dart:80` catches every `SqliteException`.
   - Proved by running:
     - `BEGIN EXCLUSIVE` held by another connection → `DatabaseFileRefusedException(notADatabase)`.
     - A WAL file in a folder set to mode 555 → `notADatabase`.
     - Both left the bytes unchanged. After the lock was released, a new start opened (`restart: OPENED`).
   - The log line has `stage=database error=DatabaseFileRefusedException` and no `problem`, so a busy file reads as a refused file.
   - Correction: map only SQLITE_NOTADB and SQLITE_CORRUPT to `notADatabase`; rethrow BUSY, LOCKED and CANTOPEN as `DatabaseFailureException`. Log `problem` as a `LogField.kind` (an enum, which D7 allows).

4. **The home screen reads the database once and never listens to it.** Before M4.
   - Where: `lib/ui/home/home_view_model.dart:47-50` reads a `Future` once. The plan, "Technical choices", says: "The database is the state; screens listen to it."
   - Harmless in M2 (read only). It breaks in M4, when units and level edits change what the home screen shows.
   - Correction: a `Stream` (drift `watch`) from `CatalogueRepository`, listened to by the view model.

5. **No test shows the real shipped content on the home screen.** Before the gate of M2.
   - Every guideline test and 200% test uses the invented `FixedCatalogue` (`test/support/app_fixtures.dart`). `start_up_data_test.dart` asserts two invented names and never the notice.
   - Proved by running: the real assets give `sidewinder sheet=draft`, `sidewinder.L1 title=Undecided(sidewinder.Q2)`.
   - Correction: one widget test on the decoded real `assets/checklists/` that checks the notice, "Title not decided yet", no "? (Q" and no "null" in any `Text`, at 200%, in the four themes.

6. **The draft notice has two sources.** Before the gate of M2.
   - The ARB key `homeDraftNotice` duplicates TX8 of the shipped `app-texts.json`, and no test ties them together (`grep -rn TX8 test lib` finds nothing).
   - Correction: read TX8 from `content.appTexts`, or pin the English ARB text equal to TX8 of the shipped file in a test.

**Remarks**
- R1. **The disclaimer and the data.**
  - Proved by running `startApplication` with a location that throws, and with one that takes 30 s:
    - first frame: the disclaimer only;
    - the failure view is built offstage, not hit-testable, and never visible before "Accept";
    - after "Accept": the failure view, or the loading text when the data is slow.
  - Read: the `Offstage` + `TickerMode` structure of `DisclaimerGate` keeps it that way.
  - A hot rollback journal and an unreplayed WAL left nothing lost (proved): the rolled-back table was absent, `runs=3` was kept, the WAL marker row survived.
  - The decoder refused a shipped file at the first start and at a later one (proved): no file created at first, the bytes unchanged later. A file that is not a database, a text file, an unknown version (WAL and rollback) and a foreign file at version 0 were all refused with the bytes unchanged.
  - The logs hold the stage, the error type and stack frames only: a grep for the typed text and for SQL found none (proved).
- R2. An empty (0-byte) file is opened and the schema is created in it (proved). This is documented in `checkTheFile` and loses nothing.
- R3. A build that ships the cell types and texts files but no model file shows "No checklist is installed." and retires every shipped model (proved, `no model file` probe). Seeding is the other reviewer's lens; noted here because the home screen then reads as "ships nothing".
- R4. **Translations, back to English.**
  - FR "Draft, not validated: do not use it for a dive" (equal). ES equal.
  - DE "Draft, not approved/released (freigegeben): do not use for a dive". PL "Working draft, not approved: do not use it for diving".
  - These are differences of meaning in the word "validated", and none is weaker.
  - The other new texts are equal in meaning. Every sentence starts with a capital.
  - FR uses a plain space before ":" (the French typographic rule wants a non-breaking space) and ’, where the older FR key uses '.
  - The DE, ES and PL descriptions dropped "to be reviewed by independent agents", which the older keys carry.
  - All new keys are marked "Draft, not validated by Arnaud".
- R5. The failure screen tells the diver no next step (restart the application; use the manufacturer's paper checklist). Recommend adding one, as a draft text.
- R6. The leftover `/tmp/start_up_data_test{AKAESZ,DUSJTK,RMTNYO}` folders (01:14 to 01:20, before this run) are from the author's killed runs and hold a database. They are not produced by the final commit.
- R7. PLAT-21 (the draft notice) is an M4 requirement in `docs/step-7/gates.md:51`. The home screen test proves it now but does not name it. Naming it when the test covers real data (finding 5) would be accurate.
- R8. The comments in `test/app_test.dart` and in the author's report say that `main()` opens a database. My run shows it does not get that far, so that test proves nothing about the data at start.

### 4. Requirements without a test; gaps of the trace
- M2: PLAT-07 is not proven (`gate.py`).
- In my lens, the home-screen tests that name no requirement use invented data only (finding 5).
- Requirements-trace section 4: no open gap touches the start-up or the home screen.

### 5. What I did not review
- Seeding, frozen copies, the hash, the closing of schema v1 and the kept file (the other two reviewers).
- `durable_saving_test` on Android (not run: device).
- The time that decoding the shipped files takes on the UI isolate (not measured).

### 6. Questions for Arnaud
None.
