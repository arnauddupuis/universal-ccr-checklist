# Map of wave 2, task F: the logic of the cell reminder scheduler

Everything here was read on `main` at `38af50e`. I changed no file and did not call the advisor. `python3 -I tools/gate.py M4` printed "32 requirements, 13 not proven" (exit 1). The not-proven ones: PLAT-21, PLAT-30, PLAT-31, CELL-05b, CELL-06, CELL-07b, CELL-11c, CHK-01d, CHK-01e, CHK-01f, CHK-17, CHK-18, CHK-19.

---

## 1. What exists

### 1.1 `lib/platform/notifications/notifications.dart` (the interface, pure Dart)
- **`NotificationKey`** (L43-92). The constructor (L47) throws `ArgumentError` outside 1..`maximum`. Constants:
  - `minimum = 1` (L59)
  - `rowsMaximum = 1999999999` (L63)
  - `othersMinimum = 2000000000` (L67)
  - `maximum = 0x7FFFFFFF` (L71)
  - `bool get isRow => value <= rowsMaximum` (L75)

  It is `Comparable`. The doc (L35-42) already states the scheduler's duty from D41 (g).
- **`enum NotificationImportance { unspecified, none, min, low, defaultImportance, high, max }`** (L99-120).
- **`NotificationChannel({id, name, description, importance})`** (L131-163). Android keeps the first name and importance of a channel (L126-129).
- **`NotificationContent({key, title, body, opens, channel})`** (L167-206). `opens` is a String, given back unchanged in a touch (L186-190).
- **`ScheduledNotification({content, day: CalendarDate, time: ClockTime})`** (L211-243). `localMoment` (L231-232) is what "in the future" is judged on.
- **`PendingNotification({key, title, body, opens})`** (L252-286). It holds no day. The plugin builds this list from its own storage, not from the system alarms (L247-250).
- **`NotificationTouch({key, opens})`** (L290-309).
- **`enum ScheduleOutcome { scheduled, momentPassed }`** (L312-320). With `momentPassed`, nothing is scheduled and the caller decides whether to show.
- **`enum ShowOutcome { shown, notAllowed }`** (L323-332). On `notAllowed` nothing changes, and "the caller does not record it as shown (decision D41 (l))".
- **`abstract interface class Notifications`** (L343-386):
  - `Future<void> start()` (L347, calling it again does nothing)
  - `Future<bool> isPermitted()` (L350)
  - `Future<bool> askPermission()` (L356)
  - `Future<ScheduleOutcome> schedule(ScheduledNotification)` (L364: replaces the same key; the zone is read at each call)
  - `Future<ShowOutcome> show(NotificationContent)` (L370)
  - `Future<void> cancel(NotificationKey)` (L374: pending, or shown in the shade)
  - `Future<void> cancelAll()` (L377)
  - `Future<List<PendingNotification>> pending()` (L380)
  - `Stream<NotificationTouch> get touches` (L385, one listener)

  The class doc (L337-342) says scheduling needs no permission, and that a notification fired without the permission is not shown but still leaves the pending list.

### 1.2 `lib/platform/notifications/fake_notifications.dart`
- The constructor `FakeNotifications({DateTime Function()? now, bool permitted = false, bool grantsWhenAsked = false, NotificationTouch? launchedBy})` (L18-24).
- `int timesAsked` (L38). `List<NotificationContent> get shown` (L46). `List<ScheduledNotification> get scheduled` (L51).
- `schedule` (L81-88): `momentPassed` when `!localMoment.isAfter(now)`.
- `show` (L91-97): `notAllowed` without the permission; otherwise it removes the pending notification and shows.
- `fire()` (L136-145): every due pending notification leaves `pending`, and reaches `shown` only when `permitted`.
- `touch(key)` (L149-155).
- **The fake has no time zone** (correction-review-c R3), so D41 (k) can only be tested on the adapter.

### 1.3 `lib/platform/notifications/plugin_notifications.dart`
- `notificationsOfThisPlatform()` (L15-18) returns the adapter on Android and the fake elsewhere.
- `PluginNotifications({now})`:
  - `_phoneLocation()` is read on each `schedule` (L49-56, L170).
  - `schedule` uses `zonedSchedule` with `inexactAllowWhileIdle` (L168-183).
  - `show` asks `areNotificationsEnabled` first, then calls `cancel(id)`, then `show` (L186-206). So **`shown` means "the app switch was on when asked"**: a channel the diver turned off still gives `shown` (correction-review-c R2).
  - `pending()` keeps ids 1..maximum, sorted (L221-235).
  - `timeZoneName()` (L60-63).

### 1.4 Tests of the plumbing
- `test/platform/notifications/notifications_test.dart` (1135 lines): a contract group run on the fake and on a simulated Android (L96-351), the fake (L404-500), the values (L506+), the adapter (L810-1099).
- The import test is at L1101-1118. Its regex at L1105 is `import\s+['"]package:(flutter_local_notifications|flutter_timezone|timezone)/`. It does not see an `export` (correction-review-c S1, one line, "Kept for the next waves of M4", wave 2).
- `integration_test/cell_notification_test.dart`: the device probe. It uses key `othersMinimum + 4242` (L79), with phases chosen by `--dart-define` (L52-59). Wave 4 rewrites it; F does not touch it.

### 1.5 `lib/rules/cell_age.dart` (what the scheduler reads)
- The call: `CellAgeDates ageLimitDates(RunCell cell, String typeKey, CellTypesFile cellTypes, {Set<String> hardwareOptions = const {}})` (L690-741). It reads no clock.
- `CellAgeDates` (L416-435) has `List<AgeLimitDates> limits` and `Why? notDated`, which is `cellTypeUnknown` with no entries (L696-701).
- `AgeLimitDates(levelKey, quantity, schedule)` (L438-454).
- `sealed AgeSchedule` (L457) has these subtypes:
  - `AgeDated` (L538-600), with the fields:
    - `from`
    - `limitDate`
    - `bool? limitDateRaises` (null when the edge is open)
    - `AgeDay reachedFrom`
    - `AgeWarningLevel reachedLevel`
    - `AgeDay? nearingFrom` (null when there is no time before)
    - `AgeLevel? nearingLevel`
    - `editedByUser`
  - `AgeDatedLow` (L605-629)
  - `AgeNeverReached` (L633)
  - `AgeNoDate(cause)` (L644-653)
  - `AgeNotDated(why)` (L658-667)
- `sealed AgeDay` (L503) is either `AgeDayGiven(CalendarDate? day)` (L508-518) or `AgeDayNotDecided(Why why)` (L523-532). **`day` is nullable on both days.** The doc says "null only for the day a level is reached". The code builds `nearingFrom` as `AgeDayGiven(firstNearing.from)` (L869), which is non-null only by construction (correction-review-b R1).
- `sealed AgeLevel` (L463) is either `AgeWarningLevel(level, mayBeHigher)` (L471-485, a non-empty `mayBeHigher` means "at least") or `AgeLevelNotDecided(why)` (L490-499).
- Where each part comes from in `_datesOfLevel` (L750-891):
  - the open side, hardware or type gives `AgeNotDated` (L796-805);
  - a low side gives `AgeDatedLow` (L813-825);
  - the time before is computed under each answer of the edge (L830-872);
  - an unreadable GR5 gives `AgeLevelNotDecided` (L873-880).
- `judgeCellAge` (L33) is the home screen's call, not the scheduler's.
- The tests: `test/rules/r13_age_dates_test.dart` (rows R13.1-R13.37 of rules.md, tied to the document by `test/rules/table_sync_test.dart`), `test/rules/support/age_dates.dart`, and `test/cells/warning_dates_test.dart`. The last one names CHK-43 to CHK-46 and CELL-24 to CELL-26 (for example L419: `'CHK-45 $threeLimits CHK-46 $notification ...'`, with sentence constants at L42-77).
- **The rules for the scheduler written in `docs/step-7/rules.md` 2.9 (L364-369):**
  - The scheduler schedules when `nearingFrom` is `AgeDayGiven(d)` and `nearingLevel` is `AgeWarningLevel`.
  - `reachedFrom` may be not decided (D41 (h)).
  - It shows at once when the day to notify is past, today is before `r`, or before `limitDate` when the edge is open, and nothing was shown.
  - It schedules nothing for `nearingFrom` null or not decided, `AgeLevelNotDecided` (GR5 unreadable), `AgeNotDated`, `AgeNoDate`, `AgeDatedLow`, `AgeNeverReached` or `cellTypeUnknown`.
  - It must "never `judgeCellAge` day by day, and never the arithmetic of the calendar or of `GR4` copied outside `lib/rules`" (L362).

### 1.6 The data layer (`lib/data/db/local_database.dart`, interface; implementation in `drift_local_database.dart`)
- `Refusal.shownAlready` (L287-289).
- `enum NotificationState { scheduled, shown }` (L909-920).
- `CellNotification({cellId, levelKey, nearingStart: CalendarDate, state, int? id})` (L928-961). `id` is 1..1999999999 and is the Android number.
- `enum DataArea { catalogue, units, cells, levels, settings, runs, cellNotifications }` (L965-986). `DataChange(areas, {unitId})` (L991-1010).
- `UnitRow` (L521-544) has `hardwareOptions`, `name`, `CalendarDate? archivedOn` and `bool get archived` (L540).
- `CellRow` (L885-905) has `id`, `unitId`, `cellTypeId`, `position`, `manufactureDate`, `installationDate` and `removalDate`. "Installed" means `removalDate == null`.
- `CellTypeRow.typeKey` (L830).
- The methods the scheduler would call:
  - `units()` (L2035)
  - `cellsOf(unitId)` (L2198, removed cells included)
  - `cellTypes()` (L2114)
  - `rememberCellNotification(CellNotification) -> Future<int>` (L2455). It writes over the state of `(cell, level, day)` and returns the same id. **It throws `RefusalException(Refusal.shownAlready)` to schedule a row that was shown**; the check is at drift L2521-2528. Writing `shown` over `scheduled` is allowed (L2541-2547).
  - `cellNotificationsOf(cellId)` (L2459)
  - `cellNotifications()` (L2462, sorted by cell, level, day)
  - `forgetScheduledCellNotifications(cellId, {levelKey}) -> Future<int>` (L2469, drift L2600-2614). It deletes **every** scheduled row of the cell, or of the cell and level, and keeps `shown` rows.
  - `Stream<DataChange> changes()` (L2475, broadcast, drift L130/L169). It announces only this connection's writes.
- **Writes that delete rows behind the scheduler:** `deleteUnit` (L2061) deletes the notification rows of its cells inside its transaction (drift L2140-2147) and announces `{units, cells, settings, cellNotifications}` (drift L2160-2165).
- What each write announces:
  - `changeCell` / `correctCell` / `setCellRemovalDate` / `clearCellRemovalDate` / `addCell`: `{cells}` (drift L576, L598, L2378, L2416, L2463)
  - `archiveUnit` / `unarchiveUnit` / `correctUnit`: `{units}` (drift L2113, L2181, L2189)
  - level edits: `{levels}` (L352, L525, L2303)
  - seeding: `{catalogue, levels}` (L1534)
  - the scheduler's own writes: `{cellNotifications}` (L2551, L2613)
- `schema.drift` L211-222: `cell_notifications` has an AUTOINCREMENT id `CHECK (id BETWEEN 1 AND 1999999999)` and `UNIQUE (cell_id, level_key, nearing_start)`. Rows are deleted with their cell (and by the trigger at L484).
- `docs/step-7/database.md` L339 and L355-359: "A cell that gets a removal date keeps its rows: the scheduler of M4 reads them to cancel what is still scheduled for the cell and then forgets it"; "The scheduler cancels a number before its row or its cell is deleted, and the cancelling at each start catches what is left".

### 1.7 The other inputs
- `runCellOf(db.CellRow) -> RunCell` is in `lib/data/repositories/run_closer.dart` L199-207. That folder belongs to E.
- `abstract interface class CurrentCellTypes { Future<CellTypesFile> asTheyApplyNow(); }` (`lib/data/repositories/current_cell_types.dart` L18-23). It is read again at each call, with the user's edits.
- `lib/startup/application_data.dart` (E's): `CellRulesData.currentCellTypes()` (L65-69), `DiverData.database()` / `levelEditor()` (L75-83), `OpenedData` (L86-114).
- The test helpers F can import without changing them:
  - `test/data/db/support.dart`: `openIn(testFolder())`, where `testFolder` (L18) is removed at the end of the test.
  - `test/rules/support/trial.dart`: `class Trial`, the invented file F with LV21 to LV28 and `levelLimit` / `changeLevel` / `levelType` to make each open part.
  - `test/rules/support/shipped.dart`: `shippedCellTypes()`, `typeOfKind`.

---

## 2. The requirements

These are the exact sentences of REQUIREMENTS.md L179 (and L135).

| ID | Sentence | Named today | What F proves, or what it leaves |
|---|---|---|---|
| CHK-46 | "The notification is sent once per cell and per limit, when the month before the limit starts." | Yes, by `test/cells/warning_dates_test.dart` (the dates only; "sending it once is the scheduler's", rules.md L99) | **F proves the sending:** one notification per installed cell and age limit, on `nearingFrom`, never twice for the same cell, limit and day. Name it in the scheduler tests beside this sentence. |
| CHK-19 | "We need to display a warning when the galvanic cells are nearing their end of life. The warning is shown on the home screen, during the checklist and as a notification." | No | D41 (m) asks for a scheduler test by name. F proves the part "as a notification". The home screen is wave 3; during the checklist is M5. |
| CHK-43 | "It starts 1 month before the limit, which seems sufficient to order new cells:" | Yes (rules) | F can name it on the shipped file: the scheduled day is `nearingFrom` of `ageLimitDates`. The "1 month" is read from the sentence, as `warning_dates_test.dart` does, never typed in. Optional; D41 (m) does not ask for it. |
| CHK-44 | "an info (blue) during that month, then a warning (orange) at the limit." | Yes (rules) | D41 (m) asks for a screen or scheduler test. F holds two things: the level handed to the texts is `nearingLevel` (info on the shipped GR5), and **no notification at or after the limit** (D40 (l)). The colours are wave 3. |
| CHK-45 | "It applies to the three age limits (installation, manufacture, solid state)." | Yes (rules) | Optional for F: one notification for each of the three on the shipped file. LV8 stays "present behaviour, not decided (Q2)". |
| CELL-24 | "When a cell has no manufacture date, the warning from the manufacture date cannot be shown: a warning tells the user that the cell is missing its manufacture date," | Yes (rules) | D41 (m) asks for a screen or scheduler test. F holds "the warning from the manufacture date cannot be shown": no notification for a manufacture limit while the date is missing. The missing-date info is the home screen's (wave 3); no notification is sent for it, because D40 (l) notifies age limits only. |
| CELL-25 | "and it stays as long as the date is empty." | Yes (rules) | This is the home screen's (wave 3). F can show that once the date is typed, the manufacture limit gets scheduled. That is weak; leave the naming to wave 3. |
| PLAT-11, CHK-01a to CHK-01c | settings | — | Not F (D and wave 3). |
| The M4 gate, device | "A device test asserts that the notification is pending after the application starts and after a restart of the device." (plan L121) | — | Wave 4. F gives it `run()` and the row numbers. |

Only a screen or a device can prove: the explanation before the permission and the dialog (wave 3 or 4), what a touch opens (navigation), the colours, the device restart, and the real time zone (only the adapter test, R3).

---

## 3. What the decisions already fix for F

- **D40 (l)** (each clause and what it means for the code):
  - "One for each installed cell and each age limit, on the day the time before the limit starts, at 09:00 local time." The target is `nearingFrom` at `ClockTime(9, 0)`, for cells with `removalDate == null`. The 09:00 is "a choice of the main session with no source"; cite D40 (l) beside the constant. It is outside `lib/rules`, so the numeric lint does not apply.
  - "The table of (a) remembers the cell, the limit and that day: the same three never notify twice". Never `rememberCellNotification(scheduled)` over a shown row.
  - "a corrected date or an edited level that moves the day is a new notification if the new day is not past". An old scheduled row is cancelled and forgotten, and a new row is written for the new day.
  - "When a cell is entered or the application is opened while the time before has already started and the limit is not reached, and nothing was shown for it, the notification is shown at once." This is the show-at-once branch.
  - "Past the limit, no notification".
  - "A limit that the sheet left open, or that cannot be judged, schedules nothing" (narrowed by D41 (h)).
  - "A cell that is changed loses its pending notifications."
  - "Everything is scheduled again at each start, in the language of that moment." Every future row is rescheduled at each run, with the texts of that moment.
  - "The permission is asked when the first notification would be scheduled, after one sentence of explanation, and the application is whole without it." The scheduler reports that permission is wanted; a screen asks.
  - "A touch on a notification opens the unit of the cell." `opens` carries the unit id.
- **D41 (f):** keys 1 to 1999999999 are rows; never touch 2000000000 and above.
- **D41 (g):**
  - At each start and after an import, the scheduler "cancels every pending notification whose number is in the range of the rows and that the table does not hold, then schedules from the table."
  - "It cancels a number before its row or its cell is deleted." **F alone cannot hold this for `deleteUnit`** (see 4.5).
  - "On another phone, "scheduled" in an imported file means "to schedule here"; "shown" still prevents a repeat."
- **D41 (h):** "means a limit whose open part moves the day the time before starts. Where every answer gives the same day, the notification is scheduled on that day (decision D37), and the day the limit is reached is given as not decided." So an open edge with `nearingFrom` given is scheduled.
- **D41 (i):** a moved day can notify a second time for the same cell and limit.
- **D41 (j):** "The importance of the channel of the cell age is the default one of Android"; "The channel takes its importance explicitly". A constant `NotificationImportance.defaultImportance` that is not configurable.
- **D41 (k):** "The time zone is read at each scheduling." The adapter does it; F reschedules every future row at every run.
- **D41 (l):** "Shown is recorded only when the notification could be shown"; "A notification that was not allowed is shown once the diver grants the permission."
- **D41 (m):** a scheduler test names CHK-19 and CHK-46, and may name CHK-44, CELL-24 and CELL-25 (see section 2).
- **D42 (f):** "one test for each open part of a schedule that goes through the scheduler's own reading of `ageLimitDates` (open edge, GR4, GR5 absent, a level of 0 months, the low side); `nearingFrom` given is never without a day; the scheduler uses only the default importance."
- **README, "Kept for the next waves", wave 4 items** (they now belong to F for the logic):
  - "an unreadable GR5 schedules nothing";
  - "shown at once compares today with `limitDate`" when the edge is open;
  - "`ShowOutcome.shown` means "the switch of the application allowed it when asked"";
  - "The fake has no zone".
  - Also the wave 2 item: "The import test of the three notification packages also sees an `export`".
- **D20:** the engineering and presentation points below are the main session's.
- **D7 (applied in `application_data.dart`):** a log keeps the type of an error, never its text. This applies to whatever wave 4 logs of a failed run.

**Where two letters cannot both hold, or one cannot be done as written:**
1. **D40 (l), "a new notification if the new day is not past"** against **D40 (l), "the application is opened while the time before has already started ... and nothing was shown for it ... shown at once"**: they disagree when a correction moves the day into the past and nothing was shown for the new day. This is open point O2.
2. **D41 (g), "It cancels a number before its row or its cell is deleted"**: `deleteUnit` (A, wave 1) deletes the rows inside its own transaction (drift L2140-2147). The scheduler can do it only if the caller of `deleteUnit` calls it first (`releaseUnit`, wiring in wave 3 or 4). Without that call, the next run sweeps the pending numbers, but a notification already **in the shade** for that unit cannot be found any more.
3. **D41 (h)** (only a part that moves the day schedules nothing) against **rules.md 2.9** (an unreadable GR5 schedules nothing although it moves no day). The README keeps the second as a rule. This is open point O4.
4. **D41 (g), "then schedules from the table"**: the table cannot say what to schedule for a new cell or a moved day. I read it as: "schedule from the cells and `ageLimitDates`, with the table as the memory of numbers and of what was shown". An imported "scheduled" row is scheduled here only while it is still the target.

---

## 4. What to build

### 4.1 Files (all new, F's own)
- `lib/reminders/cell_reminder_plan.dart`: the **pure planner** (no I/O, no clock). It is public so that the decision-table tests can drive it.
- `lib/reminders/cell_reminders.dart`: the public API (scheduler, report, texts port, facts, constants, payload codec, change filter).
- `test/reminders/cell_reminder_plan_test.dart`: the decision table.
- `test/reminders/cell_reminders_test.dart`: the runner on a real temp database and `FakeNotifications`.
- `test/reminders/cell_reminders_open_parts_test.dart`: D42 (f).
- `test/reminders/cell_reminders_shipped_test.dart`: the shipped file, CHK names.
- `docs/step-7/cell-reminders.md`: the decision table as built (recommended; F owns it).
- One line changed, not F's own file: `test/platform/notifications/notifications_test.dart` L1105, from `import\s+` to `(?:import|export)\s+` (S1). Add a negative case in the test.

`lib/reminders` imports only:
- `local_database.dart` (allowed by `test/data/immutability_test.dart` L1033-1046)
- `lib/rules/cell_age.dart`, `lib/data/format/format_model.dart`
- `run_closer.dart` (for `runCellOf`), `current_cell_types.dart`
- `notifications.dart`, `core/dates`
- `package:flutter/foundation.dart` at most: no material, and no plugin package.

### 4.2 Proposed public API (`lib/reminders/cell_reminders.dart`)

```dart
/// D41 (j): never changed once shipped (Android keeps the first channel).
const String cellAgeChannelId = 'cell-age';
/// D40 (l): "at 09:00 local time" (a choice of the main session, no source).
final ClockTime cellReminderTime = ClockTime(9, 0);

/// What a touch opens: the unit of the cell (D40 (l)).
String opensUnit(int unitId);              // 'unit/<id>'
int? unitOpenedBy(String opens);           // null for anything else (old payload, probe)

/// Whether a kept write can change what is scheduled: units, cells or levels.
/// The scheduler's own writes ({cellNotifications}) are not, so no loop.
bool concernsCellReminders(DataChange change);

/// The texts, given from outside in the language of the moment (wave 3/4 fills it from the .arb files).
abstract interface class CellReminderTexts {
  String get channelName;
  String get channelDescription;
  String title(CellReminderFacts facts);
  String body(CellReminderFacts facts);
}

/// What a notification is about. No word a diver reads.
@immutable final class CellReminderFacts {
  final int unitId; final String unitName;
  final int cellId; final int position; final String typeKey;
  final String levelKey; final Quantity quantity;
  final CalendarDate day;                 // nearingFrom: the day the time before starts
  final WarningLevel level;               // nearingLevel.level
  final List<Why> levelMayBeHigher;       // non-empty: "at least" (D37 (c))
  final CalendarDate limitDate;
  final AgeDay reachedFrom;               // given, or not decided (open edge)
  final bool editedByUser;
}

final class CellReminderScheduler {
  CellReminderScheduler({
    required LocalDatabase database,
    required CurrentCellTypes cellTypes,
    required Notifications notifications,
    required CellReminderTexts Function() texts,   // called at each run: the language of that moment
    DateTime Function()? now,
  });

  /// One whole pass (section 4.3). Calls notifications.start() first (idempotent).
  /// Runs are serialised: a call during a run waits, and calls that come during one run
  /// share ONE following run. Throws what the database, CurrentCellTypes (FrozenCopiesException)
  /// or Notifications throw; every step is idempotent, so the next run repairs a partial one.
  /// Refusal.shownAlready is never thrown out: it is read as "shown".
  Future<CellReminderReport> run();

  /// For the screen after its one sentence of explanation: askPermission(), then run().
  Future<CellReminderReport> askPermissionAndRun();

  /// Before LocalDatabase.deleteUnit (D41 (g)): cancels every number of the rows of the unit's
  /// cells, pending or in the shade. Changes no row (deleteUnit deletes them).
  Future<void> releaseUnit(int unitId);

  /// Runs on each change that concernsCellReminders; errors go to onError (wave 4 logs the type, D7).
  StreamSubscription<DataChange> followChanges(Stream<DataChange> changes,
      {required void Function(Object error, StackTrace stack) onError});
}

@immutable final class CellReminderReport {
  final bool permitted;
  final int scheduled;          // alarms set or set again
  final int shownAtOnce;
  final int markedShown;        // fired alarms recorded as shown (O1)
  final int cancelled;          // numbers cancelled
  final int waitingForPermission; // would be scheduled or shown with the permission
  bool get wantsPermission => !permitted && waitingForPermission > 0;
}
```

Kept private: the order of the steps; how cells, rows and pending keys are gathered; the building of `NotificationContent` and `NotificationChannel`.

The planner (`cell_reminder_plan.dart`) is public for the tests only. It is `List<ReminderStep> planCellReminders(ReminderInput input)`, where:
- `ReminderInput` holds today, `permitted`, the installed cells of the units that are not archived (each with its `CellAgeDates` and facts), the ids of the cells that are removed or of archived units, the rows, and the pending keys.
- `sealed ReminderStep` is one of `Cancel(key)`, `Forget(cellId, levelKey?)`, `MarkShown(row)`, `ScheduleRow(rowId?, facts)` or `ShowNow(rowId?, facts)`.

### 4.3 The run, in order
1. `notifications.start()`. Read `permitted = isPermitted()`, `pending()`, `cellNotifications()`, `units()`, `cellsOf(u)` for each unit, `cellTypes()`, and `asTheyApplyNow()`. Set today = `CalendarDate.fromDateTime(now())`.
2. **Sweep (D41 (g)):** cancel every pending key with `isRow` whose id no row holds. Also cancel a pending key whose row is `shown` (no decision covers it; it follows "never twice"). Never touch a key at or above `othersMinimum`.
3. **Removed cells**, and cells of archived units if O3 is taken: cancel the key of each of their rows (pending, and in the shade per O5), then `forgetScheduledCellNotifications(cellId)`.
4. For each installed cell of a unit that is not archived, compute `ageLimitDates(runCellOf(cell), typeKey, file, hardwareOptions: unit.hardwareOptions)`, where `typeKey` is found by `cellTypeId` in `cellTypes()`.
   - Rows of a level key that the dates do not list (the type was corrected, a hardware option was removed): cancel and forget the scheduled ones.
5. For each entry, apply the decision table (4.4). When a level's scheduled rows are not exactly {the target}, cancel all their keys **before** `forget(cellId, levelKey)`, because forget deletes every scheduled row of that level. Then:
   - **To schedule:** first `remember(scheduled)`, which gives the id; then `schedule(id, day, cellReminderTime)`. If the result is `momentPassed`, go to show.
   - **To show:** `remember(scheduled)` for the id, then `show`. If the outcome is `shown`, `remember(shown)`. If it is `notAllowed`, `forget(cellId, levelKey)`, so that no `scheduled` row stands without an alarm.
6. Build the report.

The order "remember, then schedule" and "cancel, then forget" means a crash leaves only states that the next run repairs: either a scheduled row without an alarm (rescheduled) or an alarm without a row (swept).

### 4.4 The decision table, for one installed cell and one age limit

**Shapes.**
- **S1**, dated and decided: `AgeDated`, `nearingFrom = AgeDayGiven(d)` with `d` not null, `nearingLevel = AgeWarningLevel` with empty `mayBeHigher`, `reachedFrom` given.
- **S2**, dated with an undecided part that leaves `d` and its level given:
  - an open edge: `reachedFrom` not decided (R13.10, D41 (h));
  - GR5 open: an `AgeWarningLevel` with non-empty `mayBeHigher`, scheduled as "at least" (R13.19);
  - the level's own level open (R13.9).
- **S3**, dated with an undecided part that takes away `d` or its level:
  - `nearingFrom` not decided: GR4 open, absent or of another form (R13.18, R13.32), or an open edge with 0 months (R13.30);
  - `nearingFrom` null: 0 months (R13.28);
  - `AgeLevelNotDecided`: GR5 absent or of another form (R13.31), **open point O4**;
  - `AgeDayGiven(null)` for the nearing day: never given today; checked, see 5.
- **S4**, nothing to date: `AgeNotDated` (open side, hardware or type, LV8 `? (Q2)`, not whole, not a date, GR6), `AgeNoDate`, `AgeDatedLow`, `AgeNeverReached`, `cellTypeUnknown`, or a level not listed.

**Today.** R is the reached day when it is given (null means never reached), and `limitDate` when the edge is open (rules.md 2.9, README).
- **Ta:** today < d.
- **Tb:** today = d. Before 09:00 it is treated as Ta; at or after 09:00 (`schedule` gives `momentPassed`) it is treated as Tc.
- **Tc:** the moment of d has passed and today < R.
- **Td:** today ≥ R.

**Memory of (cell, level).**
- **M0:** nothing.
- **M1:** scheduled for d.
- **M2:** scheduled for d' ≠ d.
- **M3:** shown for d.
- **M4:** shown only for d' ≠ d.

When several rows exist, M3 beats M4, and M2 is cleaned first.

**S3 and S4, any day, any permission:** cancel and forget the scheduled rows; keep the shown rows; schedule nothing. This is fixed by D40 (l) and D41 (h), except the GR5 row (O4).

**S1 and S2, permission allowed:**

| Today | Memory | Action | What is remembered | Fixed by |
|---|---|---|---|---|
| Ta | M0 | schedule d 09:00 | a scheduled row (d) | D40 (l) |
| Ta | M1 | schedule again under the same id (texts and zone of now) | unchanged | D40 (l) "scheduled again at each start, in the language of that moment"; D41 (k) |
| Ta | M2 | cancel d', forget; then schedule d | a new scheduled row (d) | D40 (l) "a new notification if the new day is not past" |
| Ta | M3 | nothing (only possible with a clock set back) | unchanged | **not fixed**; follows "never twice" |
| Ta | M4 | schedule d | a scheduled row (d); the old shown row kept | D41 (i) |
| Tc | M0 | show at once | `shown` (d) if `ShowOutcome.shown` | D40 (l) "shown at once" |
| Tc | M1, still in `pending()` (the alarm has not fired: inexact, phone off, force-stopped) | show at once (the adapter cancels the pending first) | `shown` | D40 (l) |
| Tc | M1, **not in `pending()`** (the alarm fired) | **O1:** recommended, record `shown` without showing | `shown` | **not fixed** |
| Tc | M2 | cancel d', forget; then **O2:** recommended, show at once | `shown` (d) | **not fixed** (the conflict of section 3, item 1) |
| Tc | M3 | nothing | unchanged | D40 (l) "never notify twice" |
| Tc | M4 | **O2:** recommended, nothing | unchanged | **not fixed** |
| Td | any | cancel and forget the scheduled rows; nothing shown | the shown rows kept | D40 (l) "Past the limit, no notification" |

**S1 and S2, permission not allowed or not asked yet.** `isPermitted()` cannot tell the two apart, and the scheduler behaves the same for both; only the screen distinguishes them (whether to show the explanation). **O6, recommended:** in every phase and memory, cancel and forget the scheduled rows, set no alarm, show nothing, and count in `waitingForPermission` each target that the allowed table would schedule or show. The shown rows are kept. D41 (l) fixes that nothing is recorded as shown. Its "shown once the diver grants the permission" then follows from the next run: Tc with M0 shows at once.

**The other cases asked for:**
- **A removed cell** (`changeCell`, `setCellRemovalDate`): cancel its pending keys and forget its scheduled rows (D40 (l) "loses its pending notifications"; database.md L339, L358). The shown rows are kept. Taking its notification out of the shade is **not fixed** (O5).
- **A cell put back** (`clearCellRemovalDate`): it is installed again and follows the table. Its shown rows still prevent a repeat.
- **An archived unit:** **not fixed** (O3). Recommended: treat its cells as removed. **Unarchived:** the table applies, and its shown rows prevent a repeat.
- **A deleted unit:** the layer deletes its rows. Its pending numbers are swept at the next run, which `{units}` in its change triggers. The shade is reachable only through `releaseUnit` called before the delete (section 3, item 2).
- **A corrected position:** the same cell and the same days, so it falls in Ta or M1 and is scheduled again under the same id with the new facts (texts). Nothing else.
- **A corrected type:** the level keys change. The rows of the old keys are "a level not listed" (cancel and forget scheduled); the new keys follow the table. Shown rows of the old key are kept and are harmless.
- **A corrected date, or an edited level, or an edit set aside (D41 (d)):** the day moves, which is M2 or M4 above.
- **When the table and the phone disagree:**
  - a pending row number that no row holds: cancel (D41 (g));
  - a pending number whose row is shown: cancel;
  - a pending number whose row belongs to a removed or archived cell, or is not the target: cancel and forget;
  - a scheduled row with a future day but not pending (the plugin storage was cleared, or an imported file): schedule again (D41 (g), "means to schedule here");
  - a scheduled row with a past moment that is still pending: not fired, so show at once;
  - a scheduled row with a past moment that is not pending: fired (O1);
  - numbers at or above `othersMinimum`: never touched.

### 4.5 When it runs (proposed; wave 4 wires it, F only offers it)
- **At each start,** once the data is open and seeded: `run()`. This also re-arms alarms after a force-stop: the plugin's storage keeps the notifications, but the system alarms are gone.
- **On `database.changes()`:** `followChanges` runs only on `{units, cells, levels}`, so a cell entered, changed or corrected, a unit archived or deleted, or a level edited triggers a run. Never on `{cellNotifications}` alone, which would loop.
- **After an import (M11):** `run()`.
- Recommended in addition (O7): when the app comes back to the foreground, and on a change of language.

What wave 4 must call:
- construct the scheduler with `DiverData.database()` (or E's replacement), `CellRulesData.currentCellTypes()`, `notificationsOfThisPlatform()` and a `CellReminderTexts` built from `AppLocalizations` of the current locale;
- `run()` at start; `followChanges(db.changes(), onError: log by type)`;
- `releaseUnit(id)` before every `deleteUnit`;
- route `notifications.touches` through `unitOpenedBy` to the unit screen;
- show the explanation when `report.wantsPermission`, then `askPermissionAndRun()`.

### 4.6 What depends on the device probe (Android 16, the alarm after `adb reboot` before launch)
- **The scheduler's logic does not depend on it.** If the boot receiver does not re-arm, the plugin storage still lists the notification as pending. At the next opening, the row reads "Tc, M1, still pending" and is shown at once, and future rows are re-armed by the rescheduling of every run.
- **What does depend on it:**
  - the gate's device test (wave 4);
  - whether a notification arrives on its day without the app being opened after a reboot;
  - O1, which reads "not in `pending()`" as "fired". That rests on the plugin removing a fired notification from its storage (the fake copies `ScheduledNotificationReceiver.java`, which does so), and only a device confirms it.
- If the probe fails, the remedies are a wave 4 or plan matter: exact alarms and `workmanager` are excluded by the research.

### 4.7 Order of work
1. The planner and its decision-table tests (`Trial` with `ageLimitDates` for real).
2. The facts, the texts port, the constants and the payload codec.
3. The runner on `LocalDatabase` with a fake `CurrentCellTypes` and `FakeNotifications`.
4. `releaseUnit`, the serialisation and `followChanges`.
5. The shipped-file test with the CHK names.
6. The S1 regex line.
7. `docs/step-7/cell-reminders.md`.

**Left out, and why:**
- the explanation screen, the settings switch of uiux R6.14 (O8), and the navigation of a touch (wave 3 or 4);
- the wiring into `app.dart` or `lib/startup`, and the device test (wave 4);
- M6 timers in the others range;
- M11 import;
- a notification for a missing date, or at the limit (D40 (l) notifies the time before only).

---

## 5. The tests

These use an invented file through `Trial` unless the test says otherwise, a real database in `testFolder()` (it must clean up; see the `/tmp/ccr_db_test_*` item), `FakeNotifications(now: clock)`, and the same clock for the scheduler.

**Decision table (planner and runner):** one row per line of the table in 4.4.
- Ta with M0 to M4, Tb at 08:59 and at 09:00, Tc with M0, M1 pending, M1 fired, M2, M3 and M4, and Td with each memory. Each asserts the fake's `scheduled` and `shown` and the rows.
- Rows of O1 to O3, O5 and O6 are written after the main session decides them. Until then they are not to be named "present behaviour, not decided", which is kept for Arnaud's open questions (D40 (p)).
- **Name CHK-46 beside its sentence** on: one notification per cell and limit on `nearingFrom`; a second run on the same day or the next day shows nothing; and a new scheduler on the same database with a new fake (a restart that lost the plugin storage) reschedules the same id.

**D42 (f), each through the scheduler's own reading of `ageLimitDates`:**
- an open edge (R13.10): scheduled on 2023-12-29;
- show at once on `limitDate - 1` and nothing on `limitDate`: today is compared with `limitDate`, not the day after (README; rules.md 2.9);
- GR4 open (R13.18) and GR4 absent (R13.32): nothing;
- GR5 absent (R13.31): nothing (O4);
- GR5 open (R13.19): scheduled, `levelMayBeHigher` not empty;
- 0 months (R13.28) and 0 months with an open edge (R13.30): nothing;
- the low side (R13.22) and the low side with an open edge (R13.36): nothing;
- side, hardware or type open (R13.11, R13.16, R13.23), the option missing (R13.15), never reached (R13.29), the type unknown (R13.20): nothing;
- LV28 open with or without its date (R13.17, R13.37): nothing, named "present behaviour, not decided (Q2)".

**`nearingFrom` given never without a day:**
- walk the shipped file and the `Trial` variants over the cells and dates of R13, and assert that no `AgeDated.nearingFrom` is `AgeDayGiven(null)`;
- feed the planner an artificial `AgeDayGiven(null)` and assert nothing is scheduled.

**The texts and the importance:**
- every content given to the fake, scheduled and shown, has `channel.id == cellAgeChannelId` and `importance == defaultImportance` (D41 (j), D42 (f)), and title and body from the texts port;
- a run with texts A, then texts B: the pending title is B (D40 (l), the language of that moment).

**The time:** the scheduled `day` is `d` and the `time` is 09:00.

**The changes and the memory:**
- the sweep: a pending row number with no row is cancelled, and a key at `othersMinimum + 1` is left;
- `changeCell`: the old cell's scheduled rows are cancelled and forgotten, its shown row kept, and the new cell scheduled;
- `correctCell` with a later installation date: the old day is cancelled and the new day scheduled, under a new id;
- `correctCell` of the type: the rows of the old level key are cancelled and forgotten;
- a position corrected: rescheduled with the new facts;
- a level edited, through the fake `CurrentCellTypes` returning a changed `Trial`: the day moves;
- `deleteUnit` without `releaseUnit`: the pending numbers are swept at the next run; with `releaseUnit`, a shown notification also leaves the fake's shade.

**The permission:**
- not permitted: nothing pending, no shown row, `wantsPermission` true;
- `askPermissionAndRun` with `grantsWhenAsked`: shown or scheduled;
- `show` giving `notAllowed` never writes `shown` (D41 (l)).

**CHK-19:** name it beside "The warning is shown on the home screen, during the checklist and as a notification." on the shipped file: a cell in its month before gets a notification. The facts carry `nearingLevel`, which may also name CHK-44 beside "an info (blue) during that month, then a warning (orange) at the limit." for "none at or after the limit". The values are read from the shipped file, never typed.

**CELL-24:** beside "When a cell has no manufacture date, the warning from the manufacture date cannot be shown": no notification for the manufacture limit; once the date is typed (`correctCell`), it is scheduled.

**The trigger and the serialisation:**
- `concernsCellReminders` is true for units, cells and levels, and false for `{cellNotifications}`, `{runs}` and `{settings}`;
- `followChanges` on a `StreamController`: a burst of five changes during one run gives one following run;
- the scheduler's own writes trigger nothing.

**The payload and the failures:**
- `unitOpenedBy(opensUnit(7)) == 7`; the probe's `'fixture/unit/1'`, the empty string and `'unit/x'` give null;
- `CurrentCellTypes` throwing: `run()` throws; the next run with a good file repairs.

**One-line faults a reviewer should try:**
- `today < R` changed to `<=`;
- `reachedFrom` read in place of `limitDate` when the edge is open;
- a not-decided `nearingFrom` taken as a day;
- `AgeLevelNotDecided` scheduled;
- `mayBeHigher` dropped (the facts lose "at least");
- `isRow` removed from the sweep (timers cancelled);
- the sweep removed;
- forget before cancel;
- `remember(shown)` on `notAllowed`;
- removed cells not filtered (`removalDate` ignored);
- archived units not filtered (once O3 is decided);
- `hardwareOptions` not passed;
- level keys that are not listed left alone;
- future rows not rescheduled (language and re-arming lost);
- `cellNotifications` in the trigger filter (a loop);
- importance `high`;
- the channel id changed;
- 09:00 changed to 9:30;
- `judgeCellAge` used in place of `ageLimitDates`;
- `shownAlready` thrown out of `run()`.

**The regex line (S1):** add a case where `export 'package:timezone/...'` in a fixture text is caught.

---

## 6. Shared files and the other two tasks

**Files that are not F's and that F changes:**
- **Only** `test/platform/notifications/notifications_test.dart` L1105, the S1 line. No other task of wave 2 touches `test/platform`.
- Not changed by F:
  - `tools/check.sh`: new tests run on their own; `test_report.py` sees them; no lint applies to `lib/reminders`.
  - `pubspec.*`: no new package.
  - `tools/coverage-exclusions.txt`: every file is reached by tests on the fake.
  - `lib/data/db/**` and `local_database.dart`: no new method is needed. `forgetScheduledCellNotifications(cellId, levelKey:)` together with cancel-before-forget is enough.
  - `docs/step-7/rules.md`: unless O4 changes it, which is the main session's.
  - `docs/step-7/decisions.md`: the main session's.
  - `integration_test/**`: wave 4.
  - `lib/l10n/**`, `lib/navigation/**`, `lib/ui/**`, `lib/app.dart`, `lib/startup/**`.

**What F needs from E (the repository of units and cells):**
- **`runCellOf` stays importable at `lib/data/repositories/run_closer.dart`** through wave 2. If E moves it, both branches break at the merge. Keep the old path, re-exported, or agree that the main session fixes F's one import at the merge.
- Whatever E does to `DiverData` and `application_data.dart`, a path must remain for wave 4 to hand the scheduler a `LocalDatabase` and a `CurrentCellTypes`, which is not screen code. Examples: `OpenedData.database`, or a port of E's that F's constructor can later take.
- **Any import test that E adds for D42 (d)** (for example "only these folders import `local_database.dart`") must allow `lib/reminders/`.
- E's repository must **not** write `cell_notifications`: no `rememberCellNotification` or `forget...` calls, because the scheduler is the only writer. It must also not cancel notifications in its `deleteUnit` or `changeCell`. Wave 3 or 4 composes `releaseUnit` before `deleteUnit`.
- The `/tmp/ccr_db_test_*` leak in the README list is E's or the main session's, not F's. F's own tests use `testFolder()` and must leave nothing.

**What F needs from D (the settings and `app.dart`):**
- Nothing in wave 2. D must not wire the scheduler or the notifications into `app.dart` (wave 4).
- Later, wave 3 or 4 may need a `shared_preferences` flag "the explanation was dismissed" (uiux R6.12), and an on/off setting if O8 is taken. That is not wave 2.

**What F leaves to them:** nothing of theirs is written by F.

---

## 7. Open points for the main session (engineering and presentation, D20)

- **O1. A scheduled row whose moment has passed and that `pending()` no longer lists (the alarm fired).** Whether it was shown is unknown.
  - (a) Record `shown` without showing again.
  - (b) Show at once again (a duplicate whenever it was shown).
  - (c) Add `getActiveNotifications` to the interface (C's file, and still blind to a notification the diver swiped away).
  - **Recommend (a) together with O6.** No alarm is set without the permission, so a fired alarm fired while the permission was on. The only miss is a revocation followed by a re-grant between two runs, and the home screen still shows the warning. (b) breaks "sent once" (CHK-46) in the common case.
- **O2. A correction or an edit that moves the day into the past while the limit is not reached** (the conflict of section 3, item 1).
  - (a) Key reading (cell, limit, day): show at once whenever nothing was shown for the new day, so a second notification even if the old day was shown.
  - (b) "Not past" reading: never show for a moved past day. This needs to know the day was moved, which the table cannot tell from a new cell.
  - (c) "Nothing was shown for it" read as for the cell and the limit: show at once only when no row of (cell, limit) is shown; a future new day is always scheduled (D41 (i)).
  - **Recommend (c).** It satisfies both letters wherever they can both hold, and it is computable from the table.
- **O3. Cells of an archived unit.**
  - (a) Notify as usual.
  - (b) Treat as removed: cancel and forget the scheduled rows; resume on unarchive.
  - **Recommend (b).** The unit "leaves the home screen" (D40 (d), (k)), and uiux R6.17 says "no notification is the only place where a piece of information lives". A touch would also open a unit hidden from home.
- **O4. GR5 absent or of another form** (`AgeLevelNotDecided`, the day given).
  - (a) Schedule nothing (rules.md 2.9, README).
  - (b) Schedule it, since the day is not moved (D41 (h) read literally).
  - **Recommend (a).** `judgeCellAge` gives no warning on those days, so the home screen shows nothing, and R6.17 applies. Confirm it in decisions.md, because D41 (h) reads otherwise.
- **O5. A shown notification still in the shade when its cell is removed, or its unit archived or deleted.**
  - (a) Cancel it too (`cancel(key)` removes it from the shade).
  - (b) Leave it.
  - **Recommend (a).** uiux R6.16: "The notification is cancelled as soon as it is no longer true (the cell was changed)." The row stays `shown`, so there is no repeat.
- **O6. Alarms without the permission.**
  - (a) Set no alarm and remember nothing while `isPermitted()` is false; report `waitingForPermission`.
  - (b) Schedule anyway: the interface allows it, and the alarm fires and drops.
  - **Recommend (a).** It makes "scheduled" mean "an alarm the system can show", which makes O1 decidable and keeps D41 (l). Under (b), every fired alarm is ambiguous.
- **O7. Runs beyond those D40 (l) lists** (at start, on a change).
  - Add a run on app resume (the diver may grant the permission or change the language in the phone settings) and on a change of the language setting.
  - **Recommend both, wired in wave 4.** A run is cheap: a few cells and limits, and replacing by key is idempotent.
- **O8. The uiux R6.14 switch "cell end-of-life reminders on/off"** in the settings.
  - (a) Not in M4: Android's own per-app and per-channel switch serves.
  - (b) A `shared_preferences` key (D's store) that the scheduler reads.
  - **Recommend (a) for M4,** with a link to the system settings (presentation, wave 3). D40 does not ask for the switch.
- **O9. The channel id and the payload format.**
  - Recommend `cell-age` and `unit/<id>`, frozen once a build that notifies ships (D41 (j)).
- **O10. Where the decision table lives.**
  - Recommend `docs/step-7/cell-reminders.md`, written by F, so that the brief of wave 4 and the gate review can cite rows. It should not go in rules.md, whose rows are tied to tests by `table_sync_test`.
- **O11. The scheduler in wave 2 against the README's "Wave 4 (the scheduler)".**
  - The logic and its tests now land in wave 2, and wave 4 keeps the wiring, the device test and the release package.
  - Update the README and HANDOFF lists when the brief is cut.

---

## 8. Questions for Arnaud

None. Every open point above is behaviour or presentation (D20). Q2, Q4, R2, R4 and W1 are already open and already listed. The scheduler only follows `ageLimitDates`, and LV8 stays "present behaviour, not decided (Q2)".

---

## 9. What I did not read or could not settle

- The result of the Android 16 restart probe. It is running and unknown to me; see 4.6.
- That a fired notification leaves the plugin's `pendingNotificationRequests` on a real device. I took it from the fake's doc and from correction-review-c, not from the Java; a device confirms it, and O1 depends on it.
- I read only the headings and the "How step 7 is run" lines of plan.md. Of uiux.md I read R6.10 to R6.19 only.
- I did not read the whole of `test/platform/notifications/notifications_test.dart`, nor `test/rules/support/age_dates.dart`, nor the rest of `trial.dart` after L200 (the GR4 and GR5 fields of `Trial`). The R13 rows show that it can make each open part.
- I did not check whether `addCellType(levels: const [])` is accepted. Tests need cell types whose keys match `Trial`'s (`cell-types.CT21`, `cell-types.CT22`).
- What D and E will propose. Section 6 lists what F needs from them, to be checked against their maps.

### Critical files for implementation
- /home/arnaud/Code/universal-ccr-checklist/lib/platform/notifications/notifications.dart
- /home/arnaud/Code/universal-ccr-checklist/lib/rules/cell_age.dart
- /home/arnaud/Code/universal-ccr-checklist/lib/data/db/local_database.dart
- /home/arnaud/Code/universal-ccr-checklist/lib/platform/notifications/fake_notifications.dart
- /home/arnaud/Code/universal-ccr-checklist/docs/step-7/rules.md (section 2.9, R13)
