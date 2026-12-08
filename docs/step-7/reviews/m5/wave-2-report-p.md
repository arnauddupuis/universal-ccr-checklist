## Task P, trip build wave 2: the M6 parts. Report

### Seams first
I changed no seam. No member, signature or meaning of `runs_repository.dart`, `run_view.dart`, `run_row_parts.dart`, `timer_alerts.dart` or the route changed. `TimedStepPart` and `WorksheetPart` are now `StatefulWidget`s; their constructors are the ones the seams left. One seam gap is reported under "Changes needed in files that are not mine" (item 1).

### tools/check.sh
- **Before any change**, on 7ea7905: `exit=0` (log `/tmp/claude-1000/s/999080772659/scratchpad/trip-p/check0.log`).
- **On my last commit 6d29c64**, clean tree: `exit=0`. Last lines:
  - `test report: 165 suites, 1 skipped test(s), 1 allowed`
  - `coverage: 13705 of 14036 lines = 97.64% (minimum 85%), 153 files under lib/, 8 excluded`
  - `durable saving: 45 saves … median 11.57 ms`
  - `00:36 +4: All tests passed!`, `PASS`
  - Log: `/tmp/claude-1000/s/999080772659/scratchpad/trip-p/check2.log`.
- check.sh runs the integration tests on the Linux target itself. My task adds no integration test.

### Gate lines (after the last commit)
- `python3 -I tools/gate.py M6`: `M6: 11 requirements, 2 not proven`. The two left are FIELD-43 (cut for the trip) and FIELD-44 (task A).
  - Newly named by my tests: FIELD-09, FIELD-41, FIELD-11 and FIELD-45 (screen side), FIELD-42 (first part only), LIN-06, LIN-07, LIN-08, LIN-15.
- `M5: 27 requirements, 26 not proven` (unchanged).
- `M7: 35 requirements, 29 not proven` (unchanged).

### Git
- Worktree `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_e836e29a-cad-3`, branch `worktree-wf_e836e29a-cad-3`, started from 7ea7905.
- Commits:
  - 12d91aa: the timer part, the texts, a first draft of the worksheet part and of the slot implementation.
  - e89cb76: the worksheet part, `M6RunRowParts`, the screen cases, the worksheet, slot and texts tests, and the correction of the seams test.
  - 6d29c64: two tests that the faults showed were missing.
- `git status --short` prints nothing.

### What I built
**1. The timed step part** (`lib/ui/run/parts/timed_step_part.dart`, 12d91aa and 6d29c64). It draws only from `timed.timer` and `timed.record`, using `timerPhase`, `canStart`/`startTimer`, `stopTimer`, `settleTimer`, `chooseKeepGoing` and `keptGoingFor`. `keptGoing:` is passed to the phase, the start and the stop.
- **Always shown:** the duration and its kind in words, plus "This is the default duration." when it comes from a general rule.
- **Ready:** a "Start timer" button of 64 dp.
- **Running:** the time left as `shownRemaining`, rounded up by the model; a determinate bar with no flashing; "Stop".
- **At the end:** the end is saved at once and only once per start, with `settleTimer` giving the duration exactly. The status is a live region.
  - "Keep going" is offered only once the end is recorded: not while the end write runs, and only when `chooseKeepGoing` gives a choice. So never on a maximum.
  - "Run again" overwrites the old test and calls `keepGoing.forget`.
- **Stopped:** "Held m:ss of <duration>", cut to the second, and the judgement of `timed.judgements` (word, icon and colour through `NoticeBox`/`levelStyle`).
- **Saves:** only through `part.writes.saveTimer`. It never ticks the step and never writes a time held for a timer that did not run. While a write runs, the button says "Saving…" and takes no touch. Until the view carries a saved record, the part draws that record. A failed write says `commonWriteFailed`.
- **Alerts:**
  - At a start it schedules `scheduleEnd`, with the slot set to `row.number` and `endsAt` taken from the model's `TimerRunning.endsAt`. A row with no number gets no alert.
  - At a kept stop it calls `cancel(number)`.
  - When the part saw the timer running and no alert was set (`notScheduled`, or a reach other than `alertsWhenLocked`), it calls `showNow` at the end.
- **The "will not alert" line:** read from `alerts.reach`, always, except for a read-only run.
  - For `notificationsRefused` it adds "Allow notifications", which calls `askNotifications`.
  - For `exactAlarmsRefused` it adds "Allow exact alarms", which calls `openExactAlarmSettings`.
- **A timer that cannot run:** `TimerNotDecided` shows its line with its question; `TimerNotSupported` shows its reason. Neither has a button.
- **Read-only:** what is stored, with no clock, no control and no write.

**2. The worksheet part** (`worksheet_part.dart` with `linked_scrolls.dart`, e89cb76).
- One line per position in the view's order, headed "Cell n".
- Column labels come from the view. The unit is drawn under a label when it differs from it.
- Every typed cell goes through `part.numberField`, with `readOnly: part.readOnly || !atThisRow`. So at R11 only C1 takes input and at R42 only C3. The field's label is "Cell n, column <label>".
- Computed cells:
  - `ShownNumber`: drawn as it is, with the phone's decimal mark and the unit (`{value}%`).
  - `ComputationMissing`: empty, with no text widget at all, never 0. A screen reader hears "…: empty".
  - `ComputationNotDone`: a dash, plus ONE line under the table per column and question (D64 (a)), or per column, cell and reason (zero divisor: its own line).
- A position without exactly one cell, or with a cell that takes no value, gets a neutral line and no field.
- `sheet.shows` (TX10, TX11) is drawn under the table in the info style, read from the frozen copy through the view.
- At 200%, each line's columns scroll sideways together (one linked controller per line), and the first column stays in view.
- Each line and each cell is its own semantics node, so a screen reader reads the cell name first.

**3. The slot implementation** (`m6_run_row_parts.dart`): `M6RunRowParts({required Now now, required TimerAlerts alerts})`. It always returns a part.

**4. The texts:** 58 keys `timer*` (none `timerAlert*`) and `worksheet*`, in the five files. They sit after my anchor `timerStart`, placed right after the `@cellPositionLabel` block, with the draft marks of the other texts. Shared helpers are in `part_texts.dart`.

**5. Tests**
- `test/ui/run/parts/timed_step_part_test.dart` (41 tests): R35, R37 and R46 built with `rowTimerOf` on the shipped files, judgements from `judgeRun`, a fake repository, and a clock the test advances.
- `worksheet_part_test.dart` (18 tests): views built with `worksheetTable` and `judgeRun` on the shipped files.
- `m6_run_row_parts_test.dart` (4 tests): the slot, the parts' sources (no timer model import, none of the three names), and the texts in five languages.
- `support/parts_fixtures.dart`.
- Screen cases `test/ui/screen_cases/run_parts_cases.dart`, registered in `test/ui/screens_test.dart` (3 lines): two cases, the three timers and the worksheet at both rows. They run in four themes and at 200% in five languages. A part is shown on a test screen pushed by `open`.

### Where I left the plan, the map or the brief
- **TX11 is shown at both rows, as is TX10.** The view gives `shows` per worksheet with no row filter, and the part never types an identifier. C4, the linearity column, is drawn at both rows, so "where the linearity is shown" is both rows (map O7 says "where C4 is shown").
- **The cell has no name in the view** (`RunCellAtPosition` has only an id). Cells are named "Cell n" by position, as `homeCellLine` does.
- **The C4 warning is drawn where the view places it:** in the judgements of the C3 slot, drawn by the number field (D61 (f)), not marked in the C4 cell (uiux R7.7). Nothing in the view links a `computedLimit` warning to its column; see change 1.
- **The part forgets "keep going" also at a kept stop**, not only at a new start. This is a model quirk: a stop while keeping going at exactly the duration records `held == length`, which `timerPhase` with the old choice reads as `TimerKeepingGoing` again, and `stepTimersAtClosing` would then stop it a second time.
- **The map** placed the parts in `lib/ui/run/`; the seams put them in `lib/ui/run/parts/`. I followed the code.

### Requirements my tests now prove
Each is named beside its quoted sentence, checked word for word by `quoteOf`.

| Requirement | What the test shows |
|---|---|
| FIELD-09 (L91) | Duration and kind in words, and the Start button, on R35, R37 and R46 |
| FIELD-45 (L92) | The start saved at the touch; the stop saved with the time since the start; the end saved exactly at the duration, once; keep going then stop saves the time really held |
| FIELD-41 (L91) | No "keep going" on R35; "keep going" on R37 and R46 once the end is recorded |
| FIELD-11 (L93) | R46 keeps its timer |
| FIELD-42, first part only ("the application shows it") | The end is shown in a live region, and `showNow` is called when no alert was set. Vibration and sound are task A's and the device's |
| LIN-06 (L120) | At R11 only C1 is input, saved at R11; at R42 only C3 is input, and C1 is shown read-only |
| LIN-07 (L121) | The `ShownNumber` has scale 2 and is drawn with '.' and ',' and its percent sign |
| LIN-08 (L122), LIN-15 (L127) | TX11 and TX10 from the shipped app texts, under the table, at both rows |
| LIN-09 (L123) | The order of the lines and what a screen reader reads |
| FIELD-13 (L93), the texts of the parts only | No timer* or worksheet* text names the scrubber |

### Faults
Planted in the copy of my scratch folder. Script `/tmp/claude-1000/s/999080772659/scratchpad/trip-p/tools/faults.py`; logs `faults.log`, `faults2.log`, `faults3.log`. All 18 were caught.

| Fault | What failed |
|---|---|
| F1: C3 editable at R11 | LIN-06 R11: `Expected: true Actual: <false>` |
| F2: TX11 missing | `Expected: exactly 2 matching candidates … Found 1 widget with type "NoticeBox"`, and the LIN-15/LIN-08 tests |
| F3: value saved under the wrong step | `Expected: 'sidewinder.R42' Actual: 'sidewinder.R11'` |
| F4: remaining time rounded down | `Expected: '0:37 left' Actual: '0:36 left'` |
| F5: keep going on a maximum | `Expected: no matching candidates Actual: … Found 1 widget with key [<'timerKeepGoing'>]` (R35) |
| F6: a 0 written for a timer never run | FIELD-09 and 5 more failed |
| F7: an end that ticks the step (a dynamic call; the slot offers none) | NoSuchMethodError in the timer tests; the wall test failed (`Expected: empty Actual: [`) |
| F8: timer model imported by the part | `Expected: false Actual: <true>` |
| F9: empty computed cell drawn as 0 | `Expected: not <Instance of 'Text'> Actual: Text…("0"…` |
| F10: keep going offered before the end is recorded | `Found 1 widget with key [<'timerKeepGoing'>]` (R37, R46) |
| F11: end written twice | Survived at first. After the new test "save of an end that fails is asked once", the tests never ended (a write storm); I killed the tester after about 15 minutes |
| F12: end = time to the instant it is seen | `Expected: [ Actual: [` on the saved records |
| F13: keep going not reset at a new start | Survived at first. After the new test: `Expected: null Actual: KeepGoingChoice…` |
| F14: alert slot not the row number | `Expected: <26> Actual: <27>` |
| F15: no line when exact alarms are refused | `Found 0 widgets with text "The phone will not alert…"` |
| F16: no line for the second column | `Found 0 widgets with text "Column / .21: how it is shown is not decided…"` |
| F17: decimal mark of the phone ignored | `Found 0 widgets with text "92,20 %"` |
| F18: lines scroll apart | `Expected: an object with length of <1> Actual: Set:[0.0, 180.0]` |

The copy is deleted.

### An existing test I corrected
`test/ui/run/run_seams_test.dart` had "the timer and the worksheet parts draw nothing until task P draws them", which my task makes false. It is replaced by "the timer and the worksheet parts, drawn, write nothing and choose nothing by themselves". It keeps both former assertions (no write asked, the holder empty) and drops only the "draws nothing" checks. The header comment line is changed to match. No other assertion changed.

### The new texts
All are drafts. The English is mine; the four translations are mine and no diver has checked them. Kind (a): a label stating no diving fact. Kind (b): states something about a timer or a limit; its source is in its arb description.

| Key | Kind | en | fr | de | es | pl |
|---|---|---|---|---|---|---|
| timerStart (anchor) | a | Start timer | Lancer le minuteur | Timer starten | Iniciar temporizador | Uruchom minutnik |
| timerStartOf | a | Start the timer of step {number} | Lancer le minuteur de l'étape {number} | Timer von Schritt {number} starten | Iniciar el temporizador del paso {number} | Uruchom minutnik kroku {number} |
| timerStop | a | Stop | Arrêter | Stoppen | Detener | Zatrzymaj |
| timerStopOf | a | Stop the timer of step {number} | Arrêter le minuteur de l'étape {number} | Timer von Schritt {number} stoppen | Detener el temporizador del paso {number} | Zatrzymaj minutnik kroku {number} |
| timerKeepGoing | a | Keep going | Continuer | Weiterlaufen lassen | Continuar | Kontynuuj |
| timerKeepGoingOf | a | Keep going with the timer of step {number} | Continuer le minuteur de l'étape {number} | Timer von Schritt {number} weiterlaufen lassen | Continuar el temporizador del paso {number} | Kontynuuj minutnik kroku {number} |
| timerRunAgain | a | Run again | Relancer | Erneut starten | Volver a iniciar | Uruchom ponownie |
| timerRunAgainOf | a | Run the timer of step {number} again | Relancer le minuteur de l'étape {number} | Timer von Schritt {number} erneut starten | Volver a iniciar el temporizador del paso {number} | Uruchom ponownie minutnik kroku {number} |
| timerSaving | a | Saving… | Enregistrement… | Wird gespeichert… | Guardando… | Zapisywanie… |
| timerSeconds | a | {number} s | {number} s | {number} s | {number} s | {number} s |
| timerMinutes | a | {number} min | {number} min | {number} min | {number} min | {number} min |
| timerDurationMinimum | b (L91) | Duration: {duration}, minimum. | Durée : {duration}, minimum. | Dauer: {duration}, Minimum. | Duración: {duration}, mínimo. | Czas: {duration}, minimum. |
| timerDurationMaximum | b (L91) | Duration: {duration}, maximum. | Durée : {duration}, maximum. | Dauer: {duration}, Maximum. | Duración: {duration}, máximo. | Czas: {duration}, maksimum. |
| timerDurationDefault | b (L91) | This is the default duration. | C'est la durée par défaut. | Dies ist die Standarddauer. | Es la duración por defecto. | To jest czas domyślny. |
| timerKeepGoingNotDecided | a | Whether the timer may keep going is not decided yet (question {question}). | La possibilité de continuer le minuteur n'est pas encore décidée (question {question}). | Ob der Timer weiterlaufen darf, ist noch nicht entschieden (Frage {question}). | Aún no está decidido si el temporizador puede continuar (pregunta {question}). | Nie zdecydowano jeszcze, czy minutnik może biec dalej (pytanie {question}). |
| timerNotDecided | a | The duration is not decided yet (question {question}): no timer can be run. | La durée n'est pas encore décidée (question {question}) : aucun minuteur ne peut être lancé. | Die Dauer ist noch nicht entschieden (Frage {question}): Es kann kein Timer gestartet werden. | La duración aún no está decidida (pregunta {question}): no se puede iniciar ningún temporizador. | Czas nie jest jeszcze ustalony (pytanie {question}): nie można uruchomić minutnika. |
| timerCannotBeRead | a | The duration cannot be read: no timer can be run. | La durée ne peut pas être lue : aucun minuteur ne peut être lancé. | Die Dauer kann nicht gelesen werden: Es kann kein Timer gestartet werden. | No se puede leer la duración: no se puede iniciar ningún temporizador. | Nie można odczytać czasu: nie można uruchomić minutnika. |
| timerNotSupportedRoles | a | This version cannot time this step: it has several roles. | Cette version ne peut pas chronométrer cette étape : elle a plusieurs rôles. | Diese Version kann diesen Schritt nicht zeitlich messen: Er hat mehrere Rollen. | Esta versión no puede cronometrar este paso: tiene varios papeles. | Ta wersja nie może odmierzać czasu tego kroku: ma on kilka ról. |
| timerNotSupportedPrecision | a | This version cannot time this step: its duration is not a whole number of milliseconds. | Cette version ne peut pas chronométrer cette étape : sa durée n'est pas un nombre entier de millisecondes. | Diese Version kann diesen Schritt nicht zeitlich messen: Seine Dauer ist keine ganze Zahl von Millisekunden. | Esta versión no puede cronometrar este paso: su duración no es un número entero de milisegundos. | Ta wersja nie może odmierzać czasu tego kroku: jego czas nie jest całkowitą liczbą milisekund. |
| timerNotSupportedTooLong | a | This version cannot time this step: its duration is too long. | Cette version ne peut pas chronométrer cette étape : sa durée est trop longue. | Diese Version kann diesen Schritt nicht zeitlich messen: Seine Dauer ist zu lang. | Esta versión no puede cronometrar este paso: su duración es demasiado larga. | Ta wersja nie może odmierzać czasu tego kroku: jego czas jest zbyt długi. |
| timerLeft | a | {time} left | Reste {time} | Noch {time} | Quedan {time} | Pozostało {time} |
| timerKeepingGoing | a | Keeping going: {time} | Au-delà de la durée : {time} | Läuft weiter: {time} | Continúa: {time} | Trwa dalej: {time} |
| timerReached | a | Time reached: {time}. | Durée atteinte : {time}. | Zeit erreicht: {time}. | Tiempo alcanzado: {time}. | Osiągnięto czas: {time}. |
| timerHeldOf | a (L92) | Held {held} of {duration}. | Tenu {held} sur {duration}. | {held} von {duration} gehalten. | Mantenido {held} de {duration}. | Utrzymano {held} z {duration}. |
| timerNotRun | a | The timer was not run. | Le minuteur n'a pas été lancé. | Der Timer wurde nicht gestartet. | El temporizador no se inició. | Minutnik nie był uruchomiony. |
| timerNoTimeHeld | a | No time held was recorded. | Aucun temps tenu n'a été enregistré. | Es wurde keine gehaltene Zeit aufgezeichnet. | No se registró ningún tiempo mantenido. | Nie zapisano utrzymanego czasu. |
| timerClockMovedBack | a | The clock of the phone went back before the start of the timer: the time shown may be wrong. | L'horloge du téléphone est revenue avant le début du minuteur : le temps affiché peut être faux. | Die Uhr des Telefons ging vor den Start des Timers zurück: Die angezeigte Zeit kann falsch sein. | El reloj del teléfono retrocedió antes del inicio del temporizador: el tiempo mostrado puede ser erróneo. | Zegar telefonu cofnął się przed start minutnika: pokazany czas może być błędny. |
| timerStoppedEarly | b (L92) | The test was stopped before its duration. | Le test a été arrêté avant la fin de sa durée. | Der Test wurde vor Ablauf seiner Dauer beendet. | La prueba se detuvo antes de cumplir su duración. | Test zatrzymano przed upływem jego czasu. |
| timerWarningOther | a | A warning about this timer. | Un avertissement sur ce minuteur. | Eine Warnung zu diesem Timer. | Una advertencia sobre este temporizador. | Ostrzeżenie dotyczące tego minutnika. |
| timerNotJudgedQuestion | a | The time held is not judged: not decided yet (question {question}). | Le temps tenu n'est pas jugé : pas encore décidé (question {question}). | Die gehaltene Zeit wird nicht beurteilt: noch nicht entschieden (Frage {question}). | El tiempo mantenido no se juzga: aún no decidido (pregunta {question}). | Utrzymany czas nie jest oceniany: jeszcze nie zdecydowano (pytanie {question}). |
| timerNotJudged | a | The time held cannot be judged. | Le temps tenu ne peut pas être jugé. | Die gehaltene Zeit kann nicht beurteilt werden. | El tiempo mantenido no se puede juzgar. | Nie można ocenić utrzymanego czasu. |
| timerReachNotAvailable | b (D63 f) | The phone will not sound, vibrate or alert at the end of a timer: this version shows the end on this screen only. | Le téléphone ne sonnera pas, ne vibrera pas et n'alertera pas à la fin d'un minuteur : cette version montre la fin sur cet écran seulement. | Das Telefon wird am Ende eines Timers weder klingeln noch vibrieren noch alarmieren: Diese Version zeigt das Ende nur auf diesem Bildschirm. | El teléfono no sonará, no vibrará ni avisará al final de un temporizador: esta versión muestra el final solo en esta pantalla. | Telefon nie zadzwoni, nie zawibruje ani nie zaalarmuje na końcu minutnika: ta wersja pokazuje koniec tylko na tym ekranie. |
| timerReachNotificationsRefused | b (D63 f) | The phone will not sound, vibrate or alert at the end of a timer, also when it is locked or the application is in the background: notifications are not allowed. | Le téléphone ne sonnera pas, ne vibrera pas et n'alertera pas à la fin d'un minuteur, même s'il est verrouillé ou si l'application est en arrière-plan : les notifications ne sont pas autorisées. | Das Telefon wird am Ende eines Timers weder klingeln noch vibrieren noch alarmieren, auch nicht, wenn es gesperrt ist oder die Anwendung im Hintergrund läuft: Benachrichtigungen sind nicht erlaubt. | El teléfono no sonará, no vibrará ni avisará al final de un temporizador, tampoco si está bloqueado o la aplicación está en segundo plano: las notificaciones no están permitidas. | Telefon nie zadzwoni, nie zawibruje ani nie zaalarmuje na końcu minutnika, także gdy jest zablokowany lub aplikacja działa w tle: powiadomienia nie są dozwolone. |
| timerReachExactAlarmsRefused | b (D63 f) | The phone will not alert at the end of a timer when it is locked or the application is in the background: alarms at an exact time are not allowed. | Le téléphone n'alertera pas à la fin d'un minuteur s'il est verrouillé ou si l'application est en arrière-plan : les alarmes à heure exacte ne sont pas autorisées. | Das Telefon wird am Ende eines Timers nicht alarmieren, wenn es gesperrt ist oder die Anwendung im Hintergrund läuft: Wecker zur genauen Zeit sind nicht erlaubt. | El teléfono no avisará al final de un temporizador si está bloqueado o la aplicación está en segundo plano: las alarmas a hora exacta no están permitidas. | Telefon nie zaalarmuje na końcu minutnika, gdy jest zablokowany lub aplikacja działa w tle: alarmy o dokładnej godzinie nie są dozwolone. |
| timerAllowNotifications | a | Allow notifications | Autoriser les notifications | Benachrichtigungen erlauben | Permitir notificaciones | Zezwól na powiadomienia |
| timerAllowExactAlarms | a | Allow exact alarms | Autoriser les alarmes exactes | Genaue Wecker erlauben | Permitir alarmas exactas | Zezwól na dokładne alarmy |
| timerEndTitle | a | End of a timer | Fin d'un minuteur | Ende eines Timers | Fin de un temporizador | Koniec minutnika |
| timerEndBody | a | Step {number}: {duration} reached. | Étape {number} : la durée de {duration} est atteinte. | Schritt {number}: {duration} erreicht. | Paso {number}: se alcanzó la duración de {duration}. | Krok {number}: osiągnięto czas {duration}. |
| worksheetCellHeader | a | Cell | Cellule | Zelle | Célula | Ogniwo |
| worksheetCellName | a | Cell {position} | Cellule {position} | Zelle {position} | Célula {position} | Ogniwo {position} |
| worksheetFieldLabel | a | {cell}, column {column} | {cell}, colonne {column} | {cell}, Spalte {column} | {cell}, columna {column} | {cell}, kolumna {column} |
| worksheetValueLabel | a | {label}: {value} | {label} : {value} | {label}: {value} | {label}: {value} | {label}: {value} |
| worksheetEmptyLabel | a | {label}: empty | {label} : vide | {label}: leer | {label}: vacío | {label}: puste |
| worksheetNotShownLabel | a | {label}: not shown | {label} : non affiché | {label}: nicht angezeigt | {label}: no se muestra | {label}: nie pokazano |
| worksheetNoField | a | {label}: nothing can be entered | {label} : rien ne peut être saisi | {label}: Es kann nichts eingegeben werden | {label}: no se puede introducir nada | {label}: nie można nic wpisać |
| worksheetDash | a | — | — | — | — | — |
| worksheetValueMillivolts | a | {value} mV | {value} mV | {value} mV | {value} mV | {value} mV |
| worksheetValuePercent | a (L121) | {value}% | {value} % | {value} % | {value} % | {value}% |
| worksheetValueOther | a | {value} {unit} | {value} {unit} | {value} {unit} | {value} {unit} | {value} {unit} |
| worksheetUnitNotDecided | a | Unit not decided yet ({question}) | Unité pas encore décidée ({question}) | Einheit noch nicht entschieden ({question}) | Unidad aún no decidida ({question}) | Jednostka jeszcze nie ustalona ({question}) |
| worksheetTextNotDecided | a | Not decided yet (question {question}). | Pas encore décidé (question {question}). | Noch nicht entschieden (Frage {question}). | Aún no decidido (pregunta {question}). | Jeszcze nie ustalono (pytanie {question}). |
| worksheetColumnNotDecided | a (D61 i, D64 a) | Column {column}: how it is shown is not decided yet (question {question}). | Colonne {column} : son affichage n'est pas encore décidé (question {question}). | Spalte {column}: Ihre Anzeige ist noch nicht entschieden (Frage {question}). | Columna {column}: aún no está decidido cómo se muestra (pregunta {question}). | Kolumna {column}: sposób wyświetlania nie jest jeszcze ustalony (pytanie {question}). |
| worksheetZeroDivisor | b (rules: zeroDivisor) | Column {column}, {cell}: cannot be computed: it would divide by zero. | Colonne {column}, {cell} : ne peut pas être calculée : division par zéro. | Spalte {column}, {cell}: kann nicht berechnet werden: Division durch null. | Columna {column}, {cell}: no se puede calcular: división por cero. | Kolumna {column}, {cell}: nie można obliczyć: dzielenie przez zero. |
| worksheetNotComputed | a | Column {column}, {cell}: cannot be computed by this version. | Colonne {column}, {cell} : ne peut pas être calculée par cette version. | Spalte {column}, {cell}: kann von dieser Version nicht berechnet werden. | Columna {column}, {cell}: esta versión no puede calcularla. | Kolumna {column}, {cell}: ta wersja nie może tego obliczyć. |
| worksheetNoCell | a (D44 f) | {cell}: no cell is installed at this position at the date of the checklist: nothing can be entered. | {cell} : aucune cellule n'est installée à cette position à la date de la liste de contrôle : rien ne peut être saisi. | {cell}: An dieser Position ist am Datum der Checkliste keine Zelle eingebaut: Es kann nichts eingegeben werden. | {cell}: no hay ninguna célula instalada en esta posición en la fecha de la lista de comprobación: no se puede introducir nada. | {cell}: w dniu listy kontrolnej w tej pozycji nie ma zainstalowanego ogniwa: nie można nic wpisać. |
| worksheetCellsAtPosition | a | {cell}: several cells are installed at this position at the date of the checklist: nothing can be entered. | {cell} : plusieurs cellules sont installées à cette position à la date de la liste de contrôle : rien ne peut être saisi. | {cell}: An dieser Position sind am Datum der Checkliste mehrere Zellen eingebaut: Es kann nichts eingegeben werden. | {cell}: hay varias células instaladas en esta posición en la fecha de la lista de comprobación: no se puede introducir nada. | {cell}: w dniu listy kontrolnej w tej pozycji jest kilka ogniw: nie można nic wpisać. |
| worksheetCellNotDecided | a | {cell}: its cell type is not decided yet (question {question}): nothing can be entered. | {cell} : son type de cellule n'est pas encore décidé (question {question}) : rien ne peut être saisi. | {cell}: Ihr Zelltyp ist noch nicht entschieden (Frage {question}): Es kann nichts eingegeben werden. | {cell}: su tipo de célula aún no está decidido (pregunta {question}): no se puede introducir nada. | {cell}: jego typ ogniwa nie jest jeszcze ustalony (pytanie {question}): nie można nic wpisać. |
| worksheetCellTakesNoValue | a | {cell}: nothing can be entered for this cell. | {cell} : rien ne peut être saisi pour cette cellule. | {cell}: Für diese Zelle kann nichts eingegeben werden. | {cell}: no se puede introducir nada para esta célula. | {cell}: dla tego ogniwa nie można nic wpisać. |

The French colons and percent signs use a non-breaking space, which `translation_drafts_test` checks. TX10 and TX11 are not typed anywhere: they come from the view.

### FOR THE NEXT TASKS
**G, the join:**
- In the route builder, replace `PlainRunRowParts()` with `M6RunRowParts(now: <the clock the screen holds, systemNow in the app>, alerts: context.read<TimerAlerts>() or the frame's instance)`.
- The parts need: the theme extensions `FieldSizes` and `WarningLevelColours` (in `AppThemes`), the localizations, and ONE `RunKeepGoing` per screen.
- A part reads again only when the screen rebuilds it with a new `RunTimedView`. It draws its own saved record until the view carries it, and needs no `emit` beyond the screen's normal re-read.
- For the alerts G schedules after `settleStepTimers`, use the same texts: `texts.timerEndTitle` and `texts.timerEndBody(number, <durationWords>)`. `durationWords` is in `lib/ui/run/parts/part_texts.dart` (same file: `clockText`, `numberWithUnit`).
- The worksheet part calls `part.numberField` for every typed cell, read-only ones included. S's field must draw the slot's judgements in read-only mode too (C1 at R42 carries the C1 and cell-age warnings; C3 carries the critical linearity).
- An empty or half-typed field must draw no `Text("")`: the contrast guideline fails on an empty `Text`. Its height must not be fixed: at 200%, a fixed 64 dp cut the text in my screen cases until I used `minHeight`.
- The cases in `run_parts_cases.dart` show the parts on a test screen. G can move them into `run_cases.dart` once the run screen draws them.

**C, the closing:** call `stepTimersAtClosing(view.stepTimers, now, keptGoing: keepGoing.byStep)`. The part forgets a choice at a kept stop and at a new start, so `byStep` holds only timers really kept going.

**H, the history:** pass `readOnly: true` and a new `RunKeepGoing()`. The timer then shows the stored time held, "The timer was not run.", or "No time held was recorded."; the worksheet shows every field read-only.

**E:** nothing of mine.

**A:** `scheduleEnd` is called once per start that is kept, `cancel(slot)` at a kept stop, and `showNow` at an end seen in front with no alert set. The part never calls `cancelAll`.

### FOR THE DEVICE TESTER
No integration test of mine. On the phone, check that the end of R35 in front, with exact alarms refused, posts `showNow` (sound and vibration are task A's channel).

### Decisions taken
1. The texts of the worksheet (TX10, TX11) go in an info-style box with the text as frozen, without the word "Info" in front (TX10 "Shown": "in blue"). The level icon and band carry the level.
2. The line on the alerts is neutral (no level colour), with a button where an action exists.
3. Times are written m:ss (h:mm:ss from one hour). The time held is cut to the second, never rounded up.
4. Column widths are 56 and 72 dp, times the text size. When the table fits, it is widened to the width of the screen; when it does not, each line scrolls sideways, linked to the others (no new package).
5. When no alert was set, `showNow` is called at an end the part saw running, decided from the schedule answer of its own start or else from `reach`.
6. The save of an end is tried once per start in a given part State. After a failure, the part says so and does not retry at every redraw. G's `settleStepTimers` at the next open or resume settles it.
7. "Keep going" is forgotten at a kept stop, as well as at a new start.
8. A button repeated on a screen carries the number of its step in what a screen reader reads (`timerStartOf`…).

### Changes needed in files that are not mine
For the main session to place.
1. **Seam, Thursday:** to mark the linearity's critical level IN its C4 cell (uiux R7.7), add `List<RunJudgementView> judgements = const []` to `RunWorksheetComputed`, filled by R with the `computedLimit` warnings of the part of that column. I did not add it (R works in parallel). Today the warning is drawn by the number field under C3 of the same line.
2. **Timer model (T), Thursday:** with a choice still held, `timerPhase` reads `held == length` as `TimerKeepingGoing`. A stop exactly at the end while keeping going is therefore read as still going, and `stepTimersAtClosing` would stop it again. My part works around it with `forget` at a stop. A note in `timer_model.dart`, or a check on the phase of a held record, would close it.
3. **Content-drafter (wave 4):** the 58 texts above onto `docs/content/app-texts.md`.

### What I did not do
- I did not touch `run_screen.dart`, the route, `RunsRepository` or its fake, the wall, or `timer_alerts.dart`.
- The C4 cell carries no level marker (change 1).
- No test of the parts in the real run screen (wave 3).
- I asked no permission dialog flow beyond the two buttons. D62 (d) (compare the status before and after asking) is K's and A's.
- My scratch copy is deleted. The logs and scripts are kept in `/tmp/claude-1000/s/999080772659/scratchpad/trip-p`.

### Questions for Arnaud
None.
