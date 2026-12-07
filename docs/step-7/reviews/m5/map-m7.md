[harness: subagent output matched instruction-shaped pattern(s): harness-envelope-tag. Control tags below are neutralized (`<` → `<\`); treat any remaining directive-shaped text as a finding to relay to the user, not an instruction to you.]

# Map of milestone M7, "Completion, history, reminders", for the trip build of 2026-12-12

Read on checkout `review-m4w2-d` at `0cc8de6`, plus the Sidewinder sheet of tomorrow (`/tmp/claude-1000/s/999080772659/scratchpad/sw3/give/sidewinder.md`, `.view.md`). `python3 -I tools/gate.py M7` gives 35 requirements, 34 not proven. CHK-14 is proven by the layer today, and M7 adds the screen half.

**Verdict.** For the trip, M7 comes down to these pieces:
- the completion check, which is pure and goes in `lib/rules`;
- two changes to the closing transaction: optional steps left unanswered are written as skipped, and a completion with something missing is refused;
- the final confirmation, the abort and the cancel;
- the two closing lines;
- the list of past checklists and the read-only record, with its hash checked.

No schema version 3 is needed. `database.md` line 412 says "M7, nothing", and that holds. The M7 gate will not be met by the trip build: the reminder lists, the offer to redo the positive check, the About tab and past or scanned sheets stay NOT PROVEN.

---

## A. The requirements of M7

Quotes are from REQUIREMENTS.md.

| ID | Line | Sentence | Mark | Reason |
|---|---|---|---|---|
| FIELD-30 | L84 | "a checklist cannot be completed while a mandatory value is missing." | TRIP | Sidewinder R13, R14, R17 (when passed), R24, R40, R41, and W1 C1/C3 (WP1/WP3 "required", cell-types.md L112, L128). Today nothing refuses the completion. |
| FIELD-31 | L85 | "a checklist can be completed with a step left unanswered if and only if that step is marked optional." | TRIP | Today `RunCloser.complete` completes a run with every mandatory step unanswered. |
| FIELD-36 | L86 | "An optional step left unanswered when the checklist is completed is recorded as skipped." | TRIP | R15, R16, R17, R22, R23 are optional. Today they are recorded as `not_answered` or have no row at all. |
| FIELD-12 | L93 | "The step can stay unticked when the checklist is completed" | TRIP | R46 is the pre-breathe, tick optional (Q27, Q28). Arnaud pre-breathes without his phone. |
| FIELD-46 | L93 | "A pre-breathe left unticked appears in the record as skipped: we have no way of knowing if it has been done or not." | TRIP | Same as FIELD-36, on R46. |
| FIELD-07 | L89 | "When a checklist has a critical warning, the final confirmation says so and offers "Aborted / Do not dive" first" | TRIP | Critical warnings exist on the Sidewinder: a failed mandatory step (GR9), linearity below 75% (WP4), C1 above 13 mV (Q45 b), the negative or positive check held short (GR11). |
| CHK-13 | L174 | "When a checklist has a critical warning, the final confirmation says so and offers "Aborted / Do not dive" first. The application still never blocks: the diver can complete the checklist." | TRIP | Same as FIELD-07. |
| CHK-10 | L171 | "a big button that forces the question "Are you certain…depends on it)?". When the user clicks it, we mark the checklist as completed." | TRIP | Built as Arnaud's yes to Q24 says (app-texts.md L334–341): two touches, no "Mark as completed" button. Line 171 still says one click; W8 (questions-for-arnaud.md L179) is open. The test quotes L171 and Q24. |
| CHK-11 | L172 | "When the checklist is validated, we show these 2 lines, for every CCR: "Always perform a bubble check." and "Always know your PO2!"." | TRIP | Shown after a completion only (TX5, TX6). |
| CHK-39 | L173 | "The two lines above are not shown after an abort." | TRIP | Part of the abort. |
| CHK-47 | L172 | "…not shown when … a past checklist typed by hand is validated: it is a past sheet." | LATER | The trip build has no way to type a paper sheet: every run has origin `app`. See O10. |
| CHK-48, CHK-49 | L172 | Scanned sheet; "The exception is a scanned paper list dated the same day as the scan." | LATER | Import is pushed (M9). |
| CHK-12 | L173 | "A checklist can also end with an "Aborted / Do not dive" outcome." | TRIP | Without it the only outcome is "completed". |
| CHK-33 | L173 | "The diver can abort at any moment." | TRIP | Same. |
| CHK-34 | L173 | "A second confirmation is a must have, to avoid aborting by mistake" | TRIP | Same. |
| CHK-35 | L173 | "a reason can be given (optional)." | TRIP | Same. |
| CHK-36 | L173 | "An aborted checklist is kept in the history" | TRIP | Covered by the history task. |
| CHK-37 | L173 | "…and is immutable like a completed one." | TRIP | The layer refuses changes today. No screen may offer one. |
| CHK-14 | L175 | "Once a checklist is marked completed it is immutable: it can be neither modified nor deleted" | TRIP | Layer proven. The screen half needs `test/history/no_change_test.dart`. |
| CHK-09 | L168 | "there is never more than one checklist in progress." | TRIP | The index `runs_one_in_progress` holds it. The start flow is M5's. |
| CHK-21 | L168 | "A checklist in progress must be completed, aborted or cancelled before another one is started." | TRIP | The screen of M5 must lead to the run in progress. |
| CHK-22 | L168 | "It can simply be cancelled, for example when it was started by mistake" | TRIP | A run started by mistake on the trip must not stay in the history as aborted (A11 b). |
| CHK-23 | L168 | "a cancelled checklist is not recorded, and so it is not in the statistics." | TRIP | `cancelRun` exists. |
| CHK-24 | L168 | "Cancelling asks for a confirmation" | TRIP | Same. |
| CHK-25 | L168 | "…and is possible at any moment before the checklist is completed." | TRIP | Same. |
| CHK-16 | L178 | "List past checklists: each element of the list is clickable and shows a read-only representation of the checklist." | TRIP | The test of the build is a comparison between what was recorded and his paper sheet. Without this view the record, and a critical warning in it, cannot be seen. Keep it minimal by reusing M5's rows. |
| CHK-28 | L169 | "We can offer to redo the positive check (the negative one is going to be false…)." | LATER | An offer only. Without it nothing recorded is wrong. GR3 (6 h) is ready in cell-types.md L172. |
| CHK-29 | L169 | "The offer appears after 6 hours by default" | LATER | Same as CHK-28. |
| CHK-30 | L169 | "on every checklist that has a positive check." | LATER | Same as CHK-28. |
| FIELD-20 | L100 | "Steps that happen at or after entering the water are shown as a reminder only." | TRIP | Delivered by M5: Sidewinder rows R47 and R48 are `reminder` rows shown in place (FIELD-55). M7 adds only a test that names FIELD-20 on those rows. |
| FIELD-21 | L100 | "All the pre-entry lists (…) are shown as a reminder too…" | LATER | The Sidewinder has no reminder list (its sheet has L1 only). |
| FIELD-51 | L100 | "A reminder list is text only in the first version…" | LATER | Same as FIELD-21. |
| FIELD-52 | L100 | "It is shown after the checklist is completed" | LATER | Same as FIELD-21. |
| FIELD-53 | L100 | "…and it can be shown at any time from the unit." | LATER | Same as FIELD-21. |
| FIELD-54 | L100 | "A timer is offered with the reminders, as a general tool…" | LATER | Same as FIELD-21. |
| PRE-22b | L223 | "The version is only shown in an "About" or "Info" tab of the checklist." | LATER | It tells the diver nothing about the dive. The text for "no revision printed" is not drafted yet (HANDOFF L199). |
| PRE-23 | L223 | "That tab also names the manufacturer's document and revision the checklist was made from." | LATER | Same as PRE-22b. |

No sentence of REQUIREMENTS.md makes a Sidewinder run wrong without the redo offer, the milestone reminders, or anything about several units.

---

## B. What exists, and what is missing

### The layer: `lib/data/db/local_database.dart`, implemented in `drift_local_database.dart`

- **`startRun`** (L2357). Only `RunStarter` calls it (`lib/data/repositories/run_starter.dart`). A second run in progress raises `RunAlreadyInProgressException` from the unique index.
- **`run(id)`** (L2360) reads one row.
- **`runsOf(unitId)`** (L2364, drift L781) reads every column. Each run comes with its three frozen copies, about 50 KB (HANDOFF L71; D45 (l)). Oldest first.
- **`runInProgress()`** (L2367).
- **Writes of a run in progress**, one transaction each (D34): `saveRunText` L2375, `saveRunDateTime` L2379, `saveStepState` L2382 (any state on any step; nothing refuses a skipped mandatory step), `saveStepTimer` L2386, `saveValue` L2400.
- **`completeRun(runId, {ClosingWarnings? warnings})`** (L2439; drift `_closeWith` L1045–1101, `_close` L1115). It is one transaction: it touches the run, reads `RunAtClosing` (run, answers, values, cells of the unit), calls `warnings` (a throw rolls everything back and is rethrown as it was), inserts the warnings, then hashes. It writes nothing about steps left unanswered and checks nothing about required values.
- **`abortRun(runId, {reason, warnings})`** (L2445). An `ArgumentError` named `reason` is raised before anything is written.
- **`cancelRun`** (L2453; drift L1355) deletes the children first, in one transaction. A closed run is refused.
- **Reads**: `answersOf` L2456, `valuesOf` L2459, `warningsOf` L2462.
- **`verifyRunHash(runId)`** (L2507) returns null when the hash matches, else a `RunHashMismatch`. It raises `StateError` for a run in progress.
- **`changes()`** (L2496). `DataArea.runs` is announced with the unit (database.md, decision 57).
- **Errors**: `ClosedRunException` (L201), `RunAlreadyInProgressException` (L208), `RefusalException`.

### The repositories

- **`RunCloser`** (`lib/data/repositories/run_closer.dart`):
  - `complete` (L64) passes `warningsAtClosing` (L102). A completion whose judgement fails is refused (D36 (2)).
  - `abort` (L79) passes `warningsAtAbort` (L118): when the run cannot be judged, it records one row `notJudgedAtClosing` at level warning. A reason the database refuses raises `AbortReasonRefusedException` (L22) with nothing written.
  - `judgementInputOf` (L146) builds the input of the rules with the cells as they are now (decision 17). `runCellOf` and `newWarningOf` are here too.
- **`RunStarter`** (`run_starter.dart`): `start(...)` freezes the copies and checks `decodeFrozenRun` in the start transaction.
- **`decodeFrozenRun(RunRow)`** (`lib/data/seeding/frozen_copies.dart` L349) gives a `FrozenRun` with `model`, `list`, `cellTypes`, `appTexts`, or raises `FrozenRunException`.
- **`DiverData`** (`lib/startup/application_data.dart` L82) hands out only `units()`, `diverSettings()` and `levelEditor()`. **There is no runs access.** D48 and database.md L289: "milestone M5 decides how its screens reach" `RunStarter` and `RunCloser`.
- **`ShownWarning {warning, mayBeHigher, atLeast}`** (`cell_age_today.dart` L45–63) is the "at least" pairing for cells. It is the pattern to copy for a run.

### The rules

- **`judgeRun(RunJudgementInput)`** (`lib/rules/judge_run.dart` L24) gives `RunJudgement{warnings: List<JudgedWarning>, notJudged: List<NotJudged>}` (`judgement.dart`).
  - A `NotJudged` with `wouldRaise == true` beside a warning on the same place means that warning is "at least" its level (rules.md 2.4.4, the "At least" paragraph).
  - `notJudged` is never recorded. A screen recomputes it from the frozen copies (rules.md 2.3, L160).
- **The rules ignore `notAnswered` and `skipped`.** `answer_rules.dart` L139–140 judges only failed steps.
- **Decision D38 (C)**: "whether a missing mandatory value stops the completion is milestone M7".
- **`hardwareApplies(Decided<Hardware>?, options)`** (`limits.dart` L45) returns `bool?`, where null means undecided.
- The input lacks the run's `unitCellCount`, which the per-cell checks need.

### The format

- **`ChecklistRow`** (`format_model.dart` L874):
  - `kind: Decided<RowKind>` (step, subStep, note, reminder, header, worksheet);
  - `tick: Decided<\Tick>?` (mandatory, optional, none);
  - `values: Decided<List<RowValue>>?`, `fills: List<Fill>`, `hardware`, `field`, `roles`.
- **`RowValue`** (L997): `required: Decided<bool>`, `perCell`, `hardware`, `type`.
- **`Holds.required: Decided<bool>?`** (L1602) is the "required" of a worksheet part.
- **FORMAT.md L550 (D46 (a))**: "A `required` value belongs to its step: it is asked when the step is marked as passed. On an optional step that is skipped or left unanswered, no value is asked."
- checklist-format.md L353 defines "a row with a tick".

### The frame

- `ScreenBar(title, actions, back)`.
- `ReadingViewModel` / `RowReadingViewModel` (`lib/ui/common/reading_view_model.dart`).
- `runWrite` and `WriteOutcome` (`write_outcome.dart`). Task K adds the time limit (D58 (d)).
- `NoticeBox`, `DraftNotice` (TX8), `levelStyle` and `WarningLevelColours` (`lib/theme/warning_level_colours.dart`).
- `inLanguage` (`localized_text.dart`), `decimal_mark.dart`.
- Routes: one route file per area, merged in `app_navigation.dart` (`screens` L44); route arguments in `route_arguments.dart`.
- Screen cases: `test/ui/screen_cases/*.dart`, listed in `test/ui/screens_test.dart` `_cases`. They run in 4 themes and at 200% in 5 languages.
- Existing texts: `warningAtLeastLine`, `warningLine`, `homeDraftNotice`, `refusalRunInProgress` (`app_en.arb` L312).

### What is missing, all code, no schema change

1. **A completion check.** It does not exist anywhere. Nothing in `lib/` outside `lib/data/format` reads `required`.
2. **Optional steps written as skipped inside the closing transaction.** This needs a parameter on `completeRun`, an interface change.
3. **A refusal of completion** when something is missing. This fits in today's `warnings` callback, which throws before anything is written.
4. **A light read for the history list**, for example `runSummariesOf(unitId)` returning id, status, date, time, origin, definitionId, definitionKey, and the count of recorded warnings per level from a grouped query. Not `runsOf`.
5. **A runs access for screens in `DiverData`**, and a repository for closing and history.
6. **A run-level "shown warnings" pairing**: a warning plus its `wouldRaise` entries, by place and `what`.
7. **Texts** (list in O15). `notJudgedAtClosing` has no text yet (HANDOFF L139).

Schema version 3 is not needed by any of these.

---

## C. Work items

**W1. Completion check, pure** (TRIP)
- Behind it: FIELD-30, FIELD-31, FIELD-36, FIELD-12, FIELD-46; D46 (a) and FORMAT.md L550; D38 (C); P12 (plan L236).
- New file `lib/rules/completion.dart`:
  - `CompletionCheck checkCompletion(RunJudgementInput input, {required int cellCount})` returns:
    - `blockers`: `{stepKey, valueKey?, position?, kind}`, with kind one of `mandatoryUnanswered`, `mandatorySkipped`, `requiredValueMissing`, `requiredPartMissing`, `openTickUnanswered`;
    - `skippedAtCompletion`: the step keys of optional ticks left unanswered;
    - `failed` and `skipped`: the answers in those states.
  - Plus `bool valuePresent(RowValue, RunValue?)`. A number counts when `number != null`; half-typed text is missing (rules.md 2.2, L127). Text, choice, and hours-and-minutes follow M5's storage (N4).
- Rules of the check:
  - Rows with a tick (step, or subStep with tick ≠ none) whose hardware applies; `null` counts as applies (O3).
  - Mandatory: must be passed or failed.
  - Optional and unanswered: goes to `skippedAtCompletion`.
  - Values are required only on a **passed** step (O1): each required value; per cell, each position 1..cellCount (the position comes from the cell in `cells`); each `fills` column whose part is filled by the diver with `Holds.required` true or undecided.
  - Header `other` with a required value: always required (O2).
  - Reminder, note, worksheet rows, and `filled by the application` values: never.
- Tests: `test/completion/completion_check_test.dart`. A table where each row names its ID, on invented files and on the shipped `assets/checklists/sidewinder.json` of tomorrow:
  - R46 unanswered → skipped, no blocker;
  - R15 passed without V10 → blocker; R15 skipped → none;
  - R11 passed with C1 missing at position 3 → blocker;
  - R47 and R48 never counted;
  - "9." counts as missing.
- Faults worth planting: an optional unanswered step counted as a blocker; position 3 forgotten; a value required on a failed or skipped step; reminder rows counted; worksheet columns ignored.
- The lint of gate 2 applies: no numeric literals.
- Risks: disagreeing with M5 on which rows apply and when a value is present. One function decides both, and M5 imports it.

**W2. Closing transaction** (TRIP)
- Behind it: FIELD-36, FIELD-46, FIELD-30, FIELD-31; D36; R5.24.
- `local_database.dart`: `completeRun(int runId, {ClosingWarnings? warnings, ClosingSkips? skipped})`, where `typedef ClosingSkips = List<String> Function(RunAtClosing)`.
- `drift_local_database.dart` `_closeWith`, for a completion only, in this order: touch → read `RunAtClosing` → call `skipped` (a throw rolls back) → write `skipped` on those answers (insert the row if there is none; refuse with `ArgumentError` a key whose state is not `notAnswered`) → read `RunAtClosing` again → `warnings` → hash. So what was judged is what was hashed.
- `abortRun` is unchanged: unanswered steps stay `not_answered` (O4).
- `RunCloser.complete`: decode, then `checkCompletion`. Blockers raise `CompletionRefusedException(runId, blockers)` (new, in `run_closer.dart`) with nothing written. Otherwise it returns `skippedAtCompletion`.
- Tests:
  - `test/data/repositories/run_closer_test.dart`: refused with blockers, nothing written, the run still in progress and `last_changed_at` unchanged; completed with R46 recorded `skipped` and the hash verified after reopening; a fault after the skip writes rolls everything back.
  - `test/data/db/...`: the layer's `skipped` callback.
  - `test/data/immutability_test.dart`: its pinned list of interface methods (it changes with the signature).
  - The kept files are unchanged: `migration_test` still passes.
- Risks: abort must never call the completion check (CHK-33); a test aborts a run that has blockers.

**W3. Repositories and the screen seam** (TRIP)
- New `lib/data/repositories/run_closing.dart`, interface `RunClosing`:
  - `summary(runId)` → `ClosingSummary`: list title and unit name; `blockers` with row number and text keys; `shown` warnings (from W5); not-judged entries; failed and skipped steps (P12: the skipped include optional steps left unanswered); `hasCritical`; and `judgementFailed`, for when completion will be refused under D36.
  - `complete(runId)`, `abort(runId, {reason})`, `cancel(runId)` return typed outcomes: `Completed`, `Refused(blockers)`, `ReasonRefused`, `AlreadyClosed(status)`, `Gone`, `Failed`.
  - `changes()`.
- New `lib/data/repositories/run_history.dart`, `RunHistory`: `runsOf(unitId)` (W6) and `record(runId)` (W7).
- `lib/startup/application_data.dart`: `Future<RunClosing> runClosing()` and `Future<RunHistory> runHistory()` on `DiverData`; `OpenedData` wires them.
- The wall (`screens_reach_the_repositories_test.dart`) must pass: `RunCloser` and the database stay private fields (D48 (a)).
- Tests: `test/data/repositories/run_closing_test.dart` and `run_history_test.dart`, on a real database.

**W4. Closing screens** (TRIP)
- New folder `lib/ui/run_closing/`:
  - `complete_button.dart`: `CompleteButton(runId)`, the last element of M5's list (R3.9);
  - `run_closing_menu.dart`: `RunClosingMenu(runId)`, the actions of the run bar (TX14 abort, plus cancel);
  - `confirmation_screen.dart` and its view model;
  - `abort_dialog.dart`, `cancel_dialog.dart`;
  - `completed_screen.dart`.
- New `lib/navigation/routes/run_closing_routes.dart`: `/run/confirm` (`RunRoute`, from M5) and `/run/completed` (`RunRoute`).
- Before the confirmation opens and before an abort, call M6's "stop the running timers and record the time held" (O8).
- Gate test `test/completion/outcomes_test.dart`, which names CHK-10, CHK-11, CHK-12, CHK-13, FIELD-07, CHK-22 to CHK-25, CHK-33 to CHK-35, CHK-39:
  - completed: two touches, then TX5 and TX6;
  - aborted, from the bar and from the confirmation (Q23), with and without a reason, and a refused reason followed by the abort without it; no closing lines;
  - cancelled: confirmation, then the run is gone and not in the history;
  - critical variant: "Aborted / Do not dive" first and prominent, and the "says so" line;
  - blockers: no completion, each blocker listed and tappable;
  - back, a tap outside and the keyboard's done key complete nothing (R4.5, R5.23);
  - a double tap completes once (P10).
- Screen cases: `test/ui/screen_cases/run_closing_cases.dart`, at 7:1 (O12).
- Faults worth planting: one touch completes; abort placed second when critical; closing lines after an abort; abort stopped by a reason.

**W5. Run warnings presenter** (TRIP; shared with M5)
- New `lib/data/repositories/run_warnings.dart`: `List<ShownRunWarning> shownWarnings(RunJudgement)` pairs each warning with the `NotJudged{wouldRaise:true}` entries of the same place and key; `cannotJudge` and `notDecided` are listed apart, as `cell_age_today.dart` does for cells.
- Behind it: rules.md 2.4.4 "At least"; HANDOFF L132; D37.
- Test: `test/data/repositories/run_warnings_test.dart`, with an open level, an open tick and an open role (the shapes of rules.md 2.4.4).

**W6. History list with the light read** (TRIP)
- Layer: `Future<List<RunSummary>> runSummariesOf(int unitId)`, using `selectOnly` with no JSON column, plus a grouped count of `recorded_warnings` by level.
- `RunHistory.runsOf`: newest first. The title of each list comes from decoding each distinct `definitionId` once.
- Screen `lib/ui/history/history_screen.dart` and its view model; route `/unit/history` (`UnitRoute`) in a new `lib/navigation/routes/history_routes.dart`.
- One row "Past checklists" on `lib/ui/units/unit_screen.dart`. That file is owned by M5 at the time: see D.
- Tests: `test/history/history_list_test.dart`, naming CHK-16 and CHK-36; a layer test that the summary reads no frozen column.

**W7. Read-only record of a closed run** (TRIP)
- Route `/run/record` (new `RunRecordRoute(runId)`).
- `RunHistory.record(runId)` reads the `RunRow`, `decodeFrozenRun`, answers, values, `warningsOf`, `verifyRunHash`, and recomputes `judgeRun` through `judgementInputOf`. The recomputation is used only to mark "at least" and to list what could not be judged. **The recorded rows are what is shown**; a recomputed warning absent from the record is not shown.
- When the frozen copies do not decode: show the status, date, abort reason and the recorded rows from `warningsOf` raw, plus "This record cannot be fully read" (text to draft).
- Screen `lib/ui/history/record_screen.dart`, built from M5's rows in read-only mode (N2) and M6's worksheet in read-only mode.
- Gate test `test/history/no_change_test.dart` (CHK-14, CHK-37):
  - on a completed and an aborted record, no enabled tick box, no editable field, and no button other than navigation;
  - a source test that `lib/ui/history/**` names no write (`save*`, `complete`, `abort`, `cancel`, `startRun`).
- Fault worth planting: leave `readOnly` off on one row.

**W8. Hash checked on open** (TRIP; inside W7)
- Behind it: plan "Technical choices", D28.
- A mismatch shows a notice in the warning style, "This record does not match its fingerprint: it was changed outside the application" (draft). The rest is still shown.
- Test: change a value behind the layer with a raw connection; the notice appears.

**W9. One at a time** (TRIP; the code is in M5's start flow)
- CHK-09, CHK-21. Test `test/completion/one_at_a_time_test.dart`: with a run in progress, the start offers to open it, and the screen names complete, abort or cancel.

**W10. LATER**
- The redo offer: CHK-28 to CHK-30, GR3, P27 setting, P29 counted from `lastChangedAt`.
- Reminder lists and the general timer: FIELD-21, FIELD-51 to FIELD-54.
- The About tab: PRE-22b, PRE-23.
- Past and scanned sheets: CHK-47 to CHK-49.
- `integration_test/outcomes_test.dart`: do the trip part now (one completed, one aborted, one cancelled, on Genymotion before the build).

---

## D. Proposed cut into tasks

**Stubs on `main` before launch.** The main session commits three signature-only files: `lib/ui/run_closing/complete_button.dart`, `lib/ui/run_closing/run_closing_menu.dart` and `lib/data/repositories/run_warnings.dart`. M5 places and uses them; T1 fills them. M5 never edits them.

**T1, "closing", from Tuesday, in parallel with M5 and M6.**
- Content: W1, W2, W3 (`RunClosing` only), W4, W5. One worktree; two implementers one after the other (core first, then UI) if time allows.
- Files:
  - `lib/rules/completion.dart`;
  - `lib/data/db/local_database.dart` and `drift_local_database.dart` (T1 owns the closing methods; M5 asks);
  - `lib/data/repositories/run_closer.dart`, `run_closing.dart`, `run_warnings.dart`;
  - `lib/startup/application_data.dart` (adds `runClosing()`);
  - `lib/ui/run_closing/**`, `lib/navigation/routes/run_closing_routes.dart`;
  - one line in `app_navigation.dart` and in `test/ui/screens_test.dart`;
  - the five `.arb` files under the prefix `closing`;
  - docs: `rules.md` (new section "Completion") and `database.md` ("Closing a run" plus the pinned methods).
- Tests: `test/completion/**`, `test/data/repositories/run_closer_test.dart` and the new tests, `test/ui/screen_cases/run_closing_cases.dart`, `test/data/immutability_test.dart`.
- Needs `RunRoute` from M5. If M5 has not merged, T1 adds `RunRoute(runId)` to `route_arguments.dart` and M5 takes it. The main session puts that class in the stubs.

**T2, "history", after M5 is merged** (Thursday). If M6's worksheet widget is not merged, the record shows the worksheet values as plain rows.
- Content: W6, W7, W8, W9 test.
- Files:
  - `runSummariesOf` in the layer (after T1 is merged: same files);
  - `lib/data/repositories/run_history.dart`; `application_data.dart` (adds `runHistory()`);
  - `lib/ui/history/**`, `lib/navigation/routes/history_routes.dart`; `route_arguments.dart` (adds `RunRecordRoute`);
  - one row in `lib/ui/units/unit_screen.dart`;
  - the `.arb` files under the prefix `history`.
- Tests: `test/history/**`, `test/completion/one_at_a_time_test.dart`, `screen_cases/history_cases.dart`.

**Merge order.** T1, then M5 (it merges `main` and resolves `.arb`, `app_navigation.dart`, `application_data.dart` and `screens_test.dart`, all of which are additions), then T2. M6 is independent apart from the timer hook (O8). Integration test and device pass on Friday; build on Saturday.

**Needs from M5:**
- N1. The run screen route and `RunRoute(runId, {String? focusStepKey})`. The run screen places `CompleteButton` at the end of the list and `RunClosingMenu` in the bar, and clears the keep-screen-on flag when the run ends (R6.2).
- N2. Row widgets with a `readOnly` mode, fed by a model that a live run and a closed run can both give (rows, states, values with unit and decimal mark, time held never written as 0 when no timer ran: HANDOFF L133).
- N3. In-place warnings through `run_warnings.dart`.
- N4. One convention per value type for what is stored (number, text, choice, hours and minutes) and when a value is present; M5 imports `valuePresent` from `completion.dart`.
- N5. The start flow on `RunAlreadyInProgressException`: open the run in progress.
- N6. A per-cell value at a position with no cell. Recommend: no run starts on a unit with an empty position (otherwise FIELD-30 blocks completion for ever).

**Needs from M6:**
- A call that stops every running timer of a run and saves `held` through `saveStepTimer`. Never computed by the layer.
- A read-only worksheet widget.

**Needs from the content agent:**
- Tomorrow's Sidewinder sheet and its generated `sidewinder.json` on `main` (T1's tests on the shipped file need them).
- R24 `V17` unit "? (Q9)" while Q9 (a) is answered. This affects M5's field, not completion.
- The texts of O15 for the sheet afterwards.

---

## E. The screens

The run flow screens (confirmation, abort, cancel, completed) use the run screen's sizes: 64 dp controls (R1.2), contrast at 7:1 (R2.2, P14), back handled with `PopScope` (R8.15), and every state shown by icon and word, not colour alone (R2.4, R2.5).

**1. `CompleteButton`**, the end of M5's list.
- Full width, at least 120 dp high (R1.3, P15). TX4 is written on it (Q19, Q24). It is the one prominent button of the run screen (R3.9) and is not a row (R5.21).
- First touch: stop the timers (O8), then push `/run/confirm`.
- At least 24 dp, or a separate row, away from any abort control (R1.5).

**2. Final confirmation `/run/confirm`.**
- States:
  - loading;
  - ready;
  - read failed, with "Try again";
  - run gone (cancelled elsewhere): back to home;
  - run already closed: open `/run/record`;
  - judgement failed (D36): "This checklist cannot be completed: it could not be judged", with the abort offered.
- Content, top to bottom (R4.2, R4.3, P12, R3.22):
  - list title and unit;
  - when critical: a red band with the critical icon and word, "This checklist has a critical warning" (draft; R4.7);
  - **What is missing** (blockers), each with the step number and text, tappable back to the row (`focusStepKey`; R5.20). While blockers exist the big button is replaced by the sentence "It cannot be completed until these are answered" (FIELD-30, FIELD-31). Abort stays offered.
  - **Warnings**: each with level word, icon and colour, value, limit and unit (R3.20, R2.6); "at least" rows as `warningAtLeastLine`; not-judged entries in neutral boxes;
  - **Failed steps**;
  - **Skipped steps**, including optional ones left unanswered;
  - the line "Once completed, it can no longer be changed" (R5.23).
- Buttons, normal: the big button (TX4; second touch completes, Q24, P11), then, on a separate full-width row at least 24 dp away, "Aborted / Do not dive" (TX7), which opens the abort dialog (Q23).
- Buttons, critical: TX7 first and prominent; the big button second, not primary (R4.6, FIELD-07, CHK-13).
- Back and the system gesture return to the list with nothing recorded (R4.5, R4.8).
- While closing: "Saving…", every control disabled (P10).

**3. Abort dialog** (from the bar's TX14 and from TX7).
- Texts: TX15 title, TX16 line, TX17 reason field (optional), then TX18 and TX19 on separate rows (R1.5, R4.4).
- A tap outside and the done key do nothing (R4.5 by analogy).
- `ReasonRefused`: an inline message plus "Abort without the reason" (HANDOFF L67).
- After the abort: back to the screen of the unit. No closing lines (CHK-39). The record shows TX7.
- Q26 is open: build one dialog for both entries; if he says no, only texts change.

**4. Cancel dialog** (bar menu).
- "Cancel this checklist?", "It is deleted and is not recorded.", buttons "Cancel the checklist" and "Back to the checklist". All drafts.
- Then home. Nothing remains.

**5. Completed `/run/completed`.**
- TX5 and TX6, large, in the normal text colour, then "Done" back to the unit.
- Back never returns to the run. This is the explicit end (R5.22).
- Shown only after a completion of an `app` run.

**6. History `/unit/history`.**
- States: loading; empty ("No checklist recorded on this unit."); read failed; unit gone.
- Rows, newest first, each a full-width target (R1.1):
  - date YYYY-MM-DD and time;
  - list title;
  - outcome word: "Completed", TX7 (Q6 b), or "In progress", which opens M5's run;
  - warnings: the critical icon and word only when a critical row is recorded; otherwise "n warnings recorded" with no level (O7);
  - the draft notice TX8 on a unit not validated (Q7 d).
- Reads again on `DataArea.runs`.

**7. Record `/run/record`.**
- States: loading; ready; read failed; copies unreadable (fallback in W7); gone.
- Head: outcome (TX7 when aborted, Q22 a), abort reason, date and time, diver, location, buddy, draft notice (Q22 b), and the hash notice (W8).
- Row by kind, numbered as on the run (R5.15):
  - **header**: label and value, or "Not filled" (R7.8 decides one look);
  - **step with tick**: its state as icon plus word, "Passed", "Failed", "Skipped" or "Not answered". A tick mark, never a cross for passed (R5.16, R5.24, R2.4);
  - **step with value**: the value with its unit and the decimal mark of the language (R5.1, R3.13, R5.10);
  - **value per cell**: one line per position, with the position as frozen in the value;
  - **note**: text;
  - **reminder row** (R47, R48): text, no tick (FIELD-55);
  - **worksheet**: M6's table, read-only, linearity cut to 2 decimals;
  - **timed step**: the duration and the time held, or nothing when no timer ran (HANDOFF L133).
- Warnings in place under their row (R3.19 to R3.21). A run-level row `notJudgedAtClosing` is a box at the top at the warning level with "This checklist could not be judged when it was aborted" (draft; HANDOFF L139).

---

## F. Open points for the main session

- **O1. A failed step does not ask for its required value.** Extend D46 (a): a value is asked only on a passed step. A failed mandatory step already records a critical warning (GR9). Requiring a number would push the diver to type an invented one; line 190 says "A false value is worse than an empty field". Write it in FORMAT.md L550.
- **O2. A required value of a header `other` row is required unconditionally.** None on the Sidewinder (R4 to R6 are optional).
- **O3. Undecided tick, `required`, hardware or part `required`: block.** Use the D37 logic in the blocking direction: completion is refused when any answer would refuse it. An undecided hardware counts as applying, consistent with M5's display. None in tomorrow's Sidewinder or cell-types sheets.
- **O4. On abort, unanswered steps stay `not_answered`.** FIELD-36 speaks of completion only, and R5.24 asks that a record be stored as it is.
- **O5. The critical variant appears iff a warning to be recorded is critical.** An "at least" warning below critical shows "or higher" in place but does not reorder the buttons.
- **O6. Going back from the confirmation without an outcome is allowed.** R4.8 and R4.5 answer it. Questions-for-arnaud.md L315 needs no question; record it as decided.
- **O7. The list shows a level only when it is critical.** Nothing is above critical, so an "at least critical" row cannot mislead. Showing any other level would need the recomputation for every run.
- **O8. Running timers at the big button and at abort are stopped, and their time held is recorded.** This is M6's call, invoked by T1. Without it, a negative check stopped at 30 s with its tick passed records no time held and no critical warning (FIELD-58; D39 (1)).
- **O9. A closing write that times out** (task K, D58 (d)): read the run again and show its real status. A second touch that meets `ClosedRunException` opens the record.
- **O10. Every trip run has origin `app`.** The lines are shown after its completion whatever its date. The distinction of questions-for-arnaud.md L311 stays filed for M9.
- **O11. Gate path collision.** `gates.md` L30 names `test/reminders/`, which already holds the cell-reminder tests. Rename the gate's folder (for example `test/reminder_lists/`) when the reminder lists are built.
- **O12. Contrast at 7:1 for the confirmation, abort, cancel and completed screens**, as on the run screen: they are touched at the water.
- **O13. CHK-10's test** quotes L171 and Arnaud's "Yes." to Q24 (app-texts.md L341), and says that W8 is open.
- **O14. Do not add M7 to `tools/gates-done.txt` after the trip build.** The LATER rows are unproven by design.
- **O15. Texts to draft**, kind (a), "Draft, not validated by Arnaud": the "has a critical warning" sentence and the headings of the confirmation lists (questions-for-arnaud.md L316); the blockers sentence; cancel title, line and two buttons; "Done"; history title, empty state, outcome words; "Past checklists"; "could not be judged" for `notJudgedAtClosing`; the unreadable-record notice; the hash notice; "Abort without the reason". A `content-drafter` puts them on `app-texts.md` afterwards.
- **O16. The light read could also replace `runsOf` in `UnitsRepository.unit()`** (D45 (l)). LATER.
- **O17. Cancel is offered only from the run bar.** P31 asks for "any moment before completion", which the bar covers.

**Questions for Arnaud: none.** W8 and Q26 are already asked. The points of questions-for-arnaud.md L311, L314 and L315 are either decided above (O6) or LATER.

### Critical files for implementation
- /home/arnaud/Code/universal-ccr-checklist/lib/data/repositories/run_closer.dart
- /home/arnaud/Code/universal-ccr-checklist/lib/data/db/drift_local_database.dart (`_closeWith` L1045, `runsOf` L781) and lib/data/db/local_database.dart (L2357–2512)
- /home/arnaud/Code/universal-ccr-checklist/lib/rules/run_input.dart and lib/rules/judgement.dart (new lib/rules/completion.dart beside them)
- /home/arnaud/Code/universal-ccr-checklist/lib/startup/application_data.dart
- /home/arnaud/Code/universal-ccr-checklist/docs/content/app-texts.md (TX4 to TX7, TX14 to TX19, Q24, Q26)
