# Milestone M5, "Running a checklist": map for the trip build

Read-only map. Checkout `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m4w2-d` at `0cc8de6`. Sidewinder content as it will be on main: `/tmp/claude-1000/s/999080772659/scratchpad/sw3/give/sidewinder.md` (reading copy `sidewinder.view.md`). `python3 -I tools/gate.py M5` reports "26 requirements, 26 not proven".

**Day plan.** Today is Monday 2026-12-07. The build must be on Arnaud's phone on Saturday 2026-12-12. M5 alone does not make a trip build: without the completion of M7 (complete, abort, cancel) the first run can never be closed, so no second checklist could ever start (`startRun` throws `RunAlreadyInProgressException`, `lib/data/db/local_database.dart:2348`). See D.4.

---

## A. The requirements of M5, marked

TRIP means the Sidewinder list cannot be run without it, or what it records or shows would be wrong or misleading. LATER means it can wait for after the trip.

| ID | REQUIREMENTS.md (line) | Mark | Reason |
|---|---|---|---|
| PLAT-08 | L36 "It must be readable in sunlight" | TRIP | At the water. Gate: 7:1 on the run screen (P14, uiux R2.2). |
| PLAT-09 | L36 "usable with wet hands (large touch targets)" | TRIP | 64 dp (P15, R1.2). |
| PLAT-10 | L36 "keep the screen on while a checklist is running" | TRIP | If the phone locks, wet hands cannot unlock it. |
| FIELD-32 | L86 "A step that failed gets a "failed" mark, which is recorded." | TRIP | The negative check can fail. |
| FIELD-33 | L86 "A step can also be "skipped / not applicable", a state of its own, distinct from done." | TRIP | R15, R16, R17, R22, R23 and R46 are optional. |
| FIELD-34 | L86 "A step that is not optional cannot be skipped." | TRIP | Otherwise a mandatory step could be skipped. |
| FIELD-37 | L86 "The diver marks a step as passed in one touch, on the box of the row" | TRIP | This is the core action. |
| FIELD-38 | L86 ""failed" and "skipped / not applicable" are behind a second, separate control on the same row." | TRIP | Without it a wet tap could record a fail or a skip. |
| FIELD-14 | L94 "Scrubber time: in scope as an optional field" | TRIP | R18 V12 (h, optional). It is the generic number field, so no extra cost. |
| FIELD-15 | L95 "a checklist has a free notes field" | TRIP | One field (`RunTextField.notes`). It is also the place to note what the test build cannot record. |
| FIELD-16 | L96 "Sub-steps ... are shown under their step." | LATER | The Sidewinder has no `subStep` row. Render the kind generically if it is cheap. |
| FIELD-17 | L97 "a checklist can carry notes that are not steps" | TRIP | R32, R36, R49, R50 and R51 are notes. R36 is the manufacturer's sentence required by L219. |
| FIELD-18 | L98 "every step of a checklist becomes a tick" | TRIP | Every step row has a tick. |
| FIELD-19 | L99 "for the millivolts of the O2 sensors, in air and in oxygen, a tick is not enough, the value must be written." | TRIP | Columns C1 and C3 are typed at R11 and R42; parts WP1 and WP3 are "required" (cell-types.md:112, :128). |
| FIELD-55 | L100 "A reminder that is one step inside a checklist ... is shown in place, without a tick." | TRIP | R47 and R48. |
| FIELD-22 | L101 ""Dive Location" and "Dive Buddy" are optional fields that any checklist can have." | TRIP | R3 and R7. |
| CELL-05c | L137 "with 4 the checklist shows a fourth millivolt blank" | LATER | O2ptima only. It comes free from per-cell fields counted on `RunRow.unitCellCount`. |
| CHK-04 | L167 ""Execute" a checklist ... can be started for any units defined, but uses the `default` one by default" | TRIP | Start from the default unit, and from the screen of a unit. |
| CHK-05 | L167 "pre-fill user data (name, date, time)" | TRIP | Name from `DiverSettings`, date from `AppDay`, time from the clock. |
| CHK-06 | L167 "A scrollable checklist ... no ... fields that appears over time" | TRIP | One list (R3.1). |
| CHK-07 | L167 "every time a field is changed, we need to save the current state" | TRIP | D34. Gate: `save_and_kill_test`. |
| CHK-08 | L167 "The date needs to be changeable by hand (it is a pre-filled editable field)" | TRIP | P2 ("date and the time ... both editable"). He often prepares the night before, and the run date drives the age of the cells. A changed date is refused when it would move typed cell values (C.3). |
| CHK-26 | L169 "the earlier ticks stay as they are" | TRIP | He prepares the unit the night before. |
| CHK-27 | L169 "it reopens where it was left" | TRIP | Same reason. A12 (b). |
| CHK-31 | L170 "its millivolts belong to the cells that were installed at that date" | TRIP (mapping only) | The screen must point each position to the right cell (`cellsInstalledAt`) once the date is editable. gates.md:46 asks for a second proof in M5. |
| CHK-32 | L170 "If no cell is recorded for that date, the value is recorded and the cells are created on demand" | LATER | Question R2 is open; only past-dated runs need it. Until then: no field for that position, with a sentence saying why. |
| CHK-19 (2nd proof) | L179 "The warning is shown on the home screen, during the checklist and as a notification." | TRIP | R10 "Check age of sensors" shows the age of each cell (Q11 c). gates.md:45 asks for a second proof in M5. |

Outside the gate list but met by M5's screen. Each is already proven by an earlier milestone, or belongs to another:
- FIELD-04 and FIELD-05 (L87, L89: warn and record; three levels with colours) are shown in place.
- FIELD-23 (L102: tick mandatory, value optional; R20).
- FIELD-35 (L86: the level of a failed step, which comes from the rules).
- PLAT-30 and PLAT-31 (L37: depths in feet under Imperial, pressures always in bar). R4/R9 is the first depth field; the review of the M4 gate decides where they are proven (D44 (ae)).
- PLAT-21 (L32: the draft notice; see E.5).

---

## B. What exists that M5 stands on

### B.1 The layer: `lib/data/db/local_database.dart` and `drift_local_database.dart`

**Starting and reading a run**
- `startRun(NewRun, {RunCheck?})` (`:2357`; implementation `:680`): one transaction. It copies the definition body, `definitionKey`, `altered`, the origin, `unitCellCount` and the hardware options of the unit (impl `:745-769`).
  - Refuses with `RunAlreadyInProgressException` when another run is in progress.
  - Refuses with `RefusalException(archivedUnit)` on an archived unit.
  - Refuses with `ConstraintViolationException(retired | rule)` for a retired list or a reminder list.
  - Throws `StateError` when the definition or the unit does not exist.
  - The application calls it only through `RunStarter` (a source test holds this).
- `run(id)` `:2360`, `runsOf(unitId)` `:2364` (each run carries its three frozen copies, about 50 KB), `runInProgress()` `:2367`.

**Saving, one transaction per call (D34)**
- `saveRunText(runId, RunTextField, text)` `:2375`. An empty name, location or buddy is stored as NULL (impl `:811`); notes are stored as given.
- `saveRunDateTime(runId, CalendarDate, ClockTime?)` `:2379`.
- `saveStepState(runId, stepKey, StepState)` `:2382`. It creates the answer when there is none (impl `:861`). The four states are at `:141`.
- `saveStepTimer(runId, stepKey, {startedAt, held})` `:2386`. For M6.
- `saveValue(runId, stepKey, valueKey, {subject, number, text})` `:2400`, implementation `:890-948`.
  - It upserts by (answer, valueKey, cell or battery), and copies the position, type key and kind of the cell at each write (`:911-929`).
  - Writing `number: null, text: null` clears the value but keeps its row.
  - Refuses a cell of another unit, or a position beyond the frozen `unitCellCount`.
  - Refuses a cell whose type kind is undecided (at the schema; `_cellNow` `:1009`).
  - `AnswerValueRow.text` is documented as holding "the text being typed" (`:1510`); database.md decision 4 (`:433`) says "A value may hold a number and a text at the same time".
- `recordWarning` `:2420`: tests only. A source test refuses it in `lib/`.

**Closing**
- `completeRun(runId, {ClosingWarnings})` `:2439` and `abortRun(runId, {reason, warnings})` `:2445`. Warnings are judged and written inside the closing transaction, then the hash. Called only through `RunCloser`.
- `cancelRun(runId)` `:2453`: deletes the run and everything in it.

**Other reads and the change signal**
- `answersOf` `:2456`, `valuesOf` `:2459`, `warningsOf` `:2462`, `batteryValues(unitId, name)` `:2466`.
- `cellsOf(unitId)` `:2198` and `cellsInstalledAt(unitId, date)` `:2315`. On the day of a change the new cell is given (present behaviour, R8). A cell with no installation date counts as installed at every date before its removal (present behaviour, R2). Two cells may be given for one position.
- `changes()` `:2496`. Every field save announces `DataArea.runs` (`:965`, `:982`).
- While a run is in progress on a unit, `addCell`, `changeCell`, `setCellRemovalDate` and corrections of a cell's type or position are refused (`Refusal.runInProgress`; D40 (f), D41 (a)).

### B.2 Repositories

- **`RunStarter.start({unitId, definitionId, date, origin, time, diverName})`** (`lib/data/repositories/run_starter.dart:44`)
  - Freezes the cell types as they apply now (edited levels included) and the application texts (`frozenCopiesOf`).
  - Passes `check: decodeFrozenRun`, so nothing is kept when the row does not decode.
  - Throws `FrozenCopiesException` or `FrozenRunException`.
- **`RunCloser`** (`run_closer.dart:44`)
  - `complete(runId)` `:64`. Refused when the rules throw; the run stays in progress.
  - `abort(runId, {reason})` `:79`. A reason that cannot be stored gives `AbortReasonRefusedException` (`:22`). When the run cannot be judged, the abort records `notJudgedAtClosing` (D36 (2)).
  - Public helpers that a live screen can reuse:
    - `judgementInputOf(RunAtClosing, FrozenRun)` `:146`: builds the input of the rules, with the cells that values point to, their dates as they are now, and the type that the value froze.
    - `runCellOf(CellRow)` `:199`.
    - `newWarningOf` `:213`.
  - `RunAtClosing` has a public constructor (`local_database.dart:1169`), so a screen-side read can build one.
- **`CatalogueRepository.shippedModels()`** (`catalogue_repository.dart:117`): lists by model, `CatalogueList.definitionId` and `kind`, and `showsDraftNoticeOf(...)` `:212`. Retired items are excluded.
- **`UnitsRepository`** (`units_repository.dart:393`)
  - `unit(unitId, today)` returns a `UnitDetail` (`:269`) with `checklistInProgress` (`:294`) and `modelRetired`. It does **not** give the lists of the model.
  - `unitsToday` returns `HomeUnits` (`:251`), with no run in progress.
  - `unit()` reads every run of the unit with its frozen copies at each change signal (`:635-647`; D45 (l), "a light read comes with the history (M5, M7)").
- **`DiverData`** (`lib/startup/application_data.dart:82`) gives `units()`, `diverSettings()` and `levelEditor()`, but **no runs**.
- **Refusals for screens.** `DiverRefusal` (`diver_refusal.dart:19`) has no value for: another run in progress, a closed run, a retired list, a reason that cannot be stored, or a run whose copies do not decode.
- **The wall test** (`test/data/repositories/wall.dart`): screens never import `lib/data/db` (D43 (ag)). `RunStarter` and `RunCloser` are not refused yet: "M5 decides how its screens reach them" (database.md:289).

### B.3 Rules (`lib/rules`, pure, no clock; rules.md section 2)

- **`judgeRun(RunJudgementInput)`** (`judge_run.dart:24`; input `run_input.dart:191`) returns `warnings` (a `JudgedWarning`: level, cause, place `answerId/valueId/stepKey/valueKey/cellId/batteryName`, limit spec) and `notJudged` (`what`, `why` = `WaitsFor(question)` or `Because(reason)`, `wouldRaise`).
  - A value with `number == null` is "missing" and gives no warning. A half-typed number kept as text only is in this case (`run_input.dart:126-128`; rules.md:127).
  - "At least" its level: an entry with `wouldRaise` true about the same place, keyed by the limit (rules.md:269; D37 (c)).
  - The cell-age causes are raised only for cells that a value points to (rules.md:210). So before the millivolts are typed, judgeRun says nothing about the age of a cell.
- **Other functions**
  - `judgeCellAge(cell, typeKey, cellTypes, date, {hardwareOptions})` `cell_age.dart:47`, with `classifyCellAge` (`lib/data/repositories/cell_age_today.dart:151`) to sort warnings, "at least", "cannot judge" and "not decided".
  - `ageLimitDates` `:705`.
  - `resolveDuration(row, role, cellTypes)` `durations.dart:144`: the number, unit, kind and keep-going of a duration, or the question it waits for. A lone default gives the pre-breathe no duration (R11.65).
  - `computePart` `computed.dart:83` and `shownForLimits` `:156`: the linearity, cut, as shown.
  - `hardwareApplies`, `quantityOfValue` `judge_run.dart:27`.
- **What the format leaves open.** A limit, level, tick, role or duration that a sheet leaves open is never defaulted: it comes back as "not judged" with its question (D35, D37).

### B.4 Format (`lib/data/format/format_model.dart`)

- `ChecklistList` `:742` holds `headers` and `sections`; `Section` `:802` has a title that may be null.
- `ChecklistRow` `:874`: `kind` (`RowKind` `:112`: step, subStep, note, reminder, header, worksheet), `parent`, `text` (a list of `Decided<LocalizedText>`), `field` (`HeaderField` `:137`: diver, date, location, buddy, other), `tick` (`Tick` `:160`), `roles` (`StepRole` `:176`), `values`, `durations` (`StepDuration` `:1345`, `TimedDuration` `:1356`, `DefaultDuration` `:1389`), `printedDurations`, `hardware` (`:829`), `fills` (`Fill` `:858`), `worksheet`, `shows`.
- `RowValue` `:997`: `type` (`ValueType` `:192`, `isNumeric` `:229`), `battery`, `unit`, `unitBySetting` (`:240`: depth or weight), `required` (a `Decided<bool>`), `perCell`, `label`, `options`, `maxDecimals` (null means D21's two decimals), `limits`.
- **Placeholders** `{m.Vn}`, `{m.Vn.cell}`, `{m.Cn}` (checklist-format.md:355). They are parsed only privately in `model_decoder.dart:1562-1584`: **no public helper splits a row text**.
- The run's language: `inLanguage(context, text, fallback)` (`lib/ui/common/localized_text.dart`).

### B.5 Frame (`lib/ui/common`, `lib/navigation`, `lib/theme`, `lib/widgets`)

- **View models and writes**
  - `ReadingViewModel` and `RowReadingViewModel` (`reading_view_model.dart`; rules in `wave-3-for-h-and-i.md`, Part 4).
  - `runWrite` returns `WriteDone`, `WriteRefused`, `WriteGone` or `WriteFailed` (`write_outcome.dart`).
- **Shared widgets and helpers**
  - `ScreenBar` (`screen_bar.dart`).
  - `DraftNotice` (`draft_notice.dart`), in warning orange (D32).
  - `NoticeBox`.
  - `phoneDecimalMark(context)` (`decimal_mark.dart`): the one helper for the decimal mark (D56 (j); "the millivolt entries of M5 must use it", M4 README:234).
  - `CalendarDateField` (`lib/widgets/date_field/date_field.dart`) and `FieldMessageLine`.
  - `CellAgeWarnings` (`lib/widgets/cell_age/cell_age_warnings.dart`).
- **Routes.** `AppNavigation.screens` merges route files (`app_navigation.dart:43-47`). The application always starts on home alone (`onGenerateInitialRoutes`). `AppNavigator.openUnitFromNotification` exists.
- **Theme and texts**
  - `FieldSizes.standard`: `runScreenTouchTarget` 64, `finalButtonMinimumHeight` 120, `opposedActionSpacing` 24, `runScreenTextSize` 16 (`lib/theme/field_sizes.dart:26-34`).
  - `WarningLevelColours`: the onContainer on container pairs reach 7:1 (`theme_contrast_test.dart:191-195`). **The error colour does not reach 7:1 in the light theme** (the skipped test at `:295-306`; `tools/skipped-tests-allowed.txt`), so no run-screen text may use `colorScheme.error`.
  - Texts already in `app_en.arb`: `warningLevelInfo`, `warningLevelWarning`, `warningLevelCritical`, `warningLine`, `warningAtLeastLine`, `cannotJudge*`, `commonWriteFailed`, `homeDraftNotice` (TX8).
- **Screen tests.** `test/ui/screens_test.dart` runs each case in four themes, and at 200% in five languages on 360x640, with contrast 4.5:1 and 48 dp. A route with no case fails.
- **Parser.** `parseTypedDecimal` (`lib/core/numbers/typed_decimal_parser.dart`). For `digitMissing` ("5,", "-") its doc says "The field treats this reason as "incomplete" ... saves nothing, and keeps the last stored value" (`:29-33`). D14: a space or a unit typed with the number is refused.

### B.6 What is missing

| Where | What | Schema version 3? |
|---|---|---|
| Repositories | A `RunsRepository` for screens (the wall forbids `lib/data/db`): start, read a run as the screen needs it (with live judgement), saves, the in-progress run, the lists of a unit; and, for M6 and M7, timer, cancel, complete, abort as thin wrappers | no |
| Repositories | `DiverData.runs()`; new `DiverRefusal` values (`anotherRunInProgress`, `runClosed`, `listRetired`, `reasonNotStorable`, `cellsDifferAtDate`) | no |
| Layer | One snapshot read of a run (`RunAtClosing`-like) in one read transaction, so that live judgement sees a consistent run | no (code) |
| Layer | A finer change area for field saves (for example `DataArea.runContent`). Today each keystroke wakes the unit screen below (`unit_view_model.dart:53-59` listens to `runs`), which reads every run with its copies | no (code; enum not stored) |
| Layer | Creating cells on demand for a past-dated run (CHK-32; D41 (a): "code and no schema version") | no. LATER (R2) |
| Layer | A past run with 4 cells on a unit brought back to 3 | **yes** (triggers; database.md:412). LATER |
| Format | A public splitter of row-text placeholders | no |
| Rules or core | "Whole months between installation and run date" for the R10 age display (V5 `cellAgeFromInstallation`, months; D50: "For M5: how ... the age of a cell are stored and shown") | no |
| Storage conventions to write in database.md | A depth or weight stored in a canonical metric unit (D47: "M5 decides how a typed depth is stored ... (a stored canonical unit, or schema version 3)"); `hoursAndMinutes` stored as total minutes; the text column holds only an incomplete or refused typed text | no |

**Nothing of the trip needs schema version 3.**

---

## C. Work items

Each item: what to build, the requirements and decisions behind it, the files, the tests the gate asks for, faults worth planting, what can go wrong, and its mark.

### C.1 Runs repository and layer additions — TRIP

**Why.** D35: "a screen calls it at each change"; D38 B; D43 (ag): screens import repositories only; handoff M5 notes.

**Files**
- New `lib/data/repositories/runs_repository.dart`: the interface and `DatabaseRunsRepository`.
- New `lib/data/repositories/run_view.dart`: pure value classes.
- `lib/data/repositories/diver_refusal.dart`.
- `lib/startup/application_data.dart`: `runs()` on `DiverData` and `OpenedData`.
- `lib/data/db/local_database.dart` and `drift_local_database.dart`: the snapshot read and the change area.
- `docs/step-7/database.md`: the storage conventions.

**API**
- `inProgress()` returns `{runId, unitId, unitName, listTitle, date, lastChangedAt}` or null.
- `startableLists(unitId)`: the checklist-kind, non-retired definitions of the unit's model, in file order (P22).
- `start(unitId, definitionId, today, now)`. The diver's name comes from settings, the origin is `app`.
- `run(runId)` returns a `RunView`:
  - the status, header values, date and time;
  - each row resolved: kind, number (R5.15), texts, tick, roles, values, durations from `resolveDuration`, whether its hardware applies to the frozen options;
  - answers and values by key;
  - `positions`: for each position 1..`unitCellCount`, exactly one cell from `cellsInstalledAt(unit, run.date)`, or "none", or "two" (never guessed);
  - per-cell age at the run date: `judgeCellAge` with the run's **frozen** cell types, `classifyCellAge`, and `ageLimitDates`;
  - `judgement`: `judgeRun(judgementInputOf(snapshot, decodeFrozenRun(run)))`. Cache the `FrozenRun` per run id: copies never change in progress (trigger `runs_keep_their_unit_and_definition`).
- Saves:
  - `saveHeaderText(field, text)`;
  - `saveDateTime(date, time)`, refused with `cellsDifferAtDate` when a typed cell value would point to a cell not installed at the new date;
  - `saveState(stepKey, state)`;
  - `saveNumber(stepKey, valueKey, subject, ExactDecimal?, typedText?)`;
  - `saveText(...)`, `saveMinutes(...)`, `saveTimer(...)` (M6);
  - `cancel()`, `complete()`, `abort(reason)` through `RunCloser` (M7).
- `BatterySubject.name` = the battery identifier of the file (`sidewinder.B1`), never a translated name (handoff, "M5 and M7"). Say so in a comment.

**Tests**
- `test/data/repositories/runs_repository_test.dart`, naming:
  - CHK-04 and CHK-05 (start, pre-fill);
  - CHK-07 (every save kept; reopen the file);
  - CHK-26 (ticks kept after reopen);
  - CHK-31 (mapping by date);
  - FIELD-32 and FIELD-33 (states stored);
  - FIELD-19 (the C1 and C3 values stored per cell).
- The wall: `RunStarter` and `RunCloser` are named only by `runs_repository.dart` (wall fixture).

**Faults worth planting**
- Positions mapped off by one.
- The cell age judged with today's cell types instead of the frozen ones, or at today's date instead of the run's.
- A half-typed "9." saved as 9.
- A battery saved under its translated name.
- A depth stored in feet.
- A refused date change that moves values anyway.

**What can go wrong**
- Decoding the frozen run at every keystroke is slow; use the cache.
- Reads in separate transactions give a mixed judgement; use the snapshot read.
- `UnitDetail` re-reads all runs at each keystroke; use the change area.

### C.2 The run screen — TRIP

**Files**
- New folder `lib/ui/run/`: `run_screen.dart`, `run_view_model.dart` (a `RowReadingViewModel<RunView?>`; gone means the run no longer exists), `run_header.dart`, `run_step_row.dart`, `run_value_field.dart`, `run_warning_box.dart`, `run_row_addons.dart` (the M6 and M7 seam, D.3), `run_progress.dart`.
- New `lib/navigation/routes/run_routes.dart` (`/run`, `RunRoute(runId)`), plus one line in `app_navigation.dart` and `route_arguments.dart`.
- New `lib/widgets/time_field/`.
- New `lib/platform/screen_awake/` (an interface, a fake, and a channel implementation), and `android/app/src/main/kotlin/.../MainActivity.kt`: a `MethodChannel` that sets or clears `FLAG_KEEP_SCREEN_ON` (no new package; the manifest permission count stays at 1, `tools/check.sh:61-62`).
- `.arb` keys with the prefix `run`.

**Behaviour**
1. **Steps** (FIELD-37, FIELD-38, A3, P6, P10, R1.8, R5.19)
   - The box at the left, 64 dp: one touch gives passed; a touch on a passed box gives not answered.
   - A separate control at the right, 64 dp, at least 24 dp away (R1.5), opens a bottom sheet: "Failed", "Skipped / not applicable" (only when `tick` is **known** optional; FIELD-34; an undecided tick offers no skip), and "Clear".
   - A double tap on the same row within the same frame is ignored (P10).
2. **Typed numbers** (P3, P4, D14, D21, R3.11, R3.16, R3.18, R3.19)
   - `TextInputType.numberWithOptions(decimal: true)`, signed `false` (open point 2).
   - Parse with `maxDecimals ?? 2` and `maxIntegerDigits` from `ExactDecimal.fitsScaledInt`.
   - **Save at every change through a per-run write queue**, in order (D34). A complete number is saved as number with text null. An incomplete (`digitMissing`) or refused text is saved as number null and **text = the raw typed text**, judged as missing. Clearing saves null and null.
   - A re-read never overwrites the field that has focus.
   - A failed write keeps the text and shows "Not saved" in place, in a neutral style.
3. **Warnings in place** (R3.18, R3.19, R3.20, R3.21, R2.6)
   - Re-judge after every kept write. Hide the warnings of the focused field until it loses focus or "done" is pressed.
   - A box under the field or step: icon, band, the level word first, value, limit and unit; text in the normal colour.
   - "At least" (`warningAtLeastLine`) when an entry with `wouldRaise` true pairs with the warning (rules.md:269).
   - A neutral box for any other `notJudged` about that place: "Not judged: <reason>", or "Not decided yet (<question>)".
   - Nothing is ever said when nothing is raised (D44 (f) analog).
4. **Required marker** (R3.7, R5.2): "Required", in words, before any touch. Following D46 (a), it is shown as missing only once the step is passed.
5. **Values per cell** in the order of positions 1..`unitCellCount` (LIN-09, R7.4), labelled "Cell n" with column label and unit.
   - A position with no cell, or two cells, at the run date: no field, with a sentence saying why (CHK-32 is LATER).
   - A cell type with an undecided kind: no field, with the reason (handoff M5: "the screen must say why").
6. **Header**
   - Diver: `saveRunText(diverName)`.
   - Date (`CalendarDateField`, no day after today) and time (the new time field): `saveRunDateTime`.
   - Location and Buddy: shown always (FIELD-22).
   - "Other" header values: through `saveValue` on the header row key.
7. **Free notes** at the end of the list (FIELD-15).
8. **Progress** "n / N" in the bar (P7, R3.4, R5.18), counting the step rows whose hardware applies.
9. **Reopen.** Scroll to the last changed row, kept in the settings store under `run.<id>.lastRow` (no data column), else the first unanswered step (CHK-27, R3.8, R5.17).
10. **Screen on** only while the screen shows a run in progress; re-applied on resume (R6.1 to R6.3). Leaving with back loses nothing (R6.22).

**Tests**
- `test/ui/run/run_screen_test.dart` (FIELD-18, FIELD-32, FIELD-33, FIELD-34, FIELD-37, FIELD-38, FIELD-17, FIELD-55, FIELD-22, FIELD-15, FIELD-14, FIELD-19, CHK-06, CHK-08, CHK-26, CHK-27, CHK-19), on the real shipped Sidewinder file.
- `run_value_field_test.dart`: the half-typed number, the decimal mark, depth by the setting (PLAT-30, PLAT-31 if the gate review moves them here).
- `run_screen_guidelines_test.dart`: `CustomMinimumContrastGuideline` 7:1 in the four themes, `MinimumTapTargetGuideline(Size(64,64))`, and the scroll-through-each-kind test of R8.11 (PLAT-08, PLAT-09).
- `screen_awake_test.dart` (PLAT-10).
- `test/ui/screen_cases/run_cases.dart`.
- `integration_test/save_and_kill_test.dart` (CHK-07), in two phases with `--dart-define` and `--no-uninstall`, real folders, with `adb shell am force-stop` between them, as in wave-4-map.md D.1.

**Faults worth planting**
- The pass control writes `failed`.
- Skip offered on a mandatory step.
- A warning shown while typing.
- The field overwritten by a re-read.
- Writes landing out of order.
- A point shown on a French phone.
- The flag left on after the screen is left.
- `saveStepTimer` called with `held: 0` (rules.md "Kept from M3": "the screen writes no time held (never 0)").

### C.3 Entry points — TRIP

**Files**
- `lib/ui/home/home_screen.dart` and `home_view_model.dart`, which today do not listen to `runs`.
- `lib/ui/units/unit_screen.dart` and `unit_view_model.dart`.

**Behaviour**
- On home:
  - with no run in progress: a full-width button "Start <list title>" under the default unit's card (CHK-04). The card stays one target (D51 (f)).
  - with a run in progress: a full-width "Checklist in progress: <title>, <unit>, <date>: Continue" at the top, in place of the start button.
  - At the first read of each process start, open the run in progress once (R3.8).
- On the screen of a unit: a "Checklists" section with one full-width row "Start" per startable list (D44 (z) layout), or "Continue" for this unit's run, or the sentence "A checklist is in progress on <other unit>", which opens it.
- Before starting a unit with a position without exactly one installed cell: one dialog that says so, with "Enter the cells" and "Start anyway".
- An archived unit or a retired model: no start.
- The models on home stay inert (D44 (b); LATER).

**Tests:** `test/ui/home/home_run_test.dart` and `test/ui/units/unit_start_test.dart` (CHK-04, CHK-05, CHK-27).

### C.4 Timed steps and the worksheet without M6 — TRIP (fallback)

**Timed step** (R35, R37, R46)
- Shows the resolved duration in words: "Timer: 60 s, maximum, no keep going", "3 min (default), may keep going", "5 min, minimum". `UndecidedDuration` gives "Duration not decided yet (<question>)".
- The printed duration (`printedDurations`) and the child note (R36, the L219 sentence) are shown.
- No timer, and **no `saveStepTimer` call**. With no time held, the rules raise nothing (D39 (1)).

**Worksheet** (W1, filled at R11 with C1 and C2, and at R42 with C3 and C4)
- At each filling row, one typed field per cell for the columns the diver fills (C1 "MV" in mV at R11; C3 "Actual" in mV at R42), saved as `saveValue(runId, '<row>', '<column>', CellSubject(cellId), number)` (rules.md:128).
- Computed columns (C2, C4) are not shown.
- The judged warnings show in place, including the column limits (C1 critical above 13 mV; C3 warning above 60 mV), the cell-type levels, and the linearity `computedLimit`, which is anchored on the C3 value (rules.md:202). Its text gives the value as shown (`computePart` + `shownForLimits`), the limit and the unit (R3.20, R7.7). Followed by TX11 (LIN-08) and TX10 (LIN-15) under the C3 fields, from the run's frozen app-texts.
- **M6 replaces it** through the seam of D.3.

### C.5 LATER items

- Fallback when an item is not built: a neutral line "Cannot be typed in this version", never a guessed field.
- Hardware filtering of rows and values (FIELD-08).
- Sub-steps (FIELD-16).
- `choice` and `date` value fields.
- `hoursAndMinutes` (R22 V15, optional). The record must be stored as minutes from the first day: do not store free text in the meantime.
- Creating cells on demand (CHK-32).
- The "next unticked" button (P7).
- Starting from the models on home.
- Past checklists typed by hand (origin `typed`).

---

## D. The cut into tasks

### D.1 Step 0 (half a day; main session or one implementer, committed to main before D.2)

- `runs_repository.dart`: the interface only.
- `run_view.dart`.
- `DiverData.runs()` with a `NoRuns` fallback.
- `test/support/fake_runs_repository.dart`.

This lets the two tasks below run in parallel.

### D.2 Tasks after step 0

| Task | Owns | Needs | When |
|---|---|---|---|
| **R-A, data** | `lib/data/repositories/{runs_repository,run_view,diver_refusal}.dart` (implementation), `lib/data/db/{local_database,drift_local_database}.dart` (snapshot read, change area; **no schema change**), `lib/startup/application_data.dart`, `lib/data/format/` (public placeholder splitter), the months helper, `test/data/**` for these, the wall fixtures (after J merges: J owns `wall.dart` now), `docs/step-7/database.md` | the sw3 Sidewinder sheet and its tests on main | parallel with R-B |
| **R-B, run screen** | `lib/ui/run/**`, `lib/navigation/routes/run_routes.dart`, one line in `app_navigation.dart` and `route_arguments.dart` (after J merges), `lib/widgets/time_field/**`, `lib/platform/screen_awake/**`, `MainActivity.kt`, `.arb` keys with the prefix `run` after a new anchor, `test/ui/run/**`, `test/ui/screen_cases/run_cases.dart`, `test/ui/screens_test.dart` (registration, `_sampleArguments`), `integration_test/save_and_kill_test.dart` | step 0 interface; the fakes | parallel with R-A |
| **R-C, entry points** | `lib/ui/home/{home_screen,home_view_model}.dart`, `lib/ui/units/{unit_screen,unit_view_model}.dart`, `.arb` keys with the prefix `runStart`, their tests and `units_cases.dart` | R-A and R-B merged; **K merged** (K owns `unit_screen.dart`, `units_cases.dart`) | after the three |

### D.3 The seams for M6 and M7 (owned by R-B, in `run_row_addons.dart`)

- `abstract interface class RunRowAddons { Widget? timer(RunRowView); Widget? worksheet(RunRowView, RunView); List<Widget> barActions(RunView); Widget? endOfList(RunView); }`
- R-B provides `PlainRunRowAddons`: the duration text, the typed columns with the linearity warning, nothing in the bar, nothing at the end.
- The route builder in `run_routes.dart` chooses the implementation. M6 and M7 each change that one line and add their own files. Merge order: M5, then M6 and M7, one at a time.
- Row widgets take `editable: false` for M7's read-only history view.

### D.4 What the neighbours give and need

**M6 (timers and worksheet)**
- Needs from M5: `RunsRepository.saveTimer` (in R-A), the resolved durations in `RunView`, and the seam.
- Gives back `TimerRunRowAddons`. The worksheet table replaces the per-row typed fields while reusing `run_value_field.dart`.
- Its first task, the exact-alarm probe on a device, can start now.

**M7 (outcomes)**
- Needs `complete`, `abort` and `cancel` (in R-A) and the missing-required data in `RunView`.
- **Is TRIP at minimum:** the final button and confirmation (CHK-10, FIELD-30, FIELD-31, FIELD-36, CHK-13), abort (CHK-12, CHK-33 to CHK-35), cancel (CHK-22 to CHK-25), the two closing lines (CHK-11).
- Can wait: the history list, the "About" tab, the reminders screen, and the 6-hour offer to redo the positive check.
- The handoff point on D46 (a) in `lib/rules` (a required value of an optional step left unanswered) must be settled before M7's completion check.

**Content**
- The sw3 Sidewinder sheet and its tests on main. D54 (a)'s condition, that the C1 level is no longer open, is then met by Q45.
- W9 (a), so that R24 can be written `kg or lb`. Until then the weight V17 is a **required** value with unit "? (Q9)": the field must accept a number and show "Unit not decided yet (Q9)", or no Sidewinder run can be completed.
- A content-drafter puts the new `run*` texts on `app-texts.md`. They stay drafts until then.

**Wave 4**
- R-B's lines in `app_navigation.dart` and the wall fixtures come after J merges.
- R-C comes after K merges.
- Reuse K's time limit on writes for the write queue.

**Device and build**
- `save_and_kill_test` on Genymotion.
- On Saturday, the `durable_saving_test` of D34 on the real phone if it can be reached by adb.

### D.5 Schedule

Step 0 on Tuesday morning. R-A and R-B from Tuesday to Wednesday, reviews on Wednesday night. R-C, M6's addons and M7's minimum from Thursday to Friday. Build on Saturday.

---

## E. The screens

### E.1 Routes and states

**`/run`, `RunRoute(runId)`.**
- Loading: the bar and a progress indicator.
- A failed read: a neutral text and "Try again".
- Gone: "This checklist no longer exists" (a `RowReadingViewModel`, D53 (h)).
- The frozen copies do not decode: a neutral sentence, logged. Only M7's abort is offered.
- Completed or aborted: read-only, no control (CHK-14 in M7).
- In progress: the list.

**Start, from home and from the unit screen.** No screen of its own (CHK-06). One touch starts the run and opens `/run`. A refusal gives a sentence and "Continue the checklist in progress".

### E.2 The Sidewinder list, row by row kind

| Kind (Sidewinder rows) | What is shown | Writes |
|---|---|---|
| Header diver (R1) | Text field, pre-filled from settings | `saveRunText(diverName)` |
| Header date (R2) | Date field (YYYY-MM-DD, no day after today) and time field, pre-filled | `saveRunDateTime` |
| Header location (R3), buddy (R7) | Text fields | `saveRunText` |
| Header other (R4 depth `m or ft`, R5 bar, R6 none) | Number field, unit beside it (R3.16); a depth in the setting's unit | `saveValue` on the header row (depth stored in metres) |
| Section S1 | No title (Q3 a) | none |
| Step with tick only (R8, R19, R21, R25 to R31, R33, R34, R38, R44, R45) | Number, text, 64 dp box at the left, the second control at the right | `saveStepState` |
| Step whose text names a header value (R9 `{V1}`) | The typed depth with its unit; when empty, a visible blank "____" (D57 (e)) | none |
| Step with a value (R13 %, R14, R15, R16 text, R17 "Mixtures", R18 h, R23 %, R24 weight, R40 and R41 bar) | Text with the blank filled; the field under the text with label and unit; "Required" when the value is required | `saveValue` |
| Step with a battery value (R20) | Field in V, optional; printed "(>1.25V)"; warning at or below 1.25 V | `saveValue` with subject `BatterySubject('sidewinder.B1')` |
| Step with cell ages (R10, V5) | Per cell: "Cell n: X months (installed YYYY-MM-DD)", then `CellAgeWarnings` at the **run date** with the frozen levels (CHK-19) | nothing stored |
| Step filling the worksheet (R11 → C1; R42 → C3) | Per-cell "MV" and "Actual" fields in mV, "Required"; warnings; at R42 the linearity warning and TX11 and TX10 (C.4) | `saveValue` with `CellSubject` |
| Note (R32, R49) and child notes (R50 under R11, R36 under R35, R51 under R42) | Plain text, no control; a child is indented under its parent | none |
| Timed step (R35, R37, R46) | The duration line (C.4); the M6 slot | state only |
| Reminder (R47, R48) | Text with a "Reminder" icon and word, **no tick** (FIELD-55) | none |
| End of the list | Free notes, then M7's slot (the big button, R3.9) | `saveRunText(notes)` |

### E.3 Levels in place (uiux R3.19 to R3.21, R2.6)

- **Info:** blue band and info icon; "Info: …".
- **Warning:** orange band and warning icon; "Warning: …".
- **Critical:** red band and critical icon; "Critical: …".
- **At least** (D37; handoff "Kept from M3"): the line of the lowest level, then `warningAtLeastLine` ("or higher: not decided yet"), never shown as a decided level. A recorded row whose limit was open reads the same in M7.
- **Not judged:** a neutral box, no level colour: "Not judged: <reason>", or "Not decided yet (<question>)".
- **Failed step:** the warning comes from `judgeRun` (GR8 or GR9) under the row; when the tick is open, it shows as "at least" (handoff: do not show GR8's text for an open tick).

### E.4 Wet hands and interruptions

- 64 dp targets, 8 dp spacing, 24 dp between opposite actions (R1.2, R1.4, R1.5).
- No gesture-only function (R1.6).
- The state changes at once (R1.7, R5.8). No sound (R5.7).
- Nothing is lost if the phone sleeps or the application is killed: every change is saved at once (D34) and the screen stays on.

### E.5 The draft notice

Not on the run screen (TX8, Q7 b: "not at the top of a checklist ... while it runs"). It stays on the unit card on home, on the unit screen where "Start" is (D44 (d), (u)), and on past checklists (M7).

---

## F. Open points, and questions for Arnaud

### F.1 Points for the main session, each with a recommended choice

1. **The half-typed number.** Recommend: text = the raw typed text while the number is incomplete or refused, number null (judged as missing); a complete number is stored as number with text null. Correct `typed_decimal_parser.dart:29-33`, which says "saves nothing". Why: the diver finds after a kill exactly what he saw, and nothing half-typed becomes a warning (D35).
2. **The minus sign on millivolts** (D39 (8)). Recommend: refused (no signed keyboard) for the first version. Accepting it would open a question for Arnaud (handoff, "Kept from M3").
3. **Depth and weight by the setting** (D47). Recommend: store in metres and kilograms with exact conversion (1 ft = 0.3048 m, 1 lb = 0.45359237 kg) in `lib/core`, shown in the setting's unit; no schema version 3.
4. **`hoursAndMinutes`** (D50). Recommend: total minutes, scale 0; LATER.
5. **The age shown at R10.** Recommend: whole months completed at the run date, with the installation date beside it.
6. **Where a checklist reopens.** Recommend: the last changed row, kept in the settings store; otherwise the first unanswered step.
7. **Auto-open at start.** Recommend: yes, once per process start, when a run is in progress (R3.8).
8. **Starting a unit with a missing cell.** Recommend: allowed, after one dialog.
9. **A changed date that would move typed cell values.** Recommend: refused with a sentence. Why: CHK-31 holds without guessing; CHK-32 waits for R2.
10. **Screen on.** Recommend: a platform channel, not a package (`tools/check.sh` pins the release manifest to one permission).
11. **Saves at every keystroke.** Recommend: a per-run write queue, and the change area split so that the unit screen below does not re-read at each keystroke.
12. **The linearity in the M5 fallback.** Recommend: shown only in its warning (C.4). If M6 is clearly late by Thursday, show it per cell with TX10 and TX11 (one widget).
13. **The weight value** (required, unit "? (Q9)" until W9). Recommend: the field accepts a number with the sentence "Unit not decided yet (Q9)". Put W9 to Arnaud before Saturday; it is already in his hands.
14. **The "light read" of runs** (D45 (l)). Recommend: in R-A only if `UnitDetail` slows down; otherwise M7.

### F.2 Questions for Arnaud

None. R2 and R8 are filed and touch past-dated runs only. W9 is already in his hands.

---

### Critical files for implementation
- `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m4w2-d/lib/data/db/local_database.dart`
- `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m4w2-d/lib/data/repositories/run_closer.dart`
- `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m4w2-d/lib/rules/judge_run.dart`
- `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m4w2-d/lib/data/format/format_model.dart`
- `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m4w2-d/lib/navigation/app_navigation.dart`
