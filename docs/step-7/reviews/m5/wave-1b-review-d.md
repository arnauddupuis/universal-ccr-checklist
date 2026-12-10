# Review of task D, wave 1: the About tab of a list (PRE-22b, PRE-23)

**Verdict: do not merge yet.** The screen is right. What it shows matches the file, and every fault I planted in it was caught. One thing blocks the merge: `tools/check.sh` exits 1 on this commit. The task's own source test for PRE-22b times out under the full suite, so the proof of that requirement does not hold in the project check. The fix is two lines.

## 1. What I reviewed
- **Commit:** `ed49905`, branch `worktree-wf_b311784e-061-3`, cut from `c6ec7f5`. Six commits: `f76c04d`, `4432036`, `908abef`, `dad4791`, `61118b8`, `ed49905`.
- **Checkout:** my worktree `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_b311784e-061-4`, detached with `git checkout --detach ed49905`.
  - `git rev-parse --show-toplevel` gives that path.
  - `git rev-parse HEAD` gives `ed49905f3206208ea40633ddaf0525e59d8fda17`.
- **Diff:** 27 files, 2117 lines added, 28 removed. I read all of it.
- **Planted faults:** made in one copy of the project in my scratch folder. That copy is now deleted; only the log `/tmp/claude-1000/s/999080772659/scratchpad/rv-wave1-d/check1.log` is left.

## 2. Checks

**`tools/check.sh`, run once in my checkout. Exit code 1.** Its last lines:
```
09:05 +7144 ~1 -2: Some tests failed.
Failing tests:
  test/ui/about/version_only_on_about_test.dart: PRE-22b ... No file of lib/ui outside lib/ui/about reads the version of a list, nor the tab of the catalogue that carries it
  test/ui/about/version_only_on_about_test.dart: the source test finds a planted read of the version (the check can fail): ...
FAIL: "$F" test --coverage --file-reporter json:build/test-report.json
EXIT 1
```
- Both failures are `TimeoutException after 0:00:30.000000: Test timed out after 30 seconds` (log line 9696).
- Run on their own (`flutter test ... --plain-name "lib/ui"`), the two tests pass in about 17 s (21.7 s wall clock).
- Under the load of the full suite they pass 30 s, the default limit. The implementer's run passed, so the test is flaky.
- Every step of `check.sh` before the tests passed: format, analysis, translations, gates already met, database, checklist files.
- `git status --short` was empty before the run and empty after it.

**`python3 -I tools/gate.py M7`:**
- At `c6ec7f5`: `PRE-22b: NOT PROVEN`, `PRE-23: NOT PROVEN`, `M7: 35 requirements, 11 not proven`.
- At `ed49905`: PRE-22b is named in 3 test files, PRE-23 in 2, `M7: 35 requirements, 9 not proven`.

**Screens at 100% and 200%:** `screens_room_test.dart` and `screens_test.dart` filtered on "About tab": `+95: All tests passed!`.

**Not run:** anything on a device (listed under "For the device tester").

## 3. My lens, point by point

### (1) What the screen shows is what the file holds
**The shipped Sidewinder.** I read `assets/checklists/sidewinder.json` with my own Python reader:
- `PROTEC`: "Protec Sidewinder Checklist (Adapted from Edd Sorenson)", revision `"nonePrinted"`.
- `KISS`: "Predive Checklist, ORCA SPIRIT ‐ SPIRIT LTE ‐ SPIRIT SIDEWINDER MANUAL" (the dashes are U+2010), revision "MSL 72.161 Jetsam/Orca Spirit manual R.5".
- List `sidewinder.L1`: title "Predive Checklist", kind `checklist`, `version` 1, `madeFrom` `["PROTEC","KISS"]`.
- All three files are in the `draft` state, so the draft notice is due.
- The sheet agrees: `docs/content/sidewinder.md` L13 "Revision: none printed", L24 the KISS revision, L170 "Made from: PROTEC, KISS".

The picture `wave1-d-about-sidewinder-100.png` matches line by line: bar "About"; "Predive Checklist"; "Checklist"; the draft notice; "Version 1"; "Made from these documents"; PROTEC's name, then "This document prints no revision."; KISS's name, then "Revision: MSL 72.161 Jetsam/Orca Spirit manual R.5". The U+2010 dashes are drawn.

**An invented file of my own with three documents.** I replaced `$.sources` of the invented fixture with alpha (revision "Rv rev A1"), beta (`nonePrinted`) and gamma (revision "Rv rev C9"). I set `madeFrom` to `[KEYC, KEYA, KEYB]` and `version` to 37, seeded a database, read it through the real `DatabaseCatalogueRepository.about` and opened the screen. It drew:
`[Invented checklist, Checklist, Draft…, Version 37, Made from these documents, Rv gamma, Revision: Rv rev C9, Rv alpha, Revision: Rv rev A1, Rv beta, This document prints no revision.]`
Each revision is with its own document, in the `madeFrom` order. Passed.

**The task's premise that a version can be "not decided" is false. The implementer is right.**
- `format_model.dart` L774–775: `final int version;`.
- `model_decoder.dart` L456: `r.whole(o['version'], …, minimum: 1)`.
- `checklist-format.md` "lists[]" says the same.
- So no such test can exist. A document name or a revision that is not decided is covered instead.

### (2) The version is shown only on the About tab (line 223)
- I searched `lib/ui`, `lib/data/repositories` and `lib/startup` for `version`. Nothing outside `lib/ui/about` reads a list's version: the only other hits are the disclaimer's text version and comments.
- **I planted a read on the home row:** a `FutureBuilder` that calls `catalogue.about(id)` and prints the bare number. Result: `+446 -51: Some tests failed.`
  - The home, settings and levels cases fail in every language.
  - The source test reports `home_screen.dart: CatalogueRepository.about`, `ListAbout.version` and `the word ListAbout`.
- **A plant that no test catches:** I added an optional `int? version` to `CatalogueList`, filled it in `shippedModels` from `list.version`, and showed `'$kindText · ${list.version}'` on the home row. `version_only_on_about_test`, `home_screen_test` and `catalogue_about_test` give `+544: All tests passed!`. On a real phone the row would read "Checklist · 1". Today this holds, so it is under "Should be corrected".

### (3) The catalogue
- `about(id)` is called only when the About screen opens, when the catalogue signals a change, or on a new day. The home screen still reads only `shippedModels`, which is unchanged and carries no version. Building the home screen adds no read.
- The home screen draws the same, apart from what the task meant to add: a chevron on the row, and the row is now one button for a screen reader.
- **Retired definition or older version:** `about` returns null for a retired definition, a retired model, a list of the user, or an older definition replaced at seeding. The test "the tab is given for a shipped list that is not retired only" covers each case. The row uses the `definitionId` of the home data, which lists only definitions that are not retired, so it opens the current one. A list retired while its tab is open is shown as "no longer in the application" (D48 (d)).

### (4) The route
- **It is an addition:** a new `about_routes.dart`, one entry and one import in `app_navigation.dart`, and a new `AboutRoute` class. No existing route or argument changed.
- **Way back:** `pageBack` returns to the home screen (tested). With `pushReplacementNamed` planted, two tests fail.
- **Notification touch (D59 (e)):** `openUnitFromNotification` (`app_navigation.dart` L192–210) pushes the unit on top of any route and removes none. Back from the unit therefore returns to the About tab. No test covers this case; it goes to the device tester.
- **Wall tests:** no wall file is in the diff, and `screens_reach_the_repositories_test` passed in `check.sh`.

### (5) Nothing can be changed, nothing is written
- `AboutViewModel` only reads.
- The test "Nothing on the tab can be changed" finds no field, box, `InkWell` or button in the list.
- In the semantics test, the only control a screen reader can activate is "Back".

### Requirements
- **PRE-22b**, REQUIREMENTS.md L223: "The version is only shown in an "About" or "Info" tab of the checklist."
  - *Shown on the tab:* `about_screen_test` (Sidewinder through the real catalogue; the expectation read from the JSON) and `catalogue_about_test` (version 2 from the invented file; the shipped file).
  - *Only there:* `version_only_on_about_test`, the screen cases in five languages plus the source test. It times out under `check.sh` and has the hole above.
- **PRE-23**, same line: "That tab also names the manufacturer's document and revision the checklist was made from."
  - `about_screen_test`: Sidewinder, the invented tab, and the list with no document.
  - `catalogue_about_test`: invented files and the shipped file.
  - My faults below each fail at least one of them.

### Hunks and seams
- Every hunk belongs to the task.
- Files touched beyond the brief, each because `CatalogueRepository` gained `about`:
  - `test/support/app_fixtures.dart`: `FixedCatalogue.about`, `inventedListVersion`, `inventedAboutOf`.
  - `test/support/units_fixtures.dart`: `FailingCatalogue.about`.
  - `test/navigation/app_navigation_test.dart`: the route table; "six" became "seven".
  - `test/ui/screens_test.dart`: the sample arguments.
- `app_navigation.dart` and `all_cases.dart` each got an import line as well as their one line.
- No seam of the trip build changed.

### Existing tests changed
- `home_screen_test.dart`:
  - "touching a list opens nothing" now expects the About tab of that list.
  - `onTap isNull` became `isNotNull`.
  - "not a tap action" became button, tap and hint.
  - `onLongPress isNull` is kept.
- These replace D44 (b) with D86 (c), which says that the row "opened nothing". No assertion was weakened; the new ones are stricter.

### Texts
- The descriptions quote line 223 in full.
- `aboutNoRevision`, "This document prints no revision.", says only what the sheet's "Revision: none printed" says (checklist-format.md L661: `none printed` becomes `"nonePrinted"`).
- `aboutNoDocument` cites L323: "`[]` for a list of the user". Correct.
- de and pl use "Info" and "Informacje". Line 223 allows "About" or "Info".
- All 12 keys exist in all five files. de, es and pl carry the "to be reviewed by independent agents" note. French passed the typography check of `check.sh`.

### What a screen reader hears
The semantics tree of the invented tab, in traversal order:
1. "Back" (button)
2. "About" (header)
3. "Invented checklist" (header)
4. "Checklist"
5. "Draft, not validated: do not use it for a dive"
6. "Version 90417"
7. "Made from these documents" (header)
8. One node per document: "name\nrevision", "Invented assembly form\nThis document prints no revision.", "Document not decided yet\nRevision not decided yet"

Two nodes with no label come from the `SizedBox` spacers.

### Room at 200%
95 tests pass: five languages, 100% and 200%.

### The pictures
These are test renderings at 412 × 915 with the SDK's Roboto, not photographs of a phone.
- `wave1-d-about-sidewinder-100.png`: described in (1). Everything fits on one screen.
- `wave1-d-about-sidewinder-200.png`: scrolled to the end. The bar "About" is large; the edge of the draft notice shows under the bar. "Version 1", the heading on two lines, both documents and both revisions wrap whole. Nothing is cut. The back arrow stays small (shared bar).
- `wave1-d-about-longest-language.png`: Polish at 200%. "Informacje", "Wersja 1", "Opracowana na podstawie tych dokumentów", "Na tym dokumencie nie wydrukowano rewizji.", "Rewizja: MSL 72.161 Jetsam/ Orca Spirit manual R.5". Whole words, nothing cut.
- `wave1-d-home-row.png`: the home screen with no unit. Under "Sidewinder": the draft notice, then the row "Predive Checklist / Checklist" with a chevron. No version on the row.

### Faults I planted (each restored afterwards)

| # | Fault | Tests that fail |
|---|---|---|
| 1 | Documents drawn in reverse order | 3 `about_screen_test` (Sidewinder, invented, semantics) |
| 2 | "None printed" drawn as "Revision not decided yet" | 3 `about_screen_test` |
| 3 | `about` ignores a retired definition | `catalogue_about_test` "not retired only" (`Expected: null, Actual: ListAbout`) |
| 4 | Version always 1 | 2 `catalogue_about_test` (`Expected: <2> Actual: <1>`); the Sidewinder screen test still passes, since its version is 1 |
| 5 | `MergeSemantics` replaced by `KeyedSubtree` | **None.** The tree stays the same, because each child of the `ListView` is already its own node. The property still holds. |
| 6 | Route opened with `pushReplacementNamed` | 2 `about_screen_test` (way back) |
| 7 | The home row's semantics without `onTap` | 1 `home_screen_test` (rows open their About tab) |
| 8 | A name that is not decided drawn as its key | 2 `about_screen_test` |
| 9 | Draft notice dropped from the tab | 3 `about_screen_test` |
| 10 | `CatalogueList.version` shown on the home row | **None** (see (2)) |

## Must be corrected before the merge
1. **`test/ui/about/version_only_on_about_test.dart`: the two analyzer source tests have no timeout of their own.**
   - Under `tools/check.sh` they pass 30 s and fail, so `check.sh` exits 1 (log line 9696). The merged tree that D86 (e) checks will be at least as loaded.
   - This is the "only there" half of PRE-22b that the task claims.
   - **Fix:** add `timeout: const Timeout(Duration(minutes: 3))` to both `test(...)` calls, as `test/history/no_change_test.dart` does at L271 and L293 for the same kind of test.

## Should be corrected (later)
1. **Hole in the "only on the About tab" guard.** A `version` on `CatalogueList` (or on any other class the screens read) shown outside the tab fails no test (fault 10).
   - **Fix:** a structural test that `CatalogueList` and `CatalogueModel` have no member that carries a list's version, or a source test that flags any member named `version` of a class declared in `lib/data/repositories` (except `ListAbout`) read from `lib/ui` outside `lib/ui/about`. Better still, one home case drawn from the shipped files through the real catalogue.
2. **Empty nodes for a screen reader.** The `SizedBox` spacers are children of the `ListView` and become nodes with no label (between the title and the kind, and before the version).
   - **Fix:** use padding on the lines instead of separate spacer children.
3. **`MergeSemantics` in `_Source` is redundant today.** Each document is one node only because the `ListView` makes each child its own node. If the layout changes, no test catches the loss: the semantics test checks the labels but not why they hold.
4. **Files shared with tasks A and B beyond the brief's "one line":** `test/support/app_fixtures.dart`, `test/support/units_fixtures.dart`, `test/ui/home/home_screen_test.dart`, `test/navigation/app_navigation_test.dart`, `test/ui/screens_test.dart`, and the import lines in `app_navigation.dart` and `all_cases.dart`. Expect conflicts at the merge.
5. **The pictures are test renderings, not photographs of a phone.** The device run is still owed (D86 (e)).

## For the device tester
1. On the home screen, under "Checklists of the application", photograph the row "Predive Checklist" with its chevron.
2. Touch the row. Photograph the About screen and check each line against `assets/checklists/sidewinder.json`: "Version 1"; PROTEC with "This document prints no revision."; KISS with "Revision: MSL 72.161 Jetsam/Orca Spirit manual R.5"; the draft notice.
3. Set the largest font, scroll to the end and photograph. Repeat in Polish.
4. TalkBack:
   - The home row is one item: title, kind, then the hint.
   - On the tab: the headings, then each line once, each document as one item.
   - Say whether TalkBack stops on an empty item between the title and the kind, or before "Version 1".
5. Press Back: the home screen comes back.
6. With the About tab shown, touch a cell reminder notification. The unit should open on top, and Back should return to the About tab.
7. Check that no other screen shows "Version": run, history, a record.

## What I did not review
- Device behaviour.
- The translations in de, es and pl, beyond the presence of their keys and notes. They are owed to the independent translation review.
- Whether the merged tree of the three tasks compiles.

## Questions for Arnaud
None.
