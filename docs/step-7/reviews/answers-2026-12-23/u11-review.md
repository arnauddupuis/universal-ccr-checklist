# U11 and the README: review

Saved by the main session on 2026-12-23 from the result of the run wf_0894825a-686, whole. Verdict: merge.

---

FIRST: STATEMENTS THE REPOSITORY SHOWS TO BE FALSE
1. README.md, "Building and checking": "Flutter 3.50.1 with Dart 3.14.0, the versions that the plan names ... and that `tools/check.sh` checks before anything else". This is false. In tools/check.sh the version step ("== the tools the plan names", line 99) is the third step. It comes after "facts of the project" and after the new Apache-header step, which runs the Python tests and the header check first.
2. The implementer's report says check.sh line 48 is "unchanged". It is changed: its comment "(where the notice must appear: question U11)" was cut to "# PLAT-29" (diff of cf354b8). The grep itself is unchanged, and PLAT-29 is still proven.
3. The brief assumes that "the kept files (test/**/kept/**)" are data. One of them is hand-written Dart source: test/data/db/kept/kept_file_test.dart. The exclusion `^test/(.*/)?kept/` in tools/license_headers.py changes the result for that file only, because .sqlite and .json are not covered kinds anyway. So the README's "at the top of every source file" is not true for this file. Arnaud's literal answer ("yes" to "does every source file get the Apache header?") is not met for it either.

VERDICT: merge. None of the brief's reasons to stop applies. Items 1 and 3 should be corrected in README.md before the next push to GitHub (see "Should be corrected").

WHAT I REVIEWED
- Branch u11-notice-headers-readme, commits 12ea030..675600b: f879f35, d198ba4, 25a82ad, cf354b8, 66352e8, 675600b.
- Read in my own worktree, /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_0894825a-686-2, detached at 675600b (checked with rev-parse).

TOOLS/CHECK.SH (run once, in the background, with TMPDIR in my scratch folder)
- git status --short before: empty. After: empty.
- Last lines:
  - "Ran 17 tests ... OK" (the header step)
  - "07:00 +8564 ~1: All tests passed!"
  - "coverage: 20361 of 20964 lines = 97.12% (minimum 85%), 201 files under lib/, 8 excluded"
  - "02:51 +10: All tests passed!" (integration tests on the Linux target)
  - "PASS"
  - "exit 0"
- `python3 -I -B tools/gate.py M0`: "M0: 19 requirements, 0 not proven". PLAT-29 is named by test/ui/about/application_about_screen_test.dart.

MUST BE CORRECTED BEFORE THE MERGE
None.

SHOULD BE CORRECTED (LATER, ideally before a push, since README.md is the public page)
S1. README.md, "Building and checking": the words "before anything else" are false (item 1). Fix: say "checks them" or "checks them in one of its first steps".
S2. kept_file_test.dart: hand-written test code, without the header. The README says "at the top of every source file".
- Recommended fix: remove the `^test/(.*/)?kept/` exclusion. Its only effect is this file, and D30/D31 protect the kept data files, not their writer. Then add the header to the file with the script and update the matching case in test_the_kinds_left_out.
- Otherwise, narrow the README sentence. This is the main session's choice (D20).
S3. The state of the project is not the first thing a reader of README.md learns. Before "## State of the project" come a paraphrase, two quotes and the disclaimer. Fix: put one line right under the title ("In development, no version released; the checklists are drafts not validated by Arnaud") and keep the section as it is.
S4. tools/workflows/*.js: 123 scripts now start with a comment block before `export const meta`.
- Neither the implementer nor I could check that the Workflow tool accepts this.
- Fix: run one headered script before relying on it. If it fails, exclude tools/workflows/ in EXCLUDED and remove the header there (one mechanical commit).
S5. A gap in the script (my fault 3). Moving the "#!" line of tools/gh-perso.sh below the header leaves "check" at exit 0: `state()` only looks for the header at line 0 when line 0 is not "#!". Without a first-line "#!", the script runs under whatever shell starts it.
- Fix: in check mode, report any file that has a "#!" line anywhere other than line 1, and add a test.
S6. A gap in the script (my fault 4): nothing stops a header from being added to an excluded file.
- I added the header to kept_file_test.dart and a comment line to app_en.arb: `license_headers.py check` gave exit 0.
- gen-l10n would catch the ARB file. Nothing would catch the kept or docs files.
- Fix (optional): in check mode, report a header found in a file that is not covered.
S7. The About screen shows "Application version 1.0.0" (from pubspec "1.0.0+1"), while README.md says "No version is released". This is true as the package's version name, but it may read as a release. It is presentation (the main session decides); possibly give pubspec a 0.x version until the release.
S8. NOTICE and third-party licences. I listed the root folder of each of the 122 packages in .dart_tool/package_config.json other than the project: none has a NOTICE* file. Licence section 4(d) therefore asks for nothing more in NOTICE.
- Not verified: the attribution terms of the MIT/BSD licences of the packages, the Flutter engine and the Android libraries Gradle adds.
- These belong to plan M12 ("Licences"; map U11 cites build-test.md:180, showLicensePage from the About screen). Nothing to do in this round.
S9. The "file:line" citations of lib/ in docs/ are now off by 14 lines: 182 citations in 59 files, a count I confirmed. They are not rewritten, as the brief says. The source comments that cite line numbers point at third-party files or test fixtures; none points at a project file.

THE HEADER
- Text: every comment form gives exactly LICENSE lines 195 to 202, with "Copyright 2026 Arnaud Dupuis" in place of the template line and LICENSE's indentation removed: "//" for Dart, Kotlin, Gradle and JS, "#" for Python and shell, "--" for schema.drift. I compared it line by line with `cat -A` of LICENSE.
- My own proof over `git show 25a82ad`:
  - numstat: all 690 files are "14 0".
  - Hunks: 690, one per file; 675 at "@@ -0,0 +1,14", 15 at "@@ -1,0 +2,14" (the 11 Python and 4 shell files with "#!").
  - Added lines: each header line appears 646 times as "//", 43 as "#", 1 as "--"; 690 blank lines (exactly one per file).
  - No mode change, rename or new file.
- My own listing of covered kinds (tracked .dart, .py, .sh, .kt, .kts, .js, .drift): two files have no header, docs/step-7/k14-device-probe/signs.sh (excluded, docs) and test/data/db/kept/kept_file_test.dart (see S2). No tracked generated, kept, docs, input_data or .claude file has the header. Generated files are git-ignored and untracked.
- Library files: a Dart file with a `///` doc and `library;` (lib/core/numbers/decimal_formatter.dart) gets the header first, then a blank line; analysis passes.
- No Python file has a PEP 263 encoding line.
- Idempotence: in a scratch copy, "check" gave exit 0 and "write" said "header added to 0 files", with no git change.
- kept files: sha256 of every file under test/**/kept/ is the same before and after the check (7 files).
- Generated checklists: tools/content/generate.py from 12ea030 and from 675600b produce byte-identical files (app-texts 1ffa7f86…, cell-types bede4f95…, sidewinder 46b6edd0…), equal to what check.sh generated in my worktree.
- Unchanged: input_data/, docs/, drift_schemas/, assets/, linux/ and .claude/ have no diff.
- Tests not weakened: across the range, lines are removed only in README.md, settings_routes.dart, settings_screen.dart, settings_cases.dart, settings_reminders_test.dart and check.sh, and each removal is a changed comment or import list. The three test files only gain expectations.

THE ABOUT ENTRY
- Reached: a last row "About" in the settings (key openApplicationAbout) opens /settings/about.
- The screen shows, in order: applicationName, the version (FLUTTER_BUILD_NAME; I checked flutter_tools flutter_command.dart:1115 and build_info.dart:1107), copyrightNotice, the licence line, and the reused disclaimerText. app_en.arb holds disclaimerText as exactly the sentence of REQUIREMENTS.md line 11.
- New ARB keys are drafts in all five files. fr says "Draft, not validated by Arnaud"; de, es and pl add "to be reviewed by independent agents". The four keys are also in app_texts_keys_without_block.txt.
- The constant is tested equal to the NOTICE line, and is the only copyright line in the code.
- Screen cases were added to settings_cases.dart, so screens_room_test (100% and 200%, five languages), screens_test and version_only_on_about_test read the screen. All passed in my run.
- The application does not behave differently anywhere else: the diff of lib/ is the route, the screen and the settings row, plus headers.
- NOT RUN: the screen on a device (pictures at phone width, 100% and 200%, in French and German). This goes to the device-tester, and the main session looks at the pictures.

README.md, CLAIM BY CLAIM (quotes checked character for character with a script against REQUIREMENTS.md)
- Line 6 quote, line 7 quote, line 11 sentence, line 32 example "Draft, not validated: do not use it for a dive", line 35 Offline first, line 38 Languages, line 58 storage: all exact, at the lines given.
- Line 31 (Android 14.0, API 34), line 179 (warnings on the home screen, during the checklist, as a notification), line 203 (the other five units), line 223 (About tab): correct.
- "One unit is drafted today: the Sidewinder, docs/content/sidewinder.md; not validated": true. No content sheet has a "## Validation" part.
- "The other units have no content sheet": true. docs/content holds sidewinder.md, cell-types.md, app-texts.md and FORMAT.md.
- Draft notice on screens: homeDraftNotice is used through draft_notice.dart (home, cells, history, reminder lists, About tab).
- Features. Each line maps to code:
  - disclaimer: lib/ui/disclaimer
  - units with archive: lib/ui/units
  - cells, change and remove: lib/ui/cells
  - run header with editable date and time: run_rows.dart:824
  - timers with alerts in the background: lib/platform/notifications
  - worksheet: worksheet_part.dart, rules/computed.dart
  - closing with abort reason and cancel, and the reminder lists with a free timer: lib/ui/run_closing, lib/ui/reminder_lists
  - redo offer: redo_offer_box.dart
  - history read-only: lib/ui/history
  - settings, the rows listed: settings_screen.dart keys
  - About
  I found no feature claimed that the code does not show.
- "Planned": no dates and no promises; each item comes from REQUIREMENTS.md (wizard line 55/166, export/import line 7/156-157, photo import, statistics, Google Play line 32).
- The words "positive check" come from REQUIREMENTS.md line 169.
- Privacy:
  - The main manifest has only RECEIVE_BOOT_COMPLETED and SCHEDULE_EXACT_ALARM.
  - The debug and profile manifests keep INTERNET.
  - check.sh line 74 fails on INTERNET in the main manifest.
- Build: "signed with the debug key" is true (build.gradle.kts:54). check.sh needs xvfb-run and jq, which is true. It also needs git (the header check uses git ls-files); the README does not say so (minor).
- False or too wide: "before anything else" (S1) and "every source file" (S2).
- No e-mail address, no URL other than repository links, no badge, no screenshot, no claim of safety.
- The first line ("A digital pre-dive checklist ...") is a paraphrase, not a quote. It holds no domain claim.

MY FAULTS AND WHAT CAUGHT EACH (in a scratch copy, deleted afterwards)
1. A new lib/zz_fault.dart without a header: caught by `license_headers.py check` ("no Apache License header", exit 1). check.sh fails at line 97.
2. The year changed to 2025 in the header of lib/main.dart: caught ("a header that is not the one ...", exit 1).
3. The "#!" of tools/gh-perso.sh moved below the header: NOT caught (exit 0). See S5.
4. A header added to the kept test file, and a comment added to app_en.arb: not caught by the header check (exit 0). See S6.
5. NOTICE year changed to 2027: caught. Check lists 692 lines (exit 1), one Python test fails, and check.sh's `only NOTICE` line and the Dart constant test would fail as well.
6. The About row removed from the settings: caught (application_about_screen_test.dart and settings_screen_test.dart fail).
7. The licence text changed on the screen: caught (application_about_screen_test.dart, all five language tests).

NOT REVIEWED
- The device run.
- The quality of the de, es and pl drafts.
- Whether the Workflow tool accepts headered scripts (S4).
- The third-party licence terms beyond NOTICE files (M12).

QUESTIONS FOR ARNAUD
None.
