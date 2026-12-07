## Task G, correction round 1: the wall test (decision D51 (a) to (e))

All six corrections are done. `tools/check.sh` exits 0 on the last commit, e7221ee, with a clean tree. Nothing under `lib/` needed to change. Of 50 faults made in the test's own code, 49 now fail a test. The one that passes removes a check that is never reached.

### `tools/check.sh` on e7221ee
```
00:30 +4: .../integration_test/durable_saving_test.dart: (tearDownAll)
00:30 +4: All tests passed!
PASS
real 2m18,461s
EXIT 0
```
- The Linux integration tests are part of the run (disclaimer and durable saving).
- The run reports "110 suites, 1 skipped test(s), 1 allowed". The skip is not mine: "the light theme waits for Arnaud's answer on the palette", and it is listed in `tools/skipped-tests-allowed.txt`.
- The wall test alone: `flutter test test/data/repositories/screens_reach_the_repositories_test.dart` gives `00:17 +58: All tests passed!`.
- `python3 -I tools/gate.py M4` gives `M4: 32 requirements, 10 not proven`. The 10 are PLAT-30, PLAT-31, CELL-05b, CELL-06, CELL-07b, CELL-11c, CHK-01d, CHK-01f, CHK-17 and CHK-18. The wall test names no requirement, only decisions.

### Worktree and commits
- **Worktree:** /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_725792d9-b37-1, branch worktree-wf_725792d9-b37-1. `git rev-parse --show-toplevel` and `git branch --show-current` were checked first; main is an ancestor.
- **Started from:** 56f7d55.
- **c66ebc0:** the wall test, its fixtures and wall.dart (corrections 1 to 5).
- **0e39cbb:** database.md, the paragraph (correction 6).
- **e7221ee:** `==` and `!=` with no element are refused like any other operator. My first exclusion for them was never needed: the fault that removed it passed. database.md says so.
- **`git status --short`:** empty.
- **Files changed:**
  - `test/data/repositories/wall.dart`
  - `test/data/repositories/screens_reach_the_repositories_test.dart`
  - `test/data/repositories/screens_reach_the_repositories_fixtures.dart`
  - `docs/step-7/database.md`
- **Nothing under `lib/` changed.**

### The faults: rebuilt, made in a copy, run on e7221ee
- **The reviewer's script** was still on disk (`rv-g-wall/tools/faults.py`). I rebuilt it on the new code: /tmp/claude-1000/s/825097398976/scratchpad/m4w3-g-wall-2/tools/faults.py.
- **The output** is in /tmp/claude-1000/s/825097398976/scratchpad/m4w3-g-wall-2/faults-final.out.
- **The copy:** each fault is made in /tmp/claude-1000/s/825097398976/scratchpad/m4w3-g-wall-2/copy, then the wall test is run.
- **How a check is removed:** a `when false` guard on its case. My first try put `false &&` in front, which still left the rest of the condition working, so a few of those faults passed for the wrong reason.

**The author's 6 faults (as the reviewer rewrote them): all fail.**
- a-w1 → c, old-directives
- a-w3 → form-main-and-reminders, p13, r2, the lib test
- a-w12 → 12 fixtures
- a-w19 → the exposed test
- a-t1 → the test of which files are screens, editor-cast, g, old-directives, p1-p2-p3-p9, p12, p4, p5
- a-t2 → the exposed test

**The reviewer's 21 faults: 20 fail, 1 passes.**
- m1 → a, e, form-dynamic, g, p1-p2-p3-p9
- m2 → a, d, editor-cast, form-dynamic, p6-p8, r1, r3
- m3 to m7 → form-dynamic
- m8 → form-part-of-the-layer
- m9 → form-unreadable-address
- m10, m11, m12, m13, m14, m18, m21 → form-types
- m15 → the lib test, which now runs `wall.refusals` on fixtures
- m16 → the exposed test
- m17, m19 → form-gives
- **m20 (the case for a top-level variable) still passes.** That case is never reached: what a file exports holds the getter that the variable creates, not the variable, and the case for getters already reports it (fixture form-gives, `variable: LocalDatabase`). I kept the case and report it here; I did not delete a check.

**23 faults of the new checks: all fail.**
- c1 (only the three old folders are screens) → the test of which files are screens, p1-p2-p3-p9, p12, p4, p5
- c2 (only start_up.dart refused in lib/startup) → form-main-and-reminders, p13, lib test
- c3 (no refusal of lib/reminders), c4 (no refusal of lib/main.dart) → form-main-and-reminders
- c5 (unresolved method calls allowed) → a, d, e, g
- c6 (function-value calls allowed) → form-dynamic, n6, p6-p8
- c7 (prefix operators), c8 (postfix operators) → form-dynamic
- c9 (fields of an object pattern), c10 (object pattern of a loose type) → p7
- c11 (type parameter bounded by dynamic or Function) → p6-p8
- c12 (Function.apply) → n6, p7
- c13 (the deletion check removed) → 17 fixtures
- c14 (the seam file not exempted) → the lib test, because the seam file itself calls the repository
- c15 (the `#deleteUnit` symbol) → form-deletions
- c16 (extension type held by a screen) → p12
- c17 (extension type handed out) → form-gives
- c18 (only the first failing file reported) → lib test
- c19 (record fields refused) → form-allowed, lib test
- c21 (writes read as reads) → form-allowed, form-dynamic, lib test
- c22 (an unbounded type parameter read as dynamic) → form-allowed, lib test
- c23 (deleteUnit of any class refused) → form-allowed, lib test

### The six corrections

**1. Which files are screens (D51 (a); WALL M2): done, c66ebc0.**
- `isScreen` (now in wall.dart) is every `.dart` file of lib/ except lib/data/, lib/startup/, lib/reminders/ and lib/main.dart. A new folder is a screen.
- A screen imports no file of lib/startup except application_data.dart. That one file is read under the rules for files a screen may import.
- A screen imports no file of lib/reminders. I also refused importing lib/main.dart (see "Decisions taken").
- The "part of" check uses the same rules.
- **lib/app.dart needs no exception.** Read as a screen, it passes. Line 151 is `Provider<DiverData>.value(value: data as DiverData)`, a cast to an interface that is not refused. The data is handed out as `ApplicationData` and `DiverData`, which are interfaces. The list of exceptions therefore stays empty.
- **Tests:**
  - The test of which files are screens lists the files that are not screens outside the three folders: exactly `['lib/main.dart']`. It checks named files of app.dart, lib/ui, lib/navigation, lib/widgets, lib/core, lib/rules, lib/theme, lib/platform, lib/l10n and the seam, plus a new folder.
  - The probes are fixtures:
    - p1-p2-p3-p9: the helpers in lib/core are refused.
    - p4: in a copy of lib/app.dart with the reviewer's change, at `lib/zzwall_p4_app.dart`. Its lines are counted from the change, so later edits of app.dart do not move them.
    - p5: lib/features.
    - p12 and p13.
  - **Fault:** c1 and a-t1 above.
- **The reviewer's own probe files**, copied to /tmp/claude-1000/s/825097398976/scratchpad/m4w3-g-wall-2/probes and run on e7221ee: every one is refused (output in /tmp/claude-1000/s/825097398976/scratchpad/m4w3-g-wall-2/probes.out).
  - app.dart with P4: 5 refusals (DatabaseApplicationData named at line 158, deleteUnit at 159).
  - core/zz/helpers.dart, which holds P1, P2, P3 and P9: 17 refusals.
  - core/zz/p12_type.dart: 11 refusals.
  - features/zz/p5_screen.dart: 11 refusals.
  - ui/zz/p12.dart: 3 refusals (the layer held as an extension type).
  - ui/zz/p13.dart: `importsStartUp lib/startup/zz_other.dart`.
  - ui/zz/p6.dart, which holds P6 and P8: 6 refusals.
  - ui/zz/p_screens.dart, which holds P7: 8 refusals.

**2. Member accesses the analyzer cannot resolve (D51 (b); WALL M1): done, c66ebc0 and e7221ee.**
- In a screen, these are refused:
  - a method call whose call type is not a function type, or whose receiver is `dynamic` (or a type parameter bounded by `dynamic`);
  - a property access, a prefixed identifier or an index with no element;
  - an operator with no element (binary, prefix, postfix);
  - an assignment with no write, read or operator element;
  - a field of an object pattern with no element, and an object pattern of type `dynamic` or `Function`;
  - a type parameter bounded by `dynamic` or `Function`;
  - `Function.apply`, called or torn off;
  - a call of a function value whose type is not a function type;
  - a loop or a spread over `dynamic`.
- A record field has no element and is allowed.
- An unbounded type parameter is not treated as `dynamic`: the test reads the bound as declared (fault c22).
- **Also added:** an extension type now counts as holding its representation, both in a screen and in a file that is handed out (P12).
- **The real lib/ passes**, including app.dart, lib/core and lib/rules.
- **Fixtures:** p6-p8, p7, form-dynamic, and form-allowed (what stays allowed).

**3. One fixture per form, compared by line, kind and detail (D51 (c); WALL S1): done, c66ebc0.**
- `Checked.finds` is now the full list of what the test finds, each written as "line kind detail", in place of a set of kinds.
- New fixtures: form-sqlite3, form-part-of-the-layer, form-unreadable-address, form-main-and-reminders, form-types, form-gives, form-dynamic, form-deletions, form-analysis, form-allowed.
- Each form is laid out so that its finding sits alone on its line. Faults: see above.
- Every existing fixture is pinned to its exact findings. Probes a and d, which used to be refused by the analysis alone, are now also refused by the test, as member accesses it cannot resolve.

**4. Deletions only through the seam (D51 (d); WALL S2): done, c66ebc0.**
- `deletesOutsideSeam` refuses, in any screen except lib/ui/common/diver_deletions.dart:
  - a call or tear-off of `deleteUnit` or `deleteCell` declared by a class of lib/data (the repository of the units, or the layer);
  - the symbols `#deleteUnit` and `#deleteCell`.
- `DiverDeletions.deleteUnit` stays allowed (fixture form-allowed).
- **Fixtures:** form-deletions (a call, a tear-off split over two lines, a symbol). The seam file passes in the lib test.
- **Faults:** c13, c14, c15, c23.

**5. Every file that fails is reported: done, c66ebc0.**
- `Wall.refusals(paths)` lists the findings of the test and the analysis errors and warnings of every file.
- The lib test asserts that it is empty for lib/. It also asserts the exact list for four fixtures, of which one passes and three fail (one of them by the analysis only).
- **Faults:** c18 and m15.

**6. database.md, the paragraph: done, 0e39cbb and e7221ee.**
- Each sentence now says what the test holds: which files are screens, the directives, the types (with record named fields, function-type bounds, typedef arguments, type-parameter bounds, extension types and supertypes), the member accesses, the seam, and what files handed to screens may give out.
- **Gaps that remain, named in the paragraph:**
  - The test holds static types only. At run time a screen holds the `DatabaseApplicationData`, and reaches `open()` only by a refused cast or a refused dynamic call.
  - An `Object` or `Function` handle in a file a screen may import (fixture n2).
  - lib/data/format, lib/data/settings, lib/data/seeding and any new folder of lib/data: a screen may import them, and they are neither screens nor read for what they hand out. Today none of them imports the layer, the implementations or the repositories, except seeding, which no screen imports.
  - The code that is not a screen can import the layer, cast and call dynamically.
  - Access to the database file itself, by its path.
- The paragraph also says that wave 4 must add its seam-to-reminders exception by name, with its reason.

### Decisions taken
- **lib/main.dart** is refused as an import of a screen (kind `importsStartUp`), because it is the start, like start_up.dart.
- **Deletions of the layer:** `deleteUnit` and `deleteCell` of the layer (LocalDatabase) count as deletions outside the seam too, because the check reads any class of lib/data that declares them. Several earlier fixtures now also show `deletesOutsideSeam`.
- **The `TopLevelVariableElement` case is kept** even though it is never reached (fault m20).
- **P4's lines are counted from the change**, not from the top of the app.dart copy, so that the second implementer can edit app.dart.
- **The fixture rule changed:** each fixture must be refused by at least one of its files, except old-allowed, kept-value-types and form-allowed. Before, it was each file, with a list of exempted ids.

### What changes in "For tasks H and I" (wave-3-report-g-frame-and-home.md)
Two lines change, written whole. The first replaces the seam bullet "Never call `UnitsRepository.deleteUnit` or `deleteCell` from a screen." The second is a new block after "**The .arb anchors:**".
- "Never call `UnitsRepository.deleteUnit` or `deleteCell` from a screen, nor tear them off, nor write `#deleteUnit` or `#deleteCell`: the wall test refuses it in every screen but `lib/ui/common/diver_deletions.dart`."
- "**The wall** (`test/data/repositories/screens_reach_the_repositories_test.dart`; database.md, "A screen imports the repositories, never the layer"): every file of `lib/` but `lib/data`, `lib/startup`, `lib/reminders` and `lib/main.dart` is a screen, a new folder too. A screen imports from `lib/startup` only `application_data.dart`, nothing of `lib/reminders` or `lib/data/db`, and not `lib/main.dart`; it makes no dynamic call: no member that the analyzer cannot resolve, nothing on `dynamic`, no call of a `Function` value, no `Function.apply`, no object pattern of type `dynamic`, no type parameter bounded by `dynamic` or `Function`. The fields of a record and `==` on a type parameter are fine. A failure lists every file with its line."

**What the test now asks of the second implementer's files** (lib/ui, lib/widgets, lib/navigation, lib/l10n, app.dart): the same rules. All of them pass today, untouched.

### What I did not do
- **Not changed:** lib/, pubspec, tools/check.sh. No screen, route or text.
- **Not closed:** the gaps listed under correction 6.
- **Not removed:** the dead top-level-variable case (m20).
- **Changes needed in shared files:** none.
- **Wave 4** must add the named exception for diver_deletions.dart importing lib/reminders.
- **Scratch:** the copy (/tmp/claude-1000/s/825097398976/scratchpad/m4w3-g-wall-2/copy) is kept without its build and .dart_tool folders; the scratch folder holds 58 MB.

### Questions for Arnaud
None.
