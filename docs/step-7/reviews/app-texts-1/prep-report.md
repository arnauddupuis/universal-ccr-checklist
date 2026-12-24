# Texts wave, the preparation: report of the implementer

Saved by the main session on 2026-12-24 from the result of the run wf_53cfa17f-81c, whole. Branch texts-wave-prep, bb04719..7291a0a, check exit 0.

---

All three letters are done and committed on branch texts-wave-prep. tools/check.sh exits 0 on the last commit (7291a0a) and the tree is clean.

FIRST: WHAT THE CODE PROVED FALSE OR OUT OF DATE
1. The block count in the review and in D117 (d) is out of date. Both say 637 new blocks, TX20 to TX656. The list tools/content/tests/app_texts_keys_without_block.txt now holds 666 keys: rounds T1 and T2 added keys after Task 0. My probe wrote 666 blocks, up to TX685. The drafters' brief should use 666, from TX20 to TX685.
2. The brief says "find how the application remembers which text was accepted". This is already built (decision D10): a version number. The code comment above it still called U9 "not decided"; Arnaud has answered it, so I corrected the comment.
3. The About screen (decision D121) shows the same key, disclaimerText. Its doc comment calls it "the sentence of the disclaimer". It now shows all four statements. lib/ui/about is not my file, so its comment still says "the sentence" (see "What I did not do").

tools/check.sh
- First run, before any change, at bb04719: exit 0. It ended "02:48 +10: All tests passed!", "PASS", "exit 0". Content tests: "Ran 477 tests". Flutter: "+8564 ~1: All tests passed!". The integration tests on Linux ran: "+10: All tests passed!".
- Last run, on 7291a0a: exit 0. It ended "02:06 +10: All tests passed!", "PASS", "exit 0". Header tests: "Ran 21 tests". Content tests: "Ran 485 tests". Flutter: "06:40 +8569 ~1: All tests passed!". Integration tests on Linux: "+10: All tests passed!".
- Logs: /home/arnaud/.claude/jobs/1e84495a/tmp/texts-prep/check-first.log and check.log.

WORKTREE AND COMMITS
- Worktree: /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_53cfa17f-81c-1. Branch: texts-wave-prep. Started from bb04719.
- 5e567d2 (a): the tests of the tie's failures run on an invented fixture.
- ffed973 (b): the disclaimer is the text of TX1, and a changed text is shown again.
- 7291a0a (c): the header script.
- git status --short: empty.

GIT_OPTIONAL_LOCKS=0 git diff --stat bb04719 HEAD
 lib/l10n/app_de.arb                              |   4 +-
 lib/l10n/app_en.arb                              |   4 +-
 lib/l10n/app_es.arb                              |   4 +-
 lib/l10n/app_fr.arb                              |   4 +-
 lib/l10n/app_pl.arb                              |   4 +-
 lib/ui/disclaimer/disclaimer_screen.dart         |   4 +
 lib/ui/disclaimer/disclaimer_view_model.dart     |  13 +-
 test/data/db/kept/kept_file_test.dart            |  14 +++
 test/l10n/localization_test.dart                 |  39 ++++--
 test/support/disclaimer_text.dart                |  48 ++++++++
 test/ui/about/application_about_screen_test.dart |  14 ++-
 test/ui/disclaimer/disclaimer_test.dart          | 144 ++++++++++++++++++++++-
 tools/content/tests/test_app_texts_tie.py        | 144 ++++++++++++++++++-----
 tools/license_headers.py                         |  23 +++-
 tools/tests/test_license_headers.py              |  61 ++++++++--
 15 files changed, 454 insertions(+), 70 deletions(-)

(a) DONE, commit 5e567d2
- The tests of TheTieFails now run on a small invented sheet, ARB file and list, written in a temporary folder:
  - TX1 is the one known difference, held in its own fixture.
  - TX2 is tied to its key, with one placeholder.
  - One key has no block and is listed.
- The fixture is FIXTURE_SHEET, FIXTURE_ARB, FIXTURE_LIST and FIXTURE_KNOWN in tools/content/tests/test_app_texts_tie.py.
- The three tests the brief named (a key without a block that is not listed; a known difference that no longer differs; a difference that is not known) now use this fixture. So do the two that the review's S1 also named: one character changed, and placeholders that differ.
- New tests on the fixture:
  - the fixture passes;
  - the end state of the wave passes: every key named by a block, the list empty, no known difference;
  - a known difference named for another block;
  - a known difference that no block names;
  - a Placeholder line that differs;
  - a block naming a key the ARB does not have;
  - a key named by two blocks;
  - a key listed twice.
- The checks on the real files stay: the class TheTie, plus test_the_real_files_pass, which now passes the real files explicitly.
- Proof, in a copy under my scratch folder (deleted since):
  - My script wrote a block for each of the 666 listed keys, its Text copied from app_en.arb, with Placeholder lines, up to TX685. It emptied the list. KNOWN_DIFFERENCES is {} since (b).
  - `sheet.py check app-texts.md`: exit 0.
  - The whole content suite there: "Ran 485 tests ... OK".
  - For contrast, the old test file from bb04719 run in the same copy: "FAILED (failures=7)", including test_a_key_without_block_that_is_not_listed and test_a_difference_that_is_not_known.

(b) DONE, commit ffed973
- English. The text was copied by script (set_disclaimer.py, in my scratch folder) from between the quotes of the "Text:" line of TX1, never retyped. lib/l10n/app_en.arb, disclaimerText, now reads:
  "The application does not replace the manufacturer's procedures or proper rebreather training. Your life is in danger if a checklist is not completed correctly. The application warns of an out-of-range or failed item and records it; a critical warning does not prevent finishing a checklist. Whether you dive your unit or not is your responsibility."
- Proof that it equals TX1: the ARB value and the TX1 Text, without its quotes, were written to two files. `cmp` printed nothing and both are 348 bytes, sha256 721ce62366a8dad8221260b466f5634f72edae9e462df7299d5063f86d556612.
- Its description begins "Draft, not validated by Arnaud." and says it is TX1 copied character for character. The "Arnaud:" line of TX1 was not touched (no file of docs/ changed).
- KNOWN_DIFFERENCES is now {}. From now on the tie holds disclaimerText through the Key line of TX1.

THE FOUR TRANSLATIONS, whole (drafts made by the implementing agent; the words of the first sentence already in each file are kept)
FR: "L'application ne remplace pas les procédures du fabricant ni une formation adéquate au recycleur. Votre vie est en danger si une checklist n'est pas complétée correctement. L'application avertit d'un élément hors limites ou en échec et l'enregistre ; un avertissement critique n'empêche pas de terminer une checklist. Plonger ou non avec votre recycleur relève de votre responsabilité." (The space before ";" is a non-breaking space.)
  1 "The application does not replace ... training." = "L'application ne remplace pas ... au recycleur." (kept)
  2 "Your life is in danger if a checklist is not completed correctly." = "Votre vie est en danger si une checklist n'est pas complétée correctement."
  3 "The application warns of an out-of-range or failed item and records it; a critical warning does not prevent finishing a checklist." = "L'application avertit d'un élément hors limites ou en échec et l'enregistre ; un avertissement critique n'empêche pas de terminer une checklist."
  4 "Whether you dive your unit or not is your responsibility." = "Plonger ou non avec votre recycleur relève de votre responsabilité."
ES: "La aplicación no sustituye los procedimientos del fabricante ni una formación adecuada en rebreather. Su vida está en peligro si una lista de comprobación no se completa correctamente. La aplicación advierte de un elemento fuera de rango o fallido y lo registra; una advertencia crítica no impide terminar una lista de comprobación. Bucear o no con su equipo es su responsabilidad."
  1 (kept) / 2 "Su vida está en peligro si una lista de comprobación no se completa correctamente." / 3 "La aplicación advierte de un elemento fuera de rango o fallido y lo registra; una advertencia crítica no impide terminar una lista de comprobación." / 4 "Bucear o no con su equipo es su responsabilidad."
DE: "Die Anwendung ersetzt weder die Verfahren des Herstellers noch eine angemessene Rebreather-Ausbildung. Ihr Leben ist in Gefahr, wenn eine Checkliste nicht korrekt durchgeführt wird. Die Anwendung warnt vor einem Punkt außerhalb des Bereichs oder einem fehlgeschlagenen Punkt und zeichnet ihn auf; eine kritische Warnung verhindert nicht, dass eine Checkliste abgeschlossen wird. Ob Sie mit Ihrem Gerät tauchen oder nicht, liegt in Ihrer Verantwortung."
  1 (kept) / 2 "Ihr Leben ist in Gefahr, wenn eine Checkliste nicht korrekt durchgeführt wird." / 3 "Die Anwendung warnt vor einem Punkt außerhalb des Bereichs oder einem fehlgeschlagenen Punkt und zeichnet ihn auf; eine kritische Warnung verhindert nicht, dass eine Checkliste abgeschlossen wird." / 4 "Ob Sie mit Ihrem Gerät tauchen oder nicht, liegt in Ihrer Verantwortung."
PL: "Aplikacja nie zastępuje procedur producenta ani właściwego szkolenia z obsługi rebreathera. Twoje życie jest zagrożone, jeśli lista kontrolna nie zostanie wykonana poprawnie. Aplikacja ostrzega o elemencie poza zakresem lub niezaliczonym i zapisuje go; ostrzeżenie krytyczne nie uniemożliwia zakończenia listy kontrolnej. Za to, czy nurkujesz ze swoim rebreatherem, czy nie, odpowiadasz Ty."
  1 (kept) / 2 "Twoje życie jest zagrożone, jeśli lista kontrolna nie zostanie wykonana poprawnie." / 3 "Aplikacja ostrzega o elemencie poza zakresem lub niezaliczonym i zapisuje go; ostrzeżenie krytyczne nie uniemożliwia zakończenia listy kontrolnej." / 4 "Za to, czy nurkujesz ze swoim rebreatherem, czy nie, odpowiadasz Ty."
- The words for "checklist", "unit", "warning", "critical warning" and "Failed" are those the files already use. For example, de/es/fr/pl warningLevelCritical, runAnswerFailed and runWarningOutsideLimit.
- Descriptions: "Draft, not validated by Arnaud. <Language> translation of the English text of the same key, made by the implementing agent: each of its four statements translated, nothing added". For de, es and pl it goes on "; to be reviewed by independent agents (plan, gate 1, "Translations")". This is what test/l10n/translation_drafts_test.dart asks.

HOW THE APPLICATION REMEMBERS THE ACCEPTED TEXT
- It keeps the version number of the text for which "Do not show anymore" was ticked:
  - setting key 'disclaimer.doNotShowForVersion', lib/data/settings/settings_store.dart:48;
  - read at lib/data/settings/settings_repository.dart:73 and written at :101.
- lib/ui/disclaimer/disclaimer_view_model.dart:
  - line 40: disclaimerTextVersion is now 2 (it was 1);
  - lines 101 to 108: the disclaimer is skipped only when the kept number equals the present version;
  - line 135: accepting with the box ticked keeps the present version; unticked keeps nothing.
- test/l10n/localization_test.dart pins the five texts beside version 2.
- New tests in test/ui/disclaimer/disclaimer_test.dart:
  - A diver whose kept version is 1 (the one-sentence text; the fixture is _versionOfTheOneSentenceText) sees the new disclaimer at the next start, with the box unticked and the old sentence alone nowhere. He ticks the box and accepts: the store holds 2. Two more starts open the home screen with no disclaimer.
  - With the box left unticked, the disclaimer is shown again at the next start.
  - The English text equals TX1, read from docs/content/app-texts.md by the new test/support/disclaimer_text.dart, and begins with the sentence of REQUIREMENTS.md line 11.

WHAT THE DISCLAIMER SCREEN LOOKS LIKE (what the tests assert; no device was used)
- One Text with the four statements, then the box, then "Accept", in a scrolling column. The layout code did not change.
- New test, 360x640 window at 100% and at 200%:
  - the text is drawn at the size the phone asks (the text scaler gives 1.0 or 2.0, never less);
  - its top is on the screen at the start;
  - dragging the column brings its bottom on the screen;
  - "Do not show anymore" and "Accept" are each brought whole on the screen;
  - "Accept" opens the home screen, and nothing throws.
- Existing tests pass in all five languages: test/ui/screens_room_test.dart (room for every text at 100% and 200%), test/ui/screens_test.dart (no overflow at 200%; "Accept" reached whole; the accessibility guidelines in four themes).
- Existing tests corrected in their wrong lines only:
  - disclaimer_test.dart: two lines found the old one sentence; they now find the whole TX1 text and also check that it begins with that sentence.
  - The test of U9 lost "(present behaviour, not decided)" from its name.
  - application_about_screen_test.dart: the expected About line was the one sentence; it is now the TX1 text, plus a check that it begins with the sentence of line 11.
  - localization_test.dart: the five texts and the version number 1 to 2.
- No assertion was removed or weakened.

(c) DONE, commit 7291a0a
- tools/license_headers.py no longer leaves out the folders test/**/kept/ as folders. A Dart file there is covered. The kept data files (.sqlite, .json) are of no covered kind, so the script neither reads nor writes them.
- test/data/db/kept/kept_file_test.dart got its header from "license_headers.py write" ("header added to 1 files").
- "check" and "write" both report a line starting with "#!" anywhere below line 1 of a covered file, with its line number, exit 1, and move nothing. I searched every Dart, Python, shell, JS, Kotlin and drift file of the tree: no such line exists today.
- tools/tests/test_license_headers.py, updated: kept .dart files moved from "left out" to "covered"; kept data paths added to "left out"; the throwaway repository gets a kept .dart file (now written) and kept .sqlite and .json files (byte for byte untouched after write). The counts went from 7 to 8.
- New tests in the same file:
  - the shebang of tools/y.sh moved below its header is reported by both modes at the right line, the file is unchanged, and putting it back clears it;
  - a "#!" on line 2 of a file without a header is reported;
  - a file that is not covered is not read;
  - unit tests of misplaced_shebang.
- Kept data files: sha256 is the same before and after the write and after the last tools/check.sh (`sha256sum -c`: 5 x OK). closed_runs_v1.sqlite 881537e3..., closed_runs_v2.sqlite 1b2b41c6..., app-texts.json 1ffa7f86..., cell-types.json 9eb6994c..., sidewinder.json c49e712a....
- flutter test on test/data/db/kept, migration_test and immutability_test: "+31: All tests passed!".

FOR THE DEVICE TESTER
- On a phone that had ticked "Do not show anymore" on an earlier package, the disclaimer comes back once with four statements. Tick the box, accept, restart: it must not show again.
- Look at it at 100% and at the largest font size, in English and in French. Check that the four statements can be read by scrolling and that "Accept" can be reached.
- The About screen (the last row of the settings) now shows the four statements too.

DECISIONS TAKEN
- The version is raised for a change in any language, as the existing comment asks. The pin in localization_test covers all five.
- French: a non-breaking space before ";", as before ":". The file mixes plain and non-breaking spaces before ";"; no test checks it.
- French uses "checklist" (60 uses in app_fr.arb, against 25 "check-list").
- The Dart tests read TX1 from the sheet (test/support/disclaimer_text.dart) instead of copying it.
- localization_test keeps literal copies, because it exists to pin the text of each version.

WHAT I DID NOT DO
- No file of docs/ was edited: no block, no "Arnaud:" line, not REQUIREMENTS.md.
- Changes needed in files I do not own:
  - lib/ui/about/application_about_screen.dart: its doc comment (around lines 46 to 50) still says the About screen shows "the sentence of the disclaimer". It now shows the four statements of TX1. Its owner should reword the comment, or decide whether the About screen should show only the first statement.
  - The drafters' brief and D117 (d): 666 keys, TX20 to TX685, not 637.
- I did not do the other "Should be corrected" points of the Task 0 review (S2 to S6). They were not in this round.
- No device was started and no Android build was run.
- Scratch: the project copy is deleted. Only the logs and my two scripts are left in /home/arnaud/.claude/jobs/1e84495a/tmp/texts-prep.

QUESTIONS FOR ARNAUD
None.
