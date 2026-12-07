## Review of task G of wave 3 of M4: the wall test

**Verdict: do not merge yet.** Two holes are inside the three screen folders, which D49 (a) said this round would close. The paragraph in database.md claims more than the test holds.

### What I reviewed
- **Commit:** b7166cc, on branch worktree-wf_725792d9-b37-1.
- **Diff:** `git diff caf0730...b7166cc`.
- **Checkout:** /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-g-wall. `git rev-parse --show-toplevel` gives this folder and `git rev-parse HEAD` gives b7166cc56c26….
- **My lens:** the wall test of the first round, and how the second round's screens pass it.
- **Probes:** made in my own copy, /tmp/claude-1000/s/825097398976/scratchpad/rv-g-wall/copy. The probe files are still there for the corrector: lib/ui/zz, lib/core/zz, lib/features/zz, lib/startup/zz_other.dart and the change to lib/app.dart. I deleted the copy's `.dart_tool` and `build` folders.
- **Not used:** the author's fault script (scratchpad/m4w3-g-wall) was already gone. I rewrote 6 of its faults from its text, which I had read before it disappeared.

### tools/check.sh
- **In the review checkout:** `PASS`, `All tests passed!`, exit 0, 5 min 16 s. `git status --short` was empty before and after.
- **Time of the wall test:** it is the slowest test file in the check: 88.3 s, summed over its tests, from build/test-report.json. Run alone it takes about 15 to 18 s.

### Each point of the lens

**1. Ways around: 13 tried, 11 not refused.** With all the unrefused probes in the copy at once, `flutter analyze` says "No issues found!" and the wall test says "+40: All tests passed!".

Inside the screen folders, with no other file involved (`p6.dart`, `p_screens.dart`):
- **P6, NOT refused:** a type parameter bounded by `dynamic`.
  ```dart
  Future<void> p6<T extends dynamic>(T data) async {
    final T opened = await data.open();
    final T db = opened.database;
    await db.deleteUnit(1);
  }
  ```
  `p6(context.read<ApplicationData>())` deletes a unit through the layer. The receiver's type is a type parameter, not `DynamicType`, so `_isDynamic` misses it.
- **P7, NOT refused:** object patterns of type `dynamic` and `Function.apply`.
  ```dart
  if (data case dynamic(open: final Function open)) {
    final Object? opened = await (Function.apply(open, const []) as Future<Object?>);
    if (opened case dynamic(database: final Object db)) {
      if (db case dynamic(deleteUnit: final Function delete)) {
        await (Function.apply(delete, const [1]) as Future<void>);
      }
    }
  }
  ```
  Here `data` is `context.read<ApplicationData>()`. Pattern fields are never checked, and `Function.apply` is a static call.
- **P8, NOT refused:** `void p8<T extends Function>(T f) => f();`. This is a call of a `Function` value that the test does not see.

Through a file of lib/ outside the three folders, which a screen may import:
- **P1, NOT refused:** a helper in lib/core casts `DiverData` to `DatabaseApplicationData`, then calls `.open()`, `.database` and `.deleteUnit`. The screen calls `p1Wipe(context.read<DiverData>(), 1)`.
- **P2, NOT refused:** an extension on `ApplicationData` in lib/core, called as `context.read<ApplicationData>().wipeUnit(1)`.
- **P3, NOT refused:** a mixin in lib/core that calls `cancelRun`, mixed into a screen class.
- **P4, NOT refused:** a callback that the frame provides. lib/app.dart provides a `Future<void> Function(int)` that casts `data` and calls `deleteUnit`, and the screen calls `context.read<Future<void> Function(int)>()(1)`.
- **P5, NOT refused:** a new folder. `lib/features/zz/p5_screen.dart` imports lib/data/db directly. It is never read: only the three folders count as screens.
- **P9, NOT refused:** a dynamic call in a lib/core helper that the screen calls.
- **P12, NOT refused:** an extension type `Layer(LocalDatabase _db)` declared in lib/core. The screen holds the layer as a `Layer`, because the test does not follow the representation type.
- **P13, NOT refused:** `lib/startup/zz_other.dart` has a public `LocalDatabase? zzLayer` and an `Object? get zzHandle`, and a screen imports it. Only lib/data/repositories and application_data.dart are read as files a screen may import.

Refused:
- **Through "part of", both directions:** a screen file that is a part of a lib/core library, and a screen library whose part is in lib/core. The whole library is read.
- **Seven dynamic forms:** `?.`, a cascade, a tear-off, an index, an interpolation, a record field and a getter, each through `dynamic`.

What the frame provides (`context.read`):
- **The types:** AppLog, SettingsRepository, ShellSettings, DisclaimerViewModel, ApplicationData, DiverData, AppDay, AppNavigator, DiverDeletions and HomeViewModel.
- **What they give:** ApplicationData and DiverData are both the `DatabaseApplicationData` object at runtime, with its public `open()` that leads to `OpenedData.database`. Only static types guard it, which is why P1 to P4, P6 and P7 work.
- **What a screen may import:** any file of lib/ except lib/data/db and start_up.dart. The screens already import lib/core, lib/theme, lib/l10n, lib/data/format and lib/data/settings. None of these is read for what it hands out.

**2. The exemption.**
- **Reaching `OpenedData` without naming it:** a screen can, in the folders through P6 and P7, and through code outside the folders (P1 to P4).
- **The test that checks that no other name is exempted can fail:**
  - fault a-w19 (exemption removed): it fails;
  - my fault m16 (a getter `LocalDatabase get again` added to OpenedData and to `openedDataMembers`): it fails.

**3. The test itself.**
- **New files are read:** a new `lib/ui/zz/new_bad.dart` that imports the layer fails the test, and new repository files are read because the selection is by folder prefix.
- **Syntax errors fail loudly:** a broken file in lib/widgets fails the test through `problems()`, with missing_identifier and others.
- **The fixtures sit where the real check reads:** the test asserts the place of each, and that none replaces a file of lib/.
- **Faults:** 6 of the author's 30, rewritten, all fail (w1, w3, w12, w19, t1, t2). Of my 21, only m16 fails. 20 pass with the check removed:
  - the dynamic check for property access, prefixed identifiers, index, for-in, spread, binary operators and compound assignment (m1 to m7);
  - the `part of` check (m8);
  - the refusal of an address the analyzer cannot read (m9);
  - alias type arguments (m10) and type-parameter bounds (m11);
  - the supertypes of a class declaration (m12) and formal parameters (m13);
  - named record fields (m14);
  - the analyzer problems of the screens (m15): it passes only because no screen has errors;
  - `extension on` (m17), the static owner of a member (m18), setters (m19), top-level variables (m20), and bounds in function types (m21).
- **Why so many pass:** a fixture compares only the *set of kinds* of finding (`expect(_kinds(findings), c.finds)`), and several forms listed in database.md have no fixture. The script and its output are in /tmp/claude-1000/s/825097398976/scratchpad/rv-g-wall/tools/faults.py and /tmp/claude-1000/s/825097398976/scratchpad/rv-g-wall/faults.out.

**4. Dynamic calls and `ignore` comments.**
- **No `ignore` under lib/:** there is no `ignore:` or `ignore_for_file:` outside the generated lib/data/db/*.g.dart.
- **No workaround in the second-round screens:** no dynamic call. The only cast is `arguments as A` in lib/navigation/app_screen.dart:21, which is generic, and `Route<dynamic>` appears only as a type argument.
- **An `ignore` cannot silence the wall:** a screen with `// ignore_for_file: type=lint, unused_import` and `// ignore: unused_import` on a layer import and a drift import is still refused (importsLayer twice).

**5. pubspec.yaml and pubspec.lock.**
- **The changes:** pubspec.yaml gains only `analyzer: 14.7.0` under dev_dependencies. pubspec.lock changes only one line, `transitive` to `"direct dev"`, with the same version and sha256.
- **Install as locked:** check.sh still runs `pub get --enforce-lockfile` under `same_after` (line 115).
- **Not in the Android package:** `dart pub deps --no-dev` (82 lines) has no analyzer, and nothing under lib/ or integration_test imports `package:analyzer`. I built no package.

**6. The screens of the second round under the wall.**
- **Imports:** I listed every import of every file under lib/ui, lib/navigation and lib/widgets. None reaches lib/data/db, start_up.dart, drift or sqlite3.
- **What they read:** the data comes from lib/data/repositories and application_data.dart. They also import lib/core, lib/data/format, lib/data/settings, lib/theme and lib/l10n.
- **They pass honestly**, with no workaround.
- **Other folders would pass too:** lib/core, lib/rules, lib/theme, lib/platform and lib/app.dart pass the screen rules today, read without my probes. Only lib/main.dart would be refused (it imports start_up.dart).

**7. The paragraph of database.md (line 280 onwards).**
- **"calls anything on a receiver of type `dynamic` … or calls a value of type `dynamic` or `Function`":** P6, P7 and P8 break it.
- **"a file that a screen may import, that is every file of lib/data/repositories … and application_data.dart":** wrong. A screen may import any file of lib/ outside lib/data/db, other than start_up.dart.
- **"a screen can hold no value of OpenedData":** true only of static types. P6 and P7 hold one at runtime.
- **"`lib/reminders`, `lib/startup` and `lib/data` may import the layer":** this implies the other folders may not. In fact lib/core, lib/rules, lib/theme, lib/platform, lib/app.dart, lib/main.dart and any new folder may import and cast freely.
- **The list of gaps names 2 of the gaps I found:** the `Object` handle and the dynamic calls outside the screen folders. It does not name P1 to P8, P12 or P13.

### Findings

**Must be corrected before the merge**
- **M1. Dynamic calls inside the screen folders are not all refused** (P6, P7, P8; test/data/repositories/wall.dart, `_dynamic` and `_isDynamic`). This is what D49 (a) asked of this round.
  - **The fix:** refuse every member access whose resolved element is null: MethodInvocation, PropertyAccess, PrefixedIdentifier, IndexExpression, BinaryExpression, PatternField and assignments.
  - **Also refuse:** an ObjectPattern of type `dynamic`, a type parameter bounded by `dynamic` or `Function`, and `Function.apply`.
  - **Then:** add P6, P7 and P8 as fixtures.
- **M2. Only the three folders are read as screens.** P1 to P5, P9 and P12 go through lib/core, lib/app.dart or a new folder; P13 goes through a file of lib/startup.
  - **The fix:** invert the selection. Read as a screen every file of lib/ except lib/data/, lib/startup/, lib/reminders/ and lib/main.dart. The rest of lib/ passes the screen rules today, so the inversion costs nothing now.
  - **Also:** treat every file of lib/startup other than start_up.dart, and every file of lib/reminders, as files a screen may import, or refuse screens importing them.
  - **lib/app.dart:** it would then be read as a screen too. Wave 4 needs a seam for the scheduler there (D45 (o)), so name it in an allow-list rather than leaving the file free.
  - **If not fixed now:** database.md must name all of these gaps.
- **M3. Correct the database.md paragraph** to what the test holds (point 7).

**Should be corrected, can come later**
- **S1. The fixtures do not prove most of the checks** (point 3: 20 of my 21 faults pass). Give one fixture to each form that database.md lists, and compare findings by detail and line, not by set of kinds. Best done in the same round as M1; at the latest before tasks H and I add screens.
- **S2. Nothing holds the deletion seam of D45 (o).** A screen may call `UnitsRepository.deleteUnit` or `deleteCell` directly and skip `DiverDeletions`. Add a check like the one for editLevel, allowing only lib/ui/common/diver_deletions.dart. For tasks H and I, before their screens delete.

**Remarks**
- The lib loop of the test stops at the first screen that fails, so a corrector sees one file at a time.
- The test is the slowest file in check.sh (88 s summed), well within its 5-minute timeout.

### Requirements without a test, and gaps of the trace
- **None:** the test names no requirement; it proves decisions only.
- **Not run:** `gate.py`. It does not concern this lens.

### What I did not review
- The content of the frame and of the home screen, the domain texts and the accessibility: three other reviews read them.
- The 24 faults of the author that I did not rewrite.

### Questions for Arnaud
None.
