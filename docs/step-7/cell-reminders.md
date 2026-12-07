# The scheduler of the cell reminders

Milestone M4, second wave, task F (decision D43 (a), (v)). Written on 2026-12-06 by the implementer of task F, from the code it built, and corrected the same day after the reviews of the wave, as decision D45 (m) to (s) asks, then after the review of the corrections, as decision D48 (f) and (g) asks. It says what the scheduler does as built, which decision fixes each of its rows, in which order a pass works and why, what the plugin does with a stored notification (read in its source), and what wave 4 must call.

The specification is decision D40 (l), with D41 (f) to (l), D42 (f), D43 (w) to (ae) and D45 (m) to (s) of [decisions.md](decisions.md); the days and levels are those of `ageLimitDates` ([rules.md](rules.md), R13 and 2.9). Where no decision fixes a row, the row says "taken here" and section 6 lists it: the side taken is the one that never notifies twice and never records "shown" for what was not shown.

## 1. Where things are

| File | What it holds |
|---|---|
| `lib/reminders/cell_reminder_facts.dart` | `CellReminderFacts` (what a reminder is about, as the rules and the data give it), `CellReminderTexts` (the words, given from outside), the channel `cell-age` with the default importance, the time 09:00, `opensUnit` and `unitOpenedBy` (`unit/<id>`), `concernsCellReminders` |
| `lib/reminders/cell_reminder_plan.dart` | `planCellReminders`, the pure planner: no clock, no file, no call; its input `ReminderInput` and its steps `ReminderStep` |
| `lib/reminders/cell_reminders.dart` | `CellReminderScheduler` (one pass, serialised; `deleteUnit` and `deleteCell`; `askPermissionAndRun`; `followChanges`) and `CellReminderReport`; it exports the facts file |
| `test/reminders/cell_reminder_plan_test.dart` | the decision table, row by row, on the invented file F |
| `test/reminders/cell_reminders_test.dart` | the scheduler on a real database in a temporary folder and `FakeNotifications`; names CHK-46 (its part "once per cell and per limit", D45 (q)) and CELL-24 |
| `test/reminders/cell_reminders_open_parts_test.dart` | D42 (f): each open part of a schedule through the scheduler; the time before never given without a day |
| `test/reminders/cell_reminders_shipped_test.dart` | the shipped cell types file; the days compared with the helpers of `test/cells/warning_dates_test.dart`; names CHK-19, CHK-43, CHK-45, CHK-46 |

`lib/reminders` imports only `local_database.dart` (the interface of the layer), `current_cell_types.dart`, `run_closer.dart` (for `runCellOf`), `lib/rules`, the format model, our notifications interface and `core/dates`. No plugin, no widget, no word that a diver reads: the texts reach it through `CellReminderTexts`, and the tests use texts of their own, marked as fixtures.

## 2. The decision table, as built

For one installed cell (no removal date) of a unit that is not archived, and one entry of `ageLimitDates(runCellOf(cell), typeKey, cellTypes, hardwareOptions: unit.hardwareOptions)`.

### Shapes

- **A reminder** is due only for an `AgeDated` whose `nearingFrom` is `AgeDayGiven` with a day `d`, and whose `nearingLevel` is an `AgeWarningLevel`. An open edge (D41 (h)), an open level of the level and an open `GR5` (an `AgeWarningLevel` with `mayBeHigher`, given to the texts as "at least", D37 (c)) leave it due.
- **Nothing is due** (D40 (l), "A limit that the sheet left open, or that cannot be judged, schedules nothing"; D41 (h); D43 (aa)) for: `nearingFrom` null (a level of 0 months, R13.28), `AgeDayNotDecided` (`GR4` open or absent, R13.18, R13.32; 0 months with an open edge, R13.30), `AgeDayGiven(null)` (never given today, checked by a test), `AgeLevelNotDecided` (`GR5` absent or of another form, R13.31: **D43 (aa)**), `AgeDatedLow` (R13.22), `AgeNeverReached` (R13.29), `AgeNoDate` (the date is missing: no reminder for it, D40 (l) notifies age limits only), `AgeNotDated` (side, hardware, type of the level, `GR6`, a number, R13.11, R13.16, R13.23, R13.37: present behaviour, not decided (Q2) for LV8), and a cell type that the file does not have (R13.20). Its scheduled reminders are cancelled and forgotten; what was shown is kept.

### Today

`R` is the first day the limit is reached: the day of `reachedFrom` when it is given (null: never, the reminder is always due), and `limitDate` when the edge is open (rules.md, 2.9; README of the reviews of M4, "shown at once compares today with `limitDate`"). The moment of a reminder is `d` at 09:00 in the local time zone (D40 (l)).

- **Ta:** the moment of `d` is still to come (also on `d` before 09:00).
- **Tc:** the moment of `d` has passed and today is before `R`.
- **Td:** today is `R` or later.

### What is remembered for this cell and this level

The rows of `cell_notifications` (D40 (a)). First, while the phone permits notifications, **every scheduled row whose moment has passed and that the phone no longer lists is recorded as shown** (D43 (x)): its alarm fired. Only then is the table read, with:

- **M0:** nothing.
- **M1:** scheduled for `d`, still listed (or, in Ta, not listed).
- **M2:** scheduled for another day.
- **M3:** shown for `d`.
- **M4:** shown only for other days.

### Permitted

| Today | Memory | Step | Remembered after | Fixed by |
|---|---|---|---|---|
| Ta | M0 | `ScheduleNew`: remember (scheduled), then schedule `d` 09:00 | scheduled (`d`) | D40 (l) |
| Ta | M1 | `ScheduleAgain` under the same key, with the texts and the zone of this pass | unchanged | D40 (l), "Everything is scheduled again at each start, in the language of that moment"; D41 (k); D41 (g), an imported "scheduled" means "to schedule here" |
| Ta | M2 | cancel the old key, forget, then `ScheduleNew` | scheduled (`d`), new key | D40 (l), "a new notification if the new day is not past"; D43 (y) |
| Ta | M3 | cancel and forget any other scheduled row; nothing | unchanged | D40 (l), never twice (only with a clock set back) |
| Ta | M4 | `ScheduleNew`, marked "not shown if passed" | scheduled (`d`), shown rows kept | D41 (i); D43 (y), "a new day in the future is always scheduled" |
| Tc | M0 | `ShowNow`: remember (scheduled), show, record shown if the phone showed it | shown (`d`) | D40 (l), "shown at once"; D41 (l) |
| Tc | M1, still listed | `ShowNow`: the row is written over and keeps its key, the reminder is shown at once under that key; showing cancels the stored entry and its alarm first (`PluginNotifications.show`), so the phone cannot show it a second time | shown (`d`) | D40 (l), "the notification is shown at once"; D45 (m) |
| Tc | M1, no longer listed | `MarkShown` | shown (`d`) | D43 (x) |
| Tc | M2 | cancel and forget; `ShowNow` only when nothing was ever shown for this cell and this level | shown (`d`), or nothing | D43 (y) |
| Tc | M2 whose old alarm fired | recorded as shown first (D43 (x)), so nothing more is shown | shown (old day) | D43 (x), (y) |
| Tc | M3 | nothing | unchanged | D40 (l) |
| Tc | M4 | nothing: the day moved into the past and something was shown | unchanged | D43 (y) |
| Ta | two scheduled rows for one level, for `d` and another day (no pass leaves this) | all cancelled and forgotten, then `ScheduleNew` under a new key, so that the alarm of the other day cannot ring | scheduled (`d`), new key | **taken here** |
| Tc | two scheduled rows for one level (no pass leaves this) | all cancelled and forgotten, then `ShowNow` (the alarm of `d` is cancelled first, so it is shown once) | shown (`d`) | **taken here** |
| Td | any | cancel and forget the scheduled rows; nothing shown | shown rows kept | D40 (l), "Past the limit, no notification" |

`ScheduleNew` whose `schedule` answers `momentPassed` (the clock passed 09:00 during the pass, or the zone of the phone differs from the zone of the process) is shown at once only when nothing was ever shown for the cell and the level (D43 (y)); otherwise it is forgotten. `ScheduleAgain` that answers `momentPassed` is shown at once under the key of its row (D40 (l), D45 (m)): the adapter returned before it called the plugin, so the phone holds the alarm of an earlier pass or none, and the show cancels that alarm first. Its day was scheduled while it was to come (D43 (y), "a new day in the future is always scheduled"), and nothing was shown for it, so the rule of a moved day already past does not apply; the same holds for the row "Tc, M1, still listed" when a reminder was shown for an earlier day of the same limit.

Nothing is left to the alarm of the phone (D45 (m)): no step of the planner waits for the phone to show a reminder whose moment has passed. The only rows of an installed cell that a pass leaves as they are, alarm included, are those of a pass that cannot build the cell types file (below): no day is known, so whether the limit is reached cannot be told.

### Not permitted (D43 (w))

Whatever today and the memory: every scheduled row is cancelled and forgotten, no alarm is set, nothing is shown, nothing is recorded (no row of D43 (x) either: D43 (w) says "nothing is remembered"). `WaitForPermission` counts each reminder that the permitted table would schedule (Ta, not shown for `d`) or show at once (Tc, nothing ever shown for the cell and the level). The report then says `wantsPermission`. Once the permission is granted, the next pass shows what is in its time before (D41 (l): "A notification that was not allowed is shown once the diver grants the permission").

### The other rows

| Case | Step | Fixed by |
|---|---|---|
| A key of the range of the rows (1 to 1,999,999,999) that the phone lists and that no row holds | cancelled | D41 (g) |
| A key that the phone lists and whose row was shown | cancelled (it would show twice) | **taken here** |
| A key of 2,000,000,000 and above | never touched | D41 (f) |
| A cell with a removal date, a cell of an archived unit, a row of a cell that no unit lists | fired rows recorded as shown (permitted only), then every key of its rows cancelled (pending, and shown: it leaves the shade), its scheduled rows forgotten; shown rows kept | D40 (l), "A cell that is changed loses its pending notifications"; D43 (z), (ab) |
| A cell put back (`clearCellRemovalDate`), a unit brought back | the table applies again; its shown rows prevent a repeat | D43 (z) |
| A unit or a cell deleted | through `deleteUnit` or `deleteCell` of the scheduler (section 5): every key of its rows (pending and shown) is cancelled once the deletion is kept; a refused deletion cancels nothing | D41 (g), D43 (ab), D45 (o) |
| A level that the dates of the cell no longer list (type corrected, option removed) | its scheduled rows cancelled and forgotten (fired ones recorded first); its shown rows stay, and stay in the shade | **taken here** (D43 (ab) names removal, archive and deletion only) |
| A position corrected | the same days: `ScheduleAgain` with the new facts | D40 (l) |
| The cell types file cannot be built | the pass does what needs no day (the sweep, removed and archived cells, the record of fired alarms; without the permission, the cancelling of every scheduled row), leaves the other rows of installed cells as they are, then throws the error | **taken here** |
| `Refusal.shownAlready` when a row is remembered as scheduled | read as "shown": nothing is shown | D40 (l); the layer refuses (database.md) |

## 3. The order of a pass, and why

1. `start()`; read whether notifications are permitted, the pending keys, every remembered row, the cell types of the layer, the units and their cells, then the cell types file as it applies now (`CurrentCellTypes`, read again at each pass), then the clock.
2. Plan (`planCellReminders`), then take the steps in this order: **record fired alarms as shown; cancel keys; forget scheduled rows; schedule again; schedule or show the new ones**.
   - Recorded before forgotten: `forgetScheduledCellNotifications` deletes every scheduled row of a level; a fired row becomes "shown" first, so it is kept, under its own key (which the removal of a cell, `deleteUnit` and `deleteCell` cancel later).
   - Cancelled before forgotten: a key is cancelled while its row still holds it, so that a key is never left on the phone with no row (the sweep would take it, but only while it is pending).
   - Remembered before scheduled or shown: the key is the identifier of the row. A crash after `schedule` and before the end leaves nothing to repair. A crash after `show` and before "shown" is written leaves a scheduled row, no longer listed, whose moment has passed: the next pass records it as shown (D43 (x)), which is true.
   - **An error of the phone** (`schedule` or `show` throws) after the row was remembered, in `ScheduleNew`, `ShowNow` and `ScheduleAgain` (D45 (n), D48 (f)): first the number of that row is cancelled on the phone, an error of that cancel ignored (the first error is the one that goes on); then the scheduled rows of that cell and that level only are forgotten (the other levels of the cell keep theirs, tested); then the first error goes on. Without the forgetting, a row with no alarm whose moment has passed would be read as fired (D43 (x)) and recorded as shown, never shown (review M2, probes F1 and F2). Without the cancel, an alarm set by an earlier pass (`ScheduleAgain`, or the row "Tc, M1, still listed" when `show` throws before the adapter cancelled it) would stay on the phone with no row until the next pass, which can come weeks later; if it rang first, the next pass would show the reminder a second time (review S2). Tested in the three branches the review names, and in `ShowNow` of a row still listed: the old alarm rings, then a pass, and the reminder is displayed once.
     - **What the next pass does.** When nothing was ever shown for that cell and that limit, it finds nothing remembered and schedules the reminder, or shows it at once, as for a cell never seen. **When a reminder was already shown for that limit on another day** (a correction had moved the day: section 2, rows M2 and M4), it reads the forgotten row as never scheduled (D43 (y)): **the reminder of the moved day is not sent**, though that day was still to come when it was scheduled. Accepted for M4 (decision D48 (g)): telling the two apart needs a memory that the closed schema does not have; the home screen shows the warning (D40 (k)). A test, "present behaviour, accepted for M4 (decision D48 (g))", holds it, so that the day this changes a test says so (review S1).
     - **What is left of the double display.** A second display now needs the error and a second event: the cancel after the error fails too (an alarm set earlier then stays with no row, and may ring before the next pass shows the reminder), or the alarm rings between the reading of the pending list and the cancel after the error (it is then in the shade, the cancel takes it out, and the next pass shows it again: one notification in the shade at a time, two sounds). When the forgetting itself throws, its error goes on in place of the first, and the row stays as after a crash (below).
     - **Cancel first, then forget (D49 (b)), held by a test** ("the order: the number is cancelled on the phone FIRST", in `test/reminders/cell_reminders_test.dart`): at the moment of the cancel the test reads the rows and finds the row of that cell and level still scheduled, for `ScheduleNew` and for `ScheduleAgain`, so that a swap of the two calls fails it. **Two failures where the cancel succeeds and the forgetting fails** leave the row scheduled with no alarm: a pass before its moment schedules it again (repaired); a pass after its moment reads it as fired (D43 (x)) and records it as shown, and that reminder is lost. The home screen shows the warning (D40 (k)).

   Two states that **a true crash** (the process stops, nothing more runs) still leaves wrongly, both rare, both in a window of a few awaits of one pass; in both the home screen shows the warning (D40 (k)):
   - **Between `remember` and the moment the phone holds the alarm or shows the reminder** (`ScheduleNew`, `ShowNow`). The row is scheduled and the phone has nothing. While the moment is still to come, the next pass schedules it again (`ScheduleAgain`): repaired. Once the moment has passed, the next pass reads it as fired (D43 (x)) and records it as shown, though it was never shown: the reminder of that cell and limit is lost.
   - **Between the cancel of a key and the forgetting of its row** (`CancelKey`, then `ForgetScheduled`; review R2). The old row stays scheduled and the phone no longer lists it. When the next pass comes after the moment of the old row, it reads it as fired and records the old day as shown. That "shown" then stops the `ShowNow` of a moved day already past (D43 (y): something was shown for that cell and limit), and the reminder of the new day is lost. When the next pass comes before that moment, the old row is cancelled and forgotten again: repaired.
3. Passes never overlap: `run()` during a pass waits for it, and every call made during one pass shares the one pass that follows. `deleteUnit` and `deleteCell` wait for the pass in progress too, and a pass asked during a deletion waits for it (tested).
4. The texts are asked once per pass (`texts()`), at the first reminder written: the language of that moment. A pass that writes no reminder does not ask them (tested: two reminders, one call; a pass past every limit, none).

## 4. What the plugin does with a stored notification

Read in the pub cache of this machine, `flutter_local_notifications` 23.0.4, `android/src/main/java/com/dexterous/flutterlocalnotifications/`, and in the Android SDK sources of API 36 (`~/Android/Sdk/sources/android-36/`).

- **The stored list is the pending list.** `pendingNotificationRequests` reads `loadScheduledNotifications`, the list kept in the plugin's shared preferences, not the alarms of the system (`FlutterLocalNotificationsPlugin.java` L1775-1789).
- **When an entry leaves the list:**
  - when its alarm fires: `ScheduledNotificationReceiver.onReceive` calls `showNotification`, then `scheduleNextNotification` (`ScheduledNotificationReceiver.java` L56-63); for a notification that does not repeat (no repeat frequency, no matching of date components, no repeat interval), `scheduleNextNotification` calls `removeNotificationFromCache` (`FlutterLocalNotificationsPlugin.java` L258-274, L267-268);
  - when it is cancelled: `cancelNotification` cancels the alarm and the notification, then `removeNotificationFromCache` (L2013-2025);
  - when setting its alarm again throws `ExactAlarmPermissionException` (L251-254): never with our inexact alarms.
  - `showNotification` (L1470-1480) calls `notify` and catches nothing, and the receiver removes the entry after it returns. Whether `notify` throws without the permission is not read here: the fake follows correction-review-c ("the plugin removes it from its storage whatever happens"). With D43 (w), no alarm is set without the permission, so this matters only when the diver takes the permission away after a reminder was scheduled.
- **Setting the alarms again.** `ScheduledNotificationBootReceiver` calls `rescheduleNotifications` on `BOOT_COMPLETED`, `MY_PACKAGE_REPLACED` and the two `QUICKBOOT_POWERON` actions (`ScheduledNotificationBootReceiver.java` L13-21). `rescheduleNotifications` (L239-256) calls, for every stored entry, `zonedScheduleNotification(context, details, false)` (L667-690), which computes the moment from the stored date and zone and calls `setupAlarm` (L685) **without comparing it with now**. With `inexactAllowWhileIdle` (`models/ScheduleMode.java` L15-19), `setupAlarm` (L808) goes to `setupAllowWhileIdleAlarm` (L837), which calls `AlarmManagerCompat.setAndAllowWhileIdle` (L850). The plugin's own `initialize` (L1894-1912) sets no alarm again: only the boot receiver does.
- **A stored entry whose moment has already passed.** `setAndAllowWhileIdle` is documented "Like `set(int, long, PendingIntent)`" (`android/app/AlarmManager.java` L1194), and `set`: "If the stated trigger time is in the past, the alarm will be triggered immediately." (L421-422). So the plugin **shows it itself**, at once, after a restart of the phone, and the receiver then takes it out of the list. It is neither dropped nor kept.
- **The device probe of 2026-12-06** ([device-probe-of-the-restart.md](reviews/m4/device-probe-of-the-restart.md); Android 16): after `adb reboot` the alarm of a scheduled notification was set again before any launch, by `ScheduledNotificationBootReceiver`; a force-stop removed the alarm and kept the entry, and the next launch set the alarm again, with a `BOOT_COMPLETED` delivered to the package at that moment (the probe's reading, which its log does not prove). Its notification was in the future, so the probe did not see a past one fire.

**What this changes (decision D45 (m)).** The first version of this document left the row "Tc, M1, still listed" to the alarm of the phone. The review of the wave showed that this rests on something setting again the alarm of a stored entry: the device probe saw it after a force-stop on Android 16 only, nothing is known for API 34 and 35 (REQUIREMENTS.md: "Minimum Android version: Android 14.0 (API 34)."), and after a restore from backup nothing sets it again before a restart; a stored entry with no alarm was then never shown (review M1, mode deadAlarm). D45 (m) restores D40 (l) as written: the reminder is **shown at once by the pass, under the same key**. `PluginNotifications.show` cancels the stored entry and its alarm before it posts (`lib/platform/notifications/plugin_notifications.dart`, `show`: `_plugin.cancel(id: ...)` before `_plugin.show(...)`), and `cancelNotification` of the plugin cancels the alarm and takes the entry out of the stored list (`FlutterLocalNotificationsPlugin.java` L2013-2025). So the phone cannot show it a second time. What is left is a race over the time from the reading of the pending list (`pending()`, at the start of the pass) to the cancel inside `show()` of the same pass, while the alarm of a reminder whose moment has already passed can ring at any moment (an inexact alarm already overdue): if it rings in that time, the pass then posts under the same key, and Android replaces the notification in the shade (it may sound twice). That time is one pass, short, but not bounded by a number of milliseconds. D43 (x) is unchanged for a row that the phone no longer lists, and rests on `removeNotificationFromCache` above (but see section 6, point 5).

**For the device test of wave 4:** besides "pending after a start and after a restart" (the gate of M4), it should check, with a reminder whose moment has passed while the phone was off or the application force-stopped, on API 34 and on the newest version: that it is shown once (by the phone at the restart, or by the pass at the next launch), and that the next pass shows nothing more. And the two sequences of section 6, point 5.

## 5. What wave 4 must call

The scheduler is built with the layer, the cell types as they apply now, the notifications of the platform and texts in the language of the moment:

```dart
final scheduler = CellReminderScheduler(
  database: opened.database,                   // a LocalDatabase (OpenedData, not DiverData)
  cellTypes: opened.currentCellTypes,          // CurrentCellTypes, read again at each pass
  notifications: notificationsOfThisPlatform(),
  // Wave 4 writes CellReminderTextsOf and localeShown. The function captures
  // no BuildContext (D45 (s)): it looks up the texts of the language shown at
  // the moment it is called (lookupAppLocalizations of lib/l10n).
  texts: () => CellReminderTextsOf(lookupAppLocalizations(localeShown())),
);
```

- **At each start**, once the data is open and seeded: `await scheduler.run();` (D40 (l)). This also sets again what the phone lost.
- **On the change signal of the layer:** `scheduler.followChanges(database.changes(), onError: (e, _) => log(e.runtimeType));` (the type only, D7). It runs on units, cells, levels and the catalogue; never on its own writes.
- **When the application comes back to the foreground and when the language setting changes** (D43 (ac)): `scheduler.run();`.
- **To delete a unit or a cell** (D41 (g), D43 (ab), D45 (o)): every deletion goes through the scheduler, which takes the deletion as a function: `await scheduler.deleteUnit(unitId, () => units.deleteUnit(unitId));` and `await scheduler.deleteCell(cellId, () => units.deleteCell(cellId));` (the names of the repository are those of task E). Under the lock of the passes, the scheduler reads the numbers of the rows concerned (every row of every cell of the unit, or of the cell), runs the deletion, and cancels those numbers, pending or in the shade, only once the deletion returned. When the deletion throws (a refusal: a checklist in progress, recorded checklists, a recorded value pointing to the cell), nothing is cancelled, no row changes, and the exception goes on as it is, for the screen to say why. The screens of wave 3 delete through one seam of the frame, where wave 4 puts the scheduler (D45 (o)). **A crash between the deletion kept and the cancelling** (or an error of the phone while it cancels, which goes on to the caller, the deletion kept): the rows went with the deletion, so the next pass finds pending numbers that no row holds and cancels them (D41 (g)); a reminder already in the shade is no longer known to any row and stays there until the diver dismisses it or touches it. After the deletion of a unit, a touch on such a notification opens `unit/<id>` of a unit that is gone: the screen that opens it must treat it as D45 (f) says (a typed exception of the repositories). After the deletion of a cell, it opens the unit of that cell, which is still there.
- **The explanation before the permission** (D40 (l), D43 (w)): when `report.wantsPermission`, a screen shows its one sentence, and on an action of the diver calls `await scheduler.askPermissionAndRun();`.
- **Kept for wave 4 (D45 (s)):** one scheduler for the process (two objects would make passes that overlap); the function `texts` captures no `BuildContext` (it reads the localizations of the language shown at the moment it is called, D45 (c)); a test of the wiring with the real `CurrentCellTypes` as they apply now, an edit set aside included (D41 (d)); each pass cancels again the numbers of the shown rows of removed cells and archived units (one write of the plugin's storage each; cheap today, it grows with each change of cell); the report of a pass is lost when the cell types file cannot be built (the pass throws after its steps).
- **The route of a touch** (D40 (l)): `notifications.touches.listen((t) { final unit = unitOpenedBy(t.opens); if (unit != null) openUnit(unit); });` A touch whose `opens` is not `unit/<id>` opens nothing.
- **After an import (M11):** `scheduler.run();`. A file imported from another phone can hold a "scheduled" row whose moment has passed: this pass would read it as fired (D43 (x)) and record it as shown, while D41 (g) says that an imported "scheduled" means "to schedule here". M11 decides it (for example by forgetting the scheduled rows of an import before the first pass).

## 6. Decisions taken here

Engineering points that no decision fixes (D20), each on the side that never notifies twice and never records "shown" for what was not shown:

1. **Tc, M1, still listed:** no longer a decision taken here. It is fixed by D40 (l) and D45 (m): shown at once under the same key (section 4).
2. **A key listed whose row was shown:** cancelled.
3. **Two scheduled rows for one level:** all cancelled and forgotten, the day shown once.
4. **A level the dates no longer list:** its scheduled rows cancelled and forgotten, its shown rows left in the shade.
5. **D43 (x), as D45 (p) restates it.** "A remembered alarm whose moment has passed and that the phone no longer lists has fired" holds **while the permission stayed on from the scheduling to the moment**. The planner applies it only while the phone permits notifications at the pass: without the permission nothing is recorded (D43 (w)), and a scheduled row is cancelled and forgotten. The diver can take the permission away in the settings of Android and grant it again, and the scheduler cannot tell from the pending list what the phone did meanwhile. Two sequences are known where the rule is wrong; both are accepted for M4 (D45 (p)), and **in both the home screen shows the warning** (D40 (k)):
   - **Shown, withdrawn, granted.** The alarm rings while permitted: the reminder is in the shade and the entry leaves the list. The permission is withdrawn; a pass without it cancels the key and forgets the row (D43 (w)). The permission is granted; the next pass finds nothing remembered for the cell and the limit, inside the time before, and shows it at once. **The diver gets the reminder a second time.** (The review's mode revokeAfterFire found it in 2 cases on the first version, where the pass left a listed reminder to the alarm; since D45 (m) the pass shows those two itself and cancels the alarm, so the probe no longer meets it, and the sequence stays for every alarm that rings while the permission is on.)
   - **The alarm rings while withdrawn, then granted before the application runs again.** Android posts nothing without the permission, and the plugin takes the entry out of its list all the same (section 4). The next pass runs with the permission: the row is scheduled, no longer listed, its moment passed, so it is recorded as shown. **The diver never gets the reminder.** (The review's mode firedWhileRevoked, 110 cases.)
   - **The review's third mode, grantLater** (20 cases), is the first sequence seen from the other side: a scheduled row whose moment has passed and that the phone no longer lists, seen by a pass without the permission, is forgotten, and shown once the permission is granted. Its probe presumes, as D43 (x) does, that the alarm rang and showed it; if it rang while permitted, the display after the grant is a second one (the first sequence); if it rang while withdrawn, it is the first and only one, which is right. Without reading the shade, no choice is right in both.

   No behaviour changes for them. **The device test of wave 4** looks at whether the notifications in the shade can settle them: the plugin lists the notifications that Android shows (`getActiveNotifications`, `FlutterLocalNotificationsPlugin.java` L1791-1799, which calls `NotificationManager.getActiveNotifications`); whether it reports a notification that Android dropped for want of the permission, and what a pass could then decide, is for that test.
6. **The cell types file cannot be built:** what needs no day is done, the rest is left, and the pass throws.
7. **The report counts as `cancelled` only the keys that the phone listed**; a cancel of a notification in the shade is not counted.
8. **The time of a reminder** is compared with now in the local time zone of the process, as the fake does; the adapter compares in the zone of the phone, and its `momentPassed` is followed.
9. **`ScheduleAgain` whose moment passed during the pass** is shown at once under its key, whatever was shown for other days of the limit (section 2): its day was scheduled while it was to come. The same for "Tc, M1, still listed" beside a reminder shown for an earlier day.
10. **An error of the phone in `ScheduleAgain`** forgets the row too, as in `ScheduleNew` and `ShowNow` (D45 (n) says "after a reminder was remembered", and the row of `ScheduleAgain` was remembered by an earlier pass): a row whose alarm a failing call may have lost is not left to be read as fired. Its number is cancelled first (D48 (f)), so that the old alarm cannot ring for a row that is gone; a double display then needs a second event (section 3).
11. **`deleteUnit` and `deleteCell` start the notifications after the deletion,** so that a phone that cannot start never blocks a deletion; an error of the phone while it cancels goes on to the caller, the deletion kept (section 5).
