# The trip build: one plan for M5, M6 and M7 (Monday 2026-12-07 to Saturday 2026-12-12)

I read this on checkout `review-m4w2-d` at `0cc8de6`. Where the maps disagree with each other or with the code, I checked the code. What I checked is marked "(checked)" with its location.

## 1. The trip build in ten lines

1. From home (the default unit) or from the screen of a unit, Arnaud starts "Sidewinder" in one touch. Name, date and time are pre-filled, and the date and time can be edited. A run in progress reopens where it was left, after a kill too.
2. Every row kind of the Sidewinder is shown in one scrolling list:
   - headers, with depth by the setting and pressure in bar;
   - steps with a tick: one touch for passed, a second control for failed or skipped (skip only on a step known to be optional);
   - typed values, and the battery value;
   - the cell ages at the run date;
   - notes and child notes;
   - reminders R47 and R48 with no tick;
   - free notes at the end.
3. Warnings show in place: the three levels as word, icon and colour; "at least"; "not judged"; "not decided yet (Qn)". The screen stays on. Targets are 64 dp and text contrast is 7:1.
4. The timers of R35 (60 s maximum, no keep going), R37 (3 min default, keep going) and R46 (5 min, optional) run and record the time held. At the end the phone shows the timer, vibrates and sounds, also in the background, when the exact-alarm permission is granted. When it is not granted, a line says so.
5. The W1 worksheet appears at R11 (C1 typed, C2 computed) and at R42 (C3 typed, C4 = linearity cut to 2 decimals, critical below 75 %). TX10 and TX11 are shown under it.
6. Completing takes two touches (Q24). Completion is refused while a mandatory step or a required value is missing. Optional steps left unanswered are recorded as skipped. With a critical warning, "Aborted / Do not dive" comes first. After a completion only, the two closing lines are shown.
7. Abort (two confirmations, optional reason) and cancel (one confirmation, nothing recorded) are possible at any time.
8. History: a list of past checklists per unit, and a read-only record.
9. What it does not do yet:
   - sub-steps;
   - hours-and-minutes fields (R22 V15, optional): replaced by the line "Cannot be typed in this version";
   - cells created for a past-dated run;
   - the offer to redo the positive check;
   - reminder lists;
   - the About tab;
   - timer-end settings;
   - typed or scanned past sheets.
10. What it shows as draft or not decided:
    - TX8 on the unit card, on the unit screen and on past checklists (not at the top of a running list, Q7 b);
    - every new text is a draft in the five `.arb` files;
    - V17 shows "Unit not decided yet (Q9)";
    - the WP2 cells show "—", with one line saying its display is not decided (cell-types Q3);
    - LV8 shows "not judged" for a solid state cell.

## 2. Where the maps disagree, and who is right

| # | Point | Verdict |
|---|---|---|
| 1 | Ownership of `lib/data/db/*`: M5 R-A (snapshot read, change area) and M7 T1 (closing) both claim it in parallel. | Both would edit the same two files. One task **L** owns the layer for the whole week (wave 1). |
| 2 | `lib/startup/application_data.dart`: M5 adds `runs()`, M7 adds `runClosing()` and `runHistory()`. | It is wave 4 task J's file until J merges (wave-4-map.md:380, checked). One `DiverData.runs()`, written by task R, after J. |
| 3 | Position with no cell: M5 allows the start after a dialog; M7 N6 refuses the start. | **M7 is right.** `addCell` and `changeCell` are refused while a run is in progress (`drift_local_database.dart:1909-1921`, checked), so the diver could not fix it without cancelling. A required C1 at that position would block completion for ever (FIELD-30). A reading saved with no cell gives `noCell`, and LV3 to LV6 are then silent (inventory B2). Refuse the start, and refuse a date change, unless each position 1..`unitCellCount` has exactly one cell at the run date. The refusal says why and opens the unit. |
| 4 | Keep the screen on: M5 uses a `MainActivity` channel; M6 calls it `wakelock_plus`. | Neither package is in `pubspec.yaml` (checked). Use the channel and `FLAG_KEEP_SCREEN_ON`: no permission and no new lock entry. |
| 5 | Manifest. | `tools/check.sh:64-65` pins exactly one `uses-permission`, `RECEIVE_BOOT_COMPLETED` (checked). M6's `SCHEDULE_EXACT_ALARM` therefore needs those check lines changed in the same task, with the reason. |
| 6 | Half-typed number: M5 stores the raw text with number null; the doc of `typed_decimal_parser.dart:29-33` says "saves nothing, and keeps the last stored value". | **M5 is right.** With "13,5" erased to "13,", the parser rule keeps 13.5 in storage while the screen shows "13,", so what is judged differs from what is shown. database.md decision 4 (`:433`, checked) reserves the text column for exactly this. Correct the parser doc. |
| 7 | Size of the worksheet oracle: M6 says 18 rows, HANDOFF says 27. | `scans-reference-readings.json` holds 6 scans × 3 `worksheet` rows = **18** (checked). The 27 of HANDOFF L110 and L148 is not counted from that file. The gate test uses the 18, plus the invented edge rows. |
| 8 | The M7 gate cites `test/reminders/`. | That folder already holds the cell-reminder tests (checked). The gate tool works by requirement identifier, so this has no effect on the trip. Rename the folder when the reminder lists are built (M7 O11). |
| 9 | Seams: M5 proposes `RunRowAddons` (timer, worksheet, bar, end); M6 proposes `RunRowContext` with parts; M7 proposes concrete stubs. | Merged in section 4. Concrete stubs for closing (it is in every build). One slot interface for the M6 parts only (they can be cut). |
| 10 | Schema version 3. | **Not needed.** All three maps agree, and database.md:412 (checked) says "M7, nothing". Version 3 would only be needed to relax the triggers for a past run with 4 cells on a unit brought back to 3, which is cut. `schemaVersion => 2` (`app_database.dart:61`). |
| 11 | Inventory: "readings saved with no cell". | Closed by verdict 3. |

## 3. The waves

Abbreviations: "arb" means the five `.arb` files; "sc" means `test/ui/screens_test.dart` and `test/ui/screen_cases/`.

**Running beside the plan:** J now and K after it, both M4 (`decisions.md` D59). J owns, until it merges:
- `lib/startup/*` and `lib/app.dart`;
- `lib/navigation/app_navigation.dart`;
- `lib/platform/notifications/*`;
- arb;
- `test/support/app_fixtures.dart`;
- the wall files (`wall.dart`, `screens_reach_the_repositories_fixtures.dart`, `screens_reach_the_repositories_test.dart`);
- `docs/step-7/database.md`.

K owns `lib/ui/units/unit_screen.dart` (and `unit_view_model.dart`), `lib/ui/settings/*`, arb, and `units_cases.dart` / `settings_cases.dart`.

The content: the sw3 Sidewinder sheet with its tests is on main on Tuesday morning.

### Wave 0: the seams (main session, Monday night, about 1 h, committed before wave 2)

See section 4. The wave 1 tasks do not need it.

### Wave 1: Monday night, startable now on `0cc8de6` beside J

None of these touches a J or K file.

**L, layer and completion** (M7 W1, W2, W6 layer half; M5 C.1 layer items)
- Files:
  - `lib/rules/completion.dart`;
  - `lib/data/db/{local_database,drift_local_database}.dart`;
  - `lib/data/repositories/run_closer.dart`;
  - `test/completion/completion_check_test.dart`;
  - `test/data/repositories/run_closer_test.dart`, `test/data/db/*` (new tests), `test/data/immutability_test.dart`;
  - `docs/step-7/rules.md`, section "Completion", and fix the stale §8.
- What it builds:
  - `checkCompletion` and `valuePresent`. Completion and display use one function to decide which rows apply (hardware) and when a value is present.
  - `completeRun(..., {ClosingSkips? skipped})`, in the order of M7 W2: touch, read, skips, re-read, warnings, hash.
  - `CompletionRefusedException`.
  - `runSnapshot(runId)`: a `RunAtClosing` in one read transaction (M5 C.1).
  - `DataArea.runContent` for field saves; `runs` is kept for start and close (enum at `local_database.dart:965`, not stored).
  - `runSummariesOf(unitId)`: no JSON column, plus warning counts per level.
- Its database.md text goes into its report. The main session writes it into database.md after J merges.
- Tests name FIELD-30, FIELD-31, FIELD-36, FIELD-12, FIELD-46. On the shipped Sidewinder file: the new test is added once sw3 is on main; until then, invented files.
- Lenses: correctness of the closing transaction and its rollback; the rules against D46 (a) and FORMAT.md L550. Domain-checker on the blocker table.

**T, timer model, pure** (M6 W-C)
- Files: `lib/ui/run/timers/timer_model.dart`, `test/timers/**`.
- Its input is its own record of `startedAt` and `held`. It does not import `AnswerRow`, because of the wall.
- Carries the gate test `test/timers/` (minimum, maximum that stops, keep going, GR1 invented and GR2). Names FIELD-09, FIELD-41, FIELD-45, FIELD-11, FIELD-10.
- Lenses: exactness (remaining time rounded up, held = duration exactly at the automatic end, never 0); the rules (`durations.dart`).

**W, worksheet table, pure** (M6 W-E)
- Files: `lib/rules/worksheet_table.dart`, `test/worksheet/confirmed_readings_test.dart`.
- Carries the gate test, with the oracle written apart. It never reads `computed_linearity_pct`.
- Names LIN-07, LIN-19, PRE-35.
- Lenses: arithmetic and cut; pairing by cell id. Domain-checker.

**P0, alarm probe** (M6 W-A step 1)
- A throwaway branch on Genymotion Android 16. Nothing is merged.
- What it tries:
  - `exactAllowWhileIdle` with `SCHEDULE_EXACT_ALARM` granted through appops, and refused;
  - a locked screen;
  - `am kill` from the background (not `force-stop`);
  - a channel with alarm usage.
- It answers risk 5.2 by Tuesday noon.

### Wave 2: Tuesday (after J is merged and sw3 is on main)

**R, runs repository** (M5 C.1 repository; M7 W3, W5, W6 repository half, W7 read)
- Needs L and J merged.
- Files:
  - `lib/data/repositories/{runs_repository (implementation),run_view,run_warnings,diver_refusal}.dart`;
  - `lib/startup/application_data.dart` (`runs()`);
  - the three wall files;
  - `test/data/repositories/runs_repository_test.dart`, `run_warnings_test.dart`.
- What it builds:
  - start, applying the cell-position refusal of section 2 verdict 3;
  - `inProgress`, `startableLists`;
  - `run(runId)` returning a `RunView` with the live `judgeRun` from `runSnapshot`, and a `FrozenRun` cache per run;
  - the saves;
  - the date change, refused when the positions would change;
  - `saveTimer`;
  - complete, abort and cancel as typed outcomes;
  - `summaries` and `record` (with `verifyRunHash`).
- Tests name CHK-04, CHK-05, CHK-07, CHK-26, CHK-31, FIELD-19, FIELD-32, FIELD-33.
- Lenses: the wall and the data; the judgement (frozen cell types, run date, "at least" pairing). Domain-checker.

**S, run screen** (M5 C.2 and C.4 fallback)
- Needs the seams. Its `app_navigation.dart` line comes after J merges.
- Files:
  - `lib/ui/run/**`, except `timers/**` and `parts/**`;
  - `lib/navigation/routes/run_routes.dart` and the line in `app_navigation.dart`;
  - `lib/widgets/time_field/**`;
  - `lib/platform/screen_awake/**`, `MainActivity.kt`;
  - arb keys `run*`;
  - sc: `run_cases.dart` and the registration;
  - `test/ui/run/**`, `integration_test/save_and_kill_test.dart`.
- It places the stubs `CompleteButton` and `RunClosingMenu`. Its row widgets take `readOnly`.
- Carries the M5 gate:
  - `run_screen_guidelines_test.dart`: 7:1 in four themes, 64 dp;
  - the save-and-kill test.
- Names FIELD-14, 15, 17, 18, 19, 22, 32, 33, 34, 37, 38, 55; CHK-06, 08, 19, 26, 27; PLAT-08, 09, 10.
- Lenses: wet-hands accessibility (uiux R1.2, R1.5, R2.2, R3.18 to R3.21); state and write queue. Domain-checker on what each row shows.

**P, M6 parts** (M6 W-D, W-F, W-G `timer*` and `worksheet*`)
- Needs the seams, T and W merged.
- Files: `lib/ui/run/parts/{timed_step_part,worksheet_part}.dart`, `test/ui/run/parts/**`, arb keys `timer*` and `worksheet*`.
- It reuses S's number field through the seam parameter.
- Names LIN-06, LIN-08, LIN-15, FIELD-42 (in-app).
- Lenses: accessibility (R6.4 to R6.8, R7.1 to R7.8); exactness. Domain-checker on TX10 and TX11.

**A, timer alerts** (M6 W-A, W-B)
- Needs J merged and the result of P0.
- Files:
  - `lib/platform/notifications/*`;
  - `android/app/src/main/AndroidManifest.xml` and `tools/check.sh` (the manifest pin);
  - `lib/ui/common/timer_alerts.dart` (implementation slot), `lib/startup/timer_alerts_wiring.dart`, the `TimerAlerts` parameter of `lib/app.dart`;
  - arb keys `timerAlert*`;
  - `test/platform/notifications/notifications_test.dart`, `test/startup/timer_alerts_wiring_test.dart`, `integration_test/timer_background_test.dart` (the M6 gate).
- Names FIELD-44.
- Lenses: platform (exact mode, UTC, keys); the wall (D55 pattern).

**Merge order:** L, T, W (Monday night or Tuesday), then R, S, P, A.
- arb order: S, P, A.
- sc order: S first.

### Wave 3: Wednesday

**G, the join**
- Needs S, P, A merged.
- Owns the edits of `lib/ui/run/run_screen.dart`, `run_view_model.dart` and `run_routes.dart`. That is the `RunRowParts` choice from `PlainRunRowParts` to `M6RunRowParts`, plus `settleTimers` on open and on resume.
- Adds to sc `run_cases.dart` the timer phases and the worksheet states on the real Sidewinder.
- Lenses: state; accessibility.

**C, closing screens** (M7 W4)
- Needs R merged (or the fake).
- Files: fills the stubs in `lib/ui/run_closing/**`; `lib/navigation/routes/run_closing_routes.dart` (`/run/confirm`, `/run/completed`); arb `closing*`; sc `run_closing_cases.dart`; `test/completion/outcomes_test.dart` (the M7 gate).
- Before the confirmation opens and before an abort, it calls `settleTimers` and stop-all (M6 O5, M7 O8).
- Names CHK-10, 11, 12, 13, 22 to 25, 33 to 35, 39; FIELD-07.
- Lenses: confirmation design (R4.1 to R4.8, P10, P11); correctness of the outcomes. Domain-checker on TX4 to TX7 and TX14 to TX19.

**E, entry points** (M5 C.3; M7 W9)
- Needs K, R, S merged.
- Files:
  - `lib/ui/home/{home_screen,home_view_model}.dart`, `lib/ui/units/{unit_screen,unit_view_model}.dart`;
  - arb `runStart*`;
  - `home_cases.dart` and `units_cases.dart`;
  - `test/ui/home/home_run_test.dart`, `test/ui/units/unit_start_test.dart`, `test/completion/one_at_a_time_test.dart`.
- It adds the "Past checklists" row on the unit screen.
- Names CHK-04, 05, 09, 21, 27.

**H, history** (M7 W6, W7, W8)
- Needs S and R merged.
- Files: `lib/ui/history/**`, `lib/navigation/routes/history_routes.dart`, `RunRecordRoute` in `route_arguments.dart`, arb `history*`, sc `history_cases.dart`, `test/history/**` (including `no_change_test.dart`).
- Names CHK-14, 16, 36, 37; FIELD-20 (on R47 and R48).

**Merge order:** G, C, E, H.
- arb order: C, E, H.
- `route_arguments.dart`: H only, since RunRoute is already in the seams.

### Wave 4: Thursday

- **X:** `integration_test/outcomes_test.dart` (one completed, one aborted, one cancelled).
- One correction round on whatever the waves left.
- Content-drafter: every new `run*`, `timer*`, `worksheet*`, `closing*` and `history*` text onto `docs/content/app-texts.md` as drafts.
- One domain-checker reads a full Sidewinder run on the merged main, against the sheet's reading copy (`sidewinder.view.md`).

### Friday

- Device tests (section 7).
- The release package; read the merged manifest.
- Buffer for cuts.

### Saturday

- Install on his phone (section 7).

## 4. Seams to write first (main session, wave 0, Monday night)

| File | Content | Later filled by |
|---|---|---|
| `lib/data/repositories/runs_repository.dart` | `abstract interface class RunsRepository`, signatures only: `start`, `inProgress`, `startableLists`, `run` (a stream or read plus `changes`), the saves (`saveHeaderText`, `saveDateTime`, `saveState`, `saveNumber(stepKey, valueKey, subject, number, typedText)`, `saveText`, `saveTimer`), `complete`, `abort`, `cancel`, `summaries`, `record`. Sealed outcomes: `Completed`, `Refused(blockers)`, `ReasonRefused`, `AlreadyClosed`, `Gone`, `Failed`, `CellsDifferAtDate`, `AnotherRunInProgress`. | R |
| `lib/data/repositories/run_view.dart` | `RunView`, `RunRowView`, `RunValueView`, `PositionView` (one cell, none or two), `ShownRunWarning` (warning, atLeast, notJudged), `RunSummary`, `RunRecord`. Pure, with no layer import. | R |
| `lib/ui/run/run_row_parts.dart` | `abstract interface class RunRowParts { Widget? timer(RunRowView, RunView, RunRowWrites, {bool readOnly}); Widget? worksheet(RunRowView, RunView, RunRowWrites, NumberFieldBuilder, {bool readOnly}); }`, the `RunRowWrites` interface, and `PlainRunRowParts`, which returns null. | S uses it; P implements it; G switches to it |
| `lib/ui/run/parts/{timed_step_part,worksheet_part}.dart` | Constructors only; they draw nothing. | P |
| `lib/ui/run/timers/timer_model.dart` | Signatures of `timerOf` and `settleTimers`. | T |
| `lib/ui/run_closing/{complete_button,run_closing_menu}.dart` | `CompleteButton(runId)` and `RunClosingMenu(runId)`, drawing nothing. | C |
| `lib/ui/common/timer_alerts.dart` | The interface and `NoTimerAlerts` (M6 W-B). | A |
| `lib/core/time/clock.dart` | `typedef Now = DateTime Function()`. | none |
| `lib/navigation/route_arguments.dart` | `RunRoute(runId, {focusStepKey})`. Not J's file (checked against wave-4-map.md:380). | none |
| `test/support/fake_runs_repository.dart` | An in-memory fake. | S, C, E, H extend it |

Anchors in the `.arb` files are added by each task after J merges, not in wave 0.

## 5. Cut for the trip, and the order of further cuts

**Cut now.** Each cut is said on screen or has nothing to show:

| Requirement | Why the cut tells the diver nothing wrong |
|---|---|
| CHK-32 | The start and the date change are refused, with the reason. |
| FIELD-16 | The Sidewinder has no `subStep` row. A kind that is not built shows "Cannot be shown in this version". |
| CELL-05c | His unit has 3 cells. |
| FIELD-43 | The default (show, vibrate, sound) is on. |
| CHK-28 to CHK-30 | An offer only. |
| FIELD-21, FIELD-51 to FIELD-54 | The Sidewinder has no reminder list. |
| PRE-22b, PRE-23 | They say nothing about the dive. |
| CHK-47 to CHK-49 | Every trip run has origin `app`. |
| FIELD-08 (hardware filter) | Every Sidewinder row has `Hardware: always` (checked). |
| R22 V15 hours and minutes | Optional. The line "Cannot be typed in this version" is shown, and the diver can use the free notes. |
| P7 "next unticked" button | A convenience only. |

**Thursday, if a wave slips:**
1. W8, the hash notice: the record is still shown.
2. The record screen of H: the list stays, and a row opens nothing.
3. A, the background alerts: the timer works in the foreground only, with the screen kept on. The line "The phone will not alert when it is locked or the application is in the background" is always shown.

**Friday:**
4. H entirely: the runs are stored all the same.
5. P's worksheet table: the C.4 fallback of the M5 map, per-cell fields at R11 and R42, with the linearity warning, TX10 and TX11.
6. The timers: the duration in words, "Time the test yourself", no time held recorded. The rules then raise nothing (D39 (1)). Say this on the row.

**Smallest build still worth installing:** S, R, L, C (completion, abort, cancel) and E.
- Without C no second run can ever start: `startRun` throws `RunAlreadyInProgressException`.
- Without E there is no way to start a run.

## 6. Risks, and what decides each early

1. **Schema version 3.** Not needed (section 2, verdict 10). If any task finds otherwise, it stops and the main session decides. No task may change `schema.drift`.
2. **The timer alert in the background.**
   - From Android 14, `SCHEDULE_EXACT_ALARM` is not granted by default.
   - Inexact delivery is useless for 60 s.
   - P0 on Tuesday morning decides whether exact delivery fires under lock and after `am kill`.
   - The channel's sound and importance are fixed once created (O3): decide them before the first install on his phone.
   - Even the foreground alert goes through notifications (`showNow`), so `POST_NOTIFICATIONS` must be granted: tie this to K's permission flow.
   - His phone's maker's battery manager is checked on Saturday.
3. **Size of the closing transaction.**
   - About 50 rows, 3 cells, about 50 KB of copies.
   - Risk: K's write time limit (D58 (d)) fires while the commit lands.
   - Decided by timing a full Sidewinder completion in `run_closer_test.dart` and on Genymotion during X.
   - Rule: after a timeout, re-read the status (M7 O9).
4. **Screens at 200 % in five languages with long lists.**
   - A lazy list checks only what is visible.
   - S adds cases per row kind (each scrolled into view, R8.11), not one case per screen.
   - S measures the time of the run cases on Tuesday. Over budget, split the cases by kind, not by language.
5. **Keystroke cost.**
   - A save at every keystroke wakes the unit view model and re-reads every run with its copies.
   - Decided by L's `runContent` area and R's `FrozenRun` cache.
   - A test counts reads per save.
6. **The device.**
   - His phone model and Android version are unknown (minimum API 34).
   - Signing: a sideloaded test build.
   - Ask him for the model today (not a diving question).
7. **The content arriving late.** If sw3 is not on main by Tuesday noon, R and S test on the current sheet and the tests on the real file move at merge.

## 7. Gates and device tests

**Met by the trip build:**
- M5: everything except CHK-32, FIELD-16, CELL-05c.
- M6: everything except FIELD-43.
- M7:
  - met: FIELD-30, 31, 36, 07, 12, 46, 20; CHK-09, 10, 11, 12, 13, 14, 16, 21 to 25, 33 to 37, 39;
  - left: CHK-28 to 30, 47; FIELD-21, 51 to 54; PRE-22b, PRE-23; the `test/reminders/` item.

None of M5, M6 or M7 goes into `tools/gates-done.txt` before its full gate review after the trip.

**Device tests, Thursday night to Friday, on Genymotion Android 16 with the release-mode package, in this order:**
1. `save_and_kill_test` (M5).
2. `timer_background_test`, permissions granted by adb, plus one manual run with exact alarms refused to see the line (M6).
3. `outcomes_test` (M7).
4. `cell_notification_test`, as an M4 regression.
5. Read the merged release manifest:
   - no `INTERNET`;
   - `RECEIVE_BOOT_COMPLETED`, `SCHEDULE_EXACT_ALARM`, and the plugin's `POST_NOTIFICATIONS` and `VIBRATE`.
6. A full manual Sidewinder run at 200 % font, then cancel.

**Saturday, on his phone:**
- install;
- grant notifications and exact alarms;
- `durable_saving_test` if adb reaches the phone;
- one R35 timer with the screen locked;
- one start then cancel.

## 8. Questions for Arnaud (diving, final)

1. **W9 (a)**, already sent. Sheet: `sidewinder.md` R24 V17 (line 599), REQUIREMENTS.md L37: "the Imperial setting only changes depths to feet and weights to pounds (lb)." Yes or no?
   - Unanswered by Saturday: the field takes a number with "Unit not decided yet (Q9)". It is stored as typed, with no conversion and no judgement.
2. **New, labelled R13 (to be filed).** Sheet: `docs/content/cell-types.md` (CT2) and `sidewinder.md` C1 and C3. "On this trip, will your Sidewinder carry a solid state sensor? Yes or no."
   - If yes: the filed R12, F14 (b) and cell-types Q4 follow, in that order.
   - Unanswered by Saturday: for a solid state cell, a neutral line under C1 and C3 says "Low readings of a solid state sensor are not judged yet (R12)", and LV8 shows "not judged", as today.

Nothing else is needed for the trip. F2, Q26, W8 and W10 are already in his hands or are presentation.

## 9. Points for the main session (decide before the first brief)

1. **Start and date change:** refused unless exactly one cell per position at the run date (section 2, verdict 3). Recommended.
2. **Half-typed number:** number null and the raw text stored, judged as missing. Correct the parser doc. Recommended.
3. **Minus sign** in the millivolt fields: refused (D39 (8)). Depth stored in metres, exact conversion. V17 stored as typed until W9.
4. **One repository** (`RunsRepository`, one `DiverData.runs()`), not M7's two. Recommended.
5. **Seams as in section 4.** Closing comes from concrete stubs. Only the M6 parts go behind `RunRowParts`.
6. **Warning placement:** the widget that draws a value draws every warning placed on that value, cell-age warnings on C1 included. R10 also shows the age at the run date (CHK-19). The duplicate is accepted.
7. **M7 closing rules:**
   - O1: no value asked on a failed step;
   - O3: an undecided item blocks;
   - O4: an abort leaves unanswered steps as `not_answered`;
   - O5: the critical variant only for a critical warning to be recorded;
   - O17: cancel from the bar.
   - Also R6 (decided here): ticking later steps is never blocked.
8. **M6 timer rules:**
   - O1: keep going lives in memory;
   - O3: the channel at high importance with alarm usage, fixed now;
   - O4: notification keys `othersMinimum+100000+ordinal`;
   - O5: a running timer at closing records the elapsed time;
   - O6: run again overwrites.
9. **WP2:** "—" per cell and one line under the table. F19 stays filed, outside the trip batch.
10. **Inventory C1** (the solid state low ends from the KISS chain): do not write it before the trip unless question 2 is "yes".
11. **Docs:** database.md is J's file tonight. L's text is merged by the main session after J.
12. **Build:** sideloaded release-mode build. Ask him for the phone model and Android version today, outside the diving batch.
13. **The task text** says "the application says so on screen" for the draft status. TX8 on home and on the unit screen meets it. The run screen keeps Q7 (b).

### Critical Files for Implementation
- /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m4w2-d/lib/data/db/drift_local_database.dart
- /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m4w2-d/lib/data/repositories/run_closer.dart
- /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m4w2-d/lib/startup/application_data.dart
- /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m4w2-d/lib/rules/durations.dart
- /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m4w2-d/tools/check.sh
