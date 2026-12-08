## Domain check of task E of wave 3 (the entry points): what the home screen and the screen of a unit say about starting a checklist

**Verdict: merge.** Nothing must be corrected. Two wording points should be corrected, and none of them blocks the trip.

### What I checked
- Worktree `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_95838e07-72c-2`. `git rev-parse --short HEAD` gives `069cd5b`. The change is `GIT_OPTIONAL_LOCKS=0 git diff 07d0e69 069cd5b` (21 files).
- Read:
  - the five arb files (23 `runStart*` keys × 5 languages = 115 values, plus their descriptions);
  - `lib/ui/home/home_screen.dart`, `lib/ui/home/home_view_model.dart` (`RunStartWrites.startList`), `lib/ui/units/unit_screen.dart` and `unit_view_model.dart`;
  - the refusal source `lib/data/repositories/database_runs_repository.dart` lines 720–805;
  - the tests `test/ui/home/home_run_test.dart`, `test/ui/units/unit_start_test.dart`, `test/completion/one_at_a_time_test.dart` and `test/navigation/run_openings_test.dart`;
  - REQUIREMENTS.md lines 32, 37, 167, 168, 169; `docs/step-7/requirements-reading.md` lines 286, 287, 291, 292, 298;
  - decisions D61 (a) and D65 (b) to (n); `docs/HANDOFF.md` point 7; `docs/content/app-texts.md` TX8 (line 75) and Q7 (lines 210–215).
- I changed no file and ran only read commands. Scratch folder: `/tmp/claude-1000/s/999080772659/scratchpad/dc-trip-e` (created, empty).

### Scripts
1. A Python script that dumps the `runStart*` keys of the five arb files with their descriptions. It found 23 keys in each language. Every translated description starts "Draft, not validated by Arnaud." Exit 0.
2. A Python script that checks each test quote is a substring of its REQUIREMENTS.md line. It printed True for all six quotes: L167 ×2, L168 ×2, L169, L37. Exit 0.
3. I ran no flutter test. `flutter test` would write `build/` and `.dart_tool/` into the worktree, and I was told to change nothing there. I read the tests' expectations instead.

### Items, each with status and source

**(1) The `runStart*` texts (en). All 23 are marked "Draft, not validated by Arnaud: new wording", the same mark as `@homeAddUnit` (en arb, line 81).**

- **runStartRefusedCells, with runStartCellNone / runStartCellSeveral / runStartCellOther: confirmed against D61 (a), with one wording point (Should 1).**
  - D61 (a): "a checklist starts ... only when each cell position of the unit holds exactly one cell at the date of the run; the refusal says why and opens the unit."
  - The text: "The checklist did not start: on {date}, {positions}. A checklist starts only when each cell position of the unit holds exactly one cell installed on its date: enter or correct the cells first."
  - Each position the repository refuses is named with what is wrong there. The source is `_refusedPositions`/`_refusal`, `database_runs_repository.dart` lines 720–751: positions 1..count; none → RunNoCellAtPosition; more than one → RunCellsAtPosition; another cell than the values point to → RunCellAtPosition.
  - The numbering 1..count matches "Position {position}" (`cellPositionLine`, en arb line 1643) on the screen of the unit.
  - Home offers "Open the unit". `home_run_test.dart` lines 476–505 checks that it lands on `UnitScreen` with `UnitRoute(2)`. The unit screen offers "Show the cells", which scrolls to the positions where "Enter the cell" is.
  - The real-data test (`one_at_a_time_test.dart` lines 359–398) checks:
    - that a Sidewinder unit with one position empty refuses with exactly `runStartRefusedCells('$_today', runStartCellNone(missing))`;
    - that nothing is in progress after it.
  - Can Arnaud understand that he must enter his cells first (HANDOFF point 7: "he must ENTER HIS CELLS before the first run")? Yes. The sentence ends "enter or correct the cells first", and its control opens the place where the cells are entered.
  - "installed on its date" is ambiguous: "its" grammatically points to the unit or the position, not to the checklist. D61 (a) says "at the date of the run". See Should 1.
- **runStartRefusedInProgress and runStartInProgressElsewhere: confirmed against L168.** L168: "A checklist in progress must be completed, aborted or cancelled before another one is started." Text: "It must be completed, aborted or cancelled before another one starts." All three are named.
- **runStartInProgress, runStartInProgressHere, runStartContinue, runStartOpenInProgress: confirmed against L168 ("never more than one checklist in progress") and L169 ("it reopens where it was left").** Each opens the run through `RunRoutes.openRun` with no row asked (`home_screen.dart`; `unit_screen.dart`, `UnitChecklists`).
- **runStartRefusedArchived ("this unit is archived."), runStartRefusedRetired ("this version of the application no longer ships it."), runStartRefusedGone, runStartNone, runStartReadFailed: confirmed.** These are application facts, true to the outcomes they render (`StartRefusedUnitArchived`, `StartRefusedListRetired`, `RunGone`; `runStartSaidText` in `home_screen.dart`). They are short and say nothing about diving.
- **runStartUnitsWhy: confirmed against L37 and D65 (f).**
  - L37: "Units: a setting, Metric or Imperial. ... the Imperial setting only changes depths to feet and weights to pounds (lb)." The text: "depths and weights are typed and shown in the units of this setting."
  - "It can be changed later in the settings" is true: `settings_screen.dart` line 509 calls `setMeasurementSystem`.
  - The text says nothing about pressure or PO2.
- **runStartHeader, runStartList, runStartListOn, runStartStarting, runStartOpenUnit, runStartShowCells, runStartPastChecklists: confirmed, as labels of the controls they name.** No domain claim. runStartPastChecklists matches L178, "List past checklists".
- **None of the 23 states a limit, a level or a cell fact that no source gives: confirmed.** runStartCellSeveral's description ("the day of a change, or a cell with no installation date") explains the outcome but is not shown to the diver.
- **Translations fr/es/de/pl: the same, and no more, for all 23 keys.**
  - Compared by eye, not by script.
  - No text has a number. The placeholders are the same in every language, as dumped by script 1.
  - "aborted" uses the words the run screen already uses (`runClosedAborted`):
    - fr: terminée / interrompue / annulée;
    - es: completarse / abortarse / cancelarse;
    - de: abgeschlossen / abgebrochen / verworfen;
    - pl: ukończona / przerwana / anulowana.
  - fr, es and pl carry the same "its date" ambiguity: fr "à sa date", es "en su fecha", pl "w jej dniu". German says "an ihrem Datum".
  - es, de and pl have a singular branch in runStartCellSeveral (`=1`), and fr a `one` branch, that the English lacks. It can never be reached, because the count is always 2 or more (`here.length > 1`).

**(2) The start against L167: confirmed.** L167: "process can be started for any units defined, but uses the `default` one by default"; "pre-fill user data (name, date, time)".
- Home shows "Start" only under the card of the default unit (`home_screen.dart`, `_HomeList`: `unit.unit.id == view.defaultUnitId`). Any unit can start from its own screen (`UnitChecklists`).
- Tests:
  - `home_run_test.dart` lines 201–225: the fake records `start(2, listId, today, time)` on the default unit 2. The time is checked against the real clock before and after the touch.
  - `one_at_a_time_test.dart` lines 228–292, on the real database and the shipped Sidewinder:
    - `head.unitId == unitId`, `head.date == _today` and `head.time` taken from the clock;
    - `view.diverName == _diver`, the name set in the settings;
    - after Metric, every `RunUnitBySetting` is metric, for {depth, weight}.

**(3) TX8: confirmed, against app-texts.md line 75 ("shown on the screen of the unit ... not at the top of a checklist of that unit while it runs (Q7)") and Q7 (b) "no".**
- `DraftNotice` is still shown:
  - on the screen of the unit, `unit_screen.dart` lines 176–177, above `UnitChecklists`;
  - on the card of home, `home_screen.dart` lines 357–358.
- The home starts sit right under that card. `unit_start_test.dart` lines 181–204 checks that the first start is below the draft notice.
- The diff touches nothing in `lib/ui/run/`, and nothing of the task adds a notice to the run screen.

**(4) The requirements the tests name. Every quote matches its line word for word (script 2).**

| Requirement | Reading row | Quote in the tests | Tests | Part proven | Status |
|---|---|---|---|---|---|
| CHK-04 | line 286 | L167 "start a checklist process (process can be started for any units defined, but uses the `default` one by default)" | `home_run_test.dart` lines 142 and 201; `unit_start_test.dart` line 181 | start on the default unit from home, and on any unit from its screen | confirmed |
| CHK-05 | line 287 | L167 "pre-fill user data (name, date, time)" | `one_at_a_time_test.dart` line 228 (name, date, time, real data); `home_run_test.dart` line 201 (date and time asked) | name, date and time pre-filled | confirmed |
| CHK-09 | line 291 | L168 "there is never more than one checklist in progress." | `home_run_test.dart` line 536; `unit_start_test.dart` line 304; `one_at_a_time_test.dart` lines 185 and 294 (the real repository refuses a second start and writes nothing) | no second checklist can be started | confirmed |
| CHK-21 | line 292 | L168 "A checklist in progress must be completed, aborted or cancelled before another one is started." | `home_run_test.dart` line 426; `unit_start_test.dart` line 331; `one_at_a_time_test.dart` | the three ways to end it are named | confirmed |
| CHK-27 | line 298 | L169 "and it reopens where it was left." | `home_run_test.dart` line 536; `unit_start_test.dart` line 304 | only that the entry points open the run with no row asked; the reopening at the row left is S's and G's (D65 (k)) | confirmed for the part claimed only; see Remark 3 |
| (none, L37) | — | L37 "a setting, Metric or Imperial." | `one_at_a_time_test.dart` line 228 | quoted with no requirement named, as the report says | confirmed |

**(5) The proposed English for unitInProgressNotice: confirmed against L168.**
- Today it reads (en arb): "Until it is completed or cancelled, ...". It leaves out "aborted", a point D65 (n) keeps for Thursday.
- Proposed: "A checklist is in progress on this unit. Until it is completed, aborted or cancelled, its cells, its number of cells and its options cannot be changed, and the unit cannot be archived or deleted."
- It adds only "aborted", which L168 gives. The lock on the cells matches D61 (a) ("cells cannot be entered while a run is in progress").
- The proposed refusalRunInProgress, "...: complete, abort or cancel it first.", is also confirmed against L168.
- Both stay with Thursday, D65 (n). The task did not edit either, rightly.

### Must be corrected
None.

### Should be corrected
1. **runStartRefusedCells (en, and the same in fr "à sa date", es "en su fecha", pl "w jej dniu"): "holds exactly one cell installed on its date"**.
   - "its" can be read as the date of the unit or of the position. D61 (a) says "at the date of the run".
   - Suggested: "...holds exactly one cell installed on the date of the checklist: enter or correct the cells first."
   - German "an ihrem Datum" has the same ambiguity.
   - This is a wording draft point for the content pass of wave 4, not a domain error.
2. **The choice of Metric or Imperial is asked even when the start would then be refused for the cells.**
   - On a fresh install with no cells entered, Arnaud picks Metric or Imperial and only then sees the cells refusal.
   - This is harmless and saves no wrong data, because the choice is kept.
   - If the main session wants the cells refusal first, the order in `RunStartWrites.startList` would have to change.
   - No source decides the order, so this is not a requirement point.

### Remarks
1. When the settings cannot be read before a start (`RunStartNotSaved` from the read in `startList`), the diver sees `commonWriteFailed`, "The change could not be saved." It is a read that failed, not a save. Small, and not domain.
2. The widening of `test/ui/settings/measurement_setting_readers_test.dart` to two exact files, citing D65 (f), touches no domain content. The main session should confirm it, as the implementer asks.
3. CHK-27 is listed under M5 by these tests for the entry-points part only. The reopening at the left row across a kill is G's (D65 (k)). The gate line should not be read as the whole of CHK-27.
4. "Past checklists" opens `/unit/history`, which does not exist on this branch. The implementer says so: the main session must run that test against H's route at the merge.
5. D65 (n) points this work meets: the M4 texts that leave out "aborted" (`unitInProgressNotice`, `refusalRunInProgress`). The task leaves them for Thursday and proposes wording that I confirm above. The existing German `unitInProgressNotice` uses "abgebrochen" for "cancelled", while S's word for "aborted" is also "abgebrochen". That belongs with the same Thursday point.

### What I did not check
- No device and no run of the tests; I read their expectations.
- The faults the implementer planted.
- The layout at 200% text size.
- `run_openings.dart`'s behaviour beyond the fact that it opens through `openRun`. It carries no domain text.

### Questions for Arnaud
none

**Verdict: merge**
