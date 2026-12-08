# P0 alarm probe: instructions for the device tester

This is a throwaway probe, and nothing from it is ever merged. I did not run it on a device and I started no device.

## Where it is
- **Worktree:** `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_7a297838-bd1-5`
- **Branch:** `worktree-wf_7a297838-bd1-5`
- **Commits:** I started from `b1869aa5c256cc569ad1c86300bc7f54b4550ba0` and ended on `0272089a6a7c054e073bd0e20e0460a04ef0009b`, which is committed. `git status --short` is empty.
- **Changed files:**
  - `integration_test/timer_alarm_probe_test.dart` (new).
  - `android/app/src/main/AndroidManifest.xml`: I added `<uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM"/>` with a comment. I did not add `USE_EXACT_ALARM`, following map-m6 W-A.
- **Checks before my change:**
  - `git rev-parse --show-toplevel` printed the worktree path.
  - `git branch --show-current` printed `worktree-wf_7a297838-bd1-5`.
  - `git merge-base --is-ancestor b1869aa HEAD` exited 0.
- **Package:** `P=io.github.arnauddupuis.universalccrchecklist`.
- **Launcher activity:** `io.github.arnauddupuis.universalccrchecklist.MainActivity`. aapt2 `dump badging` printed it.
- **Permissions of the built package** (aapt2 `dump permissions` on `exact-idle.apk`): INTERNET (debug only), RECEIVE_BOOT_COMPLETED, SCHEDULE_EXACT_ALARM, VIBRATE, POST_NOTIFICATIONS.

## Tool results
- **`tools/check.sh` before any change:** it ended with `00:48 +4: All tests passed!`, then `PASS`, exit **0**. That run also generated the code and the packages.
- **`tools/check.sh` after the manifest change:** exit **1**. It printed:
  ```
  == facts of the project that no test of the code can prove
  FAIL: [ "$(grep -c 'uses-permission' "$MANIFEST")" = 1 ]
  ```
  This is expected: the script pins the manifest to exactly one permission. Because it stops at that line, I ran its later steps by hand:
- **`flutter analyze`:** `No issues found! (ran in 1.9s)`.
- **`dart format --output=none --set-exit-if-changed integration_test`:** `0 changed`, exit 0.
- **Linux integration tests** (`xvfb-run ... flutter test integration_test -d linux`, as check.sh runs them): exit 0, `+5: All tests passed!`. The probe printed `TIMER ALARM PROBE: phase none, not Android: nothing scheduled`.
- **`flutter build apk --debug -t integration_test/timer_alarm_probe_test.dart --dart-define=TIMER_ALARM_PROBE_PHASE=<phase>`:** exit 0 for each of the 4 phases (`✓ Built build/app/outputs/flutter-apk/app-debug.apk`).

## The prebuilt packages
They are in `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_7a297838-bd1-5/build/timer-alarm-probe/` (ignored by git):

| File | What it schedules | Key |
|---|---|---|
| `exact-idle.apk` | `AndroidScheduleMode.exactAllowWhileIdle` | 2000909001 |
| `alarm-clock.apk` | `AndroidScheduleMode.alarmClock` | 2000909002 |
| `inexact.apk` | `AndroidScheduleMode.inexactAllowWhileIdle` (the control, and today's mode in `plugin_notifications.dart`) | 2000909003 |
| `status.apk` | nothing; it prints what is pending and what is in the shade | — |

To rebuild one, from the worktree: `/home/arnaud/Local_Installs/flutter/bin/flutter build apk --debug -t integration_test/timer_alarm_probe_test.dart --dart-define=TIMER_ALARM_PROBE_PHASE=<exact-idle|alarm-clock|inexact|status>`. The package comes out at `build/app/outputs/flutter-apk/app-debug.apk`.

**What each scheduling phase does:**
1. It creates the channel `probe-timer-end` ("Probe timer end"): importance high, playSound true, enableVibration true, `AudioAttributesUsage.alarm`.
2. It schedules ONE notification at `now + 90 s`, as `TZDateTime.from(instant, UTC)`. The details are priority high and category `alarm`. The title is `Probe <phase>`.
3. It prints one line and cancels nothing.

The keys, texts, channel and 90 s are test fixtures. The channel settings are the proposal of map-m6 W-A and O3; they are not decided.

## Do not use `flutter test` to run it
`flutter test` force-stops the package when the run ends, and the force-stop removes the alarm. The M4 probe showed this (`docs/step-7/reviews/m4/device-probe-of-the-restart.md`, step 3): `Force stopping $P`, then `Reason=pi_cancelled` 5 ms later.

So the probe is installed and started as an application. A test file started with no runner runs its tests by itself: `packages/flutter_test/lib/src/test_compat.dart`, `_declarer`, says "If no declarer is defined, this test is being run via `flutter run -t test_file.dart`". I read this in the code; nobody has seen it on a device yet.

**Fallback if no probe line appears:** `flutter run --debug -t integration_test/timer_alarm_probe_test.dart --dart-define=TIMER_ALARM_PROBE_PHASE=<phase> -d <serial>`. When the line is printed, press `d` (detach). Do not press `q`: it terminates the application. Check both keys in the key help that `flutter run` prints.

## Common setup (a fresh install for every scenario)
```
P=io.github.arnauddupuis.universalccrchecklist
A=/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_7a297838-bd1-5/build/timer-alarm-probe
adb uninstall $P                    # removes the alarms, notifications and channel of an earlier scenario
adb install $A/<phase>.apk
adb shell pm grant $P android.permission.POST_NOTIFICATIONS
adb shell appops set $P SCHEDULE_EXACT_ALARM allow     # or deny; or leave unset for the default
adb shell appops get $P SCHEDULE_EXACT_ALARM           # record it
adb shell date +%s%3N; adb shell getprop persist.sys.timezone
adb logcat -c
adb shell am start -n $P/.MainActivity
adb logcat -v epoch -s flutter      # wait for "TIMER ALARM PROBE:", then Ctrl-C
```
Set appops **before** the launch, never while an alarm is pending.

**The line of a scheduling phase:**
```
TIMER ALARM PROBE: phase <phase>, key <key>, mode <mode>, asked epoch ms <E> (<ISO UTC>), now epoch ms <N> (<ISO UTC>), exact alarms permitted <true|false|null>, notifications permitted <true|false|null>, outcome <scheduled | PlatformException code <c> message "<m>" (nothing caught by the probe after it)>, pending in the plugin storage [<id> "<title>"; ...]
```
`<E>` is the time asked.

**The line of the status phase:**
```
TIMER ALARM PROBE: phase status, now epoch ms <N> (<ISO>), exact alarms permitted <b>, notifications permitted <b>, pending in the plugin storage [...], in the shade [<id> channel <channelId> "<title>"; ...]
```
- Install it with `adb install -r $A/status.apk` (a replace, never an uninstall), then `am start` it as above.
- A replace stops the old process and sends `MY_PACKAGE_REPLACED` to the plugin's boot receiver. So take every `dumpsys` reading **before** you install it.

**Show the alarm:**
```
adb shell dumpsys alarm | grep -B1 -A8 "$P/com.dexterous"
```
- The M4 probe gives the format on Android 16: a header `RTC_WAKEUP #N: Alarm{... origWhen <epoch ms> ...}`, then `tag=*walarm*:$P/...ScheduledNotificationReceiver` and `type=... origWhen=<date> window=... flags=...`.
- Record `origWhen` (it should equal `<E>`), `window` and `flags`.
- For alarm-clock, also look for a next-alarm-clock section in the same dump, and record what it shows.

**Time the posting.** Start this right after the line, and replace KEY with the phase's key:
```
while :; do t=$(adb shell date +%s%3N); if adb shell dumpsys notification --noredact | grep -q "|KEY|"; then echo "posted, seen at device ms $t"; break; fi; sleep 0.5; done
```
- The delay is `t - E`. It is accurate to about ±1 s, from the poll interval and the time `dumpsys` takes.
- The pattern assumes the record key has the form `0|<pkg>|<id>|...`. If it never matches, save one full `dumpsys notification --noredact` and look for the key by eye.
- Also keep `adb logcat -v epoch` (unfiltered) running to a file, and record the lines around `<E>`.

## The questions

**(1) Exact allowed, screen on, application in the background: is the notification posted within 2 s of its time?**
1. Run the common setup with `exact-idle.apk` and `allow`. The line should say `exact alarms permitted true`, `outcome scheduled`.
2. `adb shell input keyevent KEYCODE_HOME`.
3. Run the alarm dump.
4. Start the poll loop and record `t - E`.
5. Repeat with `alarm-clock.apk`.

**(2) The same with the screen locked and the device idle.**
1. Run the setup and launch as in (1). Then:
   ```
   adb shell input keyevent KEYCODE_HOME
   adb shell input keyevent KEYCODE_SLEEP
   adb shell dumpsys battery unplug
   adb shell dumpsys deviceidle force-idle
   adb shell dumpsys deviceidle get deep      # should print IDLE: record it
   ```
   The unplug and force-idle commands are those of https://developer.android.com/training/monitoring-device-state/doze-standby (testing with Doze). Check them on that page.
2. Record `dumpsys power | grep -i wakefulness`.
3. Poll, without waking the screen. Polling with `dumpsys` should not exit idle; check `deviceidle get deep` after the posting.
4. Afterwards: `adb shell dumpsys deviceidle unforce; adb shell dumpsys battery reset`.
5. Do it for `exact-idle` and `alarm-clock`.

**(3) After `am kill` of the application from the background.**
1. After the line, run `adb shell input keyevent KEYCODE_HOME` and wait about 5 s.
2. `adb shell am kill $P`, then `adb shell pidof $P`, which should print nothing. If a pid is still there, wait and run `am kill` again.
3. `adb shell dumpsys package $P | grep stopped=` must print `stopped=false`. **Never run `am force-stop`.**
4. The alarm dump should still show the alarm.
5. Poll, and record `t - E`.
6. Variant: also lock the screen and force idle, as in (2).

**(4) Exact refused: what does the plugin do, and when does the notification come?**
1. Run the setup with `exact-idle.apk` and `appops set $P SCHEDULE_EXACT_ALARM deny`.
2. From the plugin's Java source I expect `outcome PlatformException code exact_alarms_not_permitted message "Exact alarms are not permitted"`, an empty pending list, no alarm in `dumpsys alarm` and no notification ever. The source shows:
   - `checkCanScheduleExactAlarms` throws `ExactAlarmPermissionException` before `setExactAndAllowWhileIdle`/`setAlarmClock` (FlutterLocalNotificationsPlugin.java L842-858);
   - `saveScheduledNotification` comes after `setupAlarm` (L685-689);
   - `zonedSchedule` returns `result.error(e.code, ...)` (L1856-1861);
   - the code is `exact_alarms_not_permitted` (L215).
3. Record what the device actually shows. Wait 3 minutes after `<E>` and poll for key 2000909001.
4. Repeat with `alarm-clock.apk`.
5. Repeat with appops **left unset** after a fresh install, which is the real first-launch state. Record `appops get` and the `exact alarms permitted` value of the line.

**(5) The inexact mode as a control: how late is it?**
1. Run the setup with `inexact.apk`. It needs no exact permission; set `deny` to show that.
2. The alarm dump should show a non-zero `window=`. Record it.
3. Poll with key 2000909003 for up to 15 minutes, first with the screen on and in the background, then once in forced idle as in (2). Record `t - E`, or "not posted within N min".

**(6) Does the channel play its sound and vibrate while locked?**
1. Before the time: `adb shell dumpsys notification --noredact | grep -A3 "probe-timer-end"`. Record the channel line in full: importance, sound, audio attributes usage (alarm is expected), vibration enabled.
2. Check what could silence it: `adb shell settings get global zen_mode` should be 0, and record the alarm volume in `adb shell dumpsys audio`.
3. Right after the posting, with the screen locked (scenario 2), save:
   - `adb shell dumpsys notification --noredact`: the record of the key, with its channel, importance, sound and vibration fields, and whether it alerted;
   - `adb shell dumpsys audio`: look for a recent player or event with usage alarm from the package or system notification sound;
   - `adb shell dumpsys vibrator_manager`: the recent vibrations around `<E>`.
   A cloud image may have no vibrator or audio output. Record what the dumps say, not what you think was heard.

**After each scenario, before the next uninstall:** you may install `status.apk` with `-r` and launch it to read the plugin's view. The status phase is the last step of a scenario.

## What I could not prepare
- **No device run.** Neither the standalone start of a test file from an APK, nor any `dumpsys` field name beyond those the M4 probe saw (alarm), has been seen on Android 16. The notification, channel, audio and vibrator field names above are what to look for, not verified.
- **The deny outcome** is read from the plugin source only.
- **The phase value** is a compile-time define, so there is one APK per phase, and the status phase is a package replace.
- **check.sh** cannot pass on this branch because of the manifest pin (lines 64-65). That is expected for a probe. The real W-A task must change those lines, with the reason (trip-build-plan section 2, verdict 5).
- **The difference in APK size** (174.5 MB for `exact-idle.apk`, 195.5 MB for the others) comes from compression only. The total uncompressed size is the same (224982100-224982108 bytes) and the probe text is in each `kernel_blob.bin`.
- **I did not call the advisor**, as instructed.

## Changes needed in shared files
None for this probe; it is never merged. For W-A later, the manifest pin in `tools/check.sh` must change in the same task.

## Questions for Arnaud
None.
