# M4, task C (notification plumbing): correction round

All eight corrections are done, in two new commits on top of `edcd05b`. `tools/check.sh` exits 0 on the last commit with a clean tree. Every fault I made for a correction now fails a test, and so do the reviewer's faults A1 and A2.

## Checks
- **`tools/check.sh`**, run on `9657cf3` with a clean tree. Exit 0. Log: `/tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/d29a6742-d9e0-4921-9cc8-e204baf9f534/scratchpad/m4-c/check-6.log`. Last lines:
  ```
  CELL NOTIFICATION PROBE: key 2000004242 (request code of the alarm), 2027-01-05 09:00 in none (fake), epoch ms 1799168400000, permitted false, phase schedule, kept no
  00:24 +4: .../integration_test/cell_notification_test.dart: (tearDownAll)
  00:24 +4: All tests passed!
  PASS
  exit=0
  ```
  The coverage line: `coverage: 6873 of 7049 lines = 97.50% (minimum 85%), 78 files under lib/, 7 excluded`.
- **`python3 -I tools/gate.py M4`:** `M4: 32 requirements, 32 not proven`. This is expected: no test of this task names a requirement (D41 (m)).
- **Other commands:**
  - `flutter test test/platform`: 66 tests, all passed (there were 50).
  - `flutter test integration_test/cell_notification_test.dart -d linux`: all passed.
  - `flutter analyze lib test/platform integration_test`: no issues.
- **Commits:**
  - Started from `edcd05b`.
  - `d5e33cb`: corrections 1 to 5, the code and documentation part of 6, and 7. They touch the same three files of `lib/platform` and the same test file, so they could not be split without interactive staging.
  - `9657cf3`: corrections 6 and 8 in `integration_test/cell_notification_test.dart`.
  - Ended on `9657cf3`. No amend, no merge, no push.
- **`git status --short`:** empty.
- **Scratch folder:** `/tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/d29a6742-d9e0-4921-9cc8-e204baf9f534/scratchpad/m4-c`.
  - The fault runner is `faults-round2.py`. Its logs are `faults-round2.log` and `faults-reviewer.log`.
  - There is one copy of the project. Its `build` and `.dart_tool` folders are deleted, and `diff -r` against the worktree is clean for `lib`, `test` and `integration_test`.

## The corrections

**How the faults were run.** Each fault was made in the copy in my scratch folder, then `flutter test test/platform` was run on it (C6b ran the integration test with `-d linux`). The copy was restored after each fault.

### 1. Nothing reaches the shade without the permission (REVIEW 1): done, `d5e33cb`
- **The fake:**
  - `show()` without the permission shows nothing.
  - `fire()` takes every due notification out of the pending list, and puts it in `shown` only when `permitted`.
- **The fixture `_AndroidSide`:**
  - `show` reaches `inShade` only when permitted. Android drops what `notify` posts without the permission.
  - It has a new `fire()`. It reads the moment from the stored `scheduledDateTime` and `timeZoneName`, removes the notification from storage whatever happens, and shows it only when permitted. This is modelled on `ScheduledNotificationReceiver.onReceive` of 23.0.4.
- **The contract test is split.** It runs on both the fake and the adapter:
  - "scheduling needs no permission";
  - "without the permission nothing reaches the shade: show() says it was not allowed and changes nothing";
  - "without the permission nothing reaches the shade: a notification whose moment comes leaves the pending list and is not shown";
  - with the permission, a due notification is shown and one that is not due stays pending.
- **Faults:** each failed one test.
  - C1a (the fake's `show()` ignores the permission) failed "...show() says it was not allowed and changes nothing".
  - C1b (the fake's `fire()` shows without the permission) and C1c (a refused notification stays pending) both failed "...a notification whose moment comes leaves the pending list and is not shown".

### 2. A touch gives what the notification carries (REVIEW 2): done, `d5e33cb`
- **`Phone.touch(key)` no longer takes an `opens`.** The fixture reads `inShade[key]['payload']`, as `extractNotificationResponseMap` reads the payload from the notification's own intent. A touch on a notification that is not shown is an error of the test.
- **New contract tests** on the fake and the adapter:
  - "a touch on a notification shown at once gives back what it opens";
  - "a touch on a notification that fired after a schedule gives back what it opens".
- **Faults:**
  - The reviewer's A1 (`show()` without its payload), redone on the new text as C2a: **3 tests fail now**, among them "a touch on a notification shown at once gives back what it opens". Before this round it passed every test.
  - C2b (`schedule()` without its payload): 3 fail, among them "a touch on a notification that fired after a schedule…".
  - C2c (the fake's touch gives an empty `opens`): 3 fail.

### 3. `show()` says whether it could show (D41 (l); REVIEW 8): done, `d5e33cb`
- **`show()` now returns a new `enum ShowOutcome { shown, notAllowed }`.**
  - The adapter asks `areNotificationsEnabled` first. Without the permission it returns `notAllowed` and calls neither `cancel` nor `show` of the plugin.
  - The fake returns `notAllowed` when not `permitted`.
  - With `notAllowed` nothing changes: a pending notification of the same key stays pending.
- **Tests:** the contract test above, and the adapter test "show() without the permission does not ask the plugin to show anything".
- **Faults:**
  - C3a (the adapter skips the check of the permission): 2 fail.
  - C3b (it returns `shown` when not allowed): 2 fail.

### 4. The time zone is read at each scheduling (D41 (k); REVIEW 7): done, `d5e33cb`
- **What changed:**
  - `start()` no longer reads the zone.
  - `schedule()` reads it from `flutter_timezone` at each call.
  - `PluginNotifications.timeZoneName` is now `Future<String> timeZoneName()`. It reads the zone now, gives `Etc/UTC` for a zone the database does not know, and throws a `StateError` before `start()`.
- **New tests:**
  - "the time zone of the phone is read at each scheduling: a phone that changes zone between two schedules gets the second in its new zone". It goes from Paris to New York.
  - "the future is judged on the instant in the zone of the phone, summer time included". 09:00 in Paris is 07:00 UTC in July and 08:00 UTC in January; this is checked at one minute before and at the exact instant.
  - "a time zone that fails to be read at a scheduling fails that scheduling, and schedules nothing".
- **The cases the reviewer found right are still tested:** the moment that has passed (contract) and the zone the database does not know.
- **"A start() that fails can be tried again"** now fails through the plugin's `initialize`, since the zone is no longer read at start.
- **Fault:** C4 (the zone read once and kept) failed the test on the change of zone.

### 5. The importance of a channel is explicit (D41 (j); REVIEW 9): done, `d5e33cb`
- **A new `enum NotificationImportance`** of ours, with the seven levels that `Importance` of the plugin 23.0.4 has (`enums.dart`): `unspecified, none, min, low, defaultImportance, high, max`.
- **`NotificationChannel` has a required `importance`**, which is part of its equality.
- **The adapter maps it** in a private `_importanceOf`. No type of the plugin is in the interface. Which channel uses which level is the scheduler's.
- **Test:** "the importance of a channel is given to the plugin level for level…, and the interface offers every level the plugin has". It checks the names against `Importance.values`, and the value sent through the method channel for each level, on schedule and on show. The main schedule test also checks that `importance` is 3 (`defaultImportance`).
- **Faults:**
  - C5a (no importance given to the plugin): fails.
  - C5b (`high` mapped to `max`): fails.

### 6. The two ranges of numbers (D41 (f), (g); REVIEW 6): done, `d5e33cb` and `9657cf3`
- **`NotificationKey` has new members:**
  - `rowsMaximum = 1999999999`;
  - `othersMinimum = 2000000000`;
  - `bool get isRow`.
- **Its documentation states the two ranges.** It also says that "never shared" holds only if the caller keeps the ranges, and cancels what the table no longer holds at each start and after an import, and before a row or a cell is deleted.
- **The integration test's probe** uses `NotificationKey(NotificationKey.othersMinimum + 4242)`, that is 2000004242, and asserts `key.isRow` is false.
- **Test:** "the numbers are shared out in two ranges (decision D41 (f))…", which checks the bounds.
- **Faults:**
  - C6a (`<` instead of `<=` in `isRow`): fails.
  - C6b (the probe goes back to 4242), on the Linux integration test: fails.

### 7. A test at 09:30, and a test on the imports of the plugins (REVIEW 3, 4): done, `d5e33cb`
- **New tests:**
  - "a schedule at a time whose minute is not zero keeps its minute (09:30)";
  - "the adapter is the only file of lib/ that imports flutter_local_notifications, flutter_timezone or timezone". It is written like the drift test of `test/data/db/schema_test.dart`.
- **Faults:**
  - The reviewer's A2 now fails "…keeps its minute (09:30)".
  - C7b (the interface imports `timezone`) fails the import test.

### 8. The device probe of the restart (REVIEW 10, 13): done, steps below; the integration test changed in `9657cf3`
- **The integration test:**
  - It uses the key of the upper range.
  - Its channel has `defaultImportance`.
  - It prints the zone as read now.
  - Its line names the key as the request code of the alarm.
  - On Linux it still runs through the fake. It is not skipped, and its name says what it does there.

**The steps, for the device-tester.** Use an Android 16 Genymotion Cloud instance, started new so that it holds no data of the application. Run from the worktree, with `P=io.github.arnauddupuis.universalccrchecklist`. Stop the instance at the end, also when a step fails.

0. **The device is new.** `adb shell pm list packages $P` must print nothing. If it prints the package, take another instance.
1. **The device.** `adb devices` gives `<serial>`. Record `adb shell date` and `adb shell getprop persist.sys.timezone`.
2. **Phase 1.** Run `flutter test integration_test/cell_notification_test.dart -d <serial> --no-uninstall --dart-define=CELL_NOTIFICATION_PROBE_KEEP=true`.
   - Expect `All tests passed!` and `CELL NOTIFICATION PROBE: key 2000004242 (request code of the alarm), <day> 09:00 in <zone>, epoch ms <E>, permitted …, phase schedule, kept yes`.
   - Record `<E>`. `<zone>` must be the phone's zone, not `Etc/UTC`.
   - At its end, `flutter test` force-stops the application, also with `--no-uninstall`. The reviewer read this in Flutter 3.50.1: `integration_test_device.dart:143-151` calls `stopApp`, which is `am force-stop`.
3. **Record, without failing on it.**
   - Run `adb shell dumpsys alarm > alarm-before.txt; grep -n -B2 -A8 "$P" alarm-before.txt`, and note whether an `RTC_WAKEUP` alarm of `$P` at `<E>` is there. Whether a force-stop removes it is for the device to settle.
   - Run `adb shell run-as $P cat shared_prefs/scheduled_notifications.xml` and note whether an entry with id 2000004242 is there.
   - Run `adb shell dumpsys package $P | grep -o "stopped=[a-z]*"` and note what it prints; `true` is expected after the force-stop.
4. **Leave the stopped state.**
   - Run `adb shell monkey -p $P -c android.intent.category.LAUNCHER 1`.
   - Wait for the first screen (about 5 s), then `adb shell input keyevent KEYCODE_HOME`. Do not force-stop.
   - Check again `adb shell dumpsys package $P | grep -o "stopped=[a-z]*"`: it **must print `stopped=false`** before the reboot. If not, stop and report.
   - In this wave the application schedules nothing at launch (no code of `lib/` outside `lib/platform` uses the notifications).
   - Once the scheduler exists, D41 (g) makes it cancel only numbers in the range of the rows. The probe's key 2000004242 is outside that range, so the launch leaves it alone.
5. **Restart.**
   - Run `adb reboot`, then `adb wait-for-device`. On Genymotion Cloud, `gmsaas instances adbconnect <uuid>` may be needed again.
   - Repeat `adb shell getprop sys.boot_completed` until it prints `1`, then wait about 60 s for the boot receivers.
6. **The proof, before any launch of the application.**
   - Run `adb shell dumpsys alarm > alarm-after.txt; grep -n -B2 -A8 "$P" alarm-after.txt`.
   - **Expect an `RTC_WAKEUP` alarm of `$P`**: a broadcast `PendingIntent` to `ScheduledNotificationReceiver`, with request code 2000004242, at `<E>` (field `origWhen` or `when`, depending on the format).
   - Also read `adb logcat -d | grep -i -E "ScheduledNotificationBootReceiver|$P"`.
   - A missing alarm is the finding: record it.
7. **Phase 2.** Run `flutter test integration_test/cell_notification_test.dart -d <serial> --dart-define=CELL_NOTIFICATION_PROBE_PHASE=after-restart`.
   - Expect `All tests passed!` and `phase after restart`.
   - The define changes the build, so this installs another package. That fires `MY_PACKAGE_REPLACED`, and the plugin schedules again from its storage. **This phase proves only the plugin's storage**; step 6 is the proof for the alarm.
   - The test cancels the notification, and `flutter test` uninstalls the application.
8. Stop the cloud instance.

**What only a device can settle:**
- whether a force-stop removes the alarm, and whether it blocks `BOOT_COMPLETED` until the next launch;
- whether a Genymotion Cloud instance survives `adb reboot` and reconnects;
- the field names of `dumpsys alarm` on Android 16;
- whether the boot receiver runs on a cloud image;
- whether the reinstall of step 7 keeps the shared preferences;
- whether and when an inexact alarm fires.

**REVIEW 13.** The pending list does not carry the day, and the documentation of `PendingNotification` already says so. The scheduler must take the day from the table.

### The reviewer's probe, run again on my last commit
I ran `/tmp/claude-1000/s/255942815893/scratchpad/rv-m4w1-c-notif/tools/faults.py` on my copy of `9657cf3`:
- **A2, A3, A4, A5, A7, A8, K2, K3, K4, K5:** each exits 1 with a failing test. A2 fails "…keeps its minute (09:30)"; it passed before.
- **A6** (`didNotificationLaunchApp` ignored): still exit 0. The reviewer called it harmless, because the Java never sends a response without the flag, and no correction asks for it.
- **A1 and K1:** the script stops on its own check, `AssertionError … count 0`. The text they patch changed: `show()` now ends with `return ShowOutcome.shown;`, and the fake's `show()` checks the permission. I redid both on the new text:
  - A1 as C2a: 3 tests fail;
  - K1 as K1n (the fake's `show()` leaves the pending one): it fails "with the permission, show() puts a notification in the shade at once, says so, and replaces…".

## Decisions taken
- **`show()` without the permission changes nothing:** it does not cancel a pending notification of the same key. Nothing was shown, so nothing should be lost; the caller can show it again once the permission is granted (D41 (l)).
- **The permission is checked before the plugin's `show()`.** The plugin's `show()` does not say whether Android dropped the notification. A permission withdrawn in the instant between the check and the call is not seen.
- **A failure to read the zone fails that `schedule()`** with the plugin's `PlatformException`, and schedules nothing. Before this round it failed `start()`.
- **`NotificationImportance` copies the seven levels of the plugin.** The words of the task are "the default importance of Android and the others that the plugin has".
- **The probe's key is `othersMinimum + 4242`.** No numbers are allocated inside the upper range yet (the timers are M6).

## What changed in the API that the next wave must use
- `Future<ShowOutcome> show(content)`, with `enum ShowOutcome { shown, notAllowed }`. For example: `if (await n.show(content) == ShowOutcome.shown) { /* record "shown" */ }`.
- `NotificationChannel(id:, name:, description:, importance: NotificationImportance.defaultImportance)`: the importance is required. D41 (j) gives the default importance to the channel of the cell age.
- New on `NotificationKey`:
  - `NotificationKey.rowsMaximum` (1999999999) and `NotificationKey.othersMinimum` (2000000000);
  - `key.isRow`.
  - At start and after an import, the scheduler cancels the keys of `await n.pending()` where `p.key.isRow` is true and the table does not hold the key (D41 (g)).
- `PluginNotifications.timeZoneName()` is now asynchronous and reads the zone now. `schedule()` reads the zone itself.
- `FakeNotifications`:
  - `show()` and `fire()` need `permitted = true` to reach `shown`;
  - `fire()` empties due notifications from the pending list whatever `permitted` is.

## Changes I need in files that are not mine
None.

## What I did not do
- I built no Android package and started no device. The steps above are for the device-tester.
- I did not touch `pubspec.*`, `android/**` or `tools/**`.
- REVIEW 5 (the lines of `check.sh` that pin the manifest) was not in my list. It is for the main session.
- A6 still passes, as said above.
- I named no requirement in a test.

## Questions for Arnaud
None.
