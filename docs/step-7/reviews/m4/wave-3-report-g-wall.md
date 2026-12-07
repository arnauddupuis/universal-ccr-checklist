## Wall round of task G (M4, wave 3)

The wall test now reads the sources with the analyzer package and refuses every probe and fault of the three reviews. `tools/check.sh` exits 0 on the last commit, with a clean tree. I wrote no screen, route or text.

### `tools/check.sh`
On the last commit 32381a8 (the run is on the tree that was then committed unchanged):
```
00:24 +4: .../integration_test/durable_saving_test.dart: (tearDownAll)
00:24 +4: All tests passed!
PASS
```
- **Exit code:** 0.
- **Integration tests:** they ran on the Linux target inside `check.sh`.
- **Time of the new test:** its 43 tests take 31.5 s inside the full parallel `check.sh` run (24.1 s on the first run), from `build/test-report.json`. Alone (`flutter test` on that file) the suite takes 16 to 17 s, about 11 s of which is resolving the first screen against Flutter.
- **What I chose for that time:** only the screen files and the fixtures are resolved. The files a screen may import are read through the element model only (`getLibraryByUri`). The editLevel/resetLevel check only parses the files. I judged this acceptable.
- **`python3 -I tools/gate.py M4`:** `M4: 32 requirements, 11 not proven`, unchanged. The test names no requirement: it proves decisions only.

### Worktree and commits
- **Worktree:** /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_725792d9-b37-1
- **Branch:** worktree-wf_725792d9-b37-1
- **Started from:** e6f6aaa
- **a92ebc7:** the wall test rewritten with the analyzer, its fixtures, and the analyzer dev dependency.
- **32381a8:** the paragraph of database.md, and every fixture must sit where the lib check would read it.
- **`git status --short`:** empty.

### 1. The analyzer as a direct dev dependency: done (a92ebc7)
- **pubspec.yaml:** added `analyzer: 14.7.0` under `dev_dependencies`, with a 3-line comment. 14.7.0 is the version already locked through drift_dev.
- **pubspec.lock:** one line changed. For `analyzer`, `dependency: transitive` became `dependency: "direct dev"`. The version and sha256 did not change, and no other package moved.
- **Check:** `check.sh`'s step `flutter pub get --enforce-lockfile` leaves pubspec.lock unchanged, and `check.sh` passes.

### 2. What the test holds: done (a92ebc7, 32381a8)
The analysis code is in `test/data/repositories/wall.dart`. The test is `screens_reach_the_repositories_test.dart`, and the fixtures are in `screens_reach_the_repositories_fixtures.dart`. The fixtures are given to the analyzer in memory, never written to disk, and the test checks that none of them replaces a file of lib/.

**Under lib/ui, lib/navigation and lib/widgets**, the test refuses:
- **Directives:**
  - an import, export or part whose address the analyzer resolves to lib/data/db, whatever the form: comment inside, adjacent literals, %64, not at the start of its line, `package:` with `..`, every conditional address, deferred;
  - an import of lib/startup/start_up.dart;
  - an address the analyzer cannot read.
- **Names and static types:** any name of, or any expression, variable, parameter, field, return, typedef or written type whose static type is or contains one of the refused classes. "Contains" covers type arguments, record fields, function types, alias arguments and subtypes. The refused classes are:
  - LocalDatabase, ShippedContent, OpenedData and DatabaseApplicationData;
  - the implementations listed in D48 (a);
  - RunStarter and RunCloser are not refused.
- **Dynamic calls:** any call on a receiver of type `dynamic`: method, property, prefixed identifier, index, operator, compound assignment, for-in, spread. Also a call of a value of type `dynamic` or `Function`. This is checked inside the test only; analysis_options.yaml is untouched.

**For the files a screen may import** (every file of lib/data/repositories, a new one included, and lib/startup/application_data.dart):
- **Exports:** each file's export namespace is read, which follows every export to its end, whether with `show`, `hide`, nothing, or a `package:` address. The test refuses any declaration of lib/data/db that is not in the value-type list of database.md.
- **Public names:** it also refuses any public name whose type is or contains LocalDatabase or ShippedContent: fields, getters, setters, methods, top-level functions and variables, typedefs, extension members, and a class that is a subtype of either. Constructor parameters count too, except one that sets a private field (`required this._database`).

**Kept from before:** outside lib/data/db, only level_editor.dart calls or tears off editLevel or resetLevel. This is now read from the parsed code (identifiers and `#symbols`, not comments).

**Also kept:** the implementations keep the layer in a private field that the analyzer sees, and LevelEditor is an `abstract interface class`.

**lib/:** the real screens and exposed files have no finding, and nothing in lib/ needed correcting apart from the exemption below.

**Point not corrected (see `stopped_on`):** `OpenedData.database`, `.content` and the two constructor parameters that set them would be refused. They cannot be made private: test/startup and integration_test read them, and the design is D48 (a). The test exempts exactly these 4 names, and a test runs without the exemption and checks it finds exactly those 4.

### 3. The probes, and five new ways around
"Analysis" means the analyzer gives errors or warnings for the file, which `flutter analyze` refuses.

| Fixture | Refused by the test | Refused by the analysis |
|---|---|---|
| a (`LevelEditor.database`) | no | yes (undefined_instance_member_read) |
| b (package path with `..`) | importsLayer, names, typed | no |
| c (conditional import) | importsLayer | no |
| d (`editor.database` from DiverData) | no | yes |
| e (cast to an implementation) | names, typed | yes |
| f (`open()` of the application data) | names, typed (OpenedData, LocalDatabase) | no |
| g (the other casts) | names, typed | yes |
| h (comment inside the directive) | importsLayer, names, typed | no |
| i (two literals side by side) | importsLayer, names, typed | no |
| j (percent sign in the path) | importsLayer, names, typed | no |
| k (deferred import) | importsLayer, names, typed | yes (type_annotation_deferred_class) |
| l (export chain) | screen: names, typed; zzwall_l_chain: exportsLayer | no |
| m (directive not at the start of its line) | importsLayer, names, typed | no |
| editor cast (S1) | names, typed | yes |
| cf1 (export with no `show`) | exportsLayer (all non-value declarations) | no |
| cf2, in a copy of units_repository.dart | givesLayer `DatabaseUnitsRepository.database` | no |
| cf3, typedef, in a copy | givesLayer `.database` and `Layer` | no |
| cf4 (export through `package:`) | exportsLayer | no |
| cf5 (screen names OpenedData) | names, typed | no |
| cf6 (new file with a public field) | givesLayer | no |
| cf7, record, in a copy | givesLayer `.pair` | no |
| r1 (call through `dynamic`) | dynamicCall | no |
| r2 (through start_up.dart) | importsStartUp, typed (DatabaseApplicationData, OpenedData, LocalDatabase, ShippedContent) | no |
| r3 (`units._database` through `dynamic`) | dynamicCall | no |
| The old test's directives, allowed files and exports | each as before | no |

Probes h to m were taken from their files under rc-m4w2-e-units. The editor cast and r1 to r3 came from rl-m4w2. cf1 to cf7 were rebuilt from `wall_faults.py`.

**The five new ways** (n1 to n5), plus n6 and n7:
- **n1:** a typedef of an implementation in a repository file, used by a screen. The screen is refused: typed DatabaseUnitsRepository.
- **n2:** a repository exposes `Object get handle`, and a screen casts it to drift's `GeneratedDatabase`. The screen is refused: an import of `package:drift` and the drift type. The repository side does not see `Object`: this is a remaining gap, written in database.md.
- **n3:** an extension in a repository file returns LocalDatabase. Refused on both sides.
- **n4:** a callback hands out LocalDatabase (`run(Future<void> Function(LocalDatabase))`). Refused on both sides.
- **n5:** a screen holds a file of lib/data/db as a `part`. Refused: importsLayer.
- **n6:** a call through a `Function` value is refused as dynamicCall, and `#editLevel` is caught by the level-writer check.
- **n7:** a subtype of LocalDatabase is refused on both sides.

**Faults:** I made 30 faults, each in the copy of the project in my scratch folder (full output in /tmp/claude-1000/s/825097398976/scratchpad/m4w3-g-wall/faults.out; the script is faults.py there). Every fault makes at least one test fail. Some examples:
- Configurations dropped: c and old-directives fail.
- The lib/data/db check disabled: b, c, h, i, j, k, m, n5, n7 and old-directives fail.
- The start_up.dart check disabled: r2 fails.
- The drift check disabled: n2 fails.
- Part directives skipped: n5 fails.
- Type arguments, records or function types not followed: old-gives, cf7, or n4 fail.
- Supertypes not checked: n7 fails.
- Names not checked: 12 fixtures fail.
- Dynamic calls not checked: r1, r3 and n6 fail.
- Calls of `Function` values not checked: n6 fails.
- Exports not checked: cf1, cf4, l, old-gives and old-kept fail.
- Getters skipped: cf2, cf3, cf7, n3, old-gives and the lib check fail.
- Methods skipped: n4 fails.
- Extensions skipped: n3 fails.
- Typedefs skipped: cf3 fails.
- Exemption removed: the lib check fails.
- Private field formals read as public: lib and 6 fixtures fail.
- Comments read: old-allowed fails.
- Symbols skipped, or comments read by the level check: the level test fails.
- Screen folders reduced to lib/ui: editor-cast, g and old-directives fail. Before 32381a8 this fault passed, which is why that commit makes each fixture sit where the lib check would read it.
- application_data.dart dropped from the exposed files: the lib check fails.
- Code faults in lib/ (public getter, a layer import with a comment and two literals in home_view_model, a cast through `dynamic`, a new export-all file, a public LocalDatabase getter on DatabaseApplicationData): each makes the lib check fail.

### 4. database.md: done (32381a8)
- The paragraph "A screen imports the repositories, never the layer" now says what the test holds, names the exemption, and lists what it does not see: an `Object`-typed handle on the repository side, and dynamic calls outside the screens.
- It no longer lists as kept anything that is now closed.
- The "Tests" line that described the old regex was updated.

### Decisions taken
- Screens may also not import or hold types of `package:drift` or `package:sqlite3`. This closes n2, and no screen does it today.
- All 9 refused classes are refused by name and by static type. Their subtypes are refused too.
- Dynamic calls are refused strictly, `==` and `toString` included. The only exceptions are `&&`, `||`, `??`, `!` and plain assignment.
- A public constructor parameter of type LocalDatabase is refused, unless it sets a private field. This keeps the old fixture `Editor({required LocalDatabase database})` refused.
- The OpenedData exemption is described above.
- The fixtures are Dart strings in a separate fixtures file, not loose files. The reviewers' probes are copied verbatim; only l's address changed, to zzwall_l_chain.dart.
- cf2, cf3 and cf7 are built at test time from the real units_repository.dart. Each anchor must match exactly once.
- Small fixtures that only import, or only keep a private field, carry `// ignore_for_file: unused_import` or `unused_field`, so that the analysis column reflects the wall and not those warnings.

### Existing tests I changed
None outside my files.

### What I did not do
- I wrote no screen, route or text.
- I turned on no lint in analysis_options.yaml.
- I did not change lib/.
- The repository side cannot see a public name typed `Object` (or another type of lib/) that holds the layer at runtime. Only the screen that casts it is seen, and only if it casts to a refused class or a drift/sqlite3 class.
- The scratch copy is kept without its build and .dart_tool folders, at /tmp/claude-1000/s/825097398976/scratchpad/m4w3-g-wall (6.8 MB).

### Changes needed in shared files
None.

### Questions for Arnaud
None.
