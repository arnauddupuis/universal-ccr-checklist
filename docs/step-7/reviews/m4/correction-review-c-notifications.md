# Re-review of M4, wave 1, task C (notification plumbing): the correction round

## 1. What I reviewed
- **Commit:** `9657cf3`, branch `worktree-wf_e397a7dc-305-3`.
- **Checkout:** `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m4w1c-c-notif`, detached.
- **The diff:** I read all of `edcd05b..9657cf3`.
  - The round changes only 5 files: `lib/platform/notifications/{notifications,fake_notifications,plugin_notifications}.dart`, `test/platform/notifications/notifications_test.dart` and `integration_test/cell_notification_test.dart`.
  - It does not touch `pubspec.*`, `android/**` or `tools/**`. I checked this with `git diff --stat`.
- **Also read:** the first review, the correction report, the brief (COMMON and C), D40 and D41.
- **Against the pub cache:**
  - the Java of `flutter_local_notifications` 23.0.4: `ScheduledNotificationReceiver.onReceive`, `showNotification`, `show`, `setupNotificationChannel`, `canCreateNotificationChannel`, `scheduleNextNotification` and `areNotificationsEnabled`;
  - its `Importance` enum;
  - Flutter's `integration_test_device.dart`, `android_device.dart` and `flutter_platform.dart`.

## 2. Checks
- **`tools/check.sh`** (run once in my checkout): exit 0. Log: `/tmp/claude-1000/s/255942815893/scratchpad/rc-m4w1-c-notif/check.log`.
  - The coverage line: `coverage: 6874 of 7049 lines = 97.52% (minimum 85%)`.
  - The Linux run of `integration_test/cell_notification_test.dart`: "...through the plugin on Android, through FakeNotifications on Linux, where the application has no notifications...". It is not skipped. It printed `CELL NOTIFICATION PROBE: key 2000004242 (request code of the alarm), 2027-01-05 09:00 in none (fake), epoch ms 1799168400000, permitted false, phase schedule, kept no`.
  - The last lines: `00:51 +4: All tests passed!` then `PASS`.
  - `test report: 82 suites, 1 skipped test(s), 1 allowed`. The one skip is the theme test that waits on questions U5 and U6, not ours.
- **`git status --short`:** empty before and empty after.
- **`python3 -I tools/gate.py M4`:** `M4: 32 requirements, 32 not proven`. This is expected at this wave (D41 (m)).
- **The faults:** I ran the 13 faults of the first review again, adapted to the new text, plus 8 new ones in the changed lines, against `flutter test test/platform`.
  - They ran on one copy of the project: `/tmp/claude-1000/s/255942815893/scratchpad/rc-m4w1-c-notif/copy`. Its `build` and `.dart_tool` folders are deleted.
  - The runner is `/tmp/claude-1000/s/255942815893/scratchpad/rc-m4w1-c-notif/faults2.py`; its log is `faults2.log` in the same folder.
  - Without a fault, the 66 tests pass.

## 3. The corrections, one by one
1. **Nothing reaches the shade without the permission: closed.**
   - **The fake:** `show` returns `notAllowed` and changes nothing. `fire` removes the notification from the pending list whatever happens, and shows it only when `permitted`.
   - **The fixture:** its `fire()` follows the Java (`ScheduledNotificationReceiver` → `showNotification` → `scheduleNextNotification` → `removeNotificationFromCache` when it does not repeat).
   - **The contract test is split.**
   - **The faults:**
     - N1 (the fake's `fire` shows without the permission): fails "...a notification whose moment comes leaves the pending list and is not shown".
     - N2 (the fake's `show` says `shown`): fails.
     - A fault in the fixture's `fire` (it shows without the permission): fails 1 test.
   - **A remark:** the fixture's permission rule in `show` (`notifications_test.dart:686`) is never exercised. The adapter asks the permission first. Removing that rule passes all 66 tests. This is harmless: N5 and the test "show() without the permission does not ask the plugin to show anything" guard the adapter side.
2. **A touch gives what the notification carries: closed.**
   - The fixture's `touch` reads `inShade[key]['payload']`. A touch on a notification that is not shown throws.
   - Fault A1 (`show()` without its payload) now fails 3 tests, among them "a touch on a notification shown at once gives back what it opens".
   - The case "fired after a schedule" is tested on both paths.
3. **`show()` says whether it could show: closed, with one limit (Remark R2).**
   - The adapter asks `areNotificationsEnabled`, then calls `cancel` and `show`. The plugin itself tells it nothing: the Java `show` returns `result.success(null)` after `notify`.
   - So the adapter knows only the app-level switch, at the instant of the question. Two cases can disagree with the outcome:
     - a revocation between the question and the `notify` (a tiny window, stated in the report);
     - a channel that the diver turned off. Then `areNotificationsEnabled` is true, `shown` is returned, and nothing appears.
   - D41 (l) says "showing says whether the permission allowed it", so both cases are within the decision.
   - **The faults:** N5 (the pending notification cancelled before the question) fails 2 tests. The author's C3a and C3b are consistent with this.
4. **The time zone is read at each scheduling: closed.**
   - `_phoneLocation()` is called in each `schedule()`.
   - N3 (the zone read once and cached) fails the test of the change of zone.
   - Summer time, a moment that has passed and an unknown zone are still tested; A4 and A8 still fail.
5. **The importance of a channel is explicit: closed.**
   - The seven values of `NotificationImportance` map one to one to `Importance` of 23.0.4 (`enums.dart:148-168`, values -1000 and 0 to 5). A test compares the names with `Importance.values`, and the value sent through the method channel on schedule and on show.
   - N4 (`low` mapped to `min`) and N7 (no importance given) fail.
   - **On a phone where the channel already exists:** `canCreateNotificationChannel` (Java ~509-525) creates the channel only when it does not exist, since the channel action defaults to `CreateIfNotExists`. So the first importance, name and description stay. The doc of `NotificationChannel` says this ("keeps its name and its importance ... cannot be changed by the application once the channel exists"), and it is accurate.
6. **The ranges of the numbers: closed.**
   - `rowsMaximum = 1999999999`, `othersMinimum = 2000000000`, and `isRow` is tested at both bounds. N6 (an off-by-one) fails.
   - The probe uses 2000004242 and asserts `!isRow`. The doc states the condition of D41 (g).
7. **The minute and the imports: closed, with one gap.**
   - A2 now fails "...keeps its minute (09:30)".
   - **The import test:**
     - An `import 'package:timezone/...'` added to `notifications.dart` fails it (exit 1, "Expected: [...plugin_notifications.dart]").
     - An import split over two lines, in a new file, also fails it.
     - **An `export 'package:flutter_local_notifications/...'` passes** (see S1).
8. **The steps of the two-phase probe: mostly right, two errors in step 4 (see S2).**
   - Checked against Flutter's code:
     - `kill()` calls `stopApp`, which is `am force-stop` (`integration_test_device.dart` ~143-151, `android_device.dart:673-683`).
     - `uninstallApp` runs unless `--no-uninstall` is given.
   - Checked against the plugin: the prefs file `scheduled_notifications` (Java:146) is right, the request code of the alarm is the notification id (`getBroadcastPendingIntent`), and `$P` matches `applicationId`.

## 4. The fake against the adapter, what is left
- **The zone:** the fake judges on `localMoment`, the process zone, and has no zone of its own. D41 (k) can only be tested on the adapter, never in a scheduler test on the fake. (Remark R3)
- **A channel turned off by the diver:** both paths return `shown`. They agree, but neither shows that nothing appeared. (Remark R2)
- **The importance of a channel that already exists:** the fake keeps whatever it is given. A scheduler test that checks the importance on `fake.shown` would pass where Android keeps the first. (Remark R4)
- **Nothing else differs** in what the scheduler sees: replace by key, momentPassed, cancel and cancelAll, pending, the launch touch, the payload of a touch, and the permission on show and on fire.

## 5. The faults (21)
- **The 13 faults of the first review:**
  - 12 fail a test: A1 (3 tests), A2, A3, A4, A5, A7, A8 (2 tests), K1, K2, K3, K4 (3 tests), K5.
  - **A6** (`didNotificationLaunchApp` ignored) still passes every test. It is harmless, as the first review said, and no correction asked for it.
- **The 8 new faults, in the changed lines:** N1 to N8 all fail.
  - N1 and N2: the fake's `fire` and `show` without the permission.
  - N3: the zone cached.
  - N4 and N7: the importance.
  - N5: a cancel before the question of the permission.
  - N6: the bound of `isRow`.
  - N8: `timeZoneName()` before `start()`.
- **Outside the 21:**
  - **The fixture:** a fault in its `fire` fails a test. A fault in its `show` (S3 below) passes.
  - **The import test:** an added import fails it; an `export` passes (S1).

## 6. Findings

### Must be corrected before the merge
None.

### Should be corrected, can come later
- **S1. The import test does not see an `export` of the three packages.**
  - **Where:** `test/platform/notifications/notifications_test.dart`, group "the plugins stay behind our interface". The regex is `import\s+['"]package:(...)/`.
  - **Evidence:** I added `export 'package:flutter_local_notifications/flutter_local_notifications.dart' show Importance;` to `notifications.dart` in my copy, and the test passed. The plugin's types would then reach every importer of the interface.
  - **Correction:** match `(import|export)\s+`. A one-line change in the next wave of M4 that touches `test/platform`.
- **S2. Step 4 of the device probe misreads what is installed.**
  - **The cause:** `flutter test` installs the integration-test build. Its Dart `main` is generated by `flutter_platform.dart` (~200-275): it calls `RemoteListener.start` and waits for the tool through the VM service extension.
  - **What follows:** launched with `monkey`, it shows no first screen of the application, and the test body does not run.
  - **What is wrong in step 4:**
    - "Wait for the first screen (about 5 s)" cannot be met, and a device-tester may stop on it.
    - The reason "the application schedules nothing at launch (no code of lib/ ...)" is beside the point. So is the sentence on the scheduler of a later wave: the launch runs the test build either way.
  - **Correction for the steps:**
    - "The package is the test build; launching it shows a blank screen and runs nothing; wait about 5 s, then `adb shell input keyevent KEYCODE_HOME`."
    - Keep the `stopped=false` check.
    - Add to "only a device can settle": whether a debug test build started from the launcher runs without the tool.
  - **Where:** the brief of the device-tester (the main session), before the device run. It does not need a change of code.
- **S3. Add two items to "What only a device can settle" (step 6).**
  - Whether `dumpsys alarm` on Android 16 prints the request code of the PendingIntent at all.
  - Whether it prints the time as epoch ms or as a date. If it prints a date, the device-tester compares it with the probe's `<day> 09:00 in <zone>`, not with `<E>`.

### Remarks
- **R1.** The fixture's permission rule in `show` is dead code (fault: all 66 tests pass). Harmless, because the adapter asks first.
- **R2.** `ShowOutcome.shown` means "the app-level switch allowed it at the question". A channel turned off by the diver, or a revocation in the window between the question and the showing, gives `shown` with nothing in the shade. D41 (l) speaks of the permission only, so this conforms. The doc of `ShowOutcome` should say it, so that the scheduler does not read more into it.
- **R3.** The fake has no zone, so a scheduler test cannot express D41 (k): the adapter test is its only proof.
- **R4.** The levels `unspecified` and `none` are offered as the brief asked. What Android does when a channel is created with them is untested and only a device settles it. The scheduler should use only `defaultImportance` (D41 (j)).
- **R5.** The header of `integration_test/cell_notification_test.dart:18-19` points to "the report of the correction round of task C". Name the file (`docs/step-7/reviews/m4/correction-report-c-notifications.md`) once it is committed on main.

## 7. Requirements without a test; gaps of the trace
- **No test of this task names a requirement.** That is right under D41 (m).
- **CHK-19 and CHK-46** (REQUIREMENTS.md L179: "The notification is sent once per cell and per limit, when the month before the limit starts.") wait for the scheduler wave.
- **Not run:** the device part of the gate, for the device-tester: `integration_test/cell_notification_test.dart` on Android, both phases, with `dumpsys alarm`, following the steps of the correction report as amended by S2 and S3.
- **What only a device settles:**
  - whether a force-stop removes the alarm;
  - whether a Genymotion Cloud instance survives `adb reboot`;
  - the fields of `dumpsys alarm`;
  - whether the boot receiver runs on a cloud image;
  - whether the reinstall of phase 2 keeps the shared preferences;
  - whether the test build runs when it is launched from the launcher.

## 8. Not reviewed
- Tasks A and B.
- The parts of the task outside this round (pubspec, android, linux), already reviewed at `edcd05b`.
- Anything on a device. I built no APK.
- The iOS behaviour.

## Questions for Arnaud
None.

**Verdict: merge.** S1 to S3 can follow: S1 in the next wave that touches `test/platform`, S2 and S3 in the device-tester's brief.
