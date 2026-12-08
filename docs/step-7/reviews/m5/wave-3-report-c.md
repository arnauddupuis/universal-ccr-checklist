## Task C, wave 3 of the trip build: the closing screens (report)

I did not call the advisor.

### 1. Seams (first, as the brief asks)
No signature or meaning of a seam changed.
- `CompleteButton` and `RunClosingMenu` (lib/ui/run_closing) keep their constructors (`runId`, `beforeClosing`) and the type `BeforeClosing`. Each is now a StatefulWidget, so the "draw nothing" stub became the real control. Their doc comments are extended, not contradicted.
- The doc of `BeforeClosing` now also says what G built: the future completes with an error when a timer save does not end as saved (D65 (c)).
- One public addition: `enum RunClosingChoice { abort, cancel }` in run_closing_menu.dart, the values of the menu.

### 2. tools/check.sh: exit 0, on 3995aa3 with a clean tree
```
08:24 +4995 ~1: All tests passed!
test report: 191 suites, 1 skipped test(s), 1 allowed
coverage: 16687 of 17280 lines = 96.57% (minimum 85%), 174 files under lib/, 8 excluded
SAVE AND KILL: phase write, run 1, three changes
SAVE AND KILL: phase read, run 1, three changes kept
00:59 +6: All tests passed!
PASS
exit=0
```
- The script runs the Linux integration tests itself (save_and_kill, timer_background), so I ran nothing separately.
- The first run, at 57640f6 before any change, also exited 0.

### 3. Gate lines (`python3 -I tools/gate.py`)
- **M5:** "27 requirements, 3 not proven" (FIELD-16, CELL-05c, CHK-32). Unchanged.
- **M6:** "11 requirements, 1 not proven" (FIELD-43). Unchanged.
- **M7:** "35 requirements, 12 not proven". It was 20 on G's report. The 12 left are:
  - FIELD-20, FIELD-21, FIELD-51 to FIELD-54;
  - CHK-28 to CHK-30, CHK-47;
  - PRE-22b, PRE-23.

  All are LATER in the plan, except FIELD-20, which is H's.

### 4. Worktree and commits
- Worktree `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_d2f0e282-efc-1`, branch `worktree-wf_d2f0e282-efc-1`, started from 57640f6.
- Commits, in order: c5a6cfa, 2810cb1, 85f7903, 819ad02, 746a1bb, 5079781, afcf2f4, 3995aa3.
- `git status --short` is empty.

### 5. What I built, item by item

**Item 1, the big button** (c5a6cfa, 2810cb1)
- File: lib/ui/run_closing/complete_button.dart.
- Full width, at least `finalButtonMinimumHeight` (120 dp), TX4 written on it, in the filled style. It keeps the spacing of two opposed actions above it.
- First touch, in order:
  1. It reads the run.
  2. If a timer runs (D66 (a)), it asks first (item 11 below).
  3. It awaits `beforeClosing`.
  4. It calls `TimerAlerts.cancelAll`.
  5. It opens `/run/confirm`.
- While this runs, a second touch does nothing, and while the timers are stopped the button shows "Saving…".
- When `RunTimersNotSaved` comes back, it opens nothing, writes nothing, and says in place (neutral style): "The timers could not be saved, so nothing was closed. Try again." A new touch tries again.
- A read that fails says "The checklist could not be read."
- Tests: test/ui/run_closing/complete_button_test.dart (9 tests).

**Item 2, the final confirmation, `/run/confirm`** (c5a6cfa)
- Files: confirmation_screen.dart, closing_view_model.dart (a `RowReadingViewModel<RunRead>` that reads again on runs, runContent, settings and cells), and the helpers in closing_texts.dart.
- States:
  - loading;
  - read failed, with "Try again";
  - gone: said, with "Go to the home screen";
  - already closed: said with its outcome, with "Go to the unit";
  - unreadable in progress: TX7 only;
  - unreadable and closed: nothing but "Go to the unit".
- Content, top to bottom:
  - the title of the list and "Unit: …";
  - when `view.hasCriticalWarning`, a NoticeBox in the critical style with the word of the level;
  - what stops the completion: every `RunBlocker` as a full-width 64 dp target with its place ("Step N: text") and what is missing (the value or column label, "cell N", or the question of a notDecided blocker). A touch calls `RunRoutes.openRun(focusStepKey:)`;
  - the warnings, each counted once (`atThisRow` only, D65 (i)), grouped under their step, "Cell N:" when they are about a cell. "Not judged" items are in a neutral box;
  - the failed steps;
  - the skipped steps: the steps the diver skipped plus `view.skippedAtCompletion`, with the line of REQUIREMENTS.md line 86;
  - "Once completed, it can no longer be changed."
- Buttons:
  - normal: TX4 (filled, 120 dp), then TX7 (outlined, 64 dp), 24 dp apart;
  - critical: TX7 first and filled, TX4 second and outlined;
  - with blockers or not judged: one sentence in place of TX4, and TX7.
- Back is blocked only while a completion runs.
- The screen is kept on through `ScreenAwake` while the run is in progress and the page is drawn (D65 (g)).
- No draft notice.

**Item 3, the completion**
- The second touch calls `complete` once. While it runs, every control is disabled and the button says "Saving…".
- The outcomes:
  - `RunCompleted`: `cancelAll`, then `/run/completed`;
  - `CompletionRefused`: "Not completed: …" with its blockers;
  - `CompletionNotJudged`: said, the abort offered;
  - `RunAlreadyClosed` or `RunGone`: the screen reads again;
  - `WriteFailed`: "Could not be saved. Nothing changed.", and nothing is retried by itself.

**Item 4, `/run/completed`** (completed_screen.dart)
- TX5 and TX6 in headlineMedium, in the colour of the text, then "Done", which goes to the unit.
- It is pushed with `pushNamedAndRemoveUntil(isFirst)`, so back goes home and never to the run.
- It shows the lines only when its own read says the run is COMPLETED, and "This checklist is not completed." otherwise.

**Item 5, the abort** (abort_dialog.dart)
- One dialog, `AbortDialog`, opened from TX14 in the menu and from TX7.
- It shows TX15, TX16, TX17 (`runFieldDecoration`), then TX18 and TX19 on full-width rows, 24 dp apart.
- `barrierDismissible: false`; the done key calls an empty `onSubmitted`.
- On TX18, in order: `beforeClosing` when given (from the bar), then `cancelAll`, then `abort(reason)`. A reason of spaces only is sent as null.
- `RunAborted(reasonKept: false)` with a reason typed: "The checklist is aborted. The reason could not be saved." and "Go to the unit".
- Otherwise it goes to the unit screen (`pushNamedAndRemoveUntil(UnitsRoutes.unit, isFirst)`). No closing line.

**Item 6, a run that cannot be read**
- The menu reads the run on each touch. It offers abort and cancel for a run in progress (also unreadable), and nothing for a closed or gone run (a SnackBar says why).
- The confirmation never offers a completion for it.

**Item 7, the cancel** (cancel_dialog.dart)
- Title, line, "Cancel the checklist" and "Back to the checklist" on separate rows.
- No `beforeClosing`.
- `RunCancelled` (or `RunGone`): `cancelAll`, then home.
- `RunAlreadyClosed`: said, with "Go to the unit". `WriteFailed`: said in place.

**Item 8, a screen put on top**
- After an outcome, the dialogs and the confirmation navigate only if their route is current.
- Otherwise they keep the outcome and say it in place (the abort: "The checklist is aborted."; the completion: the closing lines drawn in place on the confirmation).

**Item 9, the texts**
- 59 keys `closing*` in the five files, after the last key (`@runNotesLabel`), each with the draft mark.
- TX4 to TX7 and TX14 to TX19 are held word for word against assets/checklists/app-texts.json by test/ui/run_closing/closing_texts_test.dart (each test names the TX and its "Shown" line).

**Item 10, D65** (g), (d), (i) and (b): see items 2 and 6.

**Item 11, D66 (a)**
- File: running_timers_dialog.dart.
- When the view holds a timer that is started and has no time held, the first touch calls nothing yet.
- It names each step ("Step N: text") and says "A test stopped before its duration is recorded as stopped."
- "Stop the timer and continue" and "Back to the checklist" are on separate rows; only the first goes on.

**Routes**
- lib/navigation/routes/run_closing_routes.dart: `RunClosingRoutes.confirm` and `completed`, each with a RunRoute, plus the helpers `openConfirmation`, `showCompleted`, `toUnit` and `toHome`.
- Registered in app_navigation.dart.

### 6. Where I left the plan, a map, a report or a brief
1. map-m7.md E.2 says "already closed: open /run/record". I followed the brief: the unit screen, no link to the record.
2. The brief and map-m7 quote line 171 as "correctly check … depend on it". REQUIREMENTS.md line 171 now says "correctly checked everything (need I remind you that your life depends on it)". The gate test quotes the file as it is, and that matches TX4.
3. `app_navigation.dart` and `screens_test.dart` each needed TWO lines, not one: the import and the entry of the list.
4. Two existing tests that my change made wrong, corrected (only those lines):
   - test/navigation/app_navigation_test.dart: the table of routes now includes RunClosingRoutes (one keys line, two `_takes` entries, one import);
   - test/ui/run/run_seams_test.dart: the test "the closing stubs draw nothing … until task C draws them" no longer holds by design. It is replaced by "the closing controls … call nothing by being drawn", and its helper `_drawsNothing`, now unused, is removed.
5. wave-3-review-g.md, "FOR WAVE 4", says "Cancel and abort also go through [beforeClosing]". My cancel does not call it, as the stub doc says ("a cancel records nothing and does not"); fault F22 holds that.

### 7. Requirements my tests prove (test file, test)
The gate test is test/completion/outcomes_test.dart. It runs on the real repository over a file database seeded from the shipped files, drives the screens, and builds the Sidewinder run answer by answer through the repository.
- **CHK-10** (line 171 with Arnaud's "Yes." to Q24, W8 open): two touches; the first records nothing; a double second touch completes ONCE (a counting subclass of `DatabaseRunsRepository`).
- **CHK-11** (line 172): TX5 and TX6 after the completion.
- **FIELD-36, FIELD-46, FIELD-59** (FIELD-59 for the screen part only), in the same test:
  - R15 (optional, its required value empty) and R46 are listed as skipped, and the record has them skipped;
  - the warning boxes counted on the confirmation equal the rows of `store.warningsOf` after the completion.
- **CHK-13 and FIELD-07:**
  - a failed R8: the critical line, TX7 first and filled, then the completion still possible;
  - the "at least" half runs on the INVENTED views, because no shipped file has a limit decided in part.
- **FIELD-30 (screen part) and D63 (a):** R13 failed with V8 missing is a blocker; every blocker is listed; no TX4.
- **CHK-12, CHK-33, CHK-34, CHK-35, CHK-39:**
  - from the bar on a fresh run, with a reason kept;
  - from TX7 with no reason;
  - a reason with a leading U+FEFF that the database refuses: the run is aborted and the dialog says both;
  - a running R35 timer is saved before the abort closes the run, and `cancelAll` comes last.
- **CHK-22 to CHK-25:** a cancel after an answer and after the confirmation was opened and left: the run is gone, absent from `summaries(unit)`, `cancelAll` called, home shown.
- **Rules R4.5 and R4.8:** back, a touch outside and the done key leave the run in progress; `beforeClosing` is awaited before the confirmation reads the run.

On the fake: CHK-34 and CHK-39 (abort_cancel_test.dart); CHK-24 (abort_cancel_test.dart); FIELD-30 and FIELD-31 for the screen part, FIELD-07, CHK-13 (confirmation_test.dart); PLAT-08 and PLAT-09 on the closing screens (closing_guidelines_test.dart).

### 8. Faults
22 planted in a copy in my scratch folder, all caught. Script: `/tmp/claude-1000/s/999080772659/scratchpad/trip-c/faults.py`; logs `faults-run1.log` and `faults-f4.log`. F4 was rerun because its first version did not compile; the second version was caught.

| Fault | What the tests printed |
|---|---|
| F1 one touch completes | `Found 0 widgets with type "RunConfirmationScreen"` (complete_button_test; the gate test too) |
| F2 TX7 second with a critical warning | `Expected: a value less than <772.0> Actual: <916.0>` (confirmation_test; outcomes_test) |
| F3 closing lines after an abort | `Found 0 widgets with type "UnitScreen"` (abort_cancel_test) |
| F4 an abort stopped by its reason | `Found 0 widgets with text "The checklist is aborted. The reason could…"` |
| F5 TX7 first for an "at least" below critical | `Found 1 widget with key 'closingCritical'` (confirmation_test and outcomes_test) |
| F6 an abort with no second confirmation | `Found 0 widgets with type "AbortDialog"` (5 tests) |
| F7 a cancel with no confirmation | `Found 0 widgets with type "CancelDialog"`; `Expected RunOpened Actual RunGone` (outcomes) |
| F8 a blocker dropped | `Found 0 widgets with key 'closingBlocker.5'` |
| F9 a blocker without its place | `Expected 'Step 1: Fixture step with a tick only \| …' Actual ' \| …'` |
| F10 the optional steps left unanswered missing from skipped | `Found 0 widgets with key 'closingSkipped.fixture.R46'`; outcomes: `…sidewinder.R15` |
| F11 a failed mandatory step with its value missing not a blocker | outcomes_test: `Found 0 widgets with key 'closingBlocker.27'` |
| F12 the confirmation opened before beforeClosing ended | `Expected: not contains 'cancelAll' Actual: ['cancelAll']` |
| F13 cancelAll never called | `Expected: contains 'cancelAll' Actual: []` |
| F14 a completion offered for an unreadable run | `Found 1 widget with key 'closingCompleteConfirm'` |
| F15 an abort offered for a closed unreadable run | `Found 1 widget with key 'closingMenuAbort'` |
| F16 a double touch completes twice | `Expected ['complete(41)'] Actual ['complete(41)', 'complete(41)']` |
| F17 the English of TX5 one word off | `Expected 'Always perform a bubble check.' Actual 'Always do a bubble check.'` |
| F18 a worksheet warning counted at both rows | `Found 1 widget with key 'closingWarning.2'` |
| F19 the confirmation not keeping the screen on | `Expected: true Actual: <false>` |
| F20 a blocker pushing a second run screen | `Expected: same instance as _RunScreenState#06d41 Actual: #dc9f0` |
| F21 a running timer stopped without asking (D66 (a)) | `Found 0 widgets with type "RunningTimersDialog"` |
| F22 the cancel calling beforeClosing | `Expected: <0> Actual: <1>` |

### 9. New texts (five languages; French with the non-breaking spaces of the file)
TX keys: TX4 to TX7 and TX14 to TX19. Their English is the shipped text, held by a test. Every other key is kind (a), a draft of task C. All four translations are my drafts, unchecked.

| Key | en | fr | es | de | pl | Kind, source |
|---|---|---|---|---|---|---|
| closingQuestion | Are you certain that you correctly checked everything (need I remind you that your life depends on it)? | Êtes-vous certain d'avoir tout vérifié correctement (dois-je vous rappeler que votre vie en dépend) ? | ¿Está seguro de haberlo comprobado todo correctamente (debo recordarle que su vida depende de ello)? | Sind Sie sicher, dass Sie alles richtig geprüft haben (muss ich Sie daran erinnern, dass Ihr Leben davon abhängt)? | Czy na pewno wszystko poprawnie sprawdziłeś (czy muszę przypominać, że od tego zależy twoje życie)? | TX4 |
| closingBubbleCheck | Always perform a bubble check. | Faites toujours un contrôle des bulles. | Haga siempre una comprobación de burbujas. | Führen Sie immer einen Blasentest durch. | Zawsze wykonuj kontrolę pęcherzyków. | TX5 |
| closingKnowYourPo2 | Always know your PO2! | Connaissez toujours votre PO2 ! | ¡Conozca siempre su PO2! | Kennen Sie immer Ihren PO2! | Zawsze znaj swoje PO2! | TX6 |
| closingAbortedOutcome | Aborted / Do not dive | Abandonnée / Ne pas plonger | Abortada / No bucear | Abgebrochen / Nicht tauchen | Przerwana / Nie nurkuj | TX7 |
| closingAbortAction | Abort / Do not dive | Abandonner / Ne pas plonger | Abortar / No bucear | Abbrechen / Nicht tauchen | Przerwij / Nie nurkuj | TX14 |
| closingAbortTitle | Abort this checklist? | Abandonner cette checklist ? | ¿Abortar esta lista de comprobación? | Diese Checkliste abbrechen? | Przerwać tę listę kontrolną? | TX15 |
| closingAbortLine | It is recorded as "Aborted / Do not dive" and can no longer be changed. | Elle est enregistrée comme « Abandonnée / Ne pas plonger » et ne peut plus être modifiée. | Se registra como «Abortada / No bucear» y ya no se puede cambiar. | Sie wird als „Abgebrochen / Nicht tauchen“ gespeichert und kann nicht mehr geändert werden. | Zostaje zapisana jako „Przerwana / Nie nurkuj” i nie można jej już zmienić. | TX16 |
| closingAbortReason | Reason (optional) | Raison (facultative) | Motivo (opcional) | Grund (optional) | Powód (opcjonalnie) | TX17 |
| closingAbortConfirm | Abort / Do not dive | Abandonner / Ne pas plonger | Abortar / No bucear | Abbrechen / Nicht tauchen | Przerwij / Nie nurkuj | TX18 |
| closingAbortBack | Back to the checklist | Retour à la checklist | Volver a la lista de comprobación | Zurück zur Checkliste | Wróć do listy kontrolnej | TX19 |
| closingMenu | Abort or cancel this checklist | Abandonner ou annuler cette checklist | Abortar o cancelar esta lista de comprobación | Diese Checkliste abbrechen oder verwerfen | Przerwij lub anuluj tę listę kontrolną | (a) |
| closingCancelAction / closingCancelConfirm | Cancel the checklist | Annuler la checklist | Cancelar la lista de comprobación | Checkliste verwerfen | Anuluj listę kontrolną | (a) |
| closingCancelTitle | Cancel this checklist? | Annuler cette checklist ? | ¿Cancelar esta lista de comprobación? | Diese Checkliste verwerfen? | Anulować tę listę kontrolną? | (a) |
| closingCancelLine | It is deleted and is not recorded. | Elle est supprimée et n'est pas enregistrée. | Se borra y no se registra. | Sie wird gelöscht und nicht gespeichert. | Zostaje usunięta i nie jest zapisywana. | (a), line 168 |
| closingCancelBack / closingTimersBack | Back to the checklist | Retour à la checklist | Volver a la lista de comprobación | Zurück zur Checkliste | Wróć do listy kontrolnej | (a) |
| closingConfirmTitle | Final confirmation | Confirmation finale | Confirmación final | Abschließende Bestätigung | Ostateczne potwierdzenie | (a) |
| closingLoading | Reading the checklist… | Lecture de la checklist… | Leyendo la lista de comprobación… | Die Checkliste wird gelesen… | Odczytywanie listy kontrolnej… | (a) |
| closingReadFailed | The checklist could not be read. | La checklist n'a pas pu être lue. | No se pudo leer la lista de comprobación. | Die Checkliste konnte nicht gelesen werden. | Nie udało się odczytać listy kontrolnej. | (a) |
| closingGone | This checklist no longer exists: it was cancelled. | Cette checklist n'existe plus : elle a été annulée. | Esta lista de comprobación ya no existe: se canceló. | Diese Checkliste gibt es nicht mehr: Sie wurde verworfen. | Ta lista kontrolna już nie istnieje: została anulowana. | (a) |
| closingGoHome | Go to the home screen | Aller à l'écran d'accueil | Ir a la pantalla de inicio | Zum Startbildschirm | Przejdź do ekranu głównego | (a) |
| closingGoToUnit | Go to the unit | Aller à l'unité | Ir a la unidad | Zur Einheit | Przejdź do jednostki | (a) |
| closingCompletedOutcome | Completed | Terminée | Completada | Abgeschlossen | Ukończona | (a) |
| closingAlreadyClosed | This checklist is already closed: {outcome}. | Cette checklist est déjà close : {outcome}. | Esta lista de comprobación ya está cerrada: {outcome}. | Diese Checkliste ist bereits abgeschlossen: {outcome}. | Ta lista kontrolna jest już zamknięta: {outcome}. | (a) |
| closingUnitLine | Unit: {unit} | Unité : {unit} | Unidad: {unit} | Einheit: {unit} | Jednostka: {unit} | (a) |
| closingHasCritical | This checklist has a critical warning. | Cette checklist a un avertissement critique. | Esta lista de comprobación tiene un aviso crítico. | Diese Checkliste hat eine kritische Warnung. | Ta lista kontrolna ma ostrzeżenie krytyczne. | (a), line 174 |
| closingBlockersHeading | What stops the completion | Ce qui empêche de terminer | Lo que impide completarla | Was den Abschluss verhindert | Co uniemożliwia ukończenie | (a) |
| closingBlockersSentence | The checklist cannot be completed until these are answered. | La checklist ne peut pas être terminée tant que ces points n'ont pas de réponse. | La lista de comprobación no se puede completar hasta que se respondan estos puntos. | Die Checkliste kann erst abgeschlossen werden, wenn diese Punkte beantwortet sind. | Listy kontrolnej nie można ukończyć, dopóki te punkty nie mają odpowiedzi. | (a) |
| closingStepLine | Step {number}: {text} | Étape {number} : {text} | Paso {number}: {text} | Schritt {number}: {text} | Krok {number}: {text} | (a) |
| closingBlockerNotAnswered | Not answered: this step is not optional. | Sans réponse : cette étape n'est pas facultative. | Sin respuesta: este paso no es opcional. | Nicht beantwortet: Dieser Schritt ist nicht optional. | Brak odpowiedzi: ten krok nie jest opcjonalny. | (a), line 85 |
| closingBlockerSkipped | Skipped, but this step is not optional. | Passée, mais cette étape n'est pas facultative. | Omitido, pero este paso no es opcional. | Übersprungen, aber dieser Schritt ist nicht optional. | Pominięty, ale ten krok nie jest opcjonalny. | (a), line 86 |
| closingBlockerMissing | Missing: {value}. | Manquant : {value}. | Falta: {value}. | Fehlt: {value}. | Brak: {value}. | (a), line 84 |
| closingBlockerMissingCell | Missing: cell {position}, {value}. | Manquant : cellule {position}, {value}. | Falta: célula {position}, {value}. | Fehlt: Zelle {position}, {value}. | Brak: ogniwo {position}, {value}. | (a) |
| closingBlockerMissingCellNoLabel | Missing: the value of cell {position}. | Manquant : la valeur de la cellule {position}. | Falta: el valor de la célula {position}. | Fehlt: der Wert von Zelle {position}. | Brak: wartość ogniwa {position}. | (a) |
| closingBlockerMissingNoLabel | Missing: the value of this step. | Manquant : la valeur de cette étape. | Falta: el valor de este paso. | Fehlt: der Wert dieses Schritts. | Brak: wartość tego kroku. | (a) |
| closingBlockerNotDecided | {why} It stops the completion until it is decided. | {why} Cela empêche de terminer jusqu'à ce que ce soit décidé. | {why} Impide completarla hasta que se decida. | {why} Das verhindert den Abschluss, bis es entschieden ist. | {why} Uniemożliwia to ukończenie, dopóki nie zostanie rozstrzygnięte. | (a), D63 (b) |
| closingWarningsHeading | Warnings that will be recorded | Avertissements qui seront enregistrés | Avisos que se registrarán | Warnungen, die gespeichert werden | Ostrzeżenia, które zostaną zapisane | (a), TX4 Shown |
| closingFailedHeading | Failed steps | Étapes en échec | Pasos fallidos | Fehlgeschlagene Schritte | Kroki nieudane | (a) |
| closingSkippedHeading | Skipped steps | Étapes passées | Pasos omitidos | Übersprungene Schritte | Kroki pominięte | (a) |
| closingSkippedNote | An optional step left unanswered is recorded as skipped. | Une étape facultative laissée sans réponse est enregistrée comme passée. | Un paso opcional sin respuesta se registra como omitido. | Ein optionaler Schritt ohne Antwort wird als übersprungen gespeichert. | Krok opcjonalny bez odpowiedzi zostaje zapisany jako pominięty. | (a), line 86 |
| closingNone | None. | Aucun. | Ninguno. | Keine. | Brak. | (a) |
| closingWholeChecklist | The whole checklist | Toute la checklist | Toda la lista de comprobación | Die ganze Checkliste | Cała lista kontrolna | (a) |
| closingAtCell | Cell {position}: {text} | Cellule {position} : {text} | Célula {position}: {text} | Zelle {position}: {text} | Ogniwo {position}: {text} | (a) |
| closingNoChangeAfter | Once completed, it can no longer be changed. | Une fois terminée, elle ne peut plus être modifiée. | Una vez completada, ya no se puede cambiar. | Nach dem Abschluss kann sie nicht mehr geändert werden. | Po ukończeniu nie można jej już zmienić. | (a), line 175 |
| closingWorking | Saving… | Enregistrement… | Guardando… | Wird gespeichert… | Zapisywanie… | (a) |
| closingNotSaved | Could not be saved. Nothing changed. | N'a pas pu être enregistré. Rien n'a changé. | No se pudo guardar. No cambió nada. | Konnte nicht gespeichert werden. Nichts wurde geändert. | Nie udało się zapisać. Nic się nie zmieniło. | (a) |
| closingRefused | Not completed: something stops the completion. Nothing was saved. | Pas terminée : quelque chose empêche de terminer. Rien n'a été enregistré. | No completada: algo impide completarla. No se guardó nada. | Nicht abgeschlossen: Etwas verhindert den Abschluss. Nichts wurde gespeichert. | Nie ukończono: coś uniemożliwia ukończenie. Nic nie zapisano. | (a) |
| closingNotJudged | This checklist cannot be completed: it could not be judged. You can abort it. | Cette checklist ne peut pas être terminée : elle n'a pas pu être jugée. Vous pouvez l'abandonner. | Esta lista de comprobación no se puede completar: no se pudo juzgar. Puede abortarla. | Diese Checkliste kann nicht abgeschlossen werden: Sie konnte nicht beurteilt werden. Sie können sie abbrechen. | Tej listy kontrolnej nie można ukończyć: nie udało się jej ocenić. Możesz ją przerwać. | (a), D36 (2) |
| closingUnreadable | This checklist cannot be read, so it cannot be completed. You can abort it. | Cette checklist ne peut pas être lue, elle ne peut donc pas être terminée. Vous pouvez l'abandonner. | Esta lista de comprobación no se puede leer, así que no se puede completar. Puede abortarla. | Diese Checkliste kann nicht gelesen werden und daher nicht abgeschlossen werden. Sie können sie abbrechen. | Tej listy kontrolnej nie można odczytać, więc nie można jej ukończyć. Możesz ją przerwać. | (a) |
| closingTimersNotSaved | The timers could not be saved, so nothing was closed. Try again. | Les minuteurs n'ont pas pu être enregistrés, donc rien n'a été clos. Réessayez. | No se pudieron guardar los temporizadores, así que no se cerró nada. Inténtelo de nuevo. | Die Timer konnten nicht gespeichert werden, daher wurde nichts abgeschlossen. Versuchen Sie es erneut. | Nie udało się zapisać minutników, więc nic nie zamknięto. Spróbuj ponownie. | (a), D65 (c) |
| closingTimersRunningTitle | A timer is running | Un minuteur tourne | Hay un temporizador en marcha | Ein Timer läuft | Minutnik jest uruchomiony | (a), D66 (a) |
| closingTimersRunningLine | A test stopped before its duration is recorded as stopped. | Un test arrêté avant sa durée est enregistré comme arrêté. | Una prueba detenida antes de su duración se registra como detenida. | Ein Test, der vor seiner Dauer angehalten wird, wird als angehalten gespeichert. | Test zatrzymany przed upływem swojego czasu zostaje zapisany jako zatrzymany. | (a), D66 (a), line 92 |
| closingTimersStop | Stop the timer and continue | Arrêter le minuteur et continuer | Detener el temporizador y continuar | Timer anhalten und fortfahren | Zatrzymaj minutnik i kontynuuj | (a), D66 (a) |
| closingAborted | The checklist is aborted. | La checklist est abandonnée. | La lista de comprobación está abortada. | Die Checkliste ist abgebrochen. | Lista kontrolna została przerwana. | (a) |
| closingAbortedReasonNotKept | The checklist is aborted. The reason could not be saved. | La checklist est abandonnée. La raison n'a pas pu être enregistrée. | La lista de comprobación está abortada. No se pudo guardar el motivo. | Die Checkliste ist abgebrochen. Der Grund konnte nicht gespeichert werden. | Lista kontrolna została przerwana. Nie udało się zapisać powodu. | (a), HANDOFF "Kept for later from M2" |
| closingCompletedTitle | Checklist completed | Checklist terminée | Lista de comprobación completada | Checkliste abgeschlossen | Lista kontrolna ukończona | (a) |
| closingNotCompleted | This checklist is not completed. | Cette checklist n'est pas terminée. | Esta lista de comprobación no está completada. | Diese Checkliste ist nicht abgeschlossen. | Ta lista kontrolna nie jest ukończona. | (a) |
| closingDone | Done | Terminé | Hecho | Fertig | Gotowe | (a) |

H was not merged at my base (57640f6), so I cannot say whether a key of H already carries TX7. If one does, TX7 is held twice: `closingAbortedOutcome` here and H's own key.

### 10. FOR WAVE 4
**X (integration_test/outcomes_test.dart)**
- The big button has key `closingComplete`; the confirmation's TX4 is `closingCompleteConfirm` and its TX7 is `closingAbortOpen`.
- The menu has key `closingMenu`, with items `closingMenuAbort` and `closingMenuCancel`. The menu READS THE RUN before it opens: wait for the item, then wait for the open animation to end before touching it.
- Abort dialog: `closingAbortReason` / `closingAbortConfirm` / `closingAbortBack`. Cancel dialog: `closingCancelConfirm` / `closingCancelBack`.
- The running-timer dialog: `closingTimersStop` / `closingTimersBack`.
- After a completion: `/run/completed` above home (key `closingDone` goes to the unit). After an abort: `/unit` above home. After a cancel: home.
- A reason a device test can make the database refuse is one with a leading U+FEFF. A lone surrogate cannot even be drawn by a TextField.
- With E merged, the home screen reads the runs; my gate test starts the app with `settle: false` and its own loop of real time.

**The correction round**
- The completion lands even if the confirmation was removed meanwhile, for example by `openRun` from an alert touch between the touch and the write's end. It then navigates only if its navigator is still mounted. D66 (b) accepted this.
- The menu says "closed" or "gone" in a SnackBar: one transient line (a decision of presentation).

**Content-drafter**
- The 49 kind-(a) keys of the table above go on app-texts.md.
- TX5, TX6 and the bubble-check translations especially need a human check.
- The Polish uses "ogniwo" for a cell, an open point of D65 (n).

**Domain-checker**
- I added no domain value.
- What to check on a whole Sidewinder run:
  - that the warnings listed on the confirmation are those recorded: one box per recorded row; the gate test holds the count on the shipped list;
  - that R15, R16, R17, R22, R23 and R46 left unanswered appear under "Skipped steps";
  - that a failed R13 with V8 missing is a blocker.

### 11. FOR THE DEVICE TESTER
- That the screen stays on while the final confirmation is open (only a device shows the flag).
- That the done key of the keyboard in the reason field aborts nothing.
- What TalkBack reads of the confirmation, top to bottom; the order is tested in the semantics tree.
- The confirmation of the real Sidewinder run at 200% font with every blocker listed.

### 12. Decisions taken (engineering and presentation)
1. "A timer runs" for D66 (a) means a TimedRow whose record is started with no time held, read without a clock. A timer kept going already has its end written and is not asked about, because stopping it records at least its duration.
2. The completed screen reads the run and shows TX5 and TX6 only for a COMPLETED run, as a guard of line 173 whoever pushes the route.
3. After an outcome, a dialog or page navigates only when its route is current. Otherwise it says the outcome in place (D62 (e)).
4. A touch outside the dialogs does nothing (`barrierDismissible: false`), so a typed reason is not lost. Back closes the dialog when no write runs.
5. The abort from TX7 passes no `beforeClosing`, because the big button already awaited it. `cancelAll` is called again after the completion and after every abort.
6. A reason of spaces only is sent as none. A typed reason is sent as typed, not trimmed.
7. The confirmation's view model is its own (`ClosingRunViewModel`), with the same changes as the run screen.
8. The dialog cases in screens_test are drawn alone on a page. Under a modal barrier, the contrast check would read the dimmed page.
9. The menu is an IconButton of 64 dp that reads the run and then calls `showMenu`. Its items are 64 dp high with a 24 dp divider.

### 13. Changes I need in files that are not mine
None. The two existing tests I corrected are listed in section 6, point 4.

### 14. What I did not do
- Anything of D65 (n) or D66 (e).
- No link to the record, which is H's.
- No change to lib/ui/run/**, the parts, the repository or the seams.
- No device run.
- I did not check FIELD-12 through my screens separately (only FIELD-46, through R46).

### 15. Scratch
`/tmp/claude-1000/s/999080772659/scratchpad/trip-c` (3.2 MB): faults.py, faults-run1.log, faults-f4.log, add_keys.py, texts_table.md, the check logs (gzipped). The copy of the project is deleted.

### 16. Questions for Arnaud
None.
