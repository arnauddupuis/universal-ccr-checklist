## Round K17: the implementer's report

### The brief got one thing wrong about the code
Point (a) assumes that "the start of the platform layer" or "the start-up" set the alarms that were seen pending before the join. **They do not.** Nothing in this application's Dart code sets a timer alarm before the join runs.
- `PluginNotifications._start` and `_prepare` (lib/platform/notifications/plugin_notifications.dart lines 125-154 at 46e2472) only initialise the plugin, read the launch details, and run `_tidy(const _Change())`. `_tidy` touches group **summaries** only.
- `startApplication` (lib/startup/start_up.dart lines 146-241) schedules nothing either. The run screen and its join open only after "Accept" (`_LaunchOpener`, lib/ui/home/home_screen.dart lines 118-143; `applicationShown`, lib/navigation/run_openings.dart lines 29-30).
- `scheduleEnd` has two callers only: `timed_step_part.dart:455` and `run_join.dart:103`.

The plugin does have one path that sets alarms again, and it sits on Android's side:
- `ScheduledNotificationBootReceiver.java` lines 16-20 call `rescheduleNotifications` (FlutterLocalNotificationsPlugin.java lines 239-256) on BOOT_COMPLETED, MY_PACKAGE_REPLACED or QUICKBOOT only.
- `initialize` (lines 1894-1913) reschedules nothing.
- The M4 device probe (docs/step-7/reviews/m4/device-probe-of-the-restart.md, lines 72-73 and 113-114) logged a BOOT_COMPLETED with `receiversSize:1` when a force-stopped package was launched, and the alarm came back. The probe calls this "my reading, which the log does not prove".

### Letter (a): what sets the alarms at the start of a new process, and when
- **After a force-stop** (P5c, P5d, P5e: "no pending alarm" after the stop, and the pair pending again before Accept): the alarm was most likely set again by the plugin's boot receiver from its stored entries, both the child and its summary, exact (`zonedScheduleNotification` → `setupAlarm`). This rests on the probe's unproven reading. It is not done by our code, and our code cannot know it happened.
- **After a swipe from the recents** (P5b): the alarms are still there and nothing sets them again before the join.
- **After the exact-alarm switch was turned off and on**, which killed the process (P5f): nothing was pending, and nothing in the sources sets the alarm again before the join.
- So it does **not** always happen.

Since the start set nothing in every case, I built what the brief describes for that case. **The start of the platform layer now sets the alarms again itself, and says what it set.** That way an alert is left alone only when this process has set its alarm.

### Letter (b): done (commit 350adb2)
**What was built:**
- The `Notifications` interface gains `Future<List<ExactAlarmSetAgain>> setAgainAtStart()` and a value class `ExactAlarmSetAgain(content, moment)`. It is needed so the start can tell the wiring what it set again. The callers of the cell reminders are not touched.
- `PluginNotifications._prepare` now calls `_setExactAlarmsAgain()` before its tidy.
  - It works only when `canScheduleExact()` is true.
  - For every pending entry whose payload says exact with a moment after now, it calls `zonedSchedule` again with the same id, details, title, body and payload. Summaries go first, then children.
  - It never cancels anything first.
  - It lists only the children whose call succeeded. A failure is let go and that entry is not listed.
- `FakeNotifications` behaves the same way. It gains:
  - `forceStopped()`: entries stay pending, their alarms are gone, and `fire()` skips them.
  - `setAgainFails`, `alarmsLost`, `summaryAlarmsLost` and `setAgainAtStartPostings`.
- `StartedTimerAlerts._begin()` starts the notifications. The first time, it puts the timer keys that the start set again into `_held`, and nothing else. Every call goes through it before it changes `_held`.
- No start-up file changed: the wiring's first read (`followTheForeground` → `refresh`) already starts the notifications at launch.

**Tests** (test/startup/timer_alerts_wiring_test.dart, FIELD-44, REQUIREMENTS.md line 92):
- Alarm kept, and force-stopped, each with a new process started 30 s, 3 s and 0.5 s before the end. The start sets the summary and the child once. Two joins then make no cancel and no schedule. The alert does not ring before its moment, rings once at it, with its summary.
- The entry is gone: the join sets the alert.
- Force-stop where the phone fails to set the alarm again: the join sets it and it rings.
- Force-stop with exact alarms refused at the start, then given back: the join sets it.
- In a new process, "Run again", a language change, and exact alarms taken away and given back: each is set again.
- The whole content is compared, the channel included.
- Only timer keys are taken from what the start set again.

**Tests** (test/platform/notifications/notifications_test.dart):
- A contract test run on both the fake and the plugin.
- Exact alarms refused at the start: nothing is set again.
- On the plugin: it is the same schedule, `exactAllowWhileIdle`, with no cancel. One that fails to be set again is not listed.
- For the fake: `forceStopped` and `restarted`.

**Faults** (each applied, run, then put back):
- **The join always sets again in a new process** (`setAgain = const [];`): 7 tests failed, each printing `Expected: empty  Actual: ['cancel 2000100003', 'scheduleExact 2000100003']`.
- **An alert left alone that the process never set** (the wiring trusts the pending list: `_held.remove(key) ?? (content: …, moment: …)`):
  - "After a force-stop, an alert whose alarm the start … did NOT set again" printed `Expected: ['cancel 2000100003', 'scheduleExact 2000100003']  Actual: []`.
  - The exact-refused, language, settings and keeps-the-entry tests fail the same way.
- **The fake lists what it failed to set again:** the same force-stop test fails.
- **The plugin lists what it failed to set again:** the plugin test failed with `Expected: empty  Actual: [`.
- **The content not compared:**
  - Removing only `held.content == same` is caught by one test only, the new channel test (`Expected: ['cancel …', 'scheduleExact …'] Actual: []`). The title, text and what it opens are also checked against the pending list.
  - Removing both comparisons (the `_held` one and the one against the pending list) makes 5 tests fail, among them "the language changed" and "another text, or another run".

### Letter (c): done (commit 1acf5ab)
- The wiring gains an optional `now` clock, which defaults to `DateTime.now`.
- **(c1)** When the run lookup fails, `opens` is taken from the remembered alert. Nothing is cancelled and the alert still opens its run.
- **(c2)** A request whose end is not after `now` returns `notScheduled` before any cancel, and keeps the memory of the slot.
- The two K16 "present behaviour" tests now test the new behaviour, and two cases were added: other words during a slow lookup, and a passed request while another moment is pending.

**Faults:**
- Removing (c1) failed the c1 test: `Expected: empty Actual: ['cancel 2000100003', 'scheduleExact 2000100003']`.
- Removing (c2) failed 2 tests with the same lines.

### Letter (d): done (commit 742a24b)
- `tools/build-trip-package.sh <folder>`, in this order:
  - refuses a tree where `git status --short` prints anything;
  - generates into a temporary folder and runs `diff -r -q` against assets/checklists/, refusing any difference;
  - computes `VERSION_CODE = git rev-list --count HEAD` and refuses anything below 2;
  - runs `flutter build apk --release --build-number=$VERSION_CODE`, after deleting any old app-release.apk first;
  - refuses if the tree is no longer clean after the build;
  - copies the package to `<folder>/universal-ccr-checklist-trip-<short>.apk` and never overwrites an existing file;
  - prints the commit, the version code, the version name from pubspec, the size and the sha256.
- **Why this number grows along main:** a later commit of main has every earlier one among its ancestors, plus itself. A merge of a round counts more than the round's tip.
- **Two commits on two branches** can have the same count, and get the same version code.
- **How the build number becomes the version code:** gradle_utils.dart lines 1228-1233 write it as `flutter.versionCode` in android/local.properties, which is not tracked (android/.gitignore line 6). build.gradle.kts reads `versionCode = flutter.versionCode`.
- pubspec.yaml is unchanged. A build without the script still has version code 1; this is said in the script header and in a new section of docs/step-7/gates.md.
- **Its tests:** `tools/trip-package/tests/test_build_trip_package.py`, 9 tests, run on throwaway git repositories with a fake flutter. tools/check.sh runs them in a new step.
  - These tests create temporary git repositories with `git init` and `commit` inside the system temp folder. This is the only git writing involved; it never touches the worktree.
  - Faults: removing the clean-tree check fails 1 test; removing the comparison fails 1; `VERSION_CODE=1` fails 6; dropping `--build-number` fails 3.
- **The version code of my last commit, 2042b0d, is 1039** (`git rev-list --count HEAD`).

### Changed lines of existing tests, with reasons
- **`_Wired`:** gained `now: clock.call`, so the wiring uses the test's clock (letter c).
- **The two K16 "present behaviour" tests:** rewritten as letter (c) asks.
- **"a new process … sets it again":** replaced, because its expectation (cancel, then schedule) is the behaviour that K17 changes.
- **"every method but start() throws":** gained `notifications.setAgainAtStart`.
- **The interface doubles:** test/reminders/support.dart, `Counting` and `Recording`, forward the new method. The `_NextProcess` doubles in the two integration tests return `[]`, since their inner phone is already started.

### Docs
docs/step-7/cell-reminders.md, section 7 ("Asked again, left alone"), now describes the start that sets alarms again, letters (c1) and (c2), and what this costs; the cost is under "Decisions taken".

### Evidence
- `tools/check.sh` **before any change** (46e2472): `06:43 +7936 ~1: All tests passed!`, Linux integration tests `+10: All tests passed!`, `PASS`, exit 0.
- `tools/check.sh` **on 2042b0d, clean tree:** `06:28 +7956 ~1: All tests passed!`, `02:04 +10: All tests passed!`, `PASS`, exit 0. The same result on 742a24b.
- `git status --short`: empty.
- **Commits:** 1acf5ab (c), 350adb2 (b), 742a24b (d), 2042b0d (comment order).
- **`GIT_OPTIONAL_LOCKS=0 git diff --stat 46e2472 HEAD`:**
```
 docs/step-7/cell-reminders.md                      |   2 +-
 docs/step-7/gates.md                               |   4 +
 integration_test/cell_notification_test.dart       |   4 +
 integration_test/timer_background_test.dart        |   4 +
 lib/platform/notifications/fake_notifications.dart | 125 +++++-
 lib/platform/notifications/notifications.dart      |  49 +++
 .../notifications/plugin_notifications.dart        | 103 ++++-
 lib/startup/timer_alerts_wiring.dart               | 162 ++++++--
 .../platform/notifications/notifications_test.dart | 185 +++++++++
 test/reminders/support.dart                        |   9 +
 test/startup/timer_alerts_wiring_test.dart         | 431 +++++++++++++++++++--
 tools/build-trip-package.sh                        |  84 ++++
 tools/check.sh                                     |   5 +
 .../trip-package/tests/test_build_trip_package.py  | 209 ++++++++++
 14 files changed, 1300 insertions(+), 76 deletions(-)
```

### NOT SOURCED
- Whether the boot receiver really sets the alarms again when a force-stopped package is launched. The P5e observation and the M4 probe point that way, but the probe itself says its log does not prove it.
- Whether Android delays an alarm that is set again with the same PendingIntent and the same moment, when the old one is still set. The replace-not-double rule is quoted from cell-reminders.md section 8 (AlarmManagerService line 2271, from the K14b review); I did not check it again.
- `min_futurity` on his phone. The 5 s figure was read on the cloud device only.
- That Android refuses an install with a lower version code. That is the stated purpose of D92 (c) and D110 (c); the device checks it.
- What Android does with an equal version code.

### FOR THE DEVICE TESTER
1. Build with `tools/build-trip-package.sh <folder>` after `tools/check.sh`.
   - `aapt2 dump badging` should show `versionCode='<count>'`, and versionName 1.0.0.
   - An older package (versionCode 1) installed over it should be REFUSED.
2. Swipe from the recents, then open the app 8 s and 2 s before an end, and Accept quickly.
   - At the start there is one set of the pair, by our start, with no `alarm_cancelled`.
   - At Accept there is NO `alarm_cancelled`, and the post is on time when opened ≥5 s before.
3. The same after `am force-stop`, then after the exact-alarm switch off and on.
   - The pair should be pending while the disclaimer is still shown, and the join should cancel nothing.
4. Swipe, open less than 5 s before the end, and stay on the disclaimer: note the lateness. This is the known cost (see "Decisions taken").
5. "Run again" and a language change in a new process: the alarm moves.
6. A slow-lookup join and a request queued past the end are hard to force on a device. On any end left in the shade, check that it stays and its sound is not cut.

### Decisions taken
- **The start sets the alarms again in every case, including when the alarm is still there.** This means no alert is ever left alone without proof that its alarm is set. The cost: the app swiped away, opened less than 5 s before an end and left on the disclaimer until the end now rings up to about 5 s late, where before it rang on time. In return, an alarm that was gone (P5f) now rings even when Accept has not been touched yet; before, it waited for the join. Every other case is the same as before or earlier.
- The start sets the alarms again with no cancel, summaries first.
- **The new log sentence:** `setAgainReadFailed`.
- **The version code:** `rev-list --count`, refused below 2. The script never overwrites a package that already exists.

### What I did not do
- No device run and no Android build: the brief did not ask for one.
- No change to the start-up file, pubspec.yaml, the manifest, any text, or any content sheet.
- No showing of the alert by the app itself while it is in front: D108 (c) leaves that unbuilt.

### Questions for Arnaud
None.
