# M4 task C (notification plumbing): finished after the editor crash

The plumbing works and is committed. `tools/check.sh` exits 0 on the last commit, `edcd05b`. My predecessor had already written all the code in `281f5e2`. I added two test commits, wrote no shipped code, and did not build the packages again.

## tools/check.sh
I ran it twice: on `281f5e2` as I found it (exit 0, log `check-3.log`), and on the final commit `edcd05b` (log `check-5.log`). The last lines of the final run:
```
CELL NOTIFICATION PROBE: key 4242, 2027-01-05 09:00 in none (fake), epoch ms 1799168400000, permitted false, phase schedule, kept no
00:23 +4: .../integration_test/cell_notification_test.dart: (tearDownAll)
00:23 +4: All tests passed!
PASS
exit=0
coverage: 6858 of 7035 lines = 97.48% (minimum 85%), 78 files under lib/, 7 excluded
```
- The Linux integration tests run inside `check.sh` and pass, `cell_notification_test.dart` included.
- `python3 -I tools/gate.py M4` prints `M4: 32 requirements, 32 not proven`. That is expected: no test of this task names a requirement. CHK-46 and CHK-19 need the scheduler, which is a later task.
- Other commands run:
  - `flutter test test/platform`: 50 tests, all passed.
  - `flutter test integration_test/cell_notification_test.dart -d linux`: all passed.
  - `flutter analyze` on `test/platform`, `lib/platform` and `integration_test`: no issues.

## Worktree and commits
- **Worktree:** `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_e397a7dc-305-3`
- **Branch:** `worktree-wf_e397a7dc-305-3`
- **Started from:** `dbbaa74`. This is the merge of main; the task commit `281f5e2` comes before it.
- **Ended on:** `edcd05b`
- **`git status --short`:** empty.
- **Commits, all new (no amend, no merge, no push):**
  - `281f5e2` (predecessor): the whole plumbing.
  - `d7ef423`: a stronger test for a touch on a notification that is not ours.
  - `edcd05b`: the second phase of the device probe in the integration test.

## How I picked up the work
- **State on arrival:** a clean tree. `git diff --stat 281f5e2 HEAD` showed only the merged main files: `.gitignore`, `docs/HANDOFF.md` and `tools/workflows/*`.
- **What was interrupted:** the last records of the predecessor show its fault run (`faults.py`) killed with exit 137 and an empty `faults.log`.
- **A leftover fault:** the scratch copy still held fault 1 (`exactAllowWhileIdle` in `copy/lib/platform/notifications/plugin_notifications.dart`). I re-synced the copy from the worktree and checked it was clean with `diff -r`.
- **Damaged files:** none. `flutter pub get` passed, `check.sh` exited 0 on `281f5e2`, and `lib/platform/notifications/plugin_notifications.dart` was 97/97 lines covered in the predecessor's lcov.

**How I checked the built packages match the commit, without building again:**
- Both packages were built after the commit: `app-release.apk` at 14:36:36 and `app-debug.apk` at 14:36:56, and `281f5e2` is dated 14:35:44.
- The predecessor's log, just after its `git commit`, shows a clean tree before the build.
- The sha256 of `app-release.apk` today is `26c818fa…547d`, the same value the predecessor printed after its build.
- `git diff --stat 281f5e2 HEAD -- lib android pubspec.yaml pubspec.lock linux` is empty: nothing that goes into a package changed since. My two commits touch only `test/` and `integration_test/`.

## Item by item: what I found and what I did

### 1. Facts on the three packages
Found: partly done (the pub.dev JSON in `pubdev/`), with no written result. I wrote these facts from the pub cache and the pub.dev API.

**Versions:**
- `pubspec.lock` holds `flutter_local_notifications` 23.0.4 (with `_platform_interface` 13.0.0, `_linux` 9.0.0, `_web` 2.0.0, `_windows` 4.0.1), `timezone` 0.11.2 and `flutter_timezone` 5.1.1.
- These are the versions research 3.4 names, and also the latest on pub.dev ("latest" in `pubdev/*.json`: 23.0.4 published 2026-11-23, 0.11.2 published 2026-10-12, 5.1.1 published 2026-10-03).

**Accepted by this Flutter (3.50.1, Dart 3.14.0):**
- `flutter_local_notifications`: `sdk: ^3.12.0`, `flutter: ">=3.44.0"`.
- `timezone`: `sdk: ^3.10.0`.
- `flutter_timezone`: `sdk: '>=3.4.0 <4.0.0'`, `flutter: ">=3.22.0"`.

**iOS support:**
- `flutter_local_notifications` 23.0.4 declares `ios: pluginClass: FlutterLocalNotificationsPlugin` in its pubspec. Its README says: "**iOS** Uses the UserNotification APIs".
- `flutter_timezone` 5.1.1 declares `ios: pluginClass: FlutterTimezonePlugin`.
- `timezone` is pure Dart: it has no plugin section and no `package:flutter` import.
- So all three support iOS.

**`material.dart`:** none of the seven packages imports it (`grep -rhoE "package:flutter/[a-z_]+\.dart" lib`).
- `flutter_local_notifications` imports `foundation`, `services` and `widgets`.
- `flutter_timezone` imports `services`.
- The `_linux` and `_windows` packages import `foundation`.
- `timezone`, `_platform_interface` and `_web` import nothing from Flutter.

**What each adds to the merged Android manifest:**
- `flutter_local_notifications` (its `android/src/main/AndroidManifest.xml`): `VIBRATE` and `POST_NOTIFICATIONS`. It also brings `androidx.core:core:1.19.0` (its `android/build.gradle.kts`, line 49). That library declares `DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`, which the M2 release package already had (`docs/step-7/m2-release-package.txt`).
- `flutter_timezone`: an empty manifest.
- The two receivers are not added by the plugin: the README asks the application to declare them, and they are in our manifest.

**Gradle needs:**
- `flutter_local_notifications`, README "Gradle setup": "Developers will need to update their application's Gradle file to enable desugaring even if they don't use scheduled notifications." It asks for `multiDexEnabled = true`, `isCoreLibraryDesugaringEnabled = true` and `coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")`, plus compileSdk 37, which the project already has.
- `flutter_timezone`: nothing (compileSdkVersion 35, minSdkVersion 21).
- `flutter_timezone` passes every check, so there was no need to find another way to get the phone's time zone.

### 2. Dependencies, manifest and Gradle
Found: done in `281f5e2`. I checked them, and changed nothing.
- **Manifest:** `RECEIVE_BOOT_COMPLETED`, and the two receivers `exported="false"` with the four actions of the README. Read back from the release package with `aapt2 dump xmltree`: `ScheduledNotificationReceiver` and `ScheduledNotificationBootReceiver`, both `exported=false`, with the actions `BOOT_COMPLETED`, `MY_PACKAGE_REPLACED`, `QUICKBOOT_POWERON` and `com.htc.intent.action.QUICKBOOT_POWERON`.
- **Gradle:** the three lines of the README.
- **`android/app/src/main/res/raw/keep.xml`:** keeps `@mipmap/ic_launcher`. README, "Release build configuration": "If you have chosen to use `@mipmap/ic_launcher` as the notification icon … be sure to include this in the `keep.xml` file too."
- **Not added:** no exact alarm permission, no service, no workmanager, no network permission.
- **Lock:** the new `pubspec.lock` is committed.
- **Pinned lines in `tools/check.sh`:** none needed to change; the step "facts of the project" passes.

### 3. The interface of ours
Found: done in `281f5e2`. I changed nothing.
- **`lib/platform/notifications/notifications.dart`:** pure Dart.
- **`plugin_notifications.dart`:** the only code that imports the plugins. It schedules with `inexactAllowWhileIdle`.
- **`fake_notifications.dart`:** the fake, with the same behaviour.

### 4. Tests
Found: done, except that one fault passed the tests. What I did:
- **Fault 8 passed.** In the adapter, I replaced the check of the key range by `if (id == null) return;`. Every test still passed.
- **Why:** `NotificationKey(0)` throws inside the plugin's callback, and the method channel turns that error into an error envelope that the test fixture threw away.
- **Fix, in `d7ef423`:** the fixture `_fromAndroid` now decodes the reply (`decodeEnvelope` throws on an error). A new test, "a launch by a notification of another identifier (0, not one of ours) gives no touch, and start() succeeds", covers the other path, the touch that started the application. Fault 8 now fails two tests.
- **Coverage:** the Android adapter is loaded by `test/platform` on a simulated Android, the plugin's own test hook (`debugDefaultTargetPlatformOverride`). It is 97 of 97 lines covered, so **`tools/coverage-exclusions.txt` needs no line.**
- **Requirements proven:** none. No test of this task names a requirement.

### Faults
Eight faults, each run on a copy in the scratch folder with `faults.py`. Log: `faults-2.log`. Each fault makes `flutter test test/platform` exit 1, and the copy is clean afterwards (`diff -r`).

| # | Fault | What failed |
|---|---|---|
| 1 | The adapter schedules exact, not inexact | "a schedule is inexact but shown while the phone is idle, on the day and at the time in the time zone of the phone…" |
| 2 | `show()` does not cancel the pending notification first | "show() puts a notification in the shade at once and replaces the pending notification of the same key" |
| 3 | The fake schedules a moment that has passed | 3 tests, among them "a moment that is not in the future schedules nothing and says so" |
| 4 | The adapter forgets the touch that started the application | "touches() gives it first, once, also to a listener that comes after start()" |
| 5 | The adapter cannot start again after a failed start | "a start() that fails can be tried again" |
| 6 | The adapter ignores the time zone of the phone | "start() initialises the plugin with the icon of the application" and the schedule test |
| 7 | The fake's `cancel()` leaves a shown notification | "cancel() removes a shown notification from the shade" |
| 8 | The adapter gives a key that is not ours to `touches()` | Passed before `d7ef423` (log `faults.log`). Now fails "a notification of another identifier (0, not one of ours) is left out of pending() and of touches()" and "a launch by a notification of another identifier (0…) gives no touch, and start() succeeds" |

### 5. The two packages and their permissions
Found: both built (`flutter build apk --release`, exit 0, 55.8MB; `flutter build apk --debug`, exit 0). The release has no signing configuration of its own: `build.gradle.kts` signs it with the debug key, as the M2 package was. I did not build again, and ran `aapt2` (build-tools 36.0.0) on the existing files. The origin of each permission comes from `build/app/outputs/logs/manifest-merger-*-report.txt`.

**Release** (`aapt2 dump permissions`, exit code 0):

| Permission | Brought by |
|---|---|
| `android.permission.RECEIVE_BOOT_COMPLETED` | our manifest, `android/app/src/main/AndroidManifest.xml:6` |
| `android.permission.VIBRATE` | `flutter_local_notifications` |
| `android.permission.POST_NOTIFICATIONS` | `flutter_local_notifications` |
| `io.github.arnauddupuis.universalccrchecklist.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` (declared and used) | `androidx.core:core:1.19.0`; already in the M2 package |

**The release asks for no network permission (PLAT-07 holds).**

**Debug** (exit code 0): the same four, plus `android.permission.INTERNET`, which comes from `android/src/debug/AndroidManifest.xml:6` (the Flutter tools).

### 6. Steps of the two-phase restart probe, for the device-tester
**Prepared in `edcd05b`:** with `--dart-define=CELL_NOTIFICATION_PROBE_PHASE=after-restart`, the integration test schedules nothing and looks for the notification that the first phase kept. `check.sh` never sets this, so it does not change the Linux run.

The steps below run from the worktree, on an Android 16 Genymotion Cloud device, and the instance must be stopped at the end, also when a step fails. `P=io.github.arnauddupuis.universalccrchecklist`.

1. `adb devices` gives `<serial>`. Write down `adb shell date` and `adb shell getprop persist.sys.timezone`.
2. **Phase 1, start.** Run `flutter test integration_test/cell_notification_test.dart -d <serial> --no-uninstall --dart-define=CELL_NOTIFICATION_PROBE_KEEP=true`.
   - Expect `All tests passed!` and the line `CELL NOTIFICATION PROBE: key 4242, <day> 09:00 in <zone>, epoch ms <E>, permitted …, phase schedule, kept yes`.
   - Write down `<E>`. `<zone>` must be the phone's zone, not `Etc/UTC`.
3. Run `adb shell dumpsys alarm > alarm-before.txt`, then `grep -n -B2 -A8 "$P" alarm-before.txt`.
   - Expect one `RTC_WAKEUP` alarm of the package whose operation is a broadcast `PendingIntent` of `$P`.
   - The plugin calls `AlarmManagerCompat.setAndAllowWhileIdle(alarmManager, AlarmManager.RTC_WAKEUP, epochMilli, pendingIntent)` with request code 4242, to `ScheduledNotificationReceiver` (`FlutterLocalNotificationsPlugin.java`, `setupAllowWhileIdleAlarm` and `getBroadcastPendingIntent`).
   - Its time (`origWhen` or `when`, depending on the format) must be `<E>`.
4. Run `adb shell run-as $P cat shared_prefs/scheduled_notifications.xml`. This is the plugin's storage (`SCHEDULED_NOTIFICATIONS = "scheduled_notifications"`), which works on a debug build. Expect an entry with id 4242.
5. Run `adb shell dumpsys package $P | grep -o "stopped=[a-z]*"`. Expect `stopped=false`.
   - The Android page quoted in research 3.3 says `ACTION_BOOT_COMPLETED` "only works if the app has already been launched by the user at least once".
   - If it prints `true`, the device-tester records it and launches the application once from the launcher, which schedules nothing at this stage, before the reboot.
6. **Restart.** Run `adb reboot`, then `adb wait-for-device`. Repeat `adb shell getprop sys.boot_completed` until it prints `1`, then wait about 60 s for the boot receivers.
7. **Before any launch of the application:**
   - Run `adb shell dumpsys alarm > alarm-after.txt` and `grep -n -B2 -A8 "$P" alarm-after.txt`. **The proof is the same `RTC_WAKEUP` alarm of the package, at `<E>`, present again while the application has not been opened.**
   - Also read `adb logcat -d | grep -i -E "ScheduledNotificationBootReceiver|$P"`, and `adb shell dumpsys activity broadcasts | grep -i BOOT_COMPLETED` if useful.
   - If the alarm is missing, record it: that is the finding.
8. **Phase 2.** Run `flutter test integration_test/cell_notification_test.dart -d <serial> --dart-define=CELL_NOTIFICATION_PROBE_PHASE=after-restart`.
   - Expect `All tests passed!` and `phase after restart`. The test cancels the notification at the end (no `KEEP`), and `flutter test` then uninstalls the app.
   - This step proves only that the plugin's storage kept the notification. Step 7 is the proof for the alarm.
9. Stop the cloud instance.

**What I could not verify without a device:**
- The exact layout of `dumpsys alarm` on Android 16, so the field to match may be named differently from `origWhen`/`when`.
- Whether `flutter test` on a device leaves the application in the stopped state.
- Whether the reinstall at step 8 keeps the shared preferences. It should, since phase 1 did not uninstall, but this is not checked.
- Whether the release keeps the icon at run time.
- That an inexact alarm fires, and when.

## Decisions taken
- I strengthened the fixture and added one test instead of loosening a fault: an error thrown in our callback was invisible to the tests before.
- I added a second phase to the integration test, controlled by a dart-define. The task asks to find the notification pending "after a restart", and the first phase schedules again before it reads the list, so a phase that only reads was needed. `check.sh` never sets the define, so nothing runs as a skipped test on Linux.
- I did not rebuild the packages, because they match the code (see "How I picked up the work").

## API for the next wave (the screens of M4)
Get the notifications of the platform, start them, then call the methods:
```dart
final n = notificationsOfThisPlatform();
await n.start();
```
Use the fake in tests: `FakeNotifications(now: () => fixedNow, permitted: false, grantsWhenAsked: true)`.

| Method | Example call |
|---|---|
| `isPermitted()` | `await n.isPermitted();` |
| `askPermission()` | `await n.askPermission();` |
| `schedule(...)` | `await n.schedule(ScheduledNotification(content: NotificationContent(key: NotificationKey(rowId), title: t, body: b, opens: 'unit/3', channel: const NotificationChannel(id: 'cell-age', name: …, description: …)), day: d, time: ClockTime(9, 0)))`; returns `ScheduleOutcome.scheduled` or `ScheduleOutcome.momentPassed` |
| `show(content)` | `await n.show(content);` |
| `cancel(key)` | `await n.cancel(NotificationKey(rowId));` |
| `cancelAll()` | `await n.cancelAll();` |
| `pending()` | `await n.pending();` gives `List<PendingNotification>`, by key |
| `touches` | `n.touches.listen((t) => openUnit(t.opens));` gives the touch that started the application first |

**The key:** a key is an integer from 1 to 2^31−1. The integer Android wants is the key unchanged. Two notifications never share one because the caller takes it from the primary key of the row of the task A table that remembers a cell notification (D40 (a), (l)).

## Changes I need in files that are not mine
None. `tools/coverage-exclusions.txt` needs no line, and neither does `tools/skipped-tests-allowed.txt`.

## What I did not do
- I did not rebuild the packages.
- I started no device.
- I wrote no scheduler of cell notifications: that is the later task.
- I named no requirement in a test.
- I did not run the after-restart phase anywhere: on Linux it would fail by design, since the fake keeps nothing between runs.

## Questions for Arnaud
None.

Scratch folder: `/tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/d29a6742-d9e0-4921-9cc8-e204baf9f534/scratchpad/m4-c`. It holds `check-3.log`, `check-4.log`, `check-5.log`, `faults.log`, `faults-2.log`, `faults.py` and the copy.
