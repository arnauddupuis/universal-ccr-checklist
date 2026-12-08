## Task S (trip build, wave 2): the run screen

The run screen is built against the seams and their fake. `tools/check.sh` exits 0 on my last commit `3d1bb4b`, and the tree is clean. I changed no seam: no member, signature or meaning of runs_repository.dart, run_view.dart, run_row_parts.dart, timer_alerts.dart or `RunRoute` changed, and nothing was added to them. I did not call the advisor.

### tools/check.sh
- **Before any change**, on `7ea7905`: exit 0.
  - `test report: 162 suites, 1 skipped test(s), 1 allowed`
  - `coverage: 13216 of 13509 lines = 97.83%`
  - `PASS`
  - Log: `/tmp/claude-1000/s/999080772659/scratchpad/trip-s/check-start.log`
- **Middle run**, on `31dbaad`: exit 1, on two tests that my change made wrong (corrected in `3d1bb4b`, see "Existing tests I corrected").
  - `test/l10n/translation_drafts_test.dart`: the French rule on the colon.
  - `test/navigation/app_navigation_test.dart`: "the union of the three route files".
  - Log: `/tmp/claude-1000/s/999080772659/scratchpad/trip-s/check-1.log`
- **Last run**, on `3d1bb4b`: **exit 0**. Last lines:
  - `02:21 +4511 ~1: All tests passed!`
  - `test report: 169 suites, 1 skipped test(s), 1 allowed`
  - `coverage: 14281 of 14668 lines = 97.36% (minimum 85%), 161 files under lib/, 8 excluded`
  - `00:50 +5: All tests passed!` (the integration tests on the Linux target)
  - `PASS`
  - Log: `/tmp/claude-1000/s/999080772659/scratchpad/trip-s/check-2.log`

### tools/gate.py
- `M5: 27 requirements, 6 not proven`. Before this task it was 26 not proven.
  - The 6 left: FIELD-16, CELL-05c, CHK-04, CHK-05, CHK-31, CHK-32. They belong to tasks R and E, or are cut for the trip (plan, section 5).
- `M6: 11 requirements, 6 not proven` (unchanged).
- `M7: 35 requirements, 29 not proven` (unchanged).

### Git
- Worktree `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_e836e29a-cad-2`, branch `worktree-wf_e836e29a-cad-2`, started from `7ea7905` (= HEAD at the start, so it holds 7ea7905).
- Commits, in order:
  1. `5af0089`: screen, rows, fields, queue, route, time field, screen kept on, texts.
  2. `eb9905c`: screen tests; the screen-on is asked outside a frame.
  3. `96bd25e`: field tests; a field is replaced only by a read that brings something new.
  4. `e252872`: gate test, reading order, queue tests; the unit drawn before anything is typed.
  5. `363733d`: screen cases and their registration; screen-awake and time-field tests; a unit not decided is said under its field.
  6. `31dbaad`: `integration_test/save_and_kill_test.dart`.
  7. `3d1bb4b`: the French non-breaking space before a colon; the test of the route table; removed the requirement ids from two file headers that do not prove them.
- `git status --short` prints nothing.

### What I built
**The route and the screen**
- `lib/navigation/routes/run_routes.dart`: `RunRoutes.run = '/run'` (argument `RunRoute`) and `RunRoutes.openRun(context, runId, {focusStepKey})`.
- `lib/navigation/app_navigation.dart`: the import line plus the `RunRoutes.screens` line. That is two lines, not one: the import is needed.
- `lib/ui/run/run_screen.dart`:
  - `RunScreen(runId, runs, focusStepKey, parts = PlainRunRowParts(), awake = ChannelScreenAwake(), places)`.
  - One `RunKeepGoing` held in its State and passed in every `RunPartContext`.
  - The shared `ScreenBar`: the list title, the progress `n / N`, and `RunClosingMenu` while the run is in progress.
  - One `SingleChildScrollView` (`Key('runList')`) holding: unplaced judgements, then headers, sections and rows, then the free notes, then `CompleteButton` (in progress only).
  - States: loading, read failed with "Try again", gone (a `RowReadingViewModel`), unreadable (in progress or closed), closed (read-only).
- `lib/ui/run/run_view_model.dart`: `RunViewModel extends RowReadingViewModel<RunRead>`. It listens to `runs`, `runContent` and `settings`; `isGone` is true for `RunGone`.

**The rows and fields**
- `lib/ui/run/run_rows.dart`:
  - `RunRowsContext`, and `RunRow` for every row kind.
  - The step row: a 64 dp box on the left, one touch passes and a touch on a passed box clears. While its write runs the box shows a spinner, says "saving…", and a second touch sends nothing.
  - The second control, a 64 dp "more" button at the far end of the row, at least 24 dp from the box. It opens a sheet: Failed / Skipped (only when `maySkip`) / Clear.
  - Notes and child notes (set in under the parent), reminders (icon, the word "Reminder", the number, no box), sub-step and undecided kinds (said on the row).
  - Headers: diver, location and buddy (optional) as text fields; date (`CalendarDateField`, latest = today) plus time (`TimeField`). A date refused with `RefusedCellsAtDate` says its positions and offers "Open the unit". Other header values as fields.
  - Values: number fields; text fields; cell ages (R10) with `CellAgeWarnings` when `judged` is not null; "cannot be entered in this version" for hours-and-minutes, choice and date (D61 (k)).
  - A slot with no target gets no field and the sentence of its position (no cell, several cells, takes no value).
  - The timer fallback and the worksheet fallback (map C.4, and the contract of task S).
- `lib/ui/run/run_fields.dart`:
  - `RunNumberField`, the one number field:
    - saved at every change through the queue: a number; or the text as typed with no number (D61 (b)); or both null when emptied;
    - the decimal mark of the phone;
    - no minus sign in an mV field (D61 (c));
    - never replaced by a read while it has the focus, while a write of it runs, or when the view brings nothing new since the diver typed;
    - "not saved" in place, in the neutral line;
    - "Required" or "Optional" in words before any touch; "missing" only when `blocksCompletion`;
    - "not a number yet" and the judgements of the slot shown once the field loses the focus;
    - the unit as a suffix icon, so it is visible before typing; a unit not decided is said under the field.
  - `RunTextField`, the same rules for text.
  - `RunJudgements`: a warning at its level (word, icon, colour, through `NoticeBox` and `levelStyle`), "at least" with its questions, and "not judged" in the neutral box.
- `lib/ui/run/run_texts.dart`: words for a judgement, a limit (side, whether the number itself raises it, number with the phone's mark, unit), a unit, a duration, and "keep going". Nothing is judged there.

**Writes, place, access**
- `lib/ui/run/run_write_queue.dart`:
  - `RunWriteQueue implements RunRowWrites`: a write starts only once the one before it has ended; every write runs inside `runWrite`.
  - `drained` waits for the writes asked so far.
  - `troubleOf(outcome)` covers all five outcomes.
- `lib/ui/run/run_places.dart`: `RunPlaces`, and `MemoryRunPlaces` (memory of the process).
- `lib/ui/run/run_access.dart`: `RunsSource`, `RunsData` and `runsSourceOf(DiverData)`, until wave 3.

**Platform and widgets**
- `lib/platform/screen_awake/screen_awake.dart`: `ScreenAwake`, `ChannelScreenAwake` and `FakeScreenAwake`. `MissingPluginException` and `PlatformException` give false, never a throw.
- `android/app/src/main/kotlin/.../MainActivity.kt`: a `MethodChannel` that sets and clears `FLAG_KEEP_SCREEN_ON`. No package, no permission, manifest untouched.
- `lib/widgets/time_field/time_field.dart`: `TimeField`, HH:MM, with a neutral error read in the field's label, after the focus is lost.
- The screen is kept on only while: a run in progress is shown, its route is on top, and the application is resumed or inactive. It is released on hidden or paused, asked again on return to the foreground, and released when the screen is left or the run closes. It is applied outside a frame (no frames are drawn in the background).
- No draft notice is shown on the run screen.

**Tests** (every row kind of the Sidewinder list is built from the view types in `test/ui/run/run_fixtures.dart`, INVENTED fixtures)
- `test/ui/run/run_screen_test.dart`: 36 tests (steps, the other rows, header and notes, the list, left and found again, screen kept on, a screen on top under D62 (e)).
- `test/ui/run/run_fields_test.dart`: 21 tests.
- `test/ui/run/run_write_queue_test.dart`: two fast writes in order; a slow one then a fast one; a failure logged once; timer saves in the same queue; outcomes.
- `test/ui/run/run_semantics_test.dart`: the reading order of a step row and of a value per cell.
- `test/ui/run/run_screen_guidelines_test.dart`: the M5 gate. 7:1 for every text in the four themes on the whole screen; every touchable node of the list at least 64 dp; each of 18 row kinds scrolled into view on a 360x640 phone.
- `test/platform/screen_awake/screen_awake_test.dart` and `test/widgets/time_field/time_field_test.dart`.
- `test/ui/screen_cases/run_cases.dart`: 3 cases (in progress with every row kind and every judgement form; completed; unreadable). Registered in `test/ui/screens_test.dart`, with `RunRoute(41)` added to `_sampleArguments`. The run cases take about 20 s.
- **The real shipped Sidewinder list:** `shippedSidewinderView()` builds a view from the generated `sidewinder.json` without the repository. It maps rows, texts, ticks, values and timers (through `rowTimerOf`). It does NOT build the worksheets or the application texts. A widget test draws every row of it in order, with a box exactly on the steps. The R35 timer of the shipped file drives the timer-fallback test.
- `integration_test/save_and_kill_test.dart`:
  - Phases `write` and `read`, chosen by `--dart-define=SAVE_AND_KILL_PHASE`, on the folders of the installed app. They are **waiting for wave 3** and fail at once with "waiting for wave 3" while no runs repository reaches the screen.
  - With no phase (what `check.sh` runs on Linux): it asserts, as "present behaviour, not decided", that the screen of a run started on the real start-up data says "The checklist could not be read". It passes now, and will fail once wave 3 joins the repository, which forces the real run.

### Where I left the plan, the map or the contract (no seam changed)
1. **The repository is reached through `RunsData` / `runsSourceOf`** (`run_access.dart`). `DiverData.runs()` belongs to task R, and `app.dart` and `application_data.dart` are not my files. Until G joins them, the route gives a source that throws `RunsNotReachable`, so the screen says it could not read the run.
2. **The place where a run was left is kept in memory only** (`MemoryRunPlaces.ofProcess`). The settings store has no key for it, and its keys are an enum in `lib/data/settings`, which is not my file. So after a kill the screen opens at the first step not answered. The key I need is listed under "Changes needed in files that are not mine".
3. **Placeholders:** the contract says a `RunEntryNumber` "is shown with that unit". I write the unit only when it follows the setting or is not decided. Units of the file are already printed by the Sidewinder texts themselves ("{V18} bar", "{V8}% O2", "{V12} hours"), so adding them would double them. An empty value is shown as a visible blank `____`.
4. **Map C.4 says the computed columns are not shown; the contract of task S (round 2, which wins) says to draw them.** I draw the columns that the row fills (`filledHere`):
   - typed columns as fields;
   - `ShownNumber` as given;
   - `ComputationMissing` as nothing;
   - `ComputationNotDone` as a dash, plus ONE line per distinct reason under the table.
   I draw no read-only copy of a column typed at another row, so its warnings are drawn once, where it is typed.
5. **Map D.3 `RunRowAddons` is replaced by the seam `RunRowParts`** (plan verdict 9).
6. **The plan asked for screen cases per row kind.** I made 3 whole-list cases. The per-kind check scrolls each of 18 kinds into view in the guidelines test.

### Requirements my tests prove (each named beside its quoted sentence)
- PLAT-08 and PLAT-09: `run_screen_guidelines_test.dart`. PLAT-09 also has a small-phone test.
- PLAT-10: `run_screen_test.dart`, three tests (left, closed run, background then foreground).
- FIELD-37, 38, 32, 33, 34, 18: `run_screen_test.dart`. FIELD-32 is "the part of the screen": the failed mark is saved; recording it is task R's.
- FIELD-17, 55, 22, 15: `run_screen_test.dart`.
- FIELD-14 and FIELD-19: `run_fields_test.dart`, each named "the part of the screen".
- CHK-06, 08, 26, 27: `run_screen_test.dart`.
- CHK-07: `run_fields_test.dart`, the part of the screen.
- CHK-19: `run_fields_test.dart`, the part "during the checklist".

### Faults (in the copy; script `/tmp/claude-1000/s/999080772659/scratchpad/trip-s/faults.py`, log `faults.log`)
19 of the 20 planted faults were caught. F12 as first planted was not a fault, because a second guard held. Planting both guards (F12b) was caught.

| Fault | Result | What the test printed |
|---|---|---|
| F1 pass writes "failed" | caught | `Actual: ['saveStepState(41, fixture.R8, failed)']` |
| F2 skip on a mandatory step | caught | `Found 1 widget with text "Skipped / not applicable"` |
| F3 warning shown while typing | caught | `Found 1 widget with text "Warning: At or below 7.5 %."` |
| F4 field overwritten by a read | caught | `Expected: '12' Actual: '1'` |
| F5 writes out of order | caught | `Expected: ['start slow'] Actual: ['start slow', 'start fast']` |
| F6 a point where the region uses a comma | caught | `Expected: '9,5' Actual: '9.5'` |
| F7 screen left on | caught | `Expected: false Actual: <true>` |
| F8 a warning computed by the screen | caught | `Found 2 widgets with type "NoticeBox"` |
| F9 required shown as missing on a step not passed | caught | `Found 8 widgets with text "Missing: …"` |
| F10 a position with no cell given a field | caught | `Found 0 widgets with text "Cell 1: no cell is installed…"` |
| F11 draft notice on the run screen | caught | `Found 1 widget with type "DraftNotice"` |
| F12 one guard of the double touch removed | not caught (the second guard held) | — |
| F12b both guards removed | caught | `Which: at location [1] is [` (a second write) |
| F13 minus sign in mV | caught | `Expected: '9' Actual: '-9'` |
| F14 half-typed text not saved as typed | caught | `does not contain ', null, 9,, '` |
| F15 unit drawn only once typing starts | caught | contrast `Text("m"…) found 1.00`, four themes |
| F16 a 48 dp target | caught | `Expected ≥ 64.0 Actual: <48.0>` |
| F17 screen kept on for a closed run | caught | `Expected: false Actual: <true>` |
| F18 not reopened where it was left | caught | `Expected: true Actual: <false>` |
| F19 progress counts reminders | caught | `Found 0 widgets with text "3 / 14"` |
| F20 the box of a closed run writes | caught | `unexpected actions: [tap]` |

### Existing tests I corrected (only the lines my change made wrong; no assertion weakened)
- `test/navigation/app_navigation_test.dart`:
  - "three" becomes "four" route files, and `...RunRoutes.screens.keys` is added;
  - `RunRoutes.run: RunRoute` is added to `_takes`;
  - `RunRoute(1)` is added to `_arguments`.
- `test/ui/screens_test.dart`: the registration of `runCases`, `RunRoute(41)` in `_sampleArguments`, `expect(runCases, isNotEmpty)`, and "run" in one test title. The brief gave me this registration.

### New texts: 101 keys "run*" in the five .arb files
- The anchor is `runTitle`, at the end of each file.
- Every key is a draft: "Draft, not validated by Arnaud: new wording. Kind (a|b). …". The fr, es, de and pl versions carry the translation-draft marks the other keys carry.
- In the French file, a colon follows U+00A0 (shown as a plain space below). Two French lines differ from the table:
  - runTimeLabel = "Heure (format : HH:MM)"
  - runTimeErrorShape = "Saisissez l'heure au format : HH:MM, sur 24 heures."

| Key | English | French | Spanish | German | Polish | Kind | Source |
|---|---|---|---|---|---|---|---|
| runTitle | Checklist | Checklist | Lista de verificación | Checkliste | Lista kontrolna | a | new |
| runLoading | Opening the checklist… | Ouverture de la checklist… | Abriendo la lista… | Checkliste wird geöffnet… | Otwieranie listy… | a | new |
| runReadFailed | The checklist could not be read. | La checklist n'a pas pu être lue. | No se pudo leer la lista. | Die Checkliste konnte nicht gelesen werden. | Nie udało się odczytać listy. | a | new |
| runGone | This checklist no longer exists. | Cette checklist n'existe plus. | Esta lista ya no existe. | Diese Checkliste gibt es nicht mehr. | Ta lista już nie istnieje. | a | new |
| runUnreadableInProgress | This checklist cannot be read: nothing of it can be shown, and it cannot be completed. | Cette checklist ne peut pas être lue : rien ne peut en être affiché, et elle ne peut pas être terminée. | Esta lista no se puede leer: no se puede mostrar nada de ella y no se puede completar. | Diese Checkliste kann nicht gelesen werden: Nichts davon kann angezeigt werden, und sie kann nicht abgeschlossen werden. | Tej listy nie można odczytać: nie można nic z niej pokazać ani jej zakończyć. | a | D63 (c) |
| runUnreadableClosed | This checklist cannot be read: nothing of it can be shown. | Cette checklist ne peut pas être lue : rien ne peut en être affiché. | Esta lista no se puede leer: no se puede mostrar nada de ella. | Diese Checkliste kann nicht gelesen werden: Nichts davon kann angezeigt werden. | Tej listy nie można odczytać: nie można nic z niej pokazać. | a | new |
| runClosedCompleted | This checklist is completed: it can no longer be changed. | Cette checklist est terminée : elle ne peut plus être modifiée. | Esta lista está completada: ya no se puede cambiar. | Diese Checkliste ist abgeschlossen: Sie kann nicht mehr geändert werden. | Ta lista jest zakończona: nie można jej już zmienić. | a | REQ L175 |
| runClosedAborted | This checklist was aborted: it can no longer be changed. | Cette checklist a été interrompue : elle ne peut plus être modifiée. | Esta lista se abortó: ya no se puede cambiar. | Diese Checkliste wurde abgebrochen: Sie kann nicht mehr geändert werden. | Ta lista została przerwana: nie można jej już zmienić. | a | REQ L173 |
| runProgress | {done} / {total} | = | = | = | = | a | new |
| runProgressSpoken | {done} of {total} steps answered | {done} étapes sur {total} répondues | {done} de {total} pasos respondidos | {done} von {total} Schritten beantwortet | Odpowiedziano na {done} z {total} kroków | a | new |
| runNumbered | {number}. {text} | = | = | = | = | a | new |
| runReminder | Reminder: {text} | Rappel : {text} | Recordatorio: {text} | Erinnerung: {text} | Przypomnienie: {text} | b | REQ L100 |
| runReminderNumbered | {number}. Reminder: {text} | {number}. Rappel : {text} | {number}. Recordatorio: {text} | {number}. Erinnerung: {text} | {number}. Przypomnienie: {text} | b | REQ L100 |
| runBoxPass | Step {number}, {state}: touch to mark it passed | Étape {number}, {state} : toucher pour la marquer réussie | Paso {number}, {state}: toque para marcarlo como superado | Schritt {number}, {state}: tippen, um ihn als bestanden zu markieren | Krok {number}, {state}: dotknij, aby oznaczyć jako zaliczony | a | REQ L86 |
| runBoxClear | Step {number}, passed: touch to clear it | Étape {number}, réussie : toucher pour l'effacer | Paso {number}, superado: toque para borrarlo | Schritt {number}, bestanden: tippen, um es zu löschen | Krok {number}, zaliczony: dotknij, aby wyczyścić | a | new |
| runBoxSaving | Step {number}: saving… | Étape {number} : enregistrement… | Paso {number}: guardando… | Schritt {number}: wird gespeichert… | Krok {number}: zapisywanie… | a | new |
| runOtherAnswers | Other answers for step {number} | Autres réponses pour l'étape {number} | Otras respuestas para el paso {number} | Weitere Antworten für Schritt {number} | Inne odpowiedzi dla kroku {number} | a | REQ L86 |
| runOtherAnswersTitle | Step {number} | Étape {number} | Paso {number} | Schritt {number} | Krok {number} | a | new |
| runAnswerFailed | Failed | Échec | Fallido | Fehlgeschlagen | Niezaliczony | b | REQ L86 |
| runAnswerSkipped | Skipped / not applicable | Sauté / sans objet | Omitido / no aplicable | Übersprungen / nicht zutreffend | Pominięty / nie dotyczy | b | REQ L86 |
| runAnswerClear | Clear the answer | Effacer la réponse | Borrar la respuesta | Antwort löschen | Wyczyść odpowiedź | a | new |
| runStateNotAnswered | Not answered | Sans réponse | Sin responder | Nicht beantwortet | Bez odpowiedzi | a | new |
| runStatePassed | Passed | Réussie | Superado | Bestanden | Zaliczony | a | new |
| runStateFailed | Failed | Échec | Fallido | Fehlgeschlagen | Niezaliczony | b | REQ L86 |
| runStateSkipped | Skipped / not applicable | Sautée / sans objet | Omitido / no aplicable | Übersprungen / nicht zutreffend | Pominięty / nie dotyczy | b | REQ L86 |
| runStepStateOptional | {state} (optional step) | {state} (étape facultative) | {state} (paso opcional) | {state} (optionaler Schritt) | {state} (krok opcjonalny) | b | REQ L85 |
| runTickNotDecided | Whether this step may be left unanswered is not decided yet (question {question}). | Le fait que cette étape puisse rester sans réponse n'est pas encore décidé (question {question}). | Aún no se ha decidido si este paso puede quedar sin responder (pregunta {question}). | Ob dieser Schritt unbeantwortet bleiben darf, ist noch nicht entschieden (Frage {question}). | Nie zdecydowano jeszcze, czy ten krok może pozostać bez odpowiedzi (pytanie {question}). | b | D61 (g) |
| runKindNotDecided | What this row is, is not decided yet (question {question}): nothing can be entered here. | La nature de cette ligne n'est pas encore décidée (question {question}) : rien ne peut être saisi ici. | Aún no se ha decidido qué es esta fila (pregunta {question}): aquí no se puede introducir nada. | Was diese Zeile ist, ist noch nicht entschieden (Frage {question}): Hier kann nichts eingegeben werden. | Nie zdecydowano jeszcze, czym jest ten wiersz (pytanie {question}): nie można tu nic wpisać. | a | new |
| runAppliesNotDecided | Whether this row applies to the unit is not decided yet (question {question}): it is shown. | Le fait que cette ligne s'applique à l'appareil n'est pas encore décidé (question {question}) : elle est affichée. | Aún no se ha decidido si esta fila se aplica al equipo (pregunta {question}): se muestra. | Ob diese Zeile für das Gerät gilt, ist noch nicht entschieden (Frage {question}): Sie wird angezeigt. | Nie zdecydowano jeszcze, czy ten wiersz dotyczy urządzenia (pytanie {question}): jest wyświetlany. | a | D61 (g) |
| runValuesNotDecided | Whether this row has values to enter is not decided yet (question {question}). | Le fait que cette ligne ait des valeurs à saisir n'est pas encore décidé (question {question}). | Aún no se ha decidido si esta fila tiene valores que introducir (pregunta {question}). | Ob diese Zeile Werte zur Eingabe hat, ist noch nicht entschieden (Frage {question}). | Nie zdecydowano jeszcze, czy ten wiersz ma wartości do wpisania (pytanie {question}). | a | new |
| runSubStepNotSupported | This version of the application cannot tick a sub-step: it is shown as text. | Cette version de l'application ne peut pas cocher une sous-étape : elle est affichée comme texte. | Esta versión de la aplicación no puede marcar un subpaso: se muestra como texto. | Diese Version der Anwendung kann einen Unterschritt nicht abhaken: Er wird als Text angezeigt. | Ta wersja aplikacji nie może odhaczyć podkroku: jest wyświetlany jako tekst. | a | D61 (k) |
| runSectionTitleNotDecided | The title of this section is not decided yet (question {question}). | Le titre de cette section n'est pas encore décidé (question {question}). | Aún no se ha decidido el título de esta sección (pregunta {question}). | Der Titel dieses Abschnitts ist noch nicht entschieden (Frage {question}). | Nie zdecydowano jeszcze tytułu tej sekcji (pytanie {question}). | a | new |
| runNotDecidedYet | Not decided yet (question {question}). | Pas encore décidé (question {question}). | Aún no decidido (pregunta {question}). | Noch nicht entschieden (Frage {question}). | Jeszcze nie zdecydowano (pytanie {question}). | a | D37 |
| runNotJudged | Not judged: {reason} | Non évalué : {reason} | No evaluado: {reason} | Nicht bewertet: {reason} | Nie oceniono: {reason} | a | D37 |
| runReasonNoCell | no cell is known for this value. | aucune cellule n'est connue pour cette valeur. | no se conoce ninguna célula para este valor. | für diesen Wert ist keine Zelle bekannt. | dla tej wartości nie jest znana żadna cela. | a | new |
| runReasonZeroDivisor | a number the computation divides by is zero. | un nombre par lequel le calcul divise vaut zéro. | un número por el que divide el cálculo es cero. | eine Zahl, durch die die Berechnung teilt, ist null. | liczba, przez którą dzieli obliczenie, wynosi zero. | a | new |
| runWarningAtLeast | {level}, or higher: not decided yet (question {questions}). {text} | {level}, ou plus : pas encore décidé (question {questions}). {text} | {level}, o superior: aún no decidido (pregunta {questions}). {text} | {level} oder höher: noch nicht entschieden (Frage {questions}). {text} | {level} lub wyżej: jeszcze nie zdecydowano (pytanie {questions}). {text} | b | D37 (c) |
| runWarningAbove | Above {limit}. | Au-dessus de {limit}. | Por encima de {limit}. | Über {limit}. | Powyżej {limit}. | b | REQ L127 |
| runWarningAtOrAbove | At or above {limit}. | À {limit} ou au-dessus. | En {limit} o por encima. | Bei {limit} oder darüber. | Równe {limit} lub powyżej. | b | REQ L127 |
| runWarningBelow | Below {limit}. | En dessous de {limit}. | Por debajo de {limit}. | Unter {limit}. | Poniżej {limit}. | b | REQ L127 |
| runWarningAtOrBelow | At or below {limit}. | À {limit} ou en dessous. | En {limit} o por debajo. | Bei {limit} oder darunter. | Równe {limit} lub poniżej. | b | REQ L127 |
| runWarningOutsideLimit | Outside a limit of the checklist. | En dehors d'une limite de la checklist. | Fuera de un límite de la lista. | Außerhalb eines Grenzwerts der Checkliste. | Poza limitem listy. | b | new |
| runWarningAnswersRule | Does not agree with another answer of this checklist. | Ne concorde pas avec une autre réponse de cette checklist. | No concuerda con otra respuesta de esta lista. | Stimmt nicht mit einer anderen Antwort dieser Checkliste überein. | Nie zgadza się z inną odpowiedzią tej listy. | b | new |
| runWarningFailedStep | This step failed. | Cette étape a échoué. | Este paso ha fallado. | Dieser Schritt ist fehlgeschlagen. | Ten krok nie został zaliczony. | b | REQ L86 |
| runWarningTimedTestStopped | The test was stopped before its duration. | Le test a été arrêté avant sa durée. | La prueba se detuvo antes de su duración. | Der Test wurde vor Ablauf seiner Dauer beendet. | Test zatrzymano przed upływem jego czasu. | b | REQ L92 |
| runWarningSolidStateZero | The solid state sensor reads 0 mV in air. | Le capteur à état solide indique 0 mV dans l'air. | El sensor de estado sólido marca 0 mV en aire. | Der Festkörpersensor zeigt 0 mV an Luft. | Czujnik półprzewodnikowy wskazuje 0 mV w powietrzu. | b | REQ L151 |
| runWarningNotJudgedAtClosing | This checklist could not be judged when it was closed. | Cette checklist n'a pas pu être évaluée à sa clôture. | Esta lista no se pudo evaluar al cerrarse. | Diese Checkliste konnte beim Schließen nicht bewertet werden. | Tej listy nie udało się ocenić przy zamknięciu. | b | D36 (2) |
| runNumberWithUnit | {number} {unit} | = | = | = | = | a | new |
| runLabelledValue | {label}: {value} | {label} : {value} | = | = | = | a | new |
| runNoValue | nothing entered | rien de saisi | nada introducido | nichts eingegeben | nic nie wpisano | a | new |
| runUnitMetres / runUnitFeet / runUnitKilograms / runUnitPounds | m / ft / kg / lb | same | same | same | same | b | REQ L37 |
| runUnitMonths | months | mois | meses | Monate | miesiące | a | new |
| runUnitYears | years | ans | años | Jahre | lata | a | new |
| runUnitNotDecided | Unit not decided yet (question {question}) | Unité pas encore décidée (question {question}) | Unidad aún no decidida (pregunta {question}) | Einheit noch nicht entschieden (Frage {question}) | Jednostka jeszcze nie ustalona (pytanie {question}) | a | D61 (c) |
| runRequired | Required | Obligatoire | Obligatorio | Erforderlich | Wymagane | b | REQ L84 |
| runOptional | Optional | Facultatif | Opcional | Optional | Opcjonalne | b | REQ L101 |
| runRequiredNotDecided | Whether this value is required is not decided yet (question {question}). | Le caractère obligatoire de cette valeur n'est pas encore décidé (question {question}). | Aún no se ha decidido si este valor es obligatorio (pregunta {question}). | Ob dieser Wert erforderlich ist, ist noch nicht entschieden (Frage {question}). | Nie zdecydowano jeszcze, czy ta wartość jest wymagana (pytanie {question}). | b | D61 (g) |
| runMissing | Missing: needed to complete the checklist. | Manquant : nécessaire pour terminer la checklist. | Falta: necesario para completar la lista. | Fehlt: zum Abschließen der Checkliste nötig. | Brak: potrzebne do zakończenia listy. | b | REQ L84 |
| runNotANumber | Not a number yet: kept as typed, and counted as missing. | Pas encore un nombre : gardé tel que saisi, et compté comme manquant. | Aún no es un número: se guarda tal como se escribió y cuenta como faltante. | Noch keine Zahl: wie eingegeben gespeichert und als fehlend gezählt. | To jeszcze nie liczba: zachowano jak wpisano i liczy się jako brak. | a | D61 (b) |
| runNotSaved | Not saved: what you entered is still shown here. | Non enregistré : ce que vous avez saisi reste affiché ici. | No guardado: lo que introdujo sigue mostrándose aquí. | Nicht gespeichert: Ihre Eingabe wird hier weiter angezeigt. | Nie zapisano: to, co wpisano, jest nadal widoczne. | a | new |
| runNotSavedNotStorable | Not saved: this cannot be stored as typed. | Non enregistré : ceci ne peut pas être stocké tel que saisi. | No guardado: esto no se puede almacenar tal como se escribió. | Nicht gespeichert: Dies kann nicht wie eingegeben gespeichert werden. | Nie zapisano: nie można tego zapisać w tej postaci. | a | new |
| runNotSavedClosed | Not saved: the checklist was closed or cancelled. | Non enregistré : la checklist a été clôturée ou annulée. | No guardado: la lista se cerró o se canceló. | Nicht gespeichert: Die Checkliste wurde geschlossen oder verworfen. | Nie zapisano: lista została zamknięta lub anulowana. | a | new |
| runValueTypeNotDecided | What this value is, is not decided yet (question {question}): it cannot be entered. | La nature de cette valeur n'est pas encore décidée (question {question}) : elle ne peut pas être saisie. | Aún no se ha decidido qué es este valor (pregunta {question}): no se puede introducir. | Was dieser Wert ist, ist noch nicht entschieden (Frage {question}): Er kann nicht eingegeben werden. | Nie zdecydowano jeszcze, czym jest ta wartość (pytanie {question}): nie można jej wpisać. | a | new |
| runCannotBeTyped | This value cannot be entered in this version of the application: the free notes can hold it. | Cette valeur ne peut pas être saisie dans cette version de l'application : les notes libres peuvent la recevoir. | Este valor no se puede introducir en esta versión de la aplicación: las notas libres pueden recogerlo. | Dieser Wert kann in dieser Version der Anwendung nicht eingegeben werden: Die freien Notizen können ihn aufnehmen. | Tej wartości nie można wpisać w tej wersji aplikacji: można ją zapisać w wolnych notatkach. | a | D61 (k) |
| runValueLabel | Value | Valeur | Valor | Wert | Wartość | a | new |
| runCellValue | Cell {position}, {label} | Cellule {position}, {label} | Célula {position}, {label} | Zelle {position}, {label} | Cela {position}, {label} | a | REQ L123 |
| runStepValueSpoken | Step {number}, {label} | Étape {number}, {label} | Paso {number}, {label} | Schritt {number}, {label} | Krok {number}, {label} | a | new |
| runCellNone | Cell {position}: no cell is installed at this position on the date of the checklist, so nothing can be entered for it. | Cellule {position} : aucune cellule n'est installée à cette position à la date de la checklist, donc rien ne peut être saisi pour elle. | Célula {position}: no hay ninguna célula instalada en esta posición en la fecha de la lista, así que no se puede introducir nada para ella. | Zelle {position}: An dieser Position ist am Datum der Checkliste keine Zelle eingebaut, daher kann dafür nichts eingegeben werden. | Cela {position}: w dniu listy na tej pozycji nie jest zainstalowana żadna cela, więc nie można nic dla niej wpisać. | b | REQ L170, D61 (a) |
| runCellSeveral | Cell {position}: several cells are installed at this position on the date of the checklist; which one was read is not guessed, so nothing can be entered for it. | Cellule {position} : plusieurs cellules sont installées à cette position à la date de la checklist ; celle qui a été lue n'est pas devinée, donc rien ne peut être saisi pour elle. | Célula {position}: hay varias células instaladas en esta posición en la fecha de la lista; no se adivina cuál se leyó, así que no se puede introducir nada para ella. | Zelle {position}: An dieser Position sind am Datum der Checkliste mehrere Zellen eingebaut; welche gelesen wurde, wird nicht erraten, daher kann dafür nichts eingegeben werden. | Cela {position}: w dniu listy na tej pozycji jest zainstalowanych kilka cel; nie zgadujemy, którą odczytano, więc nie można nic dla niej wpisać. | b | REQ L170 |
| runCellTakesNoValue | Cell {position}: nothing can be entered for this cell. {why} | Cellule {position} : rien ne peut être saisi pour cette cellule. {why} | Célula {position}: no se puede introducir nada para esta célula. {why} | Zelle {position}: Für diese Zelle kann nichts eingegeben werden. {why} | Cela {position}: dla tej celi nie można nic wpisać. {why} | a | new |
| runNothingToEnter | Nothing can be entered here. | Rien ne peut être saisi ici. | Aquí no se puede introducir nada. | Hier kann nichts eingegeben werden. | Nie można tu nic wpisać. | a | new |
| runCellAge | Cell {position}: {age}, installed on {date} | Cellule {position} : {age}, installée le {date} | Célula {position}: {age}, instalada el {date} | Zelle {position}: {age}, eingebaut am {date} | Cela {position}: {age}, zainstalowana {date} | b | sheet R10 |
| runCellAgeNotCounted | Cell {position}: installed on {date}; its age cannot be counted. | Cellule {position} : installée le {date} ; son âge ne peut pas être compté. | Célula {position}: instalada el {date}; su edad no se puede contar. | Zelle {position}: eingebaut am {date}; ihr Alter kann nicht gezählt werden. | Cela {position}: zainstalowana {date}; nie można policzyć jej wieku. | b | sheet R10 |
| runCellAgeNoDate | Cell {position}: no installation date, so its age cannot be counted. | Cellule {position} : pas de date d'installation, donc son âge ne peut pas être compté. | Célula {position}: sin fecha de instalación, así que su edad no se puede contar. | Zelle {position}: kein Einbaudatum, daher kann ihr Alter nicht gezählt werden. | Cela {position}: brak daty instalacji, więc nie można policzyć jej wieku. | b | REQ L135 |
| runDurationSeconds / runDurationMinutes | {number} s / {number} min | same | same | same | same | a | new |
| runTimerMinimum | Duration of the test: at least {duration}. | Durée du test : au moins {duration}. | Duración de la prueba: al menos {duration}. | Dauer des Tests: mindestens {duration}. | Czas testu: co najmniej {duration}. | b | REQ L91 |
| runTimerMaximum | Duration of the test: at most {duration}. | Durée du test : au plus {duration}. | Duración de la prueba: como máximo {duration}. | Dauer des Tests: höchstens {duration}. | Czas testu: najwyżej {duration}. | b | REQ L91 |
| runTimerKeepGoingOffered | The test may go on after this duration. | Le test peut continuer après cette durée. | La prueba puede continuar después de esta duración. | Der Test darf über diese Dauer hinaus weitergehen. | Test może trwać dłużej niż ten czas. | b | REQ L91 |
| runTimerKeepGoingNotOffered | The test does not go on after this duration. | Le test ne continue pas après cette durée. | La prueba no continúa después de esta duración. | Der Test geht über diese Dauer nicht hinaus. | Test nie trwa dłużej niż ten czas. | b | REQ L91 |
| runTimerKeepGoingNotGiven | The checklist does not say whether the test may go on after this duration. | La checklist ne dit pas si le test peut continuer après cette durée. | La lista no dice si la prueba puede continuar después de esta duración. | Die Checkliste sagt nicht, ob der Test über diese Dauer hinaus weitergehen darf. | Lista nie mówi, czy test może trwać dłużej niż ten czas. | b | new |
| runTimerKeepGoingNotDecided | Whether the test may go on after this duration is not decided yet (question {question}). | Le fait que le test puisse continuer après cette durée n'est pas encore décidé (question {question}). | Aún no se ha decidido si la prueba puede continuar después de esta duración (pregunta {question}). | Ob der Test über diese Dauer hinaus weitergehen darf, ist noch nicht entschieden (Frage {question}). | Nie zdecydowano jeszcze, czy test może trwać dłużej niż ten czas (pytanie {question}). | b | D37 |
| runTimerYourself | No timer is shown here in this version: time the test yourself. | Aucun minuteur n'est affiché ici dans cette version : chronométrez le test vous-même. | En esta versión no se muestra ningún temporizador aquí: cronometre la prueba usted mismo. | In dieser Version wird hier kein Timer angezeigt: Messen Sie die Zeit des Tests selbst. | W tej wersji nie ma tu stopera: zmierz czas testu samodzielnie. | a | plan §5 cut 6 |
| runTimerNotDecided | Duration not decided yet (question {question}). | Durée pas encore décidée (question {question}). | Duración aún no decidida (pregunta {question}). | Dauer noch nicht entschieden (Frage {question}). | Czas jeszcze nie ustalony (pytanie {question}). | a | new |
| runTimerNotSupported | This version of the application cannot time this test. | Cette version de l'application ne peut pas chronométrer ce test. | Esta versión de la aplicación no puede cronometrar esta prueba. | Diese Version der Anwendung kann diesen Test nicht zeitlich messen. | Ta wersja aplikacji nie może zmierzyć czasu tego testu. | a | new |
| runTimerHeld | Time held at the last test: {held} | Temps tenu au dernier test : {held} | Tiempo mantenido en la última prueba: {held} | Gehaltene Zeit beim letzten Test: {held} | Czas utrzymania w ostatnim teście: {held} | b | REQ L92 |
| runTimerNotStopped | A timer of this test was started and is not stopped. | Un minuteur de ce test a été démarré et n'est pas arrêté. | Se inició un temporizador de esta prueba y no se ha detenido. | Ein Timer dieses Tests wurde gestartet und nicht beendet. | Stoper tego testu został uruchomiony i nie zatrzymany. | a | new |
| runPrinted | As printed: {text} | Tel qu'imprimé : {text} | Tal como está impreso: {text} | Wie gedruckt: {text} | Jak wydrukowano: {text} | a | new |
| runWorksheetNotDone | {column}: {why} | {column} : {why} | = | = | = | a | D61 (i), D64 (a) |
| runTimeLabel | Time (HH:MM) | Heure (format : HH:MM) | Hora (HH:MM) | Uhrzeit (HH:MM) | Godzina (HH:MM) | a | REQ L167 |
| runTimeErrorShape | Type the time as HH:MM, on 24 hours. | Saisissez l'heure au format : HH:MM, sur 24 heures. | Escriba la hora como HH:MM, en 24 horas. | Geben Sie die Uhrzeit als HH:MM im 24-Stunden-Format ein. | Wpisz godzinę jako HH:MM, w formacie 24-godzinnym. | a | new |
| runTimeErrorHour | The hours go from 00 to 23. | Les heures vont de 00 à 23. | Las horas van de 00 a 23. | Die Stunden gehen von 00 bis 23. | Godziny mają wartości od 00 do 23. | a | new |
| runTimeErrorMinute | The minutes go from 00 to 59. | Les minutes vont de 00 à 59. | Los minutos van de 00 a 59. | Die Minuten gehen von 00 bis 59. | Minuty mają wartości od 00 do 59. | a | new |
| runDateCalendar | Choose the date of the checklist in a calendar | Choisir la date de la checklist dans un calendrier | Elegir la fecha de la lista en un calendario | Datum der Checkliste im Kalender wählen | Wybierz datę listy w kalendarzu | a | new |
| runDateAndTime | {date} {time} | = | = | = | = | a | new |
| runDateRefused | The date was not changed: on {date}, the cells of the unit at positions {positions} are not exactly one cell each, or are not the cells of the values entered. | La date n'a pas été changée : le {date}, les cellules de l'appareil aux positions {positions} ne sont pas exactement une cellule chacune, ou ne sont pas les cellules des valeurs saisies. | La fecha no se cambió: el {date}, las células del equipo en las posiciones {positions} no son exactamente una célula cada una, o no son las células de los valores introducidos. | Das Datum wurde nicht geändert: Am {date} sind die Zellen des Geräts an den Positionen {positions} nicht genau eine Zelle je Position, oder nicht die Zellen der eingegebenen Werte. | Data nie została zmieniona: w dniu {date} na pozycjach {positions} urządzenia nie ma dokładnie jednej celi na pozycję albo nie są to cele wpisanych wartości. | b | REQ L170, D61 (a) |
| runOpenUnit | Open the unit | Ouvrir l'appareil | Abrir el equipo | Gerät öffnen | Otwórz urządzenie | a | new |
| runNotesLabel | Free notes | Notes libres | Notas libres | Freie Notizen | Wolne notatki | b | REQ L95 |

I reused existing keys: `warningLine`, `warningLevel*`, `cannotJudge*`, `cellAgeReachedNoLimit`, `cellAgeNearingNoLimit`, `cellInstallationDateMissing`, `cellManufactureDateMissing`, `ageMonths`, `ageYears`, `commonTryAgain`, and the date errors through `cellDateError`.

### FOR THE NEXT TASKS
**G (the join)**
- **Route line:** in `run_routes.dart`, `runs: runsSourceOf(context.read<DiverData>())` becomes `runs: context.read<DiverData>().runs`. Then delete `RunsData`, `runsSourceOf` and `RunsNotReachable` from `run_access.dart` (keep `RunsSource`). `test/ui/screen_cases/run_cases.dart` (`RunCaseData implements RunsData`) then overrides `runs()`.
- **Parts:** pass `parts: <P's RunRowParts>` in the same builder.
- **beforeClosing:** `_beforeClosing` in `run_screen.dart` today returns `_queue.drained`. G adds: read again, then `stepTimersAtClosing(view.stepTimers, now, keptGoing: _keepGoing.byStep)`, writing through `_queue.saveTimer`.
- **settleStepTimers:** call it on the first ready read (`_modelChanged`) and on resume (`didChangeAppLifecycleState`, foreground).
- **Saves of a part:** `RunWriteQueue` is the screen's `RunRowWrites`. `RunRowsContext.partOf(row).numberField` builds `RunNumberField`, which saves `saveNumber(slot.target!, typedIn: spec.unit)`.
- **Integration test:** turn the no-phase test of `integration_test/save_and_kill_test.dart` into the write/read sequence on temporary folders.

**C (the closing)**
- `RunClosingMenu(runId, beforeClosing)` is in the bar's actions whenever `head.state` is inProgress. That includes a `RunUnreadable` in progress, where C must offer the abort only (C reads the run itself).
- `CompleteButton(runId, beforeClosing)` is the last element of the list, in progress only.
- After a closing the next read shows the run read-only, and the screen-on is released by itself.
- To go back to a blocker: `RunRoutes.openRun(context, runId, focusStepKey: blocker.stepKey)`.

**E (the entry points)**
- After `RunStarted`, call `RunRoutes.openRun(context, runId)`.
- After `StartRefusedRunInProgress(running)`, call `RunRoutes.openRun(context, running.runId)`.

**H (the history)**
- The row widgets are public: `RunRow(rows: RunRowsContext(view: record.view, queue: <any RunWriteQueue>, readOnly: true, parts: PlainRunRowParts(), keepGoing: RunKeepGoing(), changed: (_) {}), row: row)`.
- With `readOnly` true nothing writes: no box action, no second control, values shown as "label: value".
- `RunEntryCellAge.judged == null` draws the age and the installation date only.

### FOR THE DEVICE TESTER
- `save_and_kill_test` needs wave 3; until then each phase fails at once with "waiting for wave 3". The sequence after wave 3:
  1. `flutter test integration_test/save_and_kill_test.dart -d <serial> --dart-define=SAVE_AND_KILL_PHASE=write --no-uninstall`
  2. `adb -s <serial> shell am force-stop io.github.arnauddupuis.universalccrchecklist`
  3. `... --dart-define=SAVE_AND_KILL_PHASE=read`
  
  Each phase prints one line starting with `SAVE AND KILL:`.
- **Screen kept on, on the phone:**
  - set a short screen timeout and open a run: the screen must not sleep;
  - leave the run: it sleeps again;
  - `adb shell dumpsys window windows | grep -i KEEP_SCREEN_ON` should show the flag only on the run screen.
- **TalkBack:** check the reading of the box and of the "more" button.

### Decisions taken
1. The repository reaches the screen through `RunsData` / `runsSourceOf` until G.
2. The row last changed is kept in process memory; a settings key is asked for (below).
3. One non-lazy scrolling Column: about 50 rows, all built at once. This lets the screen bring a row into view, and lets the gate check every text.
4. Failed / Skipped / Clear sit in a bottom sheet opened by a "more" button (64 dp) at the far end of the row. "Clear" is offered when the step is answered.
5. The box shows only the state the view stores. While its write runs it shows a spinner and refuses touches.
6. Progress `n / N`: steps answered (passed, failed or skipped) out of the rows with a tick in the view.
7. "Not saved" is shown at once. "Not a number yet", "missing" and the judgements wait for the field to lose the focus.
8. A unit of the file goes beside the field; a unit not decided is said under it.
9. `runFieldIntegerDigits = 9`: an engineering bound under D5. A longer number stays "not a number yet", and the repository refuses what it cannot store.
10. A minus sign is refused only in mV fields (D61 (c)).
11. "Inactive" counts as on screen for the screen-on. A route on top releases the flag (D62 (e)), and it is asked again when the run screen comes back.
12. `beforeClosing` waits for the queue of writes.
13. A read replaces a field only when it brings an entry other than the one the field last saw, so a read that left before a save never clears what was typed.
14. A closed run starts with one sentence saying it can no longer be changed.

### Changes needed in files that are not mine (word for word for the main session)
1. `lib/data/settings/settings_store.dart`, in `enum SettingKey`, before the `;`:
   ```dart
   /// The row of the run in progress that the diver changed last, a text
   /// "<runId>:<rowKey>": the run screen reopens there (REQUIREMENTS.md:
   /// "it reopens where it was left"; map of M5, C.2, item 9). Absent when
   /// no run was changed.
   runLastChangedRow('run.lastChangedRow'),
   ```
   And in `SettingsRepository`, two methods: `Future<String?> runLastChangedRow()` (a failure reads as null, logged as a warning) and `Future<bool> setRunLastChangedRow(String value)`. Then a `RunPlaces` over them replaces `MemoryRunPlaces.ofProcess` in `run_routes.dart`. That is one line, mine or G's.
2. The doc comment of `lib/core/numbers/typed_decimal_parser.dart` (`digitMissing`) still says "saves nothing, and keeps the last stored value". Per D61 (b) and plan verdict 6, the field saves the text as typed with no number.

### What I did not do
- No real-repository widget test. The real Sidewinder view is built from the file without worksheets and without application texts (`shows`); wave 3 does it on the repository.
- The save-and-kill device phases are not run: they wait for wave 3.
- The place is not kept across a kill (needs the settings key above).
- Choice and date values are not built (LATER; the line "cannot be entered in this version" is shown).
- No content sheet touched. No schema touched. No device started. No Android build.
- The project copy in my scratch folder is kept without its build and .dart_tool folders: `/tmp/claude-1000/s/999080772659/scratchpad/trip-s/copy`, 105 MB in all for the scratch folder.

### Questions for Arnaud
none
