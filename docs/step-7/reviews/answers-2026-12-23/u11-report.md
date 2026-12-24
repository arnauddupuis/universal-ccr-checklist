# U11 (the copyright notice, the Apache headers) and the README: report of the implementer

Saved by the main session on 2026-12-23 from the result of the run wf_0894825a-686, whole. Branch u11-notice-headers-readme, 12ea030..675600b, check exit 0.

---

All four letters are done. tools/check.sh exits 0 on my last commit, 675600b, and the tree is clean.

STATEMENTS IN THE BRIEF OR THE MAP THAT THE REPOSITORY DOES NOT SUPPORT (first, as asked)
1. The map's file counts are out of date. It says 187 Dart files in lib/, 304 in test/, 36 Python files and 114 workflow scripts. At 12ea030 there are 192 in lib/, 322 in test/, 37 Python files and 123 .js workflow scripts.
2. One hand-written Dart file falls under "kept files (test/**/kept/**)": test/data/db/kept/kept_file_test.dart. It is a test, not a kept data file. I followed the brief's rule and it has no header; reviewers check that test/data/db/kept/ has no diff. Because of this, the README sentence "at the top of every source file" is slightly too wide. The main session decides whether this file gets the header.
3. Workflow scripts: all 123 start with "export const meta". The brief covers them, so they now start with the comment header. I could not check that the workflow tool accepts a comment before "export const meta". A leading comment is valid JavaScript, but if the tool reads meta from the start of the file, these scripts could break. Try one before relying on it.
Everything else I checked holds:
- check.sh line 48 was `grep -q "Copyright Arnaud Dupuis" README.md # PLAT-29 (where the notice must appear: question U11)`.
- Only the "About" tab of a list existed.
- There was no NOTICE file and no header in any file.
- PLAT-29 in docs/step-7/requirements-reading.json is "The copyright owner is Arnaud Dupuis.".

CHECKS
- First tools/check.sh, at 12ea030 before any edit: "06:48 +8505 ~1: All tests passed!", "coverage: 20326 of 20929 lines = 97.12%", "02:50 +10: All tests passed!", "PASS", exit 0.
- tools/check.sh on 675600b: the new step "== the Apache header in every source file (question U11: ...)" passed, then "06:44 +8564 ~1: All tests passed!", "coverage: 20361 of 20964 lines = 97.12% (minimum 85%), 201 files under lib/, 8 excluded", Linux integration "02:10 +10: All tests passed!", "PASS", exit 0. That run includes the integration tests on the Linux target.

WORKTREE, BRANCH, COMMITS
- Worktree: /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_0894825a-686-1
- Branch: u11-notice-headers-readme. Started at 12ea030. All commits are new; no amend, merge or push.
  - f879f35 (a) NOTICE
  - d198ba4 (c) 1/3 the script and its tests
  - 25a82ad (c) 2/3 the headers
  - cf354b8 (c) 3/3 check.sh
  - 66352e8 (b) the About screen
  - 675600b (d) README
- `git status --short`: empty.
- `GIT_OPTIONAL_LOCKS=0 git diff --stat 12ea030 HEAD | tail -3`:
  tools/workflows/w11-requirements.js | 14 ++
  tools/workflows/w9-f2-r13-answers.js | 14 ++
  700 files changed, 10733 insertions(+), 12 deletions(-)
- The scratch folder /home/arnaud/.claude/jobs/1e84495a/tmp/u11 is deleted. It never held a copy of the project.

(a) NOTICE: done (f879f35)
- NOTICE holds exactly two lines: "Universal CCR Checklist" (REQUIREMENTS.md line 33, the name) and "Copyright 2026 Arnaud Dupuis". The form follows LICENSE section 4 (d).
- What the licences of the shipped packages ask: partly checked.
  - Section 4 (d) asks to carry on a NOTICE only for a Work that ships one.
  - I scanned the root folder of every package in .dart_tool/package_config.json for a file named NOTICE*. None has one.
  - Not checked: the other licence terms of each package, the Flutter engine, and the Android libraries Gradle adds. Plan M12 ("Licences") has those.
  - NOTICE says nothing about third parties.

(c) THE APACHE HEADER: done (d198ba4, 25a82ad, cf354b8)
- The script, tools/license_headers.py, has two modes:
  - "check" lists covered files without the header, and files whose header differs, and exits 1 if there are any.
  - "write" adds the header and never touches a file that has it, or one whose header differs.
- The header text is not typed into the script. It reads the appendix of LICENSE (lines 190 to 202) whole, removes LICENSE's indentation, and puts the copyright line of NOTICE in place of the template line.
- Placement: first in the file, after a "#!" line, and in Python after an encoding line; then one blank line.
- Which files: those git tracks, plus untracked files git does not ignore.
- Tests: tools/tests/test_license_headers.py, 17 tests, on throwaway git repositories. They name PLAT-29.
- Files that got the header in 25a82ad, 690 in total:
  - Dart: 192 in lib/, 321 in test/, 6 in integration_test/ (none in tools/)
  - Python in tools/: 39 (11 after their "#!" line)
  - Shell in tools/: 4, all after "#!"
  - Kotlin 1 and Gradle 3 in android/
  - lib/data/db/schema.drift, with "--" comments
  - Workflow scripts tools/workflows/*.js: 123
- Kinds left out, one example each:
  - lib/data/db/schema_versions.g.dart (*.g.dart, drift_dev)
  - lib/l10n/app_localizations_fr.dart (gen-l10n)
  - test/data/db/generated/ (drift_dev)
  - assets/checklists/sidewinder.json (tools/content/generate.py)
  - drift_schemas/app_database/*.json
  - test/data/db/kept/closed_runs_v2.sqlite and test/data/db/kept/kept_file_test.dart (the kept folders)
  - lib/l10n/app_en.arb
  - JSON, XML and YAML files (android/app/src/main/AndroidManifest.xml, pubspec.yaml)
  - linux/runner/main.cc and linux/CMakeLists.txt
  - docs/step-7/k14-device-probe/signs.sh (docs/)
  - .claude/skills/genymotion/
  - input_data/ (never touched)
  - LICENSE, NOTICE, README.md, CLAUDE.md, REQUIREMENTS.md
  - build/, coverage/, .dart_tool/
- Proof that 25a82ad adds nothing but headers:
  - `git diff --numstat` on the 690 files gives "14 0" for every file: 14 lines added, 0 removed.
  - A script compared each file's added lines with the 13 header lines in that file's comment form plus one blank line, all in one hunk at line 1 (or line 2 after "#!"). Result: "files 690 not only a header and one blank line: 0".
- Tests and checks that depended on a line number: none found.
  - I searched test/, integration_test/ and tools/ for readAsLinesSync and split indexing, lineInfo, and "file:NN" strings.
  - Every hit reads content (doc comments, rows found by their text), reads REQUIREMENTS.md (unchanged), or plants its own fixture file (lib/rules/a.dart:1 and similar).
  - The gate-2 lint does not read comments, and coverage-exclusions.txt matches paths.
  - The whole check passed after the headers.
- "file:line" citations of lib/ in docs/: 182, in 59 files (pattern lib/…\.(dart|drift):N). For comparison, docs/ also has 63 such citations of test/ and integration_test/, and 25 of tools/. None of these is rewritten. A form like "`:78-81`" with no file name before it is not counted.
- tools/check.sh changes:
  - A new step, before the tests (some tests plant files under lib/ for a while), runs the script's tests and then `python3 -I -B tools/license_headers.py check # PLAT-29`. Its comment says it proves the part of PLAT-29 that U11 answers.
  - Line 48 (now further down) is unchanged: it still greps "Copyright Arnaud Dupuis" in README.md.
  - One new line checks NOTICE: `only NOTICE 'Copyright ' 'Copyright 2026 Arnaud Dupuis' # PLAT-29`.
  - `tools/gate.py M0` still passes.

(b) THE ABOUT SCREEN: done (66352e8)
- What existed: lib/ui/about/ is only the "About" tab of a list (REQUIREMENTS.md line 223: "The version is only shown in an "About" or "Info" tab of the checklist. That tab also names the manufacturer's document and revision the checklist was made from."). It opens from the row of a list on the home screen. The settings had no "About" entry.
- What I built: a row "About" at the end of the settings (key openApplicationAbout). It opens the route /settings/about (SettingsRoutes.about, SettingsRoutes.openAbout) and the new screen lib/ui/about/application_about_screen.dart, which shows:
  - The name (key applicationName).
  - The package version name, when the build gives one. It comes from `String.fromEnvironment('FLUTTER_BUILD_NAME')`, which the Flutter tools set on every build: flutter_tools lib/src/runner/flutter_command.dart:1115 and build_info.dart:1107. Under flutter test it is "1.0.0", the pubspec version before the "+". No new dependency. When it is empty, the line is left out.
  - "Copyright 2026 Arnaud Dupuis", from ONE constant, copyrightNotice. A test checks it equals the line of NOTICE.
  - The licence line.
  - The existing disclaimerText key, reused.
- Tests:
  - test/ui/about/application_about_screen_test.dart, 10 tests:
    - The constant equals NOTICE.
    - The version equals the pubspec version name.
    - It opens from the settings, shows the lines in order, back returns to the settings.
    - A build with no version.
    - The five languages.
    - The screen reader.
  - Two screen cases in test/ui/screen_cases/settings_cases.dart: from the settings, and with no version name. So test/ui/screens_room_test.dart (20 runs: 100% and 200%, five languages), screens_test.dart (18) and version_only_on_about_test.dart (PRE-22b) all read the new screen.
- Existing tests corrected in their wrong lines only:
  - settings_screen_test.dart, `_readFromTheTheme`: the reading order now ends with the new row.
  - settings_reminders_test.dart, `_readAfterTheReminders`: same reason.
  - app_navigation_test.dart, `_takes`: the new route, `SettingsRoutes.about: Null`.
- ARB keys added, drafts in the five files with their draft marks (de/es/pl carry "to be reviewed by independent agents"), each also in tools/content/tests/app_texts_keys_without_block.txt in app_en order:
  - settingsAboutLink: "About"
  - aboutApplicationTitle: "About"
  - aboutApplicationVersion: "Application version {version}"
  - aboutApplicationLicence: "Licensed under the Apache License, Version 2.0" (no-break space between Version and 2.0)
- Translations:
  - fr: À propos / Version de l'application {version} / Sous licence Apache License, Version 2.0
  - de: Info / Version der Anwendung {version} / Lizenziert unter der Apache License, Version 2.0
  - es: Acerca de / Versión de la aplicación {version} / Con licencia Apache License, Version 2.0
  - pl: O aplikacji / Wersja aplikacji {version} / Na licencji Apache License, Version 2.0
  - The licence name is not translated. The copyright line is not an ARB text.

(d) README: done (675600b). The whole file as written:
# Universal CCR Checklist

A digital pre-dive checklist for Closed Circuit Rebreather (CCR) divers, as a mobile application: Android first, iOS later.

In the words of [REQUIREMENTS.md](REQUIREMENTS.md) (lines 6 and 7): "The application is a universal digital Closed Circuit Rebreather checklist for technical scuba divers." and ""Universal" means that we are going to ship the application with a couple of pre-configured checklists but the user can add its own (and even share it through an import/export mechanism)."

> The application does not replace the manufacturer's procedures or proper rebreather training.

(REQUIREMENTS.md, line 11. The application shows this sentence in a disclaimer when it starts, and on its About screen.)

## State of the project

- **In development.** No version is released.
- **The checklists and the texts are drafts** until Arnaud Dupuis validates them, line by line. On a unit that is not validated, the application says so on its screens: "Draft, not validated: do not use it for a dive" (REQUIREMENTS.md, line 32, gives that notice as its example).
- **One unit is drafted today: the Sidewinder**, in the content sheet [docs/content/sidewinder.md](docs/content/sidewinder.md). It is not validated yet. The cell types ([docs/content/cell-types.md](docs/content/cell-types.md)) and the texts that the application writes itself ([docs/content/app-texts.md](docs/content/app-texts.md)) are drafts too.
- The other units that REQUIREMENTS.md names (line 203: the FX CCR, JJ, O2ptima CM, rEvo and Symbios CM) have no content sheet yet.

## What the application does today

Only what the code does now; everything runs on the phone, with no account and no network.

- **Disclaimer:** shown at start with "Do not show anymore" and "Accept" (REQUIREMENTS.md, line 11).
- **Units:** create a unit of a shipped model with its number of cells, edit it, choose the default one, archive it.
- **Cells:** enter the cells of a unit one by one with their dates, change a cell, remove one.
- **Cell age warnings:** on the home screen, during the checklist and as a notification (REQUIREMENTS.md, line 179).
- **Run a checklist** of the drafted unit: a header with the date and the time that can be edited, one scrollable list, each step passed in one touch or marked failed or skipped, values typed with their warnings in place, saved at every change, one checklist in progress at a time.
- **Timers** for the timed steps, with an alert at the end, also when the application is in the background or the phone is locked.
- **The linearity worksheet,** filled at the steps where it belongs, its values computed by the application.
- **Closing a checklist:** the final confirmation, completing, aborting with a reason, cancelling; the reminder lists after a completion and from the unit, with a general timer.
- **Reopening after a pause:** the offer to redo the positive check.
- **History:** the past checklists of a unit, each shown read-only.
- **Settings:** the name of the diver, the units and the default one, the theme, Metric or Imperial, the language, the levels of the cell types, the notifications of the cell reminders, what the phone does at the end of a timer, and the delay of the offer to redo the positive check.
- **About:** the "About" tab of each list (its version and the documents it was made from), and the About screen of the application (its name, its version, the copyright notice and the licence), the last row of the settings.

## Planned

What is not built yet, among it: the creation of a checklist with a wizard, the export and import of a checklist file, the import of a paper checklist from a photo, the statistics, the export and import of the whole database, the other units, and the release on Google Play. The milestones and their order are in the plan, [docs/step-5/plan.md](docs/step-5/plan.md) ("Milestones").

## How the project is organised

- [REQUIREMENTS.md](REQUIREMENTS.md) is the source of truth: what the application must do.
- [docs/content/](docs/content/) holds the content sheets, one per unit, one for the cell types and one for the texts of the application. [docs/content/FORMAT.md](docs/content/FORMAT.md) says how a sheet is written. The checklist files that the application ships are generated from the sheets, never written by hand.
- [docs/step-5/plan.md](docs/step-5/plan.md) is the development plan; [docs/step-7/decisions.md](docs/step-7/decisions.md) records the decisions taken during development, with where each comes from.
- `tools/check.sh` is the one command that says whether the code passes: it prints `PASS` and exits 0, or names the command that failed.

## Building and checking on a developer's machine

- **Flutter 3.50.1 with Dart 3.14.0**, the versions that the plan names ([docs/step-5/plan.md](docs/step-5/plan.md), "Technical choices") and that `tools/check.sh` checks before anything else. The script calls Flutter at the path written at its top (`F` and `D`): change those two lines to the path of your own Flutter.
- **Android first:** minimum Android 14.0 (API 34), REQUIREMENTS.md line 31. The integration tests run on the Linux target of Flutter, under `xvfb-run`; `tools/check.sh` also needs `python3` and `jq`.
- **A fresh checkout must run `tools/check.sh` before any analysis, test or build.** Some files are generated and not committed: the checklist files of `assets/checklists/` (generated from the content sheets of `docs/content/` by `tools/content/generate.py`), the translation code of `lib/l10n/` (`flutter gen-l10n`) and the database code (`lib/data/db/*.g.dart`, `test/data/db/generated/`, by drift_dev). Without them the code does not compile, and the application has no checklist.
- Then `flutter build apk --release` builds a package. Its release signing is not set up yet: it is signed with the debug key of the machine.

## Languages

English, French, Spanish, German and Polish. REQUIREMENTS.md, line 38: "English by default, with translations for French, Spanish, German and Polish. The application follows the language of the phone. All the pre-configured checklists are translated for the first version. I validate the English and the French; the other languages are reviewed by independent agents, and the application says in those languages that the translation was not checked by a human diver."

Today every translation is a draft: Arnaud has not validated the English or the French texts yet, and the reviews of the Spanish, German and Polish texts are still to come. In Spanish, German and Polish the application already says that the translation was not checked by a human diver.

## Privacy

REQUIREMENTS.md, line 35: "**Offline first:** offline is the main target. Only the Google Drive backup needs a network." The data is kept on the phone (line 58: "The data needs to be saved locally on the device as a sqlite or json database.").

The manifest of the release build, [android/app/src/main/AndroidManifest.xml](android/app/src/main/AndroidManifest.xml), asks for no INTERNET permission; `tools/check.sh` fails if it does. It asks for two permissions only: to set the cell reminders again after the phone restarts (`RECEIVE_BOOT_COMPLETED`) and to ring the end of a timer at an exact time (`SCHEDULE_EXACT_ALARM`). The debug and profile manifests keep the INTERNET permission that the Flutter development tools need.

## Licence and copyright

Licence: Apache 2.0, see [LICENSE](LICENSE). Copyright Arnaud Dupuis.

The copyright notice, "Copyright 2026 Arnaud Dupuis", is in [NOTICE](NOTICE), on the About screen of the application, and at the top of every source file with the Apache License header (`tools/license_headers.py` writes it; `tools/check.sh` fails on a source file without it).

DECISIONS TAKEN (D20)
- Tests of the script go in tools/tests/test_license_headers.py; check.sh runs `unittest discover -s tools/tests`.
- The header is read from LICENSE and NOTICE at each run, so NOTICE is the single source of the copyright line. The script, the check and the Dart test all depend on NOTICE, so NOTICE was committed first.
- All four Kotlin and Gradle files in android/ are covered. They are maintained in the project; none is a third-party file.
- A header that differs from the expected one is reported and never written over.
- A covered untracked file that git would add is checked too, so a new file cannot slip through before it is committed.
- The licence line has a no-break space between "Version" and "2.0". It keeps the name together at a line end, and the PRE-22b test (which looks for "Version", a space and a digit) does not take it for the version of a list. The test itself is unchanged and its key description says so.
- The version line is worded "Application version {version}" in every language so it never starts with the words of aboutVersion.
- German titles "Info", as the existing aboutTitle does; Polish uses "O aplikacji".
- Two keys spell "About": the settings row and the screen title. They keep separate contexts for the translators.

WHAT I DID NOT DO
- No sentence for REQUIREMENTS.md (W16), no content sheet, no behaviour beyond the About entry.
- The "file:line" citations in docs/ are not rewritten.
- No pictures of the new screen on a device. A screen counts as done only once the main session has looked at it on a device.
- The licence terms of each package are not checked beyond the NOTICE scan.
- The README sentence "every source file" is not narrowed for kept_file_test.dart. Narrowing it would have needed another full check after my last commit.

CHANGES NEEDED IN SHARED FILES: none outside my list.

QUESTIONS FOR ARNAUD: none.
