## Task H, trip build wave 3: the history. Report

### Seams first
No seam changed. No member of `runs_repository.dart`, `run_view.dart`, `run_row_parts.dart` or `timer_alerts.dart` was touched, and neither was `RunRoute` nor the closing stubs.

The read-only number field of the run screen draws an entry with no target, so `lib/ui/run/run_fields.dart` was not edited. Its `readOnly` branch never reads `slot.target`, and `RunValue` (`run_rows.dart` lines 825-828) already gives a read-only slot with no target a field.

### tools/check.sh
- **Final run, exit 0, on `1dc015b` with a clean tree** (log `/tmp/claude-1000/s/999080772659/scratchpad/trip-h/check2.log`). Last lines:
  ```
  02:18 +4764 ~1: All tests passed!
  test report: 181 suites, 1 skipped test(s), 1 allowed
  coverage: 16044 of 16600 lines = 96.65% (minimum 85%), 172 files under lib/, 8 excluded
  00:59 +6: All tests passed!     (the Linux integration tests, which check.sh runs)
  PASS
  exit=0
  ```
- **The run on `36db946`** also exited 0 (`check1.log`).
- **The run before any change ended with exit 1. That was my fault, not the baseline's.** I wrote `lib/ui/history/*` while it ran:
  - all 4670 tests passed;
  - it failed only at the coverage step: "not in the coverage report … lib/ui/history/history_screen.dart …", then `FAIL: python3 -I tools/coverage.py 85`.
  - Log: `check0.log`.

### Gate lines (`python3 -I tools/gate.py`)
- **M5:** 27 requirements, 3 not proven (unchanged).
- **M6:** 11 requirements, 1 not proven (unchanged).
- **M7:** 35 requirements, 19 not proven (it was 20: FIELD-20 is now named).
- **What my tests add to each line:**
  - FIELD-20: `test/history/history_real_test.dart`.
  - CHK-14, CHK-16, CHK-36: also named by `test/history/*`.
  - M5 FIELD-19: also named by `history_real_test.dart`.
- **CHK-37 is not in the M7 section of `requirements-coverage.md`**, so `gate.py M7` does not list it. My tests name it all the same.

### Git
- **Worktree:** `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_95838e07-72c-3`, branch `worktree-wf_95838e07-72c-3`.
- **Checks before any change:**
  - `git rev-parse --show-toplevel` printed the worktree path.
  - `git branch --show-current` printed the branch above.
  - `git merge-base --is-ancestor 07d0e69 HEAD` exited 0; HEAD was `07d0e69`.
- **Commits:**
  - `e7afbc1`: the routes, the list and its tests, the record screen, the texts, the cases, the condition of the worksheet part.
  - `39df041`: the record tests and the worksheet part test.
  - `36db946`: the gate test and the tests on the real repository.
  - `1dc015b`: the titles through `listText`, and two more list tests.
- **`git status --short`:** empty.

### What I built, item by item
1. **The list, `/unit/history`** (`lib/ui/history/history_screen.dart`, `history_view_model.dart`; commit `e7afbc1`).
   - **The read:** a `RowReadingViewModel` reads `runs.summaries(unitId)`, and `units.unit(unitId, today)` for `showsDraftNotice`. It reads again on `DataArea.runs` only. A null from `summaries` means the unit is gone.
   - **States:** loading; read failed, with "Try again"; gone; empty, in one sentence.
   - **Rows:** each row is one full-width target of at least the run screen's target size, and a screen reader reads it as ONE node. It shows:
     - the date YYYY-MM-DD and the time;
     - the title, through `listText`, or "cannot be read" when the copy is unreadable;
     - the outcome in words: Completed, TX7, or In progress;
     - for a closed run: the critical box (word, icon and colour) only when `recordedWarnings[critical] > 0`, otherwise "n warnings recorded" with no level. The run in progress shows nothing.
   - **Order:** the repository's, never sorted again.
   - **TX8** at the top when the unit is a draft.
   - **A touch:** on the run in progress, `RunRoutes.openRun`; on a closed run, `HistoryRoutes.openRecord`.
   - **Tests:** `test/history/history_list_test.dart`, 16 tests.
2. **The record, `/run/record`** (`record_screen.dart`, `record_view_model.dart`, `history_texts.dart`).
   - **RecordOpened:**
     - the head: outcome (TX7 for an aborted run), reason as typed or "no reason was given", date and time, unit, diver, location, buddy;
     - TX8 when `showsDraftNotice`, then the fingerprint notice;
     - `view.unplaced` at the top: `notJudgedAtClosing` on an aborted run reads "This checklist could not be judged when it was aborted.", at its recorded level, with an "at least" form;
     - every header and section row through S's `RunRow`, with `readOnly: true` and `M6RunRowParts(now, alerts: NoTimerAlerts())`;
     - a NEW `RunRowsContext`, and so a NEW `RunKeepGoing()`, for every row and so every `RunPartContext`;
     - the free notes, read-only.
   - **The write queue** is a `RunWriteQueue` over a source that throws `RecordWritesNothing`, so even a write that reached it would reach no repository.
   - **The record judges nothing:** every box comes from the view.
   - **Tests:** `test/history/record_test.dart`, 17 tests.
3. **The fingerprint** (`RecordHashNotice`):
   - `differs`: a notice in the warning colours; the rest is still shown;
   - `cannotBeChecked`: a neutral line;
   - `matches`: nothing.
4. **The other reads:**
   - `RecordInProgress` opens the run once, after a frame. Back on the record, one sentence and an "Open the checklist" button.
   - `RecordUnreadable` shows the head, one sentence, the hash notice, and the recorded warnings in order with their levels.
   - `RunGone` shows the gone view.
5. **The texts:** 28 keys `history*` in the five `.arb` files (table below).
   - Anchor `historyTitle`, inserted directly before `runTitle`.
   - TX7 is my own key `historyOutcomeAborted`. Its test compares the English word for word with `app-texts.TX7` of `assets/checklists/app-texts.json` (in `history_list_test.dart`).
   - TX8 is the existing `homeDraftNotice`, through `DraftNotice`.
6. **A record shows its typed readings** (D65 (h)).
   - **The change, in `worksheet_part.dart`:** `slot.target == null` became `(slot.target == null && !_part.readOnly)`. Nothing changes for a run that takes input.
   - **The part test:** `test/ui/run/parts/worksheet_part_record_test.dart`, 4 tests.
   - **On the real repository:** `history_real_test.dart`, the FIELD-19 test. On the record of a completed Sidewinder run, it finds every INVENTED millivolt at R11 and at R42, in BOTH tables, at its cell, and every linearity cell. All of these are read after a cell of the unit was changed.
7. **The parts in a record:** as in item 2.
   - **R10 ages** are drawn as the repository gives them (D65 (h)). `history_real_test.dart` leaves them out of the "does not move" comparison, and says why.
   - **Warning counts:** the list's counts come from `RunHistoryEntry.recordedWarnings`. The record's head counts nothing.

**Other tests:**
- **`test/history/no_change_test.dart`, the gate test:**
  - on a completed and on an aborted record: no field, no box, no enabled button or touch target but `BackButton`, by the widgets and by the semantics (no tap, setText or longPress action, no text field, no enabled checked state);
  - a source test with the analyzer: no member named `start`, `save*`, `complete`, `abort` or `cancel` of `RunsRepository`, `RunRowWrites`, `RunWriteQueue` or `RunRowsContext`, and no such identifier in the code;
  - a fixture that proves the source test can fail.
- **`test/history/history_real_test.dart`, on a file database seeded from the shipped files** (`RunsFixture`):
  - a Sidewinder run filled and completed, then `changeCell` and `correctCell` AFTER the closing: `_placed(after) == _placed(before)` and the recorded warnings are equal;
  - R47 and R48 drawn as reminders with no tick;
  - the no-change check on the real records;
  - the aborted run with its reason;
  - the list newest first with the run in progress, and the in-progress row opening the run.
- **Screen cases** (`test/ui/screen_cases/history_cases.dart`), registered in `screens_test.dart`: two lists, a completed record, an aborted record, an unreadable record. All pass in the 4 themes and at 200% in the 5 languages.

### Requirements my tests now prove (each beside its quoted sentence, checked by `expectQuoted`)
- **CHK-16** (L178), "List past checklists: each element of the list is clickable and shows a read-only representation of the checklist.":
  - the list part: `history_list_test.dart`;
  - the record part: `record_test.dart`;
  - on the real repository: `history_real_test.dart`.
- **CHK-36** (L173), "An aborted checklist is kept in the history": `history_list_test.dart`, `record_test.dart`, `history_real_test.dart`.
- **CHK-14** (L175), "Once a checklist is marked completed it is immutable: it can be neither modified nor deleted": the screen half, in `no_change_test.dart` and `history_real_test.dart`.
- **CHK-37** (L173), "An aborted checklist is kept in the history and is immutable like a completed one.": the screen half, in the same two files.
- **FIELD-20** (L100), "steps that happen at or after entering the water are shown as a reminder only.": on R47 and R48 of the shipped list, in `history_real_test.dart`.
- **FIELD-19** (L99): named for "what the record shows" only (the written millivolts are recorded and shown), in `history_real_test.dart`.

### Faults (19 planted in the copy, 19 caught)
Script `/tmp/claude-1000/s/999080772659/scratchpad/trip-h/tools/faults.py`, log `faults.log`.

| Fault | What the test printed |
|---|---|
| F1 readOnly left off on the header rows | no_change: `Expected: empty Actual: [` (3 tests) |
| F2 a record judged again (repository: the warnings of today) | real: `Expected: Set:[ … Which: larger than expected` |
| F3 values per cell placed by the cells of the unit | real: `Which: at location [3] is (sidewinder.R11, RunCellAtPosition[1, 4, null], …, RunEntryEmpty[])` |
| F4 "at least" drawn as the decided level | `Expected: 'Warning, or higher: not decided yet (question fixture.Q17). …' Actual: 'Warning: This step failed.'` |
| F5 notJudgedAtClosing dropped | `Found 0 widgets with type "NoticeBox"` |
| F6 a fresh judgement of a cell age (repository) | real: `Found 3 widgets with type "CellAgeWarnings"` |
| F7 a time held of 0 for a timer never run | `Found 0 widgets with text "The timer was not run."` |
| F8 cannotBeChecked shown as matching | `Found 0 widgets with key [<'recordHashNotChecked'>]` |
| F9 a differing fingerprint not said | `Found 0 widgets with key [<'recordHashDiffers'>]` |
| F10 the list not newest first | `Expected: [44, 43, 42, 41] Actual: [41, 42, 43, 44]` (4 tests) |
| F11 the warning level shown on the list | `Found 0 widgets with text "3 warnings recorded"` (3 tests) |
| F12 the run in progress opening a record | `Found 0 widgets with type "RunScreen"` (2 tests) |
| F13 TX7 missing on an aborted record | `Found 0 widgets with text "Aborted / Do not dive"` (8 tests) |
| F14 one holder shared between records | `Expected: an object with length of <10> Actual: Set:[456875676]` |
| F15 a write named in lib/ui/history (`runs().cancel`) | source test: `Expected: empty Actual: [` |
| F16 item 6 undone (no field without a target) | `Expected: Set:[1, 2, 3] Actual: Set:[]` (5 tests, the real test among them) |
| F17 no TX8 on a draft record | `Found 0 widgets with type "DraftNotice"` |
| F18 the list reads again on runContent | `Expected: <1> Actual: <2>` |
| F19 the abort reason not shown | `Found 0 widgets with text "Reason given for the abort: …"` (3 tests) |

### Existing tests I corrected (only the lines my change made wrong; no assertion weakened)
- **`test/navigation/app_navigation_test.dart`:**
  - import of `history_routes.dart`;
  - `RunRecordRoute(1)` added to `_arguments`;
  - the two history routes added to `_takes`;
  - "four" becomes "five" route files, with `...HistoryRoutes.screens.keys`.
- **`test/ui/screens_test.dart`:** three lines, not one. The import, `...historyCases`, and `RunRecordRoute(41)` in `_sampleArguments`. The route test refuses a route that has no sample argument.

### Shared files
- **`lib/navigation/app_navigation.dart`:** two lines, the import and `HistoryRoutes.screens`.
- **`lib/navigation/route_arguments.dart`:** `RunRecordRoute` added.

### New texts: 28 keys "history*"
- **Draft marks:** every key is a draft. The English descriptions start "Draft, not validated by Arnaud: new wording. Kind (a|b)". The fr/es/de/pl descriptions carry the marks of the other keys ("to be reviewed by independent agents" for de, es and pl).
- **French:** a colon follows U+00A0 (shown as a plain space below).

| Key | English | French | Spanish | German | Polish | Kind | Source |
|---|---|---|---|---|---|---|---|
| historyTitle | Past checklists | Checklists passées | Listas anteriores | Frühere Checklisten | Poprzednie listy | a | REQ L178 |
| historyLoading | Reading the past checklists… | Lecture des checklists passées… | Leyendo las listas anteriores… | Frühere Checklisten werden gelesen… | Odczytywanie poprzednich list… | a | new |
| historyReadFailed | The past checklists could not be read. | Les checklists passées n'ont pas pu être lues. | No se pudieron leer las listas anteriores. | Die früheren Checklisten konnten nicht gelesen werden. | Nie udało się odczytać poprzednich list. | a | new |
| historyUnitGone | This unit no longer exists. | Cet appareil n'existe plus. | Este equipo ya no existe. | Dieses Gerät gibt es nicht mehr. | To urządzenie już nie istnieje. | a | new |
| historyEmpty | No checklist recorded on this unit. | Aucune checklist enregistrée sur cet appareil. | No hay ninguna lista registrada en este equipo. | Für dieses Gerät ist keine Checkliste aufgezeichnet. | Dla tego urządzenia nie zapisano żadnej listy. | a | map M7 E.6 |
| historyOutcomeCompleted | Completed | Terminée | Completada | Abgeschlossen | Zakończona | b | REQ L175 |
| historyOutcomeAborted | Aborted / Do not dive | Interrompue / Ne pas plonger | Abortada / No bucear | Abgebrochen / Nicht tauchen | Przerwana / Nie nurkuj | TX7 | TX7, Q6 (b), Q22 (a) |
| historyOutcomeInProgress | In progress | En cours | En curso | In Bearbeitung | W toku | a | new |
| historyWarningsRecorded | {count} plural: No warning recorded / 1 warning recorded / {count} warnings recorded | Aucun avertissement enregistré / 1 avertissement enregistré / {count} avertissements enregistrés | Ninguna advertencia registrada / 1 advertencia registrada / {count} advertencias registradas | Keine Warnung aufgezeichnet / 1 Warnung aufgezeichnet / {count} Warnungen aufgezeichnet | Nie zapisano żadnego ostrzeżenia / Zapisano 1 ostrzeżenie / few: Zapisano {count} ostrzeżenia / many: Zapisano {count} ostrzeżeń | a | map M7 O7 |
| historyCriticalRecorded | {level}: recorded on this checklist. | {level} : enregistré sur cette checklist. | {level}: registrada en esta lista. | {level}: bei dieser Checkliste aufgezeichnet. | {level}: zapisano przy tej liście. | a | REQ L89, O7 |
| historyListUnreadable | The list of this checklist cannot be read | La liste de cette checklist ne peut pas être lue | No se puede leer la lista de esta verificación | Die Liste dieser Checkliste kann nicht gelesen werden | Nie można odczytać tej listy | a | new |
| historyRecordTitle | Past checklist | Checklist passée | Lista anterior | Frühere Checkliste | Poprzednia lista | a | new |
| historyRecordLoading | Opening the past checklist… | Ouverture de la checklist passée… | Abriendo la lista anterior… | Frühere Checkliste wird geöffnet… | Otwieranie poprzedniej listy… | a | new |
| historyRecordReadFailed | The past checklist could not be read. | La checklist passée n'a pas pu être lue. | No se pudo leer la lista anterior. | Die frühere Checkliste konnte nicht gelesen werden. | Nie udało się odczytać poprzedniej listy. | a | new |
| historyRecordGone | This checklist no longer exists. | Cette checklist n'existe plus. | Esta lista ya no existe. | Diese Checkliste gibt es nicht mehr. | Ta lista już nie istnieje. | a | new |
| historyRecordInProgress | This checklist is still in progress: it has no record yet. | Cette checklist est encore en cours : elle n'a pas encore d'enregistrement. | Esta lista sigue en curso: aún no tiene registro. | Diese Checkliste ist noch in Bearbeitung: Sie hat noch keine Aufzeichnung. | Ta lista jest wciąż w toku: nie ma jeszcze zapisu. | a | new |
| historyOpenRun | Open the checklist | Ouvrir la checklist | Abrir la lista | Checkliste öffnen | Otwórz listę | a | new |
| historyRecordUnreadable | This record cannot be fully read: only its outcome, its date, the warnings recorded and the check of its fingerprint are shown. | Cet enregistrement ne peut pas être lu en entier : seuls son issue, sa date, les avertissements enregistrés et la vérification de son empreinte sont affichés. | Este registro no se puede leer por completo: solo se muestran su resultado, su fecha, las advertencias registradas y la comprobación de su huella. | Diese Aufzeichnung kann nicht vollständig gelesen werden: Nur ihr Ergebnis, ihr Datum, die aufgezeichneten Warnungen und die Prüfung ihres Fingerabdrucks werden angezeigt. | Tego zapisu nie można w pełni odczytać: pokazano tylko jego wynik, datę, zapisane ostrzeżenia i sprawdzenie jego odcisku. | a | map M7 W7 |
| historyHashDiffers | This record does not match its fingerprint: it was changed outside the application. | Cet enregistrement ne correspond pas à son empreinte : il a été modifié en dehors de l'application. | Este registro no coincide con su huella: se modificó fuera de la aplicación. | Diese Aufzeichnung stimmt nicht mit ihrem Fingerabdruck überein: Sie wurde außerhalb der Anwendung geändert. | Ten zapis nie zgadza się ze swoim odciskiem: został zmieniony poza aplikacją. | a | map M7 W8, D28 |
| historyHashNotChecked | The fingerprint of this record could not be checked. | L'empreinte de cet enregistrement n'a pas pu être vérifiée. | No se pudo comprobar la huella de este registro. | Der Fingerabdruck dieser Aufzeichnung konnte nicht geprüft werden. | Nie udało się sprawdzić odcisku tego zapisu. | a | RunHashCheck |
| historyNotJudgedAtAbort | This checklist could not be judged when it was aborted. | Cette checklist n'a pas pu être évaluée lors de son interruption. | Esta lista no se pudo evaluar cuando se abortó. | Diese Checkliste konnte beim Abbruch nicht bewertet werden. | Tej listy nie udało się ocenić przy jej przerwaniu. | a | HANDOFF "Before M7", D36 (2) |
| historyAbortReason | Reason given for the abort: {reason} | Raison donnée pour l'interruption : {reason} | Motivo indicado para abortar: {reason} | Angegebener Grund für den Abbruch: {reason} | Podany powód przerwania: {reason} | b | REQ L173 |
| historyNoAbortReason | No reason was given for the abort. | Aucune raison n'a été donnée pour l'interruption. | No se indicó ningún motivo para abortar. | Für den Abbruch wurde kein Grund angegeben. | Nie podano powodu przerwania. | b | REQ L173 |
| historyDateLabel | Date and time | Date et heure | Fecha y hora | Datum und Uhrzeit | Data i godzina | a | new |
| historyUnitLabel | Unit | Appareil | Equipo | Gerät | Urządzenie | a | new |
| historyDiverLabel | Diver | Plongeur | Buceador | Taucher | Nurek | a | new |
| historyLocationLabel | Dive location | Lieu de plongée | Lugar de buceo | Tauchplatz | Miejsce nurkowania | b | REQ L101 |
| historyBuddyLabel | Dive buddy | Binôme | Compañero de buceo | Tauchpartner | Partner nurkowy | b | REQ L101 |

**Reused keys:** `runDateAndTime`, `runLabelledValue`, `runNoValue`, `runNotesLabel`, `runSectionTitleNotDecided`, `runWarningAtLeast`, `warningLine`, `warningLevel*`, `commonTryAgain`, `homeDraftNotice` (TX8).

### Where I left the plan, a map or a report (no seam)
1. **The head of a record repeats the diver, the date, the location and the buddy.** The view's header rows show them too. The brief lists both "the head" and "every row of the view, in order", and nothing is dropped.
2. **RecordInProgress opens the run** and leaves a sentence and a button on the record. Opening it again at every read would push the run each time the diver comes back.
3. **The list does not show the name of the unit.** It is reached from the screen of that unit.

### FOR WAVE 4
- **X (outcomes on a device):**
  - after a completion or an abort, `HistoryRoutes.openHistory(context, unitId)` lists the run with "Completed" or TX7;
  - `HistoryRoutes.openRecord(context, runId)` is read-only;
  - a cancelled run is not in the list (the repository gives none).
- **The correction round (D65 (n) and (h)):** R10 ages in a record still follow today's cells (wave-2-review-r-data.md S2). My real test leaves R10 out of "does not move" and says so; when the repository is corrected, add R10 back to `_placed` in `history_real_test.dart`.
- **The content-drafter:** the 28 texts above, TX7 (my key `historyOutcomeAborted`), and `historyNotJudgedAtAbort` for HANDOFF "Before M7".
- **The domain-checker on a whole Sidewinder run:** the record shows exactly the recorded warnings (`RunRecord.view`). The worksheet is drawn at R11 AND R42 with all four columns, so each reading and each linearity appears twice, once per table, and each warning of a typed cell is drawn at both rows (D65 (i)). Nothing on the record counts warnings.
- **The merge:**
  - E's row must push `HistoryRoutes.unitHistory` (`/unit/history`) with `UnitRoute(unitId)`, or call `HistoryRoutes.openHistory`. Run E's row test against my route.
  - C may add its own TX7 key: keep both, or point C at `historyOutcomeAborted`.
  - My test fixtures import `test/ui/run/run_fixtures.dart`, which is G's (`sidewinderShapedView`, `fixtureStep`, `fixtureHead`, `fixtureWarning`, `fixtureText`, `fixtureRunId`): if G changes those, `test/history/history_fixtures.dart` follows.

### FOR THE DEVICE TESTER
No integration test of mine. On the phone, check:
- TalkBack reads a list row as one button, in the order date, title, outcome, warnings;
- the head of a record reads line by line;
- the record at 200% with the real font;
- the step boxes of a record (see the first change below).

### Decisions taken
1. The list listens to `DataArea.runs` only. The draft notice comes from `UnitsRepository.unit(...).today.unit.showsDraftNotice`, and is shown when the unit cannot be read.
2. The critical line of the list is one text with its placeholder: "{level}: recorded on this checklist." in the critical style. Below critical, a plain count with no level, and "No warning recorded" for 0.
3. The fingerprint notice uses the warning colours with no level word, as `DraftNotice` does. It is not a level of the checklist.
4. `notJudgedAtClosing` is worded "could not be judged when it was aborted" only on an aborted run. Elsewhere it keeps S's wording ("when it was closed").
5. A title that is not decided names its question (`listText`); an unreadable copy says so.
6. One `RunRowsContext` per row, so a new `RunKeepGoing` per part context. The write queue of a record is built on a source that throws.
7. The list rows use `InkWell` inside `MergeSemantics` with `button: true`; the record head is its own semantics container.
8. `RecordScreen` takes optional `parts` and `now`, only so that a test can see the part contexts.

### Changes I need in files that are not mine (for the main session to place)
1. **`lib/ui/run/run_rows.dart` (G), `_StepRowState.build`: a read-only box speaks a touch that does nothing.** The label is `runBoxPass` / `runBoxClear` ("Step 1, Failed: touch to mark it passed") even when `readOnly` is true, which TalkBack reads on every record and every closed run. Word for word: in the `label:` of the `Semantics(key: ValueKey('runBox.${row.key}') …)`, when `readOnly`, use a new key `runBoxReadOnly` = "Step {number}: {state}" (`texts.runBoxReadOnly(number, stateWords)`), in place of `runBoxPass` / `runBoxClear`.
2. **`lib/ui/run/run_rows.dart` (G), `_HeaderRow` and `RunDateTime` read-only: a double colon.** They build `runLabelledValue(label, value)` from the list's text, which already ends with ":" on the Sidewinder ("Diver:", "Date:", "Dive Location:", "Dive Buddy:"). The record and every closed run show "Diver:: Invented Diver". Either drop a final ":" of the label before `runLabelledValue`, or use a "{label} {value}" text when the label ends with a colon.
3. **The runs repository (Thursday, D65 (h)):** the R10 ages of a record should show only what the run stored.

### What I did not do
- No other condition of P's part.
- No file of G, E or C, no repository, no wall file, no seam.
- No change to `schema.drift`, to a content sheet, or to `tools/check.sh`.
- No device or Android build.
- The scratch copy is kept at `/tmp/claude-1000/s/999080772659/scratchpad/trip-h/copy` without `build` and `.dart_tool`; the logs, `faults.py` and `arb.py` are beside it.

### Questions for Arnaud
none
