# M6 map: timers and the linearity worksheet (for a Sidewinder test build on 2026-12-12)

Read on the detached checkout `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m4w2-d` (commit 0cc8de6). The Sidewinder sheet is the copy for tomorrow: `/tmp/claude-1000/s/999080772659/scratchpad/sw3/give/sidewinder.md` (called "SW" below, with its line numbers). Every other path is relative to the repository root. `python3 -I tools/gate.py M6` gives 11 requirements, 0 proven.

## A. Requirements of M6

| Id | Sentence (REQUIREMENTS.md) | Mark | Why |
|---|---|---|---|
| FIELD-09 | L91 "the application shows the duration of the test and offers a button to run a timer if the user wants to." | TRIP | R35, R37 and R46 each have a duration (SW L750, L887, L941). |
| FIELD-41 | L91 "Where a duration is a maximum, the possibility to keep going is not offered." | TRIP | R35 is "60 s, maximum, keep going no" (SW L750). If the button were offered, it would go against L219 and PRE-17b. |
| FIELD-42 | L92 "the application shows it, vibrates and plays a sound" | TRIP | Arnaud's answer A9 (a). The timers run on the trip. |
| FIELD-43 | L92 "this behaviour can be modified in the settings" | LATER | With all three on (the default), nothing wrong is said or recorded. The setting goes in `shared_preferences` (D41 (e)). |
| FIELD-44 | L92 "The phone also alerts when the application is in the background or the phone is locked." | TRIP | A9 (b) "must alert". The plan says this matters most for a maximum: the R35 negative check. Without the permission the timer must say so (plan, "Technical choices", Timer alerts). |
| FIELD-45 | L92 "The time a test was really held is recorded." | TRIP | Without it the warnings of FIELD-57 and FIELD-58 (GR10, GR11) are never raised, and the record would be wrong. |
| FIELD-11 | L93 "the step and its timer are kept." | TRIP | R46 is the pre-breathe (SW L936; Q27 answered). |
| LIN-06 | L120 "it cannot be filled in one go." | TRIP | R11 fills C1 and C2 (SW L348); R42 fills C3 and C4 (SW L852). |
| LIN-07 | L121 "shown as a percentage with 2 decimals" | TRIP | This is the result the diver reads. |
| LIN-08 | L122 "presents the result as the linearity of the cell up to 1.0 bar at the surface…" | TRIP | Text TX11 (app-texts.md L95-101). It says what the result does not prove. |
| LIN-15 | L127 "A warning saying that the linearity worksheet assumes a correct calibration…" | TRIP | Text TX10 (app-texts.md L87-93). |

Proven elsewhere, but M6's tests touch them (gates.md L47-49): FIELD-10 (the defaults: R37 uses GR2), LIN-19 (the value is cut), PRE-35 (the linearity is computed where both readings exist). Also FIELD-57 and FIELD-58 (M3 rules, fed by the time held of M6), and PRE-17b, PRE-17c and PRE-18 (the sheet). All are TRIP.

## B. What exists, and what is missing

**The layer** (`lib/data/db/local_database.dart`):
- `saveStepTimer(runId, stepKey, {startedAt, held})` (L2386-2391; implementation `drift_local_database.dart` L872-887). One transaction. It writes `timer_started_at` and `held_ms` and leaves the step state alone. It creates the answer as not answered if there is none, and touches `last_changed_at`. It refuses a closed run (`ClosedRunException`) and an unknown run (`StateError`).
- The columns are in `schema.drift` L309-318. `held_ms` is a whole number of milliseconds with `CHECK >= 0`.
- `AnswerRow.timerStartedAt` and `AnswerRow.held` (L1347-1385).
- `saveValue(runId, stepKey, valueKey, {subject, number, text})` (L2400). It refuses a cell of another unit, or a position beyond `unitCellCount`.
- Every write of a run sends `DataChange({runs}, unitId)` (database.md decision 57).
- **Nothing is missing in the layer and no schema version 3 is needed.** One limit: one timer per answer. A row with two timed roles cannot store two timers (LATER; no shipped sheet has one).

**The rules** (pure functions; they take no clock):
- `resolveDuration(row, role, cellTypes)` (`lib/rules/durations.dart` L144-166) gives one of:
  - `ResolvedDuration`: `number`, `unit`, `kind`, `keepGoing` (`offered`, `notOffered`, `notGiven`, `notDecided`), `generalRule`;
  - `DurationNotDecided`;
  - `NoDuration`.
- `asDuration` (L71-82) and `reachedBy(held)` (L87) work exactly, to the microsecond. A maximum never keeps going (L330-334).
- `judgeRun` (`judge_run.dart` L24) reads `RunAnswer.held` (`run_input.dart`). It gives `timedTestStopped` at GR11 for a positive or negative check and GR10 otherwise (rules.md 2.4.2, R11 rule 6). A missing `held` raises nothing.
- `computePart` and `shownForLimits` (`lib/rules/computed.dart` L82-147 and L159-196) compute the exact fraction and cut once: `ShownNumber`, or `ComputationMissing`, or `ComputationNotDone(zeroDivisor | WaitsFor Q3 …)`.
- The adapter is `judgementInputOf` (`lib/data/repositories/run_closer.dart` L146). How a worksheet value is stored is fixed in rules.md 2.2 L128: `saveValue(run, <the row that fills the column>, <column id>, CellSubject(cellId), number)`. Computed columns are never stored.

**The content for the Sidewinder (tomorrow):**
- R35 negative check: 60 s, maximum, keep going no. Note R36, M1: "(Longer is not necessary and will damage the diaphragm.)".
- R37 positive check: `Duration: default, keep going yes` (SW L887). That gives GR2: 3 min, minimum (cell-types.md L162-170), so "keep going" is offered.
- R46 pre-breathe: optional, 5 min, minimum, keep going yes.
- R42 (the oxygen flush) and R34 have `Duration: none`. **The oxygen flush has no timer; do not add one.**
- W1 uses definition WD1 and `Shows: TX10, TX11` (SW L109-113). The column limits:
  - C1: critical when above 13 mV (SW L116-130);
  - C3: warning when above 60 mV.
- WD1 (cell-types.md L103-147):
  - WP1 and WP3 are filled by the diver and required;
  - WP2 = WP1 / 0.21, and how it is shown is `? (Q3)` (L121), which waits for F19;
  - WP4 = WP3 / WP2, shown with 2 decimals, cut, critical below 75 %.
- GR1 (60 s, maximum, negative check) is used by no Sidewinder row. It needs an invented file in the tests.

**The platform** (`lib/platform/notifications/notifications.dart`):
- `schedule(ScheduledNotification(day, ClockTime))` has minute precision and is inexact (`plugin_notifications.dart` L177: `inexactAllowWhileIdle`).
- It has `show`, `cancel`, `isPermitted` and `askPermission`.
- `NotificationKey.othersMinimum = 2000000000` is kept for timers (L67; D41 (f)). The M4 probe uses `othersMinimum+4242` (`integration_test/cell_notification_test.dart` L79). The cell scheduler cancels only row keys.
- The manifest has `RECEIVE_BOOT_COMPLETED` and the two receivers, and **no `SCHEDULE_EXACT_ALARM`**.
- The plugin 23.0.4 (pub cache) gives:
  - `AndroidScheduleMode.exactAllowWhileIdle` and `alarmClock` (`schedule_mode.dart`);
  - `canScheduleExactNotifications()` and `requestExactAlarmsPermission()` (`platform_flutter_local_notifications.dart` L179, L638);
  - channel `audioAttributesUsage`, `enableVibration`, `category`.
- The plugin's own manifest adds `POST_NOTIFICATIONS` and `VIBRATE` (its README L382).
- `wakelock_plus` 1.8.2 is in the pub cache, but not in pubspec. It is M5's (PLAT-10).

**The frame:**
- `ReadingViewModel` and `RowReadingViewModel`, `WriteOutcome`, `ScreenBar`, `NoticeBox` and `levelWord`.
- `FieldSizes.runScreenTouchTarget` = 64 (`lib/theme/field_sizes.dart` L28).
- `parseTypedDecimal`, `formatDecimal` (cuts, never rounds), `phoneDecimalMark`, `AppDay`.
- The texts `warningLevel*` and `warningAtLeastLine` (app_en.arb L132-158).
- The screen cases in `test/ui/screens_test.dart`: four themes, 200 %, five languages.
- **There is no instant clock** (only `AppDay`), and **no text for timers, for the worksheet, or for `timedTestStopped`** (HANDOFF L135).
- The wall: every file of `lib/` outside data, startup and reminders is a screen. No screen imports `lib/data/seeding` or `lib/platform`, so the timer alerts must follow the D55 pattern: a frame interface implemented by the start-up.

**Wave 4 of M4 owns, until it is merged:** `lib/startup/*`, `lib/app.dart`, `lib/navigation/app_navigation.dart`, `lib/platform/notifications/*` (W8 adds `openSettings` and `active()`), and the five `.arb` files.

## C. Work items

**W-A. The timer alert platform (TRIP).** FIELD-42, FIELD-44.
- Add to `Notifications`:
  - `scheduleAt(NotificationContent, DateTime instantUtc)` → `exact | notExactPermitted | momentPassed`, using `zonedSchedule` with `TZDateTime.from(instant, UTC)` and `exactAllowWhileIdle`;
  - `canScheduleExact()`;
  - `openExactAlarmSettings()`.
- Add a "timer end" channel: high importance, `category alarm`, vibration on, and `AudioAttributesUsage.alarm` (open point O3).
- Add `SCHEDULE_EXACT_ALARM` to the manifest, with a comment; never `USE_EXACT_ALARM` (F6.12).
- Update `FakeNotifications` to record exact schedules.
- Files: `lib/platform/notifications/{notifications,plugin_notifications,fake_notifications}.dart`, `android/app/src/main/AndroidManifest.xml`, `test/platform/notifications/notifications_test.dart`.
- Faults to plant: an inexact mode; scheduling in local time (a test with another time zone); a cancel that misses the key.
- Risks:
  - force-stop cancels alarms. The device test must use `am kill` after going to the background, not `force-stop`.
  - OEM battery managers (F6.39): try it on Arnaud's phone on Saturday.
  - The channel's sound and vibration are fixed for ever once a phone creates the channel (R6.15).

**W-B. The `TimerAlerts` frame interface and its wiring (TRIP).** D55 (a) pattern.
- `lib/ui/common/timer_alerts.dart`:
  - `abstract interface class TimerAlerts { ValueListenable<TimerAlertStatus> status /*notifications permitted, exact permitted*/; Future<void> scheduleEnd(int rowOrdinal, DateTime endUtc, String title, String body); Future<void> cancel(int rowOrdinal); Future<void> cancelAllTimers(); Future<void> showNow(...); Future<void> askNotifications(); Future<void> openExactSettings(); }`
  - `NoTimerAlerts` as the default for the widget tests.
- Key = `othersMinimum + 100000 + rowOrdinal` (O4).
- The implementation goes in `lib/startup/timer_alerts_wiring.dart`. `lib/app.dart` gains an optional `TimerAlerts?` parameter and a `Provider`. The status is read again on resume.
- Tests: `test/startup/timer_alerts_wiring_test.dart`, and the gate test `integration_test/timer_background_test.dart` (start a timer, put the application in the background, find the notification through `active()`; grant the permissions with adb `pm grant … POST_NOTIFICATIONS` and appops `SCHEDULE_EXACT_ALARM`; check that both work in the device probe first).

**W-C. The timer model, pure (TRIP).** FIELD-09, FIELD-41, FIELD-45, FIELD-11; HANDOFF L133 and L136.
- New `lib/ui/run/timers/timer_model.dart`. `timerOf(row, cellTypes, AnswerRow-ish, DateTime now, {bool keptGoing})` gives the phases:
  - `noTimer` (`NoDuration`);
  - `notDecided(question)`;
  - `ready`;
  - `running(remaining)`;
  - `reached(held == duration)`;
  - `keepingGoing(elapsed)`;
  - `stopped(held)`.
- The role it asks: the row's single **decided** role, or `null` when it has none. Never another role (L136).
- The written values:
  - Start: `startedAt = now`, `held = null`.
  - Stop before the end: `held = now - start`, truncated to milliseconds and clamped at ≥ 0.
  - The automatic end: `held = d.asDuration` **exactly**, never the elapsed time.
  - Stop after keeping going: `held = now - start`.
  - Run again: the same as Start.
  - No timer run: never write `held` (it is never 0).
- `settleTimers(list, cellTypes, answers, now)` returns `[(stepKey, held = duration)]` for every timer that has started, has no `held`, and whose end has passed. It also returns the alarms to schedule again for running timers.
- What can go wrong:
  - showing the remaining time rounded down ("0:00" before the end, a tap on Stop, then 59.98 s, then critical). Show the remaining time **rounded up** and the elapsed time **rounded down**.
  - Counting ticks instead of computing from `startedAt` (R6.5).
  - A clock that jumps backwards.
- Tests: `test/timers/` (the gate).
  - A minimum (R46);
  - a maximum that stops (R35: no keep going, `held` = 60 000 ms exactly);
  - keep going (R37 and R46);
  - GR1 (invented) and GR2 (R37);
  - a kill and restore (save at 30 s, rebuild from the stored answer, see 30 s left; after the end, see that it settles);
  - no `held` without a start;
  - the end does not tick the step (P16).
- Faults to plant: rounding the remaining time down; keep going on a maximum; `held` = elapsed at the automatic end; a duration of another role; a 0 written for a timer never run; an end that sets the state to passed.

**W-D. The timed step part (TRIP).**
- `lib/ui/run/timed_step_part.dart`:
  - before: the duration and its kind are always shown (R6.6), with "Start timer" (64 dp, R6.4);
  - running: mm:ss left and a determinate progress bar (R6.6, R8.19); no flashing (R6.7); a live region at the end (R6.8);
  - after: "Keep going" only when `KeepGoing.offered` (R6.10, FIELD-41);
  - the `timedTestStopped` warning is shown in place under the timer (R3.19-R3.21), with "at least" when `wouldRaise` (D37);
  - a line when the alert cannot reach a locked phone, with a button that opens the explanation and then the system screen (plan, Timer alerts; R6.11; R6.12).
- The widget keeps a periodic ticker with an injected `now`. It schedules and cancels through `TimerAlerts`. When exact alarms are refused and the screen is in front, it calls `showNow` at the end.
- Tests: `test/ui/run/timed_step_part_test.dart`, with a fake clock advanced with `pump`.

**W-E. The worksheet table, pure (TRIP).** LIN-06, LIN-07, PRE-35, LIN-19; D21; rules.md R8.
- New `lib/rules/worksheet_table.dart`: `worksheetTable(model, cellTypes, worksheetId, values, cellsByPosition)` gives, for each position and each column, a `Computation`. Cells are paired by **cell id** (R8 rule 1).
- Use `computePart` and `shownForLimits` only, and no numeric literal (the lint).
- Tests: `test/worksheet/confirmed_readings_test.dart` (the gate). The 18 worksheet rows of `docs/step-2/scans-reference-readings.json` (6 scans × 3; HANDOFF says 27: check which) are compared against an oracle written apart: `floor(o2·21·10000/(air·100))/100`.
  - **Never use the column `computed_linearity_pct`**: it is rounded, and 7 of the 18 rows differ from the cut value. For example, 53.2/12.3 is 90.82 cut, where the column says 90.83.
  - Computing from WP2 cut changes 9 rows; for example, 12.1/52.2 gives 90.59 exact and 90.60 that way (O1).
  - Add invented edge rows: 74.996 shows 74.99 (critical); exactly 75.00 raises nothing; 107 % raises nothing (LIN-11); air = 0 gives `zeroDivisor`; a missing input gives an empty cell.
- Faults to plant: rounding; dividing by the WP2 cut; pairing by order; a warning above 100 %.

**W-F. The worksheet part (TRIP).** R7.1 to R7.8.
- `lib/ui/run/worksheet_part.dart`: a table of one row per position, 1 to `unitCellCount` in the order of the dive computer (LIN-09), with the sensor name, and the columns C1 to C4 with their labels and units.
- Only the columns of this row's `fills` take input (R7.6). At R11 that is C1; C2 is computed. At R42, C1 and C2 are read-only and C3 takes input; C4 is the result.
- The numbers are right-aligned (R7.5).
- C4: the `ShownNumber` with the phone's decimal mark and " %". Empty when an input is missing; this must look different from a zero (R7.8).
- The warnings per cell are shown in place (R7.7).
- TX10 goes under the table at both rows. TX11 goes under the table where C4 is shown (Q9 and Q20 of app-texts: blue lines). The texts are taken from the run's frozen copy of the application texts, by `worksheet.shows` and `definition.shows`, without duplicates.
- C2 while Q3 is open: see O2.
- A position with no installed cell: a neutral line, and no field (D44 (f)).
- At 200 %, the table scrolls sideways with the first column locked (R7.3, P14).
- The number fields are M5's shared field, so D21 and D39 (8) are applied once.
- Saves: `saveValue(run, R11 or R42, C1 or C3, CellSubject(cellId), number, text)`, while typing (D34).
- Tests: `test/ui/run/worksheet_part_test.dart`. Faults to plant: C3 editable at R11; TX11 missing; a value saved under the wrong step key.

**W-G. The texts (TRIP).**
- New `.arb` keys: `timer*`, `worksheet*` and `timerAlert*`:
  - Start, Stop, Keep going, Run again;
  - "Held {held} of {duration}" and "Stopped at …";
  - the `timedTestStopped` warning line;
  - "Linearity cannot be computed: the reading in air is 0";
  - "not decided yet" for C2;
  - the background-alert line and its explanation;
  - the channel name and description;
  - the notification title and body.
- All in five languages, as drafts, with no text that calls the pre-breathe a scrubber test (FIELD-13).
- Then one `content-drafter` puts them on `docs/content/app-texts.md` for Arnaud (D44 (a); F7).

**W-H. Settings of the end of a timer (LATER).** FIELD-43. Three switches in `shared_preferences` (D41 (e)), and one channel per combination (R6.15).

## D. Proposed cut

- **S0, the main session, today, before cutting M5 and M6.** Commit the seam files with their final signatures, and stubs that draw nothing:
  - `lib/ui/run/run_row_context.dart`:
    - the read side: `runId`, the frozen list, model, cell types and app texts, `unitCellCount`, `cellsByPosition` (id, type key), answers by step key, values by (step, value, cell) with `number` and `text`, and the current `RunJudgement`;
    - `RunRowWrites`: `saveTimer(...)` and `saveCellValue(...)` → `WriteOutcome`;
    - `typedef Now = DateTime Function()`.
  - `lib/ui/run/timed_step_part.dart`: `TimedStepPart({row, context, writes, now, alerts, readOnly})`.
  - `lib/ui/run/worksheet_part.dart`: `WorksheetPart({row, fill, context, writes, readOnly})`.
  - `lib/ui/run/timers/timer_model.dart`: the signature of `settleTimers`.
  - `lib/ui/common/timer_alerts.dart`: the interface and `NoTimerAlerts`.
  - The `.arb` anchor keys `timerAnchor` and `worksheetAnchor`.
- **T-timers** (W-C, W-D, the W-G keys `timer*`). Owns `lib/ui/run/timers/**`, `lib/ui/run/timed_step_part.dart`, `test/timers/**` and `test/ui/run/timed_step_part_test.dart`. Runs in parallel with M5 and T-worksheet. Needs nothing from T-alerts but the interface.
- **T-worksheet** (W-E, W-F, the W-G keys `worksheet*`). Owns `lib/rules/worksheet_table.dart`, `lib/ui/run/worksheet_part.dart`, `test/worksheet/**` and `test/ui/run/worksheet_part_test.dart`. Runs in parallel. It reuses M5's number field: if that field is not merged yet, M5 adds it to S0, or T-worksheet takes a parameter for it.
- **T-alerts** (W-A, W-B, the W-G keys `timerAlert*`). Owns `lib/platform/notifications/*`, the manifest, `lib/startup/timer_alerts_wiring.dart`, the `TimerAlerts` slot of `lib/app.dart`, `lib/ui/common/timer_alerts.dart`, and `integration_test/timer_background_test.dart`.
  - It is **cut from `main` after wave 4 J is merged**, because the files overlap.
  - Its first step is the device probe the plan asks for (exact alarm, locked phone, background, `am kill`) on Genymotion Android 16.
- **T-join, after M5 is merged.** It adds the screen cases of the two parts to M5's `test/ui/screen_cases/run_cases.dart`: the timer in each phase and the worksheet in each state, run on the real Sidewinder file. It checks that M5's view model calls `settleTimers` on open and on resume. Then a run on a device.
- **The `.arb` files:** each task adds after its own anchor. The main session merges in this order: T-timers, T-worksheet, T-alerts, then T-join.
- **From M5:** the run route; the row widgets that call the two parts (rows with `durations` or a check role; rows with `fills`); the view model that fills `RunRowContext` (it needs `decodeFrozenRun` behind a repository, because of the wall); the live `judgeRun` on each change; the rule for showing warnings ("a part shows the warnings whose place is in it: `timedTestStopped` in the timer; `valueLimit`, `computedLimit` and `solidStateReadsZero` of a fills column in the worksheet; M5 shows the rest", the cell age warnings included, which `judgeRun` places on the first C1 value, rules.md 2.4.1); the call to `settleTimers`.
- **From M7:** call `settleTimers` before `RunCloser`, then `TimerAlerts.cancelAllTimers()` after a completion, an abort or a cancel; list the running timers on the final confirmation (O5); use the `readOnly: true` parts in the history.
- **From the content agent:** the sheet of tomorrow (Q27, Q45, Q46 decided); F19 and Q3; F9; the new texts put on app-texts.md.

## E. What the screen shows (inside M5's run screen; no route of its own)

| Row kind | What M6 shows | Rule |
|---|---|---|
| A timed step (R35, R37, R46) | Under the text: "60 s, maximum" / "3 min" / "5 min". The note R36 stays M5's note under R35 (PRE-17c). Ready: a 64 dp "Start timer". Running: mm:ss left, a bar, "Stop". Reached: "1:00 reached" (+ "Keep going" on R37 and R46). Stopped: "Held 0:42 of 1:00". The warning in place. "Run again". The background line when alerts are refused. | R6.4 to R6.8, R6.10, R6.11; R3.19 to R3.21; FIELD-41 |
| A step with fills (R11, R42) | The W1 table as in W-F, and TX10 and TX11 in blue under the table | R7.1 to R7.8; Q9, Q20 of app-texts |
| A tick, a value, a note, a header | M5's, not M6's | — |

- **States:** the row has no `loading` state of its own (the run screen's).
- **A write that fails:** "could not be saved", and the value or timer stays as it was shown (the `WriteFailed` of the frame).
- **A duration not decided:** "duration not decided yet", and no Start button.
- **"Not judged":** a neutral line (`NoticeBox` with no level).
- **"At least":** `warningAtLeastLine`.
- **The three levels:** a word, an icon and a colour (R3.21, R5.28).
- **Wet hands:** one touch for Start and Stop, with double-tap protection (P10) and no confirmation (R4.1).
- **Nothing lost:** the start instant is saved on the touch (D34, R6.5). The display is always computed from `startedAt`, also after a kill.

## F. Open points (the main session decides) and questions

- **O1.** Keep going: offered as a button at the end, which then counts up from `startedAt` (P16, R6.10). The state of keeping going lives in memory only: after a kill, the record keeps `held` = the duration, which is true. **Recommend.**
- **O2.** C2 while Q3 (F19) is open: show "—" and one line "Column "/ .21": how it is shown is not decided yet." Recommend sending F19 to Arnaud this week; it is already on his list.
- **O3.** The timer channel: high importance, alarm usage, so that the sound uses the alarm volume. It must be decided before Saturday's build, because the channel is fixed once a phone creates it.
- **O4.** Timer notification keys: `othersMinimum + 100000 + row ordinal` in the frozen list. One run is in progress at a time.
- **O5.** A timer still running when the run is completed or aborted: stop it and record `held` = the elapsed time. That is a test stopped before its duration (L92). Name it on the final confirmation (M7).
- **O6.** Run again: it writes over the earlier time held. Only the last test is recorded.
- **O7.** TX10 is shown at both rows of the worksheet; TX11 only where C4 is shown.
- **O8.** Rows with two timed roles, a row of kind `worksheet`, and a column filled by two rows: LATER, with a test that refuses them clearly.
- **O9.** Not a question for Arnaud's diving list: ask Arnaud for the model and Android version of his phone. The minimum is 34 (L31), and the battery manager of the maker decides whether the alert arrives (F6.39).

**Questions for Arnaud:** none. F19 (the decimals of "/ .21") and F9 (an undecided row in a test build) are already on `docs/step-7/questions-for-arnaud.md` (L250, L258), unanswered: send them, do not ask them again.

### Critical files for implementation
- /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m4w2-d/lib/rules/durations.dart
- /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m4w2-d/lib/rules/computed.dart
- /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m4w2-d/lib/data/db/local_database.dart
- /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m4w2-d/lib/platform/notifications/plugin_notifications.dart
- /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m4w2-d/lib/data/repositories/run_closer.dart
