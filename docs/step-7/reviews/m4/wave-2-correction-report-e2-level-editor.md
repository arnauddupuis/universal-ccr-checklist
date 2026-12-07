## Task E, correction round 2 (M4 wave 2, D45 (d), (e), (g), (h)): the editor of the levels

All 7 corrections are done, in one commit, `c5d00e4`. `tools/check.sh` exits 0 on that commit with a clean tree. Nothing of the closed schema moved: schema version 2, `drift_schemas/`, the fingerprints, the two kept files and the form of the hash are as they were. `test/data/immutability_test.dart` is unchanged, because no method was added to `LocalDatabase`.

### `tools/check.sh`
I ran it on `c5d00e4` with a clean tree and `TMPDIR` set to my scratch folder. Log: `/tmp/claude-1000/s/255942815893/scratchpad/m4w2-e/check4.log`.
```
00:26 +2601 ~1: All tests passed!
test report: 95 suites, 1 skipped test(s), 1 allowed
coverage: 8102 of 8312 lines = 97.47% (minimum 85%), 84 files under lib/, 8 excluded
== integration tests on the Linux target
00:24 +4: All tests passed!
PASS
exit=0
```
- The Linux integration tests are part of `check.sh`, and they passed.
- `python3 -I tools/gate.py M4` prints `M4: 32 requirements, 12 not proven`. This is unchanged: no test of this round names a requirement.

### Commits and tree
- Started from `1ef1d38` (`1ef1d3846b4befb94eba40411bd6905e45f8d62e`).
- Ended on `c5d00e4` (`c5d00e41affef080569256ac7cb2b140ca09d916`).
- `git status --short`: empty.

### How the faults were run
- I made each fault in a copy of `c5d00e4` in `/tmp/claude-1000/s/255942815893/scratchpad/m4w2-e/proj`, one fault at a time.
- The script is `/tmp/claude-1000/s/255942815893/scratchpad/m4w2-e/my_faults2.py`. It runs `test/data`, `test/startup` and `test/rules`.
- Output: `my_faults2.out` in the same folder; logs in `mylogs/`.
- Every fault below exited 1 except R6-editor-no-scope-check (see correction 6).

### The corrections

**1. The editor is an interface that holds no layer (D45 (d)): done, `c5d00e4`.**
- `abstract interface class LevelEditor` has no field. `final class DatabaseLevelEditor implements LevelEditor` has a positional constructor `DatabaseLevelEditor(this._database, this._content)`, and both fields are private. A cast to `DatabaseLevelEditor` gives nothing either.
- `DiverData.levelEditor()` and `OpenedData.levelEditor` give the interface. `OpenedData.database` and `OpenedData.content` stay, for the code that is not a screen.
- `application_data_test.dart` no longer reads `levelEditor.database`. It now checks the editor at work instead: the editor is a `DatabaseLevelEditor`, it lists the levels of the opened content, and its edit is found in `opened.database`.
- The other tests that built `LevelEditor(database:, content:)` now build `DatabaseLevelEditor(db, content)`: `units_repository_test.dart`, `units_repository_shipped_test.dart` (twice) and `level_editor_test.dart`.
- **How a fake is built:** `test/data/repositories/level_editor_fake_test.dart` imports only `level_editor.dart` and `exact_decimal.dart`. It implements `LevelEditor` and builds each value with its const constructor:
  - `EditableLevel(stored: CellTypeLevel(id:, levelKey:, scope: LevelScope.type, cellTypeId:, quantity:, limit: BoundLevel(level: WarningLevel.warning, side: LimitSide.high, numberRaisesLevel:, value: ExactDecimal.parse(..), unit:), edited: true), shipped: ShippedLevelRow(levelKey:, scope:, cellTypeKey:, quantity:, limit:), edit: LevelEdit.applies)`;
  - the `PartLimitToday` values;
  - `DataChange`, `DiverRefusedException` and `DiverRowGoneException`.
  If one of these exports goes away, the fake test no longer compiles.
- **The wall:**
  - New test in `screens_reach_the_repositories_test.dart`, "the editor of the levels gives no layer to a screen…". It fails when `level_editor.dart` declares a public name typed `LocalDatabase` or `ShippedContent` (a field, a getter, a parameter or a return type), or exports `LocalDatabase`, `Refusal`, `RefusalException` or `ConstraintViolationException`.
  - Probes a and d are refused by the analysis, not by a fixture.
- **Faults:**
  - R1-public-database-getter (adds `LocalDatabase get database`): the new wall test fails.
  - R1-exports-refusal: the same test fails.
- **The reviewers' wall probes on `c5d00e4`:** I copied them into `proj/lib/ui/zzprobe/`. Output in `wall_probes_analyze_round2.txt` and `wall_probes_test_round2.txt`.
  - a and d: `flutter analyze` prints `error • The getter 'database' isn't defined for the type 'LevelEditor'`. That is 4 errors in `probe_a_editor_database.dart` (lines 6 to 8) and 1 in `probe_d_diverdata.dart` (line 6), so they do not compile.
  - b and c: the wall test fails with `Actual: ['lib/ui/zzprobe/probe_c_conditional.dart -> lib/data/db/local_database.dart', 'lib/ui/zzprobe/probe_b_package_dotdot.dart -> lib/data/db/local_database.dart']`.

**2. One refusal type (D45 (e)): done, `c5d00e4`.**
- Four new `DiverRefusal` values: `levelNotShipped`, `levelNotDecided`, `notWholeCount` and `numberNotStorable`.
- `diverRefusalOf` is still an exhaustive switch with no default. It now maps `Refusal.notShipped` to `levelNotShipped` and `Refusal.levelNotDecided` to `levelNotDecided`; `shownAlready` still maps to null.
- `level_editor.dart` no longer exports `Refusal` or `RefusalException`. It exports `DiverRefusal`, `DiverRefusedException`, `DiverRowGoneException` and `DiverRowKind`.
- What the editor throws:
  - a level that does not exist: `DiverRowGoneException(DiverRowKind.level, id)`, for all four calls that name a level;
  - not shipped, undecided limit or undecided cell type, a number that cannot be stored, a count that is not whole: `DiverRefusedException`, nothing written;
  - `ArgumentError` only for a shipped limit that is not a bound (a part or a tolerance), which the editor gives as not editable;
  - the write of the layer is wrapped in `withRowOf(level, …)` and `withDiverRefusals`.
- Tests in `level_editor_test.dart`: the old raw `RefusalException` and `StateError` expectations on editor calls now expect the typed exceptions. A new test sends `-1` and a 41-digit number: both give `numberNotStorable`, with the levels unchanged. `diver_refusal_test.dart` follows the new mapping.
- Faults (each fails the named tests):

  | Fault | What failed |
  |---|---|
  | R2-notShipped-raw | 2 editor tests |
  | R2-gone-stateerror | 3 editor tests |
  | R2-notDecided-raw | 3 editor tests |
  | R2-map-notShipped-null | `diver_refusal_test` |
  | R2-no-storable-check | the new refusal test |

**3. Change signal, exports, order (D45 (g)): done, `c5d00e4`.**
- `changes()` is `_database.changes().where((c) => c.areas.contains(DataArea.levels))`.
- New exports: `WarningLevel`, `LimitSide`, `ShippedLevelRow`, `DataArea` and `DataChange`.
- `levels()` is in the order of the shipped cell types file:
  - first the levels of each cell type, with the cell types in file order and each group in file order of the levels;
  - then the levels for every cell type;
  - then the levels whose cell type is undecided;
  - each level is placed by its shipped place.
- Tests:
  - **Change signal:** an edit, a `backToShipped` and a reseed are received; an `archiveUnit` is not.
  - **Order on the invented file:** the result is LV1, LV5, LV3, LV2, LV4. A later file then lists CT2 before CT1 and adds a new LV6 of CT2 first; LV6 gets the last database identifier, and the result is LV6, LV3, LV1, LV5, LV2, LV4. The order is also computed from the JSON and compared.
  - **Over the shipped files:** the same order check, in the new `level_editor_shipped_test.dart`.
- Faults:

  | Fault | What failed |
  |---|---|
  | R3-changes-unfiltered | signal test |
  | R3-order-by-id | order test |
  | R3-order-stored-place | order test |
  | R3-all-before-types | order test and shipped test |
  | R3-no-export-LimitSide | the fake and shipped tests no longer compile (`Undefined name 'LimitSide'`) |
  | R3-no-export-ShippedLevelRow | the fake test no longer compiles |

**4. A count that is not whole (D45 (g), D44 (m)): done, `c5d00e4`.**
- In `lib/rules/cell_age.dart`, the new public function is `bool isNotWholeCalendarCount(Quantity quantity, FormatUnit unit, ExactDecimal number) => ageQuantities.contains(quantity) && CalendarCount.of(number, unit) == null;`.
- The two places of the rules (about lines 322 and 803) now call it, then take `CalendarCount.of(number, unit)!`. There is no change of behaviour: these places only see age levels, after the unit check.
- The editor maps the shipped quantity and unit words to `Quantity` and `FormatUnit` and calls the same function. The editor writes no unit and no number.
- `rules.md`, rule 9 of R7, gains one sentence naming the function.
- **What the rules do with 12.0:** `wholeNumber` cuts the zero decimals, so 12.0 months is counted as 12 (`CalendarCount.of(12.0) == CalendarCount.of(12)`, asserted). The editor agrees and takes it.
- Tests:
  - 12.5 and 12.05 (months, LV2) and 3.5 (years, LV5) are refused with `notWholeCount`, and the levels are unchanged.
  - For 12, 12.0 and 12.00, editor and rules agree number by number: 12, 12.0 and 12.00 are taken, 12.5 is refused. A run then freezes 12.0.
  - 9.5 is taken on LV1, a level in millivolts.
- Faults:
  - R4-no-whole-check: the test fails.
  - R4-editor-own-test (the editor uses `scale > 0`): the test fails.
  - R4-rules-scale (the rules function changed): the editor test fails.

**5. The decided bound of the limit of a part (D45 (g), D44 (s)): done, `c5d00e4`.**
- `partLimitsOf(levelId)` returns null unless the shipped limit is a `PartLevel`. For a part it returns one `PartLimitToday` per limit of the part, in file order:
  - `PartBoundDecided(BoundLevel)`, built by `levelLimitOf` of the seeding;
  - `PartLimitNotDecided(question)`;
  - `PartLimitNotABound()` for a tolerance, no limit, or a hardware condition.
- Tests:
  - **Invented file:** the expected values are read from the fixture JSON. Then the number is left open, then the whole limit, then the limit becomes a tolerance.
  - **Shipped files** (`level_editor_shipped_test.dart`): for each level that names a part, the expected level, side, edge, number and unit are read from `assets/checklists/cell-types.json`. No number is typed; the test checks that at least one such level exists (LV9).
- Faults:
  - R5-part-null: invented and shipped tests fail.
  - R5-open-field-as-bound: the test fails.
  - R5-tolerance-decided: the test fails.

**6. A level whose cell type is undecided (D45 (h), D44 (l)): done, `c5d00e4`.**

The code:
- In the layer, `editLevel` refuses with `Refusal.levelNotDecided` when `shipped.scope == LevelScope.undecided`. The check comes after the checks of the limit form. No schema change.
- The editor refuses with `levelNotDecided`, and `editable` is false for such a level.
- In `editApplies`, the case `Undecided()` now gives `false`.

The docs:
- Decision 55 of `database.md` is rewritten; rows 69 to 73 are added, plus a section "The editor of the levels".
- `seeding.md` follows: its bullet on the place of an edit, the paragraph on `LevelEditor`, and decision 20.

Tests:
- In `level_editor_test.dart`, on a sheet where LV4 has a decided bound but an undecided cell type:
  - **Refused:** not editable; the editor and the layer refuse, nothing is written.
  - **An edit an earlier build took there:** I write it with raw SQL. It is set aside and shown with the diver's number, and a new run's copy is byte-equal to the copy without the edit.
  - **A run in progress whose copy holds that edit:** its copy is byte-equal after a reseed and a refused edit, it completes, and it still decodes 28.25.
  - **The next run** freezes the shipped level.
  - **The sheet later decides the cell type (CT1):** the edit stays set aside, the level becomes editable, and a new run freezes the shipped level. A new number is written at CT1 and applies. This is now written in `seeding.md`.
- The test in `run_starter_test.dart` that asserted the old rule ("applies while it is shipped for an undecided type") is rewritten to the new rule.
- The two kept files still verify every hash: the existing tests pass in `check.sh`.

Faults:

| Fault | What failed |
|---|---|
| R6-editApplies-undecided | the D45 (h) test |
| R6-layer-no-scope-check | the D45 (h) test and the `run_starter` test |
| R6-editable-ignores-scope | the D45 (h) test |
| R6-editor-no-scope-and-raw-layer | the D45 (h) test |
| R6-editor-no-scope-check | **none: it survives** |

R6-editor-no-scope-check survives on purpose. The layer refuses the same edit, and `withDiverRefusals` turns it into the same `DiverRefusal.levelNotDecided`. D45 (h) asks for both guards, so no test can tell them apart. With the editor check removed and the layer's refusal left raw, the D45 (h) test fails.

**7. Nothing that was right moved: done.**
- The wave 1 faults (`faults_writes.py` in my scratch folder, output in `wave1_faults_round2.out`):
  - F10 fails 2 editor tests, among them "a new edit of a level that the sheet moved to another cell type…";
  - F12 fails "the editor lists the levels shipped now…";
  - F5 fails "a tolerance is the same but the numbers only…".
- The editor's earlier tests all pass, adapted only to the typed exceptions and the constructor.
- **PROBE 1 of READS:**
  - Its adopted test, `units_repository_shipped_test.dart`, passes through `DatabaseLevelEditor`.
  - The reviewer's own probe file, with only its constructor adapted (`probes/reads_probe_round2_test.dart`), prints `PROBE 1 … PROBE 2 … PROBE 3 … All tests passed!` (output in `reads_probe_round2.txt`).

### Decisions taken
1. **`partLimitsOf` returns a list.** A part holds a list of limits. A limit with a hardware condition, a tolerance or no limit is `PartLimitNotABound`: none is shipped, and showing a bound without its condition would mislead.
2. **The levels for every cell type come after the cell types, then the undecided ones.** This follows the sections of map 4.2. A level is placed by its shipped place, with the database identifier as the last tie-break.
3. **`backToShipped` is not refused for a level whose cell type is undecided.** It drops an edit set aside, as map 4.2 says.
4. **`levels({including})` is gone from the interface.** `level(id)` covers it.
5. **`EditableLevel` gained `==`, `hashCode` and `toString`.** Fakes and tests can compare values.
6. **An edit that an earlier build made at an undecided place stays set aside forever.** It applies again only if the diver types a new number, which is written at the decided place, or goes back to the shipped value. This follows from D45 (h): the place it was made for is never a decided place.

### The API that the next waves use
`lib/data/repositories/level_editor.dart` (it imports nothing a screen must not see) exports:
- from the layer: `BoundLevel, CellTypeLevel, DataArea, DataChange, LevelLimit, LevelScope, LimitSide, PartLevel, ShippedLevelRow, ToleranceLevel, UndecidedLevel, WarningLevel`;
- from `diver_refusal.dart`: `DiverRefusal, DiverRefusedException, DiverRowGoneException, DiverRowKind`.

```dart
enum LevelEdit { notEdited, applies, setAside }

class EditableLevel {
  const EditableLevel({required this.stored, required this.shipped, required this.edit});
  final CellTypeLevel stored;
  final ShippedLevelRow? shipped;
  final LevelEdit edit;
  ExactDecimal? get diversNumber;   // null when notEdited or the stored limit is not a bound
  bool get editable;                // shipped != null && shipped.scope != LevelScope.undecided && shipped.limit is BoundLevel
  // ==, hashCode, toString
}

sealed class PartLimitToday { const PartLimitToday(); }
final class PartBoundDecided extends PartLimitToday { const PartBoundDecided(this.bound); final BoundLevel bound; }
final class PartLimitNotDecided extends PartLimitToday { const PartLimitNotDecided(this.question); final String question; }
final class PartLimitNotABound extends PartLimitToday { const PartLimitNotABound(); }

abstract interface class LevelEditor {
  Future<List<EditableLevel>> levels();
  Future<EditableLevel> level(int levelId);
  Future<ShippedLevelRow?> shippedOf(int levelId);
  Future<List<PartLimitToday>?> partLimitsOf(int levelId);
  Future<void> editNumber(int levelId, ExactDecimal number);
  Future<void> backToShipped(int levelId);
  Stream<DataChange> changes();
}

final class DatabaseLevelEditor implements LevelEditor {
  DatabaseLevelEditor(this._database, this._content);   // LocalDatabase, ShippedContent: private
}

// lib/rules/cell_age.dart (new, public)
bool isNotWholeCalendarCount(Quantity quantity, FormatUnit unit, ExactDecimal number);

// diver_refusal.dart
enum DiverRefusal { runInProgress, valuesPointToCell, recordedRuns, archivedUnit, secondInstalledCell,
  cellBeyondCount, removalBeforeInstallation, cellsOverlap, levelNotShipped, levelNotDecided,
  emptyName, textNotStorable, cellCountNotAllowed, optionNotOfModel, modelRetired, cellTypeNotOffered,
  notWholeCount, numberNotStorable }
```

`lib/startup/application_data.dart`: `DiverData.levelEditor()` is `Future<LevelEditor>`, and `OpenedData.levelEditor` is a `LevelEditor`.

What each call throws:

| Call | `DiverRowGoneException(level, id)` | `DiverRefusedException` | `ArgumentError` |
|---|---|---|---|
| `levels` | none | none | none |
| `level`, `shippedOf`, `partLimitsOf` | yes | none | none |
| `editNumber` | yes | `levelNotShipped`, `levelNotDecided`, `numberNotStorable`, `notWholeCount` | a shipped limit that is not a bound (`editable` is false) |
| `backToShipped` | yes | `levelNotShipped` | none |

The other repositories (`UnitsRepository`, `DiverSettingsRepository`) are as the first round reported them. The only change for them: `DiverRefusal` has four more values.

### Changes needed in files that are not mine
- `docs/step-7/rules.md` got one sentence (rule 9 of R7, naming `isNotWholeCalendarCount`), as the brief allows.
- **For wave 3:** `level_editor.dart` now exports `LimitSide` and `WarningLevel` of the layer, and `format_model.dart` has types of the same names. A screen file that imports both must use `show` or a prefix. `units_repository_test.dart` needed `show DatabaseLevelEditor` for this reason.

### What I did not do
- **No light read of runs and the other points D45 (l) keeps:** out of this round.
- **R11 is open:** the editor refuses only what cannot be stored or counted, and has no bound of the domain.
- **The race guards of the editor are untested on a real database:** a `RefusalException` or `StateError` raised by the layer after the editor's checks, through `withRowOf` and `withDiverRefusals`. No level row is ever deleted, and the editor gives the layer its own shipped row, so they cannot be reached. `withRowOf` and `withDiverRefusals` are tested on their own.
- **`UnitsRepository` and `DiverSettingsRepository` still keep public fields on their implementations.** A screen that casts `units()` to `DatabaseUnitsRepository` could read `.database`. D45 (d) names only the editor, so I left them; the main session may want the same treatment there.
- **Scratch clean-up:** the copy `proj/` has had its `build` and `.dart_tool` deleted. The scripts and outputs stay in `/tmp/claude-1000/s/255942815893/scratchpad/m4w2-e`: `my_faults2.py`, `my_faults2.out`, `wave1_faults_round2.out`, `wall_probes_*_round2.txt`, `reads_probe_round2.txt` and `check4.log`.

### Questions for Arnaud
None.
