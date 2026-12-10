The correction round of task D is done: all three points of D87 are fixed and committed. `tools/check.sh` exits 0 on 671b581, and the tree is clean.

## The check
- **`tools/check.sh` on 671b581:** exit 0, in 8 min 41 s. This includes the integration tests on the Linux target. The last lines are:
```
02:12 +10: .../integration_test/timer_background_test.dart: (tearDownAll)
02:12 +10: All tests passed!
PASS
EXIT 0
```
- **The slowest tests of my files, timed inside the check** (from `build/test-report.json`):

| Test | Time in the check |
|---|---|
| PRE-22b source test, "no file of lib/ui outside lib/ui/about reads the version" | 21.1 s |
| Planted read through the About tab | 12.0 s |
| Planted `CatalogueList.version` (new) | 11.0 s |
| Structural test "carry no version" (new) | 1.2 s |
| Structural test with its planted fault (new) | 0.9 s |

  The slowest test of the whole suite takes 42.1 s ("no screen imports the layer…"). The two `no_change_test` source tests take 29.2 s and 25.4 s.
- **The two original source tests run alone:** about 14 s and 12 s (18 s and 16 s wall clock each).
- **The gate, `python3 -I tools/gate.py M7`:** PRE-22b is named in 3 test files and PRE-23 in 2. The total is "35 requirements, 9 not proven", the same as on ed49905.
- **The worktree check:** before any change, the path, the branch and ed49905 all matched, and `git status --short` was empty. `git merge-base --is-ancestor main HEAD` returns 1. That is expected: `main` moved on (ed65113) after this branch was cut from c6ec7f5.

## Commits (on top of ed49905)
- b56abba: point (1)
- 59e4993: point (2)
- 671b581: point (3)

`git status --short` is empty.

## Each point
1. **The timeouts (b56abba).** Both analyzer source tests in `test/ui/about/version_only_on_about_test.dart` now have `timeout: const Timeout(Duration(minutes: 3))`. That is what `test/history/no_change_test.dart` gives at its L271 and L293. They take 14 s and 12 s alone, and 21.1 s and 12.0 s inside the check.

2. **The gap in "only there" (59e4993).** All in `version_only_on_about_test.dart`:
   - **Widened source rule:** a read in `lib/ui` outside `lib/ui/about` is now flagged when it reads a member whose name contains "version" from a class declared under `package:universal_ccr_checklist/data/` (or a class extending or implementing one).
   - **One exception, written out with its reason:** `disclaimerDoNotShowForVersion` and `setDisclaimerDoNotShowForVersion`. They hold the version of the disclaimer text, not of a list, and the disclaimer screen reads them.
   - **New structural test:** `CatalogueList` and `CatalogueModel`, with their supertypes, have no field, getter or method whose name contains "version".
   - **New planted-fault tests, run in the analyzer only:** a version on `CatalogueList` shown on the home row, and versions planted on `CatalogueList` and `CatalogueModel`.
   - `versionReads` now analyses only the paths it is given; an overlay only replaces a file's content.
   - **The fault planted in a real copy** (my scratch folder): the reviewer's fault 10, an `int? version` on `CatalogueList`, filled from `list.version` in `shippedModels` and shown as `'$kindText · ${list.version}'` on the home row. It printed:
```
No file of lib/ui outside lib/ui/about reads the version ... [E]
  Expected: empty
    Actual: ['lib/ui/home/home_screen.dart: CatalogueList.version of lib/data']
CatalogueList and CatalogueModel, what the home screen reads of the catalogue, carry no version [E]
  Expected: empty
    Actual: ['CatalogueList.version', 'CatalogueList.version']
```
     The structural test now lists each name once.

3. **The empty nodes (671b581).**
   - In `lib/ui/about/about_screen.dart`, the two `SizedBox` spacers (heights 4 and 8) are gone. `_Line` takes a `top` padding instead: 4 for the kind, 8 for the version. The positions on screen are unchanged.
   - The semantics test in `test/ui/about/about_screen_test.dart` now walks every node of the screen in order. It fails on any node that has no label, value, hint or tooltip and holds no node that has one. Its name now also says "no empty node".
   - **The fault:** the new check run on the old code (the spacers still there) printed:
```
Expected: empty
  Actual: ['#30 at Rect.fromLTRB(0.0, 0.0, 768.0, 4.0) in 46',
           '#35 at Rect.fromLTRB(0.0, 0.0, 768.0, 8.0) in 46']
```
   - After the fix, `test/ui/about/` passes (+508), and the screen cases filtered on "About" pass in `screens_test` and `screens_room_test` (+95).

## Existing tests I corrected
- No test from before this task's branch changed.
- I only added to the task's own tests: two timeouts, new tests, and one new assertion in the semantics test (with its name extended). No assertion was weakened.

## The pictures
- **Not remade, because they did not change.** I rendered the Sidewinder About tab from its screen case (412 × 915, the SDK's Roboto) with the old `about_screen.dart` (ed49905) and with the new one: English at 100%, English at 200% scrolled to the end, and Polish at 200% scrolled to the end.
- `cmp` says the three pairs are byte-identical. The home screen is not touched.
- I looked at the new `about-en-100.png`: bar "About", "Predive Checklist", "Checklist", the draft notice, "Version 1", "Made from these documents", PROTEC with "This document prints no revision.", KISS with "Revision: MSL 72.161 Jetsam/Orca Spirit manual R.5". Nothing is cut.
- The committed `docs/step-7/trip-device-run/wave1-d-*.png` stay as they are.

## Clean-up
- My scratch copy has no `build` or `.dart_tool` left.
- When I refreshed that copy, the first implementer's picture test that was kept in it was deleted. My own picture test is in `/tmp/claude-1000/s/999080772659/scratchpad/wave1-d/tools/about_pictures_test.dart`.

## FOR THE DEVICE TESTER
- **TalkBack on the About tab:** swipe from the top. It should stop on "Back", "About", the list title, "Checklist", the draft notice, "Version 1", "Made from these documents", then each document as one item. It should never stop on an empty item between the title and the kind, or before "Version 1".
- **Layout:** the gaps between the lines should look as before (the pictures are byte-identical).
- The rest of the reviewer's list for the device still holds.

## Questions for Arnaud
None.
