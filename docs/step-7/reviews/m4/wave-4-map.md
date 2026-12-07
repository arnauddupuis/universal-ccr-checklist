# M4, wave 4: map (the cell reminders wired, the permission, the texts, the touch route, the gate tests)

Read-only map of commit `f92c035` (checkout `.claude/worktrees/review-m4w2-d`). Paths are relative to the repository root. "Lx" is a line number.

## 0. Requirements and gate

- **Plan, M4 row** (`docs/step-5/plan.md` L121): "one notification per cell and per limit, when the month before the limit starts (A16) | ... A device test asserts that the notification is pending after the application starts and after a restart of the device."
- **gates.md, M4** (L27): "Device: `integration_test/cell_notification_test.dart` finds the notification pending after a start and after a restart of the device." gates.md L45: CHK-19 is proven in M4 "on the home screen and as a notification".
- **REQUIREMENTS.md, the only sentences on notifications and cell ages:**
  - L179: "We need to display a warning when the galvanic cells are nearing their end of life. The warning is shown on the home screen, during the checklist and as a notification. It starts 1 month before the limit, which seems sufficient to order new cells: an info (blue) during that month, then a warning (orange) at the limit. It applies to the three age limits (installation, manufacture, solid state). The notification is sent once per cell and per limit, when the month before the limit starts." (CHK-19, CHK-43, CHK-44, CHK-45, CHK-46)
  - L31: "Minimum Android version: Android 14.0 (API 34)."
  - L135 (CELL-24): the warning for a missing manufacture date. It is not a notification: the scheduler gives no reminder for `AgeNoDate` (cell-reminders.md L28).
  - No sentence of REQUIREMENTS.md contains "remind" in the sense of a notification. The occurrences at L100, L124, L171 and L204 to L217 are the "reminder" lists of the checklists.
- **`python3 -I tools/gate.py M4`:** "32 requirements, 2 not proven".
  - PLAT-30 and PLAT-31, REQUIREMENTS.md L37: "In the first version every pressure is typed and shown in bar, also in Imperial: the Imperial setting only changes depths to feet."
  - D44 (ae) leaves them to the review of the gate. Wave 4 has no work on them.
  - CHK-19 is named today by `test/reminders/cell_reminders_shipped_test.dart` L211 and `test/startup/home_cells_test.dart` L262.
  - CELL-24 is named today by `test/reminders/cell_reminders_test.dart` L167 and `test/startup/home_cells_test.dart` L427.
  - So D45 (q) ("the test of the home screen AND the test of the scheduler") is already met for both. Wave 4 adds an end-to-end proof of "as a notification" (W5 below).

## A. What exists today

### A.1 The scheduler: `lib/reminders/cell_reminders.dart`

| Member | Reads | Writes or cancels |
|---|---|---|
| Constructor, L98-104 | Named fields `_database: LocalDatabase`, `_cellTypes: CurrentCellTypes`, `_notifications: Notifications`, `_texts: CellReminderTexts Function()`, and an optional `now`. | Nothing. Doc L92: "One object for the life of the application: its passes never overlap." |
| `run()`, L131-140 | One pass `_pass` (L210-263): `start()`, `isPermitted()`, `pending()`, `cellNotifications()`, `cellTypes()`, the units that are not archived and their installed cells, `asTheyApplyNow()`, the clock. | Plans with `planCellReminders`, then `_take` (L265-435) applies the steps in this order: MarkShown, CancelKey, ForgetScheduled, ScheduleAgain, ScheduleNew, ShowNow, WaitForPermission. A call made during a pass shares the next queued pass (`_queued`). Returns a `CellReminderReport`. Throws after its steps when the cell types cannot be built (L261). |
| `askPermissionAndRun()`, L145-149 | | `start()`, then `askPermission()`, then `run()`. |
| `deleteUnit(unitId, delete)`, L164-172 | The row numbers of every cell of the unit, under the lock. | Runs `delete()`, then cancels those numbers (pending, and in the shade). When `delete` throws, nothing is cancelled. A cancel error goes on to the caller, with the deletion kept. |
| `deleteCell(cellId, delete)`, L180-185 | The same for one cell. | The same. |
| `followChanges(changes, onError:)`, L203-208 | `changes.where(concernsCellReminders)`: units, cells, levels, catalogue (cell_reminder_facts.dart L81-90). | Calls `run()`; the error goes to `onError`. |
| Error of the phone after a row was remembered: `onThePhone`, L312-331 | | `cancel(id)` at L321, its error ignored; then `forgetScheduledCellNotifications(cell, level)` at L325; then rethrow. D49 (b): no test holds this order. |

`CellReminderReport` (L28-90) has: `permitted`, `scheduled`, `shownAtOnce`, `markedShown`, `cancelled`, `waitingForPermission`, and `wantsPermission` (L63) = `!permitted && waitingForPermission > 0`.

### A.2 The facts: `lib/reminders/cell_reminder_facts.dart`

- Channel `cellAgeChannelId = 'cell-age'` (L26), with importance `defaultImportance` (L31).
- Reminder time `ClockTime(9, 0)` (L37).
- `opensUnit(unitId)` gives `'unit/<id>'` (L57). `unitOpenedBy(opens)` reads it back as an int or null (L71-74).
- `CellReminderFacts` (L95-171) has: unitId, unitName, cellId, position, typeKey, levelKey, quantity, day, level, levelMayBeHigher, limitDate, reachedFrom (an `AgeDay`), editedByUser.
  - **It has no number for the limit and no name for the cell type.**
- `CellReminderTexts` (L176-188): `channelName`, `channelDescription`, `title(facts)`, `body(facts)`.
- `cellReminderContent` (L200-210).

### A.3 Where the number and the payload come from

- **Number:** `remember()` (cell_reminders.dart L278-292) calls `rememberCellNotification` (local_database.dart L2476), which returns the row id. The id is AUTOINCREMENT between 1 and 1,999,999,999 (database.md L58, D41 (f)). It becomes `NotificationKey(id)`.
- **Payload:** `opensUnit(facts.unitId)` in cellReminderContent L208. `PluginNotifications` gives it as `payload` (plugin_notifications.dart L180, L203).
- **A touch** comes back through `_touched` (L102-115) and `NotificationTouch.opens`. The touch that launched the application is read in `start()` (L94-98).
- `touches` is a single-subscription stream (notifications.dart L382-385: "One listener only").

### A.4 The notification interface: `lib/platform/notifications/`

- **`Notifications`** (notifications.dart L343-386): `start`, `isPermitted`, `askPermission`, `schedule` (returns `ScheduleOutcome`), `show` (returns `ShowOutcome`), `cancel`, `cancelAll`, `pending`, `touches`.
  - There is **no** method for the shade (the notifications shown now) and **no** link to the settings of Android.
- **`NotificationKey`** ranges are at L59-71.
- **`notificationsOfThisPlatform()`** (plugin_notifications.dart L15-18): `PluginNotifications` on Android, `FakeNotifications` elsewhere.
- **The plugin offers both missing calls:**
  - `AndroidFlutterLocalNotificationsPlugin.getActiveNotifications()` (pub cache, `platform_flutter_local_notifications.dart` L103);
  - `openAppNotificationSettings()` (same file L634; Java `FlutterLocalNotificationsPlugin.java` L2540-2570).
- **`FakeNotifications`** (fake_notifications.dart): `permitted` is false by default (L21); `grantsWhenAsked`, `timesAsked`, `launchedBy`, `fire()` (L136) and `touch()` (L149) let a test play the phone.

### A.5 The start-up: `lib/startup/start_up.dart` L106-168

The order:
1. `DeferredLog`.
2. `DatabaseApplicationData(location, shippedFiles, log, now)` (L122-127). It does no I/O; `open()` is memoised (application_data.dart L174).
3. `runWithErrorHandlers`.
4. `ensureInitialized`, then `_attachFileLog` (not awaited).
5. `log 'Application started'`.
6. `runApp(UniversalCcrChecklistApp(settings, data, log, locale, settingsReadTimeLimit))` (L147-155).

`StartedApplication` (L23-59) gives `handlers`, `log`, `ready`, `logAttached` and `data`. There is no notifications parameter and no scheduler.

`OpenedData` (application_data.dart L97-135) holds `database` and `currentCellTypes`, which is what the scheduler is built from. It is never handed to a screen.

### A.6 The application: `lib/app.dart`

- Providers (L133-175): AppLog, SettingsRepository, ShellSettings (`..load()`), DisclaimerViewModel, ApplicationData, DiverData, AppDay, AppNavigator, `Provider<DiverDeletions>(create: RepositoryDeletions(...))` (L159-161), HomeViewModel.
- `MaterialApp.builder` is `DisclaimerGate(child: navigator!)` (L200). The builder sits inside `Localizations`.
- The navigator key is `AppNavigator.key` (L195).

### A.7 Deletions, navigation and forms

- **`lib/ui/common/diver_deletions.dart`:**
  - interface `DiverDeletions` (L35-42);
  - `RepositoryDeletions` (L49-62), which only `lib/app.dart` may build (D53 (c), enforced by the wall);
  - `runDeletion({through, delete, log, afterKept})` (L72-88): an error after the deletion was kept is logged as a warning and not thrown (D51 (k)).
- **`lib/navigation/app_navigation.dart`:** `AppNavigator.openUnitFromNotification(unitId)` (L178-187) uses `pushNamedAndRemoveUntil(UnitsRoutes.unit, until home)` and returns false when there is no navigator yet.
- **Forms with unsaved input** are guarded by `PopScope` (`UnsavedFormGuard`, `lib/ui/units/units_parts.dart` L389-421; `level_dialog.dart` L206).
  - **`removeRoute` does not consult `PopScope`:** the present `openUnitFromNotification` would drop unsaved input silently, against D44 (z).

### A.8 Settings and texts

- **Settings:** `lib/ui/settings/settings_screen.dart` L99-103 shows `settingsRemindersHeader` and `settingsRemindersText` only.
- **`lib/l10n/app_en.arb`:**
  - `settingsRemindersHeader` (L543) is "Cell age reminders".
  - `settingsRemindersText` (L547) is "The application sends a notification when a cell nears one of its age limits. Notifications are turned on or off in the settings of Android; without them, the warnings stay on the home screen."
  - **No key exists for a reminder's title or body, its channel, or the permission.**
  - Reusable keys: `warningLevelInfo`, `warningLevelWarning`, `warningLine`, `warningAtLeastLine` (L132-160), `cellEditedLevel`.
  - The `cellAgeNearing*` keys need a `{limit}` count, which `CellReminderFacts` does not carry.
  - `CalendarDate.format()` writes YYYY-MM-DD in every language (calendar_date.dart L100-101).

### A.9 The wall

Files: `test/data/repositories/wall.dart`, `screens_reach_the_repositories_test.dart`, `..._fixtures.dart`.

- The screens are every file of `lib/` except `lib/data/{db,repositories,seeding}`, `lib/startup`, `lib/reminders` and `lib/main.dart` (test L92-139; database.md L280).
- `lib/app.dart` is a screen. No screen imports `lib/reminders`, nor any file of `lib/startup` other than `application_data.dart` (database.md L281).
- Fixture p4 copies `lib/app.dart` (fixtures L136-152) and expects `'11 buildsDeletions RepositoryDeletions'` at a line counted from `appChangeStart` (L1214). It moves when app.dart changes.
- m20, the dead branch, is `case TopLevelVariableElement()` (wall.dart L537-538).
- database.md L291 already describes the wave-4 wiring with no exception in the wall (D53 (d)).

### A.10 The manifest

`android/app/src/main/AndroidManifest.xml`:
- L6: one `uses-permission`, `RECEIVE_BOOT_COMPLETED`.
- L37-45: two receivers, both `exported="false"`. `ScheduledNotificationBootReceiver` listens to BOOT_COMPLETED, MY_PACKAGE_REPLACED and the two QUICKBOOT_POWERON actions.
- One exported activity.
- `tools/check.sh` L56-68 pins this source manifest:
  - L61-62: exactly one permission;
  - L63-66: exactly the two receivers, neither exported;
  - L67: no service, provider or activity-alias;
  - L68: one `exported="true"`.
  - L55 refuses INTERNET (PLAT-07).
  - L50-53 say that the **merged** manifest is read on a built package by the device run.
- The plugin's own manifest (`~/.pub-cache/hosted/pub.dev/flutter_local_notifications-23.0.4/android/src/main/AndroidManifest.xml`) adds `VIBRATE` and `POST_NOTIFICATIONS`. So the merged manifest asks for POST_NOTIFICATIONS without any change by us.

### A.11 Tests today

- `test/reminders/`: plan, scheduler, open parts, shipped. `support.dart` has `Bench`, `FixtureTexts`, `FixtureCellTypes`, `CountingNotifications` and `RecordingNotifications`; the last has a `beforeCall` hook that can read the database, at L378-383.
- `integration_test/cell_notification_test.dart` (L1-143) is the wave-1 probe. It schedules key 2,000,004,242 through `notificationsOfThisPlatform()`, with the dart-defines `CELL_NOTIFICATION_PROBE_KEEP` and `CELL_NOTIFICATION_PROBE_PHASE=after-restart`.
- `tools/check.sh` L169 runs `integration_test` on Linux, through `FakeNotifications`.

## B. What wave 4 must build

### W1. One scheduler for the process, built by the start-up
**Behind it:** D45 (s) "one scheduler for the process"; D55 (b) "The deletions use the ONE scheduler of the application, the one that runs the passes"; D53 (d).

**New file `lib/startup/cell_reminders_wiring.dart`.** It holds one class, for example `StartedReminders implements DiverDeletions, CellReminders` (CellReminders is the frame interface of W3).
- It is built in `startApplication` right after `data`, with `data`, `notifications` and `log`. It does no I/O in its constructor.
- It holds `late final Future<CellReminderScheduler> _scheduler = data.open().then((o) => CellReminderScheduler(database: o.database, cellTypes: o.currentCellTypes, notifications: _notifications, texts: () => CellReminderTextsOf(lookupAppLocalizations(_shown!))))`.
- It keeps the language shown in a field. No `BuildContext` is captured (D45 (s)).

**`startApplication` gains:**
- `Notifications? notifications` (default `notificationsOfThisPlatform()`), for the tests;
- `StartedApplication.reminders`, the wiring object, so that the gate test can read the reports.

**The wiring exposes, for the code that is not a screen, a stream of the `CellReminderReport` of each pass** (the gate test reads it), and `stop()`, which cancels `followChanges` and waits for the pass in progress. Tests that close `data` (`durable_saving_test.dart`, `start_up_data_test.dart`) call `stop()` first.

**Tests:** `test/startup/cell_reminders_wiring_test.dart` (new). See W5.

**What can go wrong:**
- A second scheduler, made by a factory per call (wave-3-last-round-review-g-wall.md L80).
- A pass that runs before the language is known.
- A pass still running while a test closes the database.
- **Log entries added at start break the counts of the start tests** (D45 (a): "four at a start whose store cannot be read"). The wiring logs only failures, by type (D7), with fixed sentences, and nothing per pass.

### W2. Deletions through the scheduler
**Behind it:** D45 (o); D51 (k) "a call returns normally once the deletion is kept: wave 4 logs an error of the phone that comes after"; D53 (d); D55 (c) "The start-up always hands the deletions over: the fallback to the plain repository in lib/app.dart must not let wave 4 forget the scheduler in silence (a required parameter in production, or a test of the start)".

**Code:**
- `StartedReminders.deleteUnit(id)` is `runDeletion(through: (d) async => (await _scheduler).deleteUnit(id, d), delete: () async => (await data.units()).deleteUnit(id), log: log, afterKept: '<fixed sentence>')`. `deleteCell` is the same.
- `UniversalCcrChecklistApp` gains `DiverDeletions? deletions`. The provider becomes `deletions ?? RepositoryDeletions(...)`, still built only in app.dart (D53 (c)).
- `startApplication` always passes the wiring object.

**Tests (W5):**
- A started application (`startApplication` over temporary folders and `FakeNotifications(permitted: true)`) provides a `DiverDeletions` that is the start-up's, not `RepositoryDeletions`. This is the "test of the start" of D55 (c).
- `deleteCell` through it, with the **real** `UnitsRepository.deleteCell`: pending and shown keys are cancelled.
- A refused deletion (`DiverRefusedException`: a checklist in progress, recorded values) cancels nothing and rethrows.
- A `cancel` that throws after the deletion was kept is logged once as a warning, by type, and the call returns normally.
- `deleteUnit` the same.

**What can go wrong:**
- `_scheduler` fails because the data cannot be opened. `through` then throws before `delete`, and the error is rethrown, as `RepositoryDeletions` does today (`ApplicationDataException`).
- A deletion waits for a pass in progress (`_exclusive`). A pass that never ends (the phone never answers) blocks the deletion. This is accepted; say it in database.md.

### W3. The frame interface and the runner below MaterialApp
**Behind it:**
- D45 (c): "Wave 4 runs the scheduler from a widget below MaterialApp that follows the language shown, once the settings are loaded."
- D43 (ac): foreground and change of language.
- D40 (l): "Everything is scheduled again at each start, in the language of that moment."
- D55 (a): "the permission for the reminders reaches a screen the same way as the deletions: an interface of the frame, implemented by the start-up over the scheduler".
- shell-settings.md L74-79: `ShellSettings` gives no signal when the phone changes its language. Use `Localizations.localeOf` in `didChangeDependencies`, after `load()`.

**New `lib/ui/common/cell_reminders.dart`** (a screen file; it imports no `lib/reminders`). Proposed shape:
```dart
enum ReminderPermission { unknown, permitted, notPermitted }
final class ReminderStatus { final ReminderPermission permission; final int waiting; bool get wantsPermission; }
abstract interface class CellReminders {
  ValueListenable<ReminderStatus> get status;
  Future<void> run(Locale shown);          // a pass in the language shown
  Future<void> askPermission();            // after the sentence, on the diver's action; then a pass
  Future<void> openSystemSettings();       // R6.14, D44 (r)
  Stream<int> get unitsTouched;            // unitOpenedBy(touch.opens), nulls dropped
}
final class NoCellReminders implements CellReminders { ... }  // default for widget tests
```

**New `lib/ui/common/cell_reminders_runner.dart`:** a `StatefulWidget` with a `WidgetsBindingObserver`. `lib/app.dart` L200 becomes `builder: (context, navigator) => CellRemindersRunner(child: DisclaimerGate(child: navigator!))`. It:
1. awaits `context.read<ShellSettings>().load()`, then calls `run(Localizations.localeOf(context))`;
2. in `didChangeDependencies`, runs again only when `localeOf` differs from the last one;
3. on `AppLifecycleState.resumed`, runs;
4. listens to `unitsTouched` (W6).

The runner never awaits in `build` and catches nothing: the wiring logs.

**`StartedReminders.run(locale)`:**
- sets `_shown`;
- `await (await _scheduler).run()`;
- updates `status`;
- **after its first pass**, subscribes `followChanges((await data...).database.changes(), onError: log by type)`. That subscription is made inside the wiring (it holds `OpenedData`), so no stream of the layer reaches a screen.

**`UniversalCcrChecklistApp`** gains `CellReminders? reminders` (default `NoCellReminders()`) and a `Provider<CellReminders>`.

**Tests:**
- `test/startup/cell_reminders_wiring_test.dart` (a started application on `FakeNotifications`):
  - the first pass comes only after `ShellSettings` has loaded: with a store whose reads block, no pass before the time limit;
  - one pass at start;
  - a change of the language setting gives a pass whose scheduled content is in the new language (compare with `lookupAppLocalizations(fr)`);
  - `resumed` gives a pass;
  - a write on a cell gives a pass (`followChanges`);
  - every pass goes through one scheduler (`RecordingNotifications`, passes never overlap).
- `test/ui/common/cell_reminders_runner_test.dart` with a fake `CellReminders`: the locale handed over, nothing run before load, `resumed`.

**What can go wrong:**
- `didChangeDependencies` fires on a change of theme too. Compare locales.
- A pass on the change signal before the first locale is known. Subscribe only after the first run.
- On Linux (check.sh's integration run) the fake is not permitted: passes run and report `wantsPermission`. That is harmless.

### W4. The permission: one sentence, then the system dialog
**Behind it:**
- D40 (l): "The permission is asked when the first notification would be scheduled, after one sentence of explanation, and the application is whole without it."
- D43 (w): "the scheduler reports how many reminders wait for the permission, so that a screen can explain and ask".
- D44 (r): "the link to the settings of Android and the permission come with wave 4".
- D56 "Kept": "the sentence of the settings on the reminders says that the application notifies, which is true once the scheduler is wired: wave 4 makes it true or changes it before any build".
- uiux R6.12 (`docs/step-5/research/uiux.md` L1028): "Ask it from a user action ... If the user dismisses the explanation, do not show the system dialog."
- R6.14 (L1030): a link to the system notification settings.

**Which screen and when (PROPOSAL, the decisions do not say):**
- **The screen of a unit** shows a `NoticeBox`, in the information style, with the sentence and two buttons, "Allow notifications" and "Not now", while `status.wantsPermission` holds. That is the moment "the first notification would be scheduled": the pass that follows the write of a cell reports it. The diver lands on the unit after entering or changing a cell (D44 (ab)).
- "Allow" calls `askPermission()`, which runs the system dialog and then a pass that shows what waited (D41 (l)).
- "Not now" hides the notice until the next start, kept in memory with no storage. It never shows the system dialog (R6.12).
- **The settings, section "reminders"** (D44 (q) order):
  - the sentence rewritten (D56);
  - one line of state (allowed / not allowed);
  - when not allowed, an "Allow notifications" button that calls `askPermission()`;
  - always a row "Notification settings of Android" that calls `openSystemSettings()`.

**After a refusal (PROPOSAL):** the application asks nothing more by itself. The notice stays hidden for this run. The settings keep the button and the link: Android may not show its dialog again after repeated refusals, and the link then serves.

**Platform:** add to `Notifications` `openSettings()` (plugin: `_android.openAppNotificationSettings()`; fake: a counter) and `active()` (W8). No new package.

**Files:**
- `lib/ui/units/unit_screen.dart` (the notice);
- `lib/ui/settings/settings_screen.dart` (the section), and `settings_view_model.dart` only if the state goes through it (reading `context.watch<CellReminders>().status` directly is enough);
- the `.arb` files (W7).

**Tests:**
- widget tests with a fake `CellReminders`: the notice shown only while `wantsPermission`; "Not now" leads to no `askPermission`; "Allow" calls it once;
- the settings: the state line, the button, the link;
- through a started application on `FakeNotifications(grantsWhenAsked: true)`: `timesAsked == 1`, then the reminder is scheduled;
- a fresh install reaches home with `timesAsked == 0` (R6.12);
- the screen cases of `test/ui/screen_cases/` (D51 (g): every screen in a case, at 200%);
- screen-reader order (D56 (a)).

**What can go wrong:**
- A dialog before "Accept": impossible, because the unit screen and the settings are under the gate (D9).
- Asking at first launch, against R6.12.

### W5. The wiring test
**Behind it:** D45 (s): "a test of the wiring with the real cell types as they apply now, an edit set aside included"; README "Kept", wave 4: "with the real deleteCell".

**File:** `test/startup/cell_reminders_wiring_test.dart`. It runs over a real `DatabaseApplicationData` in a temporary folder with the shipped files (as `test/startup/application_data_test.dart` does).
- A unit and a galvanic cell installed today lead to one pending reminder whose key is the row id, whose `opens` is `unit/<id>`, and whose day is `nearingFrom` of `ageLimitDates` on `currentCellTypes().asTheyApplyNow()`. The test computes the day; it types no domain number.
- An edit of a level moves the day: a pass on the change signal, a new key.
- **An edit set aside** (the shipped level changed after the edit, D41 (d)) schedules from the shipped level.
- Name CHK-19 with its sentence, for the part "as a notification", end to end. The month itself is already proven on the shipped file.
- Add the deletion cases of W2.

### W6. The route of a touch
**Behind it:**
- D40 (l): "A touch on a notification opens the unit of the cell."
- D43 (ae): `unit/<id>`, frozen.
- D51 "Kept": "how the opening of a unit from a notification meets a form with input that is not saved (D44 (z))".
- D44 (z): "Leaving a form with input that is not saved asks first."

**Code:**
- The wiring listens **once** to `notifications.touches` (single subscription) and maps it through `unitOpenedBy`. It calls `notifications.start()` at its first `run`, which delivers the touch that launched the application.
- The runner calls `context.read<AppNavigator>().openUnitFromNotification(id)`. When that returns false, it retries in a post-frame callback.
- **Change `AppNavigator.openUnitFromNotification` (app_navigation.dart L178-187).**
  - Today it removes the routes, which drops unsaved input without asking, because `PopScope` is not consulted on removal.
  - PROPOSAL: push the unit **on top** of what is shown (`pushNamed`), so that a form keeps its input and back returns to it. Do nothing when the top route is already `/unit` with the same `UnitRoute`.
  - The doc of L168-177 ("the stack is [home, unit]") and its test change.

**Tests:**
- `FakeNotifications(launchedBy: NotificationTouch(k, 'unit/<id>'))`: after Accept, the unit screen is on top.
- A touch while a form holds typed input: the unit is on top, and after back the form still holds the input.
- A touch whose `opens` is not `unit/<id>` opens nothing.
- A unit that is gone: the unit screen shows its "gone" state (`commonGoneUnit`, D45 (f)).
- A touch while the disclaimer is shown: the unit is pushed under the gate and seen after Accept (D9).

**What can go wrong:**
- A shade notification of a deleted unit whose number is given again (D48 (d)). The deletion cancels shade notifications (W2), so only the crash window of cell-reminders.md L145 remains. Accept it.

### W7. The texts (five .arb files)
**Behind it:** D40 (o): "Every new text of M4 is a draft in the translation files"; D44 (a), keys after an anchor of their own with a prefix; `test/l10n/translation_drafts_test.dart` and `arb_keys_test.dart`; check.sh L139-141, the same keys in all five files.

**Code:**
- The adapter `CellReminderTextsOf implements CellReminderTexts` in `lib/startup/cell_reminder_texts.dart`. It is code that is not a screen; lib/reminders stays word-free.
- The body is `warningLine(levelWord(facts.level), sentence)`, or `warningAtLeastLine` when `levelMayBeHigher` is not empty. A notification has no colour, so the level word carries the level, as the home screen does.
- The date shown is `reachedFrom` when it is `AgeDayGiven`; otherwise the `NoDate` sentence. When `editedByUser`, `cellEditedLevel` follows the sentence, as cell_age_warnings.dart L151 does when there is no number.
- **There is no number of the limit:** the facts do not carry it (A.2). See E5.

The keys below are all DRAFT, English only. fr, es, de and pl are the implementer's drafts, marked as the others are. Sources: REQUIREMENTS.md L179 and the decisions quoted.

| Key | DRAFT English | Built from |
|---|---|---|
| `reminderChannelName` | Cell age reminders | settingsRemindersHeader; uiux R6.15 (channel name, translated) |
| `reminderChannelDescription` | A notification when an O2 cell nears one of its age limits. | L179 "nearing their end of life"; D40 (l) |
| `reminderTitle` {unit}{position} | {unit}: cell {position} nears its end of life | L179 "nearing their end of life" |
| `reminderNearingInstallation` {date} | On {date} it reaches its age limit from its installation. | L179; D51 (i), date first |
| `reminderNearingManufacture` {date} | On {date} it reaches its age limit from its manufacture. | L179 "the three age limits" |
| `reminderNearingInstallationNoDate` | It nears its age limit from its installation. | D41 (h), the day not decided |
| `reminderNearingManufactureNoDate` | It nears its age limit from its manufacture. | as above |
| `reminderPermissionExplanation` | To be told when a cell nears one of its age limits, allow the application to send notifications. Without them, the warnings stay on the home screen. | D40 (l) "one sentence of explanation"; R6.12, R6.13 |
| `reminderPermissionAllow` | Allow notifications | R6.12 |
| `reminderPermissionNotNow` | Not now | R6.12 |
| `settingsRemindersText` (rewritten, D56) | When notifications are allowed, the application sends one when a cell nears one of its age limits. Without them, the warnings stay on the home screen. | L179; D40 (l); D56 Kept |
| `settingsRemindersAllowed` | Notifications are allowed. | D44 (r) |
| `settingsRemindersNotAllowed` | Notifications are not allowed. | D44 (r) |
| `settingsRemindersAllow` | Allow notifications | D44 (r) |
| `settingsRemindersAndroid` | Notification settings of Android | R6.14; D44 (r) |

The solid state limit is a limit "from its installation" (LV7, map.md L47), so two quantities cover the three limits.

After the merge, one `content-drafter` puts the new keys on `docs/content/app-texts.md` (D40 (o)). They are not sent to Arnaud.

### W8. The platform additions
- `Notifications.openSettings()` and `Notifications.active()` (the notifications in the shade, through `getActiveNotifications`), in the plugin and in the fake (`shown`).
- `active()` is used by the device test only (D45 (p)). The scheduler does not use it in M4: "No behaviour changes for them" (cell-reminders.md L164).
- Tests go in `test/platform/notifications/notifications_test.dart`. The "export" line of the import test is already there (L1142-1156).

### W9. The wall, with no exception
**Behind it:** D53 (d), D55 (d).
- No change of rule:
  - `lib/app.dart` imports `lib/ui/common/cell_reminders.dart` and `cell_reminders_runner.dart`, both screens that import nothing of `lib/reminders`;
  - `lib/startup/*` imports `lib/reminders`, `lib/platform`, `lib/l10n` and `diver_deletions.dart`, as code that is not a screen;
  - a screen cannot import `cell_reminders_wiring.dart` (database.md L281).
- Fixtures, D55 (d):
  1. `call` torn off a type parameter bounded by a function type, in the fixture of what is allowed (so that n7 fails);
  2. **p4**: compute its expected line from the copy (the line of `RepositoryDeletions(` relative to `appChangeStart`) in place of the literal `11` at fixtures L1214, so that it no longer moves with app.dart;
  3. remove the dead branch m20 (wall.dart L537-538), or comment it.
- database.md: correct "`lib/app.dart` is read as a screen with no exception" (L280). It builds `RepositoryDeletions` as the fallback (review remark).

### W10. The order "cancel, then forget"
**Behind it:** D49 (b).
- **Test** in `test/reminders/cell_reminders_test.dart`, group "the phone fails after a reminder was remembered": `schedule` throws, and `RecordingNotifications.beforeCall` on `cancel <key>` reads the database. The row of that cell and level is still there (`scheduled`). A swap of the two calls then fails this test.
- **One sentence** in cell-reminders.md §3: two failures where the cancel succeeds and the forget fails leave the row scheduled with no alarm. The next pass reads it as fired once its moment passes (D43 (x)), so the reminder is lost; before its moment the pass repairs it.

### W11. The integration test of the gate
`integration_test/cell_notification_test.dart`, rewritten as section D says. On Linux (check.sh L169) the default phase runs through `FakeNotifications`.

### W12. The documents
- cell-reminders.md §5:
  - L146 (permission) goes through `CellReminders` (D55 (a));
  - L131-148, the wiring as built;
  - one scheduler shared with the deletions (D55 (b)).
- database.md L291 and L307, the same.
- shell-settings.md L79 ("Recommended for wave 4") becomes "as built".

## C. Proposed cut

The honest answer is **one code task (J), then one small task (K)**. Everything hangs on `lib/app.dart`, `test/support/app_fixtures.dart` (`startApp`, which builds the whole application for the screen tests) and the frame interface. Running them in parallel buys little.

| Task | Items | Files (owner) |
|---|---|---|
| **J, the wiring** | W1, W2, W3, W5, W6, W8, W9, W10, W11, W12; W7 for the `reminder*` text keys only | `lib/startup/start_up.dart`, `lib/startup/cell_reminders_wiring.dart` (new), `lib/startup/cell_reminder_texts.dart` (new), `lib/app.dart`, `lib/ui/common/cell_reminders.dart` (new), `lib/ui/common/cell_reminders_runner.dart` (new), `lib/navigation/app_navigation.dart`, `lib/platform/notifications/{notifications,plugin_notifications,fake_notifications}.dart`, the five `.arb` files (keys after the anchor `@cellAgeReachedNoLimit`, prefix `reminder`, except `reminderPermission*`), `test/startup/*` (new wiring test; `start_up_test`, `start_up_data_test`), `test/support/app_fixtures.dart`, `test/navigation` or `test/app_frame_test.dart` (the touch), `test/platform/notifications/notifications_test.dart`, `test/data/repositories/{wall.dart,screens_reach_the_repositories_fixtures.dart,screens_reach_the_repositories_test.dart}`, `test/reminders/cell_reminders_test.dart`, `integration_test/cell_notification_test.dart`, `integration_test/durable_saving_test.dart` (only `stop()` before `close`), `docs/step-7/{cell-reminders,database,shell-settings}.md` |
| **K, the permission and the settings** (cut from main once J is merged) | W4, and W7 for the `reminderPermission*` and `settingsReminders*` keys | `lib/ui/units/unit_screen.dart` (plus `unit_view_model.dart` only if needed), `lib/ui/settings/settings_screen.dart` (plus `settings_view_model.dart` if needed), the five `.arb` files (keys after the anchor `@settingsRemindersText`), `test/ui/units/*`, `test/ui/settings/*`, `test/ui/screen_cases/{units_cases,settings_cases}.dart` |

- **The order is sequential: J, then K.** K needs J's `CellReminders`, its provider in app.dart and `startApp` providing it.
- **Option for parallelism:** the main session first commits on main, verbatim, `lib/ui/common/cell_reminders.dart` (the interface and `NoCellReminders`), the `reminders` parameter with its provider in app.dart, and the parameter of `startApp`. J and K then run at the same time, and the `.arb` files merge on separate anchors. This saves only K's length, and it is code written by the main session.
- **A third task is not worth it.** W9 and W10 alone are under 50 lines, but W9's p4 moves with J's app.dart.

## D. What the device test and the release package need

### D.1 What the code must expose (J)
- `startApplication(notifications: ...)`.
- `StartedApplication.reminders`, with a stream of `CellReminderReport` and `stop()`.
- `StartedApplication.data.open()`, which already exists; the test is not a screen.
- `Notifications.active()`.
- One printed line per phase, in the style of the wave-1 probe (L125-134): `CELL REMINDER GATE: phase P, key K, row state S, day D 09:00 in zone Z, epoch ms E, permitted B, report {...}, active [...]`.
- The test uses the real folders (`ApplicationSupportDatabaseLocation`, `ApplicationSupportLogDirectory`, `SharedPreferencesSettingsStore`), so that the data survives between phases with `--no-uninstall`.
- It adds the unit and a galvanic cell from `cellTypesOffered()`, installed today, and reads the day from the row of `cellNotifications()`. No domain number is written in the test.
- The phases are selected by `--dart-define=CELL_REMINDER_PHASE=...`. The wave-1 key range of 2,000,000,000 and above is no longer needed, since the gate test uses real rows (database.md L398).
- **Prerequisite** (device-probe-of-the-restart.md L81, README L81): a detached checkout must first generate the drift code and `assets/checklists/`, by the steps of `tools/check.sh`.

### D.2 The sequence for "pending after a start and after a restart"
Run on Android 16 (API 36), Genymotion Cloud. Also on an API 34 instance if one is available (cell-reminders.md L124; REQUIREMENTS L31). `$P` = `io.github.arnauddupuis.universalccrchecklist`.

0. **Prepare.** The device holds no `$P` (`pm list packages $P` is empty). Read `adb shell date` and the zone.
1. **Phase `without-permission`** (`flutter test integration_test/cell_notification_test.dart -d <serial> --no-uninstall --dart-define=CELL_REMINDER_PHASE=without-permission`).
   - It adds a unit and a cell and waits for the first report.
   - Expect: `permitted false`, `waitingForPermission ≥ 1`, no pending key of the row range, no row `scheduled` (D43 (w)).
2. **Grant the permission:** `adb shell pm grant $P android.permission.POST_NOTIFICATIONS`. Check `dumpsys package $P` for `POST_NOTIFICATIONS: granted=true`.
3. **Phase `start`** (`--no-uninstall`). Expect:
   - report `permitted true`, `scheduled ≥ 1`, `shownAtOnce 0`;
   - `pending()` holds key K, the id of the row `scheduled`, with `opens 'unit/<unitId>'` and the title and body of the language shown;
   - print D, E and Z.
4. **Leave the stopped state** (`flutter test` force-stops; probe L58): `monkey -p $P -c android.intent.category.LAUNCHER 1`, wait 5 s, `input keyevent KEYCODE_HOME`. Then check:
   - `dumpsys alarm` shows `RTC_WAKEUP ... $P ... ScheduledNotificationReceiver origWhen=<D 09:00>` (probe L71);
   - `run-as $P cat shared_prefs/scheduled_notifications.xml` shows `"id":K`.
5. **Restart.** Run `adb reboot`. The adb link is lost: run `gmsaas instances adbconnect <uuid>` for the new serial (probe L77-79). Wait for `sys.boot_completed` 1, then 60 s.
6. **Before any launch:**
   - `dumpsys alarm` shows the alarm of `ScheduledNotificationReceiver` with origWhen = D 09:00 (E ms);
   - logcat shows `Start proc ... for broadcast {.../ScheduledNotificationBootReceiver}` and no `top-activity` (probe L90).
   - The request code is not printed on Android 16 (probe L133), so the alarm is matched by package, receiver and time.
7. **Phase `after-restart`** (no `--no-uninstall` needed unless a later phase follows).
   - First, **before starting the application**, it reads `pending()` through a fresh `notificationsOfThisPlatform()`: K is still listed.
   - Then it starts the application. Expect: report `scheduled ≥ 1`, `markedShown 0`, `shownAtOnce 0`; K is still pending under the same key (ScheduleAgain); the row is still `scheduled`.
   - Then it deletes the unit through `started.reminders` as `DiverDeletions`: K is no longer pending (W2 on a device).
8. Read `dumpsys notification --noredact`: the channel `cell-age` with `importance=3` (DEFAULT, D41 (j)) once a notification was posted. If none was posted, write "not observed".
9. Stop the instance (`gmsaas instances stop`), and check that `instances list` is empty.

### D.3 The two sequences of D45 (p)
These are observations, not assertions. They need a reminder whose alarm rings while the application is not running.

- **Phase `soon`:** the test searches, with `ageLimitDates` on the current file, an installation date whose `nearingFrom` is **tomorrow**. It types no number. The alarm is then tomorrow at 09:00. It runs with the permission and `--no-uninstall`. Then leave the stopped state (step 4).
- **Moving the clock past the moment:**
  - the device-tester tries `adb root` and then `date`, or `adb shell cmd alarm set-time <ms>`, and reports which worked;
  - neither command was checked on this image; if none works, the two sequences are reported as "not run".
- **Sequence 1, shown, withdrawn, granted:**
  1. move the clock past 09:00 with the permission on;
  2. `dumpsys notification --noredact | grep $P` shows id K, and `scheduled_notifications.xml` no longer has K;
  3. `pm revoke $P android.permission.POST_NOTIFICATIONS`, then dumpsys notification: is K still in the shade?
  4. `pm grant`;
  5. phase `observe`: print `active()` before the start; start; print the report (the accepted behaviour is `shownAtOnce 1`, a second display) and `active()` after.
- **Sequence 2, the alarm rings while withdrawn, then granted:**
  1. a new `soon`;
  2. `pm revoke`;
  3. move the clock past 09:00;
  4. dumpsys notification shows no K, and K has left the plugin's storage;
  5. `pm grant`;
  6. phase `observe`: `active()` before the start (expected empty); then the report (the accepted behaviour is `markedShown 1`, `shownAtOnce 0`: never shown).
- **What the report must say:** whether `active()` before the pass tells sequence 1 (K in the shade) from sequence 2 (nothing). That is the question of D45 (p) and cell-reminders.md L164.

### D.4 The release package
- **Build:** `flutter build apk --release`, after generating the drift code and `assets/checklists/`. Read the merged manifest: `aapt2 dump xmltree --file AndroidManifest.xml build/app/outputs/flutter-apk/app-release.apk`.
- **It must show:**
  - `uses-permission` RECEIVE_BOOT_COMPLETED: ours, main manifest L6, pinned by check.sh L61-62;
  - POST_NOTIFICATIONS and VIBRATE, from the plugin's manifest (pub cache, path in A.10). These are not pinned by check.sh, which reads the source manifest only (L50-53);
  - **no INTERNET** (PLAT-07; check.sh L55 for the source);
  - the receivers `com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver` and `ScheduledNotificationBootReceiver`, both `exported=false`, the latter with BOOT_COMPLETED, MY_PACKAGE_REPLACED, QUICKBOOT_POWERON and `com.htc...QUICKBOOT_POWERON` (check.sh L63-66);
  - our own single exported component, the launcher activity (L68);
  - `minSdk 34` and `targetSdk 36` (check.sh L42-43).
- **Anything else** that the libraries add to the merged manifest (a permission, receiver, provider or service, exported or not) must be listed in the report with where it comes from. check.sh L67 refuses these in the source manifest only.

## E. Open points

### E.1 Where two decisions or documents conflict
1. **cell-reminders.md L146** tells a screen to call the scheduler, against D55 (a) and the wall. Recommendation: correct it in J (W12).
2. **`AppNavigator.openUnitFromNotification`** (frame of task G) removes routes without asking, against D44 (z). Recommendation: push on top (W6). It is presentation; Arnaud can overrule it on a build.
3. **D40 (l)** "asked when the first notification would be scheduled" against **R6.12** "from a user action". Reconciled: the sentence appears at that moment (when the report says `wantsPermission`), and the system dialog opens only from the diver's touch on "Allow".
4. **gates.md M4** "finds the notification pending after a start" against **D43 (w)** (nothing is scheduled without the permission). The device test must grant POST_NOTIFICATIONS by adb (D.2, step 2). Recommendation: add to the row M4 of gates.md "with notifications allowed; without them nothing is pending and the report asks for the permission".
5. **database.md L280** "`lib/app.dart` is read as a screen with no exception": app.dart still builds `RepositoryDeletions` as the fallback. Reword it (W9).
6. **D51 (a)**, the named exception, is replaced by **D53 (d)**: nothing to do.

### E.2 Engineering and presentation choices
1. **Required parameter or test of the start (D55 (c)).** Recommendation: keep `deletions` and `reminders` optional on `UniversalCcrChecklistApp`, with fallbacks for the widget tests, and hold the production path by a test of `startApplication` (W2). Making them required touches every test that builds the application, and `RepositoryDeletions` would then live for the tests only.
2. **Passes before "Accept".** Recommendation: run them anyway, with the runner above the gate. D40 (l) says "at each start", the disclaimer can be "do not show anymore", and a notification is not a screen (D9). The permission UI is under the gate in any case.
3. **No number of the limit in the reminder text.** Recommendation: as in W7, the reached date and the kind of limit, no count. Adding the count to `CellReminderFacts` would touch the planner and its table tests for a word the home screen already gives.
4. **A dismissed explanation.** Recommendation: kept in memory until the next start, with no new shell setting. The settings always offer the permission and the link.
5. **No log line per pass** (D45 (a) counts the log entries at start). Failures only, by type (D7).
6. **`stop()` on the wiring before closing the data** in the tests that close and restart (`durable_saving_test.dart`, `start_up_data_test.dart`).
7. **The probe of wave 1 is replaced by the gate test** in the same file, the one that gates.md names. Keep the plumbing case only as the Linux default phase.
8. **The report is lost when the cell types file cannot be built** (D45 (s), kept). The status stays as it was, and the error type is logged.
9. **`askPermission` when the data cannot be opened:** the wiring asks the phone directly (`notifications.start()` and `askPermission()`) and runs a pass only if the scheduler exists.
10. **PLAT-30 and PLAT-31** stay "not proven" for the review of the gate (D44 (ae)). This is not wave-4 code.

## F. Questions for Arnaud

None. Every point above is engineering or presentation. The texts are drafts, not sent before he asks (D40 (o)). The 09:00 is the main session's own choice (D40).

### Critical files for implementation
- /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m4w2-d/lib/startup/start_up.dart
- /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m4w2-d/lib/app.dart
- /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m4w2-d/lib/reminders/cell_reminders.dart
- /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m4w2-d/lib/navigation/app_navigation.dart
- /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m4w2-d/integration_test/cell_notification_test.dart
