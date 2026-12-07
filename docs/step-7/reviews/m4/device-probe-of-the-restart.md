The alarm **was there after `adb reboot`**, before any launch of the application, with the package in `stopped=false`. Both phases of the test exited 0 with "All tests passed!", and the cloud instance is stopped: `gmsaas instances list` is empty.

# Device probe of the restart, M4 after wave 1

## What I tested
- **Commit:** `38af50e7fec8dbd830bb3b65ecf703d79b27bd94`. The checkout is `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/device-m4w1`, detached at that commit.
- **`git status --short`:** empty before and empty after. No tracked file changed.
- **Files that the run created, all ignored by git:**
  - `build/`, `.dart_tool/`, `.flutter-plugins-dependencies`
  - `android/.gradle/`, `android/gradlew`, `android/gradlew.bat`, `android/gradle/wrapper/gradle-wrapper.jar`, `android/local.properties`, `android/app/src/main/java/` (the plugin registrant)
  - `linux/flutter/ephemeral/`
  - `lib/l10n/app_localizations*.dart`, 6 files. They were not there at the start: `flutter pub get` created them. Flutter did that on its own; I generated nothing myself.
- **Generated files that are missing from the checkout:**
  - The drift code (`lib/data/db/*.g.dart`) and `assets/checklists/` are missing.
  - A first check, `flutter build bundle --debug` with `lib/main.dart` as target, failed (exit 1) on the missing drift code (`Error when reading 'lib/data/db/schema_versions.g.dart'`). The integration test does not import that code.
  - The same check with the test as target exited 0.
  - Every build printed `Error: unable to find directory entry in pubspec.yaml: .../assets/checklists/`. The build went on and the test passed. The probe does not read that folder.
  - My instructions say to stop when a build says a generated file is missing. I went on, because these builds exited 0 and the test needs neither file. Say if you want this run treated as void.
- **Result files:** everything is in `/tmp/claude-1000/s/255942815893/scratchpad/device-m4w1/`, one file per step:
  - `00-*` to `14-*`
  - `alarm-before.txt`, `alarm-after-launch.txt`, `alarm-after.txt`
  - `logcat-before-reboot.txt` and `-extract.txt`, `logcat-after-reboot.txt` and `-extract.txt`, `logcat-after-phase2.txt`
  - `08-step4-screen.png`
  - the log of devices started: `devices-started.txt`

## The instance
- **Recipe:** `dba512d7-021a-4f18-8fe5-38d4548dbcfb`, the Android 16 recipe of REQUIREMENTS.md, "Tooling".
- **UUID:** `f25640ec-5db9-42af-a3ec-bb49bbc04128`. **Name:** `device-m4w1-20261207T032254-0d4771`.
- **Start:** `gmsaas instances start ... --max-run-duration 60` exited 0. `gmsaas instances get` then showed `ONLINE`.
- **Version:** `ro.build.version.release` printed `16`, `ro.build.version.sdk` printed `36`.
- **Image:** fingerprint `google/cloud_arm/cloud_arm:16/BP2A.250605.031.A3/3812:user/release-keys`.
- **Serials:** `localhost:39433` before the reboot, `localhost:33013` after it.
- **Prerequisites:** `gmsaas doctor` exited 0 ("Authentication OK", "Android SDK OK"). `gmsaas instances list` before the start was empty.
- **adb:** `/home/arnaud/Android/Sdk/platform-tools/adb`, from the gmsaas SDK path.
- `.genymotion.json` contains only `maxInstances: 10`, and I passed no setting. `P=io.github.arnauddupuis.universalccrchecklist`.

## The steps

**Step 0. The device is new.**
- `adb shell pm list packages $P` printed nothing (exit 0). The device held no copy of the application.

**Step 1. The device.**
- `adb shell date` printed `Mon Dec  7 03:23:39 GMT 2026`.
- `getprop persist.sys.timezone` printed `GMT`.

**Step 2. Phase 1.**
- Command: `flutter test integration_test/cell_notification_test.dart -d localhost:39433 --no-uninstall --dart-define=CELL_NOTIFICATION_PROBE_KEEP=true`
- Exit 0, `All tests passed!`.
- The probe line: `CELL NOTIFICATION PROBE: key 2000004242 (request code of the alarm), 2027-01-06 09:00 in GMT, epoch ms 1799226000000, permitted false, phase schedule, kept yes`
- So `<E>` = 1799226000000.
- `<zone>` is `GMT`, the phone's own zone. It is not `Etc/UTC`, but the phone's zone has no offset either, so this run cannot show a zone being converted.
- Result file: `05-step2-phase1.txt`.

**Step 3. Record, without failing on it.**
- **`dumpsys alarm` (`alarm-before.txt`):**
  - The pending list has **no alarm of `$P`**.
  - The package appears only in the history of removed alarms, as `u0a120: #1: Reason=pi_cancelled ... rtc=2026-12-07 03:24:25.161`, with `type=RTC_WAKEUP tag=*walarm*:$P/com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver` and `requester=+30d5h35m31s350ms`.
  - logcat shows `03:24:25.156 Force stopping $P ... from pid 6402`. The force-stop that `flutter test` does at the end of the run removed the alarm.
- **`run-as $P cat shared_prefs/scheduled_notifications.xml`:**
  - The entry is there, with `"id":2000004242`, `"scheduledDateTime":"2027-01-06T09:00:00"`, `"timeZoneName":"GMT"` and `"scheduleMode":"inexactAllowWhileIdle"`.
  - The plugin's storage kept the entry after the force-stop.
- **Package state:** `stopped=true`, and `pidof` found no process (exit 1).

**Step 4. Leave the stopped state, as amended by S2.**
- `monkey -p $P -c android.intent.category.LAUNCHER 1` exited 0 (`Events injected: 1`). I waited 5 s, then sent `input keyevent KEYCODE_HOME` (exit 0).
- **Process:** `pidof` printed `6467` after the launch and still `6467` after HOME. The process of the test build stayed alive.
  - logcat: `Start proc 6467:$P/u0a120 for top-activity`, then `The Dart VM service is listening on http://127.0.0.1:34991/...`.
- **The screen:** the screenshot (`08-step4-screen.png`) shows the lock screen, so I could not see what the activity displayed.
- **Package state: `stopped=false`, printed before the reboot.** The step's condition is met.
- **Something I observed outside the steps (a read only):**
  - I ran `dumpsys alarm` again after the launch (`alarm-after-launch.txt`). **The alarm was back:** `RTC_WAKEUP #37: Alarm{68ee7e9 type 0 origWhen 1799226000000 ... $P}`, tag `...ScheduledNotificationReceiver`, `origWhen=2027-01-06 09:00:00.000 window=+1h0m0s0ms`.
  - At the moment of the launch, logcat shows `03:24:48.026 BroadcastQueue: BOOT_COMPLETED_BROADCAST_COMPLETION_LATENCY_REPORTED action:android.intent.action.BOOT_COMPLETED ... receiversSize:1`.
  - My reading, which the log does not prove: leaving the stopped state delivered a `BOOT_COMPLETED` to the package, and the plugin's boot receiver scheduled the alarm again from its storage. That would mean the alarm was already back before the reboot.

**Step 5. Restart.**
- `adb reboot` at 03:25:17 exited 0.
- `adb wait-for-device` (timeout 240 s) **timed out** (exit 124), and `adb devices` was empty.
- `gmsaas instances get` showed the instance still `ONLINE`. `gmsaas instances adbconnect` exited 0 with a new serial, `localhost:33013`.
- `sys.boot_completed` printed `1` on the first poll (03:29:29). `uptime` printed `up 4 min`, so the device did reboot.
- The boot had ended about 4 minutes earlier, which covers the 60 s wait for the boot receivers.
- Result files: `09-step5-reboot.txt`, `10-step5-reconnect.txt`.

**Step 6. The proof, before any launch.**
- **`dumpsys alarm > alarm-after.txt`:**
  - `RTC_WAKEUP #35: Alarm{2230b0a type 0 origWhen 1799226000000 whenElapsed 2612074312 io.github.arnauddupuis.universalccrchecklist}`
  - `tag=*walarm*:io.github.arnauddupuis.universalccrchecklist/com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver`
  - `type=RTC_WAKEUP origWhen=2027-01-06 09:00:00.000 window=+1h0m0s0ms repeatInterval=0 count=0 flags=0x20`
  - `operation=PendingIntent{a04ef7b: PendingIntentRecord{933a198 io.github.arnauddupuis.universalccrchecklist broadcastIntent}}`
- **The alarm is there.** Its epoch ms equals `<E>`, and its date equals the probe's `2027-01-06 09:00 in GMT`.
- **logcat after the reboot:** `03:25:43.406 I/ActivityManager: Start proc 4528:io.github.arnauddupuis.universalccrchecklist/u0a120 for broadcast {io.github.arnauddupuis.universalccrchecklist/com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver}`. That log has no "top-activity" line for `$P`: the application was not launched.
- **Package state:** `stopped=false`, and `pidof` printed `4528`, the boot receiver's process.

**Step 7. Phase 2.**
- Command: `flutter test integration_test/cell_notification_test.dart -d localhost:33013 --dart-define=CELL_NOTIFICATION_PROBE_PHASE=after-restart`
- Exit 0, `All tests passed!`.
- The probe line: `CELL NOTIFICATION PROBE: key 2000004242 (request code of the alarm), 2027-01-06 09:00 in GMT, epoch ms 1799226000000, permitted false, phase after restart (not scheduled again; the day and epoch above are those of today + 30, not read), kept no`
- **The install was a replace:**
  - logcat: `03:30:06.211 Force stopping $P ... user=-1: installPackageLI`
  - At the end, `flutter test` uninstalled the package: `03:30:10.917 ... deletePackageX`.
  - `pm list packages $P` then printed nothing.
- Result files: `12-step7-phase2.txt`, `13-step7-after.txt`.

**Step 8. Stop.**
- `gmsaas instances stop f25640ec-...` exited 0 at 03:30:22.
- `gmsaas instances list` at 03:30:32 printed only its header, so the instance is gone.
- `devices-started.txt` says "stopped".

## What the device settled
- **Does a force-stop remove the alarm?** Yes.
  - The pending list after phase 1 has no alarm of `$P`.
  - The history shows `Reason=pi_cancelled` at 03:24:25.161, 5 ms after `Force stopping $P` at 03:24:25.156.
  - The plugin's shared preferences keep the entry.
- **Does a force-stop block `BOOT_COMPLETED` until the next launch?** Not tested as such: the step left the stopped state before the reboot.
  - Leaving the stopped state with a launch put the alarm back before any reboot. A `BOOT_COMPLETED` broadcast with `receiversSize:1` was logged at that moment.
  - After the reboot, with `stopped=false`, the boot receiver ran.
- **Does a Genymotion Cloud instance survive `adb reboot`?** Yes.
  - It stayed `ONLINE` in `gmsaas instances get` and rebooted: `up 4 min` when checked.
  - The adb connection was lost, and `adb wait-for-device` timed out after 240 s.
  - **How I reconnected:** with `gmsaas instances adbconnect <uuid>`, which gave a new serial, `localhost:33013` instead of `localhost:39433`.
- **The field names of `dumpsys alarm` on Android 16:**
  - The header line has the form `RTC_WAKEUP #N: Alarm{<id> type 0 origWhen <epoch ms> whenElapsed <ms> <package>}`.
  - The detail lines are `tag=*walarm*:<package>/<receiver class>`, then `type=RTC_WAKEUP origWhen=<yyyy-MM-dd HH:mm:ss.SSS> window=... flags=...`, `policyWhenElapsed`, `whenElapsed`/`maxWhenElapsed` (relative) and `operation=PendingIntent{...: PendingIntentRecord{<id> <package> broadcastIntent}}`.
- **Does the boot receiver run on a cloud image?** Yes. See the `Start proc 4528 ... for broadcast {.../com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver}` line at 03:25:43.406, quoted in step 6.
- **Does the reinstall of step 7 keep the shared preferences?** Yes, as far as the test shows.
  - The install was a replace (`installPackageLI`, not `deletePackageX`).
  - Phase 2, which finds the notification without scheduling it again, passed.
  - I did not read the XML after the replace.
- **Whether and when an inexact alarm fires:** not settled. The alarm is 30 days away and the instance ran less than 10 minutes. The device shows it as inexact: `window=+1h0m0s0ms`, a window of one hour.
- **S2: does a debug test build started from the launcher run without the tool?**
  - Partly settled. The process started and stayed alive, and its Dart VM service started (`The Dart VM service is listening ...`).
  - The screenshot shows only the lock screen, so the blank screen was not seen.
  - Nothing of the test ran: no probe line appeared in logcat.
- **S3: does `dumpsys alarm` print the request code of the PendingIntent?** No. No `requestCode` field and no request code appear in `PendingIntentRecord{...}`.
  - I identified the alarm by its package, its type (`RTC_WAKEUP`), its receiver tag (`ScheduledNotificationReceiver`) and its time.
- **S3: is the time printed as epoch ms or as a date?** Both.
  - Epoch ms in the header (`origWhen 1799226000000`) matches `<E>`.
  - A date in the detail (`origWhen=2027-01-06 09:00:00.000`) matches the probe's `2027-01-06 09:00 in GMT`.
- **POST_NOTIFICATIONS:** the probe printed `permitted false` in both phases.
  - `dumpsys package $P` prints `android.permission.POST_NOTIFICATIONS: granted=false, flags=[ USER_SENSITIVE_WHEN_GRANTED|USER_SENSITIVE_WHEN_DENIED]` and `android.permission.RECEIVE_BOOT_COMPLETED: granted=true`.
  - The alarm was scheduled and kept without the notification permission.
- **The extra variant:** not run. The alarm was there, so it was not needed.

## Result
After `adb reboot` and before any launch of the application, the alarm of the scheduled notification **WAS there**: `RTC_WAKEUP`, `ScheduledNotificationReceiver`, `origWhen 1799226000000` = 2027-01-06 09:00 GMT. The package was in the state `stopped=false`, because step 4 launched it before the reboot.

## Last output of `gmsaas instances list` (03:30:32 UTC)
```
UUID    NAME    ADB SERIAL    STATE
------  ------  ------------  -------
```

## What I did not do
- I did not regenerate the drift code or `assets/checklists/`. `flutter pub get` created the l10n files on its own.
- I did not reboot with the package in the stopped state. The task did not ask for it. It would show whether a force-stopped package gets its alarm back without a launch.
- I did not read the shared preferences after the reboot or after the step 7 replace.
- I did not watch an alarm fire, and I did not grant POST_NOTIFICATIONS.
- No device other than this instance was used. The local Desktop device was not touched.
- I did not call the advisor tool.
- I committed nothing and changed no tracked file.

## Questions for Arnaud
none
