<!-- Saved by the main session on 2026-12-23 from the result of a read-only mapper of the run wf_d48481fa-6e6, whole. It is a map, not a decision: the check of its readings is check-of-the-readings.md, and decision D117 says what is built from it. -->

# Map of Arnaud's answers of 2026-12-23: the interface, the start, the build

Labels: U2, U4, U5, U6, U7, U8, U9, U11, U14, R1, F8, N2.12. Read at `main` = `aaa93f3` (since `4c36313` only `docs/HANDOFF.md` and one workflow script moved, so every line number below holds; the handoff is cited by its words, its lines move while the main session writes). No file was changed. No scratch folder was created. The advisor tool was not called. `rules.md` and `cell-reminders.md` hold nothing for these twelve labels (searched: no line on the disclaimer, the themes, the time, the copyright or the draft notice that waits for one of them).

Short result: nine labels change no behaviour of the application. One asks for real work (U11). One does not settle and need not be asked again (F8). Four sentences are proposed for REQUIREMENTS.md, each waiting for his yes. No diving question is left open in this family.

---

## U2. The time of a checklist

1. **The question** (`docs/step-7/questions-for-arnaud.md:87`): "The date is YYYY-MM-DD. For the time, is "14:05" (24 hours, no seconds) right in every language, English included?"
2. **His words** (`:89`): `Yes`
3. **Verdict: SETTLES.** Narrowest true reading: the time of a checklist is written as "14:05", on 24 hours, with no seconds, in every language, English included. Not covered: any other time of day the application may show one day (a notification, a statistic); the duration of a timer.
4. **What stands today.**
   - REQUIREMENTS.md `:39` "- **Dates:** YYYY-MM-DD." gives no form for a time; `:167` "pre-fill user data (name, date, time)" (CHK-05, M5, proven: `test/data/repositories/runs_repository_test.dart:91`). Plan, default P2 (`docs/step-5/plan.md:226`): "The date and the time of a run are both editable until it is completed."
   - Decisions: none for U2 (only named in D115 (b), `docs/step-7/decisions.md:123`). His answer overrules nothing.
   - Code: `lib/core/dates/clock_time.dart:56-67` (reads exactly HH:MM), `:78-81` (writes HH:MM, "the same in every language"); `lib/widgets/time_field/time_field.dart:12`; shown by `lib/ui/run/run_rows.dart:911`. Tests: `test/core/dates/clock_time_test.dart:12, 29, 55`; `test/widgets/time_field/time_field_test.dart`.
5. **What changes: NOTHING in the behaviour: the application already does this** (files and tests above).
   - (a) REQUIREMENTS.md `:39`, proposed, appended to the line so that no line number moves (the precedent of W7, `questions-for-arnaud.md:207-211`): `The time of a checklist is written on 24 hours, with no seconds, in every language, English included: for example "14:05".`
   - (b) Sheets: none.
   - (c) Documents: one decision row.
   - (d) Code: a comment only, now stale: `lib/core/dates/clock_time.dart:22-26` ("That format is a proposal waiting for Arnaud's answer, not a requirement").
   - (e) Tests: none needed; after his yes to the sentence, `clock_time_test.dart` can name its new identifier.
   - (f) No gate.
6. **Size: small.** Same files as: the REQUIREMENTS.md round (U9, U14, U11).

## U4. The calendar

1. **The question** (`:95`): "In our date field the date is typed and shown as YYYY-MM-DD. If the diver opens the calendar instead, the top of the calendar window shows the chosen day in the phone's style, for example "Wed, Dec 2". Is that acceptable, or must that line be YYYY-MM-DD too?"
2. **His words** (`:97`): `it's acceptable ` (with its space at the end)
3. **Verdict: SETTLES.** Narrowest true reading: in the calendar window of the date field, the top line may show the chosen day in the phone's style. Not covered: any other place where a date is shown (they stay YYYY-MM-DD, REQUIREMENTS.md `:39`).
4. **What stands today.** PLAT-14 (M0, proven: `test/core/dates/calendar_date_test.dart`, `test/widgets/date_field/date_field_test.dart`). No decision names U4. Code: `lib/widgets/date_field/date_field.dart:361` (the calendar is Material's own), doc `:91-97`. Test: `test/widgets/date_field/date_field_test.dart:195-234` ("a date picked in the calendar is shown as YYYY-MM-DD") holds both the header in the phone's style (`:212-222`) and the field in YYYY-MM-DD (`:232-233`).
5. **NOTHING CHANGES: the application already does this** (the test above). Two comments are stale: `date_field.dart:96-97` ("whether this is acceptable is question U4") and `date_field_test.dart:213-215` ("a question for Arnaud"). No sentence for REQUIREMENTS.md: line 39 is not contradicted. No gate.
6. **Size: small** (two comments). Same files as: none of this family.

## U5. The colours

1. **The question** (`:99`): "Is "grey, with colour only for warnings" the direction you want, and do these blues, oranges and reds read as blue, orange and red to you?" (before it: the first themes are grey; the orange is dark, close to brown, in the light theme, and the reds are pale in the dark theme; the four themes are in `docs/step-7/themes-preview.png`).
2. **His words** (`:101`): `They'll do for now but ultimately I want to have themes that resemble Unabara's themes (park that for later). `
3. **Verdict: PARTLY.** Narrowest true reading: the present themes are accepted for now; the direction he wants in the end is themes that resemble Unabara's, and he parks that for later. The first part asked (is grey the direction) is answered: for now yes, in the end no. The second part (do the colours read as blue, orange and red) has no word of its own: only "They'll do for now". Not covered, and not to be built on: what "Unabara's themes" look like (NOT SOURCED: the name is nowhere else in the repository); when "later" is (before or after the first version: he did not say); any change of a colour now.
4. **What stands today.**
   - REQUIREMENTS.md `:36` "readable in sunlight" (PLAT-08), `:89` "there are three levels, info (in blue for example), warning (in orange) and critical warning (in red)", `:165` "dark/light/system mode" (CHK-01d, M4, proven). Plan, default P14 (`plan.md:238`): "one fixed palette on every phone; contrast of at least 4.5:1 everywhere and 7:1 on the run screen".
   - Decision D40 (p) (`decisions.md:48`): what is built on the open U5 "is what the code does today". His answer AGREES for now.
   - Code: `lib/theme/palette.dart:17-18` ("The grey scheme is a proposal: it waits for Arnaud's answer to question U5"), the four sets of colours `:55-150`; `lib/theme/app_theme.dart:34-36` ("Until Arnaud answers on the palette, the run screen does not draw text in the error colour").
   - Tests: `test/theme/theme_contrast_test.dart:260-320`; ONE test is skipped for the light theme (`:296-305`, "the light theme waits for Arnaud's answer on the palette"), allowed by `tools/skipped-tests-allowed.txt:4` ("waits for Arnaud on the palette and on the red of a wrong entry (questions U5 and U6)").
5. **What changes: NOTHING is built.** Recorded only.
   - (a) REQUIREMENTS.md: no sentence proposed now (he parked it; see "For the main session to decide", 2).
   - (b) Sheets: none.
   - (c) Documents: one decision row with his words; one line in the handoff. WHERE A PARKED POINT OF HIS IS KEPT: no list of parked points exists today. `plan.md:257` "Not in the first version" is not the place (he did not say it is out of the first version). Recommended: the decision row, plus a line of the handoff under "What waits for Arnaud during step 7" named "Parked by him".
   - (d) Code: two stale comments (`palette.dart:17-18`, `app_theme.dart:34-36`).
   - (e) Tests: the reason of the skip is stale (`theme_contrast_test.dart:291-294, 303-305`; `tools/skipped-tests-allowed.txt:4`, which only the main session changes).
   - (f) No gate. D40 (p) loses U5 from its list.
6. **Size: small.** Same files as U6 (the skipped test and its allowed line).

## U6. Red for a wrong entry

1. **The question** (`:103`): "Android's usual colour for "this field is wrong" (a date that does not exist, for example) is red, which is also the colour of a critical warning. Should a wrong entry get another colour, so that red only ever means "critical warning"?"
2. **His words** (`:105`): `it's ok for now (Critical warning has an icon on top of the color). We may revisit this at a later time.`
3. **Verdict: SETTLES.** Narrowest true reading: no other colour is required for a wrong entry for now, because a critical warning carries an icon as well as its colour; it may be looked at again later. A fact he gave, kept as such: "Critical warning has an icon on top of the color". Not covered: an order to draw a wrong entry in red (he tolerates red, he does not ask for it).
4. **What stands today: the application already goes further than he asks.** Since the question was written, the main session decided that a wrong entry is NOT red: D44 (ad) (`decisions.md:52`: "A refusal is shown in a neutral colour with an icon, not in red, which is kept for the critical level") and D56 (c) (`:64`: "An error under a field is neutral, with an icon, never red"). His answer neither confirms nor overrules them: both stay decisions of the main session. Code: `lib/widgets/date_field/date_field.dart:79-83` and `DateFieldMessage` (`:449` onward, colour `onSurfaceVariant`); `lib/widgets/time_field/time_field.dart:22-24`. The critical level has its icon: `lib/theme/palette.dart:73` (and the three other themes). Tests: `test/widgets/date_field/date_field_test.dart:791`; `test/ui/common/notice_box_test.dart:78-87`.
5. **NOTHING CHANGES: the application already does this, and more** (files and tests above). Stale: the same skip reason as U5. No sentence for REQUIREMENTS.md. No gate. D40 (p) loses U6.
6. **Size: small.** Same files as U5.

## U7. The back gesture on the disclaimer

1. **The question** (`:107`): "On the disclaimer, the back gesture leaves the application, as it does on the first screen of any Android application; the disclaimer shows again at the next start. Is that right, or should back do nothing there, so that the diver must accept or use the home button? One more case: if something opened a screen behind the disclaimer (a notification, later), back closes that hidden screen first, and nothing visible changes."
2. **His words** (`:109`): `it's alright. Leaving the app before accepting the disclaimer means that it wasn't accepted, so it should be shown again next time. Preventing the app to close is just adding pain in the user experience. We should not do that.`
3. **Verdict: PARTLY.** Narrowest true reading: on the disclaimer, back leaves the application; it was then not accepted, so the disclaimer is shown again at the next start; the application must not prevent closing. The part asked ("Is that right, or should back do nothing") is answered. The "One more case" was told to him, not asked, and his words do not speak of it: it stays a decision of the main session. Not to be built on: that his "it's alright" accepts the hidden screen case.
4. **What stands today.**
   - REQUIREMENTS.md `:11` (INT-09 to INT-13, M0, proven).
   - Decision D11 (`decisions.md:19`): "On the disclaimer, the back gesture does what Android does at the root of an application: it leaves the application." His answer AGREES.
   - Code: `lib/ui/disclaimer/disclaimer_gate.dart:35-43`; `lib/ui/disclaimer/disclaimer_screen.dart:18-21`.
   - Tests: `test/ui/disclaimer/disclaimer_test.dart:315-345` ("present behaviour, not decided (U7): back on the disclaimer leaves the application, and the disclaimer is shown again at the next start") and `:346-371` (the hidden screen case).
   - On a device: NOT RUN. The ten steps of `docs/step-7/m0-device-run.md:38-49` have no back gesture on the disclaimer; the gate itself says "what the phone then does is seen on a device only" (`disclaimer_gate.dart:38-39`).
   - The "one more case" exists since M4: a touched notification opens the screen of its unit over what is shown, and the runner sits above the gate of the disclaimer (`lib/ui/common/cell_reminders_runner.dart:24-33`).
5. **NOTHING CHANGES in the behaviour: the application already does this** (the first test above).
   - (a) REQUIREMENTS.md: no sentence proposed; line 11 is not contradicted, and his words can be cited from the test as those of U13 are (`disclaimer_test.dart:219-223`).
   - (d) Code: stale comments `disclaimer_gate.dart:42-43`, `disclaimer_screen.dart:20-21`.
   - (e) Tests: the first test loses "present behaviour, not decided (U7)" and cites his words; the second keeps a name of present behaviour until the main session decides the hidden screen case.
   - (f) One device case to add to the next device run: back on the disclaimer leaves the application; at the next start the disclaimer is there.
6. **Size: small.** Same files as U9 and U14 (`lib/ui/disclaimer/`, `test/ui/disclaimer/disclaimer_test.dart`) and as the code round of the disclaimer text (D115 (c) (4)).

## U8. The texts of the first screens

1. **The question** (`:115`): its one asking sentence is "which word do divers use for "rebreather" in French, Spanish, German and Polish?", followed by "The drafts use "recycleur" in French and keep "rebreather" in the three others." (before it: the texts are drafts and will come to him on the sheet of the application's texts with their French: the disclaimer, "Do not show anymore", "Accept", and "This part of the screen could not be shown.").
2. **His words** (`:117`): `that's correct`
3. **Verdict: SETTLES** (the one point asked). Narrowest true reading: what the question states is correct: "recycleur" for "rebreather" in French; the word "rebreather" kept in Spanish, German and Polish. NOT covered, and not to be built on:
   - the texts themselves and their translations (no text gets an `ok` from this);
   - THE WORD FOR "UNIT". The English texts say "unit" for the diver's machine; "rebreather" is in one English text only (`disclaimerText`). The drafts translate "unit" by "recycleur" in French (55 texts; the texts map also counted "appareil" and "unité": `docs/step-7/reviews/app-texts-1/map.md`, "For the main session to decide", 5), "equipo" in Spanish, "Gerät" in German, "rebreather" in Polish with "aparat" in two keys (`reminderListGone`, `reminderListAppliesNotDecided`). He was not asked about "unit";
   - grammar forms (the Polish endings, the German capital).
4. **What stands today.** REQUIREMENTS.md `:38` (he validates English and French; the other languages are reviewed by independent agents) and `:11`. D40 (p) (`decisions.md:48`) lists U8 as built on an open question. Code: `disclaimerText` in the five files of `lib/l10n/` holds exactly the words of the question. Test: `test/l10n/localization_test.dart:58, 65, 72, 79`.
5. **NOTHING CHANGES: the drafts already use these words** (the test above). No sentence for REQUIREMENTS.md. Sheets: nothing now (the sheet is English only in this wave, D115 (c) (5)). Documents: one decision row, so that the briefs of the translators carry: "rebreather" is "recycleur" in French and stays "rebreather" in Spanish, German and Polish (his words, U8); the word for "unit" is not his. D40 (p) loses U8. No gate.
6. **Size: none (a record).** Same files as: none; the translation files belong to the wave of the texts.

## U9. A disclaimer whose text changes

1. **The question** (`:111`): "A tester ticked "Do not show anymore" on today's draft text. Later you validate another text. Must the new text be shown to that tester once again? Today it is: the application remembers which text was accepted."
2. **His words** (`:113`): `Yes, if the disclaimer changes it should be shown again.`
3. **Verdict: SETTLES.** Narrowest true reading: when the text of the disclaimer changes, the disclaimer is shown again, also to who had ticked "Do not show anymore". Not covered: what counts as a change (one language only, a corrected spelling): today any change in any of the five languages (`lib/ui/disclaimer/disclaimer_view_model.dart:13`), an engineering choice that stays the main session's.
4. **What stands today.**
   - REQUIREMENTS.md `:11`: no sentence on a changed text.
   - Decision D10 (`decisions.md:18`): "The application remembers for which version of the disclaimer text "do not show anymore" was chosen, and shows the disclaimer again when the text changes." "The conservative side while question U9 is open". His answer AGREES: D10 is no longer a decision of the main session.
   - Code: `disclaimer_view_model.dart:21` (`disclaimerTextVersion = 1`), `:18-20` and `:44-48` ("it is not decided: question U9").
   - Tests: `test/ui/disclaimer/disclaimer_test.dart:624-638`; `test/ui/disclaimer/disclaimer_view_model_test.dart:59-68`; `test/l10n/localization_test.dart:41-44, 175` (the texts held beside the version).
   - Sheet: TX1 and TX2 (`docs/content/app-texts.md:11-29`) say nothing of a changed text. Q26 is not concerned.
5. **NOTHING CHANGES in the behaviour: the application already does this** (the tests above).
   - (a) REQUIREMENTS.md `:11`, proposed, appended to the line: `When the text of the disclaimer changes, it is shown again, also to a diver who ticked "Do not show anymore".`
   - (b) Sheet: the `Shown` line of TX1 (`app-texts.md:18`) can gain the case, cited "(U9)" as it cites "(U13)" today; written by a content-drafter, no `Arnaud:` line to fill.
   - (d) Code: the two comments above.
   - (e) Tests: the two test names lose "present behaviour, not decided: question U9".
   - (f) A consequence to know: the code round that makes `disclaimerText` the four sentences of TX1 (D115 (c) (4)) raises the version to 2, so the disclaimer shows once again on his phone; that is now his own rule.
6. **Size: small.** Same files as U7 and U14, and as the code round of the disclaimer text.

## U11. The copyright notice

1. **The question** (`:124`): "REQUIREMENTS.md says "The copyright owner is Arnaud Dupuis." Where must the notice appear (the "About" screen, a NOTICE file, both), with which year, and does every source file get the Apache header?"
2. **His words** (`:126`): `both, starting 2026, yes for the Apache header`
3. **Verdict: SETTLES** (the three parts). Narrowest true reading: the notice appears on the "About" screen AND in a NOTICE file; its year starts at 2026; every source file gets the Apache header. Not covered (all presentation or engineering): the words of the notice; how the year is written after 2026; which files count as source files; what the NOTICE file holds; where the "About" screen sits and what else it shows.
4. **What stands today.**
   - REQUIREMENTS.md `:34` "- **License:** Apache 2.0. The copyright owner is Arnaud Dupuis." PLAT-06 and PLAT-29 (M0), proven by `tools/check.sh:47-48`; line 48 greps "Copyright Arnaud Dupuis" in README.md and says "(where the notice must appear: question U11)".
   - No decision names U11. The handoff already plans "the Apache headers of U11 alone, when no branch is out".
   - `LICENSE`: the Apache 2.0 text; its appendix gives the header to attach (`LICENSE:190-202`, "Copyright [yyyy] [name of copyright owner]").
   - `README.md:11`: "Licence: Apache 2.0, see [LICENSE](LICENSE). Copyright Arnaud Dupuis." No year.
   - NOTICE file: NONE.
   - "About" screen of the application: NONE. `lib/ui/about/about_screen.dart` is the "About" tab of ONE list (REQUIREMENTS.md `:223`, PRE-22b, PRE-23); the settings have no such entry and nothing in `lib/` shows a licence page. The screen meant is the one the research planned: `docs/step-5/research/build-test.md:180` ("show the dependency licences with `showLicensePage` from the "About" screen"); the plan puts "Licences" in M12 (`plan.md:129`).
   - Headers: NO tracked source file has one (searched).
5. **What changes.**
   - (a) REQUIREMENTS.md `:34`, proposed, appended to the line: `The copyright notice appears on the "About" screen and in a NOTICE file, with the year starting at 2026. Every source file gets the Apache header.`
   - (b) Sheets: the texts of the new "About" screen are new texts of the application (his answer to F7: he validates every text); each takes the next number on the sheet (D115 (c) (8)).
   - (c) Documents: one decision row that fixes the list of file kinds, the words of the header and of NOTICE, and the year.
   - (d) Code and files, by kind (counted with `git ls-files`):
     - Dart, written by hand: 187 in `lib/`, 304 in `test/`, 6 in `integration_test/`: the header as `//` lines at the top.
     - Python: 36 in `tools/`: after the `#!` line, before the docstring.
     - Shell: 4 in `tools/` (after the `#!` line); `docs/step-7/k14-device-probe/signs.sh` is a piece of evidence: to decide.
     - Kotlin: 1 (`android/.../MainActivity.kt`). Gradle: 3 (`android/*.gradle.kts`, `android/app/build.gradle.kts`).
     - To decide, not in his words: the 114 `.js` workflow scripts of `tools/workflows/`; `lib/data/db/schema.drift` (hand-written); the 13 Android XML files; the 4 YAML files; the Linux runner files made by `flutter create` (`linux/runner/`, `linux/CMakeLists.txt`).
     - EXCLUDED, generated or kept: `lib/l10n/app_localizations*.dart`, `lib/data/db/*.g.dart`, `test/data/db/generated/`, `assets/checklists/` (all ignored by git, `.gitignore:40-48`); `linux/flutter/generated_*`; `drift_schemas/`; `pubspec.lock`; THE KEPT FILES, never written again (`test/data/format/kept/*.json`, `test/data/db/kept/*.sqlite`, D30, D31); the `.arb` files (JSON holds no comment); `input_data/` (never modified).
     - New: a `NOTICE` file at the root; the year in `README.md:11`; an "About" screen of the application with the notice.
   - (e) Tests and checks: `tools/check.sh:48` follows (the NOTICE file, the year); a check that fails for a source file without the header, so that new files get it; a widget test of the "About" screen that names PLAT-29. Known safe: the lint of gate 2 does not read comments (`tools/lint/no_numeric_literals.py:21`) and names its exceptions by the text of the line, not its number. To prove by the whole check in a worktree: that no test depends on a line number of a source file.
   - (f) PLAT-29 and PLAT-06 (M0) proven more fully; the "Licences" of M12.
   - A cost to know: every header moves the line numbers of its file, so the live documents that cite `lib/` or `test/` lines (the handoff; D116 (b), "lines 1270 to 1323") are off by the length of the header.
6. **Size: medium.** The headers are mechanical but touch about 540 files: ALONE, when no branch is out. The "About" screen is a small round of its own (a route, a screen, five translation files, the sheet). Same files as: every other round (the headers); `tools/check.sh`; REQUIREMENTS.md.

## U14. The disclaimer when Android closes only the screen of the application

1. **The question** (`:221`): "Android can close the screen of the application and keep the application in memory; a developer setting, "Don't keep activities", makes it do so every time. Coming back, the application starts again from its first screen, and the disclaimer is shown again if "Do not show anymore" was not ticked. It is the same result as in U13, where you answered "a". Is that fine here too? Yes or no."
2. **His words** (`:223`): `yes`
3. **Verdict: SETTLES.** Narrowest true reading: when Android closes only the screen of the application and keeps it in memory, it is fine that the application starts again from its first screen and shows the disclaimer again if "Do not show anymore" was not ticked. Not covered: what else is lost or kept in that case (a checklist in progress is another matter, held by the saving at each change).
4. **What stands today.**
   - REQUIREMENTS.md `:11`: "It is not shown again when the application loses focus and comes back from the background, even hours later." (INT-13). Read alone, that sentence says the opposite for this one case.
   - Decisions: none names U14. U13 (his "a", `questions-for-arnaud.md:217-219`) lives as a comment of a test, `test/ui/disclaimer/disclaimer_test.dart:219-223`.
   - Device: `docs/step-7/m0-device-run.md:48`, step 9: "The disclaimer is shown again, with the same process." No automated test can hold this case; a new start is held by `disclaimer_test.dart:254`.
   - Sheet: Q27 (`docs/content/app-texts.md:355-360`) has "Waits for: U14"; TX1 says "asked in Q27" at the end of its `Shown` line (`:18`) and has "Questions: Q27" (`:19`). The handoff: "TX1 waits for U14", "Q27, which waits for U14".
5. **NOTHING CHANGES in the application: it already does this** (the device run above).
   - (a) REQUIREMENTS.md `:11`, proposed, appended to the line (it also writes his "a" to U13): `When Android has stopped the application, or has closed only its screen, the application starts again from its first screen when the diver comes back: the disclaimer is then shown again if "Do not show anymore" was not ticked.`
   - (b) Sheet, as `docs/content/FORMAT.md:67-75` says: Q27 counts as answered through U14, even with its `Arnaud:` line empty (`app-texts.md:360`); the main session may copy his `yes` there, and no one else. A content-drafter rewrites the end of the `Shown` line of TX1 with the answer, cited "(U14)", and removes its `Questions: Q27` line. CONSEQUENCE: the generated `app-texts.json` changes, because TX1 carries `"questions": ["app-texts.Q27"]` today (`tools/content/generate.py:255-259, 803`); the kept copy `test/data/format/kept/app-texts.json:18` is never written again.
   - (c) Documents: the handoff lines above; one decision row.
   - (e) Tests: the comment `disclaimer_test.dart:219-223` gains U14.
   - (f) Unblocks: Q27, so the texts sheet has one open question left (Q26, still empty). No gate.
6. **Size: small.** Same files as U9 (`app-texts.md`, TX1), U7 and U9 (`disclaimer_test.dart`), and the wave of the texts, which writes `app-texts.md`.

## R1. The disclaimer in a test build

1. **The question** (`:79`): "May a build go to the testers, or to your own phone at the end of M1, with a disclaimer text that you have not validated yet? Or does every build wait for your validation of that text?"
2. **His words** (`:81`): `yes it can (I already have requests from people on the boat)`
3. **Verdict: SETTLES.** Narrowest true reading: a build may go to the testers, or to his own phone, with a disclaimer text that he has not validated yet. A fact he gave, kept as such: people on the boat have asked him for the application. WHAT IT ALLOWS: a test build that carries the draft disclaimer. WHAT IT DOES NOT ALLOW, and must not be built on:
   - the public release with a text he has not validated (gate 1, `plan.md:148`: "nothing a diver reads is in the public release before Arnaud has validated it"; INT-08, REQUIREMENTS.md `:11` "I validate a proposal for its text.");
   - a build without the disclaimer (plan, "Upgrades", quoted in `docs/step-7/requirements-findings.md:58`: "A build never goes to a tester without the disclaimer");
   - sending a build to the people on the boat: he gave a fact, not an order;
   - the other texts he has not validated (F7, F12, gate 1).
4. **What stands today.** The finding: `requirements-findings.md:51-60`, and S21 (`:356`). The trip build went to his own phone with the draft disclaimer under D20, D60 and D71 (`decisions.md:28, 68, 79`); `docs/step-7/reviews/m5/open-content.md:282` had kept R1 for his own phone only ("He is the only user and keeps his paper checklist"). His answer AGREES and widens it to the testers. REQUIREMENTS.md `:32`: "A build goes to the testers with all the units we have" and the draft notice (PLAT-20; PLAT-21, proven).
5. **NOTHING CHANGES in the application.**
   - (a) REQUIREMENTS.md: none needed. If the main session wants it written, `:11`, after "I validate a proposal for its text.": `A build may go to the testers, or to my own phone, with a disclaimer text that I have not validated yet.` (needs his yes).
   - (c) Documents: `requirements-findings.md` (R1 answered); the handoff line that still lists R1 as open; one decision row.
   - (f) It removes one obstacle to a tester build. What still stands before one, all engineering: the trip packages are signed with this machine's debug key, and "A later build signed with another key will not install over it. It would have to be uninstalled first, and that deletes the units and the history." (`docs/step-7/trip-release-package.md:53-56, 230-231`; `android/app/build.gradle.kts:38-40`); the kept folder of D31 (it exists: `test/data/format/kept/`); the handoff line "Before the first build goes to a tester".
6. **Size: none (a record).** Same files as: none.

## F8. A test build before the cell types are validated

1. **The question** (`:310`): "The "draft" notice exists for a unit you have not validated. What must a test build show while the cell types sheet (the levels of 10, 9.5, 9 and 35 mV, the 75%) or the texts sheet is not validated yet?"
2. **His words** (`:312`): `I don't understand the question.`
3. **Verdict: DOES NOT SETTLE** ("I don't understand"). Narrowest true reading: he gave no answer. Nothing may be built on it.
4. **What stands today: THE POINT IS ALREADY DECIDED, AND IT IS PRESENTATION.**
   - REQUIREMENTS.md `:32`: "On a unit that I have not validated yet, the application shows a visible notice, for example "Draft, not validated: do not use it for a dive"" (PLAT-21, M4, proven).
   - D20 (`decisions.md:28`): "Test builds carry the draft notice"; where a notice sits is the main session's.
   - D32 (`:40`): "the home screen shows the draft notice unless the sheets of the model, of the cell types and of the application texts are all sealed, with the colours of a warning (orange)".
   - `docs/step-7/seeding.md:129`, and rows 10 and 14 of its decisions (`:151, :155`): "a sealed model over a draft cell types file would have shown draft levels as validated".
   - D44 (u) (`:52`): the notice is also on the screen of a cell and under a draft model.
   - Code: `lib/data/repositories/catalogue_repository.dart:411` (`showsDraftNoticeOf(file, cellTypes, appTexts)`); `lib/ui/home/home_screen.dart:316, 355, 399`. Tests: `test/startup/draft_notice_test.dart:50, 81, 119, 230`.
   - He saw it: the package on his phone shows the Sidewinder with its draft notice (D71, `:79`).
   - The one piece left: the editor of the levels shows no draft notice, "present behaviour, tied to question F8" (D44 (s), `:52`; `lib/ui/levels/levels_screen.dart:52-53`); what the diver sees there is "levels whose numbers all quote REQUIREMENTS.md, with no draft marking of their own" (`open-content.md:93-95`). The same file already advised: "Decide yourself: F9, F8" (`:281`).
5. **What changes: NOTHING in the application. F8 NEED NOT BE ASKED AGAIN.**
   - (c) Documents: one decision row that closes F8 as decided by the main session (D32 is the answer; he can overrule it on a build), and a note under F8 in the questions file in the manner of Part 3 (`questions-for-arnaud.md:376`: "Not asked: decided by the main session, decision …"), never on his `Arnaud:` line.
   - (d), (e) Code and tests: `levels_screen.dart:52-53` and its test name follow that decision; a notice on the editor only if the main session decides one.
   - (f) No gate.
6. **Size: small (documents).** Same files as: none of this family (`lib/ui/levels/` belongs to the labels of the levels, F14 and R11, in another map).

## N2.12. The O2ptima sheet, step 15, second value

1. **The question** (`:73`): "O2ptima sheet, step 15, second value: one reader saw "52.3", the other "52-3". Which mark did you write between the 2 and the 3: a dot, or something else?"
2. **His words** (`:75`): `it is a dot (52.3)`
3. **Verdict: SETTLES.** Narrowest true reading: on his O2ptima sheet of 2026-12-04, the second millivolt value in oxygen of step 15 is 52.3, written with a dot. Not covered: any other value of that sheet (they were confirmed on 2026-12-05, `docs/step-7/m1-new-sheets-readings.md:5, 43`).
4. **What stands today. WHERE THE VALUE LIVES:**
   - `docs/step-7/m1-new-sheets-readings.md:40` (row N2.9: "2) 52.3 or 52-3"), `:5` ("One point is still asked: N2.12."), and the question again at `:49` with an EMPTY `Arnaud:` line at `:51`. That file is the only record of the two sheets of 2026-12-04.
   - It is NOT in `docs/step-2/scans-reference-readings.json` (the "52.3" at its line 601 is another sheet, the Sidewinder scan of 2026-02-27), nor in `docs/step-3`. The handoff: "They are not yet in `docs/step-2/scans-reference-readings.json`: add them there, in a shape that also fits the O2ptima form, when the harness of M1 is written."
   - Already used as 52.3: `docs/step-7/reviews/m3/check-on-real-values.md:124` (10.2 mV in air, 52.3 mV in oxygen). His answer AGREES with that reading.
   - REQUIREMENTS.md `:199` (IMP-20, M1, NOT PROVEN): "an O2ptima checklist filled by hand, with boxes left unticked and decimals written with a comma and with a dot". The sheet does hold both: "55,3 (a comma)" and now "52.3" with a dot (`m1-new-sheets-readings.md:40`).
   - No decision, no code, no test.
5. **What changes: NOTHING in the application.**
   - (c) WHAT RECORDS HIS ANSWER: his words stay at `questions-for-arnaud.md:75`; the main session copies them onto the `Arnaud:` line of `m1-new-sheets-readings.md:51`, corrects its line 5 (nothing is asked any more) and notes the answer beside row N2.9 (the "as written" cell keeps its history); the handoff line "One point is still asked (N2.12, a decimal mark)".
   - (e), (f) At M1: the two sheets enter the reference readings with 52.3; IMP-20 then has its test material whole. The answer alone proves no requirement.
6. **Size: small (documents).** Same files as: none.

---

## Table

| Label | Verdict | Changes code | Changes REQUIREMENTS.md | Size | Files |
|---|---|---|---|---|---|
| U2 | SETTLES | no (one comment) | yes, after his yes | small | REQUIREMENTS.md:39; lib/core/dates/clock_time.dart |
| U4 | SETTLES | no (two comments) | no | small | lib/widgets/date_field/date_field.dart; test/widgets/date_field/date_field_test.dart |
| U5 | PARTLY | yes (comments, the reason of one skipped test) | no | small | lib/theme/palette.dart; lib/theme/app_theme.dart; test/theme/theme_contrast_test.dart; tools/skipped-tests-allowed.txt |
| U6 | SETTLES | yes (the same skip reason) | no | small | the files of U5 |
| U7 | PARTLY | yes (comments, two test names) | no | small | lib/ui/disclaimer/disclaimer_gate.dart, disclaimer_screen.dart; test/ui/disclaimer/disclaimer_test.dart |
| U8 | SETTLES | no | no | none | a decision row only |
| U9 | SETTLES | yes (comments, two test names) | yes, after his yes | small | REQUIREMENTS.md:11; lib/ui/disclaimer/disclaimer_view_model.dart; the two disclaimer test files; docs/content/app-texts.md (TX1) |
| U11 | SETTLES | yes | yes, after his yes | medium | about 540 source files (headers); NOTICE (new); README.md; tools/check.sh; a new "About" screen; REQUIREMENTS.md:34 |
| U14 | SETTLES | no (one test comment; the generated texts file changes) | yes, after his yes | small | REQUIREMENTS.md:11; docs/content/app-texts.md (TX1, Q27); test/ui/disclaimer/disclaimer_test.dart |
| R1 | SETTLES | no | no | none | docs/step-7/requirements-findings.md; the handoff |
| F8 | DOES NOT SETTLE | no | no | small | docs/step-7/decisions.md; docs/step-7/questions-for-arnaud.md (a note, not his line) |
| N2.12 | SETTLES | no | no | small | docs/step-7/m1-new-sheets-readings.md; the handoff |

## How these cut into rounds

- **Documents, by the main session, no agent:** the decision rows; N2.12 on its readings file; the note under F8; the handoff; `tools/skipped-tests-allowed.txt`.
- **One small code round, "first screens":** the comments and test names of U2, U4, U5, U6, U7, U9, U14. Best folded into the code round of the disclaimer text (D115 (c) (4)), which writes the same files (`lib/ui/disclaimer/`, its tests, `test/l10n/localization_test.dart`).
- **The sheet of the texts:** TX1 and Q27 (U14, U9) by the content-drafter that holds `app-texts.md` in the wave of the texts; never at the same time as another writer of that file.
- **REQUIREMENTS.md:** the four sentences (U2, U9, U14, U11), only after his yes, in one round in a worktree with the whole check (the pattern `tools/workflows/w11-requirements.js`).
- **U11:** the headers alone, when no branch is out; NOTICE, README and `tools/check.sh` with them; the "About" screen as a round of its own.

## For the main session to decide

1. **U11, the list and the words.** (a) Which kinds get the header. Recommended: Dart written by hand, Python, shell, Kotlin, Gradle; also `schema.drift`; not the generated files, not the kept files, not `.arb`, not `input_data/`; decide the 114 workflow scripts, the XML and YAML files, the Linux runner files and `signs.sh` (recommended: the workflow scripts yes, as they are tools of the project; the others no). (b) The header: the notice of the appendix of `LICENSE:190-202`, whole, since his words are "the Apache header". (c) The year: "Copyright 2026 Arnaud Dupuis" is right today in every reading of "starting 2026"; how it is written from 2027 is to decide before then. (d) What NOTICE holds: recommended, the name of the application and that one line. (e) The "About" screen: recommended, an entry of the settings, built as a small round now (its texts take the next numbers of the sheet) or with the "Licences" of M12; the notice in NOTICE and README does not wait for it. (f) A check in `tools/check.sh` that fails for a source file without the header. (g) When: after Task 0 and the rounds of the answers are merged, or before they start; never beside a branch.
2. **U5, the parked point.** Recommended: a decision row with his words and a line "Parked by him" in the handoff; no sentence for REQUIREMENTS.md now. What Unabara's themes look like is not sourced: when the point is taken up, he shows them; it is not asked now. The skipped test: keep it skipped, with a reason that no longer says "waits for Arnaud" (the light error colour is not used for text on the run screen: D44 (ad), D56 (c)), or remove the light case; recommended: keep it and rewrite the reason in the three places.
3. **U6.** D44 (ad) and D56 (c) stay as they are: his answer asks for no change and the application is already stricter.
4. **U7, the hidden screen.** With a notification touched at a cold start, the first back on the disclaimer closes the hidden screen of the unit and shows nothing; the second leaves. His sentence "Preventing the app to close is just adding pain in the user experience. We should not do that." is the guide. Recommended: record the present behaviour as a decision (nothing is reached, one more gesture in a rare case) and add the device case; change it only with the next round that touches the gate.
5. **F8.** Close it by a decision: D32 is the answer; say whether the editor of the levels gets the draft notice while the cell types sheet is not sealed (recommended: yes, the same short notice, in the next round on `lib/ui/levels/`; until then the present behaviour is named by its decision, no longer by F8).
6. **The sentences for REQUIREMENTS.md.** Four are proposed (U2, U9, U14 with U13, U11); one is optional (R1). Recommended: propose the four in one message, each by a label the main session gives; he answers yes or his words.
7. **U8.** The briefs of the translators carry his words for "rebreather". The word for "unit" in French comes to him with the French pass (D115 (c) (5)); in Spanish, German and Polish it is the reviewers' (REQUIREMENTS.md:38). The two Polish texts that say "aparat" where the others say "rebreather" go to that review.
8. **R1.** Before a build leaves for anyone but him: the signing key (a debug-signed package cannot be updated by a release-signed one without losing the history, `trip-release-package.md:230-231`). Whether a build goes to the people on the boat is his to ask.
9. **U4.** The calendar of the manufacture date field (`lib/widgets/manufacture_date_field/manufacture_date_field.dart:283`) shows the same top line; treat it as the date field.
10. **D40 (p).** U5, U6 and U8 leave its list of open questions.

## Sentences proposed for his yes (not questions; none is diving content)

- Line 39 (U2): `The time of a checklist is written on 24 hours, with no seconds, in every language, English included: for example "14:05".`
- Line 11 (U9): `When the text of the disclaimer changes, it is shown again, also to a diver who ticked "Do not show anymore".`
- Line 11 (U13 and U14): `When Android has stopped the application, or has closed only its screen, the application starts again from its first screen when the diver comes back: the disclaimer is then shown again if "Do not show anymore" was not ticked.`
- Line 34 (U11): `The copyright notice appears on the "About" screen and in a NOTICE file, with the year starting at 2026. Every source file gets the Apache header.`

## Questions for Arnaud

None. Nothing that these twelve answers leave open is diving content.

- F8 ("I don't understand the question."): already decided (D32, `seeding.md:129`, D20) and seen by him on his phone; it need not be asked again.
- U5: he parked it himself.
- U7 (the hidden screen) and every open point of U11: presentation or engineering, for the main session.

### Critical Files for Implementation

- /home/arnaud/Code/universal-ccr-checklist/REQUIREMENTS.md (lines 11, 34, 39: the four sentences, after his yes)
- /home/arnaud/Code/universal-ccr-checklist/docs/content/app-texts.md (TX1 at lines 11-21, Q27 at lines 355-360)
- /home/arnaud/Code/universal-ccr-checklist/lib/ui/disclaimer/disclaimer_view_model.dart (with disclaimer_gate.dart and /home/arnaud/Code/universal-ccr-checklist/test/ui/disclaimer/disclaimer_test.dart)
- /home/arnaud/Code/universal-ccr-checklist/tools/check.sh (line 48: the proof of PLAT-29; the header check of U11)
- /home/arnaud/Code/universal-ccr-checklist/test/theme/theme_contrast_test.dart (the one skipped test, with /home/arnaud/Code/universal-ccr-checklist/tools/skipped-tests-allowed.txt)
- /home/arnaud/Code/universal-ccr-checklist/docs/step-7/m1-new-sheets-readings.md (line 51: the record of N2.12)
