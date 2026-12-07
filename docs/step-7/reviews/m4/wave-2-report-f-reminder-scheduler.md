# Task F (M4, wave 2): the cell reminder scheduler

The planner, the scheduler, their tests and `docs/step-7/cell-reminders.md` are done. `tools/check.sh` exits 0 on the last commit (ce80116), and the tree is clean.

## Check results

**`tools/check.sh` on HEAD ce80116 with a clean tree: exit code 0.** Its last lines:
```
00:27 +2666 ~1: All tests passed!                      (unit and widget tests)
== coverage, with nothing hidden from it inside a source file
coverage: 7959 of 8137 lines = 97.81% (minimum 85%), 83 files under lib/, 8 excluded
...
00:25 +4: All tests passed!                            (integration_test, Linux target)
PASS
```
`check.sh` runs the Linux integration tests itself (disclaimer_test, durable_saving_test), and they pass.

**`python3 -I tools/gate.py M4`** prints `M4: 32 requirements, 12 not proven`. The 12 not proven are PLAT-21, PLAT-30, PLAT-31, CELL-05b, CELL-06, CELL-07b, CELL-11c, CHK-01d, CHK-01e, CHK-01f, CHK-17 and CHK-18. None of them belongs to task F.

## Worktree

| | |
|---|---|
| Worktree | /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_44d224c3-b5c-3 |
| Branch | worktree-wf_44d224c3-b5c-3 |
| Start commit | 018d102 |
| End commit | ce80116 |
| `git status --short` | prints nothing (clean) |

I deleted the scratch copy of the project, with its `build` and `.dart_tool`. Only logs and scripts remain in /tmp/claude-1000/s/255942815893/scratchpad/m4w2-f.

## What I built, item by item

1. **ade323a: the planner, its facts and the scheduler, with the planner's decision table.**
   - `lib/reminders/cell_reminder_facts.dart` holds the fixed choices:
     - the channel is `cell-age`, with the default importance (D41 (j), D43 (ae));
     - the reminder time is `ClockTime(9, 0)` (D40 (l));
     - `reminderMoment`;
     - the payload `opensUnit` / `unitOpenedBy` (`unit/<id>`);
     - `concernsCellReminders`, the trigger filter (units, cells, levels, catalogue);
     - `CellReminderFacts`;
     - the interface `CellReminderTexts`, so the texts come from outside.
   - `lib/reminders/cell_reminder_plan.dart` is the pure `planCellReminders(ReminderInput) -> List<ReminderStep>`.
   - `lib/reminders/cell_reminders.dart` holds `CellReminderScheduler` and `CellReminderReport`.
   - Tests: `test/reminders/cell_reminder_plan_test.dart`.
2. **2305bf7: the runner tests.** They use a real database (`Bench`) and the fake phone. The helpers are in `test/reminders/support.dart`, the tests in `test/reminders/cell_reminders_test.dart`.
3. **0eaa92d: every open part of a schedule run through the scheduler (D42 (f)).**
   - The R13.x cases.
   - The Q2 behaviour as it is today.
   - A walk over many dates checks that `nearingFrom` is never `AgeDayGiven(null)`.
   - Tests: `test/reminders/cell_reminders_open_parts_test.dart`.
4. **3eecd0f: the scheduler on the shipped cell types file.** Its days are compared with the helpers of `test/cells/warning_dates_test.dart`. Tests: `test/reminders/cell_reminders_shipped_test.dart`.
5. **4ebbd0c: the S1 regex of `test/platform/notifications/notifications_test.dart` now also sees `export`.**
   - It is now `(?:import|export)\s+['"]package:(flutter_local_notifications|flutter_timezone|timezone)/`.
   - Fixture cases were added: two exports that must match, and one export of our own package that must not.
6. **ce80116: more tests, one code simplification, and the document.**
   - Tests: a reminder's moment passing during a pass; an alarm left to the phone; the report as a value.
   - One code path now handles a cell type that the layer does not list.
   - `docs/step-7/cell-reminders.md` (D43 (v)) has six sections:
     1. where things are;
     2. the decision table;
     3. the order of a pass, with its one crash window;
     4. my reading of the plugin source, with files and lines;
     5. the API for wave 4;
     6. the decisions taken.

## Where I left the map, and why

- **One row changed.** For "Tc, M1, still listed", the map said "show at once". I made it **"left to the phone"**. The plugin and Android sources show why (lines in section 4 of the document):
  - At boot, the plugin sets its stored alarms again, through `rescheduleNotifications`, then `zonedScheduleNotification`, then `setAndAllowWhileIdle`. It never compares their moment with now.
  - Android's `set` says "If the stated trigger time is in the past, the alarm will be triggered immediately".
  - So showing it from the pass as well would show it twice.
  - The wave 4 device test must confirm this.
- Rows O1 to O9 follow D43 (w) to (ae).
- The tests use `Bench` with a fixture `CurrentCellTypes`, not a mock of the layer.
- There is one more file than the map listed: `cell_reminder_facts.dart`.

## Requirements my tests now prove (each named beside its quoted sentence)

- **CHK-46**, the sentence at L179: `cell_reminders_test.dart` and `cell_reminders_shipped_test.dart`.
- **CHK-43** and **CHK-45**: the reminders fall on the computed days, at 09:00, and each is sent once (`cell_reminders_shipped_test.dart`).
- **CHK-19**: the notification part of the end-of-life sentence (`cell_reminders_shipped_test.dart`).
- **CELL-24**: the L135 clause "When a cell has no manufacture date, the warning from the manufacture date cannot be shown", for notifications (`cell_reminders_test.dart`).

Not named, and left to waves 3 and 4:
- CHK-44: its colours and its warning at the limit belong to the screen. Its "no notification on and after the limit" part is tested but not named.
- CELL-25: the information on the home screen.
- PLAT-11: not task F's.

## Faults (28, all caught)

Each fault was made in the scratch copy and `test/reminders` was run on it. S1 was run on the notifications test instead. The logs are /tmp/claude-1000/s/255942815893/scratchpad/m4w2-f/faults.log and /tmp/claude-1000/s/255942815893/scratchpad/m4w2-f/faults-f7.log.

| Fault | Tests that failed |
|---|---|
| F1 `today < R` changed to `<=` | 7 (the Td rows, the open edge, past the limit, the shipped limit day) |
| F2 the open edge read as never reached | 2 |
| F3 `AgeLevelNotDecided` scheduled | 2 (GR5 absent, D43 (aa)) |
| F4 `mayBeHigher` dropped | 2 |
| F5 `isRow` removed from the sweep | 3 |
| F6 no sweep | 7 |
| F7 forget before cancel | 21; the log ends "00:01 +98 -21: Some tests failed.", among them "the order of a pass cancelled before forgotten, remembered before scheduled" |
| F8 "shown" recorded on `notAllowed` | 1 (permission taken away during a pass) |
| F9 removed cells not filtered | 2 |
| F10 archived units not filtered | 1 |
| F11 `hardwareOptions` not passed | 1 |
| F12 levels that the dates no longer list left alone | 3 |
| F13 no `ScheduleAgain` | 7 |
| F14 `cellNotifications` in the trigger | 2 |
| F15 importance high | 8 |
| F16 channel id changed | 2 |
| F17 09:30 in place of 09:00 | 9 |
| F18 `shownAlready` thrown out of a pass | 1 |
| F19 D43 (x) off | 11 |
| F20 D43 (w) off | 7 |
| F21 a passed reminder still listed shown at once instead of left to the phone | 2 |
| F22 D43 (y) off | 2 |
| F23 D43 (ab) off | 5 |
| F24 passes not serialised | 3 |
| F25 `releaseUnit` cancels nothing | 1 |
| F26 nothing done when the cell types file cannot be built | 1 |
| F27 "shown" recorded before show | 2 |
| S1 the regex back to `import` only | 1 (the plugin import test) |

## Decisions taken (engineering; detailed in section 6 of the document)

1. A reminder whose moment has passed and that the phone still lists is left to the phone (the plugin reading above).
2. A key the phone lists whose row was already shown is cancelled.
3. When one level has two scheduled rows, all of them are cancelled and forgotten, and the day is shown once.
4. A level that the cell's dates no longer list (its type corrected, a hardware option removed) loses its scheduled rows. Its shown ones stay in the shade.
5. D43 (x), recording a fired alarm as shown, applies only while the permission is given.
6. When the cell types file cannot be built, the pass still does what needs no day: the sweep and retiring the removed cells. Then it throws the failure again.
7. `cancelled` counts only keys that the phone listed.
8. The moment is judged in the local zone, and the adapter's `momentPassed` is followed.

Also:
- Every pass is serialised on one lock, and a burst of changes merges into one queued pass.
- The order of a pass is: recorded as shown, cancelled, forgotten, scheduled again, new.

## API for the next wave (with one example call each)

- **Building it**:
  ```dart
  final s = CellReminderScheduler(database: opened.database, cellTypes: currentCellTypes, notifications: notificationsOfThisPlatform(), texts: myTexts);
  ```
- **A pass**, at start, on resume and on a change of language (D43 (ac)):
  ```dart
  final CellReminderReport r = await s.run();
  ```
- **The permission**: when `r.wantsPermission` is true,
  ```dart
  await s.askPermissionAndRun();
  ```
- **Following the data**:
  ```dart
  s.followChanges(database.changes, (e, st) => log(e, st));
  ```
- **Before deleting a unit**:
  ```dart
  await s.releaseUnit(unitId);
  await database.deleteUnit(unitId);
  ```
- **The touch route**:
  ```dart
  final int? unitId = unitOpenedBy(payload); // 'unit/<id>' -> id, else null
  ```
- **The texts**: implement `CellReminderTexts` (`channelName`, `channelDescription`, `title(facts)`, `body(facts)`) from the app's localisations.
- **The pure planner**, for tests:
  ```dart
  planCellReminders(ReminderInput(now: ..., permitted: true, installed: [...], remembered: [...], pending: [...]))
  ```

## Changes I need in files that are not mine

None are required. Points to keep:
- Task E must keep `runCellOf` in `run_closer.dart`, and must allow `lib/reminders` in any import test.
- Wave 4 must wire the calls of section 5 of the document.
- M11 must handle imported "scheduled" rows.

## What I did not do

- No `.arb`, `lib/l10n`, `lib/navigation`, `lib/ui`, `pubspec`, `tools` or `integration_test` change.
- No wiring into `app.dart` or startup; that is wave 4.
- No device test: the "left to the phone" behaviour after a reboot must be checked on a device in wave 4.
- No requirement of another milestone named. CHK-44, CELL-25 and PLAT-11 are not named.

## Questions for Arnaud

None.
