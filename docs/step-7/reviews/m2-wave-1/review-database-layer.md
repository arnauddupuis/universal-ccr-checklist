## 1. What I reviewed
- Commit 4f60c44 on branch worktree-wf_99638254-8b2-1, which adds two commits (2e345e8 and 4f60c44) on top of main at 411b95f. I read the whole diff with `git diff 411b95f 4f60c44`.
- Checkout: /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m2w1-db-b (detached at 4f60c445876ed4243886372211b3134a64edf68d).
- I followed the lens I was given: the Dart layer, its tests, and the shared files. I read the brief in tools/workflows/m2-data-layer-wave-1.js (COMMON and TASK_DB). I also read the author's report at /tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/63c04285-a8f0-4056-97cf-34125324bddc/scratchpad/wave1-report-1.md.
- All my experiments ran in /tmp/claude-1000/review-m2w1-db-b/: two throwaway test files (edges_test.dart, proof_test.dart) and a scratch copy (copy/) used for the mutation runs. The copy was made with `tar`, without .git and build.

## 2. Checks
- **`git status --short` before:** empty.
- **Packages:** `flutter pub get --enforce-lockfile` printed "Got dependencies!" and exited 0.
- **Code generation in my checkout:** `dart run build_runner build` exited 0 ("Built with build_runner/aot in 38s; wrote 148 outputs"). `dart run drift_dev schema generate drift_schemas/app_database/ test/data/db/generated/` printed "Wrote 2 files" and exited 0.
- **The author's database tests:** `flutter test test/data/db test/data/immutability_test.dart test/data/migration_test.dart` printed "+51: All tests passed!" and exited 0.
- **`python3 -I tools/gate.py M2`:** exited 1 with "16 requirements, 9 not proven". The proven ones are DATA-05, MOD-01a, MOD-01b, MOD-02a, MOD-02b, CELL-21 and CHK-37. This failure is expected after wave 1.
- **Throwaway tests:**
  - edges_test.dart: +4, all passed.
  - proof_test.dart: +2, all passed. Against the copy without transactions, its rollback test fails, as intended.
- **Mutation runs in the copy:** given under each finding below.
- **Not run:**
  - `tools/check.sh`: another reviewer runs it.
  - The Linux integration target.
  - Any Android build or device. The device timing (`integration_test/durable_saving_test.dart`) is wave 2. It goes to the device-tester.
- **`git status --short` after:** empty. Ignored files are left in the checkout by the allowed generation commands and by the test runs: lib/data/db/app_database.g.dart, test/data/db/generated/, build/ (including build/native_assets/linux/libsqlite3.so) and .dart_tool/.

## 3. Findings

### Must be corrected before the merge

**M1. A database error on a run in progress can be reported as `ClosedRunException`.** Proved.
- Where: lib/data/db/drift_local_database.dart:35, `if ('$e'.contains(closedRunMarker)) throw ClosedRunException(e);`.
- The text of a drift error includes the parameters of the statement. So any refused write whose values contain the marker text is classified as a closed run.
- Evidence: on a run in progress, `saveValue(runId,'R1','v', subject: CellSubject(999), text: 'closed run is immutable')` failed on the foreign key. It surfaced as `ClosedRunException` (proof_test.dart: "in-progress FK error surfaced as ClosedRunException").
- Why it matters: a later screen would tell the diver that the run is closed when it is not.
- Correction: classify on the SQLite error itself. Use the result code (SQLITE_CONSTRAINT_TRIGGER, 1811) and a message that starts with the marker, never the whole `toString()`. Add this case as a test.

**M2. Errors leave the interface as drift types.** Proved.
- What I saw:
  - The foreign-key failure surfaces as `DriftRemoteException: SqliteException(787)`.
  - A second run in progress also surfaces as `DriftRemoteException`.
  - `ClosedRunException.cause` is a `DriftRemoteException` (edges_test.dart).
- Where: lib/data/db/local_database.dart:184-193, and the doc comment at :915, "Throws if another run is in progress", which names no type.
- Why it matters: the brief asked for an interface of ours, with nothing outside lib/data/db importing drift. A repository cannot tell "a run is already in progress" from any other failure without importing drift. The author's own report says so.
- The tests do not see this because they use `throwsA(anything)`, at local_database_test.dart:81, 152, 173, 185, 260, 324, 480 and 622.
- Correction:
  - Map the errors in `_write` to exceptions of local_database.dart, for example `RunAlreadyInProgressException` and `ConstraintViolation(kind)`.
  - Document on each method what it throws.
  - Replace `throwsA(anything)` with those types.

**M3. Nothing tests "one transaction per field change".** Proved.
- What the brief asked: the plan's "Saving" row says "One transaction per field change", and the brief repeats it at point 5.
- Evidence:
  - In the copy, I replaced `return await _db.transaction(write);` with `return await write();`. All 51 database tests still passed.
  - The code itself rolls back correctly. My throwaway test calls `saveValue` on a new step with `CellSubject(999)` and a clock that moves. It finds no answer row and an unchanged `lastChangedAt`. It passes on the commit and fails on the copy without transactions ("Expected: empty, Actual: [Instance of 'AnswerRow']").
- Correction: add that test. Also add the same check for an error after `_touch` in `recordWarning`.

**M4. MOD-01a and MOD-02b are named but not proven, and the interface cannot read what they are about.** Proved for MOD-02b.
- MOD-01a ("A CCR model is a type of rebreather (Sidewinder, JJ, etc.)."):
  - Where: local_database_test.dart:54-86.
  - The test never reads a model back. `LocalDatabase` has `addModel` but no `model(id)`, no list of models, and no definitions of a model.
- MOD-02b ("Its O2 cells and its checklist history belong to it."):
  - Where: local_database_test.dart:129-145. The seed has only one unit.
  - Mutation: in the copy, `cellsOf` with its unit filter removed (`c.unitId.isNotNull()`). All 51 tests passed.
  - "Its checklist history" is checked only as `run.unitId`. There is no method that lists the runs of a unit.
- Correction:
  - Add the readers that the plan's "Data model" implies: a model with its cell counts and options, units, definitions of a model, runs of a unit, and cell types.
  - Prove MOD-02b with two units: the cells and runs of unit B are not returned for unit A.
  - The list of methods pinned by immutability_test.dart:486-516 must be updated with them.

**M5. CELL-21 does not prove "per battery of the unit".** Proved.
- Where: local_database_test.dart:485-534, and schema.drift:332-335.
- Mutation: in the copy, `WHERE (unit_id = :unit_id OR 1) AND battery_name = :battery_name`. All tests passed, because only one unit exists.
- The "oldest first" order is only half tested. All the runs have the same date and time, so the order falls back to `run_id`. Reversing the order is caught; ordering by `run_id` instead of the date is not.
- Correction: add a second unit with a battery of the same name, and runs on different dates entered out of order.

**M6. migration_test.dart counts for CHK-37 without quoting its sentence.**
- Where: test/data/migration_test.dart:308. The title is `'CHK-14 CHK-37 a version 1 database ...'`.
- The file's header quotes the plan ("Upgrades"), not REQUIREMENTS.md. Yet `gate.py` lists the file as a proof of CHK-37.
- The rule is in gates.md, item 2: "beside the sentence of REQUIREMENTS.md that the test quotes".
- Correction: quote L175 and L173 beside the numbers, as immutability_test.dart:4-7 does. Otherwise remove the numbers from this title.

### Should be corrected, can be in the second wave

**S1. `last_changed_at` is tested for one write method only.** Proved.
- database.md:72 says every write method "also writes `last_changed_at`", and default P29 counts the 6 hours from it.
- Mutation: removing `_touch` from `saveValue` and from `recordWarning` left all tests green. local_database_test.dart:700-710 covers `saveStepState` only.
- Correction: loop the test over every write method.

**S2. The durability test proves the commit, not the durability of the write.**
- Where: local_database_test.dart:676-698.
- It writes, calls `close()`, then reopens in the same process. A clean `close()` also checkpoints the WAL.
- Correction: read the values from a second, independent raw connection before closing, or kill the background isolate without `close()` and then reopen. The power-loss half stays with `synchronous = 2`, which is asserted separately at :27, and with the device test.

**S3. `journal_mode = WAL` is never confirmed when the connection opens.**
- Where: open_local_database.dart:52.
- SQLite answers a refused WAL with the old mode, not with an error. The value is only checked by tests on this machine.
- Correction: in `configureConnection`, read the result of the pragma and throw unless it is `wal`. Also read back `synchronous = 2`.

**S4. The "no bypass" test is weaker than its title.** Proved.
- Where: immutability_test.dart:438-523.
  - Every hit in open_local_database.dart is dropped (:458).
  - Only single-quoted `execute('…')` calls are listed (:464).
  - `customSelect`, `customUpdate` and `customInsert` are not forbidden.
- Mutation: adding `..execute("PRAGMA foreign_keys = OFF;")` to `configureConnection` left that test green. The read-back tests at local_database_test.dart:14-43 did catch it, so the protection as a whole held.
- A second hole: the scan in schema_test.dart:249-260 forbids only `package:drift` and `package:sqlite3`. Code outside lib/data/db can import `data/db/app_database.dart` or `drift_local_database.dart` and reach `customStatement`.
- Correction:
  - Parse every `execute(` call, whatever its quotes.
  - Forbid imports of lib/data/db files other than local_database.dart, open_local_database.dart and manufacture_date.dart from outside lib/data/db.

**S5. The temporary-folder test asserts nothing about the folder.**
- Where: local_database_test.dart:45-50. It checks only `journalMode`.
- Correction: assert `sqlite3.tempDirectory == temp.path` from the test. I observed that value directly.
- Facts for the doc comment at open_local_database.dart:20-22:
  - `tempDirectory` is a process-wide C global, so the last opener wins.
  - The bundled build has `TEMP_STORE=2`, observed in `PRAGMA compile_options`, so temporary data stays in memory by default.
  - The comment's reason, "on Android the system default is not reachable", therefore overstates what the parameter does.

**S6. The value types are not deeply immutable, and most have no equality.**
- `NewModel.cellCounts`, `NewModel.hardwareOptions`, `NewUnit.hardwareOptions` and `UnitRow.hardwareOptions` are mutable `Set`s inside `@immutable` classes. drift_local_database.dart:118 returns a mutable set literal.
- Only `CellTypeLevel` and the subjects define `==`.
- Correction: use `Set.unmodifiable`, and add value equality where repositories will compare rows. No `double` exists anywhere in lib/data/db; I checked with grep.

**S7. The generator configuration and check.sh use different folders.**
- build.yaml:166 sets `test_dir: test/data/db/drift/`, while check.sh:97-98 and .gitignore use `test/data/db/generated/`.
- `drift_dev make-migrations` would write into the folder that git does not ignore.
- Correction: point `test_dir` at `generated/`, or remove it.

### Remarks

**R1. The new step in tools/check.sh (lines 86-98) is sound.** It is a change to a check: the brief allowed only regeneration, and the author asks for a decision (his item 10b). My verdict is to keep it.
- It runs after "packages, exactly the versions of pubspec.lock", and the existing steps are neither reordered nor weakened.
- A stale generated file is rewritten. Proved: in the copy, I edited app_database.g.dart and `build_runner build` restored the original sha256. `--delete-conflicting-outputs` is listed among the removed options of build_runner 2.17.1.
- A schema change without a new version fails the comparison. Proved: a changed CHECK and a changed trigger body (schema.drift:242) each gave DIFFERS. A comment-only change gave SAME. My first "SAME" for a trigger edit had touched the comment on line 232, not a trigger.
- An empty dump leaves the glob unexpanded, so `cmp` fails, as it should.
- The step writes only ignored files: build/, the generated .g.dart and test/data/db/generated/.

**R2. The coverage exclusion hides only generated files today, but its pattern is wider than .gitignore.**
- `^lib/data/db/.*\.g\.dart$` is recursive, while .gitignore ignores only `/lib/data/db/*.g.dart`. A hand-written `lib/data/db/sub/x.g.dart` would be committed and hidden from coverage.
- Suggest `^lib/data/db/[^/]*\.g\.dart$`.
- No `coverage:ignore` and no `// ignore` comment appears in lib/data/db sources (grep).

**R3. The tests on this machine use the bundled SQLite, not the system one.**
- package:sqlite3 3.9.2 uses build hooks: it "bundles SQLite with your application" (README:8-9). The prebuilt binaries come from GitHub releases and are checked against sha256 values in the package (doc/hook.md, "Default binaries").
- In `flutter test` I observed 3.54.1 with `OMIT_DEPRECATED` and `TEMP_STORE=2`, from .dart_tool/hooks_runner/shared/sqlite3/build/download-*/libsqlite3.so. The system's `sqlite3 --version` is 3.50.2. So the tests run the shipped source.
- I proved this only for `flutter test` on Linux. The Linux integration target and Android were not run.
- STRICT works on the 3.54.1 Linux binary (schema_test passes). storage.md section 1 records the same 3.54.1 source id read from a probe APK's arm64 library.
- Consequence: the first build on a machine needs network to download the binary.
- What the main session must verify with one debug build:
  1. `unzip -l` of the APK lists `lib/<abi>/libsqlite3.so` for each ABI.
  2. On the device, `select sqlite_version()` returns 3.54.1 and `PRAGMA compile_options` contains OMIT_DEPRECATED, which shows the bundled library, not Android's.
  3. The STRICT schema is created there.
  4. `connectionSettings()` returns wal, 2, true, true.

**R4. Not using drift_flutter is a supported way to open the database.**
- drift_flutter 0.3.1 does the same thing: it sets `sqlite3.tempDirectory` in the main isolate, then calls `NativeDatabase.createBackgroundConnection` (drift_flutter lib/src/native.dart:56-70, 130-136). drift's native.dart:150-156 says only that Dart globals are not shared across isolates; `tempDirectory` is a C global.
- What is lost:
  - the default path via `getApplicationDocumentsDirectory`;
  - the automatic `getTemporaryDirectory`;
  - `shareAcrossIsolates` through IsolateNameServer;
  - the web target.
- The author's reason, "avoids the end-of-life sqlite3_flutter_libs", is inaccurate. drift_flutter depends on 0.6.0+eol, which "no longer does anything" (its README; storage.md:103).
- storage.md section 1 recommended drift_flutter, so the main session should record this as a decision.

**R5. Values are exact, and overflow is refused.** Proved.
- Kept exactly, scale included: 0, 0.00, -5.5, 1.50, the int64 bounds, 922337203685477580.7, and scales 21 and 100.
- Refused with `ArgumentError` and nothing written: 2^63, -2^63-1, 922337203685477580.8 and 99999999999999999999.0.
- "-0.00" comes back as "0.00". `ExactDecimal.parse('-0.00')` already prints "0.00", so this belongs to lib/core/numbers, not to this diff.
- No upper bound on the scale is stored. D21 enforces decimals at input.

**R6. Two writes started without awaiting are safe.** Proved: 150 concurrent `saveValue`/`saveStepState` calls on one step gave no error, 51 values, 1 answer, and the last value won.

**R7. Other remarks.**
- The quoted sentences match REQUIREMENTS.md L58, L66, L67, L134, L173 and L175, apart from the dropped `**` markup.
- `startRun` does not check that `definitionJson` is the definition `definitionId` points to.
- `NewRun.cellTypesJson` is optional.
- Both belong to the schema reviewer and to wave 2.

## 4. Requirements without a test, and gaps of the trace
- **Not named by any test:** PLAT-07 and DATA-04 are not in this task's brief. MOD-03 to MOD-05 and FIELD-01, -02, -03 and -08 belong to the format task.
- **Named but not proven by this task's tests:** MOD-01a and MOD-02b (M4), CELL-21 "of the unit" (M5), and CHK-37 in migration_test.dart (M6, no quote).
- **Gaps of requirements-trace.md section 4 that touch this layer:**
  - G10 is answered: L173, "An aborted checklist is kept in the history and is immutable like a completed one."
  - G21 is answered: L135, "When a cell has no manufacture date, the warning from the manufacture date cannot be shown". The column is nullable.
  - G33 is answered by D21, a decision of the main session.
  - G16 and G20 are open. Which date governs a past checklist, and R2 (the installation date of a cell created on demand), are on Arnaud's list. The layer leaves the installation date empty and does not fill it, as the brief asked.

## 5. What I did not review
- The triggers and the schema against the data model, which belong to the other reviewer.
- docs/step-7/database.md beyond the lines quoted above.
- The plan's sections "What still waits", "Three gates", "Upgrades" and "Open", in detail.
- `tools/check.sh` as a whole run, the format and analysis results, coverage numbers, the Linux integration target, and any Android or iOS build or device.

## 6. Questions for Arnaud
None.