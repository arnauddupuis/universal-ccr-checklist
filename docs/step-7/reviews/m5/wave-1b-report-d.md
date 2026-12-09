# Task D of wave 1 (decision D86 (c)): the About tab of a list (PRE-22b, PRE-23)

I built the About tab of a list. `tools/check.sh` exits 0 on my last commit and the tree is clean.

## FIRST: one premise of the task is false, and no seam changed
- **"A list whose version is not decided" cannot exist.** The version of a list is a required whole number in the format, never "not decided":
  - `lib/data/format/format_model.dart` L774–775: `final int version;`
  - `lib/data/format/model_decoder.dart` L456: `r.whole(o['version'], o.at('version'), minimum: 1)`
  - `docs/step-7/checklist-format.md`, "lists[]": "`version` | yes | our own version, an integer of 1 or more".
  - So the screen has no "not decided" state for the version, and no test covers one. The invented tests cover what can be open instead: a document name not decided and a revision not decided. Nothing else in the task depends on this, so I went on.
- **Seams:** none of the trip-build seams changed. The route arguments only gained a new class, `AboutRoute`.
- **One interface grew:** `CatalogueRepository` (my file) got a new method, `about(int definitionId) → ListAbout?`. Three test classes implement that interface and each got the method: `FixedCatalogue` in `test/support/app_fixtures.dart`, `FailingCatalogue` in `test/support/units_fixtures.dart`, and `_FailingCatalogue` in `test/ui/home/home_screen_test.dart`.

## The other premises of the map, checked
- **The data is there.** `ChecklistList.version` and `madeFrom` (format_model L774–778); `SourceDocument.revision` (L739–740: "a known null means that the document prints none"); `"nonePrinted"` decodes to a known null (model_decoder L313).
- **`madeFrom` can be empty.** The decoder sets no minimum (L457–460). So the screen has a line for "names no document".
- **The shipped Sidewinder file** (`assets/checklists/sidewinder.json`):
  - L30–34: `"key": "PROTEC"` with `"revision": "nonePrinted"`.
  - L37–42: `"key": "KISS"` with revision `"MSL 72.161 Jetsam/Orca Spirit manual R.5"`.
  - L166–169: list `sidewinder.L1`, `"version": 1`, `"madeFrom": ["PROTEC", "KISS"]`.
  - The content sheet agrees: `docs/content/sidewinder.md` L13 "Revision: none printed", L24 the KISS revision, L170 "Made from: PROTEC, KISS".
- **The row of a list opened nothing.** At c6ec7f5, `home_screen.dart` L409 says "opens nothing until milestone M5 (decision D44 (b))", and its `ListTile` (L423) has no `onTap`.

## Each part
1. **The data** (`f76c04d`). `ListAbout` gives the title, the kind, the language, the draft-notice flag, the version and the documents in `madeFrom` order. It returns null for a number that is not a shipped, not-retired list. A body that no longer holds the list is a `CatalogueException`. What the home screen reads (`shippedModels`) is unchanged and carries no version.
2. **The screen** (`f76c04d`):
   - Files: `lib/ui/about/about_screen.dart` and `about_view_model.dart`; route `/list/about` in `lib/navigation/routes/about_routes.dart`.
   - Reached by touching the row of a list on the home screen.
   - It shows the title (a heading), the kind in the home screen's words, the draft notice when needed, "Version N", the heading "Made from these documents", then each document as one line for a screen reader: its name, then its revision, or "This document prints no revision.", or "not decided yet".
   - It also has a loading state, a "no longer in the application" state, and a "could not be read" state with "Try again". Nothing on it can be changed.
3. **The version only on this tab** (`61118b8`), `test/ui/about/version_only_on_about_test.dart`:
   - Every screen case, in the five languages, scrolled to its end. Every catalogue gives an invented version, 90417. The test looks for it, and for the words of the version line followed by a number; it finds them on the About cases only (497 tests).
   - A source test, by the analyzer and by name, that no file of `lib/ui` outside `lib/ui/about` reads a list's version or the new catalogue method. A planted read is found.
4. **Tests**, all named PRE-22b and/or PRE-23:
   - `test/data/repositories/catalogue_about_test.dart`: invented files, what is not given, and the shipped Sidewinder against `sidewinder.json` read with `dart:convert` alone.
   - `test/ui/about/about_screen_test.dart`: the shipped Sidewinder through the real catalogue; the invented documents; no document; the row of each list opens the tab of that list, then back; what a screen reader hears; nothing to change; list gone; read failed.
   - Five cases in `test/ui/screen_cases/about_cases.dart`: `screens_test` and `screens_room_test` pass on them (95 tests, five languages, 100% and 200%).

**Faults planted, each reverted by editing the file back:**

| Fault | What failed and what it printed |
|---|---|
| The revision of another document shown | 3 screen tests. `Expected: 'Revision: MSL 72.161 Jetsam/Orca Spirit manual R.5' Actual: 'This document prints no revision.'` |
| "None printed" shown as an empty line | 3 tests. `Expected: 'This document prints no revision.' Actual: ''` |
| The version shown on the home screen | 51 tests: 50 home cases (`Expected: empty`) and the source test (the name `aboutVersion`). |
| The row opening the wrong list | The home-row test and the home test. `Expected: 'Invented reminder' Actual: 'Invented checklist'` |
| A document left out (`madeFrom.skip(1)`) | Both catalogue tests that check the documents, and the Sidewinder screen test. `Expected: exactly 2 matching candidates … Found 1` |

## Gate line (`python3 -I tools/gate.py M7`)
- **Before:** `M7 PRE-22b: NOT PROVEN`, `M7 PRE-23: NOT PROVEN`, `M7: 35 requirements, 11 not proven`.
- **After:** PRE-22b in 3 test files, PRE-23 in 2, `M7: 35 requirements, 9 not proven`.

## The pictures
They are in `docs/step-7/trip-device-run/` (`ed49905`): the shipped Sidewinder through the real catalogue, 412 × 915, the Roboto of the Flutter SDK, then looked at with Read.
- `wave1-d-about-sidewinder-100.png`: everything fits on one screen. The PROTEC line reads "This document prints no revision."; KISS reads "Revision: MSL 72.161 …".
- `wave1-d-about-sidewinder-200.png`: scrolled to the end. Every line wraps whole, nothing is cut.
- `wave1-d-about-longest-language.png`: Polish at 200%, the longest of the five. Whole words, nothing cut.
- `wave1-d-home-row.png`: the row "Predive Checklist / Checklist" with its chevron, one touch target. No version on the row.

Two things I saw in the pictures that are not part of this task:
- The bar's back arrow does not grow at 200%. It is the shared bar, the same on every screen.
- The list title stays "Predive Checklist" in de, es and pl, because the shipped file holds only English.

## Existing tests corrected, each with its reason
- **`test/ui/home/home_screen_test.dart`:**
  - Two tests asserted D44 (b), "the rows of the lists open nothing". D86 (c) replaces that.
  - Their names changed. `onTap isNull` became `isNotNull`. "No tap action" became a button with a tap and its hint. "Tap leaves the home screen" became "tap opens the About tab of that list".
  - `_FailingCatalogue.about` was added.
- **`test/navigation/app_navigation_test.dart`:** the table of routes now has seven route files ("six" became "seven"), with `AboutRoutes.about: AboutRoute` and `AboutRoute(1)` in its arguments.
- **`test/ui/screens_test.dart`:** `AboutRoute(1)` added to `_sampleArguments`. Its test requires arguments for every route.

## New texts (prefix `about`, after `homeReadFailed`, in the five files)
- **The texts:**
  - `aboutTitle` "About": line 223 names an "About" tab.
  - `aboutLoading`, `aboutReadFailed`, `aboutGone`: the states of the screen.
  - `aboutVersion` "Version {version}" and `aboutMadeFromHeader` "Made from these documents".
  - `aboutRevision` "Revision: {revision}" and `aboutNoRevision` "This document prints no revision.".
  - `aboutRevisionNotDecided`, `aboutDocumentNotDecided`, `aboutNoDocument`.
  - `aboutOpenHint` "Show its version and the documents it was made from".
- **Sources:**
  - The descriptions of `aboutTitle`, `aboutVersion`, `aboutMadeFromHeader`, `aboutRevision`, `aboutNoRevision` and `aboutOpenHint` quote line 223.
  - `aboutNoRevision` also cites the sheet's "Revision: none printed".
  - `aboutNoDocument` cites checklist-format "lists[]"; `aboutGone` cites D48 (d); `aboutReadFailed` cites D44 (e).
  - The two "not decided yet" texts reuse the words of `homeTitleNotDecided`.
- **Drafts:** French follows the typography test. The de, es and pl texts carry the "to be reviewed by independent agents" note.

## FOR THE DEVICE TESTER
1. Open the application and scroll the home screen to "Checklists of the application". Photograph the row "Predive Checklist" with its chevron.
2. Touch the row. The "About" screen opens with the title, "Checklist", the draft notice, "Version 1", "Made from these documents", PROTEC with "This document prints no revision." and KISS with its revision. Photograph it.
3. Set the font to the largest size and photograph it again, scrolled to the end. Set the phone to Polish and photograph it once more.
4. With TalkBack, swipe through the screen: the heading, then each line once, each document read as one item. On the home row TalkBack should say the title, the kind and the hint.
5. Press back: you are on the home screen again.
6. Confirm no other screen shows "Version" (the run screen, history, a record).

## Decisions taken
- **Data:** the tab is a new catalogue method, not a field of `CatalogueList`, so the home data never carries the version.
- **Bar title:** "About" (line 223's word), with the list title as the first heading in the page.
- **Order of the lines:** title, kind, draft notice, version, documents.
- **Home row:** one screen-reader target, like the unit cards, with a chevron.
- **Words not decided:** for a name or revision left open, "not decided yet" without the question number, as the home screen does.
- **Version:** shown as a plain number (no locale formatting).
- **Placement of the texts:** the keys go after `homeReadFailed`, to stay away from the other tasks' prefixes.
- **Pictures:** Polish was the longest of the five languages.

## What I did not do
- No link from the run screen's menu (the map says it is optional, and `lib/ui/run/**` is not mine).
- No test of an undecided version (see the false premise above).
- **Shared files touched beyond "one line":** `lib/navigation/app_navigation.dart` and `test/ui/screen_cases/all_cases.dart` each needed an import line as well as their one line. I also changed `test/support/app_fixtures.dart`, `test/support/units_fixtures.dart`, `test/navigation/app_navigation_test.dart` and `test/ui/screens_test.dart`, as listed above. These may meet tasks A and B at the merge.

## Questions for Arnaud
None.

<br>

**Branch and commits:** worktree `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_b311784e-061-3`, branch `worktree-wf_b311784e-061-3`, from c6ec7f5. Commits: `f76c04d`, `4432036`, `908abef`, `dad4791`, `61118b8`, `ed49905`. `git status --short` is empty.

**`tools/check.sh`:** exit 0 before any change. On `ed49905`: "coverage: 18219 of 18765 lines = 97.09% (minimum 85%)", then "02:09 +10: All tests passed! / PASS", exit 0.

**Scratch folder:** `/tmp/claude-1000/s/999080772659/scratchpad/wave1-d`. It holds the logs, the pictures and one copy of the project with its picture test; I deleted the copy's `build` and `.dart_tool`.
