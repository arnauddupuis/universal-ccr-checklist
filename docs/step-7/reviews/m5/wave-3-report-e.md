## Task E of wave 3 (trip build): the entry points. Report

I built all ten items. `tools/check.sh` exits 0 on my last commit and the tree is clean.

### Seams
I changed no seam. I did not touch `runs_repository.dart`, `run_view.dart`, `run_row_parts.dart`, `timer_alerts.dart`, `RunRoute`, `CompleteButton`, `RunClosingMenu` or `schema.drift`.

Two points come close to a seam:
- **`lib/app.dart`**: item 10 needs two lines, not one: an import of `navigation/run_openings.dart`, and the placement `CellRemindersRunner(child: RunAlertTouchesRunner(child: DisclaimerGate(child: navigator!)))`. `dart format` spreads the placement over 5 lines.
- **A check I widened, read this first:** `test/ui/settings/measurement_setting_readers_test.dart` refuses any file of `lib/` outside the layer, the repositories and `lib/ui/settings/` that names `MeasurementSystem`. D65 (f) asks my start to read the setting and save it, so the check failed. I added two exact files to its list, `lib/ui/home/home_view_model.dart` and `lib/ui/home/home_screen.dart`, with a comment that cites D65 (f). I added no folder, and its own "the check can fail" assertion is unchanged. The main session should confirm this.

### tools/check.sh
- Before any change (on 07d0e69): `PASS`, `exit=0`.
- Last run, on 069cd5b with a clean tree (log in `/tmp/claude-1000/s/999080772659/scratchpad/trip-e/check3.log`):
  ```
  == integration tests on the Linux target
  ...
  00:51 +6: All tests passed!
  PASS
  exit=0
  ```
  It ran the five integration tests on Linux: `cell_notification`, `disclaimer`, `durable_saving`, `save_and_kill` and `timer_background`.
- An earlier run (check1) failed on `test/data/seeding/run_starter_test.dart`, "no code of the application starts a run but RunStarter". That check looks for any call of `.startRun(`, and my view-model method had that name. I renamed it `startList` (commit 7387837) and did not edit the test.

### Gate lines (`python3 -I tools/gate.py`)
| Gate | Result | Not proven |
|---|---|---|
| M5 | 27 requirements, 3 not proven | FIELD-16, CELL-05c, CHK-32 (all cut, plan section 5) |
| M6 | 11 requirements, 1 not proven | FIELD-43 |
| M7 | 35 requirements, 20 not proven | the closing and the history of C and H, and what is cut |

My tests now appear under CHK-04, CHK-05 and CHK-27 (M5) and under CHK-09 and CHK-21 (M7).

### Git
- Worktree `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_95838e07-72c-2`, branch `worktree-wf_95838e07-72c-2`, started from `07d0e69`.
- Commits: `cbe5eb2`, `88d6114`, `8113de2`, `d03b5d4`, `7387837`, `069cd5b`.
- `git status --short` prints nothing.

### What I built, item by item
1. **Start from home** (`cbe5eb2`).
   - What it does:
     - Under the card of the default unit only, while no run is in progress, there is one full-width button per list that `startableLists` gives for that unit.
     - Each button reads "Start {title}", is 64 dp high, and a screen reader hears "Start {title} on {unit}". The card stays one target.
     - One touch calls `start` with the default unit, the list, `AppDay.today` and the time of `systemNow()`, then opens the new run with `RunRoutes.openRun`.
     - While the start runs, its button says "Starting…" in readable colours. No button starts anything, and the view model has its own guard.
   - Code: `HomeView.running` and `startable`, and the mixin `RunStartWrites` in `lib/ui/home/home_view_model.dart`; `RunStartRows` and `RunEntryButton` in `home_screen.dart`.
   - Tests: `home_run_test.dart`, group "CHK-04".
2. **Start from the screen of a unit.**
   - The section "Checklists" (widget `UnitChecklists`, view model `UnitRunsViewModel`) sits right after the draft notice and the notices of the unit, above the cells.
   - It has one row "Start" per list, or "No checklist can be started on this unit." for an archived unit or a retired model.
   - Tests: `unit_start_test.dart`.
3. **The run in progress found again.**
   - On home: one line at the top, "Checklist in progress: {title}, {unit}, {date}", and "Continue the checklist", in place of the starts.
   - On its own unit: a line and "Continue the checklist". On another unit: one sentence naming the run, its unit and the three ways to end it, with "Open the checklist in progress".
   - Every opening goes through `openRun` with no row asked.
   - At start: after the first ready read of the home screen, and only once the disclaimer is accepted, the run in progress opens once (`HomeViewModel.takeLaunchRun`). It goes through `openRunUnlessOnTop`, so a screen of that run already on top is not opened again.
   - Tests: `home_run_test.dart` ("the checklist in progress"), `unit_start_test.dart`, `run_openings_test.dart`.
4. **Every refusal of a start, said under the control that caused it**, in a neutral box:
   - **Run in progress**: the sentence names the run (unit, title, date) and says it "must be completed, aborted or cancelled", with "Open the checklist in progress".
   - **Cells** (`RefusedCellsAtDate`): one sentence names each position and what is wrong there (no cell installed; N cells installed; another cell than the values point to), at the date of the start, and says to enter or correct the cells first. The control is "Open the unit" on home, and "Show the cells" on the unit screen, which scrolls the cells to the top.
   - **Archived unit, retired list, gone**: one sentence each.
   - **A write that fails**: `commonWriteFailed`, logged.
   - What was said is forgotten at the next `DataArea.runs` change.
5. **One at a time**: with a run in progress, neither screen offers a start, and each offers to open the run. Tests: `one_at_a_time_test.dart`, on the fake and on the real repository.
6. **The reads**: both screens merge the units signal (their own areas) and the runs signal (`DataArea.runs` only) through `unitsAndRunsChanges`. A `DataArea.runContent` change wakes neither. Tests count the reads over 5 field saves.
7. **"Past checklists"**: a full-width row that pushes `/unit/history` with `UnitRoute(unitId)`, through `EntryRoutes.openUnitHistory` in `lib/navigation/run_openings.dart`.
   - The test reads the route on top: its name and its argument. On my branch the navigator gives home in its place, because H's route is not there.
   - **At the merge, the main session must run this test against H's route.**
8. **The text of M4 that omits "aborted"**: I did not edit it (see "Changes I need").
9. **Metric or Imperial before the first start (D65 (f))**:
   - While the setting is not chosen, a touch on "Start" first shows a dialog with the sentence `runStartUnitsWhy` and the two choices in the words of the settings, each 64 dp high.
   - Leaving the dialog starts and saves nothing. A choice is saved with `setMeasurementSystem`, then the run starts. A save that fails starts nothing and says so.
   - Under the dialog, the start rows stay as they were drawn.
   - Tests: on the fake (`home_run_test.dart`); on the real repository (`one_at_a_time_test.dart`): after Metric, every `RunUnitBySetting` in the view gives depth and weight in metric. Also the dialog alone in four themes at 7:1, and at 200% in five languages.
10. **The touch of a timer alert opens its run**: `RunAlertTouchesRunner` in `lib/navigation/run_openings.dart`.
    - It listens to `runsTouched` once, in `initState`, and opens each touch after the first frame and once the application is shown.
    - It goes through `openRunUnlessOnTop` (`RunRoutes.openRun` on the navigator's context).
    - Tests in `test/navigation/run_openings_test.dart`: the touch that launched the app plus the run in progress give ONE screen, in either order; nothing opens under the disclaimer; `runsTouched` is asked once.

### Where I left the plan, a map, a report or the brief
- **The dialog "Start anyway" of map-m5 C.3 is not built** (D61 (a)): a start is refused, never allowed after a dialog.
- **The touch of a timer alert also waits for the disclaimer to be accepted.** The cell reminders runner pushes under the gate without waiting. I chose to wait so that no run screen keeps the screen on behind the disclaimer; what the diver sees is the same.
- **The time of a start comes from `systemNow()`, the date from `AppDay`.** No provider of the app clock exists, and the brief gave me one line of `app.dart`. In tests the time is checked against the real clock just before and after the touch. At midnight the two can straddle for up to one second (`AppDay.afterMidnight`).
- **The unit section has its own view model.** `UnitViewModel` keeps its type, so K's edit can sit beside mine. The section appears a moment after the unit has been read.
- **On my branch, a run opened in a widget or real-data test shows "could not be read".** `run_routes.dart` still uses `runsSourceOf`, which G replaces, so my tests check the route and its argument.

### Existing tests I corrected
Only the lines my change made wrong; no assertion was weakened.
- `test/ui/units/units_refusals_on_data_test.dart`, `_said`: it now finds the outcome box also when it is just below the view (`skipOffstage: false`), because my section made the screen longer.
- `test/ui/home/home_screen_test.dart`: one test name and one emitted area. "A change of a run does not read" became "a field saved in a run (`runContent`) does not read"; home now reads again on `DataArea.runs`.
- `test/ui/settings/measurement_setting_readers_test.dart`: see "Seams".

### Requirements my tests now prove
Each test quotes its line with `expectQuoted`.
| Requirement | Tests |
|---|---|
| CHK-04 (L167, the default unit; any unit) | `home_run_test.dart`, `unit_start_test.dart` |
| CHK-05 (L167, "pre-fill user data (name, date, time)") | `one_at_a_time_test.dart` (real repository: name from the settings, date of `AppDay`, time); `home_run_test.dart` (date and time asked) |
| CHK-09 and CHK-21 (L168) | `home_run_test.dart`, `unit_start_test.dart`, `one_at_a_time_test.dart` (the real repository refuses a second start, which writes nothing) |
| CHK-27 (L169), the part of the entry points only | `home_run_test.dart`, `unit_start_test.dart`: the run is opened with no row asked |

Line 37 is quoted beside the test of the setting asked first, with no requirement named, because that test does not prove PLAT-31.

### Faults
Each fault was planted in a copy in my scratch folder. Scripts: `/tmp/claude-1000/s/999080772659/scratchpad/trip-e/faults.py` and `faults2.py`; logs `faults.log` and `faults2.log`.

Caught:
| Fault | What it does | Failing tests | Failed with |
|---|---|---|---|
| F1 | Section not read again on an archive | 1 | the archive test |
| F2 | Repository skips the cell check (start whatever the cells) | 1 | the D61 (a) test on real data |
| F3 | Home starts on a unit that is not the default | 4 | |
| F4 (after the guard test) | View model guard removed | 1 | "two starts asked at once write once" |
| F5 | Cells refusal names no position | 5 | |
| F6 | Cells refusal names one of two positions | 2 | |
| F7 | Cells refusal opens nothing | 2 | |
| F8 | English refusal omits "aborted" | 1 | the CHK-21 test |
| F9c | Start offered while a run is in progress (screen and view model) | 3 | |
| F10 | "Continue" opens another run | 1 | |
| F11 | Date of a start taken from the phone's clock | 4 | |
| F12c | Home woken by a field save (signal and areas) | 1 | |
| F13 | No top-route check (run opened twice) | 3 | |
| F14 | "Past checklists" pushes another unit | 1 | |
| F14b | "Past checklists" pushes another route | 1 | |
| F15 | Metric or Imperial not asked | 4 | |
| F16 | Run opened at every read | 2 | |
| F17 | Run opened under the disclaimer | 1 | |
| F18 | Touch opened under the disclaimer | 1 | |
| F19 | Touches listened to at each build | 1 | |
| F20c | Unit section woken by a field save (signal and areas) | 1 | |
| F21 | Unit and title swapped in the refusal | 2 | |

The F21 bug was real: I found it in my code with the first version of the unit test and corrected it in `88d6114`.

Survived alone, each held by a second layer:
- F4: the guard alone survived until I added its own test, then it was caught.
- F9 and F9b: the screen and the view model each hide the starts while a run is in progress. Both together (F9c) are caught.
- F12, F12b and F20: the stream filter and `concerns` each drop `runContent`. Both together (F12c, F20c) are caught.

### New texts
23 keys `runStart*`, after my anchor `@runStartHeader`, which I placed right after the block of `@homeAddUnit` in the five files. All are drafts with the mark of the others. The French uses a non-breaking space before colons, and the de, es and pl descriptions say "to be reviewed by independent agents". Kind (a) is wording; kind (b) is a behaviour of the application. The source of every key is task E's wording, with D61 (a), D65 (f) and REQUIREMENTS.md lines 37, 167, 168, 169 and 178 cited in the descriptions. None is a TX of app-texts.md.

| Key | Kind | en | fr | es | de | pl |
|---|---|---|---|---|---|---|
| runStartHeader | a | Checklists | Check-lists | Listas de comprobación | Checklisten | Listy kontrolne |
| runStartList | a | Start {title} | Démarrer {title} | Iniciar {title} | {title} starten | Rozpocznij: {title} |
| runStartListOn | a | Start {title} on {unit} | Démarrer {title} sur {unit} | Iniciar {title} en {unit} | {title} auf {unit} starten | Rozpocznij: {title}, na: {unit} |
| runStartStarting | a | Starting… | Démarrage… | Iniciando… | Wird gestartet… | Rozpoczynanie… |
| runStartInProgress | a | Checklist in progress: {title}, {unit}, {date} | Check-list en cours : … | Lista en curso: … | Laufende Checkliste: … | Trwa lista kontrolna: … |
| runStartContinue | a | Continue the checklist | Reprendre la check-list | Continuar la lista | Checkliste fortsetzen | Kontynuuj listę kontrolną |
| runStartInProgressHere | a | A checklist is in progress on this unit: {title}, {date}. | (translated) | | | |
| runStartInProgressElsewhere | b | A checklist is in progress on {unit}: {title}, {date}. It must be completed, aborted or cancelled before another one starts. | …terminée, interrompue ou annulée… | …completarse, abortarse o cancelarse… | …abgeschlossen, abgebrochen oder verworfen… | …ukończona, przerwana lub anulowana… |
| runStartOpenInProgress | a | Open the checklist in progress | | | | |
| runStartRefusedInProgress | b | The checklist did not start: a checklist is in progress on {unit}: {title}, {date}. It must be completed, aborted or cancelled before another one starts. | | | | |
| runStartRefusedCells | b | The checklist did not start: on {date}, {positions}. A checklist starts only when each cell position of the unit holds exactly one cell installed on its date: enter or correct the cells first. | | | | |
| runStartCellNone | a | position {position} has no cell installed | | | | |
| runStartCellSeveral | a | position {position} has {count} cells installed (plural) | | | | |
| runStartCellOther | a | position {position} holds another cell than the one its values point to | | | | |
| runStartOpenUnit | a | Open the unit | | | | |
| runStartShowCells | a | Show the cells | | | | |
| runStartRefusedArchived | a | The checklist did not start: this unit is archived. | | | | |
| runStartRefusedRetired | a | The checklist did not start: this version of the application no longer ships it. | | | | |
| runStartRefusedGone | a | The checklist did not start: this unit or this checklist no longer exists. | | | | |
| runStartNone | a | No checklist can be started on this unit. | | | | |
| runStartReadFailed | a | The checklists of this unit could not be read. | | | | |
| runStartUnitsWhy | b | Before the first checklist, choose Metric or Imperial: depths and weights are typed and shown in the units of this setting. It can be changed later in the settings. | | | | |
| runStartPastChecklists | a | Past checklists | Check-lists passées | Listas anteriores | Frühere Checklisten | Poprzednie listy kontrolne |

The translations not shown in the table are in `lib/l10n/app_{fr,es,de,pl}.arb`, next to the same keys. The German follows S's words: aborted = abgebrochen, cancelled = verworfen.

### FOR WAVE 4
- **X (the outcomes on a device)**:
  - On a fresh install, the first "Start" opens the dialog `startSystemDialog`; touch `startSystem:metric` (or `imperial`). Then the run opens at once.
  - Keys: `startList:<definitionId>` (under `homeStarts` on home, `unitStarts` on a unit), `continueRun`, `openRunInProgress`, `showCells`, `pastChecklists`, `runInProgress`, `runInProgressElsewhere`.
  - Any launch with a run in progress lands on the run screen, after the disclaimer.
- **The correction round**:
  - Place the two M4 texts below.
  - After G merges, `openRunUnlessOnTop` should call `openRun` without its top check, so that a touch with a row brings that row into view on the run already open. Today it skips it.
  - If wanted, give a provider of the app clock (`Now`), so that the time of a start follows the test clock.
- **The content drafter**: the 23 `runStart*` keys above. None is a TX.
- **The domain checker**: the cells refusal names positions only as the repository gives them. The screen never decides a refusal by itself.

### FOR THE DEVICE TESTER
- Check by hand on the device:
  - After a kill with a run in progress, the app reopens on that run once the disclaimer is accepted.
  - On a fresh install, the dialog appears before the first start.
  - TalkBack reads "Start {title} on {unit}", and the refusal box after its button.
  - At 200% text, the start rows and the cells refusal on a real phone.
- The integration test `save_and_kill_test` of G: in its read phase, the home screen will open the run in progress by itself.

### Decisions taken
1. The run in progress opens at start after the disclaimer, through a check of the route on top. A touch of a timer alert waits for the disclaimer too.
2. The section of a unit has its own view model.
3. The shared start parts live in `home_screen.dart` and `home_view_model.dart`, and the unit screen imports them.
4. Buttons are 64 dp. A start that runs is drawn in enabled colours but takes no touch.
5. A cells refusal joins its positions with ", ".
6. The route `/unit/history` is a constant in `lib/navigation/run_openings.dart` (`EntryRoutes`), so that no screen writes a route name.
7. While the setting is asked, the rows stay as drawn, so the dialog alone is tried in four themes at 7:1 and at 200% in five languages. A dialog dims the screen under it on purpose, so it is not a case of `screens_test`.
8. A refusal is forgotten at the next `DataArea.runs` change.

### Changes I need in files that are not mine
1. **`lib/l10n/app_en.arb`, `unitInProgressNotice`** (Thursday, D65 (n)): "A checklist is in progress on this unit. Until it is completed, aborted or cancelled, its cells, its number of cells and its options cannot be changed, and the unit cannot be archived or deleted."
2. **`lib/l10n/app_en.arb`, `refusalRunInProgress`** (the same point): "A checklist is in progress on this unit: complete, abort or cancel it first."
3. **At the merge with H**: if `history_routes.dart` gives a helper for `/unit/history`, replace `EntryRoutes.openUnitHistory` by it, and keep the name `/unit/history` with `UnitRoute`.
4. **`lib/startup` or `lib/app.dart`** (optional): a `Provider<Now>` over the app clock.

### What I did not do
- No device, no Android build.
- Nothing on the permission of notifications, and K's anchors are untouched.
- The run screen is untouched (G), and so is the history (H).
- No real-repository start of the Sidewinder in Imperial.
- My copy is in `/tmp/claude-1000/s/999080772659/scratchpad/trip-e/copy`, without its `build` and `.dart_tool` folders; the scratch folder holds 120M in all.

### Questions for Arnaud
None.
