# M4 wave 2, task F, correction round (D45 (m) to (s))

All eight corrections are done. `tools/check.sh` exits 0 on the last commit, and the tree is clean.

## Checks
- **`tools/check.sh`** on 70eaaf7 (log at `/tmp/claude-1000/s/255942815893/scratchpad/m4w2-f/check3.log`):
  - unit and widget tests: `00:29 +2679 ~1: All tests passed!`
  - coverage: `coverage: 7972 of 8150 lines = 97.82% (minimum 85%)`
  - integration tests on Linux: `00:25 +4: All tests passed!`
  - last lines: `PASS`, `exit 0`
- **`python3 -I tools/gate.py M4`:** `M4: 32 requirements, 12 not proven` (exit 1, as before this round). The 12 are PLAT-21, PLAT-30, PLAT-31, CELL-05b, CELL-06, CELL-07b, CELL-11c, CHK-01d, CHK-01e, CHK-01f, CHK-17 and CHK-18. None of them is F's.
- **Worktree:** `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_44d224c3-b5c-3`, branch `worktree-wf_44d224c3-b5c-3`.
- **Commits:** started from 2c384f4, ended on 70eaaf7. Four new commits: fd6a736 (code and tests), 1eba88e (imports test), 93ddd90 and 70eaaf7 (document).
- **`git status --short`:** empty.

## The corrections, one by one

How the faults were run: each fault was made in my copy (`/tmp/claude-1000/s/255942815893/scratchpad/m4w2-f/proj`), with the reviewer's `mutate.py` plus my added faults (`.../m4w2-f/probes/mutate.py`). The messages come from `.../m4w2-f/mutate_msg.out`.

**1. D45 (m): a reminder the phone still lists is shown at once. Done (fd6a736, doc in 93ddd90).**
- **Planner (`lib/reminders/cell_reminder_plan.dart`):**
  - The case "Tc, M1, still listed" now gives `ShowNow`. The step writes over the row, so the key stays the same. The adapter's `show()` cancels the stored entry and its alarm first.
  - The step `LeaveToThePhone` is gone.
- **Scheduler (`lib/reminders/cell_reminders.dart`):**
  - When `ScheduleAgain` gets `momentPassed`, the reminder is now shown at once under its row's key. This was the second place that counted `leftToThePhone`. In this case the adapter never reached the plugin, so the phone holds the old alarm or none. Without the change, the next pass would read a row with no alarm as fired.
  - The report field `leftToThePhone` is gone.
- **Nothing is left to the phone any more.** The only rows left untouched are those of a pass that cannot build the cell types file. There no day is known, so whether the limit is reached cannot be told. The document says this is not a "left to the phone" case.
- **Tests:**
  - plan: "scheduled for that day and still listed: shown at once…", and the same with a reminder shown on an earlier day;
  - scheduler: "still listed by the phone: shown at once…", "…that holds no alarm for it (…mode deadAlarm)", "the same, for a reminder already scheduled and still listed", "…scheduled and not listed (its alarm lost)".
- **Faults:**
  - C1a (Tc listed gives no step): 4 tests fail. It printed `Expected: ['show LV21 2024-11-01'] Actual: []` and `Expected: <1> Actual: <0>`.
  - C1b (ScheduleAgain past moment, no show): 2 tests fail, `Expected: <1> Actual: <0>`.
- **Reviewer's product probe now:**
  - `CASES 1680 FAILURES 130`.
  - plain 0, deadAlarm 0 (was 4), revokeAfterFire 0 (was 2: the pass now shows those two cases itself), grantLater 20 and firedWhileRevoked 110, both unchanged and accepted by D45 (p).
  - Output: `.../m4w2-f/product.out`.
- **Document:** sections 2, 4 and 6.1 are rewritten. The row now cites "D40 (l), "the notification is shown at once"; D45 (m)", in place of "taken here".

**2. D45 (n): an error of the phone after a reminder was remembered. Done (fd6a736).**
- The calls to `schedule()` and `show()` now go through `onThePhone`. When the call throws, it runs `forgetScheduledCellNotifications(cellId, levelKey:)` and then rethrows the original error.
- This applies to `ScheduleNew`, `ShowNow` and `ScheduleAgain` (Decisions taken, point 3).
- **Tests:** group "the phone fails after a reminder was remembered (D45 (n))": show throws (F1), schedule throws before the time (F2), schedule throws while scheduling again.
- **Fault C2** (the row is not forgotten): 3 tests fail, `Expected: empty Actual: ['c1 LV21 2024-11-01 scheduled']`.
- **Reviewer's probes now:**
  - F1 passes: `F1 report CellReminderReport(... shownAtOnce: 1, markedShown: 0 ...) displays 1 rows [c1 LV21 2024-11-01 shown]`.
  - F2 passes: same report, `displays 1`.
- **Section 3 of the document is corrected.** It now says:
  - the old sentence holds only while the moment is still to come;
  - a real crash in that window still loses the reminder once the moment has passed;
  - two smaller cases stay: a show of a still-listed row that throws before the cancel (the reminder can be shown twice if the alarm rings before the next pass), and a forget that throws (its error goes on).

**3. D45 (o): deleting goes through the scheduler. Done (fd6a736).**
- `deleteUnit(int unitId, Future<void> Function() delete)` and `deleteCell(int cellId, Future<void> Function() delete)` run under the lock of the passes.
- Each one reads the numbers of the rows (pending and shown) and runs `delete`. It cancels the numbers only after `delete` returns. If `delete` throws, it cancels nothing and the exception goes on unchanged.
- `releaseUnit` is gone.
- **Tests:**
  - deleteUnit kept, deleteUnit refused (this is probe F3 adapted), deleteCell kept, deleteCell refused;
  - "a deletion waits for the pass in progress, and a pass asked during it waits for the deletion".
  - The "kept" deleteCell test gives a function that just returns, because this branch's layer has no deletion of a cell (task E adds it).
- **Faults:**
  - C3a (cancel before the deletion): 2 tests fail, `Expected: empty Actual: ['cancel 1', 'cancel 2']`.
  - C3b (cancel also when refused): 1 test fails, `Expected: an object with length of <1> Actual: []`.
  - C3c (outside the lock): 1 test fails, `Expected: ['pass 1'] Actual: ['pass 1', 'delete']`.
  - M16b (the reviewer's M16, adapted: shown rows not cancelled): 2 tests fail.
- **Probe F3, adapted** (deleteUnit with a refused deletion, then a pass at 09:05) passes: `displays 1 shade [1] rows [c1 LV21 2024-11-01 shown]`.
- **Document section 5** says what a crash between "deletion kept" and "cancelled" leaves:
  - the next pass cancels the pending numbers that no row holds (D41 (g));
  - a reminder already in the shade stays there until the diver dismisses or touches it;
  - a touch then opens `unit/<id>` of a unit that is gone, which the screen must treat as D45 (f) says.

**4. D45 (p): D43 (x) restated. Done in the document only (93ddd90, 70eaaf7).**
- Section 6.5 says the rule holds while the permission stayed on from scheduling to the moment.
- It gives both known sequences, with what the diver gets:
  - shown, withdrawn, granted: shown a second time;
  - the alarm rings while withdrawn, then granted before the application runs again: recorded as shown, never shown.
- It describes grantLater as the first sequence seen from the other side.
- It says the home screen shows the warning in each case.
- It says the device test of wave 4 looks at whether the notifications in the shade can settle them (`getActiveNotifications`, `FlutterLocalNotificationsPlugin.java` L1791-1799, which I read in the pub cache).
- No line of code stated the rule wrongly, so no behaviour changed.

**5. D45 (r). Done (fd6a736, 93ddd90).**
- **Planner test "two scheduled rows of one level, for that day and for another day"** (in Ta). Fault M2 now fails it: `Actual: ['again 5 LV21 2024-11-01'] … instead of 'cancel 5 pending'`.
- **Test "the texts are asked once per pass…"**: two reminders give one call, and a pass past every limit gives none. Fault M23 now fails it: `Expected: <1> Actual: <2>`.
- **Section 3:** the second crash window (between `CancelKey` and `ForgetScheduled`, review R2) is written beside the first.
- **Shipped test of the three limits:** it now compares the three named levels only, with a comment "LV8 … (question Q2)". `report.scheduled` is checked against the number of remembered rows, not against 3.

**6. Review S2: the imports test sees a conditional import. Done (1eba88e).**
- The regex now matches a whole directive, from `import`/`export` to `;`, that names one of the packages anywhere. It also crosses lines.
- New fixture cases: the reviewer's line, a two-line conditional import, a conditional export, and a negative case.
- **Faults:**
  - C6 (the old regex): `Expected: true Actual: <false>`.
  - C6b (the reviewer's line put in `lib/platform/notifications/fake_notifications.dart`): the test fails, `Expected: ['lib/platform/notifications/plugin_notifications.dart'] Actual: [ ...` with a second file listed.

**7. D45 (q): the CHK-46 names on the invented file. Done (fd6a736).**
- The six tests now use the constant `onceEach`, which reads 'CHK-46 (the part "once per cell and per limit"; the month is proven by the shipped test)', beside the quoted sentence.
- CHK-19 and CELL-24 are unchanged.

**8. Nothing that was right moved.** All run on the final code.
- **`mutate.py`:** 26 faults ran unchanged, plus M16b (M16 adapted, since `releaseUnit` is gone) and 10 faults of my own.
  - Every fault that ran fails at least one test. M2 and M23 now fail one each.
  - Two patterns did not apply as written: M16 (`PATTERN NOT FOUND`, replaced by M16b) and M3 (its pattern still matches, now on the `ShowNow` branch, and it fails 1 test).
  - Output: `.../m4w2-f/mutate.out`.
- **Domain comparison** (`expected_days.py`, `days_probe_test.dart`, `compare.py`): `comparisons: 953`, `differences: 0`. No expectation was changed: correction 1 changes no walk, because the probe's phone rings at 09:00 before every pass.
- **The 13 faults of `faults.sh`:** each fails at least one test. Log: `.../m4w2-f/faults-days.log`. I changed one thing in my copy of the script: `compare.py` now runs without `cd` into the reviewer's worktree.
- **Clean-up:** in the scratch copy, `build` and `.dart_tool` are deleted.

## Decisions taken
1. **`ScheduleAgain` whose moment passed during a pass is shown at once under its key**, even when a reminder was shown for an earlier day of the same limit. The same holds for "Tc, M1, still listed". Reason: that day was scheduled while it was still to come (D43 (y)), and nothing was shown for it.
2. **The report field `leftToThePhone` and the step `LeaveToThePhone` are removed.** No case is left to the phone.
3. **An error in `ScheduleAgain` forgets its row too.** D45 (n) says "after a reminder was remembered", and that row was remembered by an earlier pass. The cost: if the old alarm rings before the next pass, the reminder is shown twice. This is written in section 3.
4. **`deleteUnit`/`deleteCell` start the notifications only after the deletion**, so a phone that cannot start never blocks a deletion. An error of the phone while cancelling goes on to the caller, with the deletion kept.
5. **The planner case "Ta, two scheduled rows" keeps its current behaviour**: all are cancelled and forgotten, then scheduled under a new key. It is marked "taken here" in the table.

## The API that the next waves use
From `lib/reminders/cell_reminders.dart`, which exports `cell_reminder_facts.dart`, exactly as in the code:
```dart
final class CellReminderReport {
  const CellReminderReport({required this.permitted, required this.scheduled, required this.shownAtOnce, required this.markedShown, required this.cancelled, required this.waitingForPermission});
  final bool permitted; final int scheduled; final int shownAtOnce; final int markedShown; final int cancelled; final int waitingForPermission;
  bool get wantsPermission => !permitted && waitingForPermission > 0;
}
final class CellReminderScheduler {
  CellReminderScheduler({
    required this._database,        // named `database:` at the call, a LocalDatabase
    required this._cellTypes,       // `cellTypes:`, a CurrentCellTypes
    required this._notifications,   // `notifications:`, a Notifications
    required this._texts,           // `texts:`, a CellReminderTexts Function()
    DateTime Function()? now,
  })
  Future<CellReminderReport> run()
  Future<CellReminderReport> askPermissionAndRun() async
  Future<void> deleteUnit(int unitId, Future<void> Function() delete)
  Future<void> deleteCell(int cellId, Future<void> Function() delete)
  StreamSubscription<DataChange> followChanges(
    Stream<DataChange> changes, {
    required void Function(Object error, StackTrace stack) onError,
  })
}
```
From `cell_reminder_facts.dart`:
- `const String cellAgeChannelId`
- `const NotificationImportance cellAgeImportance`
- `final ClockTime cellReminderTime`
- `DateTime reminderMoment(CalendarDate day)`
- `String opensUnit(int unitId)`
- `int? unitOpenedBy(String opens)`
- `bool concernsCellReminders(DataChange change)`
- `final class CellReminderFacts`, with fields unitId, unitName, cellId, position, typeKey, levelKey, quantity, day, level, levelMayBeHigher, limitDate, reachedFrom, editedByUser
- `abstract interface class CellReminderTexts { String get channelName; String get channelDescription; String title(CellReminderFacts facts); String body(CellReminderFacts facts); }`
- `NotificationChannel cellAgeChannel(CellReminderTexts texts)`
- `NotificationContent cellReminderContent(NotificationKey key, CellReminderFacts facts, CellReminderTexts texts)`

Calls, as wave 4 wires them:
- **At each start:** `await scheduler.run();`
- **On the change signal:** `scheduler.followChanges(database.changes(), onError: (e, _) => log(e.runtimeType));`. `changes` is a method of LocalDatabase. Log the type of the error only, never the error or the stack (D7).
- **When the application comes back to the foreground, and when the language changes:** `scheduler.run();`
- **To delete:** `await scheduler.deleteUnit(unitId, () => units.deleteUnit(unitId));` and `await scheduler.deleteCell(cellId, () => units.deleteCell(cellId));`. The repository names are E's. The screens of wave 3 delete through one seam of the frame, where wave 4 puts the scheduler.
- **For the permission:** when `report.wantsPermission`, after one sentence of explanation, `await scheduler.askPermissionAndRun();`.
- **For a touch:** `unitOpenedBy(touch.opens)`.

Points of D45 (s), kept for wave 4:
- one scheduler for the process;
- `texts` captures no `BuildContext`; the document's example now uses `lookupAppLocalizations(localeShown())`;
- a wiring test with the real `CurrentCellTypes`, an edit set aside included;
- each pass cancels again the numbers of the shown rows of removed cells;
- the report of a pass is lost when the cell types file cannot be built.

## Changes needed in files that are not mine
- **Task E's repository** (`lib/data/repositories/**`): the documentation of `deleteUnit` (and of `deleteCell`, when E adds it) says the cancelling is left to "the caller". It should say: "through `CellReminderScheduler.deleteUnit`/`deleteCell` (D45 (o))".
- **Wave 3 / wave 4:** the one deletion seam of the frame (D45 (o)).

## What I did not do
- No test of the two sequences of D45 (p): they are in the document only, as decided.
- No cancel of the key when the phone fails (D45 (n) asks only for the forget). The remaining double display is written in section 3.
- No real deletion of a cell from the layer: this branch's `LocalDatabase` has none.
- No device run, no Android build. Nothing under lib/platform, lib/data, lib/ui or lib/l10n. No text a diver reads.

## Questions for Arnaud
none
