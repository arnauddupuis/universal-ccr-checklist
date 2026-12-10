# Review of the correction round of task D (D87): the About tab of a list

**Verdict: merge.** `tools/check.sh` exits 0 on 671b581. All three points of D87 hold. I found two gaps in the guard that should be corrected later. Neither one shows, records or loses anything today.

## 1. What I reviewed
- **Commit and diff:** 671b581 (branch worktree-wf_b311784e-061-3), only `git diff ed49905 671b581`. That is 3 commits (b56abba, 59e4993, 671b581) and 3 files: `lib/ui/about/about_screen.dart`, `test/ui/about/about_screen_test.dart` and `test/ui/about/version_only_on_about_test.dart`.
- **Checkout:** my worktree, `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_9c96b3e6-40b-3`, detached at 671b581.
  - `git rev-parse --show-toplevel` gives that path.
  - `git rev-parse HEAD` gives 671b581f94d8a54efb42f24d185095d2fab8901f.
- **Earlier review:** `docs/step-7/reviews/m5/wave-1b-review-d.md` of the main checkout, read there.
- **Scratch:** one copy of the project in `/tmp/claude-1000/s/999080772659/scratchpad/rv2-wave1-d/copy`, made with rsync from the worktree, for the planted faults and the dumps. Its `build` and `.dart_tool` folders are deleted.

## 2. tools/check.sh
- **Command:** `bash tools/check.sh` in the checkout, run once, with nothing else running.
- **End of the output:**
  ```
  02:56 +10: All tests passed!
  PASS
  real 10m46.439s
  EXIT 0
  ```
- **Unit and widget tests:** `05:34 +7149 ~1: All tests passed!`. Coverage is 97.09%.
- **`git status --short` before and after:** empty both times. The check changed no tracked file.
- **The source tests inside the check** (from `build/test-report.json`):

| Test | Time |
|---|---|
| "No file of lib/ui outside lib/ui/about reads the version…" | 19.3 s |
| planted read through the About tab | 11.2 s |
| planted `CatalogueList.version` | 10.6 s |
| structural "carry no version" | 1.3 s |
| structural planted | 1.1 s |

  - The slowest tests of the suite are 43.0 s, 29.9 s and 25.6 s.
  - Before the correction, the two source tests hit the default 30 s timeout under load. They now have 3 minutes each.
- **`python3 -I tools/gate.py M7`:** "35 requirements, 9 not proven". PRE-22b is named in 3 test files and PRE-23 in 2. This matches the author's report.

## 3. The three lenses

### (1) The whole check passes, also under load
- `check.sh` exits 0, as shown above.
- **Under load:** I ran `flutter test test/ui/screens_test.dart test/ui/screens_room_test.dart test/history` in the copy (1936 tests, 3 min 57 s). During it I ran the source tests of `version_only_on_about_test.dart` six times, all passing:
  - Three runs of the main source test alone: 20 s, 19 s and 19 s inside the test (wall clock 38 s, 24 s and 24 s).
  - Three runs of the two original source tests plus the new planted test: each run took about 40 s.
    - main source test: 16 to 18 s
    - planted read through the About tab: 11 s
    - planted CatalogueList: 9 to 10 s
  - The last of these runs may have ended just after the load finished.
- All are well under the new 3-minute timeout. The timeout matches `test/history/no_change_test.dart`.

### (2) The guard
**Plant A:** a version on `CatalogueList` shown on the home screen.
- What I planted: `int? version` on `CatalogueList`, filled with `list.version` in `shippedModels`, and the home row subtitle `'$kindText - ${list.version}'`.
- `flutter analyze lib` is clean. Two tests fail:
  - `PRE-22b … No file of lib/ui outside lib/ui/about reads the version…` gives `Actual: ['lib/ui/home/home_screen.dart: CatalogueList.version of lib/data']`.
  - `PRE-22b … CatalogueList and CatalogueModel … carry no version` gives `Actual: ['CatalogueList.version']`.

**Plant B:** another class of `lib/data/repositories`, read by `lib/ui/units`.
- What I planted: `int get listVersion => 1;` on `UnitDetail` (`units_repository.dart`), and `Text('${detail.listVersion}')` in `lib/ui/units/unit_screen.dart`.
- One test fails: `No file of lib/ui outside lib/ui/about…` gives `Actual: ['lib/ui/units/unit_screen.dart: UnitDetail.listVersion of lib/data']`.

**Two more plants of my own. Neither is caught** (`+5: All tests passed!`):
- **Plant C:** an extension getter declared in lib/data, `extension CatalogueListVersion on CatalogueList { int get version => 1; }`, shown on the home row as `${list.version}`.
  - The owner of the getter is an `ExtensionElement`, not an `InterfaceElement`, so the visitor skips it.
- **Plant D:** a top-level function in lib/data, `int listVersionOf(CatalogueList l)`, shown on the home row.
  - The visitor looks only at members of classes.

Both are under "Should be corrected". Neither exists in the code today.

### (3) The screen reader, on the shipped Sidewinder
I wrote a test in the copy (`test/zz_review/about_tree_test.dart`) that opens the first About case, "the About tab of the shipped Sidewinder list". It runs at 412 × 915, in English, at 100% and 200% text. It scrolls the list to its end, dumps the semantics tree in traversal order (`DebugSemanticsDumpOrder.traversalOrder`) and lists the position and size of every `RichText`. I ran it on the new `about_screen.dart` and on the one of ed49905.

**Traversal order, new code.** Every node with something to say, in this order:
1. Back
2. About (heading)
3. Predive Checklist (heading)
4. Checklist
5. Draft, not validated: do not use it for a dive
6. Version 1
7. Made from these documents (heading)
8. "Protec Sidewinder Checklist (Adapted from Edd Sorenson) / This document prints no revision."
9. "Predive Checklist, ORCA SPIRIT ‐ SPIRIT LTE ‐ SPIRIT SIDEWINDER MANUAL / Revision: MSL 72.161 Jetsam/Orca Spirit manual R.5"

Each document is one node. This is the order of the screen.

**Empty leaf nodes** (a node with no label, value, hint or tooltip, and no child):
| Code | 100% | 200% |
|---|---|---|
| old (ed49905) | 2: the 4 px and 8 px spacers | 5: the same two, seen at more than one scroll step |
| new (671b581) | 0 | 0 |

The other nodes with no label in the new tree are the wrappers of the list items. Each holds a node with a label.

**Same drawing.** The position and size of every text are identical between old and new, at 100% (one page) and at 200% (4 scroll steps). For example, "Checklist" is at (16, 104) and "Version 1" at (16, 248) in both. The only differences in the tree are the two spacer nodes that are gone and the node numbers.

### Every hunk belongs to a point
- **b56abba, point 1:** only the two `timeout:` lines.
- **59e4993, point 2:**
  - The `_dataLibraries` rule and the exception set `_notAListVersion`.
  - `versionReads` now analyses only the paths it is given. It used to analyse `paths` and the overlay keys; the existing planted test passes the same single path, so it reads the same file.
  - Two new planted tests, the structural test and `homeDataVersions`, and the header comment.
- **671b581, point 3:** spacers replaced by `_Line(top:)`, the helper `_saysSomething`, the new assertion, and the test name extended with "no empty node".

### No seam changed, nothing weakened
- **No seam changed:** no file outside lib/ui/about and test/ui/about is touched. No repository, route, store or l10n file changed.
- **No assertion weakened.** The lines of existing tests that changed:
  - Two `});` lines became `}, timeout: …);` (point 1).
  - The name of the semantics test grew by "no empty node; " (point 3).
  - The `for` line of `versionReads` changed as described above.
  - Everything else is added.
- **Nothing a run records or judges changed.** The diff touches only the About tab and its tests.

### Four faults of my own in what the correction changed
| Fault | Which test fails |
|---|---|
| F1: remove `top: 8` from the version `_Line` (the gap above "Version 1" shrinks by 8 px) | **none**: `test/ui/about` passes (+508) and the About screen cases pass (+95) |
| F2: put back `const SizedBox(height: 8)` before the version line, `top: 8` removed | the semantics test of `about_screen_test.dart`: `Actual: ['#34 at Rect.fromLTRB(0.0, 0.0, 768.0, 8.0) in 45']` |
| F3: in `_VersionReads`, `name.toLowerCase().contains('version')` becomes `name.contains('version')` (so `listVersion` would escape) | **none** (+5): the source-test plants use only the name `version` |
| F4: in `ofData`, drop `owner` from the classes checked (keep only its supertypes) | "the source test finds a planted read … a version carried by CatalogueList", with `Actual: []` |

My copy was put back to 671b581 after each plant and each fault; `diff -r` showed no difference.

## Must be corrected before the merge
None.

## Should be corrected (later)
1. **The source rule misses extension members and top-level functions of lib/data** (plants C and D above).
   - **Fix:** in `_VersionReads`, also flag elements whose owner is an `ExtensionElement`, or a library, under `package:universal_ccr_checklist/data/`. Add a planted test for each.
2. **The planted source tests do not pin the case-insensitive match** (F3). The only name planted on that side is `version`.
   - **Fix:** plant a camel-case name, as plant B did with `UnitDetail.listVersion`, in one of the planted source tests.
3. **The match on "version" anywhere in a name also matches "conversion"** (`test/ui/about/version_only_on_about_test.dart` L206–208, and `homeDataVersions`).
   - No lib/data member has such a name today, so nothing is flagged by mistake. A future read of a `…Conversion` member from lib/ui would fail the guard.
   - **Fix:** match "version" as a camel-case word (`(^|[a-z])[Vv]ersion([A-Z]|$)`), or the exact names.
4. **The gaps between the lines of the tab are not pinned by any test** (F1). The pictures are not tests.
   - **Fix:** a short layout assertion: the version line starts 8 px below the draft notice (or the kind), and the kind line 4 px below the title.
5. **The semantics test runs only on the invented catalogue.** The shipped Sidewinder tab is checked for empty nodes only by my dump above.
   - **Fix:** run the same "no empty node" walk on the Sidewinder screen case.
6. Points 3 to 5 of "Should be corrected" in the first review (the redundant `MergeSemantics`, the files shared with tasks A and B, the pictures) are not part of D87 and still stand.

## FOR THE DEVICE TESTER
1. TalkBack on the About tab of the Sidewinder list, swiping forward from the top. Expect it to stop on:
   1. "Back"
   2. "About"
   3. "Predive Checklist"
   4. "Checklist"
   5. the draft notice
   6. "Version 1"
   7. "Made from these documents"
   8. the PROTEC document with "This document prints no revision.", as one item
   9. the KISS/Orca Spirit document with "Revision: MSL 72.161 Jetsam/Orca Spirit manual R.5", as one item

   It should never stop on an empty item between the title and "Checklist", or before "Version 1".
2. Check that the gaps look as before: 4 dp between the title and the kind, and 8 dp above "Version 1". No test guards them.
3. The device list of the first review still holds: the home row with its chevron, the tab checked against `assets/checklists/sidewinder.json`, and the largest font and Polish, scrolled to the end.

## What I did not review
- Anything outside `git diff ed49905 671b581`.
- No device run.
- The pictures of `docs/step-7/trip-device-run/` (not touched by the correction). My own comparison is of positions and semantics, not of pixels.

## Questions for Arnaud
None.
