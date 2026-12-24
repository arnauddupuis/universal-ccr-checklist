# Texts wave, the preparation: review

Saved by the main session on 2026-12-24 from the result of the run wf_53cfa17f-81c, whole. Verdict: merge.

---

FIRST: WHAT THE CODE PROVED FALSE
1. The implementer's report says: "The code comment above it still called U9 'not decided'; Arnaud has answered it, so I corrected the comment." Only the comment on the constant was corrected. The class doc of DisclaimerViewModel, lib/ui/disclaimer/disclaimer_view_model.dart lines 63-67, still says: "That is the conservative behaviour, and it is not decided: question U9 of docs/step-7/questions-for-arnaud.md." U9 is answered ("Yes, if the disclaimer changes it should be shown again.", questions-for-arnaud.md line 161).
2. The name of a new test says "the whole text ... reached whole by scrolling" (test/ui/disclaimer/disclaimer_test.dart, the 360x640 test at 100% and 200%). The test does not prove it. My fault D6 (below) cut the disclaimer to 3 lines with an ellipsis, and both runs of that test still passed. So did screens_room_test.dart ("room for every text"). Only screens_test.dart caught it, and only at 200%.
3. The brief says the draft marks are "what the tests of test/l10n ask". test/l10n checks only the note "to be reviewed by independent agents" on de/es/pl. Nothing checks "Draft, not validated by Arnaud.": my fault D5 removed it from the English description and every test passed. The marks are there today; no test guards them.
4. The implementer's count holds: 666 keys are listed, 16 blocks have a Key, 682 keys are in app_en.arb, so the blocks run TX20 to TX685. The review's and D117 (d)'s 637 are out of date.

VERDICT: merge. None of the "do not merge yet" conditions is met:
- the English text is TX1 character for character (compared by script);
- the four translations add nothing, drop nothing and soften nothing;
- the draft marks are there;
- the behaviour of U9 is proven both ways;
- "Accept" and the box are reachable at 200%;
- the tie cannot pass with a difference;
- the kept data files and docs/ did not change;
- no test was weakened.

WHAT I REVIEWED
- Commits bb04719..7291a0a of the branch texts-wave-prep: 5e567d2 (a), ffed973 (b), 7291a0a (c).
- My worktree: /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_53cfa17f-81c-2, detached at 7291a0a (rev-parse checked: that toplevel, 7291a0a).
- I ran the probes in one copy (git archive, plus the generated files after check.sh) under /home/arnaud/.claude/jobs/1e84495a/tmp/rv-texts-prep. The copy is deleted. Only check.log and kept-before.sha are left.

tools/check.sh: run once, in my worktree, at 7291a0a
- Last lines: "02:47 +10: All tests passed!", "PASS", "exit 0".
- On the way:
  - header tests: "Ran 21 tests";
  - content tests: "Ran 485 tests";
  - "06:48 +8569 ~1: All tests passed!";
  - integration tests on Linux: "+10: All tests passed!".
- Exit code 0.
- git status --short: empty before and empty after.
- Kept data files: the sha256 of every file under test/**/kept/** is the same before and after check.sh:
  - closed_runs_v1.sqlite 881537e3…
  - closed_runs_v2.sqlite 1b2b41c6…
  - app-texts.json 1ffa7f86…
  - cell-types.json 9eb6994c…
  - sidewinder.json c49e712a…
- "git diff --stat bb04719 7291a0a" on those data files, on docs/, on input_data/ and on REQUIREMENTS.md: empty. The "Arnaud:" line of TX1 (app-texts.md line 22) is still empty and untouched.
- tools/license_headers.py check on the tree: exit 0. No covered file has a "#!" line below line 1.

MUST BE CORRECTED BEFORE THE MERGE
None.

SHOULD BE CORRECTED (LATER)
S1. lib/ui/disclaimer/disclaimer_view_model.dart lines 63-67: the class doc still calls U9 "not decided". Fix: cite D10 and the answer to U9, as the doc of the constant now does.
S2. The 360x640 test of disclaimer_test.dart does not detect a cut text, although its name says "the whole text". Fix: after layout, assert that the RenderParagraph of the disclaimer text has didExceedMaxLines == false and has no maxLines. Or compare the laid-out line count with the text's height. Do it at 100% and at 200%, and in the five languages.
S3. No test holds the "Draft, not validated by Arnaud." mark of disclaimerText (or of any key) in the five ARB files. Fix: in test/l10n, assert that the description begins with that mark for every key whose sheet block has no "ok" on its Arnaud: line, at least for disclaimerText while TX1 is not validated.
S4. Pre-existing, now heavier: REQUIREMENTS.md line 38 says the application tells es/de/pl users that their translation "was not checked by a human diver". The notice is only on the home screen (lib/ui/home/home_screen.dart:180, _TranslationNotice). So the disclaimer, now four safety statements, is accepted in Spanish, German or Polish before any notice is shown. For the main session to decide (presentation).
S5. The doc comment of lib/ui/about/application_about_screen.dart (lines 46-50) still says the About screen shows "the sentence of the disclaimer". It now shows the four statements. The implementer reported this.
S6. A changed language does not show the disclaimer again (my probe P4, below). One version number covers all five languages. Neither D10 nor U9 nor U14 speaks of a change of the phone's language: U9 is about the text changing, U14 about Android closing the screen. The present behaviour does not contradict them. Noted for the main session, not a defect.
S7. The drafters' brief and D117 (d): 666 blocks, TX20 to TX685, not 637.

THE FOUR TRANSLATIONS, SENTENCE BY SENTENCE (my reading; I read French, Spanish and German well, Polish less surely)
- English:
  - E1 "The application does not replace the manufacturer's procedures or proper rebreather training."
  - E2 "Your life is in danger if a checklist is not completed correctly."
  - E3 "The application warns of an out-of-range or failed item and records it; a critical warning does not prevent finishing a checklist."
  - E4 "Whether you dive your unit or not is your responsibility."
- FR:
  - 1: the words of the first sentence that was already there, kept.
  - 2 "Votre vie est en danger si une checklist n'est pas complétée correctement.": faithful.
  - 3 "L'application avertit d'un élément hors limites ou en échec et l'enregistre ; un avertissement critique n'empêche pas de terminer une checklist.": faithful. A non-breaking space before ";". "avertissement critique" and "checklist" are the words the file already uses.
  - 4 "Plonger ou non avec votre recycleur relève de votre responsabilité.": faithful. "recycleur" is the file's word for the unit (homeAddUnit "Ajouter un recycleur").
  - Nothing added or softened.
- ES:
  - 1: kept.
  - 2 "Su vida está en peligro si una lista de comprobación no se completa correctamente.": faithful.
  - 3 "La aplicación advierte de un elemento fuera de rango o fallido y lo registra; una advertencia crítica no impide terminar una lista de comprobación.": faithful.
  - 4 "Bucear o no con su equipo es su responsabilidad.": faithful. "equipo" is the file's word for the unit (homeAddUnit "Añadir un equipo"). The formal "su" matches the file.
- DE:
  - 1: kept.
  - 2 "Ihr Leben ist in Gefahr, wenn eine Checkliste nicht korrekt durchgeführt wird.": faithful in meaning. "durchgeführt" (carried out) for "completed" is a slight nuance, not a softening.
  - 3 "Die Anwendung warnt vor einem Punkt außerhalb des Bereichs oder einem fehlgeschlagenen Punkt und zeichnet ihn auf; eine kritische Warnung verhindert nicht, dass eine Checkliste abgeschlossen wird.": faithful. "ihn" is singular for "either item", as in the English.
  - 4 "Ob Sie mit Ihrem Gerät tauchen oder nicht, liegt in Ihrer Verantwortung.": faithful.
- PL:
  - 1: kept.
  - 2 "Twoje życie jest zagrożone, jeśli lista kontrolna nie zostanie wykonana poprawnie.": faithful as far as I can judge.
  - 3 "Aplikacja ostrzega o elemencie poza zakresem lub niezaliczonym i zapisuje go; ostrzeżenie krytyczne nie uniemożliwia zakończenia listy kontrolnej.": faithful as far as I can judge. "Ostrzeżenie krytyczne" and "Niezaliczony" are the file's words.
  - 4 "Za to, czy nurkujesz ze swoim rebreatherem, czy nie, odpowiadasz Ty.": faithful ("you answer for whether you dive with your rebreather or not"). The informal "Twoje" matches the file ("Twoje rebreathery").
  - A Polish reader should confirm the idiom. I found no change of meaning.
- Descriptions:
  - All four begin "Draft, not validated by Arnaud.";
  - de/es/pl carry "to be reviewed by independent agents (plan, gate 1, "Translations")";
  - English says it is TX1, copied character for character, still a draft.

PROBES
Comparison by script: TX1's "Text:" line taken from between its quotes is equal to app_en.arb disclaimerText: True, 348 characters and 348 bytes on both sides.

Letter (a), in my copy:
- I wrote 666 blocks (TX20-TX685, under "## Interface texts", each Text copied from app_en.arb, with its Placeholder lines) and emptied the list. KNOWN_DIFFERENCES is {}.
- sheet.py check: exit 0. The content suite: "Ran 485 tests ... OK".
- The old bb04719 test file in the same copy: "FAILED (failures=7)", including test_a_key_without_block_that_is_not_listed and test_a_difference_that_is_not_known.
- Three faults on the REAL files:
  - homeLoading removed from the list: test_every_key_has_one_block_or_is_listed_as_without_one and test_the_real_files_pass fail.
  - KNOWN_DIFFERENCES = {'disclaimerText': 'TX1'}: TheTie fails ("no longer differ" at TX1) and test_the_real_files_pass fails.
  - "out-of-range" changed to "out of range" in app_en.arb: TheTie fails at TX1 and test_the_real_files_pass fails.
- The three checks removed from the tie, to see the fixture tests catch it:
  - the "not named and not listed" assertion removed: test_a_key_without_block_that_is_not_listed fails;
  - the assertNotEqual of known differences removed: test_a_known_difference_that_no_longer_differs fails;
  - the equality of the other keys removed: test_a_difference_that_is_not_known and test_a_text_that_differs_by_one_character fail.

The memory of the accepted text (a probe test of my own in the copy; all 5 passed):
- P1, a fresh install, or the old text accepted without the box (nothing kept): shown.
- P2, only the legacy boolean key disclaimer.doNotShowAgain=true: shown.
- P3, version 2 kept, three starts: not shown, the home screen is open.
- P4, accepted with the box in English, the phone then in French: NOT shown again. The code compares one version number, whatever the language (disclaimer_view_model.dart:108).
- P5, version 1 kept, the phone in Polish: shown. The box ticked and "Akceptuj" touched: the store holds 2. The next start in German: not shown.
- The implementer's tests cover version 1 with the box ticked (shown once, then not at two more starts) and the box left unticked (shown again).
- What the answers say: U9: "Yes, if the disclaimer changes it should be shown again." U14 ("yes") and U13 ("a"): a restart, or a closed screen, shows it again only when the box was not ticked. Nothing decides on a change of language.

Letter (c):
- The kept data files are unchanged (sha256 above).
- kept_file_test.dart has the header.
- Faults in my copy:
  - H1, the old ^test/(.*/)?kept/ exclusion put back: test_the_covered_kinds, test_check_lists_every_covered_file... and test_write_adds_the_header... fail.
  - H2, "or shebangs" dropped from the exit code: test_a_shebang_moved_below_the_header... fails.

MY FAULTS AND WHAT CAUGHT EACH
- D1, disclaimerTextVersion left at 1: caught by localization_test ("the disclaimer texts are those of the version ...") and by the two new U9 tests of disclaimer_test.
- D2, the disclaimer skipped for ANY kept version (keptVersion != null): caught by four tests of disclaimer_test, among them "a choice kept for another text shows the disclaimer (U9)" and the new old-text test.
- D3, one word of the English text changed in the ARB ("may be in danger"): caught by many tests of disclaimer_test (TX1 read from the sheet), by localization_test (en, fallbacks, version pin), and by the tie.
- D4, French sentence 4 dropped: caught by localization_test ("starts in fr", "follows a device set to fr", the version pin).
- D5, "Draft, not validated by Arnaud." removed from the English description: NOT caught (test/l10n, test/ui/disclaimer and the content suite all pass). See S3.
- D6, the disclaimer text cut to 3 lines with an ellipsis: NOT caught by disclaimer_test (its "whole text" test at 100% and 200%) nor by screens_room_test. Caught only by screens_test.dart "at 200% ... nothing overflows" in the five languages, so tools/check.sh would fail. See S2.

DIFF, HUNK BY HUNK
- (a): tools/content/tests/test_app_texts_tie.py.
- (b):
  - the five ARB files;
  - disclaimer_screen.dart (a doc comment only);
  - disclaimer_view_model.dart (the version 1 to 2, and the doc of the constant);
  - test/support/disclaimer_text.dart (new);
  - disclaimer_test.dart;
  - localization_test.dart;
  - application_about_screen_test.dart.
- (c):
  - tools/license_headers.py;
  - tools/tests/test_license_headers.py;
  - the header of test/data/db/kept/kept_file_test.dart.
- No hunk is outside the three letters.
- No assertion was removed:
  - the tests that found the old sentence now find the whole TX1 text, and also check that it begins with the sentence of line 11;
  - the tie tests that used the real files moved to the fixture; test_the_real_files_pass and TheTie still run on the real files.

NOT REVIEWED / NOT RUN
- No device was used.
- tools/gate.py was not run on its own (no milestone named). check.sh's "gates already met still hold" passed.
- The Polish idiom is judged with less certainty.

FOR THE DEVICE TESTER
1. On a phone that ticked "Do not show anymore" on an earlier package, which kept version 1: at the first start of this package the disclaimer appears once, with four statements and the box unticked. Tick it, touch "Accept", close and restart twice: the disclaimer must not come back.
2. Read the disclaimer in English and in French, at 100% and at the largest font size, on a phone-width screen:
   - all four statements are readable whole by scrolling, none cut or ending in "…";
   - "Do not show anymore" and "Accept" can be reached and touched.
3. Do the same in German, which has the longest text, at the largest font size.
4. Without ticking the box, "Accept", then restart: shown again.
5. The About screen (the last row of the settings) shows the four statements.
6. After accepting with the box ticked in English, switch the phone to French and restart: today the disclaimer is NOT shown again (S6). Record what is seen.

QUESTIONS FOR ARNAUD
None.
