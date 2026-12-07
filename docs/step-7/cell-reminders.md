# The scheduler of the cell reminders

Milestone M4, second wave, task F (decision D43 (a), (v)). Written on 2026-12-06 by the implementer of task F, from the code it built. It says what the scheduler does as built, which decision fixes each of its rows, in which order a pass works and why, what the plugin does with a stored notification (read in its source), and what wave 4 must call.

The specification is decision D40 (l), with D41 (f) to (l), D42 (f) and D43 (w) to (ae) of [decisions.md](decisions.md); the days and levels are those of `ageLimitDates` ([rules.md](rules.md), R13 and 2.9). Where no decision fixes a row, the row says "taken here" and section 6 lists it: the side taken is the one that never notifies twice and never records "shown" for what was not shown.

## 1. Where things are

| File | What it holds |
|---|---|
| `lib/reminders/cell_reminder_facts.dart` | `CellReminderFacts` (what a reminder is about, as the rules and the data give it), `CellReminderTexts` (the words, given from outside), the channel `cell-age` with the default importance, the time 09:00, `opensUnit` and `unitOpenedBy` (`unit/<id>`), `concernsCellReminders` |
| `lib/reminders/cell_reminder_plan.dart` | `planCellReminders`, the pure planner: no clock, no file, no call; its input `ReminderInput` and its steps `ReminderStep` |
| `lib/reminders/cell_reminders.dart` | `CellReminderScheduler` (one pass, serialised; `releaseUnit`; `askPermissionAndRun`; `followChanges`) and `CellReminderReport`; it exports the facts file |
| `test/reminders/cell_reminder_plan_test.dart` | the decision table, row by row, on the invented file F |
| `test/reminders/cell_reminders_test.dart` | the scheduler on a real database in a temporary folder and `FakeNotifications`; names CHK-46 and CELL-24 |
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
| Tc | M1, still listed | `LeaveToThePhone`: nothing; the alarm of the phone shows it | unchanged (scheduled); the next pass after it fires records it shown (D43 (x)) | **taken here** (section 4) |
| Tc | M1, no longer listed | `MarkShown` | shown (`d`) | D43 (x) |
| Tc | M2 | cancel and forget; `ShowNow` only when nothing was ever shown for this cell and this level | shown (`d`), or nothing | D43 (y) |
| Tc | M2 whose old alarm fired | recorded as shown first (D43 (x)), so nothing more is shown | shown (old day) | D43 (x), (y) |
| Tc | M3 | nothing | unchanged | D40 (l) |
| Tc | M4 | nothing: the day moved into the past and something was shown | unchanged | D43 (y) |
| Tc | two scheduled rows for one level (no pass leaves this) | all cancelled and forgotten, then `ShowNow` (the alarm of `d` is cancelled first, so it is shown once) | shown (`d`) | **taken here** |
| Td | any | cancel and forget the scheduled rows; nothing shown | shown rows kept | D40 (l), "Past the limit, no notification" |

`ScheduleNew` whose `schedule` answers `momentPassed` (the clock passed 09:00 during the pass, or the zone of the phone differs from the zone of the process) is shown at once only when nothing was ever shown for the cell and the level (D43 (y)); otherwise it is forgotten. `ScheduleAgain` that answers `momentPassed` leaves the alarm that the phone holds (the adapter returns before it calls the plugin).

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
| A unit deleted | `releaseUnit` before `deleteUnit` cancels every key of its rows (pending and shown); without it, the next pass sweeps the pending keys (a shown one stays in the shade) | D41 (g), D43 (ab) |
| A level that the dates of the cell no longer list (type corrected, option removed) | its scheduled rows cancelled and forgotten (fired ones recorded first); its shown rows stay, and stay in the shade | **taken here** (D43 (ab) names removal, archive and deletion only) |
| A position corrected | the same days: `ScheduleAgain` with the new facts | D40 (l) |
| The cell types file cannot be built | the pass does what needs no day (the sweep, removed and archived cells, the record of fired alarms; without the permission, the cancelling of every scheduled row), leaves the other rows of installed cells as they are, then throws the error | **taken here** |
| `Refusal.shownAlready` when a row is remembered as scheduled | read as "shown": nothing is shown | D40 (l); the layer refuses (database.md) |

## 3. The order of a pass, and why

1. `start()`; read whether notifications are permitted, the pending keys, every remembered row, the cell types of the layer, the units and their cells, then the cell types file as it applies now (`CurrentCellTypes`, read again at each pass), then the clock.
2. Plan (`planCellReminders`), then take the steps in this order: **record fired alarms as shown; cancel keys; forget scheduled rows; schedule again; schedule or show the new ones**.
   - Recorded before forgotten: `forgetScheduledCellNotifications` deletes every scheduled row of a level; a fired row becomes "shown" first, so it is kept, under its own key (which `releaseUnit` and the removal of a cell cancel later).
   - Cancelled before forgotten: a key is cancelled while its row still holds it. A crash between the two leaves a scheduled row with no alarm, which the next pass schedules again or forgets.
   - Remembered before scheduled or shown: the key is the identifier of the row. A crash after `remember` leaves a scheduled row with no alarm (scheduled again by the next pass); a crash after `schedule` and before the end leaves nothing to repair. A crash after `show` and before "shown" is written leaves a scheduled row, no longer listed, whose moment has passed: the next pass records it as shown (D43 (x)), which is true.
   - The one state that a crash leaves wrongly: between `remember` and `show` of a reminder shown at once. The next pass reads it as fired and records it as shown, though it was not shown. The window is two awaits of one pass; the home screen still shows the warning (D40 (k)).
3. Passes never overlap: `run()` during a pass waits for it, and every call made during one pass shares the one pass that follows. `releaseUnit` waits for the pass in progress too.
4. The texts are asked once per pass (`texts()`), at the first reminder written: the language of that moment.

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

**What this changes, decision taken here.** A remembered reminder whose moment has passed and that the phone still lists has an alarm that the phone holds (still inside its inexact window), or that the phone sets again at its next restart or when the package leaves the stopped state, and that alarm fires at once since its moment is past. If the pass showed it too, the receiver could show it a second time under the same key a moment later (Android replaces it in the shade, and may sound twice). So the row "Tc, M1, still listed" is **left to the phone** (`LeaveToThePhone`), and the next pass after the alarm fired finds it no longer listed and records it as shown (D43 (x)). The map's "still listed, so show at once" is replaced; D43 (x) is unchanged and rests on `removeNotificationFromCache` above. The cost: a stored entry whose alarm the system does not hold and that no restart or leaving of the stopped state sets again would never be shown; the home screen still shows the warning of the time before (D40 (k)).

**For the device test of wave 4:** besides "pending after a start and after a restart" (the gate of M4), it should check, with a reminder whose moment has passed while the phone was off or the application force-stopped, that the plugin shows it once at the restart or at the next launch, and that the next pass records it as shown without showing it again. If the device shows otherwise, the row "Tc, M1, still listed" is the one to change.

## 5. What wave 4 must call

The scheduler is built with the layer, the cell types as they apply now, the notifications of the platform and texts in the language of the moment:

```dart
final scheduler = CellReminderScheduler(
  database: opened.database,                   // a LocalDatabase (OpenedData, not DiverData)
  cellTypes: opened.currentCellTypes,          // CurrentCellTypes, read again at each pass
  notifications: notificationsOfThisPlatform(),
  texts: () => CellReminderTextsOf(AppLocalizations.of(context)), // wave 4 writes this class
);
```

- **At each start**, once the data is open and seeded: `await scheduler.run();` (D40 (l)). This also sets again what the phone lost.
- **On the change signal of the layer:** `scheduler.followChanges(database.changes(), onError: (e, _) => log(e.runtimeType));` (the type only, D7). It runs on units, cells, levels and the catalogue; never on its own writes.
- **When the application comes back to the foreground and when the language setting changes** (D43 (ac)): `scheduler.run();`.
- **Before a unit is deleted** (D41 (g), D43 (ab)): `await scheduler.releaseUnit(unitId); await units.deleteUnit(unitId);`.
- **The explanation before the permission** (D40 (l), D43 (w)): when `report.wantsPermission`, a screen shows its one sentence, and on an action of the diver calls `await scheduler.askPermissionAndRun();`.
- **The route of a touch** (D40 (l)): `notifications.touches.listen((t) { final unit = unitOpenedBy(t.opens); if (unit != null) openUnit(unit); });` A touch whose `opens` is not `unit/<id>` opens nothing.
- **After an import (M11):** `scheduler.run();`. A file imported from another phone can hold a "scheduled" row whose moment has passed: this pass would read it as fired (D43 (x)) and record it as shown, while D41 (g) says that an imported "scheduled" means "to schedule here". M11 decides it (for example by forgetting the scheduled rows of an import before the first pass).

## 6. Decisions taken here

Engineering points that no decision fixes (D20), each on the side that never notifies twice and never records "shown" for what was not shown:

1. **Tc, M1, still listed:** left to the alarm of the phone (section 4), not shown at once.
2. **A key listed whose row was shown:** cancelled.
3. **Two scheduled rows for one level:** all cancelled and forgotten, the day shown once.
4. **A level the dates no longer list:** its scheduled rows cancelled and forgotten, its shown rows left in the shade.
5. **D43 (x) only while permitted:** without the permission nothing is recorded (D43 (w)), and a fired row is forgotten; if the diver took the permission away after it was shown and grants it again, it can be shown a second time.
6. **The cell types file cannot be built:** what needs no day is done, the rest is left, and the pass throws.
7. **The report counts as `cancelled` only the keys that the phone listed**; a cancel of a notification in the shade is not counted.
8. **The time of a reminder** is compared with now in the local time zone of the process, as the fake does; the adapter compares in the zone of the phone, and its `momentPassed` is followed.
