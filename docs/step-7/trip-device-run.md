# Device tests of the trip build: Genymotion Cloud, Android 16, 2026-12-09 (UTC)

Most of the trip build passed on the device. Three things failed:
- **disclaimer_test**: its header says it is for Linux only.
- **The "observe" phase of the M6 timer test**: the step the header prescribes (`adb install -r`) removed the alert from the shade.
- **outcomes_test at 200 % text**: the test could not reach the box of step R13. It failed the same way twice.

Nothing was corrected. The instance is stopped. `git status --short` of the checkout is empty at the start and at the end.

**Checkout:** /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m4w2-d, detached at `f6c707e` (`git rev-parse --short HEAD`).

**Scratch folder and logs:** /tmp/claude-1000/s/999080772659/scratchpad/dt-trip-tests/ holds one log per test and phase, the screenshots, and `progress.md`, which was updated after each test. I deleted the four APK copies I had put there.

**Advisor:** not called.

## Device
- **Instance:** recipe `dba512d7-021a-4f18-8fe5-38d4548dbcfb`, named `trip-dt-tests`, UUID `ce7b1642-1d8d-4f06-860d-a85067fe4ea4`.
- **Start:** `gmsaas instances start dba512d7-021a-4f18-8fe5-38d4548dbcfb trip-dt-tests --max-run-duration 60` gave exit 0 at 01:27Z. The 60 minutes is the skill's default; the brief gave no duration.
- **Before the start:** `gmsaas doctor` gave exit 0 (Authentication OK, Android SDK OK).
- **Serials:** `adbconnect` gave `localhost:40443`. After the reboot of test 7 it gave `localhost:33101`.
- **Device facts:** `getprop ro.build.version.release` prints `16`. `wm size` prints `Physical size: 570x1230`, density 220, so Flutter sees a logical screen of 414.5 x 894.5.
- **Preparation:** `wm dismiss-keyguard` and `svc power stayon true` both gave exit 0.

## Table
| # | Test | Phase | Command (`flutter` = /home/arnaud/Local_Installs/flutter/bin/flutter, `-d <serial>`) | Exit | Verdict |
|---|---|---|---|---|---|
| 1 | disclaimer_test | none | `flutter test integration_test/disclaimer_test.dart` | 1 | fail (the test is Linux-only by its header) |
| 2 | durable_saving_test | none | `flutter test integration_test/durable_saving_test.dart` | 0 | pass |
| 3 | save_and_kill_test | write | `... --dart-define=SAVE_AND_KILL_PHASE=write --no-uninstall` | 0 | pass |
| 3 | save_and_kill_test | kill | `adb shell am force-stop io.github.arnauddupuis.universalccrchecklist` | 0 | done |
| 3 | save_and_kill_test | read | `... --dart-define=SAVE_AND_KILL_PHASE=read` | 0 | pass |
| 4 | outcomes_test | none | `flutter test integration_test/outcomes_test.dart` | 0 | pass |
| 4 | outcomes_test | installed | `... --dart-define=OUTCOMES_PHASE=installed --no-uninstall` | 0 | pass |
| 6 | timer_background_test | background | `pm grant POST_NOTIFICATIONS`; `appops set SCHEDULE_EXACT_ALARM allow`; `flutter test ... --dart-define=TIMER_ALERT_PHASE=background`; then HOME and SLEEP | 0 | pass |
| 6 | timer_background_test | schedule | `flutter build apk --debug -t integration_test/timer_background_test.dart --dart-define=TIMER_ALERT_PHASE=schedule`; `adb install`; the two grants; `am start -n P/.MainActivity` | build 0, install 0, am start 0; tests: "All tests passed!" | pass |
| 6 | timer_background_test | observe | build with `=observe`; `adb install -r` at 01:42:01, after the 01:41:07 moment; `am start` | install 0, am start 0; tests: "Some tests failed." | fail (see below) |
| 6 | timer_background_test | refused | build with `=refused`; `adb install -r`; `appops set ... SCHEDULE_EXACT_ALARM deny`; `am start` | 0 / 0 / 0; tests: "All tests passed!" | pass |
| 5 | outcomes_test at 200 % | none | `settings put system font_scale 2.0`; `flutter test integration_test/outcomes_test.dart`; scale put back to 1.0 | 1 | fail |
| 5 | the same, rerun | none | the same, on localhost:33101 | 1 | fail, reproduced |
| 7 | cell_notification_test | without-permission | `... --no-uninstall --dart-define=CELL_REMINDER_PHASE=without-permission` | 0 | pass |
| 7 | cell_notification_test | start | `pm grant POST_NOTIFICATIONS`, then `... --no-uninstall --dart-define=CELL_REMINDER_PHASE=start` | 0 | pass |
| 7 | (manual) | before the reboot | `monkey -p P -c android.intent.category.LAUNCHER 1`, wait 5 s, HOME, `dumpsys alarm`, `run-as P cat shared_prefs/scheduled_notifications.xml` | 0 | alarm present |
| 7 | (manual) | reboot | `adb reboot`, `gmsaas instances adbconnect`, `sys.boot_completed`, wait 60 s, `dumpsys alarm` before any `flutter test` | 0 | pass: the alarm survived |
| 7 | cell_notification_test | after-restart | `... --no-uninstall --dart-define=CELL_REMINDER_PHASE=after-restart` | 0 | pass |
| 7 | cell_notification_test | soon | `... --no-uninstall --dart-define=CELL_REMINDER_PHASE=soon` | 0 | pass |
| 7 | cell_notification_test | observe (last) | `... --dart-define=CELL_REMINDER_PHASE=observe` | 0 | pass (the phase asserts nothing) |
| 8 | KEEP_SCREEN_ON | manual | `dumpsys window \| grep -i KEEP_SCREEN_ON` on the run screen, then on the home screen | 0, then 1 | pass |

**Order:** I ran 6 before 5, as the brief allows. I pre-built the three timer APKs before starting the instance.

**Phases built and started by hand:** the schedule, observe and refused phases are not run by `flutter test`, so they have no process exit code. Their result is the test line in `adb logcat -v epoch -s flutter`.

## Lines printed
**1. disclaimer_test**
- Both tests failed with "the file of shared_preferences does not hold 1 under SettingKey.disclaimerDoNotShowForVersion" (in `_waitOnDisk`, disclaimer_test.dart:114).

**2. durable_saving_test**
- "durable saving: SQLite 3.54.1 (2026-10-16 ...), compile options: ... DEFAULT_SYNCHRONOUS=2 ... OMIT_AUTHORIZATION ... TEMP_STORE=2 ..."
- "durable saving: 45 saves, each one transaction, on sidewinder.L1 after 20 closed runs (written in 6121 ms); median 4.84 ms, slowest 10.76 ms, fastest 3.89 ms; closing the run with its hash 21.02 ms"
- The median, 4.84 ms, is below the 50 ms at which D34 looks at the choice again.

**3. save_and_kill_test**
- "SAVE AND KILL: phase write, run 1, three changes"
- "SAVE AND KILL: phase read, run 1, three changes kept"
- `pidof` found no process of the application before the force-stop: `flutter test` had already ended it.

**4. outcomes_test, no phase.** The installed phase printed the same four lines.
- "OUTCOMES: run 1 completed in two touches (the final confirmation listed 3 warning(s): [Cell 1: Info: Its manufacture date is missing: the warning from the manufacture date cannot be shown., Cell 2: ..., Cell 3: ...]); the history of the unit lists it as "Completed"; its record shows the 11 values typed: [Cell 1, column MV: 10.3 mV, Cell 2, column MV: 10.6 mV, Cell 3, column MV: 10.9 mV, Value: 98.7 %, Value: Invented diluent 19/41, Value: 6.5 kg, Value: 207 bar, Value: 193 bar, Cell 1, column Actual: 47.2 mV, Cell 2, column Actual: 48.4 mV, Cell 3, column Actual: 49.6 mV]"
- "OUTCOMES: run 2 aborted from the bar with a reason; the history of the unit lists it as "Aborted / Do not dive"; its record says "Reason given for the abort: Invented reason: the fixture loop leaks" and shows the value typed: [Value: 98.7 %]; no closing line"
- "OUTCOMES: run 3 cancelled after one step; run 3 started after it from the home screen and cancelled; the history of the unit lists neither (2 run(s), as before: [2, 1])"
- "OUTCOMES: run left in progress: none"

**4. Look at the phone after the installed phase.**
- I built the real application (`flutter build apk --debug`, exit 0) and installed it with `adb install -r` over the data of the installed phase. Started on its own, the test APK only shows the Flutter splash.
- The home screen shows "Outcomes fixture unit".
- The unit screen shows 3 cells and the "Past checklists" entry.
- "Past checklists" lists "2026-12-09 01:34 Predive Checklist / Aborted / Do not dive / No warning recorded" and "2026-12-09 01:33 Predive Checklist / Completed / 3 warnings recorded".
- Screenshots: `4-installed-home.png`, `4-installed-unit.png`, `4-installed-past-checklists.png`.

**6. timer_background_test**
- **Background:**
  - "TIMER ALERT GATE: phase background, before the start: now epoch ms 1796780295956, pending timer alerts [], in the shade []"
  - "TIMER ALERT GATE: phase background, key 2000100001, asked epoch ms 1796780341129 (2026-12-09T01:39:01.129898Z), scheduled epoch ms 1796780342000, ..., exact alarms permitted true, notifications permitted true, reach alertsWhenLocked, outcome exact, pending timer alerts [2000100001 timer/]"
  - "TIMER ALERT GATE: phase background, key 2000100001 in the shade at epoch ms 1796780342019, asked 1796780341129"
  - The two grants were checked before the run: `appops get` gave allow, POST_NOTIFICATIONS gave granted=true.
  - HOME and SLEEP were sent at 01:38:22, before the 01:39:01 moment.
- **Schedule:**
  - "TIMER ALERT GATE: phase schedule, key 2000100001, asked epoch ms 1796780466388 (2026-12-09T01:41:06.388512Z), scheduled epoch ms 1796780467000, ..., exact alarms permitted true, notifications permitted true, reach alertsWhenLocked, outcome exact, pending timer alerts [2000100001 timer/]"
  - `dumpsys alarm` showed "type=RTC_WAKEUP origWhen=2026-12-09 01:41:07.000 window=0 exactAllowReason=permission".
  - The phone was locked at 01:39:50.
- **Cross-check of the posted alert** (`dumpsys notification --noredact` at 01:41:25):
  - "NotificationRecord(... pkg=io.github.arnauddupuis.universalccrchecklist ... id=2000100001 ... importance=4 ... channel=timer-end ... flags=AUTO_CANCEL ... category=alarm vis=PRIVATE)"
  - "android.title=String (End of a timer)", "android.text=String (Step 1: 90 s reached.)", "when=1796780467028"
  - The channel is "Timer alerts", with usage=USAGE_ALARM.
- **Observe:**
  - "TIMER ALERT GATE: phase observe, before the start: now epoch ms 1796780524011, pending timer alerts [], in the shade []"
  - "TIMER ALERT GATE: phase observe, key 2000100001 in the shade false, pending false, reach alertsWhenLocked"
  - Then a TestFailure: "the alert of the gate is not in the shade".
- **Refused:**
  - "TIMER ALERT GATE: phase refused, key 2000100001, ..., exact alarms permitted false, notifications permitted true, reach exactAlarmsRefused, outcome notScheduled, pending timer alerts []"
  - "TIMER ALERT GATE: the phone will NOT alert: exactAlarmsRefused"
- **Grants in the failing case:** every time "background" and "schedule" ran, both grants were present, and both phases passed. I did not run them with the grants missing.

**5. outcomes at 200 % text:** see "What failed" below.

**7. cell_notification_test**
- **without-permission:** "CELL REMINDER GATE: phase without-permission, key null, row state null, day null 09:00 in zone GMT, epoch ms null, permitted false, report CellReminderReport(permitted: false, scheduled: 0, shownAtOnce: 0, markedShown: 0, cancelled: 0, waitingForPermission: 1), active []"
- **start:** "CELL REMINDER GATE: phase start, key 1, row state scheduled, day 2027-11-09 09:00 in zone GMT, epoch ms 1825750800000, permitted true, report CellReminderReport(permitted: true, scheduled: 1, ...), active []"
- **Before the reboot:**
  - `dumpsys alarm`: "RTC_WAKEUP #36: Alarm{f41dbdc type 0 origWhen 1825750800000 ... io.github.arnauddupuis.universalccrchecklist}", "tag=*walarm*:.../com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver", "origWhen=2027-11-09 09:00:00.000 window=+1h0m0s0ms".
  - The run-as read of `scheduled_notifications.xml` gave exit 0 and holds the entry.
- **After the reboot** (uptime 29.88 s, then a 60 s wait, before any `flutter test`, at 01:49:24): "RTC_WAKEUP #35: Alarm{828063e type 0 origWhen 1825750800000 ... ScheduledNotificationReceiver ... origWhen=2027-11-09 09:00:00.000". This is the D62 (f) proof that the alarm survives a restart.
- **after-restart:**
  - "phase after-restart, before the start: pending [1], active []"
  - "... key 1, row state scheduled, day 2027-11-09 09:00 in zone GMT, epoch ms 1825750800000, permitted true ..."
  - "phase after-restart, unit deleted, key 1 pending false"
- **soon:** "phase soon, key 3, row state scheduled, day 2026-12-10 09:00 in zone GMT, epoch ms 1796893200000, permitted true, report ...scheduled: 2..., active []"
- **observe:**
  - "phase observe, before the start: pending [2, 3], active []"
  - "... key 3, row state scheduled, day 2026-12-10 09:00 in zone GMT ... active []"

**8. KEEP_SCREEN_ON (PLAT-10)**
- I started a run through the application: unit screen, "Start Predive Checklist".
- With the run screen in front: "fl=KEEP_SCREEN_ON LAYOUT_IN_SCREEN LAYOUT_INSET_DECOR SPLIT_TOUCH HARDWARE_ACCELERATED DRAWS_SYSTEM_BAR_BACKGROUNDS".
- After HOME (the launcher has the focus): no line, grep exit 1.
- I then cancelled that run through the menu, "Cancel the checklist", and the confirmation. After that the home screen of the application shows, with 0 lines of the flag.

## What failed
**1. disclaimer_test (exit 1).**
- The output is the line quoted above, then "Some tests failed." for both tests.
- The test reads `<support>/shared_preferences.json`, the file of the Linux plugin. Its header says "What these tests prove, on Linux only" and "anything about Android, whose plugin is another code" is not proven.
- I think it shows a test that cannot run on Android. It does not show a defect of the application.
- The disclaimer itself showed and was accepted on the device during check 4.

**6. Timer "observe" (tests failed).**
- The events buffer of logcat shows the cause:
  - 1796780521.652 `am_kill : [0,8608,io.github.arnauddupuis.universalccrchecklist,900,stop io.github.arnauddupuis.universalccrchecklist due to installPackageLI,...]`
  - 1796780521.685 `notification_cancel_all: [...,io.github.arnauddupuis.universalccrchecklist,...,5,NULL]`
  - 1796780521.687 `notification_canceled: [0|io.github.arnauddupuis.universalccrchecklist|2000100001|null|10125,5,...]`
- So the alert rang on time and was in the shade at 01:41:25 (dumpsys above). The `adb install -r` that the header prescribes removed it on Android 16, 36 s before the observe build started.
- I think this is a defect of the test procedure in its header, not of the application. The proof that the alert reached the shade with the phone locked comes from "background" and from the dumpsys cross-check.
- Last lines: the TestFailure "Expected: true / Actual: <false> / the alert of the gate is not in the shade" at timer_background_test.dart line 135, then "Some tests failed."

**5. outcomes at 200 % text (exit 1, twice, the same way).**
- In test 1 (completed), with 4 of 34 steps answered:
  - `Warning: A call to tap() with finder "Found 1 widget with key [<'runBox.sidewinder.R13'>]" derived an Offset (Offset(48.0, 948.0)) that would not hit test ... Offset(48.0, 948.0) is outside the bounds of the root of the render tree, Size(414.5, 894.5).`
  - Then "OUTCOMES: waited 60 s in vain for step sidewinder.R13 passed" (in `_readUntil`, called from `_pass` at outcomes_test.dart:561, from `_completed` at :964).
- Tests 2 and 3 failed in cascade: "OUTCOMES: a checklist is already in progress (run 1 on Outcomes fixture unit): one checklist at a time; cancel it first" (`_home`, :409).
- The last 40 lines are that cascade failure and the list of the three failing tests.
- `5-font2-stuck.png`, taken 2 s after the miss, shows "4 / 34" and a long worksheet info text filling the screen at 200 %.
- **The row the test could not reach:** sidewinder.R13. The test's `ensureVisible` on the box left it 54 logical pixels below the bottom of the screen. Whether that comes from the application (a row taller than the screen at 200 %) or from the test's way of scrolling is not settled by what I saw. It is a step a diver would have to scroll to by hand at this size.
- The font scale was put back to 1.0 after both runs and read back as 1.0.
- Logs: `5-outcomes-font2.log`, `5-outcomes-font2-rerun.log`.

## What only a device showed
- The time of a durable save on a phone-like device: median 4.84 ms.
- A real kill between write and read.
- The timer alert rang in the shade with the phone locked, with channel timer-end, an exact RTC_WAKEUP alarm and category alarm.
- With exact alarms denied, nothing was scheduled and the test printed "will NOT alert".
- A package replace removes the shade notifications of the application. This breaks the observe procedure.
- The cell reminder alarm survived a reboot. It was set again before the application was opened: `pidof` showed a process after the boot.
- The run at 200 % text fails at R13 on a 414.5 x 894.5 logical screen.
- The keep-screen-on flag is set only on the run screen.

## Not run
- I did not run "background" and "schedule" without the grants. The brief only asks to say which case it was: they had the grants.
- I did not try a second way of running timer "observe" that avoids the package replace. That would mean changing the procedure.
- I did not run the merged release manifest check (plan, section 7, item 5) or the full manual run at 200 % (item 6). They were not in this brief.
- Every test ran a debug build through `flutter test` or `flutter build apk --debug`, as the headers say. The plan's "release-mode package" was not used.

## Instance stopped
- `gmsaas instances stop ce7b1642-1d8d-4f06-860d-a85067fe4ea4` gave exit 0.
- Before the stop, `font_scale` was read back as 1.0 and `svc power stayon false` was set. The application had been uninstalled by the last cell phase.
- `gmsaas instances list` after the stop:
```
UUID                                  NAME             ADB SERIAL    STATE
d2e32707-e1b8-4ed2-9606-9593fe0f6a9c  demo-android-16  0.0.0.0       RECYCLED
```
- Only demo-android-16 is listed, and it is not ours: I did not touch it.

## Checkout at the end
- `GIT_OPTIONAL_LOCKS=0 git status --short` gives no output.
- The builds wrote only into ignored paths: `build/`, `.dart_tool/`, `android/.gradle/` and the android local files.

## Questions for Arnaud
none
