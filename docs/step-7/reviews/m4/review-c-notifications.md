# Review of M4, wave 1, task C (notification plumbing)

## 1. What I reviewed
- **Commit:** `edcd05b`, branch `worktree-wf_e397a7dc-305-3`, read against main at `3926c7d`.
- **Checkout:** `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m4w1-c-notif`, detached at `edcd05b`.
- **Read:** the whole diff (12 files), the author's report, D40 and the other decisions I cite, map section 5, build-test 3.1 to 3.4, uiux R6.11 to R6.16, and the Java and Dart of the three plugins in the pub cache.
- **Scratch folder:** `/tmp/claude-1000/s/255942815893/scratchpad/rv-m4w1-c-notif`.

## 2. Checks
- **`tools/check.sh`** (in the review checkout): exit 0. Last lines:
  - `CELL NOTIFICATION PROBE: key 4242, 2027-01-05 09:00 in none (fake), …`
  - `00:45 +4: All tests passed!` then `PASS`
  - `coverage: 6860 of 7035 lines = 97.51%`
  - Log: `/tmp/claude-1000/s/255942815893/scratchpad/rv-m4w1-c-notif/check.log`
- **`git status --short`:** empty before, empty after `check.sh`, empty after the release build and the fault runs.
- **`python3 -I tools/gate.py M4`:** `M4: 32 requirements, 32 not proven`. This is expected at this wave.
- **`flutter build apk --release`:** exit 0, 55.8MB, sha256 `4db6b844…0663`. It differs from the author's `26c818fa…547d`; the build is probably not bit-reproducible, so the hash proves nothing either way.
- **`aapt2 dump permissions`** (build-tools 36.0.0), exit 0. The origin of each permission comes from `build/app/outputs/logs/manifest-merger-release-report.txt`:
  - `RECEIVE_BOOT_COMPLETED`: our `AndroidManifest.xml:6`.
  - `VIBRATE` and `POST_NOTIFICATIONS`: `flutter_local_notifications`.
  - `…DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` (declared and used): `androidx.core:core:1.19.0`. It was already in the M2 list (`docs/step-7/m2-release-package.txt`).
  - **No network permission in the release: PLAT-07 holds.** This matches the author's release list.
- **`aapt2 dump xmltree`:** both receivers `exported=false`, with the four actions. `mipmap/ic_launcher` is still in the release resources, so `keep.xml` works.
- **Pub cache, checked by me:**
  - **Versions** pinned by `pubspec.lock`: `flutter_local_notifications` 23.0.4, `timezone` 0.11.2, `flutter_timezone` 5.1.1.
  - **iOS:** both plugins declare `ios:`. `timezone` is pure Dart.
  - **`material.dart`:** none of the 12 new packages imports it.
  - **Their own manifests:** the notification plugin adds VIBRATE and POST_NOTIFICATIONS; `flutter_timezone` has an empty manifest.
  - **Gradle:** the notification plugin needs compileSdk 37, desugaring and `androidx.core` 1.19.0, `media` 1.1.0, `gson`. Nothing from Play Services.
  - **New in the lock, and who brings them:**
    - `flutter_local_notifications` brings `_platform_interface`, `_linux` (which brings `dbus`, which brings `xml` and `petitparser`), `_web` and `_windows` (which also brings `xml`).
    - `flutter_timezone` brings `equatable`.
    - `timezone` brings `http`. Only `timezone/lib/browser.dart` imports it, and our code does not import that file. `http` adds no Android permission.
- **Manifest against the README of 23.0.4 (lines 388 to 402):** identical, line for line. No exact alarm permission, no service, no network permission. The three Gradle lines are the README's (lines 256, 261, 276).
- **Scope of the diff (item 7):** every file is inside the allowed list. `tools/check.sh` is not touched.
- **Faults, run on copies in the scratch folder:**
  - **Manifest, against the facts step of `check.sh`:**
    - INTERNET added: FAIL (it is caught).
    - Boot receiver `exported="true"`: PASS.
    - `SCHEDULE_EXACT_ALARM` and `ACCESS_NETWORK_STATE` added: PASS.
    - `RECEIVE_BOOT_COMPLETED` removed: PASS.
  - **Code, 13 one-line faults** against `flutter test test/platform` (runner: `/tmp/claude-1000/s/255942815893/scratchpad/rv-m4w1-c-notif/tools/faults.py`):
    - 10 make a test fail: A3, A4, A5, A7, A8, K1 to K5.
    - 3 pass every test: A1 (`show()` drops the payload), A2 (the minute of the time dropped in `_moment`), A6 (`didNotificationLaunchApp` ignored). A6 is harmless: the Java side never sends a response without that flag.
- **Not run:** the device part of the gate, for the device-tester (`integration_test/cell_notification_test.dart` on Android, both phases, with `dumpsys alarm`). The debug APK: I did not build it.

## 3. Findings

### Must be corrected before the merge
1. **The fake and the test fixture "show" notifications while the permission is refused, and a test asserts it.**
   - **Where:** `fake_notifications.dart:88-93` (`show`) and `:131-141` (`fire`) ignore `permitted`. The fixture `_AndroidSide` in `notifications_test.dart:560-562` does the same. The contract test "scheduling and showing need no permission" (`notifications_test.dart:200-210`) asserts `shownKeys == [2]` with `permitted = false`, and it passes on both. Proved by running.
   - **Why it is wrong:**
     - Research 3.1 quotes Android: "If the user selects the don't allow option, your app can't send notifications".
     - Our own interface says the notification "is simply not shown when its moment comes" (`notifications.dart`, doc of `Notifications`).
     - The plugin's `showNotification` (Java line 1470) calls `NotificationManagerCompat.notify`, and Android drops it.
   - **Consequence:** every later test runs on this fake. A scheduler test of D40 (l) ("shown at once", the state `shown` of the table) or of R6.13 would pass on a phone that shows nothing.
   - **Correction:**
     - In the fake, `show` and `fire` put the notification in `shown` only when `permitted`. Without the permission, `fire` still takes it out of `pending` (the Java receiver removes it from the cache whatever happens).
     - Do the same in `_AndroidSide`.
     - Split the test in two: scheduling needs no permission; nothing reaches the shade without it.
2. **The fixture invents what a touch carries, so `show()` can lose the payload unseen.**
   - **Where:** `_AndroidSide.touch(key, opens)` (`notifications_test.dart:600-606`) takes `opens` from the test, not from the notification shown. In Java, `extractNotificationResponseMap` reads the payload of the notification's own intent.
   - **Evidence:** fault A1 (no `payload:` in `show()`) passes all 50 tests. Proved by running.
   - **Consequence:** D40 (l) shows a notification at once, and a touch on it must open the unit.
   - **Correction:** `touch` reads `inShade[key]['payload']`, as the plugin does, and drops its `opens` parameter. Add a contract test that a touch on a shown notification gives back the `opens` it was shown with, and one for a notification that fired after a schedule.

### Should be corrected, can come later
3. **Every adapter test uses minute 0, so a dropped minute in `_moment` passes (fault A2, proved by running).**
   - D40 (l) always uses 09:00, but the interface takes any `ClockTime`.
   - **Correction:** one adapter test at, say, 09:30. It can come before the scheduler wave.
4. **No test holds "the adapter is the only code that imports the plugins".**
   - Today a grep of `lib/` shows only `plugin_notifications.dart` importing them, so the claim holds by reading only.
   - The drift rule has a test (`test/data/db/schema_test.dart:83`); this one has none.
   - **Correction:** the same test for `flutter_local_notifications`, `flutter_timezone` and `timezone`, allowed only in `lib/platform/notifications/plugin_notifications.dart`. Wave 2 of M4.
5. **`check.sh` pins nothing of the new manifest lines.**
   - An exported boot receiver, an added `SCHEDULE_EXACT_ALARM` or `ACCESS_NETWORK_STATE`, or a removed `RECEIVE_BOOT_COMPLETED` all pass. Proved by running the facts lines on copies.
   - The PLAT-07 line only looks for `INTERNET`.
   - **Correction** (a line for the main session to add):
     - The `<uses-permission` lines of the source manifest are exactly `RECEIVE_BOOT_COMPLETED`.
     - The two `<receiver` lines are pinned with `exported="false"`.
     - The release `aapt2` list stays a step of the device run (D33).
6. **The key's "never shared" claim holds only if the scheduler cancels what the table no longer holds** (`notifications.dart`, doc of `NotificationKey`; report line 192).
   - **Read in `ae4e118:schema.drift` lines 209-220:** `cell_notifications.id` is AUTOINCREMENT in 1 to 2147483647, so a number is never reused inside one database. However:
     - **A deleted cell:** `ON DELETE CASCADE` and the trigger `cells_deleted_leave_no_notification` delete the rows without cancelling the pending alarm, so the alarm fires for a cell that no longer exists.
     - **An imported or restored database:** it brings its own `sqlite_sequence`. A new row can then take a number that an orphan alarm of the old data still holds on the phone. That orphan carries an old title and an `opens` that may point to a unit that no longer exists.
     - **The probe key 4242:** it is a real possible row number. On a device with real data, the integration test's `cancel(4242)`, or its KEEP schedule, would hit a real notification.
   - **Correction:**
     - D40 (l) "Everything is scheduled again at each start" becomes "`cancelAll()`, then schedule from the table", also after an import or restore.
     - Cancel the key before deleting a cell or a row.
     - Reword the doc of `NotificationKey` to state that condition.
     - Run the probe only on a device with no data of the application.
     - Scheduler wave of M4.
7. **The time zone is read once, at `start()`.**
   - **Read in the code:** `plugin_notifications.dart:74-80` caches `_location`. The Java side stores the zone name and computes the instant at scheduling, and again with the same name after a reboot (`zonedScheduleNotification`, Java lines 668-689).
   - **Consequence:** after the phone changes zone, a pending notification fires at 09:00 of the old zone until the application starts again. A process kept alive across the change keeps scheduling in the old zone.
   - **What is fine:** summer time is right (`TZDateTime` in the location). A past moment returns `momentPassed`. A zone that the database does not know falls back to UTC, computed by the OS local time, so the instant is right (test passes).
   - **Correction:** read the zone at each `schedule()`, or on each resume, and say in D40 (l) that a change of zone is caught at the next start. Scheduler wave.
8. **Nothing tells the caller that a `show()` was not displayed.**
   - D40 (l)'s "nothing was shown for it" will be written as `shown` even when the permission is refused, and the diver is then never notified once he grants it.
   - **Correction:** in the scheduler wave, check `isPermitted()` before `show()` and record `shown` only when it was allowed; or have `show()` return that.
9. **The channel importance is fixed without a recorded decision.**
   - `notifications.dart` (doc of `NotificationChannel`) says "Every channel has the default importance of the plugin".
   - uiux R6.15: "The importance of the cell end-of-life channel depends on Q6.4 (not decided here); it is fixed at creation and the app cannot change it afterwards, so it must be decided before the first release."
   - No decision in `docs/step-7/decisions.md` settles it. Under D20 it is presentation.
   - **Correction:** the main session records a decision, and `NotificationChannel` takes the importance explicitly. Before the scheduler ships its channel, in M4.

### Remarks
10. **The device probe of the report (section 6) needs these corrections for the device-tester.**
    - **`flutter test` force-stops the app at its end, also with `--no-uninstall`.** In Flutter 3.50.1, `integration_test_device.dart:143-151` calls `stopApp`, which is `adb shell am force-stop` (`android/android_device.dart:678-680`).
      - So step 3 may find no alarm, and step 5 will likely print `stopped=true`. Both are effects of the tool, not faults of the application. Whether a force-stop removes the alarm and blocks `BOOT_COMPLETED` is for the device to settle.
      - **Correction:** step 3 records whether the alarm is there, without failing on it.
      - Step 5 gives its exact command: `adb shell monkey -p $P -c android.intent.category.LAUNCHER 1`, then `adb shell input keyevent KEYCODE_HOME` (not `force-stop`), then check `stopped=false` again before the reboot.
      - The proof stays step 7: the alarm at `<E>` after the reboot, read before any launch.
    - **Step 8 reinstalls a different APK** (the dart-define changes the build), with `adb install -r`. That fires `MY_PACKAGE_REPLACED`, so the plugin reschedules. Step 8 therefore proves only the plugin's storage, as the report says.
    - **Once the scheduler of a later wave exists:** the launch at step 5 runs `main()`, which will reschedule and may cancel 4242. The probe must then use a real cell.
    - **Assumptions only a device settles:**
      - whether a Genymotion Cloud instance survives `adb reboot` and reconnects (`gmsaas instances adbconnect` again);
      - the field names of `dumpsys alarm` on Android 16;
      - whether the boot receiver runs on a cloud image.
11. **What the adapter tests actually exercise.** They run the real adapter code against method-channel replies modelled on the Java. These replies match the Java:
    - the reply of `pendingNotificationRequests`;
    - `cancel` removing both the cache and the shade;
    - `show()` not clearing the cache (Java line 1865);
    - `saveScheduledNotification` replacing by id;
    - the map of `flutter_timezone` (Kotlin line 54).

    These do not match the Java:
    - the replies of findings 1 and 2;
    - a launch reply with the flag true and no response (Java line 1884 never sends it).

    The claim that `coverage-exclusions.txt` needs no line holds (coverage 97.51%).
12. **The integration test on Linux** goes through the fake, says so in its name, is not skipped, and `test_report.py` accepts it (check exit 0). On Android, phase 1 cannot pass without the plugin's `saveScheduledNotification`, which Java runs only after `setupAlarm` returned. Phase 2 can pass on a leftover storage entry, as the report states.
13. **The pending list does not carry the day.** The scheduler must take the day from the table, not from `pending()`.

## 4. Requirements without a test; gaps of the trace
- **No test of this task names a requirement.** CHK-19 and CHK-46 ("The notification is sent once per cell and per limit, when the month before the limit starts.", REQUIREMENTS.md L179) wait for the scheduler wave.
- **PLAT-07** ("Offline first", REQ L35) holds on the release package I built, by `aapt2`. That is the device-run proof of D33, not a test.
- **Trace gap G22** (lead time and repetition of the notification) is now answered by REQUIREMENTS.md L179 ("It starts 1 month before the limit"; "once per cell and per limit").

## 5. Not reviewed
- Tasks A and B, beyond reading the `cell_notifications` table at `ae4e118`.
- The debug APK.
- Anything on a device.
- The iOS behaviour of the plugins, beyond their declared platforms.

## 6. Questions for Arnaud
None. Finding 9 is presentation, for the main session under D20.
